import http.server
import re
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
import socketserver
import socket
import threading
import json
import hashlib
import time
import datetime
import os
import sys
import pymysql
import mimetypes
import asyncio
import websockets
import random
import struct
import gzip
import urllib.request
import urllib.parse
import queue
from contextlib import contextmanager

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shop_catalog_helper import (
    parse_lua_products,
    refresh_shop_products_if_stale,
    resolve_shop_card_item,
    get_card_max_count,
    parse_gift_cards,
    QUALITY_FALLBACK_ORDER,
    fetch_owned_card_counts,
    has_eligible_in_pool,
    pick_eligible_from_pools,
    pick_fairy_gr_or_fallback,
    pick_fairy_non_ur_fallback,
    pick_fairy_ur_or_gr,
    pick_gr_card,
    parse_buy_package_request,
    compute_package_gold_cost,
    compute_fairy_hero_ur_target,
    resolve_fairy_hero_series,
    supplement_cards_map_from_lua,
    LIMITED_NON_PACK_CARD_IDS,
    NON_PACK_EXCLUSIVE_CARD_IDS,
    SERVER_2_ID,
    S2_STARTER_MAIN_CARDS,
    S2_STARTER_EXTRA_CARDS,
    normalize_server_id,
    is_s2_allowed_card_id,
    filter_s2_cards,
    init_s2_database_and_catalog,
)

try:
    sys.stdout.reconfigure(encoding='utf-8', line_buffering=True)
    sys.stderr.reconfigure(encoding='utf-8', line_buffering=True)
except Exception:
    pass

HTTP_PORT = 8080
WS_PORT = 9192
CHAT_HTTP_PORT = 8084
CHAT_WS_PORT = 9193
SHOP_HTTP_PORT = 8082
SURVIVAL_HTTP_PORT = 8085
WEB_DIR = r"D:\yugitauapk\web"

FIXED_DEPOT_PRICES = {
    40209: 200000,
    20005: 5000,
    20051: 100000,
    20030: 100000,
    40713: 500000,
    12248: 500000
}

ALL_SHOP_PRODUCTS = {
    'depot': {},
    'rare': {},
    'diamond': {},
    'union': {},
    'collect': {},
    'ancient': {},
    'vote': {},
    'goods': {},
    'privilege': {}
}
_SHOP_DATA_MTIMES = {}

ALL_CARDS_MAP = {}

def load_all_shop_data():
    global ALL_SHOP_PRODUCTS, _SHOP_DATA_MTIMES
    data_dir = os.path.join(WEB_DIR, "data")
    refresh_shop_products_if_stale(data_dir, ALL_SHOP_PRODUCTS, _SHOP_DATA_MTIMES, "[SHOP DATA]")

def ensure_shop_data_fresh():
    data_dir = os.path.join(WEB_DIR, "data")
    refresh_shop_products_if_stale(data_dir, ALL_SHOP_PRODUCTS, _SHOP_DATA_MTIMES, "[SHOP DATA]")

DB_CONFIG = {
    'host': '127.0.0.1',
    'user': 'root',
    'password': '',
    'database': 'yugioh_game',
    'charset': 'utf8mb4',
    'autocommit': True
}

DB_CONFIG_S2 = {
    'host': '127.0.0.1',
    'user': 'root',
    'password': '',
    'database': 'yugioh_game_s2',
    'charset': 'utf8mb4',
    'autocommit': True
}

class DBConnectionPool:
    def __init__(self, maxsize=30, db_config=None):
        self.maxsize = maxsize
        self.pool = queue.Queue(maxsize=maxsize)
        self.config = dict(db_config or DB_CONFIG)
        self.config['cursorclass'] = pymysql.cursors.DictCursor

    def _create_conn(self):
        return pymysql.connect(**self.config)

    def get(self):
        try:
            conn = self.pool.get_nowait()
            try:
                conn.ping()
                return conn
            except Exception:
                try: conn.close()
                except Exception: pass
                return self._create_conn()
        except queue.Empty:
            return self._create_conn()

    def put(self, conn):
        if conn is None: return
        try:
            self.pool.put_nowait(conn)
        except queue.Full:
            try: conn.close()
            except Exception: pass

class PooledDBContext:
    def __init__(self, pool):
        self.pool = pool
        self.conn = None
    def __enter__(self):
        self.conn = self.pool.get()
        return self.conn
    def __exit__(self, exc_type, exc_val, exc_tb):
        if self.conn:
            self.pool.put(self.conn)

DB_POOL = DBConnectionPool(maxsize=30, db_config=DB_CONFIG)
DB_POOL_S2 = DBConnectionPool(maxsize=20, db_config=DB_CONFIG_S2)
_S2_FULL_CARD_GRANTS = []
_S2_LOCK = threading.Lock()


def ensure_s2_ready(force_refresh=False):
    """Ensure yugioh_game_s2 DB/tables exist and S2 full-card catalog cache is populated."""
    global _S2_FULL_CARD_GRANTS
    with _S2_LOCK:
        if _S2_FULL_CARD_GRANTS and not force_refresh:
            return _S2_FULL_CARD_GRANTS
        _S2_FULL_CARD_GRANTS = init_s2_database_and_catalog(
            DB_CONFIG, DB_CONFIG_S2, pymysql, ALL_CARD_MAX_COUNTS or None
        )
        print(f"[SERVER 2] Ready: {len(_S2_FULL_CARD_GRANTS)} classic collectible cards in yugioh_game_s2.")
        return _S2_FULL_CARD_GRANTS


def get_db(server_id=1):
    if normalize_server_id(server_id) == SERVER_2_ID:
        ensure_s2_ready()
        return PooledDBContext(DB_POOL_S2)
    return PooledDBContext(DB_POOL)


@contextmanager
def get_dual_db(server_id=1):
    """Yield (acc_conn, srv_conn): acc_conn always uses shared yugioh_game; srv_conn uses yugioh_game_s2 on S2."""
    srv_id = normalize_server_id(server_id)
    with get_db(1) as acc_conn:
        if srv_id == 1:
            yield acc_conn, acc_conn
        else:
            with get_db(srv_id) as srv_conn:
                yield acc_conn, srv_conn


def ensure_s2_full_cards(srv_cur, account_id):
    """Ensure account_id owns full S2 card collection and zero out-of-range cards in yugioh_game_s2."""
    grants = ensure_s2_ready()
    grant_map = dict(grants)
    srv_cur.execute("SELECT card_id, count FROM user_cards WHERE account_id = %s", (account_id,))
    existing_rows = srv_cur.fetchall() or []
    existing = {}
    disallowed = []
    for row in existing_rows:
        cid = int(row['card_id'])
        if cid in grant_map:
            existing[cid] = int(row.get('count') or 0)
        else:
            disallowed.append(cid)

    if disallowed:
        srv_cur.executemany(
            "DELETE FROM user_cards WHERE account_id = %s AND card_id = %s",
            [(account_id, cid) for cid in disallowed],
        )

    missing_or_short = [
        (account_id, cid, cnt)
        for cid, cnt in grants
        if existing.get(cid, 0) < cnt
    ]
    if missing_or_short:
        srv_cur.executemany(
            "INSERT INTO user_cards (account_id, card_id, count) VALUES (%s, %s, %s) "
            "ON DUPLICATE KEY UPDATE count = GREATEST(count, VALUES(count))",
            missing_or_short,
        )
        srv_cur.execute("SELECT card_id, count FROM user_cards WHERE account_id = %s", (account_id,))
        return srv_cur.fetchall() or []

    if disallowed:
        return [r for r in existing_rows if int(r['card_id']) in grant_map]
    return existing_rows


def ensure_s2_starter_decks(srv_cur, account_id):
    """Seed classic starter decks for account_id on Server 2 if no S2 decks exist yet."""
    srv_cur.execute("SELECT COUNT(*) AS cnt FROM user_decks WHERE account_id = %s", (account_id,))
    cnt_row = srv_cur.fetchone()
    if cnt_row and int(cnt_row.get('cnt') or 0) > 0:
        return
    main_json = json.dumps(list(S2_STARTER_MAIN_CARDS))
    extra_json = json.dumps(list(S2_STARTER_EXTRA_CARDS))
    empty_json = json.dumps([])
    srv_cur.executemany(
        "INSERT INTO user_decks (account_id, deck_slot, deck_name, cards, extra_cards, is_active) "
        "VALUES (%s, %s, %s, %s, %s, %s)",
        [
            (account_id, 1, 'Bộ Bài Cổ Điển', main_json, extra_json, 1),
            (account_id, 2, 'Bộ Bài 2', empty_json, empty_json, 0),
            (account_id, 3, 'Bộ Bài 3', empty_json, empty_json, 0),
        ],
    )

ALL_CARDS_BY_QUALITY = {'HR': [], 'GR': [], 'UR': [], 'SR': [], 'R': [], 'N': []}
ALL_SR_AND_BELOW_CARDS = []
ALL_CARD_MAX_COUNTS = {}
SERVER_LIYA_CARDS_MAP = {}
SERVER_CHAR_CARDS_MAP = {}
SERVER_EXTRA_CARDS_MAP = {}
SERVER_EXPANSION_CARDS_MAP = {}
SERVER_FAIRY_HERO_CARDS_MAP = {}
PACK_QUALITY_DISTRIBUTION = {}
ANCIENT_CARD_IDS = set()
UNRELEASED_PVZ_CARD_IDS = set()

def load_pack_mappings():
    global SERVER_LIYA_CARDS_MAP, SERVER_CHAR_CARDS_MAP, SERVER_EXTRA_CARDS_MAP, SERVER_EXPANSION_CARDS_MAP, SERVER_FAIRY_HERO_CARDS_MAP, PACK_QUALITY_DISTRIBUTION, ANCIENT_CARD_IDS, FIXED_DEPOT_PRICES
    base_dir = os.path.dirname(os.path.abspath(__file__))
    liya_path = os.path.join(base_dir, 'liya_cards_map.json')
    char_path = os.path.join(base_dir, 'char_cards_map.json')
    extra_path = os.path.join(base_dir, 'extra_cards_map.json')
    expansion_path = os.path.join(base_dir, 'expansion_cards_map.json')
    pack_dist_path = os.path.join(base_dir, 'pack_quality_distribution.json')
    prices_path = os.path.join(base_dir, 'fixed_depot_prices.json')
    ancient_path = os.path.join(base_dir, 'web', 'data', 'ancient_products.lua')

    try:
        if os.path.isfile(ancient_path):
            with open(ancient_path, 'r', encoding='utf-8') as f:
                _at = f.read()
            import re
            ANCIENT_CARD_IDS = set(int(m.group(1)) for m in re.finditer(r'\[\"_cardId\"\]=(\d+)', _at))
            print(f"[WEB SERVER] Loaded {len(ANCIENT_CARD_IDS)} Ancient Card IDs.")
    except Exception as e:
        print(f"[WEB SERVER] Error loading ancient_products.lua: {e}")

    try:
        if os.path.isfile(liya_path):
            with open(liya_path, 'r', encoding='utf-8') as f:
                _lm = json.load(f)
                SERVER_LIYA_CARDS_MAP = {int(k): [int(x) for x in v] for k, v in _lm.items()}
            print(f"[WEB SERVER] Loaded {len(SERVER_LIYA_CARDS_MAP)} Liya pack mappings.")
    except Exception as e:
        print(f"[WEB SERVER] Error loading liya_cards_map.json: {e}")

    try:
        if os.path.isfile(char_path):
            with open(char_path, 'r', encoding='utf-8') as f:
                _cm = json.load(f)
                SERVER_CHAR_CARDS_MAP = {int(k): [int(x) for x in v] for k, v in _cm.items()}
            print(f"[WEB SERVER] Loaded {len(SERVER_CHAR_CARDS_MAP)} Character pack mappings.")
    except Exception as e:
        print(f"[WEB SERVER] Error loading char_cards_map.json: {e}")

    try:
        if os.path.isfile(extra_path):
            with open(extra_path, 'r', encoding='utf-8') as f:
                _em = json.load(f)
                SERVER_EXTRA_CARDS_MAP = {int(k): [int(x) for x in v] for k, v in _em.items()}
            print(f"[WEB SERVER] Loaded {len(SERVER_EXTRA_CARDS_MAP)} Extra pack mappings.")
    except Exception as e:
        print(f"[WEB SERVER] Error loading extra_cards_map.json: {e}")

    try:
        if os.path.isfile(expansion_path):
            with open(expansion_path, 'r', encoding='utf-8') as f:
                _exm = json.load(f)
                SERVER_EXPANSION_CARDS_MAP = {int(k): [int(x) for x in v] for k, v in _exm.items()}
            print(f"[WEB SERVER] Loaded {len(SERVER_EXPANSION_CARDS_MAP)} Expansion pack mappings.")
    except Exception as e:
        print(f"[WEB SERVER] Error loading expansion_cards_map.json: {e}")

    try:
        fairy_hero_path = os.path.join(base_dir, 'fairy_hero_cards_map.json')
        if os.path.isfile(fairy_hero_path):
            with open(fairy_hero_path, 'r', encoding='utf-8') as f:
                _fhm = json.load(f)
                SERVER_FAIRY_HERO_CARDS_MAP = {int(k): [int(x) for x in v] for k, v in _fhm.items()}
            print(f"[WEB SERVER] Loaded {len(SERVER_FAIRY_HERO_CARDS_MAP)} Fairy Hero pack mappings.")
    except Exception as e:
        print(f"[WEB SERVER] Error loading fairy_hero_cards_map.json: {e}")

    try:
        if os.path.isfile(pack_dist_path):
            with open(pack_dist_path, 'r', encoding='utf-8') as f:
                _pdm = json.load(f)
                PACK_QUALITY_DISTRIBUTION = {int(k): v for k, v in _pdm.items()}
            print(f"[WEB SERVER] Loaded {len(PACK_QUALITY_DISTRIBUTION)} Pack Quality Distributions.")
    except Exception as e:
        print(f"[WEB SERVER] Error loading pack_quality_distribution.json: {e}")

    try:
        if os.path.isfile(prices_path):
            with open(prices_path, 'r', encoding='utf-8') as f:
                _pm = json.load(f)
                FIXED_DEPOT_PRICES.update({int(k): int(v) for k, v in _pm.items()})
            print(f"[WEB SERVER] Loaded {len(FIXED_DEPOT_PRICES)} Fixed Depot prices.")
    except Exception as e:
        print(f"[WEB SERVER] Error loading fixed_depot_prices.json: {e}")

SERVER_SKIN_CATALOG = {}

def load_skin_catalog():
    global SERVER_SKIN_CATALOG
    if SERVER_SKIN_CATALOG:
        return SERVER_SKIN_CATALOG
    skin_path = os.path.join(WEB_DIR, 'data', 'skin.lua')
    if not os.path.isfile(skin_path):
        return SERVER_SKIN_CATALOG
    try:
        with open(skin_path, 'r', encoding='utf-8') as f:
            txt = f.read()
        entry_pat = re.compile(r'^\s*\[(\d+)\]=\{([^\r\n]+)\}', re.M)
        loaded = {}
        for m in entry_pat.finditer(txt):
            sid = int(m.group(1))
            body = m.group(2)
            def _num(field, default=0):
                fm = re.search(r'\["' + field + r'"\]=(-?\d+)', body)
                return int(fm.group(1)) if fm else default
            loaded[sid] = {
                'id': sid,
                'info_id': _num('_infoId', 0),
                'price': _num('_price', 0),
                'price3d': _num('_price3D', 0),
                'price7d': _num('_price7D', 0),
                'res_type': _num('_resType', 3),
                'type': _num('_type', 0),
            }
        SERVER_SKIN_CATALOG = loaded
        print(f"[WEB SERVER] Loaded {len(SERVER_SKIN_CATALOG)} entries from skin.lua.")
    except Exception as e:
        print(f"[WEB SERVER] Error loading skin.lua: {e}")
    return SERVER_SKIN_CATALOG

def init_global_cards_cache(cur=None):
    global ALL_CARDS_MAP, ALL_CARDS_BY_QUALITY, ALL_SR_AND_BELOW_CARDS, ALL_CARD_MAX_COUNTS, UNRELEASED_PVZ_CARD_IDS
    def _do(cursor):
        cursor.execute("""
            SELECT id, name, quality, max_count, keyword FROM (
                SELECT id, name, quality, max_count, keyword FROM card_monsters
                UNION ALL SELECT id, name, quality, max_count, keyword FROM card_spells
                UNION ALL SELECT id, name, quality, max_count, keyword FROM card_traps
                UNION ALL SELECT id, name, quality, 3 AS max_count, keyword FROM card_extra
            ) AS all_cards
        """)
        rows = cursor.fetchall()
        ALL_CARDS_MAP.clear()
        ALL_CARD_MAX_COUNTS.clear()
        for q in ALL_CARDS_BY_QUALITY:
            ALL_CARDS_BY_QUALITY[q].clear()
        ALL_SR_AND_BELOW_CARDS.clear()
        for r in rows:
            cid = int(r['id'])
            cname = r['name']
            cq = (r['quality'] or 'N').upper()
            m_cnt = r.get('max_count')
            ALL_CARD_MAX_COUNTS[cid] = int(m_cnt) if m_cnt is not None else 3
            cobj = {'id': cid, 'name': cname, 'quality': cq}
            ALL_CARDS_MAP[cid] = cobj
            if cq in ALL_CARDS_BY_QUALITY:
                ALL_CARDS_BY_QUALITY[cq].append(cobj)
            else:
                ALL_CARDS_BY_QUALITY['N'].append(cobj)
            if cq in ('SR', 'R', 'N'):
                ALL_SR_AND_BELOW_CARDS.append(cobj)
        ALL_CARD_MAX_COUNTS[12171] = 1
        ALL_CARD_MAX_COUNTS[12172] = 1
        ALL_CARD_MAX_COUNTS[40686] = 2
        ALL_CARD_MAX_COUNTS[12257] = 2
        ALL_CARD_MAX_COUNTS[40657] = 1
        ALL_CARD_MAX_COUNTS[40805] = 1
        ALL_CARD_MAX_COUNTS[40806] = 1
        ALL_CARD_MAX_COUNTS[40839] = 1
        ALL_CARD_MAX_COUNTS[40846] = 2
        ALL_CARD_MAX_COUNTS[40847] = 2
        ALL_CARD_MAX_COUNTS[40848] = 2
        ALL_CARD_MAX_COUNTS[40853] = 2
        ALL_CARD_MAX_COUNTS[40854] = 1
        print(f"[WEB SERVER] Loaded {len(ALL_CARDS_MAP)} cards cache (HR: {len(ALL_CARDS_BY_QUALITY['HR'])}, GR: {len(ALL_CARDS_BY_QUALITY['GR'])}, UR: {len(ALL_CARDS_BY_QUALITY['UR'])}, SR: {len(ALL_CARDS_BY_QUALITY['SR'])}, R: {len(ALL_CARDS_BY_QUALITY['R'])}, N: {len(ALL_CARDS_BY_QUALITY['N'])}).")
    try:
        if cur:
            _do(cur)
        else:
            with get_db() as conn:
                with conn.cursor() as c:
                    _do(c)
    except Exception as ex:
        print(f"[CARDS CACHE ERROR] {ex}")
    finally:
        added = supplement_cards_map_from_lua(
            os.path.dirname(os.path.abspath(__file__)),
            ALL_CARDS_MAP,
            ALL_CARDS_BY_QUALITY,
            ALL_SR_AND_BELOW_CARDS,
            ALL_CARD_MAX_COUNTS,
        )
        if added:
            print(f"[WEB SERVER] Supplemented {added} missing cards into cache from Lua data.")

try:
    load_all_shop_data()
    init_global_cards_cache()
    load_pack_mappings()
    load_skin_catalog()
except Exception as ex:
    print(f"[STARTUP SHOP INIT WARN] {ex}")

CANONICAL_LEVELS = [
    # Difficulty 1 (40 levels, 10 chapters x 4)
    10101, 10102, 10103, 10104,
    10201, 10202, 10203, 10204,
    10301, 10302, 10303, 10304,
    10401, 10402, 10403, 10404,
    10501, 10502, 10503, 10504,
    10601, 10602, 10603, 10604,
    10701, 10702, 10703, 10704,
    10801, 10802, 10803, 10804,
    10901, 10902, 10903, 10904,
    11001, 11002, 11003, 11004,
    # Difficulty 2 (40 levels)
    20101, 20102, 20103, 20104,
    20201, 20202, 20203, 20204,
    20301, 20302, 20303, 20304,
    20401, 20402, 20403, 20404,
    20501, 20502, 20503, 20504,
    20601, 20602, 20603, 20604,
    20701, 20702, 20703, 20704,
    20801, 20802, 20803, 20804,
    20901, 20902, 20903, 20904,
    21001, 21002, 21003, 21004,
    # Difficulty 3 (40 levels)
    30101, 30102, 30103, 30104,
    30201, 30202, 30203, 30204,
    30301, 30302, 30303, 30304,
    30401, 30402, 30403, 30404,
    30501, 30502, 30503, 30504,
    30601, 30602, 30603, 30604,
    30701, 30702, 30703, 30704,
    30801, 30802, 30803, 30804,
    30901, 30902, 30903, 30904,
    31001, 31002, 31003, 31004,
]

def get_next_level(level_id):
    if level_id in CANONICAL_LEVELS:
        idx = CANONICAL_LEVELS.index(level_id)
        if idx + 1 < len(CANONICAL_LEVELS):
            return CANONICAL_LEVELS[idx + 1]
    return level_id + 1


CHAR_PACKAGE_KEYWORDS = {
    # Mutoh Yugi (ID 3)
    3: ['Phù Thủy Áo Đen', 'Kuriboh', 'Hiệp Sĩ'],
    10301: ['Phù Thủy Áo Đen', 'Kuriboh', 'Hiệp Sĩ'],
    10302: ['Phù Thủy Áo Đen', 'Kuriboh', 'Hiệp Sĩ'],
    10303: ['Phù Thủy Áo Đen', 'Kuriboh', 'Hiệp Sĩ'],
    # Seto Kaiba (ID 2)
    2: ['Mắt Xanh', 'Rồng Khổng Lồ Felgrand', 'Ác Ma'],
    10201: ['Mắt Xanh', 'Rồng Khổng Lồ Felgrand', 'Ác Ma'],
    10202: ['Mắt Xanh', 'Rồng Khổng Lồ Felgrand', 'Ác Ma'],
    10203: ['Mắt Xanh', 'Rồng Khổng Lồ Felgrand', 'Ác Ma'],
    # Joey Wheeler (ID 5)
    5: ['Mắt Đỏ', 'Chiến Thần Bujin'],
    10501: ['Mắt Đỏ', 'Chiến Thần Bujin'],
    10502: ['Mắt Đỏ', 'Chiến Thần Bujin'],
    10503: ['Mắt Đỏ', 'Chiến Thần Bujin'],
    # Mai Valentine (ID 4)
    4: ['Amazoness', 'Gió Lốc Windwitch'],
    10401: ['Amazoness', 'Gió Lốc Windwitch'],
    10402: ['Amazoness', 'Gió Lốc Windwitch'],
    10403: ['Amazoness', 'Gió Lốc Windwitch'],
    # Jaden Yuki (ID 15)
    15: ['Anh Hùng Nguyên Tố'],
    11501: ['Anh Hùng Nguyên Tố'],
    11502: ['Anh Hùng Nguyên Tố'],
    11503: ['Anh Hùng Nguyên Tố'],
    # Yusei Fudo (ID 16)
    16: ['Phế Liệu Sắt', 'Công Nghệ TG'],
    11601: ['Phế Liệu Sắt', 'Công Nghệ TG'],
    11602: ['Phế Liệu Sắt', 'Công Nghệ TG'],
    11603: ['Phế Liệu Sắt', 'Công Nghệ TG'],
    # Weevil Haga (ID 7)
    7: ['Bọ Cánh Cứng Inzektor'],
    10701: ['Bọ Cánh Cứng Inzektor'],
    # Rex Raptor (ID 10)
    10: ['Khủng Long Cơ Xảo'],
    11001: ['Khủng Long Cơ Xảo'],
    # Bonz (ID 8)
    8: ['Vampire', 'Ghostrick', 'Búp Bê Bóng Đêm Shaddoll'],
    10801: ['Vampire', 'Ghostrick', 'Búp Bê Bóng Đêm Shaddoll'],
    # Mako Tsunami (ID 9)
    9: ['Công Chúa Biển Marincess', 'Công Chúa Biển', 'Kết Giới Băng'],
    10901: ['Công Chúa Biển Marincess', 'Công Chúa Biển', 'Kết Giới Băng'],
    # Marik Ishtar (ID 18)
    18: ['Lửa Vĩnh Cửu Infernity', 'Thiên Thần Sa Ngã'],
    11801: ['Lửa Vĩnh Cửu Infernity', 'Thiên Thần Sa Ngã'],
    # Alexis Rhodes (ID 17)
    17: ['Bánh Ngọt Madolche'],
    11701: ['Bánh Ngọt Madolche'],
    # Pegasus (ID 11)
    11: ['No.', 'Bất Tri Hỏa Shiranui'],
    11101: ['No.', 'Bất Tri Hỏa Shiranui'],
    # Bandit Keith (ID 14)
    14: ['Siêu Trọng Kiếm Sĩ', 'Quái Thú Huy Hiệu'],
    11401: ['Siêu Trọng Kiếm Sĩ', 'Quái Thú Huy Hiệu'],
    # Akiza Izinski (ID 19)
    19: ['Hoa Trát Flower Cardian'],
    11901: ['Hoa Trát Flower Cardian']
}

LIYA_PACKAGE_KEYWORDS = {
    1: ['Địa Đáy Subterror', 'Khủng Long Cơ Xảo', 'Jurrac'],
    2: ['Chim Săn Mồi Raidraptor', 'Lông Đen Blackwing'],
    3: ['Xúc Xắc Speedroid', 'Phù Thủy Gió', 'Gusto'],
    4: ['Rồng Điện Tử', 'Điện Tử Cyber', 'Thiên Thần Điện Tử', 'Điện Tử Bóng Tối'],
    5: ['Toon', 'Rối Cơ Khí Gimmick', 'Con Rối Puppet', 'Ojama'],
    6: ['Chiến Thần Bujin', 'Tam Quốc', 'Quyền Thủ Lửa'],
    7: ['Đế Vương', 'Cơ Khí Cổ Đại', 'Barbaros'],
    8: ['Hỏa Thú Luân Hồi', 'Luyện Ngục Void', 'Vua Lửa', 'Thú Vua Lửa'],
    9: ['Hiệp Sĩ', 'Kiếm Sĩ X', 'Chiến Binh Hỗn Độn'],
    10: ['Ngân Hà Galaxy', 'Photon', 'Quang Ba Cipher'],
    11: ['Di Sản Tinh Tú', 'Triệu Hồi Thú Invoked', 'Orcus'],
    12: ['Lục Vũ Chúng', 'Lửa Tím Shien'],
    13: ['Búp Bê Bóng Đêm Shaddoll', 'Ghostrick', 'Vampire'],
    14: ['DDD', 'Dị Thứ Nguyên DD', 'DD', 'Khế Ước Tối'],
    15: ['Cơ Giáp Machina', 'Cơ Xảo Karakuri', 'Đoàn Tàu', 'Biến Hình Morphtronic'],
    16: ['Hoa Tuyết Rikka', 'Hương Thơm', 'Hoa Hồng', 'Hài Cốt'],
    17: ['Áo Giáp Bóng Đêm Nekroz', 'Kết Giới Băng', 'Ác Quỷ Nghi Thức'],
    18: ['hầu gái nửa rồng', 'Nòng Súng Borrel', 'Rồng Sấm Sét', 'Rồng Lửa Đỏ'],
    19: ['Ngôi sao lừa đảo', 'Công Chúa Cổ Tích', 'Cô Gái Vận Mệnh'],
    20: ['Bụi Sao', 'Rồng Bụi Sao', 'Cực Tinh Nordic', 'Cực Thần Aesir', 'Cộng Hưởng Resonator']
}

# 2 distinct GR cards per Liya pack, distributed across all 20 packs
LIYA_PACKAGE_GR = {
    1: [10270, 10293], # Osiris, Người lính Titan
    2: [10304, 10305], # ảo tưởng sai lầm, Mã thông báo ảo ảnh
    3: [10306, 10307], # Con rối ảo ảnh, lời tiên tri sai
    4: [10308, 10407], # Tinh thần nguyền rủa, Tà Thần Thần Hóa Thân
    5: [10446, 10639], # ông già satan, Ma Vương Rabiel
    6: [10763, 10790], # Dực Thần Long Ra, Harmon Hoàng đế sấm sét
    7: [10895, 10896], # Harakti Thần sáng tạo ánh sáng, Rồng hình cầu
    8: [10902, 10967], # Uriah ngọn lửa thần thánh, Triệu hồi thần bóng tối
    9: [10969, 11083], # Sức mạnh bí ẩn EX Ánh Sáng, Sức mạnh bí ẩn EX Bóng Tối
    10: [11145, 11225], # Đọa Thiên Sứ Athena, Phù Thủy bóng tối Mahad
    11: [11308, 11338], # Phù Thủy tập sự tưởng tượng, Nữ Phù Thủy Mana
    12: [11365, 11513], # Vua Mắt Đỏ, Đọa Thiên Sứ Ixchel
    13: [11662, 11695], # Phá Hoại Long Thần Gandora, Bất Tử Điểu Ra
    14: [11853, 11934], # Thiên Long của Osiris, Lời Tiên Tri Hư Ảo
    15: [12006, 12142], # Thần Viêm Ma Hoàng Uria, Hiện thân của ác thần
    16: [12181, 20142], # Kuriboh Tái Sinh, rũ bỏ
    17: [20233, 20352], # Cú đấm thần thánh, Ngôi mộ vị thần ràng buộc
    18: [20549, 20551], # Nghi thức kết hợp mắt đỏ, Sự kết hợp mắt đỏ thực sự
    19: [20552, 20566], # Nghi lễ mắt đỏ thực sự, Excalibur Thánh Kiếm
    20: [20641, 20711]  # Cánh đồng Xunfeng, quạt lông vũ Harpy
}

# Thematic GR cards for character packs
CHAR_PACKAGE_GR = {
    3: [30383, 20742], # Yugi: linh hồn vĩnh cửu, Tủ vàng kín
    2: [40250, 20779], # Kaiba: Rồng bạc mắt xanh, khổng lồ
    5: [20551, 11365], # Joey: Sự kết hợp mắt đỏ, Vua Mắt Đỏ
    15: [40336, 21046], # Jaden: Tinh Vân Xinyuxia, kết hợp anh hùng
    11201: [40336, 21046],
    11210: [40336, 21046],
    11250: [40336, 21046],
    12: [40336, 21046],
    18: [11513, 21100], # Marik: Đọa Thiên Sứ Ixchel, Sự bố thí thiên thần
    16: [20778],        # Yusei: Người thu giữ linh hồn
    8: [10407],         # Bonz: Tà Thần Thần Hóa Thân
    11: [10763]         # Pegasus: Dực Thần Long Ra
}

def resolve_pack_cards(pkg_num, req_pool=None):
    cards = []
    # 1. Custom 60+ pack mappings always take precedence
    if pkg_num in SERVER_CHAR_CARDS_MAP:
        cards = SERVER_CHAR_CARDS_MAP[pkg_num]
    elif pkg_num in SERVER_LIYA_CARDS_MAP:
        cards = SERVER_LIYA_CARDS_MAP[pkg_num]
    elif pkg_num in SERVER_EXTRA_CARDS_MAP:
        cards = SERVER_EXTRA_CARDS_MAP[pkg_num]
    elif pkg_num in SERVER_EXPANSION_CARDS_MAP:
        cards = SERVER_EXPANSION_CARDS_MAP[pkg_num]
    elif pkg_num in SERVER_FAIRY_HERO_CARDS_MAP:
        cards = SERVER_FAIRY_HERO_CARDS_MAP[pkg_num]
    elif 10201 <= pkg_num <= 12150:
        base_val = ((pkg_num - 10000) // 100) * 100 + 10001
        cards = SERVER_CHAR_CARDS_MAP.get(pkg_num) or SERVER_CHAR_CARDS_MAP.get(base_val) or []
    elif 101001 <= pkg_num <= 120050:
        prefix = (pkg_num // 1000) * 1000
        base_val = prefix + 10
        cards = SERVER_LIYA_CARDS_MAP.get(pkg_num) or SERVER_LIYA_CARDS_MAP.get(base_val) or []
    elif 121001 <= pkg_num <= 174050:
        prefix = (pkg_num // 1000) * 1000
        base_val = prefix + 10
        cards = SERVER_EXTRA_CARDS_MAP.get(pkg_num) or SERVER_EXTRA_CARDS_MAP.get(base_val) or []
    elif 181001 <= pkg_num <= 210050:
        prefix = (pkg_num // 1000) * 1000
        base_val = prefix + 10
        cards = SERVER_EXPANSION_CARDS_MAP.get(pkg_num) or SERVER_EXPANSION_CARDS_MAP.get(base_val) or []
    elif 221001 <= pkg_num <= 236050:
        prefix = (pkg_num // 1000) * 1000
        base_val = prefix + 10
        cards = SERVER_FAIRY_HERO_CARDS_MAP.get(pkg_num) or SERVER_FAIRY_HERO_CARDS_MAP.get(base_val) or []

    # 2. Fallback to client req_pool if no server mapping found
    if not cards and req_pool and len(req_pool) > 0:
        cards = req_pool

    return [int(x) for x in cards if int(x) in ALL_CARDS_MAP and int(x) not in UNRELEASED_PVZ_CARD_IDS and int(x) not in NON_PACK_EXCLUSIVE_CARD_IDS]

def execute_pack_lottery(pkg_num, total_cards, user_pity, req_pool, user_acc, broadcast_fn=None, user_tru_tien_pity=0, user_gr_pity=None, owned_counts=None):
    curr_gr_pity = int(user_gr_pity if user_gr_pity is not None else (user_tru_tien_pity or 0))
    running_counts = {int(k): int(v or 0) for k, v in (owned_counts or {}).items()}
    fairy_hero = resolve_fairy_hero_series(pkg_num, SERVER_FAIRY_HERO_CARDS_MAP)
    if fairy_hero:
        series_name = fairy_hero['series_name']
        gr_pool = fairy_hero['gr_pool']
        ur_pool = fairy_hero['ur_pool']
        sr_pool = fairy_hero['sr_pool']
        r_pool = fairy_hero['r_pool']
        n_pool = fairy_hero['n_pool']

        cards_won = []
        has_ur = False
        packs = max(1, (total_cards + 2) // 3)

        if total_cards >= 150:
            target_ur_count = compute_fairy_hero_ur_target(packs, total_cards)
            all_indices = list(range(total_cards))
            random.shuffle(all_indices)
            ur_indices = set(all_indices[:target_ur_count])

            for p_idx in range(packs):
                if gr_pool:
                    curr_gr_pity += 1
                force_gr_in_pack = has_eligible_in_pool(gr_pool, running_counts, ALL_CARDS_MAP, max_counts_map=ALL_CARD_MAX_COUNTS) and (curr_gr_pity >= 1500)
                card_base_idx = p_idx * 3
                gr_offset = random.randint(0, 2) if force_gr_in_pack else -1

                for offset in range(3):
                    card_idx = card_base_idx + offset
                    if card_idx >= total_cards:
                        break

                    roll = random.random()
                    if gr_pool and ((force_gr_in_pack and offset == gr_offset) or (roll < 0.000005)):
                        target_quality, picked_cid = pick_fairy_gr_or_fallback(
                            gr_pool, ur_pool, sr_pool, r_pool, n_pool,
                            running_counts, ALL_CARDS_MAP, max_counts_map=ALL_CARD_MAX_COUNTS
                        )
                        if target_quality == 'GR':
                            curr_gr_pity = 0
                            force_gr_in_pack = False
                        elif target_quality == 'UR':
                            has_ur = True
                    elif card_idx in ur_indices:
                        target_quality, picked_cid = pick_fairy_ur_or_gr(
                            ur_pool, gr_pool, sr_pool, r_pool, n_pool,
                            running_counts, ALL_CARDS_MAP, max_counts_map=ALL_CARD_MAX_COUNTS
                        )
                        if target_quality == 'GR':
                            curr_gr_pity = 0
                            force_gr_in_pack = False
                            has_ur = True
                        elif target_quality == 'UR':
                            has_ur = True
                    else:
                        target_quality, picked_cid = pick_fairy_non_ur_fallback(sr_pool, r_pool, n_pool)

                    picked = ALL_CARDS_MAP.get(picked_cid) or ALL_CARDS_MAP[10001]
                    cid = picked['id']
                    cname = picked['name']
                    cquality = picked['quality']
                    running_counts[cid] = running_counts.get(cid, 0) + 1

                    if cquality == 'GR':
                        curr_gr_pity = 0
                    cards_won.append({"info_id": cid, "num": 1, "name": cname, "quality": cquality})
            user_pity = 0.0
            return cards_won, user_pity, curr_gr_pity, has_ur
        else:
            ur_count_this_batch = 0
            for p_idx in range(packs):
                if gr_pool:
                    curr_gr_pity += 1
                force_gr_in_pack = has_eligible_in_pool(gr_pool, running_counts, ALL_CARDS_MAP, max_counts_map=ALL_CARD_MAX_COUNTS) and (curr_gr_pity >= 1500)
                card_base_idx = p_idx * 3
                gr_offset = random.randint(0, 2) if force_gr_in_pack else -1

                for offset in range(3):
                    card_idx = card_base_idx + offset
                    if card_idx >= total_cards:
                        break

                    user_pity += (1.0 / 3.0)
                    force_ur = (round(user_pity, 6) >= 50.0) and ((not has_ur) or packs > 50)
                    roll = random.random()

                    if gr_pool and ((force_gr_in_pack and offset == gr_offset) or (roll < 0.000005)):
                        target_quality, picked_cid = pick_fairy_gr_or_fallback(
                            gr_pool, ur_pool, sr_pool, r_pool, n_pool,
                            running_counts, ALL_CARDS_MAP, max_counts_map=ALL_CARD_MAX_COUNTS
                        )
                        if target_quality == 'GR':
                            curr_gr_pity = 0
                            force_gr_in_pack = False
                        elif target_quality == 'UR':
                            has_ur = True
                            ur_count_this_batch += 1
                            user_pity = 0.0
                    elif force_ur or (roll < 0.010 and ur_count_this_batch < 2):
                        target_quality, picked_cid = pick_fairy_ur_or_gr(
                            ur_pool, gr_pool, sr_pool, r_pool, n_pool,
                            running_counts, ALL_CARDS_MAP, max_counts_map=ALL_CARD_MAX_COUNTS
                        )
                        if target_quality == 'GR':
                            curr_gr_pity = 0
                            force_gr_in_pack = False
                            has_ur = True
                            ur_count_this_batch += 1
                            user_pity = 0.0
                        elif target_quality == 'UR':
                            has_ur = True
                            ur_count_this_batch += 1
                            user_pity = 0.0
                    else:
                        target_quality, picked_cid = pick_fairy_non_ur_fallback(sr_pool, r_pool, n_pool)

                    if round(user_pity, 6) >= 50.0:
                        user_pity = 0.0

                    picked = ALL_CARDS_MAP.get(picked_cid) or ALL_CARDS_MAP[10001]
                    cid = picked['id']
                    cname = picked['name']
                    cquality = picked['quality']
                    running_counts[cid] = running_counts.get(cid, 0) + 1

                    if cquality == 'GR':
                        curr_gr_pity = 0
                    cards_won.append({"info_id": cid, "num": 1, "name": cname, "quality": cquality})
            return cards_won, user_pity, curr_gr_pity, has_ur

    # Determine base package ID for quality pools
    base_pkg_val = None
    if pkg_num in PACK_QUALITY_DISTRIBUTION:
        base_pkg_val = pkg_num
    elif 10201 <= pkg_num <= 12150:
        c_base = ((pkg_num - 10000) // 100) * 100 + 10001
        if c_base in PACK_QUALITY_DISTRIBUTION: base_pkg_val = c_base
    elif 101001 <= pkg_num <= 210050:
        prefix = (pkg_num // 1000) * 1000
        l_base = prefix + 10
        if l_base in PACK_QUALITY_DISTRIBUTION: base_pkg_val = l_base
    elif 1 <= pkg_num <= 54:
        c_val = 10100 + pkg_num * 100 + 1
        l_val = 100000 + pkg_num * 1000 + 10
        e_val = 120000 + pkg_num * 1000 + 10
        ex_val = 180000 + pkg_num * 1000 + 10
        if c_val in PACK_QUALITY_DISTRIBUTION: base_pkg_val = c_val
        elif l_val in PACK_QUALITY_DISTRIBUTION: base_pkg_val = l_val
        elif e_val in PACK_QUALITY_DISTRIBUTION: base_pkg_val = e_val
        elif ex_val in PACK_QUALITY_DISTRIBUTION: base_pkg_val = ex_val

    q_pools = None
    if base_pkg_val and base_pkg_val in PACK_QUALITY_DISTRIBUTION:
        q_pools = {k: list(v) for k, v in PACK_QUALITY_DISTRIBUTION[base_pkg_val].items()}

    pack_cids = resolve_pack_cards(pkg_num, req_pool)
    if not q_pools:
        q_pools = {'HR': [], 'GR': [], 'UR_ANCIENT': [], 'UR': [], 'SR': [], 'R': [], 'N': []}
        for cid in pack_cids:
            c = ALL_CARDS_MAP.get(cid)
            if c:
                cq = (c.get('quality') or 'N').upper()
                if cq == 'HR': q_pools['HR'].append(cid)
                elif cq == 'GR': q_pools['GR'].append(cid)
                elif cid in ANCIENT_CARD_IDS: q_pools['UR_ANCIENT'].append(cid)
                elif cq == 'UR': q_pools['UR'].append(cid)
                elif cq == 'SR': q_pools['SR'].append(cid)
                elif cq == 'R': q_pools['R'].append(cid)
                else: q_pools['N'].append(cid)
    else:
        # Sync any newly mapped cards into q_pools so they are never missed
        existing_cids = set()
        for qk, qv in q_pools.items():
            existing_cids.update(qv)
        for cid in pack_cids:
            if cid not in existing_cids and cid in ALL_CARDS_MAP:
                c = ALL_CARDS_MAP[cid]
                cq = (c.get('quality') or 'N').upper()
                if cq == 'GR': q_pools.setdefault('GR', []).append(cid)
                elif cid in ANCIENT_CARD_IDS: q_pools.setdefault('UR_ANCIENT', []).append(cid)
                elif cq in ('HR', 'UR', 'SR', 'R', 'N'): q_pools.setdefault(cq, []).append(cid)
                else: q_pools.setdefault('N', []).append(cid)
                existing_cids.add(cid)

    # Collect all valid card IDs in this pack for ultimate fallback
    all_pack_cids = []
    for qk in ['HR', 'GR', 'UR_ANCIENT', 'UR', 'SR', 'R', 'N']:
        for cid in q_pools.get(qk, []):
            if cid in ALL_CARDS_MAP and cid not in all_pack_cids:
                all_pack_cids.append(cid)

    # Chỉ rút thẻ GR từ bể thẻ riêng của gói đó (Đã loại bỏ Ưu tiên 2 - Fallback toàn cục)
    pack_gr_pool = [cid for cid in q_pools.get('GR', []) if cid in ALL_CARDS_MAP]
    has_gr = bool(pack_gr_pool)

    cards_won = []
    has_ur = False
    packs = max(1, (total_cards + 2) // 3)

    for p_idx in range(packs):
        curr_gr_pity += 1
        has_eligible_gr = has_eligible_in_pool(pack_gr_pool, running_counts, ALL_CARDS_MAP, max_counts_map=ALL_CARD_MAX_COUNTS)
        force_gr_in_pack = (curr_gr_pity >= 1500) and has_eligible_gr
        gr_offset = random.randint(0, 2) if force_gr_in_pack else -1
        card_base_idx = p_idx * 3

        for offset in range(3):
            card_idx = card_base_idx + offset
            if card_idx >= total_cards:
                break

            user_pity += (1.0 / 3.0)
            force_ur = (round(user_pity, 6) >= 50.0) and ((not has_ur) or packs > 50)
            
            roll = random.random()
            # Exact drop rates:
            # GR: force pity >= 1000 OR natural 0.0005% (0.000005)
            # UR Di tích cổ: 0.5% (0.005000)
            # UR thường: 2% (0.020000)
            # SR: 5% (0.050000)
            # R: 40% (0.400000)
            # N: 50% + remainder (~0.524995)
            can_drop_gr = has_gr and has_eligible_in_pool(pack_gr_pool, running_counts, ALL_CARDS_MAP, max_counts_map=ALL_CARD_MAX_COUNTS)
            if (force_gr_in_pack and offset == gr_offset) or (can_drop_gr and roll < 0.000005):
                target_quality = 'GR'
                curr_gr_pity = 0
                force_gr_in_pack = False
            elif force_ur:
                target_quality = 'UR'
            elif roll < 0.005005:
                target_quality = 'UR_ANCIENT'
            elif roll < 0.025005:
                target_quality = 'UR'
            elif roll < 0.075005:
                target_quality = 'SR'
            elif roll < 0.475005:
                target_quality = 'R'
            else:
                target_quality = 'N'

            picked_cid = None
            if target_quality in ('UR', 'UR_ANCIENT'):
                ur_order = ('UR_ANCIENT', 'UR') if target_quality == 'UR_ANCIENT' else ('UR', 'UR_ANCIENT')
                picked_cid = pick_eligible_from_pools([q_pools.get(qk) for qk in ur_order], running_counts, ALL_CARDS_MAP, max_counts_map=ALL_CARD_MAX_COUNTS)
                if picked_cid is None and pack_gr_pool:
                    picked_cid = pick_gr_card(pack_gr_pool, running_counts, ALL_CARDS_MAP, max_counts_map=ALL_CARD_MAX_COUNTS)
                    if picked_cid is not None:
                        target_quality = 'GR'
                        has_ur = True
                        curr_gr_pity = 0
                        force_gr_in_pack = False

            if picked_cid is None:
                order = QUALITY_FALLBACK_ORDER.get(target_quality, ('N', 'R', 'SR', 'UR', 'UR_ANCIENT'))
                candidate_pools = [q_pools.get(qk) for qk in order] + [all_pack_cids]
                picked_cid = pick_eligible_from_pools(candidate_pools, running_counts, ALL_CARDS_MAP, max_counts_map=ALL_CARD_MAX_COUNTS)

            if not picked_cid and all_pack_cids:
                non_gr_fallback = [c for c in all_pack_cids if ALL_CARDS_MAP.get(c, {}).get('quality') not in ('GR', 'HR')]
                picked_cid = random.choice(non_gr_fallback or all_pack_cids)

            if picked_cid:
                picked = ALL_CARDS_MAP.get(picked_cid)
            else:
                sellable_pool = [v for k, v in ALL_CARDS_MAP.items() if k not in UNRELEASED_PVZ_CARD_IDS and k not in NON_PACK_EXCLUSIVE_CARD_IDS]
                picked = random.choice(sellable_pool or list(ALL_CARDS_MAP.values()))
            cid = picked['id']
            cname = picked['name']
            cquality = picked['quality']
            running_counts[cid] = running_counts.get(cid, 0) + 1

            # Check for ancient UR or GR pity reset (GR pull global broadcasts disabled)
            is_ancient_ur = (cid in ANCIENT_CARD_IDS) or (target_quality == 'UR_ANCIENT' and cquality == 'UR')
            if cquality in ('GR', 'HR') or is_ancient_ur or cquality == 'UR':
                user_pity = 0.0
                if cquality == 'UR':
                    has_ur = True
                if cquality == 'GR':
                    curr_gr_pity = 0

            if round(user_pity, 6) >= 50.0:
                user_pity = 0.0

            cards_won.append({"info_id": cid, "num": 1, "name": cname, "quality": cquality})

    return cards_won, user_pity, curr_gr_pity, has_ur


SERVERS = [
    {
        "id": 1,
        "name": 'S1 - Yugihlor - trading "Nạp" game',
        "host": "127.0.0.1:9191",
        "status": 1,
        "is_new": 1,
        "is_recommend": 1,
        "no_card_shop": False,
        "full_cards": False,
        "classic_pool": False
    },
    {
        "id": 2,
        "name": "S2 - Đấu Trường Hải Mã",
        "host": "127.0.0.1:9191",
        "status": 1,
        "is_new": 1,
        "is_recommend": 0,
        "no_card_shop": True,
        "full_cards": True,
        "classic_pool": True
    }
]

# Database functions
def calc_account_reputation(reputation, updated_at, now=None):
    if now is None:
        now = int(time.time())
    try:
        rep = int(reputation if reputation is not None else 50)
    except:
        rep = 50
    try:
        up = int(updated_at if updated_at is not None else now)
    except:
        up = now
    if up <= 0:
        up = now

    if rep >= 55:
        return 55, now

    elapsed = max(0, now - up)
    add_points = elapsed // 900  # 15 minutes = 900 seconds
    if add_points > 0:
        new_rep = min(55, rep + add_points)
        if new_rep >= 55:
            new_up = now
        else:
            new_up = up + add_points * 900
        return new_rep, new_up
    return rep, up

INTER_CROWN_IDS = (7201, 7202, 7203)

def resolve_crown_info(props_map=None, gold_cup=0, silver_cup=0, bronze_cup=0):
    """Resolve active crown (info_id, num), prioritizing inter-server crowns (7201..7203) over gold/silver/bronze_cup."""
    pmap = props_map or {}
    for cid in INTER_CROWN_IDS:
        cnt = int(pmap.get(cid) or pmap.get(str(cid)) or 0)
        if cnt > 0:
            return cid, cnt
    gc = int(gold_cup or 0)
    sc = int(silver_cup or 0)
    bc = int(bronze_cup or 0)
    if gc > 0:
        return 7204, gc
    if sc > 0:
        return 7205, sc
    if bc > 0:
        return 7206, bc
    return 0, 0

def fetch_inter_crowns_map(cur, account_ids):
    """Batch-fetch inter-server crowns (7201..7203) from user_props for given account IDs."""
    ids = [int(x) for x in set(account_ids or []) if x]
    if not ids:
        return {}
    placeholders = ','.join(['%s'] * len(ids))
    cur.execute(
        f"SELECT account_id, prop_id, count FROM user_props WHERE prop_id IN (7201, 7202, 7203) AND count > 0 AND account_id IN ({placeholders})",
        tuple(ids),
    )
    out = {}
    for r in cur.fetchall():
        aid = int(r['account_id'])
        out.setdefault(aid, {})[int(r['prop_id'])] = int(r['count'])
    return out

def authenticate_account(username, password):
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT * FROM accounts WHERE username = %s", (username,))
            acc = cur.fetchone()
            if not acc:
                return None, "Tài khoản không tồn tại!"
            if acc.get('status', 1) == 0:
                return None, "Tài khoản của bạn đã bị khóa vĩnh viễn do vi phạm quy định trò chơi!"
            
            hashed = hashlib.sha256(password.encode('utf-8')).hexdigest()
            if acc['password'] == password or acc['password'] == hashed:
                cur.execute("UPDATE accounts SET last_login = NOW() WHERE id = %s", (acc['id'],))
                acc_clean = dict(acc)
                acc_clean.pop('password', None)
                acc_clean['character_id'] = acc_clean.get('character_id', 3) or 3
                acc_clean['avatar'] = acc_clean.get('avatar', 301) or 301
                acc_clean['gold_cup'] = acc_clean.get('gold_cup', 0) or 0
                acc_clean['silver_cup'] = acc_clean.get('silver_cup', 0) or 0
                acc_clean['bronze_cup'] = acc_clean.get('bronze_cup', 0) or 0

                # Calc reputation regen (1 point / 15 mins, max 55)
                cur_rep, cur_rep_time = calc_account_reputation(acc.get('reputation', 50), acc.get('reputation_updated_at', 0))
                if cur_rep != acc.get('reputation') or cur_rep_time != acc.get('reputation_updated_at'):
                    cur.execute("UPDATE accounts SET reputation = %s, reputation_updated_at = %s WHERE id = %s", (cur_rep, cur_rep_time, acc['id']))
                acc_clean['reputation'] = cur_rep
                acc_clean['reputation_updated_at'] = cur_rep_time
                acc_clean['next_reputation_in'] = 0 if cur_rep >= 55 else max(0, 900 - (int(time.time()) - cur_rep_time))
                try:
                    cur.execute("SELECT prop_id, count FROM user_props WHERE account_id = %s", (acc['id'],))
                    props_rows = cur.fetchall()
                    acc_clean['props'] = {int(r['prop_id']): int(r['count']) for r in props_rows}
                except Exception as ep:
                    acc_clean['props'] = {}
                cid_cr, cnum_cr = resolve_crown_info(acc_clean['props'], acc_clean['gold_cup'], acc_clean['silver_cup'], acc_clean['bronze_cup'])
                acc_clean['crown_id'] = cid_cr
                acc_clean['crown_num'] = cnum_cr
                if acc_clean.get('last_login'): acc_clean['last_login'] = str(acc_clean['last_login'])
                if acc_clean.get('created_at'): acc_clean['created_at'] = str(acc_clean['created_at'])
                return acc_clean, "Đăng nhập thành công!"
            else:
                return None, "Mật khẩu không chính xác!"

def register_account(username, password, character_name=None):
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT id FROM accounts WHERE username = %s", (username,))
            if cur.fetchone():
                return None, "Tên tài khoản đã tồn tại!"
            
            if not character_name or character_name.strip() == "":
                character_name = f"Duelist_{username}"
            
            hashed = hashlib.sha256(password.encode('utf-8')).hexdigest()
            cur.execute("""
                INSERT INTO accounts (username, password, character_name, server, gold, gem, void_stone, purple_ticket, leya_ticket, level, exp, vip_level, trophy, character_id, avatar, gold_cup, silver_cup, bronze_cup, reputation, reputation_updated_at)
                VALUES (%s, %s, %s, 'S1 - Quyết Chiến Chi Thành', 500000, 50000, 1000, 50, 50, 1, 0, 1, 800, 3, 301, 0, 0, 0, 50, UNIX_TIMESTAMP())
            """, (username, hashed, character_name))
            acc_id = cur.lastrowid
            
            # Grant starter package: 25 monsters, 15 spells, 10 traps, 20 extra deck cards (non-GR/HR, exclude unreleased PVZ & exclusive non-pack cards)
            _excl_ids = ','.join(str(int(cid)) for cid in sorted(NON_PACK_EXCLUSIVE_CARD_IDS)) if NON_PACK_EXCLUSIVE_CARD_IDS else '0'
            cur.execute(f"SELECT id FROM card_monsters WHERE quality NOT IN ('GR', 'HR') AND COALESCE(LOWER(keyword), '') != 'pvz' AND id NOT IN ({_excl_ids}) ORDER BY RAND() LIMIT 25")
            monster_ids = [r['id'] if isinstance(r, dict) else r[0] for r in cur.fetchall()]

            cur.execute("SELECT id FROM card_spells WHERE quality NOT IN ('GR', 'HR') AND COALESCE(LOWER(keyword), '') != 'pvz' ORDER BY RAND() LIMIT 15")
            spell_ids = [r['id'] if isinstance(r, dict) else r[0] for r in cur.fetchall()]

            cur.execute("SELECT id FROM card_traps WHERE quality NOT IN ('GR', 'HR') AND COALESCE(LOWER(keyword), '') != 'pvz' ORDER BY RAND() LIMIT 10")
            trap_ids = [r['id'] if isinstance(r, dict) else r[0] for r in cur.fetchall()]

            cur.execute(f"SELECT id FROM card_extra WHERE quality NOT IN ('GR', 'HR') AND COALESCE(LOWER(keyword), '') != 'pvz' AND id NOT IN ({_excl_ids}) ORDER BY RAND() LIMIT 20")
            extra_ids = [r['id'] if isinstance(r, dict) else r[0] for r in cur.fetchall()]

            main_deck = monster_ids + spell_ids + trap_ids
            starter_cards = [(acc_id, cid, 1) for cid in (main_deck + extra_ids)]
            cur.executemany("INSERT INTO user_cards (account_id, card_id, count) VALUES (%s, %s, %s)", starter_cards)

            # Grant starter decks 1, 2, 3 so player can immediately duel and dark troop check passes
            main_json = json.dumps(main_deck)
            extra_json = json.dumps(extra_ids)
            starter_decks = [
                (acc_id, 1, 'Bộ Bài Tân Thủ', main_json, extra_json, 1),
                (acc_id, 2, 'Bộ Bài 2', main_json, extra_json, 0),
                (acc_id, 3, 'Bộ Bài 3', main_json, extra_json, 0)
            ]
            for d in starter_decks:
                cur.execute("INSERT INTO user_decks (account_id, deck_slot, deck_name, cards, extra_cards, is_active) VALUES (%s, %s, %s, %s, %s, %s)", d)
            
            cur.execute("SELECT * FROM accounts WHERE id = %s", (acc_id,))
            acc = cur.fetchone()
            acc_clean = dict(acc)
            acc_clean.pop('password', None)
            if acc_clean.get('last_login'): acc_clean['last_login'] = str(acc_clean['last_login'])
            if acc_clean.get('created_at'): acc_clean['created_at'] = str(acc_clean['created_at'])
            return acc_clean, "Đăng ký thành công!"

_playerLevelupExp = [
    0, 100, 250, 450, 700, 1000, 1350, 1750, 2200, 2700,
    3250, 3900, 4650, 5500, 6450, 7500, 9060, 10820, 12770, 14920,
    17290, 19900, 22760, 25880, 29280, 33000, 37060, 41480, 46280, 51480,
    57100, 63160, 69680, 76680, 84180, 92200, 100760, 109880, 119580, 129880,
    140800, 152360, 164580, 177480, 191080, 205400, 220460, 236280, 252880, 270280
]

def calc_level(exp):
    lvl = 1
    for i, req in enumerate(_playerLevelupExp):
        if exp >= req:
            lvl = i + 1
        else:
            break
    return max(1, min(lvl, len(_playerLevelupExp)))

def get_player_full_data(account_id, server_id=1):
    srv_id = normalize_server_id(server_id)
    with get_dual_db(srv_id) as (conn, srv_conn):
        cur = conn.cursor()
        srv_cur = cur if srv_conn is conn else srv_conn.cursor()
        try:
            cur.execute("SELECT * FROM accounts WHERE id = %s", (account_id,))
            acc = cur.fetchone()
            if not acc or acc.get('status', 1) == 0:
                return None

            acc_clean = dict(acc)
            acc_clean.pop('password', None)
            acc_clean['character_id'] = int(acc.get('character_id') or 3)
            acc_clean['avatar'] = int(acc.get('avatar') or (acc_clean['character_id'] * 100 + 1))
            acc_clean['trophy'] = acc['trophy'] if acc.get('trophy') is not None else 800
            if acc_clean.get('last_login'): acc_clean['last_login'] = str(acc_clean['last_login'])
            if acc_clean.get('created_at'): acc_clean['created_at'] = str(acc_clean['created_at'])

            cur.execute("""
                SELECT um.union_id, um.title AS union_title, u.name AS union_name, u.avatar AS union_avatar, u.tag AS union_tag
                FROM union_members um
                JOIN unions u ON um.union_id = u.id
                WHERE um.account_id = %s
            """, (account_id,))
            um_row = cur.fetchone()
            if um_row:
                acc_clean['union_id'] = um_row['union_id']
                acc_clean['union_title'] = um_row['union_title']
                acc_clean['union_name'] = um_row['union_name']
                acc_clean['union_avatar'] = um_row['union_avatar']
                acc_clean['union_tag'] = um_row['union_tag']
            else:
                acc_clean['union_id'] = 0
                acc_clean['union_title'] = 0
                acc_clean['union_name'] = ''
                acc_clean['union_avatar'] = 0
                acc_clean['union_tag'] = ''

            # Check / seed user_levels (per-server: difficulties 1..4)
            srv_cur.execute("SELECT difficulty, cur_level, max_level FROM user_levels WHERE account_id = %s ORDER BY difficulty", (account_id,))
            levels_raw = srv_cur.fetchall()
            if not levels_raw:
                default_levels = [(1, 10101, 10101), (2, 20101, 20101), (3, 30101, 30101), (4, 40101, 40101)]
                for diff, cur_lvl, max_lvl in default_levels:
                    srv_cur.execute("INSERT IGNORE INTO user_levels (account_id, difficulty, cur_level, max_level) VALUES (%s, %s, %s, %s)",
                                    (account_id, diff, cur_lvl, max_lvl))
                levels_raw = [{'difficulty': d[0], 'cur_level': d[1], 'max_level': d[2]} for d in default_levels]
            cur_levels = [d['cur_level'] for d in levels_raw]

            if srv_id == SERVER_2_ID:
                cards = ensure_s2_full_cards(srv_cur, account_id)
                ensure_s2_starter_decks(srv_cur, account_id)
            else:
                srv_cur.execute("SELECT card_id, count FROM user_cards WHERE account_id = %s", (account_id,))
                cards = srv_cur.fetchall()

                # Ensure custom cards (Labrynth & Hand Traps) are always owned on S1
                CUSTOM_CARDS = [
                    30598, 30599, 30600, 30601,
                    12371, 12372, 12373, 12374, 12375, 12376, 12377, 12378, 12379, 12380, 12381,
                    30602, 30603, 30604, 30605, 21172, 21173
                ]
                owned_ids = {c['card_id'] for c in cards}
                missing_custom = [cid for cid in CUSTOM_CARDS if cid not in owned_ids]
                if missing_custom:
                    for mcid in missing_custom:
                        srv_cur.execute("INSERT INTO user_cards (account_id, card_id, count) VALUES (%s, %s, 3) ON DUPLICATE KEY UPDATE count = GREATEST(count, 3)", (account_id, mcid))
                        cards.append({'card_id': mcid, 'count': 3})

            srv_cur.execute("SELECT deck_slot, deck_name, cards, extra_cards, is_active FROM user_decks WHERE account_id = %s ORDER BY deck_slot", (account_id,))
            decks_raw = srv_cur.fetchall()
            decks = []
            s2_active_slot = None
            for d in decks_raw:
                c_list = d['cards']
                if isinstance(c_list, str):
                    try: c_list = json.loads(c_list)
                    except: c_list = []
                extra_c = d['extra_cards']
                if isinstance(extra_c, str):
                    try: extra_c = json.loads(extra_c)
                    except: extra_c = []
                c_list, extra_c = normalize_deck_split(c_list, extra_c)
                if srv_id == SERVER_2_ID:
                    c_list = filter_s2_cards(c_list, ALL_CARD_MAX_COUNTS)
                    extra_c = filter_s2_cards(extra_c, ALL_CARD_MAX_COUNTS)
                    if d.get('is_active') == 1 and s2_active_slot is None:
                        s2_active_slot = int(d['deck_slot'])
                decks.append({
                    "deck_slot": d['deck_slot'],
                    "deck_name": d['deck_name'],
                    "cards": c_list,
                    "extra_cards": extra_c,
                    "is_active": d['is_active']
                })
            if srv_id == SERVER_2_ID:
                if s2_active_slot is None and decks:
                    s2_active_slot = int(decks[0]['deck_slot'])
                    decks[0]['is_active'] = 1
                acc_clean['cur_troop'] = s2_active_slot or 1
                acc_clean['server'] = 'S2 - Đấu Trường Hải Mã'
            if srv_conn is not conn:
                srv_conn.commit()

            cur.execute("SELECT checkin_type, day_index, claim_date FROM user_checkin WHERE account_id = %s", (account_id,))
            checkins = [{"checkin_type": r['checkin_type'], "day_index": r['day_index'], "claim_date": str(r['claim_date'])} for r in cur.fetchall()]
            cur.execute("SELECT achieve_id, progress, is_claimed FROM user_achievements WHERE account_id = %s", (account_id,))
            achievements = [{"id": r['achieve_id'], "progress": r['progress'], "is_claimed": r['is_claimed']} for r in cur.fetchall()]
            cur.execute("SELECT id, character_name, level, trophy, vip_level, character_id, avatar, gold_cup, silver_cup, bronze_cup, last_login FROM accounts WHERE status = 1 ORDER BY trophy DESC, level DESC, id ASC LIMIT 10")
            top_rows = cur.fetchall()
            top_crowns = fetch_inter_crowns_map(cur, [r['id'] for r in top_rows])
            leaderboard = []
            for idx, r in enumerate(top_rows):
                r_cid, r_cnum = resolve_crown_info(top_crowns.get(int(r['id'])), r.get('gold_cup', 0), r.get('silver_cup', 0), r.get('bronze_cup', 0))
                leaderboard.append({
                    "rank": idx + 1,
                    "id": r['id'],
                    "name": r['character_name'] or f"Duelist_{r['id']}",
                    "avatar": r.get('avatar', 301) or 301,
                    "character_id": r.get('character_id', 3) or 3,
                    "level": r.get('level', 1) or 1,
                    "trophy": r.get('trophy', 800) if r.get('trophy') is not None else 800,
                    "vip": r.get('vip_level', 0) or 0,
                    "gold_cup": r.get('gold_cup', 0) or 0,
                    "silver_cup": r.get('silver_cup', 0) or 0,
                    "bronze_cup": r.get('bronze_cup', 0) or 0,
                    "crown_id": r_cid,
                    "crown_num": r_cnum,
                    "last_login": int(r['last_login'].timestamp() * 1000) if (r.get('last_login') and hasattr(r['last_login'], 'timestamp')) else int(time.time() * 1000),
                    "is_online": (r.get('last_login') and hasattr(r['last_login'], 'timestamp') and (time.time() - r['last_login'].timestamp() < 180)) or (int(r['id']) == int(account_id))
                })
            sign_in_days = max(1, len(checkins))
            user_mails_list = get_player_mails(account_id)
            today_str = str(datetime.date.today())

            # Load props (e.g. prop 7149 effect_skin_crystal) from shared DB
            cur.execute("SELECT prop_id, count FROM user_props WHERE account_id = %s", (account_id,))
            props_raw = cur.fetchall()
            props_map = {int(r['prop_id']): int(r['count']) for r in props_raw}
            acc_clean['props'] = props_map
            acc_cid, acc_cnum = resolve_crown_info(props_map, acc_clean.get('gold_cup', 0), acc_clean.get('silver_cup', 0), acc_clean.get('bronze_cup', 0))
            acc_clean['crown_id'] = acc_cid
            acc_clean['crown_num'] = acc_cnum

            # Load user unlocked and equipped card effects (filter card-specific items to S2 pool on S2)
            cur.execute("SELECT card_id, effect_id, effect_type, is_equipped FROM user_card_effects WHERE account_id = %s", (account_id,))
            effect_rows = cur.fetchall()
            effects_data = [
                {
                    "card_id": int(r['card_id']),
                    "effect_id": int(r['effect_id']),
                    "effect_type": int(r['effect_type']),
                    "is_equipped": int(r['is_equipped'])
                }
                for r in effect_rows
                if srv_id != SERVER_2_ID or int(r['card_id']) == 0 or is_s2_allowed_card_id(int(r['card_id']), ALL_CARD_MAX_COUNTS)
            ]

            return {
                "server_id": srv_id,
                "no_card_shop": (srv_id == SERVER_2_ID),
                "full_cards": (srv_id == SERVER_2_ID),
                "classic_pool": (srv_id == SERVER_2_ID),
                "account": acc_clean,
                "cards": cards,
                "decks": decks,
                "cur_levels": cur_levels,
                "checkins": checkins,
                "achievements": achievements,
                "sign_in_days": sign_in_days,
                "server_date": today_str,
                "today": today_str,
                "leaderboard": leaderboard,
                "mails": user_mails_list,
                "props": props_map,
                "effects": effects_data
            }
        finally:
            try:
                cur.close()
            except Exception:
                pass
            if srv_cur is not cur:
                try:
                    srv_cur.close()
                except Exception:
                    pass

LOGIN_GIFT_2209_TITLE = "⚔️ [Tri Ân 22/09] Thần Kiếm Định Mệnh Excalibur (GR)"

def ensure_login_gift_mail(account_id):
    try:
        now = datetime.datetime.now()
        # Today 2026-09-22
        if now.strftime('%Y-%m-%d') == '2026-09-22':
            with get_db() as conn:
                with conn.cursor() as cur:
                    cur.execute("""
                        SELECT id FROM user_mails
                        WHERE account_id = %s AND title LIKE %s
                        LIMIT 1
                    """, (account_id, "%Excalibur (GR)%"))
                    already = cur.fetchone()
                    if not already:
                        mail_title = LOGIN_GIFT_2209_TITLE
                        mail_content = (
                            "Chúc mừng bài thủ đã đăng nhập vào ngày 22/09!\n"
                            "Ban Quản Trị xin gửi tặng bạn lá bài Thần Kiếm Excalibur (GR) "
                            "(Thanh kiếm trong hòn đá định mệnh - ID: 20566). "
                            "Chúc bạn có những trận quyết đấu đỉnh cao rực rỡ!"
                        )
                        rewards = json.dumps({
                            "card_id": 20566,
                            "card_count": 1,
                            "gold": 20000,
                            "gem": 100
                        }, ensure_ascii=False)
                        cur.execute("""
                            INSERT INTO user_mails (account_id, title, content, rewards, claimed, created_at)
                            VALUES (%s, %s, %s, %s, 0, NOW())
                        """, (account_id, mail_title, mail_content, rewards))
                        conn.commit()
                        print(f"[LOGIN GIFT 22/09] Đã trao tặng Thần Kiếm Excalibur (GR) vào hòm thư tài khoản {account_id}")
    except Exception as e:
        print(f"[LOGIN GIFT ERR] {e}")

def get_player_mails(account_id):
    try:
        ensure_login_gift_mail(account_id)
        with get_db() as conn:
            with conn.cursor() as cur:
                cur.execute("""
                    SELECT id, account_id, title, content, rewards, claimed, UNIX_TIMESTAMP(created_at) as timestamp
                    FROM user_mails
                    WHERE account_id = %s
                    ORDER BY id DESC LIMIT 50
                """, (account_id,))
                rows = cur.fetchall()
                mails = []
                for r in rows:
                    rewards_data = {}
                    if r.get('rewards'):
                        if isinstance(r['rewards'], str):
                            try: rewards_data = json.loads(r['rewards'])
                            except: rewards_data = {}
                        elif isinstance(r['rewards'], dict):
                            rewards_data = r['rewards']
                    mails.append({
                        "id": r['id'],
                        "title": r['title'],
                        "content": r['content'] or "",
                        "rewards": rewards_data,
                        "claimed": int(r['claimed'] or 0),
                        "timestamp": int(r['timestamp'] or time.time())
                    })
                return mails
    except Exception as e:
        print(f"[GET MAILS ERR] {e}")
        return []

def claim_player_mail(account_id, mail_id, server_id=1):
    srv_id = normalize_server_id(server_id)
    try:
        with get_db(1) as conn:
            with conn.cursor() as cur:
                if str(mail_id) in ('-1', 'all'):
                    cur.execute("""
                        SELECT id, rewards FROM user_mails
                        WHERE account_id = %s AND (claimed = 0 OR claimed IS NULL)
                        FOR UPDATE
                    """, (account_id,))
                    target_mails = cur.fetchall()
                else:
                    cur.execute("""
                        SELECT id, rewards FROM user_mails
                        WHERE id = %s AND account_id = %s AND (claimed = 0 OR claimed IS NULL)
                        FOR UPDATE
                    """, (mail_id, account_id))
                    target_mails = cur.fetchall()

                if not target_mails:
                    return False, "Không có thư nào cần nhận hoặc quà đã nhận trước đó.", {}

                total_rewards = {}
                cards_to_add = {}  # card_id -> count
                claimed_ids = []
                for m in target_mails:
                    claimed_ids.append(m['id'])
                    r_json = m.get('rewards')
                    if isinstance(r_json, str):
                        try: r_dict = json.loads(r_json)
                        except: r_dict = {}
                    elif isinstance(r_json, dict):
                        r_dict = r_json
                    else:
                        r_dict = {}

                    for k, v in r_dict.items():
                        if k == 'card_id':
                            try:
                                cid = int(v)
                                cnt = int(r_dict.get('card_count', r_dict.get('count', 1)))
                                if cid > 0 and cnt > 0:
                                    cards_to_add[cid] = cards_to_add.get(cid, 0) + cnt
                            except: pass
                        elif k == 'cards':
                            if isinstance(v, dict):
                                for ck, cv in v.items():
                                    try:
                                        cid = int(ck)
                                        cnt = int(cv)
                                        if cid > 0 and cnt > 0:
                                            cards_to_add[cid] = cards_to_add.get(cid, 0) + cnt
                                    except: pass
                            elif isinstance(v, list):
                                for item in v:
                                    if isinstance(item, dict):
                                        try:
                                            cid = int(item.get('id', item.get('card_id', 0)))
                                            cnt = int(item.get('count', item.get('num', 1)))
                                            if cid > 0 and cnt > 0:
                                                cards_to_add[cid] = cards_to_add.get(cid, 0) + cnt
                                        except: pass
                        elif str(k).startswith('card_') and k != 'card_count':
                            try:
                                cid = int(str(k).split('_')[1])
                                cnt = int(v)
                                if cid > 0 and cnt > 0:
                                    cards_to_add[cid] = cards_to_add.get(cid, 0) + cnt
                            except: pass
                        else:
                            try:
                                total_rewards[k] = total_rewards.get(k, 0) + int(v or 0)
                            except:
                                total_rewards[k] = v

                if srv_id == SERVER_2_ID and cards_to_add:
                    return False, "Thư này chứa thẻ bài dành cho Server 1, vui lòng sang Server 1 để nhận!", {}

                placeholders = ','.join(['%s'] * len(claimed_ids))
                cur.execute(f"UPDATE user_mails SET claimed = 1, claimed_at = NOW() WHERE id IN ({placeholders})", tuple(claimed_ids))

                # Add cards to user_cards in DB
                for cid, cnt in cards_to_add.items():
                    cur.execute("""
                        INSERT INTO user_cards (account_id, card_id, count)
                        VALUES (%s, %s, %s)
                        ON DUPLICATE KEY UPDATE count = count + %s
                    """, (account_id, cid, cnt, cnt))
                    print(f"[MAIL CLAIM] Trao tặng {cnt}x thẻ bài ID {cid} cho tài khoản {account_id}")

                if cards_to_add:
                    total_rewards['cards'] = cards_to_add

                gold_add = total_rewards.get('gold', 0)
                gem_add = total_rewards.get('gem', 0)
                gold_cup_add = total_rewards.get('gold_cup', 0)
                silver_cup_add = total_rewards.get('silver_cup', 0)
                bronze_cup_add = total_rewards.get('bronze_cup', 0)
                leya_ticket_add = total_rewards.get('leya_ticket', 0)

                yubi_add = int(total_rewards.get('yubi', 0) or total_rewards.get('7024', 0) or total_rewards.get(7024, 0) or 0)
                inter_gold_cup_add = int(
                    total_rewards.get('inter_gold_cup', 0)
                    or total_rewards.get('7201', 0)
                    or total_rewards.get(7201, 0)
                    or 0
                )

                cur.execute("""
                    UPDATE accounts
                    SET gold = gold + %s,
                        gem = gem + %s,
                        gold_cup = gold_cup + %s,
                        silver_cup = silver_cup + %s,
                        bronze_cup = bronze_cup + %s,
                        leya_ticket = leya_ticket + %s
                    WHERE id = %s
                """, (gold_add, gem_add, gold_cup_add, silver_cup_add, bronze_cup_add, leya_ticket_add, account_id))

                if yubi_add > 0:
                    cur.execute("""
                        INSERT INTO user_props (account_id, prop_id, count)
                        VALUES (%s, 7024, %s)
                        ON DUPLICATE KEY UPDATE count = count + %s
                    """, (account_id, yubi_add, yubi_add))
                    print(f"[MAIL CLAIM] Trao tặng {yubi_add} Ma Tinh Guild cho tài khoản {account_id}")

                if inter_gold_cup_add > 0:
                    cur.execute("""
                        INSERT INTO user_props (account_id, prop_id, count)
                        VALUES (%s, 7201, %s)
                        ON DUPLICATE KEY UPDATE count = count + %s
                    """, (account_id, inter_gold_cup_add, inter_gold_cup_add))
                    print(f"[MAIL CLAIM] Trao tặng {inter_gold_cup_add} Cúp Liên Server (7201) cho tài khoản {account_id}")

                conn.commit()

                cur.execute("SELECT id, gold, gem, gold_cup, silver_cup, bronze_cup, leya_ticket FROM accounts WHERE id = %s", (account_id,))
                updated_acc = cur.fetchone() or {}
                cur.execute("SELECT prop_id, count FROM user_props WHERE account_id = %s AND prop_id IN (7024, 7201, 7202, 7203)", (account_id,))
                props_rows = cur.fetchall() or []
                acc_props = {int(pr['prop_id']): int(pr['count'] or 0) for pr in props_rows}
                updated_acc['yubi'] = acc_props.get(7024, 0)
                updated_acc['props'] = acc_props
                updated_acc['inter_gold_cup'] = acc_props.get(7201, 0)
                crown_cid, crown_num = resolve_crown_info(
                    acc_props,
                    updated_acc.get('gold_cup', 0),
                    updated_acc.get('silver_cup', 0),
                    updated_acc.get('bronze_cup', 0),
                )
                updated_acc['crown_id'] = crown_cid
                updated_acc['crown_num'] = crown_num

                return True, "Nhận quà thành công!", {"rewards": total_rewards, "account": updated_acc}
    except Exception as e:
        print(f"[CLAIM MAIL ERR] {e}")
        return False, str(e), {}



def is_extra_deck_card_id(cid):
    try:
        v = int(cid)
    except Exception:
        return False
    return v >= 40000 and v != 40825


def normalize_deck_split(main_list, extra_list=None):
    clean_main = []
    clean_extra = []
    for raw_c in list(main_list or []) + list(extra_list or []):
        try:
            cid = int(raw_c)
        except Exception:
            continue
        if cid <= 0:
            continue
        if is_extra_deck_card_id(cid):
            clean_extra.append(cid)
        else:
            clean_main.append(cid)
    return clean_main, clean_extra


def ensure_deck_cards(acc_id, raw_cards=None, raw_extra=None, server_id=1):
    srv_id = normalize_server_id(server_id)
    raw_main_list = []
    raw_extra_list = []
    if isinstance(raw_cards, dict):
        try:
            raw_main_list = [int(v) for k, v in sorted(raw_cards.items(), key=lambda x: int(x[0])) if int(v) > 0]
        except:
            raw_main_list = [int(v) for v in raw_cards.values() if int(v) > 0]
    elif isinstance(raw_cards, list):
        for c in raw_cards:
            try:
                cid = int(c.get('info_id') if isinstance(c, dict) else c)
                num = int(c.get('num', 1)) if isinstance(c, dict) else 1
                if cid > 0:
                    for _ in range(max(1, num)):
                        raw_main_list.append(cid)
            except:
                pass

    if isinstance(raw_extra, dict):
        try:
            raw_extra_list = [int(v) for k, v in sorted(raw_extra.items(), key=lambda x: int(x[0])) if int(v) > 0]
        except:
            raw_extra_list = [int(v) for v in raw_extra.values() if int(v) > 0]
    elif isinstance(raw_extra, list):
        for c in raw_extra:
            try:
                cid = int(c.get('info_id') if isinstance(c, dict) else c)
                num = int(c.get('num', 1)) if isinstance(c, dict) else 1
                if cid > 0:
                    for _ in range(max(1, num)):
                        raw_extra_list.append(cid)
            except:
                pass

    cards, extra = normalize_deck_split(raw_main_list, raw_extra_list)
    if srv_id == SERVER_2_ID:
        cards = filter_s2_cards(cards, ALL_CARD_MAX_COUNTS)
        extra = filter_s2_cards(extra, ALL_CARD_MAX_COUNTS)

    # Preserve intentionally submitted decks (< 40 cards, e.g. valid 30-card Room decks);
    # only query DB user_decks as fallback when no deck cards were submitted at all.
    if len(cards) == 0 and acc_id:
        try:
            with get_dual_db(srv_id) as (acc_conn, srv_conn):
                with acc_conn.cursor() as acc_cur:
                    ct = 1
                    if srv_id == 1:
                        acc_cur.execute("SELECT cur_troop FROM accounts WHERE id = %s", (acc_id,))
                        acc_r = acc_cur.fetchone()
                        ct = acc_r['cur_troop'] if acc_r and acc_r.get('cur_troop') else 1
                with srv_conn.cursor() as srv_cur:
                    if srv_id == SERVER_2_ID:
                        srv_cur.execute("""
                            SELECT cards, extra_cards FROM user_decks
                            WHERE account_id = %s
                            ORDER BY is_active DESC, deck_slot ASC LIMIT 1
                        """, (acc_id,))
                    else:
                        srv_cur.execute("""
                            SELECT cards, extra_cards FROM user_decks 
                            WHERE account_id = %s 
                            ORDER BY (deck_slot = %s) DESC, is_active DESC, deck_slot ASC LIMIT 1
                        """, (acc_id, ct))
                    drow = srv_cur.fetchone()
                    if drow and drow.get('cards'):
                        db_raw = [int(c) for c in json.loads(drow['cards']) if int(c) > 0]
                        db_ext_raw = [int(c) for c in json.loads(drow['extra_cards']) if int(c) > 0] if drow.get('extra_cards') else []
                        db_main, db_ext = normalize_deck_split(db_raw, db_ext_raw)
                        if srv_id == SERVER_2_ID:
                            db_main = filter_s2_cards(db_main, ALL_CARD_MAX_COUNTS)
                            db_ext = filter_s2_cards(db_ext, ALL_CARD_MAX_COUNTS)
                        if len(db_main) > len(cards):
                            cards = db_main
                        if not extra and db_ext:
                            extra = db_ext
        except Exception as e:
            print(f"[ENSURE DECK DB ERR] {e}")

    fallback_cids = list(S2_STARTER_MAIN_CARDS) if srv_id == SERVER_2_ID else [
        10001, 10002, 10003, 10004, 10005, 10006, 10007, 10008, 10009, 10010,
        20001, 20002, 20003, 20004, 20005, 30001, 30002, 30003
    ]
    idx = 0
    while len(cards) < 40:
        cards.append(fallback_cids[idx % len(fallback_cids)])
        idx += 1

    if not extra:
        if srv_id == SERVER_2_ID:
            extra = list(S2_STARTER_EXTRA_CARDS)
        else:
            extra = [40001, 40002, 40008, 40022, 40025, 40039, 40159, 40207, 40259, 40386, 40399, 40534, 40588, 40605, 40672]

    return cards, extra

def get_user_visit_deck(uid, req_cur_troop=None, server_id=1):
    """
    Fetch the currently active or most recent deck for user inspection (e.g. from Leaderboard/RankForm).
    Returns (deck_slot, deck_name, troop_list) where troop_list is [{"info_id": cid, "num": count}].
    """
    uid = int(uid)
    srv_id = normalize_server_id(server_id)
    with get_dual_db(srv_id) as (conn, srv_conn):
        cur = conn.cursor()
        srv_cur = cur if srv_conn is conn else srv_conn.cursor()
        try:
            cur_troop = req_cur_troop
            if srv_id == 1:
                cur.execute("SELECT id, cur_troop FROM accounts WHERE id = %s", (uid,))
                acc = cur.fetchone()
                cur_troop = req_cur_troop or (acc.get('cur_troop') if acc else None) or 1
                if req_cur_troop and req_cur_troop > 0:
                    cur.execute("UPDATE accounts SET cur_troop = %s WHERE id = %s", (req_cur_troop, uid))
                    srv_cur.execute("UPDATE user_decks SET is_active = (CASE WHEN deck_slot = %s THEN 1 ELSE 0 END) WHERE account_id = %s", (req_cur_troop, uid))
                    cur_troop = req_cur_troop
            else:
                if req_cur_troop and req_cur_troop > 0:
                    srv_cur.execute("UPDATE user_decks SET is_active = (CASE WHEN deck_slot = %s THEN 1 ELSE 0 END) WHERE account_id = %s", (req_cur_troop, uid))
                    srv_conn.commit()
                    cur_troop = req_cur_troop
                else:
                    srv_cur.execute("SELECT deck_slot FROM user_decks WHERE account_id = %s AND is_active = 1 LIMIT 1", (uid,))
                    ar = srv_cur.fetchone()
                    cur_troop = int(ar['deck_slot']) if ar else 1

            # 1. Check match_replays for the user's most recent battle deck (prefer Ranked Ladder 212, then any latest)
            srv_cur.execute("""
                SELECT id, battle_type, replay_data, UNIX_TIMESTAMP(created_at) as ts
                FROM match_replays
                WHERE account_id = %s
                ORDER BY (battle_type = 212) DESC, id DESC
                LIMIT 1
            """, (uid,))
            rep_row = srv_cur.fetchone()
            rep_troop = None
            rep_cids = set()
            if rep_row and rep_row.get('replay_data'):
                try:
                    rep_data = json.loads(rep_row['replay_data'])
                    tc = rep_data.get('player', {}).get('_troopCards') or rep_data.get('player', {}).get('troopCards') or []
                    valid_tc = []
                    for item in tc:
                        if isinstance(item, dict) and item.get('info_id'):
                            cid = int(item['info_id'])
                            num = int(item.get('num', 1))
                            if cid > 0 and num > 0 and (srv_id != SERVER_2_ID or is_s2_allowed_card_id(cid, ALL_CARD_MAX_COUNTS)):
                                valid_tc.append({'info_id': cid, 'num': num})
                                rep_cids.add(cid)
                    if sum(x['num'] for x in valid_tc) >= 30:
                        rep_troop = valid_tc
                except Exception as e:
                    print(f"[USER VISIT REPLAY ERR] {e}")

            # 2. Check user_decks
            srv_cur.execute("""
                SELECT deck_slot, deck_name, cards, extra_cards, is_active
                FROM user_decks
                WHERE account_id = %s
            """, (uid,))
            decks = srv_cur.fetchall()

            # Find best matching deck slot if we have replay cards
            matched_slot = None
            best_match_count = 0
            for d in decks:
                try:
                    c_list = json.loads(d['cards']) if d.get('cards') else []
                    ec_list = json.loads(d['extra_cards']) if d.get('extra_cards') else []
                    d_cids = set(c_list + ec_list)
                    common = len(rep_cids.intersection(d_cids)) if rep_cids else 0
                    if common > best_match_count and common >= 10:
                        best_match_count = common
                        matched_slot = d['deck_slot']
                except:
                    pass

            chosen_slot = None
            if cur_troop and cur_troop > 1:
                chosen_slot = cur_troop
            elif matched_slot:
                chosen_slot = matched_slot

            if chosen_slot:
                for d in decks:
                    if d['deck_slot'] == chosen_slot:
                        try:
                            c_list = json.loads(d['cards']) if d.get('cards') else []
                            ec_list = json.loads(d['extra_cards']) if d.get('extra_cards') else []
                            raw_combined = [int(c) for c in (c_list + ec_list) if str(c).isdigit() and int(c) > 0]
                            if srv_id == SERVER_2_ID:
                                raw_combined = filter_s2_cards(raw_combined, ALL_CARD_MAX_COUNTS)
                            if len([c for c in c_list if srv_id != SERVER_2_ID or is_s2_allowed_card_id(c, ALL_CARD_MAX_COUNTS)]) >= 30:
                                from collections import Counter
                                cnts = Counter(raw_combined)
                                dname = d.get('deck_name') or f"Bộ Bài {chosen_slot}"
                                return chosen_slot, dname, [{'info_id': cid, 'num': cnt} for cid, cnt in cnts.items()]
                        except:
                            pass

            if rep_troop:
                dname = "Bộ bài gần đây"
                if rep_row and rep_row.get('battle_type') == 212:
                    dname = "Bộ bài Đấu Xếp Hạng"
                return 'recent', dname, rep_troop

            for d in decks:
                if d.get('is_active') == 1:
                    try:
                        c_list = json.loads(d['cards']) if d.get('cards') else []
                        ec_list = json.loads(d['extra_cards']) if d.get('extra_cards') else []
                        raw_combined = [int(c) for c in (c_list + ec_list) if str(c).isdigit() and int(c) > 0]
                        if srv_id == SERVER_2_ID:
                            raw_combined = filter_s2_cards(raw_combined, ALL_CARD_MAX_COUNTS)
                        if len([c for c in c_list if srv_id != SERVER_2_ID or is_s2_allowed_card_id(c, ALL_CARD_MAX_COUNTS)]) >= 30:
                            from collections import Counter
                            cnts = Counter(raw_combined)
                            return d['deck_slot'], d.get('deck_name') or f"Bộ Bài {d['deck_slot']}", [{'info_id': cid, 'num': cnt} for cid, cnt in cnts.items()]
                    except:
                        pass

            deck_cards, deck_extra = ensure_deck_cards(uid, server_id=srv_id)
            from collections import Counter
            counts = Counter([int(c) for c in (deck_cards + deck_extra) if str(c).isdigit() and int(c) > 0])
            return 1, "Bộ Bài 1", [{"info_id": cid, "num": cnt} for cid, cnt in counts.items()]
        finally:
            try:
                cur.close()
            except Exception:
                pass
            if srv_cur is not cur:
                try:
                    srv_cur.close()
                except Exception:
                    pass

# Custom MIME types
mimetypes.add_type('application/wasm', '.wasm')
mimetypes.add_type('application/json', '.json')
mimetypes.add_type('text/plain', '.lan')
mimetypes.add_type('text/xml', '.plist')
mimetypes.add_type('text/plain', '.fnt')
mimetypes.add_type('application/octet-stream', '.sfb')
mimetypes.add_type('application/octet-stream', '.jpm')
mimetypes.add_type('application/octet-stream', '.ccz')


COMPRESSIBLE_EXTS = {'.json', '.js', '.css', '.html', '.svg', '.txt', '.fnt', '.atlas', '.lan'}
IMMUTABLE_STATIC_EXTS = {
    '.png', '.jpg', '.jpeg', '.pvr', '.ccz', '.sfb', '.lcres',
    '.mp3', '.ogg', '.wav', '.zip', '.gz', '.woff', '.woff2', '.ttf',
    '.jpm', '.bin', '.plist', '.fsh', '.wasm'
}

GZIP_CACHE = {} # path -> (mtime, compressed_bytes)

def get_gzipped_file(full_path):
    try:
        st = os.stat(full_path)
        mtime = st.st_mtime
        if full_path in GZIP_CACHE:
            cached_mtime, cached_bytes = GZIP_CACHE[full_path]
            if cached_mtime == mtime:
                return cached_bytes
        with open(full_path, 'rb') as f:
            raw = f.read()
        if len(raw) > 256:
            compressed = gzip.compress(raw, compresslevel=6)
        else:
            compressed = None
        GZIP_CACHE[full_path] = (mtime, compressed)
        return compressed
    except Exception as e:
        return None

def preload_static_cache():
    preload_list = ['lua_src.json', 'res_manifest.json', 'data_dumps.json']
    for rel in preload_list:
        p = os.path.join(WEB_DIR, rel)
        if os.path.isfile(p):
            t0 = time.time()
            gz = get_gzipped_file(p)
            dt = time.time() - t0
            raw_sz = os.path.getsize(p)
            gz_sz = len(gz) if gz else 0
            print(f"[CACHE PRELOAD] {rel}: {raw_sz//1024}KB -> {gz_sz//1024}KB (gzip) in {dt:.2f}s")


def proxy_to_chat_server(handler, path, post_data=None):
    try:
        import urllib.request
        url = f"http://127.0.0.1:{CHAT_HTTP_PORT}{path}"
        headers = {'Content-Type': 'application/json'}
        if post_data is not None:
            if isinstance(post_data, str):
                post_data = post_data.encode('utf-8')
            req = urllib.request.Request(url, data=post_data, headers=headers, method='POST')
        else:
            req = urllib.request.Request(url, headers=headers, method='GET')
        with urllib.request.urlopen(req, timeout=5) as resp:
            res_body = resp.read()
            handler.send_response(resp.status)
            handler.send_header('Content-Type', 'application/json; charset=utf-8')
            handler.send_header('Content-Length', str(len(res_body)))
            handler.end_headers()
            handler.wfile.write(res_body)
    except Exception as e:
        print(f"[CHAT PROXY ERR] {path}: {e}")
        handler._send_json({"code": 500, "msg": f"Chat server error: {e}"}, 500)

def proxy_to_shop_server(handler, path, post_data=None):
    try:
        import urllib.request
        import urllib.error
        url = f"http://127.0.0.1:{SHOP_HTTP_PORT}{path}"
        headers = {'Content-Type': 'application/json'}
        if post_data is not None:
            if isinstance(post_data, dict):
                post_data = json.dumps(post_data, ensure_ascii=False).encode('utf-8')
            elif isinstance(post_data, str):
                post_data = post_data.encode('utf-8')
            req = urllib.request.Request(url, data=post_data, headers=headers, method='POST')
        else:
            req = urllib.request.Request(url, headers=headers, method='GET')
        with urllib.request.urlopen(req, timeout=10) as resp:
            res_body = resp.read()
            handler.send_response(resp.status)
            handler.send_header('Content-Type', 'application/json; charset=utf-8')
            handler.send_header('Content-Length', str(len(res_body)))
            handler.end_headers()
            handler.wfile.write(res_body)
            print(f"[SHOP PROXY] {path} -> Shop Server ({SHOP_HTTP_PORT}) [Status {resp.status}]")
            return True
    except urllib.error.HTTPError as he:
        res_body = he.read()
        handler.send_response(200)
        handler.send_header('Content-Type', 'application/json; charset=utf-8')
        handler.send_header('Content-Length', str(len(res_body)))
        handler.end_headers()
        handler.wfile.write(res_body)
        print(f"[SHOP PROXY] {path} -> Shop Server ({SHOP_HTTP_PORT}) [HTTP {he.code}]")
        return True
    except Exception as e:
        print(f"[SHOP PROXY WARN] Cannot forward {path} to Shop Server ({SHOP_HTTP_PORT}): {e}. Fallback to main server.")
        return False

def proxy_to_survival_server(handler, path, post_data=None):
    try:
        import urllib.request
        url = f"http://127.0.0.1:{SURVIVAL_HTTP_PORT}{path}"
        headers = {'Content-Type': 'application/json', 'Connection': 'close'}
        if post_data is not None:
            if isinstance(post_data, str):
                post_data = post_data.encode('utf-8')
            req = urllib.request.Request(url, data=post_data, headers=headers, method='POST')
        else:
            req = urllib.request.Request(url, headers=headers, method='GET')
        with urllib.request.urlopen(req, timeout=5) as resp:
            res_body = resp.read()
            handler.send_response(resp.status)
            handler.send_header('Content-Type', 'application/json; charset=utf-8')
            handler.send_header('Content-Length', str(len(res_body)))
            handler.send_header('Connection', 'close')
            handler.end_headers()
            handler.wfile.write(res_body)
            return True
    except Exception as e:
        print(f"[SURVIVAL PROXY ERR] {path}: {e}")
        handler._send_json({"code": 502, "msg": f"Survival Server Error: {e}"}, 502)
        return True

def send_chat_broadcast_to_server(msg_obj):
    global _CHAT_HISTORY_CACHE
    _CHAT_HISTORY_CACHE = {"data": None, "time": 0}
    try:
        import urllib.request
        data = json.dumps(msg_obj, ensure_ascii=False).encode('utf-8')
        req = urllib.request.Request(f"http://127.0.0.1:{CHAT_HTTP_PORT}/api/chat_send", data=data, headers={'Content-Type': 'application/json'}, method='POST')
        with urllib.request.urlopen(req, timeout=3) as resp:
            pass
    except Exception as e:
        print(f"[CHAT FORWARD ERR] {e}")

_LAST_ONLINE_CHECK = 0
_CACHED_ONLINE_COUNT = 1
LAST_ACTIVE_USERS = {}

def get_real_online_count():
    global _LAST_ONLINE_CHECK, _CACHED_ONLINE_COUNT
    now = time.time()
    if now - _LAST_ONLINE_CHECK < 2.0:
        return _CACHED_ONLINE_COUNT
    chat_clients = 0
    try:
        import urllib.request
        req = urllib.request.Request("http://127.0.0.1:8084/api/health", headers={"User-Agent": "YugiohWebServer/1.0"})
        with urllib.request.urlopen(req, timeout=1.0) as resp:
            data = json.loads(resp.read().decode('utf-8'))
            chat_clients = int(data.get("clients", 0))
    except Exception:
        pass

    ws_users = set()
    for meta in list(WS_CLIENT_META.values()):
        uid = meta.get("user_id")
        if uid:
            ws_users.add(str(uid))
    for uid, wdata in list(PVP_HTTP_WAITING.items()):
        if now - wdata.get('time', 0) < 60:
            ws_users.add(str(uid))
    for uid, act_ts in list(LAST_ACTIVE_USERS.items()):
        if now - act_ts < 180:
            ws_users.add(str(uid))
    _CACHED_ONLINE_COUNT = max(chat_clients, len(WS_CONNECTED_CLIENTS), len(ws_users), len(PVP_HTTP_WAITING), 1)
    _LAST_ONLINE_CHECK = now
    return _CACHED_ONLINE_COUNT


def format_union_full_data(union_id, account_id=None):
    if not union_id:
        return None
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT * FROM unions WHERE id = %s", (union_id,))
            u = cur.fetchone()
            if not u:
                return None
            
            cur.execute("""
                SELECT um.*, a.username, a.character_name, a.level, a.avatar, a.trophy, a.last_login
                FROM union_members um
                JOIN accounts a ON um.account_id = a.id
                WHERE um.union_id = %s
                ORDER BY um.title DESC, a.level DESC, um.joined_at ASC
            """, (union_id,))
            members_raw = cur.fetchall()
            
            member_count = max(1, len(members_raw))
            union_info = {
                "id": u['id'],
                "name": u['name'],
                "avatar": u['avatar'],
                "type": u['join_type'],
                "tag": u['tag'] or "Y",
                "level": u['level'],
                "exp": u['exp'],
                "gold": u['gold'],
                "wood": u['wood'],
                "announcement": u['announcement'] or "",
                "member": member_count,
                "required_level": u['required_level']
            }
            
            member_info = []
            weekly_donates = []
            daily_donates = []

            today = datetime.date.today()
            self_donate_free = 0
            self_donate_gold = 0
            self_donate_gem = 0

            for m in members_raw:
                m_name = m['character_name'] or m['username'] or f"Player_{m['account_id']}"
                last_log_ms = int(m['last_login'].timestamp() * 1000) if m.get('last_login') else int(time.time() * 1000)
                mem_item = {
                    "id": m['account_id'],
                    "name": m_name,
                    "level": m['level'] or 1,
                    "avatar": m['avatar'] or 101,
                    "trophy": m['trophy'] if m.get('trophy') is not None else 800,
                    "gold": 10000,
                    "grain": 10000,
                    "ingot": 1000,
                    "exp": 0,
                    "vip": 0,
                    "shield": 0,
                    "union_id": u['id'],
                    "union_name": u['name'],
                    "union_title": m['title'],
                    "union_avatar": u['avatar'],
                    "union_tag": u['tag'] or "Y",
                    "exp_donate": m['total_exp'] or 0,
                    "last_login": last_log_ms,
                    "rid": 10001,
                    "privilege": 0,
                    "month_card": 0
                }
                member_info.append(mem_item)
                weekly_donates.append({"id": m['account_id'], "exp": m['weekly_exp'] or 0, "power": m['weekly_exp'] or 0})
                daily_donates.append({"id": m['account_id'], "exp": m['daily_exp'] or 0, "power": m['daily_exp'] or 0})
                
                if account_id and m['account_id'] == int(account_id):
                    is_today = (m.get('last_donate_date') == today)
                    self_donate_free = (m.get('donate_free_count') or 0) if is_today else 0
                    self_donate_gold = (m.get('donate_gold_count') or 0) if is_today else 0
                    self_donate_gem = (m.get('donate_gem_count') or 0) if is_today else 0

            return {
                "union_info": union_info,
                "member_info": member_info,
                "weekly_donates": weekly_donates,
                "daily_donates": daily_donates,
                "daily_donate_free": self_donate_free,
                "daily_donate_gold": self_donate_gold,
                "daily_donate_gem": self_donate_gem,
                "current_gem_cost": 60 + self_donate_gem * 15,
                "lets": [],
                "data": {
                    "bosses": [],
                    "techs": [],
                    "props": []
                }
            }


class WebAppHandler(http.server.SimpleHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=WEB_DIR, **kwargs)
    
    def log_message(self, format, *args):
        msg = format % args
        if '/api/' in msg:
            print(f"[API] {msg}")

    def end_headers(self):
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type, Range')
        super().end_headers()

    def do_OPTIONS(self):
        self.send_response(200)
        self.end_headers()

    def _send_json(self, data, code=200):
        out = json.dumps(data, ensure_ascii=False).encode('utf-8')
        self.send_response(code)
        self.send_header('Content-Type', 'application/json; charset=utf-8')
        self.send_header('Content-Length', str(len(out)))
        self.end_headers()
        self.wfile.write(out)

    def _proxy_websocket(self, target_port=WS_PORT, rewrite_path=None):
        try:
            backend = socket.create_connection(('127.0.0.1', target_port), timeout=5)
        except Exception as e:
            print(f"[WS PROXY ERR] Failed to connect to backend WS port {target_port}: {e}")
            try:
                self.send_error(502, f"WebSocket backend unavailable: {e}")
            except Exception:
                pass
            return

        try:
            path_to_send = rewrite_path if rewrite_path else self.path
            req_line = f"{self.command} {path_to_send} {self.request_version}\r\n"
            backend.sendall(req_line.encode('latin1'))
            for k, v in self.headers.items():
                backend.sendall(f"{k}: {v}\r\n".encode('latin1'))
            backend.sendall(b"\r\n")

            try:
                buf = getattr(self.rfile, '_rbuf', None)
                if buf:
                    backend.sendall(buf.getvalue() if hasattr(buf, 'getvalue') else bytes(buf))
            except:
                pass

            client_sock = self.connection
            backend.settimeout(None)
            client_sock.settimeout(None)
            try:
                client_sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
                backend.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
            except Exception:
                pass

            def pipe(src, dst):
                try:
                    while True:
                        data = src.recv(65536)
                        if not data:
                            break
                        dst.sendall(data)
                except:
                    pass
                finally:
                    try:
                        dst.shutdown(socket.SHUT_WR)
                    except:
                        pass

            t1 = threading.Thread(target=pipe, args=(client_sock, backend), daemon=True)
            t2 = threading.Thread(target=pipe, args=(backend, client_sock), daemon=True)
            t1.start()
            t2.start()
            t1.join()
            t2.join()
        except Exception as e:
            print(f"[WS PROXY PIPE ERR] {e}")
        finally:
            try:
                backend.close()
            except:
                pass
            self.close_connection = True

    def do_GET(self):
        if not (self.path.startswith('/res/') or self.path.startswith('/src/') or self.path.endswith('.png') or self.path.endswith('.jpg') or self.path.endswith('.js')):
            print(f"[HTTP GET REQUEST] {self.path}")

        if self.path.startswith('/chat_ws'):
            self._proxy_websocket(target_port=CHAT_WS_PORT, rewrite_path='/ws')
            return

        if self.path.startswith('/ws') or self.headers.get('Upgrade', '').lower() == 'websocket':
            self._proxy_websocket(target_port=WS_PORT)
            return
        if self.path.startswith('/api/chat_history'):
            messages = db_get_today_chat_history()
            self._send_json({"code": 200, "messages": messages})
            return

        if self.path.startswith('/api/online_count'):
            final_count = get_real_online_count()
            self._send_json({"code": 200, "count": final_count})
            return

        if self.path.startswith('/api/survival/'):
            proxy_to_survival_server(self, self.path)
            return

        if self.path.startswith('/api/get_mails'):
            query = urllib.parse.urlparse(self.path).query
            params = urllib.parse.parse_qs(query)
            acc_id = params.get('account_id', [None])[0]
            mails = get_player_mails(acc_id)
            self._send_json({"code": 200, "msg": "OK", "mails": mails})
            return

        if self.path.startswith('/api/reload_cache') or self.path.startswith('/api/reload'):
            try:
                load_all_shop_data()
                init_global_cards_cache()
                load_pack_mappings()
                self._send_json({
                    "code": 200,
                    "msg": "Web server cache reloaded successfully",
                    "loaded_cards": len(ALL_CARDS_MAP),
                    "privilege_products": len(ALL_SHOP_PRODUCTS.get('privilege', {}))
                })
            except Exception as ex:
                self._send_json({"code": 500, "msg": str(ex)})
            return

        if self.path.startswith('/init.php'):
            init_payload = b"/+ef/oBxDaXQ7xa3bMZHL3d/VgUdFDABLkH8XWTfCxTjvTwSNfH+3Plqk6V/XdRSYix69rxuq7JlWUgDW7jOtgWTiVN6dHMTWFlK0VHREmXdHRtUD1M7XGhGHy0zzXxikkil+vqQoe+XqQqf+eMjx6i9/a5Ul0APesLjxBkZQl3aDIIueB6L7ez9rLtnWaHI2pA4rM52gck6Q62iqDQR2boUMdJxnDPQ3SWdtbosId1hre9uwC5y1vnnKVJ5Fr2D7hW4Mygswocxj1iIk38ndhcB2eW7tOtVgZ1aFBprSN9Qq5hJO5OXqypHkzkFEd9Jqpj4SJDw+eP+ZqTwCnrdQKB14xTTD5ar6vx5hqK3mhU7RQ8Jyy6vrVEwP1gF+HgsGYT+BaVLGYNLfSo03UpckdqQOKzOdoHJOkOtoqg0Edm6FDHScZwz0N0lnbW6LCHdklT90TaN5OEAOzVmLhgoeGikNtyTTADwg2rL1kmHrnCDgTgkoppHfUjQ9/QqEIWQrI4PTGD0Vs4O0tkatOu3wKqY+EiQ8Pnj/mak8Ap63UCgdeMU0w+Wq+r8eYait5oVBG/St9JIlOJd01Oc2a+vcjman7tiZhmFiW153Bv6Jk9dhrty7Q93boHPyCd/yYVMFFSlkUIsLT1C+zhxRudL43LrNKG6ixCBkYKamf4ZM+JujOZi3F0ceCH6Fa2cySjJKD4MeS/bvzrbg+sb67i7/ifnxlvrBNyaslHiMaUc9tpujOZi3F0ceCH6Fa2cySjJwMIRYwlJNs2SmofTqZ0xO4nusWZJl+1nUcF5tN6BtoFuAzVrDRBpV40JEkNcyjr"
            self.send_response(200)
            self.send_header('Content-Type', 'text/html; charset=utf-8')
            self.send_header('Content-Length', str(len(init_payload)))
            self.end_headers()
            self.wfile.write(init_payload)
            return

        if self.path.startswith('/verify_sid') or self.path.startswith('/auth'):
            sid_payload = b"0,2,local_token_dev,0,https://yugihlor.online/verify_sid,0"
            self.send_response(200)
            self.send_header('Content-Type', 'text/plain; charset=utf-8')
            self.send_header('Content-Length', str(len(sid_payload)))
            self.end_headers()
            self.wfile.write(sid_payload)
            return

        if self.path.startswith('/upd'):
            if self.path.endswith('assets/md5') or 'md5' in self.path:
                md5_path = r"D:\yugitauapk\extracted\1.0.7\md5" if os.path.exists(r"D:\yugitauapk\extracted\1.0.7\md5") else None
                # or read from QuyetChienChiThanh_base_sign_1.apk
                if not md5_path or not os.path.exists(md5_path):
                    import zipfile
                    with zipfile.ZipFile(r"D:\yugitauapk\QuyetChienChiThanh_base_sign_1.apk") as z:
                        md5_bytes = z.read("assets/md5")
                else:
                    with open(md5_path, 'rb') as f:
                        md5_bytes = f.read()
                self.send_response(200)
                self.send_header('Content-Type', 'application/octet-stream')
                self.send_header('Content-Length', str(len(md5_bytes)))
                self.end_headers()
                self.wfile.write(md5_bytes)
                print(f"[UPD SERVER] Served assets/md5 ({len(md5_bytes)} bytes)")
                return

            upd_payload = b"1.0.0.446,http://10.0.2.2:8080/upd/,0,0,http://10.0.2.2:8080/upd/,0,0,0,0"
            self.send_response(200)
            self.send_header('Content-Type', 'text/plain; charset=utf-8')
            self.send_header('Content-Length', str(len(upd_payload)))
            self.end_headers()
            self.wfile.write(upd_payload)
            print(f"[UPD SERVER] Responded to {self.path} with {upd_payload.decode()}")
            return

        clean_path = self.path.split('?')[0].split('#')[0]
        if clean_path == '/' or clean_path == '':
            clean_path = '/index.html'
        rel_path = clean_path.lstrip('/')
        full_path = os.path.normpath(os.path.join(WEB_DIR, rel_path))

        if not (full_path.startswith(WEB_DIR) and os.path.isfile(full_path)):
            if clean_path.startswith('/card_ico_'):
                for sub in ['res/new/thumb', 'res']:
                    cand = os.path.normpath(os.path.join(WEB_DIR, sub, rel_path))
                    if os.path.isfile(cand):
                        full_path = cand
                        break
            elif re.match(r'^/?(\d+(_3)?\.(jpg|png|jpm))$', rel_path):
                filename = os.path.basename(rel_path)
                card_num = filename.split('.')[0].replace('_3', '')
                for sub in [
                    'res',
                    f'res/thumb_trap/{card_num}.lcres',
                    f'res/thumb_trap/{card_num}_3.lcres',
                    f'res/thumb_magic/{card_num}.lcres',
                    f'res/thumb_magic/{card_num}_3.lcres',
                    f'res/thumb_monster/{card_num}.lcres',
                    f'res/thumb_monster/{card_num}_3.lcres',
                    f'res/thumb_rare/{card_num}.lcres',
                    f'res/thumb_rare/{card_num}_3.lcres',
                ]:
                    cand = os.path.normpath(os.path.join(WEB_DIR, sub, filename))
                    if os.path.isfile(cand):
                        full_path = cand
                        break

        if full_path.startswith(WEB_DIR) and os.path.isfile(full_path):
            try:
                st = os.stat(full_path)
                mtime = int(st.st_mtime)
                size = st.st_size
                etag = f'"{mtime}-{size}"'
                _, ext = os.path.splitext(clean_path)
                ext_lower = ext.lower()

                # Determine caching policy
                is_versioned = ('?v=' in self.path or '&v=' in self.path)
                is_nocache = (clean_path == '/index.html' or clean_path == '/sw.js' or clean_path.endswith('.html') or clean_path.endswith('.js'))
                is_audio = ext_lower in ('.mp3', '.wav', '.ogg') or clean_path.startswith('/res/audio/')
                is_dynamic_bundle = clean_path in ('/lua_src.json', '/data_dumps.json', '/res_manifest.json', '/lua_bundle.bin', '/data_bundle.bin') or clean_path.endswith('.plist') or clean_path.endswith('.lan')
                is_static_res = (clean_path.startswith('/res/') or (ext_lower in IMMUTABLE_STATIC_EXTS)) and not is_dynamic_bundle and not is_audio
                is_immutable = is_static_res and is_versioned

                def apply_cache_headers():
                    if '20261105' in self.path:
                        self.send_header('Clear-Site-Data', '"cache"')
                    if is_nocache or is_dynamic_bundle:
                        self.send_header('Cache-Control', 'no-cache, no-store, must-revalidate, max-age=0')
                        self.send_header('Pragma', 'no-cache')
                        self.send_header('Expires', '0')
                    elif is_audio:
                        if is_versioned:
                            self.send_header('Cache-Control', 'public, max-age=86400, stale-while-revalidate=3600')
                        else:
                            self.send_header('Cache-Control', 'no-cache, must-revalidate')
                            self.send_header('Pragma', 'no-cache')
                    elif is_immutable:
                        self.send_header('Cache-Control', 'public, max-age=31536000, immutable')
                    elif is_versioned:
                        self.send_header('Cache-Control', 'public, max-age=86400, stale-while-revalidate=3600')
                    elif is_static_res:
                        self.send_header('Cache-Control', 'public, max-age=86400, stale-while-revalidate=3600')
                    else:
                        self.send_header('Cache-Control', 'no-cache, must-revalidate')
                        self.send_header('Pragma', 'no-cache')

                # ETag / 304 conditional request check
                if_none_match = self.headers.get('If-None-Match')
                if if_none_match and if_none_match == etag:
                    self.send_response(304)
                    apply_cache_headers()
                    self.send_header('ETag', etag)
                    self.end_headers()
                    return

                accept_enc = self.headers.get('Accept-Encoding', '')
                can_gzip = ('gzip' in accept_enc.lower()) and (ext_lower in COMPRESSIBLE_EXTS)

                ctype = mimetypes.guess_type(full_path)[0] or 'application/octet-stream'
                if ext_lower in ('.lcres', '.pvr', '.sfb'):
                    ctype = 'application/octet-stream'

                if can_gzip:
                    gz_data = get_gzipped_file(full_path)
                    if gz_data is not None:
                        self.send_response(200)
                        self.send_header('Content-Type', ctype)
                        self.send_header('Content-Encoding', 'gzip')
                        self.send_header('Content-Length', str(len(gz_data)))
                        self.send_header('ETag', etag)
                        apply_cache_headers()
                        self.end_headers()
                        self.wfile.write(gz_data)
                        return

                # Send raw uncompressed file (images, sounds, videos, pre-packed assets) with Range support
                range_header = self.headers.get('Range')
                if range_header and size > 0:
                    m_range = re.match(r'^bytes=(\d*)-(\d*)$', range_header.strip())
                    if m_range and (m_range.group(1) or m_range.group(2)):
                        if m_range.group(1):
                            start = int(m_range.group(1))
                            end = int(m_range.group(2)) if m_range.group(2) else (size - 1)
                        else:
                            suffix = int(m_range.group(2))
                            start = max(0, size - suffix)
                            end = size - 1
                        end = min(end, size - 1)
                        if start < size and start <= end:
                            length = end - start + 1
                            self.send_response(206)
                            self.send_header('Content-Type', ctype)
                            self.send_header('Accept-Ranges', 'bytes')
                            self.send_header('Content-Range', f'bytes {start}-{end}/{size}')
                            self.send_header('Content-Length', str(length))
                            self.send_header('ETag', etag)
                            apply_cache_headers()
                            self.end_headers()
                            with open(full_path, 'rb') as f:
                                f.seek(start)
                                rem = length
                                while rem > 0:
                                    buf = f.read(min(65536, rem))
                                    if not buf:
                                        break
                                    self.wfile.write(buf)
                                    rem -= len(buf)
                            return
                        self.send_response(416)
                        self.send_header('Content-Range', f'bytes */{size}')
                        self.send_header('Content-Length', '0')
                        self.end_headers()
                        return

                self.send_response(200)
                self.send_header('Content-Type', ctype)
                self.send_header('Accept-Ranges', 'bytes')
                self.send_header('Content-Length', str(size))
                self.send_header('ETag', etag)
                apply_cache_headers()
                self.end_headers()

                with open(full_path, 'rb') as f:
                    while True:
                        buf = f.read(65536)
                        if not buf:
                            break
                        self.wfile.write(buf)
                return
            except Exception as e:
                return

        super().do_GET()

    def do_POST(self):
        if self.path.startswith('/api/'):
            content_len = int(self.headers.get('Content-Length', 0))
            body = self.rfile.read(content_len).decode('utf-8')
            try:
                req = json.loads(body) if body else {}
            except:
                req = {}
            
            acc_id_track = req.get('account_id') or req.get('user_id') or req.get('id')
            if acc_id_track is not None:
                try:
                    LAST_ACTIVE_USERS[int(acc_id_track)] = time.time()
                except Exception:
                    pass
            
            srv_id = normalize_server_id(req.get('server_id', 1))

            if self.path.startswith('/api/survival/'):
                proxy_to_survival_server(self, self.path, body)
                return

            if srv_id == SERVER_2_ID and self.path in (
                '/api/buy_package',
                '/api/buy_card',
                '/api/buy_depot',
                '/api/decompose_card',
                '/api/decompose_all',
            ):
                self._send_json({
                    "code": 403,
                    "msg": "Server 2 không mở Shop bài hoặc Phân tách — tài khoản đã được cấp full bài cổ điển!",
                }, 403)
                return

            SHOP_ENDPOINTS = (
                '/api/buy_package',
                '/api/buy_gold',
                '/api/buy_depot',
                '/api/buy_card',
                '/api/redeem_gift_code',
                '/api/gift_code',
                '/api/claim_gift',
                '/api/checkin',
                '/api/sync_currency',
            )
            if self.path in SHOP_ENDPOINTS:
                if proxy_to_shop_server(self, self.path, body):
                    return

            resp = {}
            if self.path == '/api/auth/login':
                u = req.get('username', '')
                p = req.get('password', '')
                acc, msg = authenticate_account(u, p)
                if acc:
                    resp = {"code": 0, "msg": "Đăng nhập thành công!", "accountid": str(acc['id']), "sessionid": f"sess_{acc['id']}"}
                    print(f"[AUTH LOGIN OK] Account: {acc['username']} ({acc['character_name']})")
                else:
                    resp = {"code": 1, "msg": msg}
                    print(f"[AUTH LOGIN FAIL] User '{u}': {msg}")

            elif self.path == '/api/auth/register':
                u = req.get('username', '')
                p = req.get('password', '')
                acc, msg = register_account(u, p)
                if acc:
                    resp = {"code": 0, "msg": "Đăng ký thành công!", "accountid": str(acc['id']), "sessionid": f"sess_{acc['id']}"}
                    print(f"[AUTH REGISTER OK] New user: {acc['username']}")
                else:
                    resp = {"code": 1, "msg": msg}
                    print(f"[AUTH REGISTER FAIL] User '{u}': {msg}")

            elif self.path == '/api/login':
                u = req.get('username', '')
                p = req.get('password', '')
                acc, msg = authenticate_account(u, p)
                if acc:
                    resp = {"code": 200, "msg": msg, "account": acc, "servers": SERVERS}
                    print(f"[LOGIN OK] Account: {acc['username']} ({acc['character_name']}) - Lv {acc['level']}")
                else:
                    resp = {"code": 401, "msg": msg}
                    print(f"[LOGIN FAIL] User '{u}': {msg}")

            elif self.path == '/api/register':
                u = req.get('username', '')
                p = req.get('password', '')
                c = req.get('character_name', '')
                acc, msg = register_account(u, p, c)
                if acc:
                    resp = {"code": 200, "msg": msg, "account": acc, "servers": SERVERS}
                    print(f"[REGISTER OK] New user: {acc['username']} ({acc['character_name']})")
                else:
                    resp = {"code": 400, "msg": msg}
                    print(f"[REGISTER FAIL] User '{u}': {msg}")

            elif self.path == '/api/get_servers':
                resp = {"code": 200, "servers": SERVERS}

            elif self.path in ('/api/admin/distribute_daily_rewards', '/api/trigger_daily_rewards'):
                try:
                    now = datetime.datetime.now()
                    today_str = now.strftime('%Y-%m-%d')
                    force_reset = bool(req.get('force_reset_rank', False))
                    set_last_awarded_date(today_str)
                    distribute_daily_leaderboard_rewards(force_reset_rank=force_reset)
                    is_weekly_reset = force_reset or (now.weekday() == 0)
                    resp = {"code": 200, "msg": f"Đã gửi thưởng Cúp và Vàng vào hòm thư thành công! (Reset rank & Cúp Liên Server Top 1: {'Có' if is_weekly_reset else 'Không (Chỉ 0h Thứ 2 / 12h đêm CN)'})"}
                except Exception as ex:
                    resp = {"code": 500, "msg": str(ex)}

            elif self.path == '/api/get_mails':
                acc_id = req.get('account_id')
                mails = get_player_mails(acc_id)
                resp = {"code": 200, "msg": "OK", "mails": mails}

            elif self.path == '/api/claim_mail_reward':
                acc_id = req.get('account_id')
                mail_id = req.get('mail_id')
                ok, msg, res_data = claim_player_mail(acc_id, mail_id, server_id=srv_id)
                if ok:
                    resp = {"code": 200, "msg": msg, **res_data}
                else:
                    resp = {"code": 400, "msg": msg}

            elif self.path.startswith('/api/survival/'):
                try:
                    target_url = f"http://127.0.0.1:8085{self.path}"
                    body_bytes = json.dumps(req).encode('utf-8')
                    proxy_req = urllib.request.Request(target_url, data=body_bytes, headers={'Content-Type': 'application/json'}, method='POST')
                    with urllib.request.urlopen(proxy_req, timeout=5) as proxy_res:
                        res_data = proxy_res.read().decode('utf-8')
                        self.send_response(proxy_res.status)
                        self.send_header('Content-Type', 'application/json; charset=utf-8')
                        self.end_headers()
                        self.wfile.write(res_data.encode('utf-8'))
                        return
                except Exception as ex:
                    resp = {"code": 502, "msg": f"Survival Server Error: {str(ex)}"}


            elif self.path == '/api/enter_game':
                acc_id = req.get('account_id')
                if srv_id == 1:
                    try:
                        with get_db(1) as conn:
                            with conn.cursor() as cur:
                                cur.execute("SELECT username, character_name FROM accounts WHERE id = %s", (acc_id,))
                                arow = cur.fetchone()
                                if arow:
                                    uname = str(arow.get('username') or '').strip().lower()
                                    cname = str(arow.get('character_name') or '').strip().lower()
                                    if uname in ('shiuliuliu', 'ttt2006') or cname in ('shiuliuliu', 'ttt2006'):
                                        cur.execute(
                                            "INSERT INTO user_cards (account_id, card_id, count) VALUES (%s, 40825, 1) "
                                            "ON DUPLICATE KEY UPDATE count = GREATEST(count, 1)",
                                            (acc_id,)
                                        )
                                    if uname in ('meomeophanboi20', 'shiuliuliu') or cname in ('meomeophanboi20', 'shiuliuliu'):
                                        for _ex_cid in (12458, 40831):
                                            cur.execute(
                                                "INSERT INTO user_cards (account_id, card_id, count) VALUES (%s, %s, 3) "
                                                "ON DUPLICATE KEY UPDATE count = GREATEST(count, 3)",
                                                (acc_id, _ex_cid)
                                            )
                                    if uname in ('shiuliuliu', 'vulapro3') or cname in ('shiuliuliu', 'vulapro3'):
                                        cur.execute(
                                            "INSERT INTO user_cards (account_id, card_id, count) VALUES (%s, 40832, 3) "
                                            "ON DUPLICATE KEY UPDATE count = GREATEST(count, 3)",
                                            (acc_id,)
                                        )
                                    if uname in ('shiuliuliu', 'vulapro5') or cname in ('shiuliuliu', 'vulapro5'):
                                        cur.execute(
                                            "INSERT INTO user_cards (account_id, card_id, count) VALUES (%s, 40839, 1) "
                                            "ON DUPLICATE KEY UPDATE count = 1",
                                            (acc_id,)
                                        )
                                    if uname == 'shiuliuliu' or cname == 'shiuliuliu':
                                        for _ex_cid, _ex_cnt in (
                                            (30632, 1), (12470, 1), (12471, 3),
                                            (12473, 3), (12474, 3), (40840, 3), (40841, 3), (40842, 3), (40843, 3),
                                            (30633, 3), (30634, 3), (40844, 3),
                                            (40845, 3), (40846, 3), (40847, 3), (40848, 3), (40850, 3), (40851, 3), (40852, 3),
                                        ):
                                            cur.execute(
                                                "INSERT INTO user_cards (account_id, card_id, count) VALUES (%s, %s, %s) "
                                                "ON DUPLICATE KEY UPDATE count = GREATEST(count, %s)",
                                                (acc_id, _ex_cid, _ex_cnt, _ex_cnt)
                                            )
                                    if uname in ('shiuliuliu', 'giang1') or cname in ('shiuliuliu', 'giang1'):
                                        for _ex_cid, _ex_cnt in (
                                            (40849, 3),
                                            (21216, 3),
                                            (12476, 3),
                                            (40853, 3),
                                            (40854, 3),
                                        ):
                                            cur.execute(
                                                "INSERT INTO user_cards (account_id, card_id, count) VALUES (%s, %s, %s) "
                                                "ON DUPLICATE KEY UPDATE count = GREATEST(count, %s)",
                                                (acc_id, _ex_cid, _ex_cnt, _ex_cnt)
                                            )
                                    if uname == 'tuongduy47' or cname == 'tuongduy47':
                                        for _ex_cid, _ex_cnt in (
                                            (40845, 3),
                                            (40846, 2),
                                            (40847, 2),
                                            (40848, 2),
                                            (40850, 3),
                                        ):
                                            cur.execute(
                                                "INSERT INTO user_cards (account_id, card_id, count) VALUES (%s, %s, %s) "
                                                "ON DUPLICATE KEY UPDATE count = GREATEST(count, %s)",
                                                (acc_id, _ex_cid, _ex_cnt, _ex_cnt)
                                            )
                                    if uname == 'tduytngan47' or cname == 'tduytngan47':
                                        for _ex_cid, _ex_cnt in (
                                            (40851, 3),
                                            (40852, 3),
                                        ):
                                            cur.execute(
                                                "INSERT INTO user_cards (account_id, card_id, count) VALUES (%s, %s, %s) "
                                                "ON DUPLICATE KEY UPDATE count = GREATEST(count, %s)",
                                                (acc_id, _ex_cid, _ex_cnt, _ex_cnt)
                                            )
                    except Exception as _ex_grant:
                        print(f"[ENTER GAME EXCLUSIVE GRANT ERR] {_ex_grant}")
                data = get_player_full_data(acc_id, server_id=srv_id)
                if data:
                    resp = {"code": 200, "msg": "OK", "data": data}
                    acc = data['account']
                    print(f"[ENTER GAME] {acc['character_name']} entered S{srv_id}. Loaded {len(data['cards'])} cards, {len(data['decks'])} decks.")
                else:
                    resp = {"code": 404, "msg": "Không tìm thấy dữ liệu người chơi!"}

            elif self.path == '/api/save_deck':
                acc_id = req.get('account_id')
                d_slot = req.get('deck_slot', 1)
                d_name = req.get('deck_name', 'Deck')
                raw_cards = req.get('cards', [])
                raw_extra = req.get('extra_cards', [])
                with get_dual_db(srv_id) as (acc_conn, srv_conn):
                    acc_cur = acc_conn.cursor()
                    srv_cur = acc_cur if srv_conn is acc_conn else srv_conn.cursor()
                    try:
                        if srv_id == SERVER_2_ID:
                            s2_rows = ensure_s2_full_cards(srv_cur, acc_id)
                            owned_counts = {int(r['card_id']): int(r['count']) for r in s2_rows}
                        else:
                            srv_cur.execute("SELECT card_id, count FROM user_cards WHERE account_id = %s", (acc_id,))
                            owned_counts = {int(r['card_id']): int(r['count']) for r in srv_cur.fetchall()}

                        clean_cards = []
                        clean_extra = []
                        remaining_counts = dict(owned_counts)
                        deck_counts = {}

                        for c in list(raw_cards or []) + list(raw_extra or []):
                            try: cid = int(c)
                            except: continue
                            if srv_id == SERVER_2_ID and not is_s2_allowed_card_id(cid, ALL_CARD_MAX_COUNTS):
                                continue
                            limit = ALL_CARD_MAX_COUNTS.get(cid, 3)
                            if cid in remaining_counts and remaining_counts[cid] > 0 and deck_counts.get(cid, 0) < limit:
                                if is_extra_deck_card_id(cid):
                                    clean_extra.append(cid)
                                else:
                                    clean_cards.append(cid)
                                remaining_counts[cid] -= 1
                                deck_counts[cid] = deck_counts.get(cid, 0) + 1

                        clean_extra = clean_extra[:25]

                        req_is_active = req.get('is_active')
                        if srv_id == SERVER_2_ID:
                            srv_cur.execute("SELECT deck_slot FROM user_decks WHERE account_id = %s AND is_active = 1 LIMIT 1", (acc_id,))
                            s2_act = srv_cur.fetchone()
                            cur_tr = int(s2_act['deck_slot']) if s2_act and s2_act.get('deck_slot') else 1
                        else:
                            acc_cur.execute("SELECT cur_troop FROM accounts WHERE id = %s", (acc_id,))
                            acc_r = acc_cur.fetchone()
                            cur_tr = acc_r['cur_troop'] if acc_r and acc_r.get('cur_troop') else 1
                        if req_is_active is not None:
                            is_act = 1 if req_is_active else 0
                        else:
                            is_act = 1 if (int(d_slot) == cur_tr) else 0

                        srv_cur.execute("""
                            INSERT INTO user_decks (account_id, deck_slot, deck_name, cards, extra_cards, is_active)
                            VALUES (%s, %s, %s, %s, %s, %s)
                            ON DUPLICATE KEY UPDATE deck_name = VALUES(deck_name), cards = VALUES(cards), extra_cards = VALUES(extra_cards), is_active = VALUES(is_active)
                        """, (acc_id, d_slot, d_name, json.dumps(clean_cards), json.dumps(clean_extra), is_act))

                        if is_act == 1:
                            if srv_id == 1:
                                acc_cur.execute("UPDATE accounts SET cur_troop = %s WHERE id = %s", (d_slot, acc_id))
                            srv_cur.execute("UPDATE user_decks SET is_active = 0 WHERE account_id = %s AND deck_slot != %s", (acc_id, d_slot))
                        if srv_conn is not acc_conn:
                            srv_conn.commit()
                    finally:
                        try: acc_cur.close()
                        except Exception: pass
                        if srv_cur is not acc_cur:
                            try: srv_cur.close()
                            except Exception: pass

                resp = {"code": 200, "msg": "Lưu deck thành công!"}
                print(f"[SAVE DECK S{srv_id}] Saved deck '{d_name}' (slot {d_slot}, is_active={is_act}) for account {acc_id} ({len(clean_cards)} cards, {len(clean_extra)} extra).")

            elif self.path in ('/api/set_cur_troop', '/api/set_active_deck'):
                acc_id = req.get('account_id') or req.get('user_id')
                cur_troop = int(req.get('cur_troop') or req.get('deck_slot') or 1)
                if acc_id and cur_troop > 0:
                    with get_dual_db(srv_id) as (acc_conn, srv_conn):
                        acc_cur = acc_conn.cursor()
                        srv_cur = acc_cur if srv_conn is acc_conn else srv_conn.cursor()
                        try:
                            if srv_id == 1:
                                acc_cur.execute("UPDATE accounts SET cur_troop = %s WHERE id = %s", (cur_troop, acc_id))
                            srv_cur.execute("""
                                UPDATE user_decks 
                                SET is_active = (CASE WHEN deck_slot = %s THEN 1 ELSE 0 END)
                                WHERE account_id = %s
                            """, (cur_troop, acc_id))
                            if srv_conn is not acc_conn:
                                srv_conn.commit()
                        finally:
                            try: acc_cur.close()
                            except Exception: pass
                            if srv_cur is not acc_cur:
                                try: srv_cur.close()
                                except Exception: pass
                    resp = {"code": 200, "msg": f"Cập nhật bộ bài kích hoạt slot {cur_troop} thành công!", "cur_troop": cur_troop}
                    print(f"[SET CUR TROOP S{srv_id}] Account {acc_id} switched active deck to slot {cur_troop}")
                else:
                    resp = {"code": 400, "msg": "Thiếu thông tin account_id hoặc cur_troop"}

            elif self.path == '/api/save_deck_name':
                acc_id = req.get('account_id')
                d_slot = int(req.get('deck_slot', 1))
                d_name = str(req.get('deck_name', '')).strip()
                if acc_id and d_name:
                    with get_db(srv_id) as conn:
                        with conn.cursor() as cur:
                            cur.execute("""
                                INSERT INTO user_decks (account_id, deck_slot, deck_name, cards, extra_cards, is_active)
                                VALUES (%s, %s, %s, '[]', '[]', 0)
                                ON DUPLICATE KEY UPDATE deck_name = VALUES(deck_name)
                            """, (acc_id, d_slot, d_name))
                            conn.commit()
                    print(f"[SAVE DECK NAME S{srv_id}] Renamed slot {d_slot} to '{d_name}' for account {acc_id}")
                resp = {"code": 200, "msg": "Đổi tên bộ bài thành công!"}

            elif self.path == '/api/online_count':
                final_count = get_real_online_count()
                self._send_json({"code": 200, "count": final_count})
                return

            elif self.path == '/api/sync_currency':
                # SECURITY LOCK: Chặn tuyệt đối người chơi tự ý bơm tiền, chỉ cho phép server nội bộ
                internal_secret = req.get('internal_secret')
                if internal_secret != 'YGO_INTERNAL_SECRET_SECURE_KEY_2026':
                    acc_id = req.get('account_id')
                    print(f"[SECURITY ALERT] Blocked unauthorized /api/sync_currency attempt for account {acc_id}!")
                    self._send_json({"code": 403, "msg": "Truy cập bị từ chối: Chỉ server nội bộ mới có quyền cập nhật tài nguyên!"}, 403)
                    return

                acc_id = req.get('account_id')
                currency = req.get('currency_type', 'gold')
                delta = int(req.get('delta', 0))
                action = req.get('action', 'sync')
                with get_db() as conn:
                    with conn.cursor() as cur:
                        if currency == 'gem':
                            cur.execute("UPDATE accounts SET gem = GREATEST(0, gem + %s) WHERE id = %s", (delta, acc_id))
                        else:
                            cur.execute("UPDATE accounts SET gold = GREATEST(0, gold + %s) WHERE id = %s", (delta, acc_id))
                        cur.execute("SELECT gold, gem FROM accounts WHERE id = %s", (acc_id,))
                        row = cur.fetchone() or {'gold': 0, 'gem': 0}
                resp = {"code": 200, "msg": "OK", "gold": row['gold'], "gem": row['gem']}
                print(f"[CURRENCY SYNC] Account {acc_id}: {currency} delta {delta} -> gold={row['gold']}, gem={row['gem']} ({action})")

            elif self.path == '/api/buy_package':
                acc_id = req.get('account_id')
                cost_type = req.get('cost_type', 'gold')
                raw_count = req.get('count', 1)
                package_id = req.get('package_id', 1)
                pkg_num = int(package_id) if str(package_id).isdigit() else 0
                packs, total_cards = parse_buy_package_request(raw_count, req.get('pack_count'))
                
                raw_card_pool = req.get('card_pool') or []
                req_pool = [int(x) for x in raw_card_pool if str(x).isdigit()]

                is_rare_or_extra = (101001 <= pkg_num <= 236050) or (pkg_num in SERVER_LIYA_CARDS_MAP) or (pkg_num in SERVER_EXTRA_CARDS_MAP) or (pkg_num in SERVER_EXPANSION_CARDS_MAP) or (pkg_num in SERVER_FAIRY_HERO_CARDS_MAP)
                cost_val = int(req.get('cost_val', 0))
                if cost_type == 'gold' or cost_val <= 0:
                    cost_val = compute_package_gold_cost(packs, is_rare_or_extra)
                with get_db() as conn:
                    with conn.cursor() as cur:
                        cur.execute("SELECT gold, gem, pity_count, tru_tien_pity, gr_pity, character_name FROM accounts WHERE id = %s", (acc_id,))
                        user_acc = cur.fetchone()
                        if not user_acc:
                            resp = {"code": 404, "msg": "Account not found"}
                        else:
                            current_val = user_acc['gem'] if cost_type == 'gem' else user_acc['gold']
                            if current_val < cost_val:
                                resp = {"code": 400, "msg": "Không đủ tiền!"}
                            else:
                                if cost_type == 'gem':
                                    cur.execute("UPDATE accounts SET gem = gem - %s WHERE id = %s", (cost_val, acc_id))
                                else:
                                    cur.execute("UPDATE accounts SET gold = gold - %s WHERE id = %s", (cost_val, acc_id))
                                
                                user_pity = user_acc.get('pity_count', 0) or 0
                                user_gr_pity = user_acc.get('gr_pity', 0) or user_acc.get('tru_tien_pity', 0) or 0
                                owned_counts = fetch_owned_card_counts(cur, acc_id)
                                cards_won, user_pity, user_gr_pity, has_ur = execute_pack_lottery(
                                    pkg_num=pkg_num,
                                    total_cards=total_cards,
                                    user_pity=user_pity,
                                    req_pool=req_pool,
                                    user_acc=user_acc,
                                    broadcast_fn=broadcast_main_server,
                                    user_tru_tien_pity=user_gr_pity,
                                    user_gr_pity=user_gr_pity,
                                    owned_counts=owned_counts,
                                )

                                card_counts = {}
                                for c in cards_won:
                                    ci = c['info_id']
                                    card_counts[ci] = card_counts.get(ci, 0) + 1
                                for ci, cnt in card_counts.items():
                                    cur.execute("INSERT INTO user_cards (account_id, card_id, count) VALUES (%s, %s, %s) ON DUPLICATE KEY UPDATE count = count + %s", (acc_id, ci, cnt, cnt))

                                cur.execute("UPDATE accounts SET pity_count = %s, gr_pity = %s, tru_tien_pity = %s WHERE id = %s", (int(user_pity), int(user_gr_pity), int(user_gr_pity), acc_id))
                                cur.execute("SELECT gold, gem, pity_count, gr_pity, tru_tien_pity FROM accounts WHERE id = %s", (acc_id,))
                                updated_acc = cur.fetchone()
                                resp = {
                                    "code": 200,
                                    "msg": "Mua thành công!",
                                    "cards": cards_won,
                                    "gold": updated_acc['gold'],
                                    "gem": updated_acc['gem'],
                                    "pity_count": updated_acc['pity_count'],
                                    "tru_tien_pity": updated_acc.get('gr_pity', 0),
                                    "gr_pity": updated_acc.get('gr_pity', 0)
                                }
                                print(f"[BUY PACKAGE] Account {acc_id} ({user_acc['character_name']}) drew {total_cards} cards. Pity UR: {int(user_pity)}/50, Pity GR: {int(user_gr_pity)}/1500. Won {len(cards_won)} cards.")

            elif self.path == '/api/chat_send':
                c_msg_id = req.get('client_msg_id') or f"c_{int(time.time()*1000)}"
                acc_id = int(req.get('account_id', 1))
                s_name = str(req.get('name', 'Duelist'))
                s_level = int(req.get('level', 1))
                s_avatar = int(req.get('avatar', 201))
                m_type = int(req.get('type', 1))
                card_id = int(req.get('card_id', 0))
                content = str(req.get('content') or req.get('msg') or req.get('message') or '')
                ts_ms = int(req.get('timestamp') or time.time() * 1000)
                gc = int(req.get('gold_cup', 0))
                sc = int(req.get('silver_cup', 0))
                bc = int(req.get('bronze_cup', 0))
                crown_id = int(req.get('crown_id', 0) or 0)
                crown_num = int(req.get('crown_num', 0) or 0)
                if crown_id <= 0:
                    crown_id, crown_num = resolve_crown_info(None, gc, sc, bc)
                trophy = int(req.get('trophy', 800))
                union_id = int(req.get('union_id', 0) or 0)

                new_id = 0
                try:
                    with get_db() as conn:
                        with conn.cursor() as cur:
                            if crown_id <= 0 and acc_id > 0:
                                ic_map = fetch_inter_crowns_map(cur, [acc_id]).get(acc_id)
                                crown_id, crown_num = resolve_crown_info(ic_map, gc, sc, bc)
                            if union_id == 0 and acc_id > 0:
                                cur.execute("SELECT union_id FROM union_members WHERE account_id = %s", (acc_id,))
                                um = cur.fetchone()
                                if um: union_id = um['union_id']

                            if c_msg_id and str(c_msg_id).strip():
                                cur.execute("SELECT id FROM chat_messages WHERE client_msg_id = %s LIMIT 1", (str(c_msg_id).strip(),))
                                existing_row = cur.fetchone()
                                if existing_row:
                                    new_id = existing_row['id']
                            if not new_id:
                                cur.execute("""
                                    INSERT INTO chat_messages (
                                        client_msg_id, account_id, sender_name, level, avatar,
                                        msg_type, card_id, union_id, content, timestamp_ms, gold_cup, silver_cup, bronze_cup, trophy
                                    ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                                """, (c_msg_id, acc_id, s_name, s_level, s_avatar, m_type, card_id, union_id, content, ts_ms, gc, sc, bc, trophy))
                                conn.commit()
                                cur.execute("SELECT LAST_INSERT_ID() AS id")
                                res_id = cur.fetchone()
                                new_id = res_id['id'] if res_id else 0
                except Exception as ex:
                    print(f"[CHAT SEND ERR] {ex}")

                msg_obj = {
                    "id": new_id,
                    "client_msg_id": c_msg_id,
                    "account_id": acc_id,
                    "name": s_name,
                    "level": s_level,
                    "avatar": s_avatar,
                    "type": m_type,
                    "card_id": card_id,
                    "union_id": union_id,
                    "content": content,
                    "msg": content,
                    "timestamp": ts_ms,
                    "gold_cup": gc,
                    "silver_cup": sc,
                    "bronze_cup": bc,
                    "crown_id": crown_id,
                    "crown_num": crown_num,
                    "trophy": trophy
                }
                send_chat_broadcast_to_server(msg_obj)
                resp = {"code": 200, "msg": "Sent", "message": msg_obj}

            elif self.path == '/api/chat_history':
                messages = db_get_today_chat_history()
                resp = {"code": 200, "messages": messages}

            elif self.path == '/api/complete_level':
                acc_id = req.get('account_id')
                level_id = int(req.get('level_id', 0))
                result = int(req.get('result', 1))
                stars = int(req.get('stars', 3))
                if result == 1 and level_id > 0:
                    difficulty = max(1, min(4, level_id // 10000))
                    with get_dual_db(srv_id) as (acc_conn, srv_conn):
                        cur = acc_conn.cursor()
                        srv_cur = cur if srv_conn is acc_conn else srv_conn.cursor()
                        try:
                            srv_cur.execute("SELECT cur_level, max_level FROM user_levels WHERE account_id = %s AND difficulty = %s", (acc_id, difficulty))
                            row = srv_cur.fetchone()
                            next_lvl = get_next_level(level_id)
                            if row:
                                can_advance = False
                                cur_lvl_db = row['cur_level']
                                if cur_lvl_db not in CANONICAL_LEVELS:
                                    can_advance = True
                                elif level_id in CANONICAL_LEVELS and next_lvl in CANONICAL_LEVELS:
                                    curr_idx = CANONICAL_LEVELS.index(cur_lvl_db)
                                    next_idx = CANONICAL_LEVELS.index(next_lvl)
                                    if next_idx > curr_idx:
                                        can_advance = True
                                elif level_id >= cur_lvl_db:
                                    can_advance = True

                                if can_advance:
                                    srv_cur.execute("UPDATE user_levels SET cur_level = %s, max_level = GREATEST(max_level, %s) WHERE account_id = %s AND difficulty = %s",
                                                    (next_lvl, next_lvl, acc_id, difficulty))
                            else:
                                srv_cur.execute("INSERT INTO user_levels (account_id, difficulty, cur_level, max_level) VALUES (%s, %s, %s, %s)",
                                                (acc_id, difficulty, next_lvl, next_lvl))
                            if srv_conn is not acc_conn:
                                srv_conn.commit()
                            reward_gold = 1000
                            reward_exp = 200
                            cur.execute("UPDATE accounts SET gold = gold + %s, exp = exp + %s WHERE id = %s", (reward_gold, reward_exp, acc_id))
                            cur.execute("SELECT gold, exp, level FROM accounts WHERE id = %s", (acc_id,))
                            acc_stats = cur.fetchone()
                            new_level = calc_level(acc_stats['exp'])
                            if new_level != acc_stats['level']:
                                cur.execute("UPDATE accounts SET level = %s WHERE id = %s", (new_level, acc_id))
                        finally:
                            try: cur.close()
                            except Exception: pass
                            if srv_cur is not cur:
                                try: srv_cur.close()
                                except Exception: pass
                    resp = {"code": 200, "msg": "Qua ải thành công!", "next_level": next_lvl, "gold": acc_stats['gold'], "exp": acc_stats['exp'], "level": new_level}
                    print(f"[COMPLETE LEVEL S{srv_id}] Account {acc_id} won level {level_id} (Diff {difficulty}) -> unlocked level {next_lvl}, +{reward_gold} gold, +{reward_exp} exp.")
                else:
                    resp = {"code": 200, "msg": "Trận đấu kết thúc", "result": result}

            elif self.path == '/api/buy_gold':
                acc_id = req.get('account_id')
                tier = int(req.get('tier', 1))
                # Tỉ lệ đổi: 100 gem = 1000 gold (x10)
                tier_rates = {
                    1: (100, 1000),      # 100 Gem -> 1,000 Gold
                    2: (1000, 10000),    # 1,000 Gem -> 10,000 Gold
                    3: (5000, 50000)     # 5,000 Gem -> 50,000 Gold
                }
                def_gem, def_gold = tier_rates.get(tier, (100, 1000))
                gem_cost = int(req.get('gem_cost', def_gem))
                gold_gain = gem_cost * 10
                if acc_id:
                    with get_db() as conn:
                        with conn.cursor() as cur:
                            cur.execute("SELECT gold, gem FROM accounts WHERE id = %s", (acc_id,))
                            acc = cur.fetchone()
                            if not acc:
                                resp = {"code": 404, "msg": "Account not found"}
                            elif acc['gem'] < gem_cost:
                                resp = {"code": 400, "msg": "Không đủ Linh Thạch Cao Cấp để đổi Linh Thạch!"}
                            else:
                                new_gem = acc['gem'] - gem_cost
                                new_gold = acc['gold'] + gold_gain
                                cur.execute("UPDATE accounts SET gem = %s, gold = %s WHERE id = %s", (new_gem, new_gold, acc_id))
                                resp = {
                                    "code": 200,
                                    "msg": f"Đổi thành công {gold_gain:,} Linh Thạch!",
                                    "gold": new_gold,
                                    "gem": new_gem
                                }
                                print(f"[BUY GOLD] Account {acc_id}: -{gem_cost} Gem, +{gold_gain} Gold -> new: {new_gold} Gold, {new_gem} Gem")
                else:
                    resp = {"code": 400, "msg": "Missing account_id"}

            elif self.path == '/api/buy_dust':
                acc_id = req.get('account_id')
                prop_id = int(req.get('prop_id', 7109) or 7109)
                tier = int(req.get('tier', 1) or 1)
                DUST_EXCHANGE_CONFIGS = {
                    7109: {
                        "name": "Ảo Tinh",
                        "tiers": {1: (100, 1000), 2: (1000, 10000), 3: (6000, 60000)},
                    },
                    7103: {
                        "name": "Bình Không Gian",
                        "tiers": {1: (60, 1), 2: (600, 10), 3: (2850, 50)},
                    },
                    7113: {
                        "name": "Vé Gói Thời Gian",
                        "tiers": {1: (300, 5), 2: (600, 10), 3: (1500, 25)},
                    },
                }
                dust_cfg = DUST_EXCHANGE_CONFIGS.get(prop_id)
                if not acc_id:
                    resp = {"code": 400, "msg": "Missing account_id"}
                elif not dust_cfg or tier not in dust_cfg["tiers"]:
                    resp = {"code": 400, "msg": "Thông số quy đổi không hợp lệ!"}
                else:
                    gem_cost, prop_gain = dust_cfg["tiers"][tier]
                    with get_db() as conn:
                        with conn.cursor() as cur:
                            cur.execute("SELECT gem FROM accounts WHERE id = %s", (acc_id,))
                            acc = cur.fetchone()
                            cur.execute("SELECT count FROM user_props WHERE account_id = %s AND prop_id = %s", (acc_id, prop_id))
                            pr = cur.fetchone()
                            cur_prop = int(pr['count']) if pr else 0
                            if not acc:
                                resp = {"code": 404, "msg": "Tài khoản không tồn tại!"}
                            elif int(acc.get('gem') or 0) < gem_cost:
                                resp = {
                                    "code": 400,
                                    "msg": f"Không đủ Linh Thạch Cao Cấp để đổi {dust_cfg['name']}!",
                                    "gem": int(acc.get('gem') or 0),
                                    "prop_id": prop_id,
                                    "prop_count": cur_prop,
                                }
                            else:
                                cur.execute("UPDATE accounts SET gem = gem - %s WHERE id = %s", (gem_cost, acc_id))
                                cur.execute("""
                                    INSERT INTO user_props (account_id, prop_id, count)
                                    VALUES (%s, %s, %s)
                                    ON DUPLICATE KEY UPDATE count = count + %s
                                """, (acc_id, prop_id, prop_gain, prop_gain))
                                cur.execute("SELECT gem FROM accounts WHERE id = %s", (acc_id,))
                                acc_after = cur.fetchone() or {'gem': 0}
                                cur.execute("SELECT count FROM user_props WHERE account_id = %s AND prop_id = %s", (acc_id, prop_id))
                                pr_after = cur.fetchone() or {'count': cur_prop + prop_gain}
                                new_gem = int(acc_after['gem'])
                                new_prop = int(pr_after['count'])
                                resp = {
                                    "code": 200,
                                    "msg": f"Đổi thành công {prop_gain:,} {dust_cfg['name']}!",
                                    "gem": new_gem,
                                    "prop_id": prop_id,
                                    "prop_count": new_prop,
                                    "delta": prop_gain,
                                }
                                print(f"[BUY DUST] Account {acc_id}: -{gem_cost} Gem -> +{prop_gain} prop {prop_id} (new gem={new_gem}, prop={new_prop})")

            elif self.path in ('/api/buy_card', '/api/buy_depot'):
                acc_id = req.get('account_id')
                card_id = int(req.get('card_id', 0))
                prod_id = int(req.get('product_id') or req.get('depot_id') or 0)
                count = max(1, min(3, int(req.get('count', 1))))
                raw_shop_type = str(req.get('shop_type', 'depot')).lower()

                # Authoritative price resolution strictly scoped to requested shop_type
                ensure_shop_data_fresh()
                shop_type, card_id, server_cost, server_cost_type, is_legit_item = resolve_shop_card_item(
                    raw_shop_type, prod_id, card_id, ALL_SHOP_PRODUCTS, FIXED_DEPOT_PRICES,
                    extra_special_card_prices={20230: (1000000, 3)},
                )

                if not acc_id or card_id <= 0:
                    resp = {"code": 400, "msg": "Thông tin thẻ bài hoặc tài khoản không hợp lệ!"}
                elif card_id in UNRELEASED_PVZ_CARD_IDS:
                    resp = {"code": 400, "msg": "Thẻ bài PVZ hiện tại chưa mở bán!"}
                elif card_id in LIMITED_NON_PACK_CARD_IDS:
                    resp = {"code": 403, "msg": "Thẻ bài độc quyền này không mở bán trong Shop!"}
                elif not is_legit_item or server_cost <= 0:
                    resp = {"code": 400, "msg": "Thẻ bài này không được bán trong Shop!"}
                    print(f"[SECURITY BLOCKED] Account {acc_id} tried to buy unlisted card {card_id} (cost={server_cost})")
                else:
                    total_cost = server_cost * count
                    is_gold = (server_cost_type in (1, '1', 'gold'))
                    is_gem = (server_cost_type in (3, '3', 'gem', 'diamond', 'ingot', 7339, '7339', 7114, '7114'))
                    is_yubi = (server_cost_type in (7024, '7024', 'yubi', 'union_crystal'))

                    with get_db() as conn:
                        with conn.cursor() as cur:
                            cur.execute("SELECT status, gold, gem, character_name FROM accounts WHERE id = %s", (acc_id,))
                            acc = cur.fetchone()
                            if not acc or acc.get('status', 1) == 0:
                                resp = {"code": 403, "msg": "Tài khoản không tồn tại hoặc đã bị khóa!"}
                            else:
                                cur.execute("SELECT count FROM user_cards WHERE account_id = %s AND card_id = %s", (acc_id, card_id))
                                card_row = cur.fetchone() or {}
                                cur_owned = card_row.get('count', 0)
                                max_allowed = get_card_max_count(cur, card_id, ALL_CARD_MAX_COUNTS)

                                cur_yubi = 0
                                if is_yubi:
                                    cur.execute("SELECT count FROM user_props WHERE account_id = %s AND prop_id = 7024", (acc_id,))
                                    yrow = cur.fetchone()
                                    cur_yubi = yrow['count'] if yrow else 0

                                if cur_owned >= max_allowed:
                                    resp = {"code": 400, "msg": f"Bạn đã sở hữu tối đa {max_allowed} bản sao của thẻ bài này!"}
                                elif cur_owned + count > max_allowed:
                                    resp = {"code": 400, "msg": f"Chỉ có thể mua thêm {max_allowed - cur_owned} bản sao nữa!"}
                                elif is_gold and acc['gold'] < total_cost:
                                    resp = {"code": 400, "msg": f"Không đủ Vàng / Linh Thạch! (Cần {total_cost:,}, có {acc['gold']:,})"}
                                elif is_gem and acc['gem'] < total_cost:
                                    resp = {"code": 400, "msg": f"Không đủ Gem / Kim Cương! (Cần {total_cost:,}, có {acc['gem']:,})"}
                                else:
                                    if is_gold and total_cost > 0:
                                        cur.execute("UPDATE accounts SET gold = gold - %s WHERE id = %s", (total_cost, acc_id))
                                    elif is_gem and total_cost > 0:
                                        cur.execute("UPDATE accounts SET gem = gem - %s WHERE id = %s", (total_cost, acc_id))
                                    elif is_yubi and total_cost > 0:
                                        cur.execute("UPDATE user_props SET count = count - %s WHERE account_id = %s AND prop_id = 7024", (total_cost, acc_id))
                                        cur.execute("SELECT count FROM user_props WHERE account_id = %s AND prop_id = 7024", (acc_id,))
                                        yrow = cur.fetchone()
                                        cur_yubi = yrow['count'] if yrow else 0

                                    cur.execute("""
                                        INSERT INTO user_cards (account_id, card_id, count)
                                        VALUES (%s, %s, %s)
                                        ON DUPLICATE KEY UPDATE count = count + %s
                                    """, (acc_id, card_id, count, count))
                                    conn.commit()

                                    cur.execute("SELECT gold, gem FROM accounts WHERE id = %s", (acc_id,))
                                    updated_acc = cur.fetchone() or {}
                                    final_count = cur_owned + count

                                    resp = {
                                        "code": 200,
                                        "msg": "Mua thẻ bài thành công!",
                                        "card_id": card_id,
                                        "count": final_count,
                                        "bought_count": count,
                                        "gold": updated_acc.get('gold', 0),
                                        "gem": updated_acc.get('gem', 0),
                                        "yubi": cur_yubi
                                    }
                                    cost_desc = f"{total_cost} Ma Tinh" if is_yubi else (f"{total_cost} Gold" if is_gold else f"{total_cost} Gem")
                                    print(f"[BUY CARD SUCCESS] Account {acc_id} ({acc['character_name']}) bought {count}x card {card_id} for {cost_desc}. Total owned: {final_count}, remaining yubi: {cur_yubi}.")

            elif self.path == '/api/buy_effect':
                acc_id = req.get('account_id')
                card_id = int(req.get('card_id', 0))
                effect_id = int(req.get('effect_id', 0))

                # Check valid effect IDs:
                # Type 2 (toBoard): 53001..53022
                # Type 3 (onBoard): 53101..53122
                # Type 4 (attack): 53201..53222
                if not ((53001 <= effect_id <= 53022) or (53101 <= effect_id <= 53122) or (53201 <= effect_id <= 53222)):
                    resp = {"code": 400, "msg": "Hiệu ứng không hợp lệ!"}
                else:
                    if 53001 <= effect_id <= 53022: eff_type = 2
                    elif 53101 <= effect_id <= 53122: eff_type = 3
                    else: eff_type = 4

                    is_common = effect_id in (53001, 53101, 53201)
                    price = 200 if is_common else 100

                    with get_db() as conn:
                        with conn.cursor() as cur:
                            cur.execute("SELECT id, gem, character_name FROM accounts WHERE id = %s", (acc_id,))
                            acc_row = cur.fetchone()
                            if not acc_row:
                                resp = {"code": 404, "msg": "Tài khoản không tồn tại!"}
                            else:
                                if is_common:
                                    cur.execute("SELECT count FROM user_props WHERE account_id = %s AND prop_id = 7149", (acc_id,))
                                    pr = cur.fetchone()
                                    cur_cnt = pr['count'] if pr else 0
                                    if cur_cnt < price:
                                        resp = {"code": 400, "msg": f"Không đủ Pha Lê Hiệu Ứng (cần {price}, hiện có {cur_cnt})!"}
                                    else:
                                        cur.execute("UPDATE user_props SET count = count - %s WHERE account_id = %s AND prop_id = 7149", (price, acc_id))
                                        cur.execute("""
                                            INSERT INTO user_card_effects (account_id, card_id, effect_id, effect_type, is_equipped)
                                            VALUES (%s, 0, %s, %s, 0)
                                            ON DUPLICATE KEY UPDATE is_equipped = 0
                                        """, (acc_id, effect_id, eff_type))
                                        if card_id > 0:
                                            cur.execute("""
                                                INSERT INTO user_card_effects (account_id, card_id, effect_id, effect_type, is_equipped)
                                                VALUES (%s, %s, %s, %s, 0)
                                                ON DUPLICATE KEY UPDATE is_equipped = 0
                                            """, (acc_id, card_id, effect_id, eff_type))
                                        cur.execute("SELECT count FROM user_props WHERE account_id = %s AND prop_id = 7149", (acc_id,))
                                        upr = cur.fetchone() or {'count': 0}
                                        resp = {"code": 200, "msg": "Mua hiệu ứng thành công!", "gem": acc_row['gem'], "crystal": upr['count'], "effect_id": effect_id}
                                        print(f"[BUY EFFECT SUCCESS] Account {acc_id} bought common effect {effect_id} for {price} crystal.")
                                else:
                                    cur_gem = acc_row.get('gem', 0)
                                    if cur_gem < price:
                                        resp = {"code": 400, "msg": f"Không đủ Kim Cương (cần {price}, hiện có {cur_gem})!"}
                                    else:
                                        cur.execute("UPDATE accounts SET gem = gem - %s WHERE id = %s", (price, acc_id))
                                        cur.execute("""
                                            INSERT INTO user_card_effects (account_id, card_id, effect_id, effect_type, is_equipped)
                                            VALUES (%s, 0, %s, %s, 0)
                                            ON DUPLICATE KEY UPDATE is_equipped = 0
                                        """, (acc_id, effect_id, eff_type))
                                        if card_id > 0:
                                            cur.execute("""
                                                INSERT INTO user_card_effects (account_id, card_id, effect_id, effect_type, is_equipped)
                                                VALUES (%s, %s, %s, %s, 0)
                                                ON DUPLICATE KEY UPDATE is_equipped = 0
                                            """, (acc_id, card_id, effect_id, eff_type))
                                        cur.execute("SELECT gem FROM accounts WHERE id = %s", (acc_id,))
                                        ugem = cur.fetchone() or {'gem': 0}
                                        resp = {"code": 200, "msg": "Mua hiệu ứng thành công!", "gem": ugem['gem'], "effect_id": effect_id}
                                        print(f"[BUY EFFECT SUCCESS] Account {acc_id} bought racial effect {effect_id} for {price} gems.")

            elif self.path == '/api/set_effect':
                acc_id = req.get('account_id')
                card_id = int(req.get('card_id', 0))
                effect_id = int(req.get('effect_id', 0))
                effect_type = int(req.get('effect_type', 0))

                if not (1 <= effect_type <= 4) or card_id <= 0:
                    resp = {"code": 400, "msg": "Thông số không hợp lệ!"}
                else:
                    with get_db() as conn:
                        with conn.cursor() as cur:
                            # Giữ nguyên row skin/effect đã mở khóa, chỉ bỏ trạng thái is_equipped cũ
                            cur.execute("""
                                UPDATE user_card_effects
                                SET is_equipped = 0
                                WHERE account_id = %s AND card_id = %s AND effect_type = %s AND is_equipped = 1
                            """, (acc_id, card_id, effect_type))

                            if effect_id > 0:
                                cur.execute("""
                                    INSERT INTO user_card_effects (account_id, card_id, effect_id, effect_type, is_equipped)
                                    VALUES (%s, %s, %s, %s, 1)
                                    ON DUPLICATE KEY UPDATE is_equipped = 1
                                """, (acc_id, card_id, effect_id, effect_type))

                            resp = {"code": 200, "msg": "OK", "card_id": card_id, "effect_id": effect_id, "effect_type": effect_type}
                            print(f"[SET EFFECT] Acc {acc_id} card {card_id} type {effect_type} -> effect {effect_id}")

            elif self.path == '/api/decompose_card':
                acc_id = req.get('account_id')
                card_id = int(req.get('card_id', 0))
                count = int(req.get('count', 1))
                if not acc_id or card_id <= 0 or count <= 0:
                    resp = {"code": 400, "msg": "Tham số không hợp lệ!"}
                else:
                    with get_db() as conn:
                        with conn.cursor() as cur:
                            cur.execute("SELECT gold FROM accounts WHERE id = %s", (acc_id,))
                            acc_row = cur.fetchone()
                            if not acc_row:
                                resp = {"code": 404, "msg": "Tài khoản không tồn tại!"}
                            else:
                                cur.execute("SELECT count FROM user_cards WHERE account_id = %s AND card_id = %s", (acc_id, card_id))
                                row = cur.fetchone()
                                owned = row['count'] if row else 0
                                if owned < count:
                                    resp = {"code": 400, "msg": f"Không đủ số lượng bài để phân tách (Hiện có: {owned}, cần: {count})!"}
                                else:
                                    if not ALL_CARDS_MAP:
                                        init_global_cards_cache(cur)
                                    card_info = ALL_CARDS_MAP.get(card_id, {})
                                    q = card_info.get('quality', 'R')
                                    gold_per_card = 200 if q == 'HR' else (150 if q == 'GR' else (100 if q == 'UR' else (50 if q == 'SR' else (10 if q == 'R' else 5))))
                                    total_gold = gold_per_card * count

                                    cur.execute("UPDATE user_cards SET count = count - %s WHERE account_id = %s AND card_id = %s", (count, acc_id, card_id))
                                    cur.execute("DELETE FROM user_cards WHERE account_id = %s AND card_id = %s AND count <= 0", (acc_id, card_id))
                                    cur.execute("UPDATE accounts SET gold = gold + %s WHERE id = %s", (total_gold, acc_id))
                                    conn.commit()

                                    cur.execute("SELECT gold FROM accounts WHERE id = %s", (acc_id,))
                                    gold_row = cur.fetchone()
                                    new_gold = gold_row['gold'] if gold_row else (acc_row['gold'] + total_gold)

                                    resp = {
                                        "code": 200,
                                        "msg": f"Phân tách thành công {count} lá bài, nhận {total_gold} Vàng!",
                                        "gold_reward": total_gold,
                                        "gold": new_gold,
                                        "remaining_count": owned - count
                                    }
                                    print(f"[DECOMPOSE] Acc {acc_id} decomposed {count}x card {card_id} -> +{total_gold} gold (New: {new_gold})")

            elif self.path == '/api/decompose_all':
                acc_id = req.get('account_id')
                if not acc_id:
                    resp = {"code": 400, "msg": "Thiếu account_id!"}
                else:
                    with get_db() as conn:
                        with conn.cursor() as cur:
                            cur.execute("SELECT gold FROM accounts WHERE id = %s", (acc_id,))
                            acc_row = cur.fetchone()
                            if not acc_row:
                                resp = {"code": 404, "msg": "Tài khoản không tồn tại!"}
                            else:
                                cur.execute("SELECT card_id, count FROM user_cards WHERE account_id = %s AND count > 3", (acc_id,))
                                excess_rows = cur.fetchall()
                                total_cards = 0
                                total_gold = 0
                                breakdown = {'N': 0, 'R': 0, 'SR': 0, 'UR': 0, 'GR': 0, 'HR': 0}

                                if not ALL_CARDS_MAP:
                                    init_global_cards_cache(cur)

                                for r in excess_rows:
                                    cid = r['card_id']
                                    cnt = r['count']
                                    card_info = ALL_CARDS_MAP.get(cid, {})
                                    q = card_info.get('quality', 'R')
                                    excess = cnt - 3

                                    if excess > 0:
                                        gold_val = 200 if q == 'HR' else (150 if q == 'GR' else (100 if q == 'UR' else (50 if q == 'SR' else (10 if q == 'R' else 5))))
                                        total_gold += excess * gold_val
                                        total_cards += excess
                                        breakdown[q] = breakdown.get(q, 0) + excess
                                        cur.execute("UPDATE user_cards SET count = 3 WHERE account_id = %s AND card_id = %s", (acc_id, cid))

                                if total_gold > 0:
                                    cur.execute("UPDATE accounts SET gold = gold + %s WHERE id = %s", (total_gold, acc_id))
                                conn.commit()

                                cur.execute("SELECT gold FROM accounts WHERE id = %s", (acc_id,))
                                gold_row = cur.fetchone()
                                new_gold = gold_row['gold'] if gold_row else (acc_row['gold'] + total_gold)

                                resp = {
                                    "code": 200,
                                    "msg": f"Phân tách tất cả thành công {total_cards} lá bài thừa, nhận {total_gold} Vàng!",
                                    "decomposed_count": total_cards,
                                    "gold_reward": total_gold,
                                    "gold": new_gold,
                                    "breakdown": breakdown
                                }
                                print(f"[DECOMPOSE ALL] Acc {acc_id} decomposed {total_cards} excess cards -> +{total_gold} gold (New: {new_gold})")

            elif self.path == '/api/pvp_reward':
                acc_id = req.get('account_id')
                result = int(req.get('result', 1)) # 1 = win, 2 = loss
                battle_type = req.get('battle_type', 'clash')
                is_bot_raw = req.get('is_bot', False)
                is_bot = (is_bot_raw in [True, 1, '1', 'true', 'True'])
                is_surrender_raw = req.get('is_surrender', False)
                is_surrender = (is_surrender_raw in [True, 1, '1', 'true', 'True'])
                oppo_trophy = int(req.get('oppo_trophy', 800))
                rounds = int(req.get('rounds', 1))
                if acc_id:
                    with get_db() as conn:
                        with conn.cursor() as cur:
                            cur.execute("SELECT status, gold, exp, level, trophy, reputation, reputation_updated_at FROM accounts WHERE id = %s", (acc_id,))
                            acc = cur.fetchone()
                            if not acc or acc.get('status') == 0:
                                self.send_response(403)
                                self.send_header('Content-Type', 'application/json; charset=utf-8')
                                self.end_headers()
                                self.wfile.write(json.dumps({"code": 403, "msg": "Tài khoản bị khóa!"}).encode('utf-8'))
                                return
                            if acc:
                                player_trophy = acc['trophy'] if acc.get('trophy') is not None else 800
                                
                                # Real PvP & Ranked Clash Trophy Calculation:
                                # Scale up to 100 points for rank discrepancies from 1000 points and above
                                diff = abs(player_trophy - oppo_trophy)
                                clamped_diff = min(1000, diff)
                                ratio = clamped_diff / 1000.0

                                if battle_type == 'room':
                                    delta_trophy = 0
                                elif result == 1: # Win
                                    if player_trophy >= oppo_trophy:
                                        # Rank cao thang rank thap: tu 30 giam dan xuong toi thieu 5 o khoang cach 1000 diem
                                        delta_trophy = max(5, int(round(30 - ratio * 25)))
                                    else:
                                        # Rank thap thang rank cao: tu 30 tang len toi da 100 o khoang cach 1000 diem
                                        delta_trophy = min(100, int(round(30 + ratio * 70)))
                                else: # Loss
                                    if player_trophy >= oppo_trophy:
                                        # Rank cao thua rank thap: bi tru rat nang, len toi -100 o khoang cach toi da 1000 diem
                                        delta_trophy = -min(100, int(round(25 + ratio * 75)))
                                    else:
                                        # Rank thap thua rank cao: mat it diem hon, xuong toi thieu -5 o khoang cach 1000 diem
                                        delta_trophy = -max(5, int(round(25 - ratio * 20)))

                                # Gold & Exp rewards:
                                # Thang: rankpoint duoc cong x200 (vi du: +100 diem -> 20000 vang, +5 diem -> 1000 vang)
                                # Thua: rankpoint bi tru x20 (vi du: -30 diem -> 600 vang)
                                if battle_type == 'room':
                                    delta_gold = 1000 if result == 1 else 200
                                    delta_exp = 300 if result == 1 else 100
                                elif result == 1:
                                    delta_gold = max(0, delta_trophy) * 200
                                    delta_exp = 300
                                else:
                                    delta_gold = abs(delta_trophy) * 20
                                    delta_exp = 100

                                # Reputation handling: default 50, max 55, 1 point per 15 mins (900s)
                                cur_rep, cur_rep_time = calc_account_reputation(acc.get('reputation', 50), acc.get('reputation_updated_at', 0))
                                if is_surrender:
                                    new_rep = max(0, cur_rep - 1)
                                    if cur_rep >= 55 and new_rep < 55:
                                        cur_rep_time = int(time.time())
                                    delta_rep = -1
                                    print(f"[REPUTATION SURRENDER] Acc {acc_id} surrendered! Reputation: {cur_rep} -> {new_rep}")
                                else:
                                    new_rep = cur_rep
                                    delta_rep = 0
                                
                                new_gold = acc['gold'] + delta_gold
                                new_exp = acc['exp'] + delta_exp
                                new_trophy = max(0, player_trophy + delta_trophy)
                                new_level = calc_level(new_exp)
                                
                                baovat_data = None
                                baovats_list = []
                                if result == 1:
                                    # Tỉ lệ rớt Bảo Vật Ngàn Năm khi thắng PvP (x2 bảo vật ngẫu nhiên):
                                    # 7031 (Trò Chơi Ngàn Năm): 2%
                                    # 7032 (Vòng Trí Tuệ Ngàn Năm): 2%
                                    # 7033 (Cây Gậy Ngàn Năm): 5%
                                    # 7034 (Con Mắt Ngàn Năm): 10%
                                    # 7035 (Vòng Cổ Ngàn Năm): 27%
                                    # 7036 (Chìa Khóa Ngàn Năm): 27%
                                    # 7037 (Cán Cân Ngàn Năm): 27%
                                    baovat_pool = [7031, 7032, 7033, 7034, 7035, 7036, 7037]
                                    baovat_weights = [2, 2, 5, 10, 27, 27, 27]
                                    baovat_names = {
                                        7031: "Trò Chơi Ngàn Năm",
                                        7032: "Vòng Trí Tuệ Ngàn Năm",
                                        7033: "Cây Gậy Ngàn Năm",
                                        7034: "Con Mắt Ngàn Năm",
                                        7035: "Vòng Cổ Ngàn Năm",
                                        7036: "Chìa Khóa Ngàn Năm",
                                        7037: "Cán Cân Ngàn Năm"
                                    }
                                    # Chọn ngẫu nhiên 2 bảo vật độc lập (k=2)
                                    baovat_ids = random.choices(baovat_pool, weights=baovat_weights, k=2)
                                    for b_id in baovat_ids:
                                        cur.execute("""
                                            INSERT INTO user_props (account_id, prop_id, count)
                                            VALUES (%s, %s, 1)
                                            ON DUPLICATE KEY UPDATE count = count + 1
                                        """, (acc_id, b_id))
                                        baovats_list.append({
                                            "id": b_id,
                                            "name": baovat_names[b_id],
                                            "count": 1
                                        })
                                    drop_desc = ", ".join([f"{baovat_names[b]} (#{b})" for b in baovat_ids])
                                    print(f"[PVP BAOVAT DROP] Acc {acc_id} WIN -> Dropped x2 Bảo Vật (random): {drop_desc}")
                                    if baovat_ids[0] == baovat_ids[1]:
                                        baovat_data = {
                                            "id": baovat_ids[0],
                                            "name": baovat_names[baovat_ids[0]],
                                            "count": 2
                                        }
                                    else:
                                        baovat_data = {
                                            "id": baovat_ids[0],
                                            "name": baovat_names[baovat_ids[0]],
                                            "count": 1
                                        }

                                # Phần thưởng Ảo Tinh (7109 - skin_crystal) sau mỗi trận PvP / Phòng (trừ đầu hàng):
                                # Khớp mức thưởng global.lua: Thua=1; Thắng Đồng=2, Bạc=4, Vàng=6, Bạch Kim+=8; Phòng: Thắng=2, Thua=1
                                if is_surrender:
                                    delta_skin_crystal = 0
                                elif battle_type == 'room':
                                    delta_skin_crystal = 2 if result == 1 else 1
                                elif result == 1:
                                    if player_trophy < 1200:
                                        delta_skin_crystal = 2
                                    elif player_trophy < 1600:
                                        delta_skin_crystal = 4
                                    elif player_trophy < 1900:
                                        delta_skin_crystal = 6
                                    else:
                                        delta_skin_crystal = 8
                                else:
                                    delta_skin_crystal = 1

                                if delta_skin_crystal > 0:
                                    cur.execute("""
                                        INSERT INTO user_props (account_id, prop_id, count)
                                        VALUES (%s, 7109, %s)
                                        ON DUPLICATE KEY UPDATE count = count + %s
                                    """, (acc_id, delta_skin_crystal, delta_skin_crystal))

                                cur.execute("SELECT count FROM user_props WHERE account_id = %s AND prop_id = 7109", (acc_id,))
                                row_7109 = cur.fetchone()
                                total_7109 = int(row_7109['count']) if row_7109 else 0

                                if battle_type == 'room':
                                    cur.execute("""
                                        UPDATE accounts
                                        SET gold = %s, exp = %s, level = %s, trophy = %s, reputation = %s, reputation_updated_at = %s
                                        WHERE id = %s
                                    """, (new_gold, new_exp, new_level, new_trophy, new_rep, cur_rep_time, acc_id))
                                else:
                                    cur.execute("""
                                        UPDATE accounts
                                        SET gold = %s, exp = %s, level = %s, trophy = %s, reputation = %s, reputation_updated_at = %s, daily_rank_matches = daily_rank_matches + 1
                                        WHERE id = %s
                                    """, (new_gold, new_exp, new_level, new_trophy, new_rep, cur_rep_time, acc_id))
                                
                                resp = {
                                    "baovat": baovat_data,
                                    "baovats": baovats_list,
                                    "code": 200,
                                    "msg": "Cập nhật phần thưởng PvP thành công!",
                                    "gold": new_gold,
                                    "exp": new_exp,
                                    "level": new_level,
                                    "trophy": new_trophy,
                                    "delta_gold": delta_gold,
                                    "delta_trophy": delta_trophy,
                                    "delta_skin_crystal": delta_skin_crystal,
                                    "prop_7109": total_7109,
                                    "reputation": new_rep,
                                    "delta_reputation": delta_rep,
                                    "next_reputation_in": 0 if new_rep >= 55 else max(0, 900 - (int(time.time()) - cur_rep_time)),
                                    "is_bot": is_bot,
                                    "is_surrender": is_surrender
                                }
                                print(f"[PVP REWARD] Account {acc_id} ({'BOT' if is_bot else 'PVP'}) {'WIN' if result==1 else 'LOSS'}{' [SURRENDER]' if is_surrender else ''}: +{delta_gold} gold, {delta_trophy:+d} trophy, +{delta_skin_crystal} Ao Tinh (#7109={total_7109}) -> total: {new_trophy} trophy, rep: {new_rep}/55.")
                            else:
                                resp = {"code": 404, "msg": "Account not found"}
                else:
                    resp = {"code": 400, "msg": "Missing account_id"}

            elif self.path == '/api/shop_exchange_prop':
                acc_id = req.get('account_id') or req.get('user_id') or req.get('id')
                exchange_id = int(req.get('exchange_id') or req.get('id') or 1)
                count = int(req.get('count', 1))

                # Activity 22 Millennium Item Exchanges
                EXCHANGE_CONFIGS = {
                    1: {
                        'name': 'Đổi Kỵ Sĩ Diệt Rồng',
                        'req': {7031: 20, 7032: 20, 7033: 20, 7034: 20, 7035: 20, 7036: 20, 7037: 20},
                        'reward_type': 'card', 'reward_id': 40746, 'reward_count': 1
                    },
                    2: {
                        'name': 'Đổi Kiếm Sĩ Diệt Rồng Tập Sự',
                        'req': {7032: 20, 7034: 20, 7035: 20, 7036: 20, 7037: 20},
                        'reward_type': 'card', 'reward_id': 40744, 'reward_count': 1
                    },
                    3: {
                        'name': 'Đổi Kiếm Sĩ Diệt Rồng Huyền Thoại',
                        'req': {7033: 20, 7035: 20, 7036: 20, 7037: 20},
                        'reward_type': 'card', 'reward_id': 40743, 'reward_count': 1
                    },
                    4: {
                        'name': 'Đổi 100 Mảnh Ghép Thẻ',
                        'req': {7034: 1, 7036: 1, 7037: 1},
                        'reward_type': 'prop', 'reward_id': 7112, 'reward_count': 100
                    },
                    5: {
                        'name': 'Đổi 300 Kim Cương',
                        'req': {7035: 1, 7036: 1, 7037: 1},
                        'reward_type': 'ingot', 'reward_id': 1, 'reward_count': 300
                    }
                }

                if not acc_id:
                    resp = {"code": 400, "msg": "Missing account_id"}
                elif exchange_id not in EXCHANGE_CONFIGS:
                    resp = {"code": 400, "msg": f"Invalid exchange_id {exchange_id}"}
                else:
                    cfg = EXCHANGE_CONFIGS[exchange_id]
                    if srv_id == SERVER_2_ID and cfg.get('reward_type') == 'card':
                        resp = {"code": 403, "msg": "Server 2 không mở đổi thẻ bài — tài khoản đã được cấp full bài cổ điển!"}
                    else:
                        with get_db(1) as conn:
                            with conn.cursor() as cur:
                                enough = True
                                for prop_id, need_qty in cfg['req'].items():
                                    total_need = need_qty * count
                                    cur.execute("SELECT count FROM user_props WHERE account_id = %s AND prop_id = %s", (acc_id, prop_id))
                                    r = cur.fetchone()
                                    cur_have = r['count'] if r else 0
                                    if cur_have < total_need:
                                        enough = False
                                        break

                                if not enough:
                                    resp = {"code": 400, "msg": "Không đủ bảo vật để đổi thưởng!"}
                                else:
                                    for prop_id, need_qty in cfg['req'].items():
                                        total_need = need_qty * count
                                        cur.execute("UPDATE user_props SET count = count - %s WHERE account_id = %s AND prop_id = %s", (total_need, acc_id, prop_id))
                                        cur.execute("DELETE FROM user_props WHERE account_id = %s AND prop_id = %s AND count <= 0", (acc_id, prop_id))

                                    total_reward = cfg['reward_count'] * count
                                    if cfg['reward_type'] == 'card':
                                        cur.execute("""
                                            INSERT INTO user_cards (account_id, card_id, count)
                                            VALUES (%s, %s, %s)
                                            ON DUPLICATE KEY UPDATE count = count + %s
                                        """, (acc_id, cfg['reward_id'], total_reward, total_reward))
                                    elif cfg['reward_type'] == 'prop':
                                        cur.execute("""
                                            INSERT INTO user_props (account_id, prop_id, count)
                                            VALUES (%s, %s, %s)
                                            ON DUPLICATE KEY UPDATE count = count + %s
                                        """, (acc_id, cfg['reward_id'], total_reward, total_reward))
                                    elif cfg['reward_type'] == 'ingot':
                                        cur.execute("UPDATE accounts SET gem = gem + %s WHERE id = %s", (total_reward, acc_id))

                                    cur.execute("SELECT prop_id, count FROM user_props WHERE account_id = %s", (acc_id,))
                                    updated_props = {int(r['prop_id']): int(r['count']) for r in cur.fetchall()}

                                    cur.execute("SELECT gem, gold FROM accounts WHERE id = %s", (acc_id,))
                                    acc_info = cur.fetchone() or {}

                                    resp = {
                                        "code": 200,
                                        "msg": f"Đổi {cfg['name']} thành công!",
                                        "exchange_id": exchange_id,
                                        "reward_type": cfg['reward_type'],
                                        "reward_id": cfg['reward_id'],
                                        "reward_count": total_reward,
                                        "props": updated_props,
                                        "ingot": acc_info.get('gem', 0), "gem": acc_info.get('gem', 0),
                                        "gold": acc_info.get('gold', 0)
                                    }
                                    print(f"[BAOVAT EXCHANGE] Acc {acc_id} exchanged {cfg['name']} (x{count}) -> received {cfg['reward_type']} {cfg['reward_id']} x{total_reward}")

            elif self.path == '/api/reputation' or self.path == '/api/get_reputation':
                acc_id = req.get('account_id') or req.get('user_id') or req.get('id')
                if acc_id:
                    with get_db() as conn:
                        with conn.cursor() as cur:
                            cur.execute("SELECT id, reputation, reputation_updated_at FROM accounts WHERE id = %s", (acc_id,))
                            row = cur.fetchone()
                            if row:
                                cur_rep, cur_time = calc_account_reputation(row.get('reputation', 50), row.get('reputation_updated_at', 0))
                                if cur_rep != row.get('reputation') or cur_time != row.get('reputation_updated_at'):
                                    cur.execute("UPDATE accounts SET reputation = %s, reputation_updated_at = %s WHERE id = %s", (cur_rep, cur_time, acc_id))
                                next_in = 0 if cur_rep >= 55 else max(0, 900 - (int(time.time()) - cur_time))
                                resp = {
                                    "code": 200,
                                    "reputation": cur_rep,
                                    "max_reputation": 55,
                                    "min_ranked_reputation": 45,
                                    "next_reputation_in": next_in,
                                    "reputation_updated_at": cur_time
                                }
                            else:
                                resp = {"code": 404, "msg": "Account not found"}
                else:
                    resp = {"code": 400, "msg": "Missing account_id"}

            elif self.path == '/api/leaderboard':
                rank_type = int(req.get('type') or req.get('rank_type') or 1708)
                sub_type = int(req.get('subType', 0) or 0)
                req_acc_id = req.get('account_id') or req.get('user_id') or req.get('id')
                try:
                    if req_acc_id is not None:
                        req_acc_id = int(req_acc_id)
                except (ValueError, TypeError):
                    req_acc_id = None

                with get_db() as conn:
                    with conn.cursor() as cur:
                        if rank_type in (1715, 1704):  # PB_TYPE_RANK_UNION_TROPHY (1715) / PB_TYPE_RANK_UNION_LEVEL (1704)
                            order_clause = "total_trophy DESC, u.level DESC, u.exp DESC, u.id ASC" if rank_type == 1715 else "u.level DESC, u.exp DESC, total_trophy DESC, u.id ASC"
                            cur.execute(f"""
                                SELECT u.id, u.name, u.level, u.exp, u.gold, u.wood, u.avatar, u.tag,
                                       u.required_level, u.join_type, u.announcement,
                                       COUNT(m.account_id) AS member_count,
                                       COALESCE(SUM(a.trophy), 0) AS total_trophy
                                FROM unions u
                                LEFT JOIN union_members m ON u.id = m.union_id
                                LEFT JOIN accounts a ON m.account_id = a.id
                                GROUP BY u.id
                                ORDER BY {order_clause}
                                LIMIT 50
                            """)
                            u_rows = cur.fetchall()
                            ranks = []
                            for idx, u in enumerate(u_rows):
                                val = int(u['total_trophy']) if rank_type == 1715 else int(u['level'])
                                ranks.append({
                                    "rank": idx + 1,
                                    "id": u['id'],
                                    "name": u['name'],
                                    "level": u['level'],
                                    "avatar": u['avatar'] or 1,
                                    "tag": u['tag'] or 'Y',
                                    "member": u['member_count'],
                                    "max_member": 20 + (u['level'] - 1) * 5,
                                    "required_level": u['required_level'],
                                    "type": u['join_type'],
                                    "gold": u['gold'],
                                    "wood": u['wood'],
                                    "announcement": u['announcement'] or '',
                                    "total_trophy": int(u['total_trophy']),
                                    "value": val
                                })
                            self_rank = None
                            if req_acc_id:
                                cur.execute("SELECT union_id FROM union_members WHERE account_id = %s", (req_acc_id,))
                                m_row = cur.fetchone()
                                my_u_id = m_row['union_id'] if m_row else 0
                                if my_u_id:
                                    for r in ranks:
                                        if r['id'] == my_u_id:
                                            self_rank = dict(r)
                                            break
                                    if not self_rank:
                                        cur.execute("""
                                            SELECT u.id, u.name, u.level, u.exp, u.gold, u.wood, u.avatar, u.tag,
                                                   u.required_level, u.join_type, u.announcement,
                                                   COUNT(m.account_id) AS member_count,
                                                   COALESCE(SUM(a.trophy), 0) AS total_trophy
                                            FROM unions u
                                            LEFT JOIN union_members m ON u.id = m.union_id
                                            LEFT JOIN accounts a ON m.account_id = a.id
                                            WHERE u.id = %s
                                            GROUP BY u.id
                                        """, (my_u_id,))
                                        my_u = cur.fetchone()
                                        if my_u:
                                            self_rank = {
                                                "rank": 999,
                                                "id": my_u['id'],
                                                "name": my_u['name'],
                                                "level": my_u['level'],
                                                "avatar": my_u['avatar'] or 1,
                                                "tag": my_u['tag'] or 'Y',
                                                "member": my_u['member_count'],
                                                "max_member": 20 + (my_u['level'] - 1) * 5,
                                                "required_level": my_u['required_level'],
                                                "type": my_u['join_type'],
                                                "gold": my_u['gold'],
                                                "wood": my_u['wood'],
                                                "announcement": my_u['announcement'] or '',
                                                "total_trophy": int(my_u['total_trophy']),
                                                "value": int(my_u['total_trophy']) if rank_type == 1715 else int(my_u['level'])
                                            }
                            resp = {"code": 200, "ranks": ranks, "self_rank": self_rank, "type": rank_type}
                        else:
                            online_uids = set()
                            for meta in list(WS_CLIENT_META.values()):
                                m_uid = meta.get("user_id")
                                if m_uid:
                                    try: online_uids.add(int(m_uid))
                                    except: pass
                            now_ts = time.time()
                            for w_uid, wdata in list(PVP_HTTP_WAITING.items()):
                                if now_ts - wdata.get('time', 0) < 60:
                                    try: online_uids.add(int(w_uid))
                                    except: pass
                            for a_uid, act_time in list(LAST_ACTIVE_USERS.items()):
                                if now_ts - act_time < 180:
                                    online_uids.add(int(a_uid))
                            if req_acc_id:
                                try: online_uids.add(int(req_acc_id))
                                except: pass

                            if rank_type == 1714:  # PB_TYPE_RANK_CHAR_LEVEL
                                rows = []
                                if sub_type > 0:
                                    cur.execute("""
                                        SELECT id, character_name, level, trophy, server, vip_level, character_id, avatar, gold_cup, silver_cup, bronze_cup, exp, last_login
                                        FROM accounts
                                        WHERE status = 1 AND character_id = %s
                                        ORDER BY level DESC, exp DESC, id ASC
                                        LIMIT 50
                                    """, (sub_type,))
                                    rows = cur.fetchall()
                                if not rows:
                                    cur.execute("""
                                        SELECT id, character_name, level, trophy, server, vip_level, character_id, avatar, gold_cup, silver_cup, bronze_cup, exp, last_login
                                        FROM accounts
                                        WHERE status = 1
                                        ORDER BY level DESC, exp DESC, id ASC
                                        LIMIT 50
                                    """)
                                    rows = cur.fetchall()
                            elif rank_type == 1723:  # PB_TYPE_RANK_DARK
                                cur.execute("""
                                    SELECT id, character_name, level, trophy, server, vip_level, character_id, avatar, gold_cup, silver_cup, bronze_cup, exp, last_login
                                    FROM accounts
                                    WHERE status = 1
                                    ORDER BY level DESC, id ASC
                                    LIMIT 50
                                """)
                                rows = cur.fetchall()
                            else:  # PB_TYPE_RANK_LADDER (1708), PB_TYPE_RANK_TROPHY (1700), PB_TYPE_RANK_LADDER_EX (1712), PB_TYPE_RANK_LEGEND (1730), etc.
                                cur.execute("""
                                    SELECT id, character_name, level, trophy, server, vip_level, character_id, avatar, gold_cup, silver_cup, bronze_cup, exp, last_login
                                    FROM accounts
                                    WHERE status = 1
                                    ORDER BY trophy DESC, level DESC, id ASC
                                    LIMIT 50
                                """)
                                rows = cur.fetchall()

                            rows_crowns = fetch_inter_crowns_map(cur, [r['id'] for r in rows] + ([req_acc_id] if req_acc_id else []))
                            ranks = []
                            for idx, r in enumerate(rows):
                                char_av = r.get('avatar')
                                if not char_av or char_av < 100:
                                    cid = r.get('character_id') or 3
                                    char_av = cid * 100 + 1
                                val = (r.get('level') or 1) if rank_type in (1714, 1723) else (r['trophy'] if r.get('trophy') is not None else 800)
                                r_ll = r.get('last_login')
                                r_last_ms = int(r_ll.timestamp() * 1000) if (r_ll and hasattr(r_ll, 'timestamp')) else int(now_ts * 1000)
                                r_is_online = (int(r['id']) in online_uids) or (r_ll and hasattr(r_ll, 'timestamp') and (now_ts - r_ll.timestamp() < 180))
                                r_cid, r_cnum = resolve_crown_info(rows_crowns.get(int(r['id'])), r.get('gold_cup', 0), r.get('silver_cup', 0), r.get('bronze_cup', 0))
                                ranks.append({
                                    "rank": idx + 1,
                                    "id": r['id'],
                                    "name": r['character_name'] or f"Duelist_{r['id']}",
                                    "level": r['level'] or 1,
                                    "avatar": char_av,
                                    "value": val,
                                    "trophy": r['trophy'] if r.get('trophy') is not None else 800,
                                    "server": r['server'] or 'S1',
                                    "vip": r.get('vip_level', 0) or 0,
                                    "gold_cup": r.get('gold_cup', 0) or 0,
                                    "silver_cup": r.get('silver_cup', 0) or 0,
                                    "bronze_cup": r.get('bronze_cup', 0) or 0,
                                    "crown_id": r_cid,
                                    "crown_num": r_cnum,
                                    "last_login": r_last_ms,
                                    "is_online": bool(r_is_online)
                                })

                            self_rank = None
                            if req_acc_id:
                                for r in ranks:
                                    if r['id'] == req_acc_id:
                                        self_rank = dict(r)
                                        break
                                if not self_rank:
                                    cur.execute("""
                                        SELECT id, character_name, level, trophy, server, vip_level, character_id, avatar, gold_cup, silver_cup, bronze_cup, exp, last_login
                                        FROM accounts WHERE id = %s
                                     """, (req_acc_id,))
                                    self_acc = cur.fetchone()
                                    if self_acc:
                                        if rank_type in (1714, 1723):
                                            my_lvl = self_acc.get('level') or 1
                                            my_exp = self_acc.get('exp') or 0
                                            cur.execute("""
                                                SELECT COUNT(*) as higher FROM accounts
                                                WHERE status = 1 AND (level > %s OR (level = %s AND (exp > %s OR (exp = %s AND id < %s))))
                                            """, (my_lvl, my_lvl, my_exp, my_exp, self_acc['id']))
                                            my_rank = cur.fetchone()['higher'] + 1
                                            my_val = my_lvl
                                        else:
                                            my_trophy = self_acc['trophy'] if self_acc.get('trophy') is not None else 800
                                            my_lvl = self_acc.get('level') or 1
                                            cur.execute("""
                                                SELECT COUNT(*) as higher FROM accounts
                                                WHERE status = 1 AND (trophy > %s OR (trophy = %s AND (level > %s OR (level = %s AND id < %s))))
                                            """, (my_trophy, my_trophy, my_lvl, my_lvl, self_acc['id']))
                                            my_rank = cur.fetchone()['higher'] + 1
                                            my_val = my_trophy

                                        char_av = self_acc.get('avatar')
                                        if not char_av or char_av < 100:
                                            cid = self_acc.get('character_id') or 3
                                            char_av = cid * 100 + 1

                                        s_ll = self_acc.get('last_login')
                                        s_last_ms = int(s_ll.timestamp() * 1000) if (s_ll and hasattr(s_ll, 'timestamp')) else int(now_ts * 1000)
                                        s_cid, s_cnum = resolve_crown_info(rows_crowns.get(int(self_acc['id'])), self_acc.get('gold_cup', 0), self_acc.get('silver_cup', 0), self_acc.get('bronze_cup', 0))
                                        self_rank = {
                                            "rank": my_rank,
                                            "id": self_acc['id'],
                                            "name": self_acc['character_name'] or f"Duelist_{self_acc['id']}",
                                            "level": self_acc['level'] or 1,
                                            "avatar": char_av,
                                            "value": my_val,
                                            "trophy": self_acc['trophy'] if self_acc.get('trophy') is not None else 800,
                                            "server": self_acc.get('server') or 'S1',
                                            "vip": self_acc.get('vip_level', 0) or 0,
                                            "gold_cup": self_acc.get('gold_cup', 0) or 0,
                                            "silver_cup": self_acc.get('silver_cup', 0) or 0,
                                            "bronze_cup": self_acc.get('bronze_cup', 0) or 0,
                                            "crown_id": s_cid,
                                            "crown_num": s_cnum,
                                            "last_login": s_last_ms,
                                            "is_online": True
                                        }

                            resp = {"code": 200, "ranks": ranks, "self_rank": self_rank}

            elif self.path == '/api/user_visit':
                uid = req.get('user_id') or req.get('id') or 1
                visit_crowns = {}
                with get_db() as conn:
                    with conn.cursor() as cur:
                        cur.execute("""
                            SELECT id, character_name, level, trophy, server, vip_level, character_id, avatar, gold_cup, silver_cup, bronze_cup
                            FROM accounts WHERE id = %s AND status = 1
                        """, (uid,))
                        user = cur.fetchone()
                        if user:
                            u_trophy = user.get('trophy', 0) or 0
                            cur.execute("SELECT COUNT(*) as higher FROM accounts WHERE status = 1 AND trophy > %s", (u_trophy,))
                            rank = cur.fetchone()['higher'] + 1
                            visit_crowns = fetch_inter_crowns_map(cur, [user['id']]).get(int(user['id']), {})
                if not user:
                    self._send_json({"code": 404, "msg": "Tài khoản không tồn tại hoặc đã bị khóa!"})
                    return
                char_av = user.get('avatar')
                if not char_av or char_av < 100:
                    cid = user.get('character_id') or 3
                    char_av = cid * 100 + 1
                # Fetch active or recent deck cards for VisitForm inspection
                my_uid = req.get('my_user_id') or req.get('account_id')
                cur_troop_arg = None
                if req.get('cur_troop'):
                    if not my_uid or int(my_uid) == int(uid):
                        try:
                            cur_troop_arg = int(req.get('cur_troop'))
                        except Exception:
                            cur_troop_arg = None
                chosen_slot, deck_name, troop = get_user_visit_deck(uid, req_cur_troop=cur_troop_arg, server_id=srv_id)
                u_cid, u_cnum = resolve_crown_info(visit_crowns, user.get('gold_cup', 0), user.get('silver_cup', 0), user.get('bronze_cup', 0))
                u_info_payload = {
                    "id": user['id'],
                    "name": user['character_name'] or f"Duelist_{user['id']}",
                    "level": user.get('level') or 1,
                    "trophy": user.get('trophy') if user.get('trophy') is not None else 800,
                    "avatar": char_av,
                    "gold": 0, "grain": 0, "ingot": 0, "exp": 0, "vip": user.get('vip_level', 0) or 0, "shield": 0,
                    "union_id": 0, "union_name": "", "union_title": 0, "union_avatar": 0, "union_tag": "",
                    "gold_cup": user.get('gold_cup', 0) or 0,
                    "silver_cup": user.get('silver_cup', 0) or 0,
                    "bronze_cup": user.get('bronze_cup', 0) or 0,
                    "crown_id": u_cid,
                    "crown_num": u_cnum,
                    "last_login": int(time.time() * 1000),
                    "rid": 10001, "privilege": 0, "month_card": 0
                }
                if u_cid > 0:
                    u_info_payload["crown"] = {"info_id": u_cid, "num": u_cnum}

                resp = {
                    "code": 200,
                    "visit": {
                        "user_info": u_info_payload,
                        "troop": troop,
                        "deck_slot": chosen_slot,
                        "deck_name": deck_name,
                        "pre_rank": rank,
                        "best_rank": rank,
                        "legend_trophy": user.get('trophy', 0) or 0,
                        "pre_legend_rank": rank if rank <= 100 else 0,
                        "best_legend_rank": rank if rank <= 100 else 0
                    }
                }

            elif self.path == '/api/change_nickname':
                acc_id = req.get('account_id')
                name = str(req.get('name', '')).strip()
                if not acc_id or not name:
                    resp = {"code": 400, "msg": "Tên không hợp lệ!"}
                else:
                    with get_db() as conn:
                        with conn.cursor() as cur:
                            cur.execute("UPDATE accounts SET character_name = %s WHERE id = %s", (name, acc_id))
                    resp = {"code": 200, "msg": "Đổi biệt hiệu thành công!", "character_name": name}
                    print(f"[NICKNAME] Account {acc_id} changed nickname to '{name}'.")

            elif self.path in ('/api/redeem_gift_code', '/api/gift_code', '/api/claim_gift'):
                acc_id = req.get('account_id') or req.get('user_id') or req.get('id')
                raw_code = str(req.get('code', '')).strip()
                if not acc_id or not raw_code:
                    resp = {"code": 400, "msg": "Vui lòng nhập mã quà tặng!"}
                else:
                    try:
                        acc_id = int(acc_id)
                    except (ValueError, TypeError):
                        acc_id = 0

                    if acc_id <= 0:
                        resp = {"code": 400, "msg": "Tài khoản không hợp lệ!"}
                    else:
                        with get_db() as conn:
                            with conn.cursor() as cur:
                                # 1. Check account exists
                                cur.execute("SELECT id, username, character_name, gem, gold FROM accounts WHERE id = %s", (acc_id,))
                                acc = cur.fetchone()
                                if not acc:
                                    resp = {"code": 404, "msg": "Tài khoản không tồn tại!"}
                                else:
                                    # 2. Check gift code (case-insensitive)
                                    cur.execute("""
                                        SELECT id, code, gem, gold, cards, max_uses, current_uses, per_account_limit, expires_at, is_active
                                        FROM gift_codes
                                        WHERE LOWER(code) = LOWER(%s)
                                    """, (raw_code,))
                                    gcode = cur.fetchone()
                                    if not gcode or not gcode['is_active']:
                                        resp = {"code": 404, "msg": "Mã quà tặng không tồn tại hoặc đã hết hiệu lực!"}
                                    elif gcode['expires_at'] and gcode['expires_at'] < datetime.datetime.now():
                                        resp = {"code": 400, "msg": "Mã quà tặng đã hết hạn sử dụng!"}
                                    elif gcode['max_uses'] > 0 and gcode['current_uses'] >= gcode['max_uses']:
                                        resp = {"code": 400, "msg": "Mã quà tặng đã hết số lượt nhập!"}
                                    else:
                                        # 3. Check per-account redemption limit
                                        cur.execute("""
                                            SELECT COUNT(*) as times
                                            FROM gift_code_redemptions
                                            WHERE account_id = %s AND code_id = %s
                                        """, (acc_id, gcode['id']))
                                        red_count = cur.fetchone()['times']
                                        per_limit = gcode['per_account_limit'] or 1
                                        if red_count >= per_limit:
                                            resp = {"code": 400, "msg": "Bạn đã sử dụng mã quà tặng này rồi!"}
                                        else:
                                            reward_gem = int(gcode['gem'] or 0)
                                            reward_gold = int(gcode['gold'] or 0)
                                            reward_cards = gcode.get('cards')

                                            # Parse and aggregate card quantities so RewardPanel shows grouped xN cleanly
                                            card_items = parse_gift_cards(reward_cards)

                                            if srv_id == SERVER_2_ID and card_items:
                                                resp = {"code": 400, "msg": "Mã quà tặng này chứa thẻ bài dành cho Server 1, vui lòng chuyển sang Server 1 để nhận!"}
                                            else:
                                                for cid, cnt in card_items:
                                                    cur.execute("""
                                                        INSERT INTO user_cards (account_id, card_id, count)
                                                        VALUES (%s, %s, %s)
                                                        ON DUPLICATE KEY UPDATE count = count + %s
                                                    """, (acc_id, cid, cnt, cnt))

                                                # Update account balance
                                                cur.execute("""
                                                    UPDATE accounts
                                                    SET gem = gem + %s, gold = gold + %s
                                                    WHERE id = %s
                                                """, (reward_gem, reward_gold, acc_id))

                                                # Record redemption
                                                cur.execute("""
                                                    INSERT INTO gift_code_redemptions
                                                    (code_id, code, account_id, reward_gem, reward_gold, reward_cards)
                                                    VALUES (%s, %s, %s, %s, %s, %s)
                                                """, (gcode['id'], gcode['code'], acc_id, reward_gem, reward_gold, reward_cards))

                                                # Increment code uses
                                                cur.execute("""
                                                    UPDATE gift_codes
                                                    SET current_uses = current_uses + 1
                                                    WHERE id = %s
                                                """, (gcode['id'],))
                                                conn.commit()

                                                # Fetch updated balances
                                                cur.execute("SELECT gem, gold FROM accounts WHERE id = %s", (acc_id,))
                                                updated_acc = cur.fetchone()
                                                new_gem = updated_acc['gem'] if updated_acc else acc['gem'] + reward_gem
                                                new_gold = updated_acc['gold'] if updated_acc else acc['gold'] + reward_gold

                                                # Build reward items list for client RewardPanel
                                                rewards = []
                                                if reward_gem > 0:
                                                    rewards.append({
                                                        "info_id": 3,  # Data.ResType.ingot (Gem)
                                                        "num": reward_gem,
                                                        "is_fragment": False,
                                                        "level": 1
                                                    })
                                                if reward_gold > 0:
                                                    rewards.append({
                                                        "info_id": 1,  # Data.ResType.gold
                                                        "num": reward_gold,
                                                        "is_fragment": False,
                                                        "level": 1
                                                    })
                                                for cid, cnt in card_items:
                                                    rewards.append({
                                                        "info_id": cid,
                                                        "num": cnt,
                                                        "is_fragment": False,
                                                        "level": 1
                                                    })

                                                msg_parts = []
                                                if reward_gold > 0:
                                                    msg_parts.append(f"{reward_gold:,} Linh Thạch")
                                                if reward_gem > 0:
                                                    msg_parts.append(f"{reward_gem:,} Gem")
                                                for cid, cnt in card_items:
                                                    cname = ALL_CARDS_MAP.get(cid, {}).get('name', f'Thẻ bài {cid}')
                                                    msg_parts.append(f"x{cnt} lá [{cname}]")

                                                if msg_parts:
                                                    reward_msg = "Đổi quà thành công! Nhận " + ", ".join(msg_parts) + "!"
                                                else:
                                                    reward_msg = "Đổi quà thành công!"

                                                print(f"[GIFT CODE] Account {acc_id} ({acc.get('character_name')}) redeemed '{gcode['code']}': +{reward_gem} gem, +{reward_gold} gold, +{len(card_items)} card types -> new gem: {new_gem}, new gold: {new_gold}")
                                                resp = {
                                                    "code": 200,
                                                    "msg": reward_msg,
                                                    "rewards": rewards,
                                                    "new_gem": new_gem,
                                                    "new_gold": new_gold
                                                }

            elif self.path == '/api/checkin':
                acc_id = req.get('account_id')
                checkin_type = int(req.get('checkin_type', 1))
                day_index = int(req.get('day_index', 1))
                day_val = int(req.get('day_val', 0))

                # Normalize checkin_type
                if (3001 <= day_index <= 3007) or checkin_type == 2:
                    checkin_type = 2
                else:
                    checkin_type = 1

                with get_db() as conn:
                    with conn.cursor() as cur:
                        if checkin_type == 2:
                            cur.execute("""
                                SELECT day_index FROM user_checkin
                                WHERE account_id = %s AND checkin_type = 2 AND claim_date = CURDATE()
                                LIMIT 1
                            """, (acc_id,))
                            if cur.fetchone():
                                self._send_json({"code": 400, "msg": "Hôm nay bạn đã điểm danh 7 ngày rồi! Hãy quay lại vào ngày mai."})
                                return
                        else:
                            cur.execute("""
                                SELECT day_index FROM user_checkin
                                WHERE account_id = %s AND checkin_type = 1 AND claim_date = CURDATE()
                                LIMIT 1
                            """, (acc_id,))
                            if cur.fetchone():
                                self._send_json({"code": 400, "msg": "Hôm nay bạn đã điểm danh tháng rồi! Hãy quay lại vào ngày mai."})
                                return

                        # Record checkin
                        cur.execute("""
                            INSERT IGNORE INTO user_checkin (account_id, checkin_type, day_index, claim_date)
                            VALUES (%s, %s, %s, CURDATE())
                        """, (acc_id, checkin_type, day_index))

                        if checkin_type == 2:
                            if 3001 <= day_index <= 3007:
                                cur.execute("""
                                    INSERT IGNORE INTO user_checkin (account_id, checkin_type, day_index, claim_date)
                                    VALUES (%s, 2, %s, CURDATE())
                                """, (acc_id, day_index - 3000))
                            elif 1 <= day_index <= 7:
                                cur.execute("""
                                    INSERT IGNORE INTO user_checkin (account_id, checkin_type, day_index, claim_date)
                                    VALUES (%s, 2, %s, CURDATE())
                                """, (acc_id, 3000 + day_index))
                        elif checkin_type == 1 and day_val > 0 and day_val != day_index:
                            cur.execute("""
                                INSERT IGNORE INTO user_checkin (account_id, checkin_type, day_index, claim_date)
                                VALUES (%s, 1, %s, CURDATE())
                            """, (acc_id, day_val))

                        conn.commit()

                resp = {"code": 200, "msg": "Điểm danh thành công!", "checkin_type": checkin_type, "day_index": day_index}
                self._send_json(resp)
                print(f"[CHECKIN] Account {acc_id} checked in: type={checkin_type}, day={day_index}.")
                return

            elif self.path == '/api/set_character':
                acc_id = req.get('account_id')
                char_id = int(req.get('character_id', 3))
                avatar_id = req.get('avatar')
                if avatar_id is not None:
                    avatar_id = int(avatar_id)
                else:
                    avatar_id = char_id * 100 + 1
                with get_db() as conn:
                    with conn.cursor() as cur:
                        cur.execute("UPDATE accounts SET character_id = %s, avatar = %s WHERE id = %s", (char_id, avatar_id, acc_id))
                        cur.execute("SELECT id, character_name, character_id, avatar, gold_cup, silver_cup, bronze_cup, trophy FROM accounts WHERE id = %s", (acc_id,))
                        updated = cur.fetchone()
                resp = {"code": 200, "msg": "Đổi nhân vật thành công!", "character_id": char_id, "avatar": avatar_id, "account": updated}
                self._send_json(resp)
                print(f"[ACCOUNT] Account {acc_id} changed character to {char_id}, avatar to {avatar_id}")
                return

            elif self.path == '/api/set_avatar':
                acc_id = req.get('account_id')
                avatar_id = int(req.get('avatar', 301))
                with get_db() as conn:
                    with conn.cursor() as cur:
                        sync_char = None
                        if 100 <= avatar_id < 50000:
                            candidate = avatar_id // 100
                            if candidate in {2, 3, 4, 5, 7, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19}:
                                sync_char = candidate
                        if sync_char:
                            cur.execute("UPDATE accounts SET avatar = %s, character_id = %s WHERE id = %s", (avatar_id, sync_char, acc_id))
                        else:
                            cur.execute("UPDATE accounts SET avatar = %s WHERE id = %s", (avatar_id, acc_id))
                        cur.execute("SELECT id, character_name, character_id, avatar, gold_cup, silver_cup, bronze_cup, trophy FROM accounts WHERE id = %s", (acc_id,))
                        updated = cur.fetchone()
                resp = {"code": 200, "msg": "Đổi avatar thành công!", "avatar": avatar_id, "character_id": updated.get('character_id') if updated else None, "account": updated}
                self._send_json(resp)
                print(f"[ACCOUNT] Account {acc_id} changed avatar to {avatar_id} (character_id: {updated.get('character_id') if updated else None})")
                return

            elif self.path == '/api/buy_skin':
                acc_id = req.get('account_id')
                skin_id = int(req.get('skin_id', 0) or 0)
                skin_type = int(req.get('skin_type', 0) or 0)
                raw_price = req.get('price', 100)
                if isinstance(raw_price, (list, tuple)):
                    price = int(raw_price[0] if raw_price else 100)
                else:
                    try:
                        price = int(raw_price)
                    except (ValueError, TypeError):
                        price = 100
                res_type = int(req.get('res_type', 3) or 3)
                card_id = int(req.get('card_id', 0) or 0)

                skin_catalog = load_skin_catalog()
                skin_entry = skin_catalog.get(skin_id)
                if skin_entry:
                    res_type = skin_entry['res_type'] or res_type
                    if card_id <= 0 and skin_entry['info_id'] > 0:
                        card_id = skin_entry['info_id']
                    if skin_type == 3 and skin_entry['price3d'] > 0:
                        price = skin_entry['price3d']
                    elif skin_type == 7 and skin_entry['price7d'] > 0:
                        price = skin_entry['price7d']
                    elif skin_entry['price'] > 0:
                        price = skin_entry['price']

                if not acc_id or skin_id <= 0 or price < 0:
                    self._send_json({"code": 400, "msg": "Thông số mua skin không hợp lệ!"})
                    return

                with get_db() as conn:
                    with conn.cursor() as cur:
                        cur.execute("SELECT gold, gem FROM accounts WHERE id = %s", (acc_id,))
                        acc_row = cur.fetchone()
                        if not acc_row:
                            self._send_json({"code": 404, "msg": "Tài khoản không tồn tại!"})
                            return
                        prop_count_after = None
                        if res_type == 1:
                            cur_gold = int(acc_row.get('gold') or 0)
                            if cur_gold < price:
                                self._send_json({"code": 400, "msg": f"Không đủ Vàng (cần {price}, hiện có {cur_gold})!", "gold": cur_gold})
                                return
                            cur.execute("UPDATE accounts SET gold = gold - %s WHERE id = %s", (price, acc_id))
                        elif res_type >= 7000:
                            cur.execute("SELECT count FROM user_props WHERE account_id = %s AND prop_id = %s", (acc_id, res_type))
                            pr = cur.fetchone()
                            cur_cnt = int(pr['count']) if pr else 0
                            prop_name = "Ảo Tinh" if res_type == 7109 else f"Vật phẩm #{res_type}"
                            if cur_cnt < price:
                                self._send_json({
                                    "code": 400,
                                    "msg": f"Không đủ {prop_name} (cần {price}, hiện có {cur_cnt})!",
                                    "prop_id": res_type,
                                    "prop_count": cur_cnt,
                                    **({"prop_7109": cur_cnt} if res_type == 7109 else {}),
                                })
                                return
                            cur.execute("UPDATE user_props SET count = count - %s WHERE account_id = %s AND prop_id = %s", (price, acc_id, res_type))
                            cur.execute("SELECT count FROM user_props WHERE account_id = %s AND prop_id = %s", (acc_id, res_type))
                            pr_after = cur.fetchone()
                            prop_count_after = int(pr_after['count']) if pr_after else max(0, cur_cnt - price)
                        else:
                            cur_gem = int(acc_row.get('gem') or 0)
                            if cur_gem < price:
                                self._send_json({"code": 400, "msg": f"Không đủ Linh Thạch Cao Cấp (cần {price}, hiện có {cur_gem})!", "gem": cur_gem})
                                return
                            cur.execute("UPDATE accounts SET gem = gem - %s WHERE id = %s", (price, acc_id))
                        cur.execute("""
                            INSERT INTO user_card_effects (account_id, card_id, effect_id, effect_type, is_equipped)
                            VALUES (%s, %s, %s, 1, 0)
                            ON DUPLICATE KEY UPDATE is_equipped = is_equipped
                        """, (acc_id, card_id, skin_id))
                        cur.execute("SELECT gold, gem FROM accounts WHERE id = %s", (acc_id,))
                        uacc = cur.fetchone() or {'gold': 0, 'gem': 0}
                        cur.execute("SELECT count FROM user_props WHERE account_id = %s AND prop_id = 7109", (acc_id,))
                        r7109 = cur.fetchone()
                        val_7109 = int(r7109['count']) if r7109 else 0
                resp = {
                    "code": 200,
                    "msg": "Mua thời trang thành công!",
                    "gold": int(uacc['gold']),
                    "gem": int(uacc['gem']),
                    "skin_id": skin_id,
                    "card_id": card_id,
                    "skin_type": skin_type,
                    "price": price,
                    "res_type": res_type,
                    "prop_7109": val_7109,
                }
                if prop_count_after is not None:
                    resp["prop_id"] = res_type
                    resp["prop_count"] = prop_count_after
                self._send_json(resp)
                print(f"[BUY SKIN] Account {acc_id} bought skin {skin_id} (card_id={card_id}, type={skin_type}) for {price} (res_type={res_type}, prop_7109={val_7109})")
                return

            elif self.path == '/api/claim_achievement':
                acc_id = req.get('account_id')
                aid = int(req.get('achieve_id', 0))
                gold_reward = int(req.get('gold', 0))
                gem_reward = int(req.get('gem', 0))
                with get_db() as conn:
                    with conn.cursor() as cur:
                        cur.execute("""
                            INSERT INTO user_achievements (account_id, achieve_id, progress, is_claimed)
                            VALUES (%s, %s, 1, 1)
                            ON DUPLICATE KEY UPDATE is_claimed = 1
                        """, (acc_id, aid))
                        if gold_reward > 0 or gem_reward > 0:
                            cur.execute("UPDATE accounts SET gold = gold + %s, gem = gem + %s WHERE id = %s", (gold_reward, gem_reward, acc_id))
                        cur.execute("SELECT gold, gem FROM accounts WHERE id = %s", (acc_id,))
                        acc_data = cur.fetchone() or {'gold': 0, 'gem': 0}
                resp = {"code": 200, "msg": "Nhận thưởng thành tựu thành công!", "gold": acc_data['gold'], "gem": acc_data['gem']}
                print(f"[ACHIEVE] Account {acc_id} claimed achievement {aid}: +{gold_reward} gold, +{gem_reward} gem.")

            elif self.path == '/api/trigger_daily_rewards':
                distribute_daily_leaderboard_rewards()
                resp = {"code": 200, "msg": "Đã phát thưởng Top bảng xếp hạng ngày thành công!"}

            elif self.path == '/api/sync_achievements':
                acc_id = req.get('account_id')
                achieves = req.get('achievements', [])
                with get_db() as conn:
                    with conn.cursor() as cur:
                        for a in achieves:
                            aid = int(a.get('id', 0))
                            prog = int(a.get('progress', 0))
                            claimed = int(a.get('is_claimed', 0))
                            if aid > 0:
                                cur.execute("""
                                    INSERT INTO user_achievements (account_id, achieve_id, progress, is_claimed)
                                    VALUES (%s, %s, %s, %s)
                                    ON DUPLICATE KEY UPDATE progress = GREATEST(progress, VALUES(progress)), is_claimed = VALUES(is_claimed)
                                """, (acc_id, aid, prog, claimed))
                resp = {"code": 200, "msg": "Đồng bộ thành tựu thành công!"}
                print(f"[ACHIEVE] Synced {len(achieves)} achievements for account {acc_id}.")
            elif self.path == '/api/cancel_pvp_match':
                acc_id = int(req.get('account_id', 0))
                if acc_id:
                    with PVP_LOCK:
                        was_waiting = (acc_id in PVP_HTTP_WAITING)
                        PVP_HTTP_WAITING.pop(acc_id, None)
                        if was_waiting:
                            PVP_HTTP_CANCELLED.add(acc_id)
                        else:
                            PVP_HTTP_CANCELLED.discard(acc_id)
                        PVP_HTTP_MATCHED.pop(acc_id, None)
                    print(f"[PVP MATCH] Matchmaking cancelled for account {acc_id}")
                self._send_json({"code": 200, "msg": "Matchmaking cancelled"})
                return

            elif self.path == '/api/pvp_match':
                acc_id = int(req.get('account_id', 1))
                with PVP_LOCK:
                    PVP_HTTP_CANCELLED.discard(acc_id)
                    PVP_HTTP_MATCHED.pop(acc_id, None)
                my_mode = str(req.get('mode', 'clash')).lower()
                my_name = req.get('name', 'Duelist')
                my_level = int(req.get('level', 50))
                my_cards, my_extra = ensure_deck_cards(acc_id, req.get('cards', []), req.get('extra_cards', []), server_id=srv_id)
                my_avatar = int(req.get('avatar', 201))

                my_trophy = 800
                my_gc, my_sc, my_bc = 0, 0, 0
                my_cid, my_cnum = 0, 0
                with get_db() as conn:
                    with conn.cursor() as cur:
                        cur.execute("SELECT status, trophy, gold_cup, silver_cup, bronze_cup, reputation, reputation_updated_at FROM accounts WHERE id = %s", (acc_id,))
                        t_row = cur.fetchone()
                        if not t_row or t_row.get('status') == 0:
                            self._send_json({"code": 403, "status": "banned", "msg": "Tài khoản bị khóa!"})
                            return
                        if t_row:
                            if t_row.get('trophy') is not None:
                                my_trophy = int(t_row['trophy'])
                            my_gc = int(t_row.get('gold_cup', 0) or 0)
                            my_sc = int(t_row.get('silver_cup', 0) or 0)
                            my_bc = int(t_row.get('bronze_cup', 0) or 0)
                            my_ic = fetch_inter_crowns_map(cur, [acc_id]).get(int(acc_id), {})
                            my_cid, my_cnum = resolve_crown_info(my_ic, my_gc, my_sc, my_bc)

                            # Calculate reputation regen and check ban for ranked matches (< 45)
                            my_rep, my_rep_time = calc_account_reputation(t_row.get('reputation', 50), t_row.get('reputation_updated_at', 0))
                            if my_rep != t_row.get('reputation') or my_rep_time != t_row.get('reputation_updated_at'):
                                cur.execute("UPDATE accounts SET reputation = %s, reputation_updated_at = %s WHERE id = %s", (my_rep, my_rep_time, acc_id))

                            if my_mode in ('clash', 'clash_ex', 'ladder'):
                                if my_rep < 45:
                                    next_in = max(0, 900 - (int(time.time()) - my_rep_time))
                                    mins = next_in // 60
                                    secs = next_in % 60
                                    print(f"[REPUTATION BLOCKED] Acc {acc_id} blocked from ranked ({my_mode}): rep={my_rep}/55 < 45")
                                    self._send_json({
                                        "code": 403,
                                        "status": "reputation_low",
                                        "reputation": my_rep,
                                        "msg": f"Điểm uy tín của bạn là {my_rep}/55 (< 45). Bạn bị cấm đấu hạng! Cần tối thiểu 45 điểm. Hồi 1 điểm sau {mins}p{secs:02d}s (15 phút/điểm)."
                                    })
                                    return

                now = time.time()
                with PVP_LOCK:
                    # Clean expired (> 45s)
                    for k, v in list(PVP_HTTP_WAITING.items()):
                        if now - v['time'] > 45:
                            PVP_HTTP_WAITING.pop(k, None)

                    if acc_id in PVP_HTTP_MATCHED:
                        resp = PVP_HTTP_MATCHED.pop(acc_id)
                        matched_oppo = resp.get("oppo")
                    else:
                        matched_oppo = None
                        candidates = []
                        for other_id, other_data in list(PVP_HTTP_WAITING.items()):
                            if int(other_data.get('server_id', 1)) != srv_id:
                                continue
                            other_mode = str(other_data.get('mode', 'clash')).lower()
                            is_rank_clash = (my_mode in ('clash', 'clash_ex', 'ladder') and other_mode in ('clash', 'clash_ex', 'ladder'))
                            is_compatible = (other_mode == my_mode) or is_rank_clash
                            if other_id != acc_id and (now - other_data['time'] < 50) and is_compatible:
                                other_trophy = int(other_data.get('trophy', 800) or 800)
                                if my_mode in ('survival_ex', 'survival'):
                                    diff = 0
                                    tier = 0
                                else:
                                    diff = abs(my_trophy - other_trophy)
                                    my_find_strong = bool(req.get('find_strong', False))
                                    other_find_strong = bool(other_data.get('find_strong', False))
                                    # KHONG GHEP DAU NEU LECH TREN 1000 RANKPOINT (TRU KHI NGUOI CO RANK THAP HON BAT 'TIM DOI THU MANH')
                                    if diff > 1000:
                                        can_match = (other_trophy > my_trophy and my_find_strong) or (my_trophy > other_trophy and other_find_strong)
                                        if not can_match:
                                            continue
                                    # ƯU TIÊN CÁC TÀI KHOẢN TỪ 1000 TRỞ XUỐNG BẮT CẶP VỚI NHAU
                                    if my_trophy <= 1000:
                                        tier = 0 if other_trophy <= 1000 else 1
                                    else:
                                        tier = 0 if other_trophy > 1000 else 1
                                candidates.append((tier, diff, other_id, other_data))

                        if candidates:
                            candidates.sort(key=lambda x: (x[0], x[1]))
                            best_tier, best_diff, other_id, other_data = candidates[0]
                            PVP_HTTP_WAITING.pop(other_id, None)
                            seed = random.randint(1, 65535)
                            match_id = f"m_{int(time.time()*1000)}_{random.randint(100, 999)}"
                            matched_oppo = {
                                "name": other_data['name'],
                                "level": other_data['level'],
                                "trophy": other_data.get('trophy', 800),
                                "cards": other_data['cards'],
                                "extra_cards": other_data['extra_cards'],
                                "avatar": other_data['avatar'],
                                "gold_cup": other_data.get('gold_cup', 0),
                                "silver_cup": other_data.get('silver_cup', 0),
                                "bronze_cup": other_data.get('bronze_cup', 0),
                                "crown_id": other_data.get('crown_id', 0),
                                "crown_num": other_data.get('crown_num', 0),
                                "crown": {"info_id": other_data['crown_id'], "num": other_data.get('crown_num', 1)} if other_data.get('crown_id', 0) > 0 else None,
                                "is_real_player": True
                            }
                            other_first = random.choice([True, False])
                            PVP_HTTP_MATCHED[other_id] = {
                                "code": 200,
                                "status": "matched",
                                "match_id": match_id,
                                "seed": seed,
                                "hp": 10000 if other_mode in ('clash', 'clash_ex', 'ladder') else 8000,
                                "is_attacker": other_first,
                                "first": other_first,
                                "is_real_player": True,
                                "oppo_online": True,
                                "my_cards": other_data['cards'],
                                "my_extra_cards": other_data.get('extra_cards', []),
                                "oppo": {
                                    "name": my_name,
                                    "level": my_level,
                                    "trophy": my_trophy,
                                    "cards": my_cards,
                                    "extra_cards": my_extra,
                                    "avatar": my_avatar,
                                    "gold_cup": my_gc,
                                    "silver_cup": my_sc,
                                    "bronze_cup": my_bc,
                                    "crown_id": my_cid,
                                    "crown_num": my_cnum,
                                    "crown": {"info_id": my_cid, "num": my_cnum} if my_cid > 0 else None,
                                    "is_real_player": True
                                }
                            }
                            resp = {
                                "code": 200,
                                "status": "matched",
                                "match_id": match_id,
                                "seed": seed,
                                "hp": 10000 if my_mode in ('clash', 'clash_ex', 'ladder') else 8000,
                                "is_attacker": not other_first,
                                "first": not other_first,
                                "is_real_player": True,
                                "oppo_online": True,
                                "my_cards": my_cards,
                                "my_extra_cards": my_extra,
                                "oppo": matched_oppo
                            }
                            p1_uid = str(other_id if other_first else acc_id)
                            p2_uid = str(acc_id if other_first else other_id)
                            ACTIVE_MATCHES[match_id] = {
                                "p1": None, "p2": None,
                                "p1_user": p1_uid, "p2_user": p2_uid,
                                "p1_bound": False, "p2_bound": False,
                                "p1_dropped_notified": False, "p2_dropped_notified": False,
                                "p1_reconnect_token": 0, "p2_reconnect_token": 0,
                                "turn_bonus": 0, "pending_actions": [],
                                "pending_actions_by_slot": {},
                                "watchers": set(),
                                "action_seq": 0,
                                "last_action_time": time.time(),
                                "created_at": time.time(),
                                "ready_at": None
                            }
                            print(f"[PVP MATCH ({my_mode})] Paired {my_name} with {matched_oppo['name']}! Match ID: {match_id} (other_first={other_first})")

                        if not matched_oppo:
                            # Add self to queue with trophy and cups
                            PVP_HTTP_WAITING[acc_id] = {
                                "time": now,
                                "server_id": srv_id,
                                "mode": my_mode,
                                "name": my_name,
                                "level": my_level,
                                "cards": my_cards,
                                "extra_cards": my_extra,
                                "avatar": my_avatar,
                                "trophy": my_trophy,
                                "gold_cup": my_gc,
                                "silver_cup": my_sc,
                                "bronze_cup": my_bc,
                                "crown_id": my_cid,
                                "crown_num": my_cnum,
                                "find_strong": bool(req.get('find_strong', False))
                            }

                if not matched_oppo:
                    # Wait up to 45s for human
                    matched_during_wait = False
                    for _ in range(90):
                        time.sleep(0.5)
                        with PVP_LOCK:
                            if acc_id in PVP_HTTP_MATCHED:
                                resp = PVP_HTTP_MATCHED.pop(acc_id)
                                matched_during_wait = True
                                break
                            if acc_id in PVP_HTTP_CANCELLED:
                                PVP_HTTP_CANCELLED.discard(acc_id)
                                PVP_HTTP_WAITING.pop(acc_id, None)
                                resp = {"code": 499, "status": "cancelled", "msg": "Matchmaking cancelled by player"}
                                self._send_json(resp)
                                print(f"[PVP MATCH] Aborted wait loop for cancelled account {acc_id}")
                                return
                    
                    if not matched_during_wait:
                        with PVP_LOCK:
                            if acc_id in PVP_HTTP_MATCHED:
                                resp = PVP_HTTP_MATCHED.pop(acc_id)
                                matched_during_wait = True
                            else:
                                PVP_HTTP_WAITING.pop(acc_id, None)
                        if not matched_during_wait:
                            real_row = None
                            real_ic = {}
                            with get_dual_db(srv_id) as (acc_conn, srv_conn):
                                acc_cur = acc_conn.cursor()
                                srv_cur = acc_cur if srv_conn is acc_conn else srv_conn.cursor()
                                try:
                                    srv_cur.execute("""
                                        SELECT account_id, cards, extra_cards
                                        FROM user_decks
                                        WHERE is_active = 1 AND account_id != %s
                                    """, (acc_id,))
                                    deck_by_acc = {int(r['account_id']): r for r in (srv_cur.fetchall() or [])}
                                    if deck_by_acc:
                                        acc_ids_str = ','.join(str(k) for k in list(deck_by_acc.keys())[:200])
                                        acc_cur.execute(f"""
                                            SELECT id, character_name, level, trophy, gold_cup, silver_cup, bronze_cup
                                            FROM accounts
                                            WHERE id != %s AND status = 1 AND id IN ({acc_ids_str})
                                            ORDER BY ABS(trophy - %s) ASC LIMIT 10
                                        """, (acc_id, my_trophy))
                                        cand_accs = acc_cur.fetchall() or []
                                        valid_bots = []
                                        for ar in cand_accs:
                                            dr = deck_by_acc.get(int(ar['id']))
                                            if not dr:
                                                continue
                                            try:
                                                rc = json.loads(dr['cards']) if isinstance(dr['cards'], str) else (dr['cards'] or [])
                                            except Exception:
                                                rc = []
                                            try:
                                                rec = json.loads(dr['extra_cards']) if isinstance(dr['extra_cards'], str) else (dr['extra_cards'] or [])
                                            except Exception:
                                                rec = []
                                            rc, rec = normalize_deck_split(rc, rec)
                                            if srv_id == SERVER_2_ID:
                                                rc = filter_s2_cards(rc, ALL_CARD_MAX_COUNTS)
                                                rec = filter_s2_cards(rec, ALL_CARD_MAX_COUNTS)
                                            if len(rc) >= 30:
                                                merged = dict(ar)
                                                merged['cards'] = rc
                                                merged['extra_cards'] = rec
                                                valid_bots.append(merged)
                                        if valid_bots:
                                            real_row = random.choice(valid_bots[:5])
                                            real_ic = fetch_inter_crowns_map(acc_cur, [real_row['id']]).get(int(real_row['id']), {})
                                finally:
                                    try: acc_cur.close()
                                    except Exception: pass
                                    if srv_cur is not acc_cur:
                                        try: srv_cur.close()
                                        except Exception: pass
                            if real_row:
                                c_list = real_row['cards']
                                ec_list = real_row['extra_cards']
                                r_cid, r_cnum = resolve_crown_info(real_ic, real_row.get('gold_cup', 0), real_row.get('silver_cup', 0), real_row.get('bronze_cup', 0))
                                oppo_data = {
                                    "name": real_row['character_name'],
                                    "level": real_row['level'],
                                    "trophy": int(real_row.get('trophy', 800) or 800),
                                    "cards": c_list,
                                    "extra_cards": ec_list,
                                    "avatar": random.choice([101, 102, 103, 104, 105, 201, 202, 301, 302]),
                                    "gold_cup": int(real_row.get('gold_cup', 0) or 0),
                                    "silver_cup": int(real_row.get('silver_cup', 0) or 0),
                                    "bronze_cup": int(real_row.get('bronze_cup', 0) or 0),
                                    "crown_id": r_cid,
                                    "crown_num": r_cnum,
                                    "crown": {"info_id": r_cid, "num": r_cnum} if r_cid > 0 else None,
                                    "is_real_player": False
                                }
                            else:
                                fallback_bot_cards = list(S2_STARTER_MAIN_CARDS) if srv_id == SERVER_2_ID else ([10001]*3 + [10002]*3)
                                fallback_bot_extra = list(S2_STARTER_EXTRA_CARDS) if srv_id == SERVER_2_ID else [40001]
                                oppo_data = {
                                    "name": "Duelist_Kaiba",
                                    "level": 50,
                                    "trophy": my_trophy,
                                    "cards": fallback_bot_cards,
                                    "extra_cards": fallback_bot_extra,
                                    "avatar": 102,
                                    "is_real_player": False
                                }
                            ai_first = random.choice([True, False])
                            resp = {
                                "code": 200,
                                "status": "matched",
                                "match_id": f"bot_{int(time.time()*1000)}",
                                "seed": random.randint(1, 65535),
                                "hp": 10000 if my_mode in ('clash', 'clash_ex', 'ladder') else 8000,
                                "is_attacker": ai_first,
                                "first": ai_first,
                                "is_real_player": False,
                                "oppo_online": False,
                                "oppo": oppo_data
                            }
                            print(f"[PVP MATCH] Matched {my_name} ({my_trophy} pts) with closest deck from DB: {oppo_data['name']} (Lv.{oppo_data['level']})")



            elif self.path == '/api/create_room':
                acc_id = req.get('account_id')
                my_name = req.get('name', 'Duelist')
                my_level = int(req.get('level', 50))
                my_avatar = int(req.get('avatar', 201))
                my_cards, my_extra = ensure_deck_cards(acc_id, req.get('cards', []), req.get('extra_cards', []), server_id=srv_id)
                room_type = int(req.get('room_type', 1))
                raw_hp = int(req.get('hp') or req.get('match_hp') or 8000)
                match_hp = raw_hp if raw_hp in (8000, 12000, 16000) else 8000
                troop_ids = [int(t) for t in (req.get('troop_ids') or []) if str(t).isdigit()]
                cur_troop_id = int(req.get('cur_troop_id') or (troop_ids[0] if troop_ids else 121))
                dark_troops = req.get('dark_troops') if isinstance(req.get('dark_troops'), dict) else {}

                acc_gc, acc_sc, acc_bc, acc_trophy = 0, 0, 0, 800
                acc_cid, acc_cnum = 0, 0
                try:
                    with get_db() as conn:
                        with conn.cursor() as cur:
                            cur.execute("SELECT status, gold_cup, silver_cup, bronze_cup, trophy FROM accounts WHERE id = %s", (acc_id,))
                            row = cur.fetchone()
                            if not row or row.get('status') == 0:
                                self._send_json({"code": 403, "msg": "Tài khoản bị khóa!"})
                                return
                            if row:
                                acc_gc = int(row.get('gold_cup', 0) or 0)
                                acc_sc = int(row.get('silver_cup', 0) or 0)
                                acc_bc = int(row.get('bronze_cup', 0) or 0)
                                acc_trophy = int(row.get('trophy', 800) or 800)
                                acc_ic = fetch_inter_crowns_map(cur, [acc_id]).get(int(acc_id), {})
                                acc_cid, acc_cnum = resolve_crown_info(acc_ic, acc_gc, acc_sc, acc_bc)
                except Exception as e:
                    print(f"[ROOM DB ERR] {e}")

                creator_user = {
                    "id": acc_id,
                    "name": my_name,
                    "level": my_level,
                    "avatar": my_avatar,
                    "gold": 100000,
                    "ingot": 10000,
                    "trophy": acc_trophy,
                    "win": 0,
                    "is_online": True,
                    "gold_cup": acc_gc,
                    "silver_cup": acc_sc,
                    "bronze_cup": acc_bc,
                    "crown_id": acc_cid,
                    "crown_num": acc_cnum,
                    "crown": {"info_id": acc_cid, "num": acc_cnum} if acc_cid > 0 else None,
                    "cards": my_cards,
                    "extra_cards": my_extra,
                    "troop_ids": troop_ids or [121, 122, 123],
                    "cur_troop_id": cur_troop_id,
                    "dark_troops": dark_troops
                }

                with ROOM_LOCK:
                    now = time.time()
                    for c, r in list(CUSTOM_PVP_ROOMS.items()):
                        if now - r.get('last_activity', r.get('created_at', now)) > 1800:
                            CUSTOM_PVP_ROOMS.pop(c, None)

                    code = str(random.randint(100000, 499999))
                    for _ in range(100):
                        cand = str(random.randint(100000, 499999))
                        if cand not in CUSTOM_PVP_ROOMS:
                            code = cand
                            break

                    CUSTOM_PVP_ROOMS[code] = {
                        "id": int(code),
                        "code": code,
                        "server_id": srv_id,
                        "type": room_type,
                        "match_hp": match_hp,
                        "creator_id": acc_id,
                        "creator": creator_user,
                        "status": "waiting",
                        "created_at": now,
                        "last_activity": now,
                        "slot_host": 1,
                        "playerO": creator_user,
                        "playerA": None,
                        "playerB": None,
                        "match_id": None,
                        "seed": None,
                        "first_player_id": None,
                        "first_slot": None,
                        "last_finished_match_id": None,
                        "finished_matches": []
                    }
                    print(f"[CUSTOM ROOM] Created room {code} (type={room_type}, hp={match_hp}) by {my_name} (acc {acc_id})")
                    resp = {"code": 200, "room": CUSTOM_PVP_ROOMS[code]}

            elif self.path == '/api/toggle_room_slot':
                code = str(req.get('room_id', '')).strip()
                acc_id = req.get('account_id')
                with ROOM_LOCK:
                    room = _find_custom_room(code)
                    if not room:
                        resp = {"code": 404, "msg": "Phòng không tồn tại!"}
                    elif room.get('status') == 'battle':
                        resp = {"code": 400, "msg": "Trận đấu đang diễn ra!"}
                    else:
                        room['last_activity'] = time.time()
                        if _same_acc_id(room.get('creator_id'), acc_id):
                            creator = room['creator']
                            pO = room.get('playerO')
                            pA = room.get('playerA')
                            pB = room.get('playerB')
                            if pO and _same_acc_id(pO.get('id'), acc_id):
                                if pA is None:
                                    room['slot_host'] = 2
                                    room['playerA'] = creator
                                    room['playerO'] = None
                                    print(f"[CUSTOM ROOM] Host {creator['name']} moved to Player A (Duelist)")
                                elif pB is None:
                                    room['slot_host'] = 3
                                    room['playerB'] = creator
                                    room['playerO'] = None
                                    print(f"[CUSTOM ROOM] Host {creator['name']} moved to Player B (Duelist)")
                                else:
                                    resp = {"code": 400, "msg": "Cả 2 vị trí đấu thủ đã có người!"}
                                    self._send_json(resp)
                                    return
                            elif (pA and _same_acc_id(pA.get('id'), acc_id)) or (pB and _same_acc_id(pB.get('id'), acc_id)):
                                if pO is None:
                                    if pA and _same_acc_id(pA.get('id'), acc_id):
                                        room['playerA'] = None
                                    if pB and _same_acc_id(pB.get('id'), acc_id):
                                        room['playerB'] = None
                                    room['slot_host'] = 1
                                    room['playerO'] = creator
                                    print(f"[CUSTOM ROOM] Host {creator['name']} moved to Player O (Observer)")
                                else:
                                    resp = {"code": 400, "msg": "Vị trí quan chiến đã có người!"}
                                    self._send_json(resp)
                                    return
                        resp = {"code": 200, "room": room}

            elif self.path == '/api/set_room_hp':
                code = str(req.get('room_id', '')).strip()
                acc_id = req.get('account_id')
                hp = int(req.get('hp', 8000))
                if hp not in (8000, 12000, 16000):
                    hp = 8000
                with ROOM_LOCK:
                    room = _find_custom_room(code)
                    if not room:
                        resp = {"code": 404, "msg": "Phòng không tồn tại!"}
                    elif room.get('status') == 'battle':
                        resp = {"code": 400, "msg": "Không thể đổi LP khi đang đấu!"}
                    elif not _same_acc_id(room.get('creator_id'), acc_id):
                        resp = {"code": 403, "msg": "Chỉ chủ phòng mới có thể đổi LP!"}
                    else:
                        room['match_hp'] = hp
                        room['last_activity'] = time.time()
                        print(f"[CUSTOM ROOM] Room {code} HP updated to {hp}")
                        resp = {"code": 200, "room": room}

            elif self.path == '/api/select_room_troop':
                code = str(req.get('room_id', '')).strip()
                acc_id = req.get('account_id')
                troop_id = int(req.get('troop_id', 121))
                sel_cards = req.get('cards')
                sel_extra = req.get('extra_cards')
                with ROOM_LOCK:
                    room = _find_custom_room(code)
                    if not room:
                        resp = {"code": 404, "msg": "Phòng không tồn tại!"}
                    elif room.get('status') == 'battle':
                        resp = {"code": 400, "msg": "Trận đấu đang diễn ra!"}
                    else:
                        room_srv_id = normalize_server_id(room.get('server_id', 1))
                        def _upd_troop(u):
                            u['cur_troop_id'] = troop_id
                            if isinstance(sel_cards, list) and len(sel_cards) > 0:
                                c_list, e_list = ensure_deck_cards(acc_id, sel_cards, sel_extra or [], server_id=room_srv_id)
                                u['cards'] = c_list
                                u['extra_cards'] = e_list
                            elif isinstance(u.get('dark_troops'), dict):
                                dt = u['dark_troops'].get(str(troop_id)) or u['dark_troops'].get(troop_id)
                                if isinstance(dt, dict) and dt.get('cards'):
                                    u['cards'], u['extra_cards'] = ensure_deck_cards(acc_id, dt.get('cards', []), dt.get('extra_cards', []), server_id=room_srv_id)
                        _sync_room_member_field(room, acc_id, _upd_troop)
                        room['last_activity'] = time.time()
                        resp = {"code": 200, "room": room}

            elif self.path == '/api/query_room':
                raw_code = str(req.get('room_id', '')).strip()
                acc_id = req.get('account_id')
                my_name = req.get('name', 'Duelist')
                my_level = int(req.get('level', 50))
                my_avatar = int(req.get('avatar', 201))
                my_cards, my_extra = ensure_deck_cards(acc_id, req.get('cards', []), req.get('extra_cards', []), server_id=srv_id)
                troop_ids = [int(t) for t in (req.get('troop_ids') or []) if str(t).isdigit()]
                cur_troop_id = req.get('cur_troop_id')
                dark_troops = req.get('dark_troops') if isinstance(req.get('dark_troops'), dict) else None

                guest_gc, guest_sc, guest_bc, guest_trophy = 0, 0, 0, 800
                try:
                    with get_db() as conn:
                        with conn.cursor() as cur:
                            cur.execute("SELECT status, gold_cup, silver_cup, bronze_cup, trophy FROM accounts WHERE id = %s", (acc_id,))
                            row = cur.fetchone()
                            if not row or row.get('status') == 0:
                                self._send_json({"code": 403, "msg": "Tài khoản bị khóa!"})
                                return
                            if row:
                                guest_gc = int(row.get('gold_cup', 0) or 0)
                                guest_sc = int(row.get('silver_cup', 0) or 0)
                                guest_bc = int(row.get('bronze_cup', 0) or 0)
                                guest_trophy = int(row.get('trophy', 800) or 800)
                except Exception as e:
                    print(f"[ROOM DB ERR] {e}")

                with ROOM_LOCK:
                    room = _find_custom_room(raw_code)
                    if not room:
                        resp = {"code": 404, "msg": "Phòng không tồn tại hoặc đã đóng!"}
                    elif normalize_server_id(room.get('server_id', 1)) != srv_id:
                        resp = {"code": 403, "msg": f"Phòng {raw_code} thuộc Server {normalize_server_id(room.get('server_id', 1))}, không thể vào từ Server {srv_id}!"}
                    else:
                        room['last_activity'] = time.time()
                        existing_user = None
                        for sk in ('playerA', 'playerB', 'playerO', 'creator'):
                            u = room.get(sk)
                            if isinstance(u, dict) and _same_acc_id(u.get('id'), acc_id):
                                existing_user = u
                                break

                        preserved_win = int(existing_user.get('win', 0) or 0) if existing_user else 0
                        preserved_troop_ids = troop_ids or (existing_user.get('troop_ids') if existing_user else None) or [121, 122, 123]
                        preserved_cur_troop = int(cur_troop_id) if cur_troop_id else (int(existing_user.get('cur_troop_id') or preserved_troop_ids[0]) if existing_user else preserved_troop_ids[0])
                        preserved_dark = dark_troops if dark_troops is not None else (existing_user.get('dark_troops') if existing_user else {})

                        updated_user = {
                            "id": acc_id,
                            "name": my_name,
                            "level": my_level,
                            "avatar": my_avatar,
                            "gold": 100000,
                            "ingot": 10000,
                            "trophy": guest_trophy,
                            "win": preserved_win,
                            "is_online": True,
                            "gold_cup": guest_gc,
                            "silver_cup": guest_sc,
                            "bronze_cup": guest_bc,
                            "cards": my_cards,
                            "extra_cards": my_extra,
                            "troop_ids": preserved_troop_ids,
                            "cur_troop_id": preserved_cur_troop,
                            "dark_troops": preserved_dark
                        }

                        if _same_acc_id(room.get('creator_id'), acc_id):
                            was_A = room.get('playerA') and _same_acc_id(room['playerA'].get('id'), acc_id)
                            was_B = room.get('playerB') and _same_acc_id(room['playerB'].get('id'), acc_id)
                            was_O = room.get('playerO') and _same_acc_id(room['playerO'].get('id'), acc_id)
                            room['creator'] = updated_user
                            if was_A:
                                room['playerA'] = updated_user
                            elif was_B:
                                room['playerB'] = updated_user
                            elif was_O:
                                room['playerO'] = updated_user
                        else:
                            if room.get('playerA') and _same_acc_id(room['playerA'].get('id'), acc_id):
                                room['playerA'] = updated_user
                            elif room.get('playerB') and _same_acc_id(room['playerB'].get('id'), acc_id):
                                room['playerB'] = updated_user
                            elif room.get('playerO') and _same_acc_id(room['playerO'].get('id'), acc_id):
                                room['playerO'] = updated_user
                            elif room.get('playerA') is None:
                                room['playerA'] = updated_user
                                print(f"[CUSTOM ROOM] {my_name} joined room {raw_code} as Player A")
                            elif room.get('playerB') is None:
                                room['playerB'] = updated_user
                                print(f"[CUSTOM ROOM] {my_name} joined room {raw_code} as Player B")
                            elif room.get('playerO') is None:
                                room['playerO'] = updated_user
                                print(f"[CUSTOM ROOM] {my_name} joined room {raw_code} as Observer (Player O)")
                            else:
                                resp = {"code": 400, "msg": "Phòng đã đầy (tối đa 3 người)!"}
                                self._send_json(resp)
                                return
                        resp = {"code": 200, "room": room}

            elif self.path == '/api/get_room_status':
                code = str(req.get('room_id', '')).strip()
                with ROOM_LOCK:
                    room = _find_custom_room(code)
                    if not room:
                        resp = {"code": 404, "msg": "Phòng đã đóng!"}
                    else:
                        room['last_activity'] = time.time()
                        resp = {"code": 200, "room": room}

            elif self.path == '/api/start_room_battle':
                code = str(req.get('room_id', '')).strip()
                acc_id = req.get('account_id')
                with ROOM_LOCK:
                    room = _find_custom_room(code)
                    if not room:
                        resp = {"code": 404, "msg": "Phòng không tồn tại!"}
                    else:
                        pA = room.get('playerA')
                        pB = room.get('playerB')
                        if not pA or not pB:
                            resp = {"code": 400, "msg": "Chưa đủ 2 người chơi tham chiến!"}
                        elif not _same_acc_id(room.get('creator_id'), acc_id):
                            resp = {"code": 403, "msg": "Chỉ chủ phòng mới có thể bắt đầu trận đấu!"}
                        elif room.get('status') == 'battle' and room.get('match_id'):
                            resp = {
                                "code": 200,
                                "room": room,
                                "match_id": room['match_id'],
                                "seed": room.get('seed'),
                                "first_player_id": room.get('first_player_id'),
                                "first_slot": room.get('first_slot')
                            }
                        else:
                            room_srv_id = normalize_server_id(room.get('server_id', 1))
                            for duelist in (pA, pB):
                                if room.get('type') == 2 and isinstance(duelist.get('dark_troops'), dict):
                                    cur_tid = str(duelist.get('cur_troop_id') or 121)
                                    dt = duelist['dark_troops'].get(cur_tid) or duelist['dark_troops'].get(int(cur_tid) if cur_tid.isdigit() else 121)
                                    if isinstance(dt, dict) and dt.get('cards'):
                                        duelist['cards'], duelist['extra_cards'] = ensure_deck_cards(duelist.get('id'), dt.get('cards', []), dt.get('extra_cards', []), server_id=room_srv_id)
                                        continue
                                duelist['cards'], duelist['extra_cards'] = ensure_deck_cards(duelist.get('id'), duelist.get('cards'), duelist.get('extra_cards'), server_id=room_srv_id)

                            match_id = f"m_room_{code}_{int(time.time()*1000)}_{random.randint(10, 99)}"
                            seed = random.randint(1, 65535)
                            first_slot = random.choice(["A", "B"])
                            first_player_id = pA.get('id') if first_slot == "A" else pB.get('id')
                            second_player_id = pB.get('id') if first_slot == "A" else pA.get('id')

                            ACTIVE_MATCHES[match_id] = {
                                "p1": None, "p2": None,
                                "p1_user": str(first_player_id or ""), "p2_user": str(second_player_id or ""),
                                "p1_bound": False, "p2_bound": False,
                                "p1_dropped_notified": False, "p2_dropped_notified": False,
                                "p1_reconnect_token": 0, "p2_reconnect_token": 0,
                                "turn_bonus": 0, "pending_actions": [],
                                "pending_actions_by_slot": {},
                                "watchers": set(),
                                "action_history": [],
                                "action_seq": 0,
                                "last_action_time": time.time(),
                                "created_at": time.time(),
                                "ready_at": None
                            }

                            room['status'] = "battle"
                            room['match_id'] = match_id
                            room['seed'] = seed
                            room['first_slot'] = first_slot
                            room['first_player_id'] = first_player_id
                            room['last_activity'] = time.time()
                            print(f"[CUSTOM ROOM] Room {code} starting battle! Match ID: {match_id}, first_slot={first_slot}, first_player_id={first_player_id}, hp={room.get('match_hp', 8000)}")
                            resp = {
                                "code": 200,
                                "room": room,
                                "match_id": match_id,
                                "seed": seed,
                                "first_player_id": first_player_id,
                                "first_slot": first_slot
                            }

            elif self.path == '/api/finish_room_battle':
                code = str(req.get('room_id', '')).strip()
                match_id = str(req.get('match_id', '')).strip()
                acc_id = req.get('account_id')
                result = req.get('result')
                is_watcher = bool(req.get('is_watcher', False))
                with ROOM_LOCK:
                    room = _find_custom_room(code, match_id)
                    if not room:
                        resp = {"code": 200, "msg": "Room not active", "room": None}
                    else:
                        _finish_room_battle_state(room, match_id=match_id, acc_id=acc_id, result=result, is_watcher=is_watcher)
                        print(f"[CUSTOM ROOM] Match finished in room {room.get('code')} (match={match_id}), returned to waiting state")
                        resp = {"code": 200, "msg": "Returned to waiting room", "room": room}

            elif self.path == '/api/leave_room':
                code = str(req.get('room_id', '')).strip()
                acc_id = req.get('account_id')
                with ROOM_LOCK:
                    room = _find_custom_room(code)
                    if room:
                        if _same_acc_id(room.get('creator_id'), acc_id):
                            CUSTOM_PVP_ROOMS.pop(str(room.get('code')), None)
                            print(f"[CUSTOM ROOM] Room {room.get('code')} closed/destroyed on exit by host {acc_id}")
                        else:
                            if room.get('status') == 'battle':
                                pA = room.get('playerA') or {}
                                pB = room.get('playerB') or {}
                                pA_id = pA.get('id') if isinstance(pA, dict) else None
                                pB_id = pB.get('id') if isinstance(pB, dict) else None
                                if _same_acc_id(acc_id, pA_id) or _same_acc_id(acc_id, pB_id):
                                    _finish_room_battle_state(room, match_id=room.get('match_id'), acc_id=acc_id, result=2, is_watcher=False)
                            if room.get('playerB') and _same_acc_id(room['playerB'].get('id'), acc_id):
                                room['playerB'] = None
                            elif room.get('playerA') and _same_acc_id(room['playerA'].get('id'), acc_id):
                                room['playerA'] = None
                            elif room.get('playerO') and _same_acc_id(room['playerO'].get('id'), acc_id):
                                room['playerO'] = None
                            room['last_activity'] = time.time()
                            if room.get('playerA') is None and room.get('playerB') is None and room.get('playerO') is None:
                                CUSTOM_PVP_ROOMS.pop(str(room.get('code')), None)
                resp = {"code": 200, "msg": "OK"}

            elif self.path == '/api/destroy_room':
                code = str(req.get('room_id', '')).strip()
                match_id = str(req.get('match_id', '')).strip()
                acc_id = req.get('account_id')
                force_close = bool(req.get('force_close', False))
                result = req.get('result')
                with ROOM_LOCK:
                    room = _find_custom_room(code, match_id)
                    if not room:
                        resp = {"code": 200, "msg": "OK", "removed": []}
                    elif force_close and _same_acc_id(room.get('creator_id'), acc_id):
                        c_key = str(room.get('code'))
                        CUSTOM_PVP_ROOMS.pop(c_key, None)
                        print(f"[CUSTOM ROOM] Force closed room {c_key}")
                        resp = {"code": 200, "msg": "Room closed", "removed": [c_key]}
                    else:
                        _finish_room_battle_state(room, match_id=match_id, acc_id=acc_id, result=result, is_watcher=False)
                        resp = {"code": 200, "msg": "Room returned to waiting", "room": room, "removed": []}

            elif self.path == '/api/save_replay':
                acc_id = req.get('account_id')
                rep_id = req.get('replay_id') or f"rep_{int(time.time()*1000)}_{random.randint(100, 999)}"
                oppo_name = str(req.get('opponent_name', 'Opponent'))[:64]
                oppo_level = int(req.get('opponent_level', 1))
                oppo_avatar = int(req.get('opponent_avatar', 201))
                result = int(req.get('result', 1))
                btype = int(req.get('battle_type', 212))

                if not _is_valid_pvp_replay_type(btype):
                    resp = {"code": 200, "msg": "Skipped saving non-PVP replay", "replay_id": rep_id}
                    self.send_response(200)
                    self.send_header('Content-Type', 'application/json; charset=utf-8')
                    self.send_header('Access-Control-Allow-Origin', '*')
                    self.end_headers()
                    self.wfile.write(json.dumps(resp, ensure_ascii=False).encode('utf-8'))
                    return

                trophy_chg = int(req.get('trophy_change', 0))
                player_tr = req.get('player_trophy')
                oppo_tr = req.get('opponent_trophy')
                rd_obj = req.get('replay_data', {})
                if isinstance(rd_obj, dict):
                    rd_obj.setdefault('battle_type', btype)
                    rd_obj.setdefault('account_id', int(acc_id) if str(acc_id or '').isdigit() else acc_id)
                    rd_obj.setdefault('replay_id', rep_id)
                    rd_obj.setdefault('result', result)
                    if player_tr is not None:
                        rd_obj['player_trophy'] = int(player_tr)
                        if isinstance(rd_obj.get('player'), dict):
                            rd_obj['player']['_trophy'] = int(player_tr)
                    if oppo_tr is not None:
                        rd_obj['opponent_trophy'] = int(oppo_tr)
                        if isinstance(rd_obj.get('opponent'), dict):
                            rd_obj['opponent']['_trophy'] = int(oppo_tr)
                rep_data = json.dumps(rd_obj, ensure_ascii=False)

                with get_db(srv_id) as conn:
                    with conn.cursor() as cur:
                        cur.execute("""
                            INSERT INTO match_replays 
                            (replay_id, account_id, opponent_name, opponent_level, opponent_avatar, result, battle_type, trophy_change, replay_data)
                            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
                            ON DUPLICATE KEY UPDATE replay_data = VALUES(replay_data)
                        """, (rep_id, acc_id, oppo_name, oppo_level, oppo_avatar, result, btype, trophy_chg, rep_data))
                        conn.commit()
                resp = {"code": 200, "msg": "Lưu trận đấu thành công!", "replay_id": rep_id}
                print(f"[REPLAY S{srv_id}] Saved match replay {rep_id} (type={btype}) for account {acc_id}")

            elif self.path == '/api/get_replays':
                acc_id = req.get('account_id')
                btype = req.get('battle_type')
                filter_sql = _replay_filter_clause(btype)
                with get_dual_db(srv_id) as (acc_conn, srv_conn):
                    cur = acc_conn.cursor()
                    srv_cur = cur if srv_conn is acc_conn else srv_conn.cursor()
                    try:
                        srv_cur.execute(f"""
                            SELECT replay_id, account_id, opponent_name, opponent_level, opponent_avatar, result, battle_type, trophy_change, replay_data, UNIX_TIMESTAMP(created_at) as ts
                            FROM match_replays
                            WHERE account_id = %s AND {filter_sql}
                            ORDER BY id DESC LIMIT 30
                        """, (acc_id,))
                        rows = srv_cur.fetchall()

                        opp_ids = []
                        opp_names = []
                        parsed_rds = []
                        for r in rows:
                            rd = {}
                            if r.get('replay_data'):
                                try:
                                    rd = json.loads(r['replay_data']) if isinstance(r['replay_data'], str) else r['replay_data']
                                except Exception:
                                    rd = {}
                            parsed_rds.append(rd if isinstance(rd, dict) else {})
                            oid = (rd.get('opponent') or {}).get('_id') if isinstance(rd, dict) else None
                            if oid:
                                opp_ids.append(oid)
                            if r.get('opponent_name'):
                                opp_names.append(r['opponent_name'])
                        by_id, by_name = _fetch_accounts_lookup(cur, [acc_id] + opp_ids, opp_names)
                    finally:
                        try: cur.close()
                        except Exception: pass
                        if srv_cur is not cur:
                            try: srv_cur.close()
                            except Exception: pass

                acc_row = by_id.get(int(acc_id)) if str(acc_id or '').isdigit() else None
                default_user_trophy = int(acc_row['trophy']) if acc_row and acc_row.get('trophy') is not None else 800
                default_user_name = (acc_row.get('character_name') or acc_row.get('username')) if acc_row else "Duelist"
                default_user_level = int(acc_row.get('level') or 50) if acc_row else 50
                default_user_avatar = int(acc_row.get('avatar') or 101) if acc_row else 101

                replays = []
                for r, rd in zip(rows, parsed_rds):
                    p_obj = rd.get('player') if isinstance(rd.get('player'), dict) else {}
                    o_obj = rd.get('opponent') if isinstance(rd.get('opponent'), dict) else {}
                    o_id = o_obj.get('_id')
                    opp_acc = (by_id.get(int(o_id)) if o_id and str(o_id).isdigit() else None) or by_name.get(r['opponent_name'])
                    p_tr = rd.get('player_trophy') or p_obj.get('_trophy') or default_user_trophy
                    o_tr = rd.get('opponent_trophy') or o_obj.get('_trophy') or (opp_acc['trophy'] if opp_acc else None) or 800
                    replays.append({
                        "replay_id": r['replay_id'],
                        "account_id": r['account_id'],
                        "player_id": p_obj.get('_id') or r['account_id'],
                        "player_name": p_obj.get('_name') or default_user_name,
                        "player_level": int(p_obj.get('_level') or default_user_level),
                        "player_avatar": int(p_obj.get('_avatar') or default_user_avatar),
                        "opponent_id": (opp_acc['id'] if opp_acc else None) or o_id or 2,
                        "opponent_name": r['opponent_name'],
                        "opponent_level": int(o_obj.get('_level') or r['opponent_level'] or (opp_acc['level'] if opp_acc else 50)),
                        "opponent_avatar": int(o_obj.get('_avatar') or r['opponent_avatar'] or (opp_acc['avatar'] if opp_acc else 201)),
                        "opponent_gold_cup": int((opp_acc.get('gold_cup') if opp_acc else 0) or 0),
                        "opponent_silver_cup": int((opp_acc.get('silver_cup') if opp_acc else 0) or 0),
                        "opponent_bronze_cup": int((opp_acc.get('bronze_cup') if opp_acc else 0) or 0),
                        "result": int(rd.get('result') if rd.get('result') is not None else r['result']),
                        "battle_type": int(rd.get('battle_type') or r['battle_type'] or 212),
                        "trophy_change": r['trophy_change'],
                        "player_trophy": int(p_tr),
                        "opponent_trophy": int(o_tr),
                        "is_attacker": rd.get('is_attacker'),
                        "round": int(rd.get('round') or 5),
                        "timestamp": r['ts']
                    })
                resp = {"code": 200, "replays": replays}

            elif self.path == '/api/get_replay_detail':
                rep_id = str(req.get('replay_id') or req.get('id') or '')
                viewer_id = req.get('account_id')
                is_watch = bool(req.get('is_watch'))
                row = None
                for cand_srv in (srv_id, 1 if srv_id == SERVER_2_ID else SERVER_2_ID):
                    with get_db(cand_srv) as r_conn:
                        with r_conn.cursor() as r_cur:
                            sel = "SELECT id, replay_id, account_id, opponent_name, opponent_level, opponent_avatar, result, battle_type, trophy_change, replay_data, UNIX_TIMESTAMP(created_at) as ts FROM match_replays"
                            if rep_id.isdigit():
                                r_cur.execute(f"{sel} WHERE replay_id = %s OR id = %s", (rep_id, int(rep_id)))
                            else:
                                r_cur.execute(f"{sel} WHERE replay_id = %s", (rep_id,))
                            row = r_cur.fetchone()
                    if row:
                        break
                with get_db(1) as conn:
                    with conn.cursor() as cur:
                        if row:
                            rep_data = json.loads(row['replay_data']) if isinstance(row['replay_data'], str) else row['replay_data']
                            if not isinstance(rep_data, dict):
                                rep_data = {}
                            p_obj = rep_data.setdefault('player', {}) if isinstance(rep_data.get('player'), dict) else {}
                            o_obj = rep_data.setdefault('opponent', {}) if isinstance(rep_data.get('opponent'), dict) else {}
                            if not isinstance(rep_data.get('player'), dict):
                                rep_data['player'] = p_obj
                            if not isinstance(rep_data.get('opponent'), dict):
                                rep_data['opponent'] = o_obj
                            by_id, by_name = _fetch_accounts_lookup(
                                cur,
                                [row['account_id'], p_obj.get('_id'), o_obj.get('_id')],
                                [row['opponent_name']]
                            )
                            acc_r = by_id.get(int(row['account_id'])) if str(row.get('account_id') or '').isdigit() else None
                            opp_id = o_obj.get('_id')
                            opp_r = (by_id.get(int(opp_id)) if opp_id and str(opp_id).isdigit() else None) or by_name.get(row['opponent_name'])
                            user_trophy = int(acc_r['trophy']) if acc_r and acc_r.get('trophy') is not None else 800
                            opp_trophy = int(opp_r['trophy']) if opp_r and opp_r.get('trophy') is not None else 800

                            if not rep_data.get('timestamp') and row.get('ts'):
                                rep_data['timestamp'] = int(row['ts'] * 1000)
                            if not rep_data.get('ts') and row.get('ts'):
                                rep_data['ts'] = row['ts']
                            rep_data.setdefault('replay_id', row['replay_id'])
                            rep_data.setdefault('account_id', row['account_id'])
                            rep_data.setdefault('battle_type', int(row['battle_type'] or 212))
                            rep_data.setdefault('result', int(row['result'] or 1))
                            rep_data.setdefault('trophy_change', int(row['trophy_change'] or 0))

                            if acc_r:
                                p_obj.setdefault('_id', acc_r['id'])
                                p_obj.setdefault('_name', acc_r.get('character_name') or acc_r.get('username') or 'Duelist')
                                p_obj.setdefault('_level', int(acc_r.get('level') or 50))
                                p_obj.setdefault('_avatar', int(acc_r.get('avatar') or 101))
                                if not p_obj.get('_crown'):
                                    p_crown = _crown_from_account(acc_r)
                                    if p_crown:
                                        p_obj['_crown'] = p_crown
                            o_obj.setdefault('_name', row['opponent_name'] or 'Opponent')
                            o_obj.setdefault('_level', int(row['opponent_level'] or (opp_r.get('level') if opp_r else 50) or 50))
                            o_obj.setdefault('_avatar', int(row['opponent_avatar'] or (opp_r.get('avatar') if opp_r else 201) or 201))
                            if opp_r:
                                o_obj.setdefault('_id', opp_r['id'])
                                if not o_obj.get('_crown'):
                                    o_crown = _crown_from_account(opp_r)
                                    if o_crown:
                                        o_obj['_crown'] = o_crown

                            p_tr = rep_data.get('player_trophy') or p_obj.get('_trophy') or user_trophy
                            o_tr = rep_data.get('opponent_trophy') or o_obj.get('_trophy') or opp_trophy
                            rep_data['player_trophy'] = int(p_tr)
                            rep_data['opponent_trophy'] = int(o_tr)
                            p_obj['_trophy'] = int(p_tr)
                            o_obj['_trophy'] = int(o_tr)

                            watch_count = None
                            if is_watch and viewer_id and str(viewer_id).isdigit():
                                ensure_replay_reactions_db(cur)
                                cur.execute(
                                    "INSERT IGNORE INTO match_replay_reactions (replay_id, account_id, reaction_type) VALUES (%s, %s, 2)",
                                    (row['replay_id'], int(viewer_id))
                                )
                                _CHAT_HISTORY_CACHE["time"] = 0
                                reacts = _get_replay_reactions_map(cur, [row['replay_id']]).get(row['replay_id'], {"watches": []})
                                watch_count = len(reacts.get("watches") or [])

                            resp = {
                                "code": 200,
                                "replay_id": row['replay_id'],
                                "account_id": row['account_id'],
                                "battle_type": int(rep_data['battle_type']),
                                "result": int(rep_data['result']),
                                "trophy_change": int(rep_data['trophy_change']),
                                "replay_data": rep_data
                            }
                            if watch_count is not None:
                                resp["watch_count"] = watch_count
                        else:
                            resp = {"code": 404, "msg": "Không tìm thấy dữ liệu trận đấu!"}

            elif self.path == '/api/share_replay':
                acc_id = int(req.get('account_id', 1))
                rep_id = str(req.get('replay_id', ''))
                share_text = str(req.get('text', '')).strip()

                with get_dual_db(srv_id) as (acc_conn, srv_conn):
                    cur = acc_conn.cursor()
                    srv_cur = cur if srv_conn is acc_conn else srv_conn.cursor()
                    try:
                        srv_cur.execute("""
                            SELECT replay_id, account_id, opponent_name, opponent_level, opponent_avatar,
                                   result, battle_type, trophy_change, replay_data, UNIX_TIMESTAMP(created_at) as ts
                            FROM match_replays
                            WHERE replay_id = %s
                        """, (rep_id,))
                        rep_row = srv_cur.fetchone()
                        if not rep_row:
                            pend = req.get('pending_replay')
                            if isinstance(pend, dict) and isinstance(pend.get('replay_data'), dict):
                                p_rd = pend['replay_data']
                                p_bt = int(pend.get('battle_type') or p_rd.get('battle_type') or 212)
                                p_res = int(pend.get('result') or p_rd.get('result') or 1)
                                p_tc = int(pend.get('trophy_change') or p_rd.get('trophy_change') or 0)
                                p_oname = str(pend.get('opponent_name') or 'Duelist')[:64]
                                p_olvl = int(pend.get('opponent_level') or 50)
                                p_oav = int(pend.get('opponent_avatar') or 201)
                                p_json = json.dumps(p_rd, ensure_ascii=False)
                                srv_cur.execute("""
                                    INSERT INTO match_replays
                                    (replay_id, account_id, opponent_name, opponent_level, opponent_avatar, result, battle_type, trophy_change, replay_data)
                                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
                                    ON DUPLICATE KEY UPDATE replay_data = VALUES(replay_data)
                                """, (rep_id, acc_id, p_oname, p_olvl, p_oav, p_res, p_bt, p_tc, p_json))
                                if srv_conn is not acc_conn:
                                    srv_conn.commit()
                                rep_row = {
                                    "replay_id": rep_id,
                                    "account_id": acc_id,
                                    "opponent_name": p_oname,
                                    "opponent_level": p_olvl,
                                    "opponent_avatar": p_oav,
                                    "result": p_res,
                                    "battle_type": p_bt,
                                    "trophy_change": p_tc,
                                    "replay_data": p_json,
                                    "ts": int(time.time())
                                }
                            else:
                                rep_row = {
                                    "replay_id": rep_id,
                                    "account_id": acc_id,
                                    "opponent_name": req.get('opponent_name', "Duelist"),
                                    "opponent_level": int(req.get('opponent_level', 50)),
                                    "opponent_avatar": int(req.get('opponent_avatar', 201)),
                                    "result": int(req.get('result', 1)),
                                    "battle_type": int(req.get('battle_type', 212)),
                                    "trophy_change": int(req.get('trophy_change', 0)),
                                    "replay_data": "{}",
                                    "ts": int(time.time())
                                }
                        rd = {}
                        try:
                            rd = json.loads(rep_row['replay_data']) if isinstance(rep_row['replay_data'], str) else rep_row['replay_data']
                        except Exception:
                            rd = {}
                        if not isinstance(rd, dict):
                            rd = {}
                        o_obj = rd.get('opponent') if isinstance(rd.get('opponent'), dict) else {}
                        p_obj = rd.get('player') if isinstance(rd.get('player'), dict) else {}
                        by_id, by_name = _fetch_accounts_lookup(
                            cur,
                            [acc_id, o_obj.get('_id')],
                            [rep_row.get('opponent_name')]
                        )
                        acc_row = by_id.get(acc_id)
                        opp_acc = (by_id.get(int(o_obj['_id'])) if o_obj.get('_id') and str(o_obj['_id']).isdigit() else None) or by_name.get(rep_row.get('opponent_name'))
                    finally:
                        try: cur.close()
                        except Exception: pass
                        if srv_cur is not cur:
                            try: srv_cur.close()
                            except Exception: pass

                sender_name = ((acc_row.get('character_name') or acc_row.get('username')) if acc_row else None) or p_obj.get('_name') or "Duelist"
                sender_level = int((acc_row.get('level') if acc_row else None) or p_obj.get('_level') or 50)
                sender_avatar = int((acc_row.get('avatar') if acc_row else None) or p_obj.get('_avatar') or 201)
                sender_trophy = int(rd.get('player_trophy') or p_obj.get('_trophy') or (acc_row.get('trophy') if acc_row else 800) or 800)
                oppo_trophy = int(rd.get('opponent_trophy') or o_obj.get('_trophy') or (opp_acc.get('trophy') if opp_acc else 800) or 800)
                round_cnt = int(rd.get('round', 5) or 5)

                now_ms = int(time.time() * 1000)
                battle_payload = {
                    "replay_id": rep_id,
                    "account_id": acc_id,
                    "text": share_text,
                    "player_name": sender_name,
                    "player_level": sender_level,
                    "player_avatar": sender_avatar,
                    "player_trophy": sender_trophy,
                    "player_gold_cup": int((acc_row.get('gold_cup') if acc_row else 0) or 0),
                    "player_silver_cup": int((acc_row.get('silver_cup') if acc_row else 0) or 0),
                    "player_bronze_cup": int((acc_row.get('bronze_cup') if acc_row else 0) or 0),
                    "opponent_id": int((opp_acc['id'] if opp_acc else 0) or o_obj.get('_id') or 9999),
                    "opponent_name": rep_row['opponent_name'],
                    "opponent_level": int(rep_row['opponent_level'] or 50),
                    "opponent_avatar": int(rep_row['opponent_avatar'] or 201),
                    "opponent_trophy": oppo_trophy,
                    "opponent_gold_cup": int((opp_acc.get('gold_cup') if opp_acc else 0) or 0),
                    "opponent_silver_cup": int((opp_acc.get('silver_cup') if opp_acc else 0) or 0),
                    "opponent_bronze_cup": int((opp_acc.get('bronze_cup') if opp_acc else 0) or 0),
                    "result": int(rep_row['result']),
                    "battle_type": int(rd.get('battle_type') or rep_row['battle_type'] or 212),
                    "trophy_change": int(rep_row['trophy_change'] or 0),
                    "is_attacker": rd.get('is_attacker', True),
                    "round": round_cnt,
                    "timestamp": int(rep_row['ts'] * 1000) if rep_row.get('ts') else now_ms
                }
                content_str = json.dumps(battle_payload, ensure_ascii=False)
                client_msg_id = f"share_{rep_id}_{now_ms}"

                msg_id = 0
                try:
                    with get_db() as conn:
                        with conn.cursor() as cur:
                            ensure_replay_reactions_db(cur)
                            cur.execute(
                                "INSERT IGNORE INTO match_replay_reactions (replay_id, account_id, reaction_type) VALUES (%s, %s, 2)",
                                (rep_id, acc_id)
                            )
                            cur.execute("""
                                INSERT INTO chat_messages (
                                    client_msg_id, account_id, sender_name, level, avatar,
                                    msg_type, card_id, content, timestamp_ms, gold_cup, silver_cup, bronze_cup, trophy
                                ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                            """, (client_msg_id, acc_id, sender_name, sender_level, sender_avatar, 3, 0, content_str, now_ms,
                                  battle_payload['player_gold_cup'],
                                  battle_payload['player_silver_cup'],
                                  battle_payload['player_bronze_cup'],
                                  sender_trophy))
                            conn.commit()
                            cur.execute("SELECT LAST_INSERT_ID() AS id")
                            row_id = cur.fetchone()
                            msg_id = row_id['id'] if row_id else 0
                except Exception as e:
                    print(f"[REPLAY SHARE DB ERR] {e}")

                _CHAT_HISTORY_CACHE["time"] = 0
                msg_obj = {
                    "id": msg_id,
                    "client_msg_id": client_msg_id,
                    "account_id": acc_id,
                    "name": sender_name,
                    "level": sender_level,
                    "avatar": sender_avatar,
                    "gold_cup": battle_payload['player_gold_cup'],
                    "silver_cup": battle_payload['player_silver_cup'],
                    "bronze_cup": battle_payload['player_bronze_cup'],
                    "trophy": sender_trophy,
                    "type": 3,
                    "card_id": 0,
                    "content": content_str,
                    "msg": content_str,
                    "timestamp": now_ms,
                    "battle_data": battle_payload
                }
                send_chat_broadcast_to_server(msg_obj)
                print(f"[REPLAY SHARE] {sender_name} shared replay {rep_id} to combat chat (ID: {msg_id})")
                resp = {"code": 200, "msg": "Chia sẻ chiến tích thành công!", "replay_id": rep_id, "battle_payload": battle_payload, "message": msg_obj}

            elif self.path == '/api/share_like':
                acc_id = int(req.get('account_id', 1))
                rep_id = str(req.get('replay_id', '')).strip()
                action = str(req.get('action', 'like')).strip().lower()
                if not rep_id:
                    resp = {"code": 400, "msg": "Thiếu replay_id"}
                else:
                    with get_db() as conn:
                        with conn.cursor() as cur:
                            ensure_replay_reactions_db(cur)
                            if action == 'cancel':
                                cur.execute("DELETE FROM match_replay_reactions WHERE replay_id = %s AND account_id = %s AND reaction_type = 1", (rep_id, acc_id))
                            else:
                                cur.execute("INSERT IGNORE INTO match_replay_reactions (replay_id, account_id, reaction_type) VALUES (%s, %s, 1)", (rep_id, acc_id))
                            reacts = _get_replay_reactions_map(cur, [rep_id]).get(rep_id, {"likes": [], "watches": []})
                    _CHAT_HISTORY_CACHE["time"] = 0
                    resp = {"code": 200, "replay_id": rep_id, "likes": reacts["likes"], "like_count": len(reacts["likes"]), "watches": reacts["watches"], "watch_count": len(reacts["watches"])}

            elif self.path == '/api/expedition_get_opponents':
                try:
                    acc_id = req.get('account_id')
                    now = datetime.datetime.now()
                    if now.hour < 12:
                        period_key = now.strftime('%Y-%m-%d') + '_am'
                        next_refresh = now.replace(hour=12, minute=0, second=0, microsecond=0)
                    else:
                        period_key = now.strftime('%Y-%m-%d') + '_pm'
                        next_day = now + datetime.timedelta(days=1)
                        next_refresh = next_day.replace(hour=0, minute=0, second=0, microsecond=0)
                    next_refresh_ms = int(next_refresh.timestamp() * 1000)

                    defeated_list = []
                    lottery_power = 0

                    with get_dual_db(srv_id) as (acc_conn, srv_conn):
                        cur = acc_conn.cursor()
                        srv_cur = cur if srv_conn is acc_conn else srv_conn.cursor()
                        try:
                            if acc_id:
                                srv_cur.execute("SELECT period_key, defeated_ids, lottery_power FROM user_expedition_state WHERE account_id = %s", (acc_id,))
                                row = srv_cur.fetchone()
                                if row:
                                    lottery_power = row.get('lottery_power', 0)
                                    if row['period_key'] == period_key:
                                        try:
                                            defeated_list = json.loads(row['defeated_ids']) if row['defeated_ids'] else []
                                        except:
                                            defeated_list = []
                                    else:
                                        srv_cur.execute("UPDATE user_expedition_state SET period_key = %s, defeated_ids = '[]' WHERE account_id = %s", (period_key, acc_id))
                                        srv_conn.commit()
                                else:
                                    srv_cur.execute("INSERT INTO user_expedition_state (account_id, period_key, defeated_ids, lottery_power) VALUES (%s, %s, '[]', 0)", (acc_id, period_key))
                                    srv_conn.commit()

                            cur.execute("""
                                SELECT id, character_name, level, trophy, avatar, character_id, gold_cup, silver_cup, bronze_cup
                                FROM accounts
                                WHERE status = 1
                                ORDER BY trophy DESC, id ASC
                                LIMIT 10
                            """)
                            top_accs = cur.fetchall()

                            opponents = []
                            reward_by_rank = {
                                1: 300, 2: 280, 3: 250, 4: 220, 5: 200,
                                6: 180, 7: 160, 8: 140, 9: 120, 10: 100
                            }
                            mark_level_by_rank = {
                                1: 3, 2: 3, 3: 2, 4: 2, 5: 2,
                                6: 1, 7: 1, 8: 1, 9: 1, 10: 1
                            }

                            for idx, acc in enumerate(top_accs, 1):
                                aid = acc['id']
                                is_def = (aid in defeated_list) or (idx in defeated_list) or (str(aid) in [str(x) for x in defeated_list]) or (str(idx) in [str(x) for x in defeated_list])

                                srv_cur.execute("SELECT cards, extra_cards FROM user_decks WHERE account_id = %s ORDER BY is_active DESC, deck_slot ASC LIMIT 1", (aid,))
                                deck_row = srv_cur.fetchone()
                                deck_cards = []
                                extra_deck_cards = []
                                if deck_row and deck_row.get('cards'):
                                    try:
                                        raw_c = deck_row['cards']
                                        deck_cards = json.loads(raw_c) if isinstance(raw_c, str) else raw_c
                                    except Exception:
                                        pass
                                if deck_row and deck_row.get('extra_cards'):
                                    try:
                                        raw_ec = deck_row['extra_cards']
                                        extra_deck_cards = json.loads(raw_ec) if isinstance(raw_ec, str) else raw_ec
                                    except Exception:
                                        pass
                                deck_cards, extra_deck_cards = normalize_deck_split(deck_cards, extra_deck_cards)
                                if srv_id == SERVER_2_ID:
                                    deck_cards = filter_s2_cards(deck_cards, ALL_CARD_MAX_COUNTS)
                                    extra_deck_cards = filter_s2_cards(extra_deck_cards, ALL_CARD_MAX_COUNTS)

                                if len(deck_cards) < 30:
                                    if srv_id == SERVER_2_ID:
                                        deck_cards = list(S2_STARTER_MAIN_CARDS)
                                        if not extra_deck_cards:
                                            extra_deck_cards = list(S2_STARTER_EXTRA_CARDS)
                                    else:
                                        deck_cards = [10001, 10002, 10003, 10004, 10005, 10006, 10007, 10008, 10009, 10010,
                                                      20001, 20002, 20003, 20004, 20005, 20006, 20007, 20008, 20009, 20010,
                                                      30001, 30002, 30003, 30004, 30005, 30006, 30007, 30008, 30009, 30010,
                                                      12293, 12299, 12291, 12224, 12151, 11899, 21093, 20621, 30575, 30035]
                        finally:
                            try: cur.close()
                            except Exception: pass
                            if srv_cur is not cur:
                                try: srv_cur.close()
                                except Exception: pass

                                r_count = reward_by_rank.get(idx, 100)
                                m_lvl = mark_level_by_rank.get(idx, 1)
                                is_boss = (idx == 1)

                                opponents.append({
                                    "rank": idx,
                                    "id": aid,
                                    "name": acc['character_name'],
                                    "level": max(50, acc.get('level', 50)),
                                    "mark_level": m_lvl,
                                    "avatar": acc.get('avatar', 201),
                                    "trophy": acc.get('trophy', 800),
                                    "gold_cup": acc.get('gold_cup', 0),
                                    "silver_cup": acc.get('silver_cup', 0),
                                    "bronze_cup": acc.get('bronze_cup', 0),
                                    "is_boss": is_boss,
                                    "is_defeated": is_def,
                                    "reward_item": 7352,
                                    "reward_count": r_count,
                                    "cards": deck_cards,
                                    "extra_cards": extra_deck_cards
                                })
                            resp = {
                                "code": 200,
                                "opponents": opponents,
                                "defeated_ids": defeated_list,
                                "lottery_power": lottery_power,
                                "next_refresh": next_refresh_ms,
                                "period_key": period_key
                            }
                except Exception as ex:
                    print(f"[EXPEDITION OPPONENTS ERR] {ex}")
                    resp = {"code": 500, "msg": str(ex)}

            elif self.path == '/api/claim_expedition_reward':
                acc_id = req.get('account_id')
                reward_count = int(req.get('count', 100))
                opp_id = req.get('opponent_id')
                opp_rank = req.get('opponent_rank')
                if not acc_id or reward_count <= 0:
                    resp = {"code": 400, "msg": "Invalid request"}
                else:
                    try:
                        now = datetime.datetime.now()
                        period_key = now.strftime('%Y-%m-%d') + ('_am' if now.hour < 12 else '_pm')
                        with get_dual_db(srv_id) as (acc_conn, srv_conn):
                            cur = acc_conn.cursor()
                            srv_cur = cur if srv_conn is acc_conn else srv_conn.cursor()
                            try:
                                cur.execute("UPDATE accounts SET gem = gem + %s WHERE id = %s", (reward_count, acc_id))

                                srv_cur.execute("SELECT period_key, defeated_ids FROM user_expedition_state WHERE account_id = %s", (acc_id,))
                                s_row = srv_cur.fetchone()
                                defeated_list = []
                                if s_row and s_row['period_key'] == period_key:
                                    try:
                                        defeated_list = json.loads(s_row['defeated_ids']) if s_row['defeated_ids'] else []
                                    except:
                                        defeated_list = []
                                if opp_id is not None and opp_id not in defeated_list:
                                    defeated_list.append(opp_id)
                                if opp_rank is not None and opp_rank not in defeated_list:
                                    defeated_list.append(opp_rank)

                                srv_cur.execute("""
                                    INSERT INTO user_expedition_state (account_id, period_key, defeated_ids)
                                    VALUES (%s, %s, %s)
                                    ON DUPLICATE KEY UPDATE period_key = %s, defeated_ids = %s
                                """, (acc_id, period_key, json.dumps(defeated_list), period_key, json.dumps(defeated_list)))
                                acc_conn.commit()
                                if srv_conn is not acc_conn:
                                    srv_conn.commit()

                                cur.execute("SELECT gem FROM accounts WHERE id = %s", (acc_id,))
                                p_row = cur.fetchone()
                                total_gem = p_row['gem'] if p_row else reward_count
                                resp = {
                                    "code": 200,
                                    "msg": f"Nhận thành công {reward_count} Linh thạch cao cấp (Gem)!",
                                    "new_gem": total_gem,
                                    "count": reward_count,
                                    "defeated_ids": defeated_list
                                }
                                print(f"[EXPEDITION REWARD S{srv_id}] Acc {acc_id} received {reward_count} Gem -> Total Gem: {total_gem}, Defeated: {defeated_list}")
                            finally:
                                try: cur.close()
                                except Exception: pass
                                if srv_cur is not cur:
                                    try: srv_cur.close()
                                    except Exception: pass
                    except Exception as ex:
                        print(f"[CLAIM EXPEDITION REWARD ERR] {ex}")
                        resp = {"code": 500, "msg": str(ex)}

            elif self.path == '/api/lottery_spin':
                acc_id = req.get('account_id')
                count = int(req.get('count', 1))
                use_token = bool(req.get('use_token', False))
                token_id = int(req.get('token_id', 7104))
                cost_ingot = int(req.get('cost_ingot', 20))
                if not acc_id or count <= 0:
                    resp = {"code": 400, "msg": "Invalid request"}
                else:
                    try:
                        with get_dual_db(srv_id) as (acc_conn, srv_conn):
                            cur = acc_conn.cursor()
                            srv_cur = cur if srv_conn is acc_conn else srv_conn.cursor()
                            try:
                                cur.execute("SELECT gold, gem FROM accounts WHERE id = %s", (acc_id,))
                                acc_row = cur.fetchone()
                                if not acc_row:
                                    resp = {"code": 404, "msg": "Account not found"}
                                else:
                                    cur_gem = acc_row['gem']
                                    cur_gold = acc_row['gold']

                                    cur.execute("SELECT count FROM user_props WHERE account_id = %s AND prop_id = %s", (acc_id, token_id))
                                    prop_row = cur.fetchone()
                                    token_count = prop_row['count'] if prop_row else 0

                                    can_pay = False
                                    if use_token and token_count >= count:
                                        cur.execute("UPDATE user_props SET count = count - %s WHERE account_id = %s AND prop_id = %s", (count, acc_id, token_id))
                                        can_pay = True
                                    else:
                                        req_gem = count * cost_ingot
                                        if cur_gem >= req_gem:
                                            cur.execute("UPDATE accounts SET gem = gem - %s WHERE id = %s", (req_gem, acc_id))
                                            cur_gem -= req_gem
                                            can_pay = True
                                        else:
                                            resp = {"code": 400, "msg": "Không đủ Linh thạch cao cấp (Gem) để quay thưởng!"}

                                    if can_pay:
                                        srv_cur.execute("SELECT lottery_power FROM user_expedition_state WHERE account_id = %s", (acc_id,))
                                        pow_row = srv_cur.fetchone()
                                        current_power = (pow_row['lottery_power'] if pow_row else 0)
                                        is_chest_spin = (current_power >= 400)

                                        slot10 = (10, 3, 500, 3) if srv_id == SERVER_2_ID else (10, 12313, 1, 3)
                                        wheel_slots = [
                                            (1, 1, 5, 25),
                                            (2, 3, 50, 4),
                                            (3, 1, 10, 22),
                                            (4, 3, 1, 18),
                                            (5, 1, 50, 16),
                                            (6, 7104, 1, 14),
                                            (7, 1, 100, 10),
                                            (8, 3, 5, 8),
                                            (9, 1, 200, 6),
                                            slot10,
                                            (11, 1, 300, 4),
                                            (12, 7104, 2, 8)
                                        ]
                                        weights = [s[3] for s in wheel_slots]

                                        awarded_items = []
                                        if is_chest_spin:
                                            if srv_id == SERVER_2_ID:
                                                awarded_items.append({"info_id": 3, "num": 500, "slot": 10})
                                                cur.execute("UPDATE accounts SET gem = gem + 500 WHERE id = %s", (acc_id,))
                                                cur_gem += 500
                                            else:
                                                awarded_items.append({"info_id": 12313, "num": 1, "slot": 10})
                                                srv_cur.execute("""
                                                    INSERT INTO user_cards (account_id, card_id, count)
                                                    VALUES (%s, %s, %s)
                                                    ON DUPLICATE KEY UPDATE count = count + %s
                                                """, (acc_id, 12313, 1, 1))
                                        else:
                                            for _ in range(count):
                                                picked = random.choices(wheel_slots, weights=weights, k=1)[0]
                                                slot_idx, i_id, i_num, _ = picked
                                                awarded_items.append({"info_id": i_id, "num": i_num, "slot": slot_idx})

                                                if i_id == 1:
                                                    cur.execute("UPDATE accounts SET gold = gold + %s WHERE id = %s", (i_num, acc_id))
                                                    cur_gold += i_num
                                                elif i_id == 3:
                                                    cur.execute("UPDATE accounts SET gem = gem + %s WHERE id = %s", (i_num, acc_id))
                                                    cur_gem += i_num
                                                elif i_id >= 10000:
                                                    srv_cur.execute("""
                                                        INSERT INTO user_cards (account_id, card_id, count)
                                                        VALUES (%s, %s, %s)
                                                        ON DUPLICATE KEY UPDATE count = count + %s
                                                    """, (acc_id, i_id, i_num, i_num))
                                                else:
                                                    cur.execute("""
                                                        INSERT INTO user_props (account_id, prop_id, count)
                                                        VALUES (%s, %s, %s)
                                                        ON DUPLICATE KEY UPDATE count = count + %s
                                                    """, (acc_id, i_id, i_num, i_num))

                                        now = datetime.datetime.now()
                                        period_key = now.strftime('%Y-%m-%d') + ('_am' if now.hour < 12 else '_pm')
                                        if is_chest_spin:
                                            srv_cur.execute("""
                                                UPDATE user_expedition_state
                                                SET lottery_power = GREATEST(0, lottery_power - 400)
                                                WHERE account_id = %s
                                            """, (acc_id,))
                                        else:
                                            srv_cur.execute("""
                                                INSERT INTO user_expedition_state (account_id, period_key, lottery_power)
                                                VALUES (%s, %s, %s)
                                                ON DUPLICATE KEY UPDATE lottery_power = lottery_power + %s
                                            """, (acc_id, period_key, count, count))
                                        acc_conn.commit()
                                        if srv_conn is not acc_conn:
                                            srv_conn.commit()

                                        srv_cur.execute("SELECT lottery_power FROM user_expedition_state WHERE account_id = %s", (acc_id,))
                                        pow_row = srv_cur.fetchone()
                                        tot_power = pow_row['lottery_power'] if pow_row else (0 if is_chest_spin else count)

                                        resp = {
                                            "code": 200,
                                            "msg": "Quay thưởng thành công!",
                                            "items": awarded_items,
                                            "new_gem": cur_gem,
                                            "new_gold": cur_gold,
                                            "lottery_power": tot_power
                                        }
                                        print(f"[LOTTERY SPIN S{srv_id}] Acc {acc_id} spun {count}x, power: {tot_power}, rewards: {awarded_items}")
                            finally:
                                try: cur.close()
                                except Exception: pass
                                if srv_cur is not cur:
                                    try: srv_cur.close()
                                    except Exception: pass
                    except Exception as ex:
                        print(f"[LOTTERY SPIN ERR] {ex}")
                        resp = {"code": 500, "msg": str(ex)}

            elif self.path == '/api/survival_save_state':
                acc_id = req.get('account_id')
                if not acc_id:
                    resp = {"code": 400, "msg": "Missing account_id"}
                else:
                    has_ticket = int(req.get('has_ticket', 1))
                    character_id = int(req.get('character_id', 2))
                    step = int(req.get('step', 1))
                    win_count = int(req.get('win_count', 0))
                    lose_count = int(req.get('lose_count', 0))
                    trophy = int(req.get('trophy', 600))
                    cards_val = req.get('cards')
                    extra_cards_val = req.get('extra_cards')
                    pool_val = req.get('pool')
                    selected_val = req.get('selected')

                    cards_str = json.dumps(cards_val, ensure_ascii=False) if isinstance(cards_val, (list, dict)) else str(cards_val or '[]')
                    extra_cards_str = json.dumps(extra_cards_val, ensure_ascii=False) if isinstance(extra_cards_val, (list, dict)) else str(extra_cards_val or '[]')
                    pool_str = json.dumps(pool_val, ensure_ascii=False) if isinstance(pool_val, (list, dict)) else str(pool_val or '[]')
                    selected_str = json.dumps(selected_val, ensure_ascii=False) if isinstance(selected_val, (list, dict)) else str(selected_val or '[]')

                    with get_db() as conn:
                        with conn.cursor() as cur:
                            cur.execute("""
                                INSERT INTO user_survival_state (
                                    account_id, has_ticket, character_id, step, win_count, lose_count,
                                    trophy, cards, extra_cards, pool, selected
                                ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                                ON DUPLICATE KEY UPDATE
                                    has_ticket = VALUES(has_ticket),
                                    character_id = VALUES(character_id),
                                    step = VALUES(step),
                                    win_count = VALUES(win_count),
                                    lose_count = VALUES(lose_count),
                                    trophy = VALUES(trophy),
                                    cards = VALUES(cards),
                                    extra_cards = VALUES(extra_cards),
                                    pool = VALUES(pool),
                                    selected = VALUES(selected),
                                    updated_at = CURRENT_TIMESTAMP
                            """, (acc_id, has_ticket, character_id, step, win_count, lose_count, trophy, cards_str, extra_cards_str, pool_str, selected_str))
                            conn.commit()
                    resp = {"code": 200, "msg": "Lưu trạng thái Sinh Tử Chiến thành công!"}

            elif self.path == '/api/survival_get_state':
                acc_id = req.get('account_id')
                if not acc_id:
                    resp = {"code": 400, "msg": "Missing account_id"}
                else:
                    with get_db() as conn:
                        with conn.cursor() as cur:
                            cur.execute("SELECT * FROM user_survival_state WHERE account_id = %s", (acc_id,))
                            row = cur.fetchone()
                            if row:
                                def parse_json_field(v):
                                    if not v: return []
                                    try: return json.loads(v)
                                    except: return []
                                resp = {
                                    "code": 200,
                                    "has_state": True,
                                    "has_ticket": row['has_ticket'],
                                    "character_id": row['character_id'],
                                    "step": row['step'],
                                    "win_count": row['win_count'],
                                    "lose_count": row['lose_count'],
                                    "trophy": row['trophy'],
                                    "cards": parse_json_field(row['cards']),
                                    "extra_cards": parse_json_field(row['extra_cards']),
                                    "pool": parse_json_field(row['pool']),
                                    "selected": parse_json_field(row['selected'])
                                }
                            else:
                                resp = {"code": 200, "has_state": False}

            elif self.path == '/api/union_mine':
                acc_id = req.get('account_id')
                with get_db() as conn:
                    with conn.cursor() as cur:
                        cur.execute("SELECT union_id FROM union_members WHERE account_id = %s", (acc_id,))
                        row = cur.fetchone()
                        if row:
                            data = format_union_full_data(row['union_id'], account_id=acc_id)
                            if data:
                                resp = {"code": 200, **data}
                            else:
                                resp = {"code": 404, "msg": "Không tìm thấy công hội!"}
                        else:
                            resp = {"code": 404, "msg": "Chưa gia nhập công hội!"}

            elif self.path == '/api/union_detail':
                u_id = req.get('union_id')
                data = format_union_full_data(u_id, account_id=req.get('account_id'))
                if data:
                    resp = {"code": 200, **data}
                else:
                    resp = {"code": 404, "msg": "Không tìm thấy công hội!"}

            elif self.path in ('/api/union_recommend', '/api/union_search'):
                query = str(req.get('query', '')).strip()
                field = req.get('field', 'name')
                with get_db() as conn:
                    with conn.cursor() as cur:
                        if query and field == 'id' and query.isdigit():
                            cur.execute("SELECT * FROM unions WHERE id = %s", (int(query),))
                        elif query:
                            cur.execute("SELECT * FROM unions WHERE name LIKE %s LIMIT 50", (f"%{query}%",))
                        else:
                            cur.execute("SELECT * FROM unions ORDER BY level DESC, id ASC LIMIT 50")
                        u_rows = cur.fetchall()

                        u_list = []
                        for u in u_rows:
                            cur.execute("SELECT COUNT(*) AS cnt FROM union_members WHERE union_id = %s", (u['id'],))
                            cnt = cur.fetchone()['cnt']
                            u_list.append({
                                "id": u['id'],
                                "name": u['name'],
                                "avatar": u['avatar'],
                                "type": u['join_type'],
                                "tag": u['tag'] or "Y",
                                "level": u['level'],
                                "exp": u['exp'],
                                "gold": u['gold'],
                                "wood": u['wood'],
                                "announcement": u['announcement'] or "",
                                "member": max(1, cnt),
                                "required_level": u['required_level']
                            })
                        resp = {"code": 200, "unions": u_list}

            elif self.path == '/api/union_create':
                acc_id = req.get('account_id')
                name = str(req.get('name', '')).strip()
                ann = str(req.get('announcement') or req.get('desc') or '').strip()
                req_lvl = int(req.get('required_level') or req.get('req_level') or 1)
                j_type = int(req.get('join_type') or req.get('type') or 1)
                avatar = int(req.get('avatar', 1))
                tag = str(req.get('tag', 'Y'))[:4]

                if not acc_id or not name:
                    resp = {"code": 400, "msg": "Thông tin không hợp lệ!"}
                else:
                    with get_db() as conn:
                        with conn.cursor() as cur:
                            cur.execute("SELECT last_union_leave_time FROM accounts WHERE id = %s", (acc_id,))
                            acc_row = cur.fetchone()
                            leave_t = acc_row.get('last_union_leave_time', 0) if acc_row else 0
                            now_t = int(time.time())
                            cd_seconds = 86400
                            if leave_t and (now_t - leave_t) < cd_seconds:
                                rem = cd_seconds - (now_t - leave_t)
                                hours = rem // 3600
                                minutes = (rem % 3600) // 60
                                resp = {"code": 400, "msg": f"Sau khi rời công hội phải chờ 1 ngày mới có thể tạo công hội! (Còn lại {hours} giờ {minutes} phút)"}
                            else:
                                cur.execute("SELECT union_id FROM union_members WHERE account_id = %s", (acc_id,))
                                if cur.fetchone():
                                    resp = {"code": 400, "msg": "Bạn đã ở trong một công hội rồi!"}
                                else:
                                    cur.execute("SELECT id FROM unions WHERE name = %s", (name,))
                                    if cur.fetchone():
                                        resp = {"code": 400, "msg": "Tên công hội đã tồn tại!"}
                                    else:
                                        cur.execute("""
                                            INSERT INTO unions (name, announcement, leader_id, level, exp, gold, wood, avatar, tag, required_level, join_type)
                                            VALUES (%s, %s, %s, 1, 0, 5000, 2000, %s, %s, %s, %s)
                                        """, (name, ann, acc_id, avatar, tag, req_lvl, j_type))
                                        new_u_id = cur.lastrowid
                                        cur.execute("""
                                            INSERT INTO union_members (union_id, account_id, title, total_exp)
                                            VALUES (%s, %s, 3, 0)
                                        """, (new_u_id, acc_id))
                                        conn.commit()
                                        data = format_union_full_data(new_u_id)
                                        resp = {"code": 200, "msg": "Tạo công hội thành công!", **data}

            elif self.path in ('/api/union_join', '/api/union_apply'):
                acc_id = req.get('account_id')
                u_id = int(req.get('union_id', 0))
                with get_db() as conn:
                    with conn.cursor() as cur:
                        cur.execute("SELECT last_union_leave_time FROM accounts WHERE id = %s", (acc_id,))
                        acc_row = cur.fetchone()
                        leave_t = acc_row.get('last_union_leave_time', 0) if acc_row else 0
                        now_t = int(time.time())
                        cd_seconds = 86400
                        if leave_t and (now_t - leave_t) < cd_seconds:
                            rem = cd_seconds - (now_t - leave_t)
                            hours = rem // 3600
                            minutes = (rem % 3600) // 60
                            resp = {"code": 400, "msg": f"Sau khi rời công hội phải chờ 1 ngày mới có thể tham gia công hội khác! (Còn lại {hours} giờ {minutes} phút)"}
                        else:
                            cur.execute("SELECT union_id FROM union_members WHERE account_id = %s", (acc_id,))
                            if cur.fetchone():
                                resp = {"code": 400, "msg": "Bạn đã ở trong một công hội rồi!"}
                            else:
                                cur.execute("SELECT * FROM unions WHERE id = %s", (u_id,))
                                u = cur.fetchone()
                                if not u:
                                    resp = {"code": 404, "msg": "Công hội không tồn tại!"}
                                else:
                                    cur.execute("SELECT COUNT(*) AS cnt FROM union_members WHERE union_id = %s", (u_id,))
                                    cnt = cur.fetchone()['cnt']
                                    max_mem = 20 + 2 * (u['level'] - 1)
                                    if cnt >= max_mem:
                                        resp = {"code": 400, "msg": "Công hội đã đủ thành viên!"}
                                    else:
                                        cur.execute("""
                                            INSERT INTO union_members (union_id, account_id, title, total_exp)
                                            VALUES (%s, %s, 1, 0)
                                        """, (u_id, acc_id))
                                        conn.commit()
                                        data = format_union_full_data(u_id)
                                        resp = {"code": 200, "msg": "Gia nhập công hội thành công!", **data}

            elif self.path == '/api/union_leave':
                acc_id = req.get('account_id')
                with get_db() as conn:
                    with conn.cursor() as cur:
                        cur.execute("SELECT union_id, title FROM union_members WHERE account_id = %s", (acc_id,))
                        row = cur.fetchone()
                        if not row:
                            resp = {"code": 400, "msg": "Bạn không ở trong công hội!"}
                        else:
                            u_id = row['union_id']
                            is_leader = (row['title'] == 3)
                            cur.execute("SELECT COUNT(*) AS cnt FROM union_members WHERE union_id = %s", (u_id,))
                            m_cnt = cur.fetchone()['cnt']
                            if is_leader and m_cnt > 1:
                                cur.execute("""
                                    SELECT account_id FROM union_members 
                                    WHERE union_id = %s AND account_id != %s 
                                    ORDER BY title DESC, total_exp DESC LIMIT 1
                                """, (u_id, acc_id))
                                next_lead = cur.fetchone()
                                if next_lead:
                                    cur.execute("UPDATE union_members SET title = 3 WHERE account_id = %s", (next_lead['account_id'],))
                                    cur.execute("UPDATE unions SET leader_id = %s WHERE id = %s", (next_lead['account_id'], u_id))
                            cur.execute("DELETE FROM union_members WHERE account_id = %s", (acc_id,))
                            if m_cnt <= 1:
                                cur.execute("DELETE FROM unions WHERE id = %s", (u_id,))
                            cur.execute("UPDATE accounts SET last_union_leave_time = %s WHERE id = %s", (int(time.time()), acc_id))
                            conn.commit()
                            resp = {"code": 200, "msg": "Đã rời công hội thành công!"}

            elif self.path == '/api/union_kick':
                acc_id = req.get('account_id')
                target_id = req.get('target_id')
                with get_db() as conn:
                    with conn.cursor() as cur:
                        cur.execute("SELECT union_id, title FROM union_members WHERE account_id = %s", (acc_id,))
                        my_row = cur.fetchone()
                        cur.execute("SELECT union_id, title FROM union_members WHERE account_id = %s", (target_id,))
                        target_row = cur.fetchone()
                        if not my_row or not target_row or my_row['union_id'] != target_row['union_id']:
                            resp = {"code": 400, "msg": "Thành viên không hợp lệ!"}
                        elif my_row['title'] <= target_row['title']:
                            resp = {"code": 403, "msg": "Không đủ quyền hạn!"}
                        else:
                            cur.execute("DELETE FROM union_members WHERE account_id = %s", (target_id,))
                            conn.commit()
                            resp = {"code": 200, "msg": "Đã trục xuất thành viên!"}

            elif self.path == '/api/union_set_job':
                acc_id = req.get('account_id')
                target_id = req.get('target_id')
                job = int(req.get('job', 1))
                with get_db() as conn:
                    with conn.cursor() as cur:
                        cur.execute("SELECT union_id, title FROM union_members WHERE account_id = %s", (acc_id,))
                        my_row = cur.fetchone()
                        cur.execute("SELECT union_id, title FROM union_members WHERE account_id = %s", (target_id,))
                        target_row = cur.fetchone()
                        if not my_row or not target_row or my_row['union_id'] != target_row['union_id']:
                            resp = {"code": 400, "msg": "Thành viên không hợp lệ!"}
                        elif my_row['title'] != 3 and job == 3:
                            resp = {"code": 403, "msg": "Chỉ bang chủ mới được chuyển quyền bang chủ!"}
                        elif my_row['title'] <= target_row['title'] and my_row['title'] != 3:
                            resp = {"code": 403, "msg": "Không đủ quyền hạn!"}
                        else:
                            if job == 3:
                                cur.execute("UPDATE union_members SET title = 2 WHERE account_id = %s", (acc_id,))
                                cur.execute("UPDATE union_members SET title = 3 WHERE account_id = %s", (target_id,))
                                cur.execute("UPDATE unions SET leader_id = %s WHERE id = %s", (target_id, my_row['union_id']))
                            else:
                                cur.execute("UPDATE union_members SET title = %s WHERE account_id = %s", (job, target_id))
                            conn.commit()
                            resp = {"code": 200, "msg": "Cập nhật chức vụ thành công!"}

            elif self.path == '/api/union_edit':
                acc_id = req.get('account_id')
                name = str(req.get('name', '')).strip()
                ann = str(req.get('announcement') or req.get('desc') or '').strip()
                req_lvl = int(req.get('required_level') or req.get('req_level') or 1)
                j_type = int(req.get('join_type') or req.get('type') or 1)
                avatar = int(req.get('avatar', 1))
                tag = str(req.get('tag', 'Y'))[:4]
                with get_db() as conn:
                    with conn.cursor() as cur:
                        cur.execute("SELECT union_id, title FROM union_members WHERE account_id = %s", (acc_id,))
                        row = cur.fetchone()
                        if not row or row['title'] < 2:
                            resp = {"code": 403, "msg": "Không đủ quyền hạn để sửa thông tin bang!"}
                        else:
                            cur.execute("""
                                UPDATE unions SET name = %s, announcement = %s, required_level = %s, join_type = %s, avatar = %s, tag = %s
                                WHERE id = %s
                            """, (name, ann, req_lvl, j_type, avatar, tag, row['union_id']))
                            conn.commit()
                            resp = {"code": 200, "msg": "Sửa thông tin công hội thành công!"}

            elif self.path == '/api/union_contribute':
                acc_id = req.get('account_id')
                res_type = int(req.get('res_type') or req.get('type') or 1)
                with get_db() as conn:
                    with conn.cursor() as cur:
                        cur.execute("""
                            SELECT union_id, daily_exp, weekly_exp, total_exp, 
                                   donate_free_count, donate_gold_count, donate_gem_count, last_donate_date 
                            FROM union_members 
                            WHERE account_id = %s
                        """, (acc_id,))
                        mem = cur.fetchone()
                        if not mem:
                            resp = {"code": 400, "msg": "Chưa vào công hội!"}
                        else:
                            u_id = mem['union_id']
                            cur.execute("SELECT gold, gem FROM accounts WHERE id = %s", (acc_id,))
                            acc = cur.fetchone()

                            today = datetime.date.today()
                            is_today = (mem.get('last_donate_date') == today)
                            free_cnt = (mem.get('donate_free_count') or 0) if is_today else 0
                            gold_cnt = (mem.get('donate_gold_count') or 0) if is_today else 0
                            gem_cnt = (mem.get('donate_gem_count') or 0) if is_today else 0

                            err_msg = None
                            if res_type == 1:
                                # Mốc 1: FREE -> 10 Ma Tinh, 10 EXP (1 lần trong ngày)
                                if free_cnt >= 1:
                                    err_msg = "Hôm nay bạn đã nhận mốc đóng góp miễn phí rồi!"
                                else:
                                    cost_gold, cost_gem, add_exp, add_yubi = 0, 0, 10, 10
                                    new_free_cnt = free_cnt + 1
                                    new_gold_cnt = gold_cnt
                                    new_gem_cnt = gem_cnt
                            elif res_type == 2:
                                # Mốc 2: 600 GOLD -> 100 Ma Tinh, 100 EXP (Duy nhất 1 lần trong ngày)
                                if gold_cnt >= 1:
                                    err_msg = "Mốc đóng góp 600 Vàng chỉ có thể thực hiện duy nhất 1 lần trong ngày!"
                                elif acc['gold'] < 600:
                                    err_msg = "Không đủ Vàng để đóng góp (cần 600 Vàng)!"
                                else:
                                    cost_gold, cost_gem, add_exp, add_yubi = 600, 0, 100, 100
                                    new_free_cnt = free_cnt
                                    new_gold_cnt = gold_cnt + 1
                                    new_gem_cnt = gem_cnt
                            else:
                                # Mốc 3: GEM -> 60 GEM (+15 GEM mỗi lần sau) -> 100 Ma Tinh, 100 EXP (Vô hạn)
                                cost_gem = 60 + gem_cnt * 15
                                if acc['gem'] < cost_gem:
                                    err_msg = f"Không đủ Gem để đóng góp (cần {cost_gem} Gem)!"
                                else:
                                    cost_gold, cost_gem, add_exp, add_yubi = 0, cost_gem, 100, 100
                                    new_free_cnt = free_cnt
                                    new_gold_cnt = gold_cnt
                                    new_gem_cnt = gem_cnt + 1

                            if err_msg:
                                resp = {"code": 400, "msg": err_msg}
                            else:
                                cur.execute("UPDATE accounts SET gold = gold - %s, gem = gem - %s WHERE id = %s", (cost_gold, cost_gem, acc_id))
                                cur.execute("""
                                    UPDATE union_members 
                                    SET daily_exp = (CASE WHEN last_donate_date = %s THEN daily_exp ELSE 0 END) + %s,
                                        weekly_exp = weekly_exp + %s,
                                        total_exp = total_exp + %s,
                                        donate_free_count = %s,
                                        donate_gold_count = %s,
                                        donate_gem_count = %s,
                                        last_donate_date = %s
                                    WHERE account_id = %s
                                """, (today, add_exp, add_exp, add_exp, new_free_cnt, new_gold_cnt, new_gem_cnt, today, acc_id))
                                cur.execute("""
                                    INSERT INTO user_props (account_id, prop_id, count)
                                    VALUES (%s, 7024, %s)
                                    ON DUPLICATE KEY UPDATE count = count + %s
                                """, (acc_id, add_yubi, add_yubi))
                                cur.execute("SELECT level, exp FROM unions WHERE id = %s", (u_id,))
                                u = cur.fetchone()
                                new_exp = u['exp'] + add_exp
                                cur_lvl = u['level']
                                level_table = [0, 0, 26400, 52800, 105600, 211200, 422400]
                                new_lvl = cur_lvl
                                while new_lvl < 6 and new_exp >= level_table[min(new_lvl + 1, len(level_table)-1)]:
                                    new_lvl += 1
                                cur.execute("UPDATE unions SET exp = %s, level = %s WHERE id = %s", (new_exp, new_lvl, u_id))
                                cur.execute("SELECT count FROM user_props WHERE account_id = %s AND prop_id = 7024", (acc_id,))
                                up = cur.fetchone()
                                total_yubi = up['count'] if up else 0
                                conn.commit()
                                resp = {
                                    "code": 200, 
                                    "msg": "Cống hiến thành công!", 
                                    "add_exp": add_exp, 
                                    "add_yubi": add_yubi,
                                    "yubi": total_yubi,
                                    "gold": acc['gold'] - cost_gold,
                                    "gem": acc['gem'] - cost_gem,
                                    "union_level": new_lvl,
                                    "union_exp": new_exp,
                                    "daily_donate_free": new_free_cnt,
                                    "daily_donate_gold": new_gold_cnt,
                                    "daily_donate_gem": new_gem_cnt,
                                    "next_gem_cost": 60 + new_gem_cnt * 15
                                }
            else:
                if proxy_to_shop_server(self, self.path, body):
                    return
                resp = {"code": 404, "msg": "Endpoint not found"}

            out = json.dumps(resp, ensure_ascii=False).encode('utf-8')
            self.send_response(200)
            self.send_header('Content-Type', 'application/json; charset=utf-8')
            self.send_header('Content-Length', str(len(out)))
            self.end_headers()
            self.wfile.write(out)
        else:
            self.send_error(404, "Not Found")

class ThreadingHTTPServer(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True

PVP_ROOMS = {}
CUSTOM_PVP_ROOMS = {}
ROOM_LOCK = threading.Lock()

def _find_custom_room(room_id=None, match_id=None):
    raw_code = str(room_id or '').strip()
    if raw_code:
        room = CUSTOM_PVP_ROOMS.get(raw_code)
        if not room and raw_code.isdigit():
            room = CUSTOM_PVP_ROOMS.get(int(raw_code))
        if not room:
            for k, v in list(CUSTOM_PVP_ROOMS.items()):
                if str(k).strip() == raw_code:
                    room = v
                    break
        if room:
            return room
    mid = str(match_id or '').strip()
    if mid:
        for _, r in list(CUSTOM_PVP_ROOMS.items()):
            if str(r.get('match_id') or '') == mid or str(r.get('last_finished_match_id') or '') == mid:
                return r
    return None

def _same_acc_id(a, b):
    if a is None or b is None:
        return False
    return str(a).strip() == str(b).strip()

def _sync_room_member_field(room, target_id, updater):
    seen = set()
    for slot_key in ('creator', 'playerO', 'playerA', 'playerB'):
        u = room.get(slot_key)
        if isinstance(u, dict) and _same_acc_id(u.get('id'), target_id):
            obj_id = id(u)
            if obj_id not in seen:
                seen.add(obj_id)
                updater(u)

def _finish_room_battle_state(room, match_id=None, acc_id=None, result=None, is_watcher=False):
    if not room:
        return None
    mid = str(match_id or '').strip()
    cur_mid = str(room.get('match_id') or '').strip()
    finished = room.setdefault('finished_matches', [])
    if mid and mid in finished:
        return room
    if cur_mid and mid and mid != cur_mid:
        # Match already superseded or stale; do not reset a newer live match
        return room
    if not cur_mid and room.get('status') != 'battle':
        return room

    target_mid = cur_mid or mid
    if target_mid:
        finished.append(target_mid)
        if len(finished) > 20:
            del finished[:-20]
        room['last_finished_match_id'] = target_mid

    if not is_watcher and result is not None:
        try:
            res_int = int(result)
        except Exception:
            res_int = 0
        pA = room.get('playerA')
        pB = room.get('playerB')
        pA_id = pA.get('id') if isinstance(pA, dict) else None
        pB_id = pB.get('id') if isinstance(pB, dict) else None
        winner_id = None
        if res_int == 1 and (_same_acc_id(acc_id, pA_id) or _same_acc_id(acc_id, pB_id)):
            winner_id = acc_id
        elif res_int == 2:
            if _same_acc_id(acc_id, pA_id) and pB_id is not None:
                winner_id = pB_id
            elif _same_acc_id(acc_id, pB_id) and pA_id is not None:
                winner_id = pA_id
        if winner_id is not None:
            _sync_room_member_field(room, winner_id, lambda u: u.__setitem__('win', int(u.get('win', 0) or 0) + 1))

    room['status'] = 'waiting'
    room['match_id'] = None
    room['seed'] = None
    room['first_player_id'] = None
    room['first_slot'] = None
    room['last_activity'] = time.time()
    return room
LEADERBOARD_CACHE = {"data": None, "time": 0}
PVP_HTTP_WAITING = {}
PVP_HTTP_MATCHED = {}
PVP_HTTP_CANCELLED = set()
PVP_QUEUE = []
ACTIVE_MATCHES = {}
WS_CLIENT_META = {}
PVP_LOCK = threading.Lock()
WS_CONNECTED_CLIENTS = set()
CHAT_MESSAGES = []

_CHAT_DB_ENSURED = False
_CHAT_HISTORY_CACHE = {"data": None, "time": 0}
_REPLAY_DB_ENSURED = False

def _is_valid_pvp_replay_type(btype):
    try:
        bt = int(btype)
    except Exception:
        return False
    return (200 <= bt < 300) or bt in (1, 16, 17, 20, 22, 23, 24, 25)

def _replay_filter_clause(btype):
    try:
        bt = int(btype) if btype is not None else 0
    except Exception:
        bt = 0
    if bt in (1, 201, 202, 203):
        return "battle_type IN (1, 201, 202, 203)"
    if bt in (16, 211, 212):
        return "battle_type IN (16, 211, 212)"
    if bt in (17, 213, 214):
        return "battle_type IN (17, 213, 214)"
    if bt in (25, 215):
        return "battle_type IN (25, 215)"
    if bt in (20, 221, 241):
        return "battle_type IN (20, 221, 241)"
    if bt in (23, 244):
        return "battle_type IN (23, 244)"
    if bt in (24, 245):
        return "battle_type IN (24, 245)"
    if bt in (22, 243):
        return "battle_type IN (22, 243)"
    return "((battle_type BETWEEN 200 AND 299) OR battle_type IN (1, 16, 17, 20, 22, 23, 24, 25))"

def _crown_from_account(acc_row):
    if not isinstance(acc_row, dict):
        return None
    gc = int(acc_row.get('gold_cup') or 0)
    sc = int(acc_row.get('silver_cup') or 0)
    bc = int(acc_row.get('bronze_cup') or 0)
    if gc > 0:
        return {"info_id": 7204, "num": gc}
    if sc > 0:
        return {"info_id": 7205, "num": sc}
    if bc > 0:
        return {"info_id": 7206, "num": bc}
    return None

def _fetch_accounts_lookup(cur, acc_ids=(), names=()):
    by_id, by_name = {}, {}
    clean_ids = [int(x) for x in set(acc_ids) if x is not None and str(x).isdigit() and int(x) > 0]
    clean_names = [str(x).strip() for x in set(names) if x and str(x).strip()]
    cols = "id, username, character_name, level, avatar, trophy, gold_cup, silver_cup, bronze_cup"
    if clean_ids:
        fmt = ','.join(['%s'] * len(clean_ids))
        cur.execute(f"SELECT {cols} FROM accounts WHERE id IN ({fmt})", clean_ids)
        for row in cur.fetchall():
            by_id[int(row['id'])] = row
            if row.get('character_name'):
                by_name[row['character_name']] = row
            if row.get('username'):
                by_name[row['username']] = row
    if clean_names:
        fmt = ','.join(['%s'] * len(clean_names))
        cur.execute(f"SELECT {cols} FROM accounts WHERE character_name IN ({fmt}) OR username IN ({fmt})", clean_names + clean_names)
        for row in cur.fetchall():
            by_id[int(row['id'])] = row
            if row.get('character_name'):
                by_name[row['character_name']] = row
            if row.get('username'):
                by_name[row['username']] = row
    return by_id, by_name

def ensure_replay_reactions_db(cur=None):
    global _REPLAY_DB_ENSURED
    if _REPLAY_DB_ENSURED:
        return
    ddl = """
        CREATE TABLE IF NOT EXISTS `match_replay_reactions` (
            `replay_id` VARCHAR(64) NOT NULL,
            `account_id` INT NOT NULL,
            `reaction_type` TINYINT NOT NULL DEFAULT 1 COMMENT '1=like, 2=watch',
            `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`replay_id`, `account_id`, `reaction_type`),
            KEY `rep_react_idx` (`replay_id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    """
    try:
        if cur is not None:
            cur.execute(ddl)
            _REPLAY_DB_ENSURED = True
        else:
            with get_db() as conn:
                with conn.cursor() as c:
                    c.execute(ddl)
            _REPLAY_DB_ENSURED = True
    except Exception as e:
        print(f"[REPLAY REACTIONS DDL ERR] {e}")

def _get_replay_reactions_map(cur, replay_ids):
    ensure_replay_reactions_db(cur)
    res = {}
    clean_ids = [str(r) for r in set(replay_ids) if r]
    if not clean_ids:
        return res
    fmt = ','.join(['%s'] * len(clean_ids))
    cur.execute(f"SELECT replay_id, account_id, reaction_type FROM match_replay_reactions WHERE replay_id IN ({fmt})", clean_ids)
    for row in cur.fetchall():
        rid = str(row['replay_id'])
        entry = res.setdefault(rid, {"likes": [], "watches": []})
        uid = str(row['account_id'])
        if int(row['reaction_type']) == 1:
            if uid not in entry["likes"]:
                entry["likes"].append(uid)
        elif int(row['reaction_type']) == 2:
            if uid not in entry["watches"]:
                entry["watches"].append(uid)
    return res

def ensure_chat_db():
    global _CHAT_DB_ENSURED
    if _CHAT_DB_ENSURED:
        return
    try:
        with get_db() as conn:
            with conn.cursor() as cur:
                cur.execute("""
                    CREATE TABLE IF NOT EXISTS chat_messages (
                        id BIGINT AUTO_INCREMENT PRIMARY KEY,
                        client_msg_id VARCHAR(64) DEFAULT NULL,
                        account_id INT NOT NULL,
                        sender_name VARCHAR(64) NOT NULL,
                        level INT DEFAULT 1,
                        avatar INT DEFAULT 201,
                        msg_type INT DEFAULT 1,
                        card_id INT DEFAULT 0,
                        union_id INT DEFAULT 0,
                        content TEXT NOT NULL,
                        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                        timestamp_ms BIGINT NOT NULL,
                        gold_cup INT NOT NULL DEFAULT 0,
                        silver_cup INT NOT NULL DEFAULT 0,
                        bronze_cup INT NOT NULL DEFAULT 0,
                        trophy INT NOT NULL DEFAULT 800,
                        INDEX idx_created (created_at),
                        INDEX idx_client_msg (client_msg_id),
                        INDEX idx_account (account_id),
                        INDEX idx_union (union_id)
                    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
                """)
        _CHAT_DB_ENSURED = True
    except Exception as e:
        print("[CHAT DB] ensure_chat_db error:", e)

def db_save_chat_message(msg_obj):
    global _CHAT_HISTORY_CACHE
    ensure_chat_db()
    _CHAT_HISTORY_CACHE["time"] = 0  # Invalidate chat cache on new message
    try:
        with get_db() as conn:
            with conn.cursor() as cur:
                u_id = int(msg_obj.get('union_id', 0) or 0)
                if u_id == 0 and msg_obj.get('account_id', 0) > 0:
                    try:
                        cur.execute("SELECT union_id FROM union_members WHERE account_id = %s", (msg_obj['account_id'],))
                        um = cur.fetchone()
                        if um: u_id = um['union_id']
                    except: pass
                msg_obj['union_id'] = u_id

                cur.execute("""
                    INSERT INTO chat_messages 
                    (client_msg_id, account_id, sender_name, level, avatar, msg_type, card_id, union_id, content, created_at, timestamp_ms, gold_cup, silver_cup, bronze_cup, trophy)
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, NOW(), %s, %s, %s, %s, %s)
                """, (
                    msg_obj.get('client_msg_id'),
                    msg_obj.get('account_id', 1),
                    msg_obj.get('name', 'Duelist'),
                    msg_obj.get('level', 1),
                    msg_obj.get('avatar', 201),
                    msg_obj.get('type', 1),
                    msg_obj.get('card_id', 0),
                    u_id,
                    msg_obj.get('content', ''),
                    msg_obj.get('timestamp', int(time.time() * 1000)),
                    msg_obj.get('gold_cup', 0),
                    msg_obj.get('silver_cup', 0),
                    msg_obj.get('bronze_cup', 0),
                    msg_obj.get('trophy', 800)
                ))
                inserted_id = cur.lastrowid
                msg_obj['id'] = inserted_id
                return inserted_id
    except Exception as e:
        print("[CHAT DB] save message error:", e)
        return msg_obj.get('id', int(time.time() * 1000))

def db_get_today_chat_history():
    global _CHAT_HISTORY_CACHE
    now = time.time()
    if isinstance(_CHAT_HISTORY_CACHE, dict) and _CHAT_HISTORY_CACHE.get("data") is not None and (now - _CHAT_HISTORY_CACHE.get("time", 0) < 2.5):
        return _CHAT_HISTORY_CACHE["data"]
    ensure_chat_db()
    try:
        with get_db() as conn:
            with conn.cursor() as cur:
                cur.execute("""
                    SELECT * FROM (
                        (
                            SELECT id, client_msg_id, account_id, sender_name AS name, level, avatar,
                                   msg_type AS type, card_id, union_id, content, content AS msg, timestamp_ms AS timestamp, created_at,
                                   gold_cup, silver_cup, bronze_cup, trophy
                            FROM chat_messages
                            WHERE msg_type = 1
                            ORDER BY id DESC
                            LIMIT 50
                        )
                        UNION ALL
                        (
                            SELECT id, client_msg_id, account_id, sender_name AS name, level, avatar,
                                   msg_type AS type, card_id, union_id, content, content AS msg, timestamp_ms AS timestamp, created_at,
                                   gold_cup, silver_cup, bronze_cup, trophy
                            FROM chat_messages
                            WHERE msg_type = 3
                            ORDER BY id DESC
                            LIMIT 30
                        )
                        UNION ALL
                        (
                            SELECT id, client_msg_id, account_id, sender_name AS name, level, avatar,
                                   msg_type AS type, card_id, union_id, content, content AS msg, timestamp_ms AS timestamp, created_at,
                                   gold_cup, silver_cup, bronze_cup, trophy
                            FROM chat_messages
                            WHERE msg_type = 2
                              AND (content LIKE '%KẾT TOÁN%' OR content LIKE '%trao thưởng%' OR content LIKE '%phần thưởng%' OR content LIKE '%cấp phần%' OR content LIKE '%HÒM THƯ%' OR content LIKE '%Tri ân%')
                              AND content NOT LIKE '%cấp GR%'
                              AND content NOT LIKE '%khai mở được%'
                              AND content NOT LIKE '%rút được lá bài%'
                              AND content NOT LIKE '%bảo vật di tích cổ%'
                            ORDER BY id DESC
                            LIMIT 50
                        )
                        UNION ALL
                        (
                            SELECT id, client_msg_id, account_id, sender_name AS name, level, avatar,
                                   msg_type AS type, card_id, union_id, content, content AS msg, timestamp_ms AS timestamp, created_at,
                                   gold_cup, silver_cup, bronze_cup, trophy
                            FROM chat_messages
                            WHERE msg_type = 4
                            ORDER BY id DESC
                            LIMIT 30
                        )
                    ) combined
                    ORDER BY id ASC
                """)
                rows = cur.fetchall()
                messages = []
                for r in rows:
                    m = {
                        "id": r['id'],
                        "client_msg_id": r['client_msg_id'] or '',
                        "timestamp": r['timestamp'],
                        "account_id": r['account_id'],
                        "name": r['name'],
                        "level": r['level'],
                        "avatar": r['avatar'],
                        "content": r['content'],
                        "msg": r['msg'],
                        "type": r['type'],
                        "card_id": r['card_id'],
                        "union_id": r.get('union_id', 0) or 0,
                        "gold_cup": r.get('gold_cup', 0),
                        "silver_cup": r.get('silver_cup', 0),
                        "bronze_cup": r.get('bronze_cup', 0),
                        "trophy": r.get('trophy', 800)
                    }
                    if r['card_id'] > 0:
                        m['items'] = [{'info_id': r['card_id'], '_infoId': r['card_id'], 'num': 1, '_num': 1}]
                    if r['type'] == 3 and r['content'] and (str(r['content']).startswith('{') or '"replay_id"' in str(r['content'])):
                        try:
                            bdata = json.loads(r['content'])
                            m['battle_data'] = bdata
                        except Exception:
                            pass
                    messages.append(m)
                share_rep_ids = [m['battle_data'].get('replay_id') for m in messages if m.get('type') == 3 and isinstance(m.get('battle_data'), dict) and m['battle_data'].get('replay_id')]
                if share_rep_ids:
                    reacts_map = _get_replay_reactions_map(cur, share_rep_ids)
                    for m in messages:
                        if m.get('type') == 3 and isinstance(m.get('battle_data'), dict):
                            rid = str(m['battle_data'].get('replay_id') or '')
                            if rid in reacts_map:
                                m['battle_data']['likes'] = reacts_map[rid]['likes']
                                m['battle_data']['watches'] = reacts_map[rid]['watches']
                _CHAT_HISTORY_CACHE = {"data": messages, "time": now}
                return messages
    except Exception as e:
        print("[CHAT DB] get history error:", e)
        return []

def save_chat_history():
    pass

def load_chat_history():
    global CHAT_MESSAGES
    CHAT_MESSAGES = db_get_today_chat_history()
    print(f"[CHAT DB] Loaded {len(CHAT_MESSAGES)} messages for today from MySQL.")


def make_pvp_frame(payload_dict):
    body = json.dumps(payload_dict, ensure_ascii=False).encode('utf-8')
    return struct.pack(">I", len(body)) + body

def broadcast_ws_sync(payload_dict):
    global WS_LOOP
    frame = make_pvp_frame(payload_dict)
    dead = set()
    for ws in list(WS_CONNECTED_CLIENTS):
        try:
            if WS_LOOP and WS_LOOP.is_running():
                asyncio.run_coroutine_threadsafe(ws.send(frame), WS_LOOP)
        except Exception:
            dead.add(ws)
    for ws in dead:
        WS_CONNECTED_CLIENTS.discard(ws)

def decode_pvp_payload(msg):
    if isinstance(msg, str):
        try:
            return json.loads(msg)
        except:
            return None
    if isinstance(msg, (bytes, bytearray)):
        if len(msg) >= 4:
            length = struct.unpack(">I", msg[:4])[0]
            if len(msg) >= 4 + length:
                try:
                    return json.loads(msg[4:4+length].decode('utf-8', errors='ignore'))
                except:
                    pass
        try:
            return json.loads(msg.decode('utf-8', errors='ignore'))
        except:
            return None
    return None

async def ws_handler(websocket):
    client_ip = websocket.remote_address
    print(f"[WS] Client connected: {client_ip}")
    WS_CONNECTED_CLIENTS.add(websocket)
    challenge_frame = bytes.fromhex("0000002b08641000a206240102030452934c32eca7ed0296d67b750000881bfbdd333800ebab8cdbec54dd000076e1")
    try:
        await websocket.send(challenge_frame)
        async for raw_msg in websocket:
            pkt = decode_pvp_payload(raw_msg)
            if not pkt or not isinstance(pkt, dict):
                continue
            
            t = pkt.get("t")
            if t == "chat":
                match_id = pkt.get("match_id") or WS_CLIENT_META.get(websocket, {}).get("match_id")
                if match_id:
                    if match_id in ACTIVE_MATCHES:
                        match = ACTIVE_MATCHES[match_id]
                        if match.get("p1") == websocket:
                            peer_ws = match.get("p2")
                        elif match.get("p2") == websocket:
                            peer_ws = match.get("p1")
                        else:
                            peer_ws = None
                        if peer_ws:
                            try:
                                chat_msg = str(pkt.get("msg", ""))
                                await peer_ws.send(make_pvp_frame({
                                    "t": "chat",
                                    "match_id": match_id,
                                    "msg": chat_msg
                                }))
                                safe_preview = chat_msg.encode('ascii', errors='replace').decode('ascii')
                                print(f"[PVP CHAT] Match {match_id}: relayed quick chat: {safe_preview}")
                            except Exception as e:
                                print(f"[PVP CHAT ERR] Relay failed: {type(e).__name__}")
                else:
                    msg_data = pkt.get("msg")
                    if isinstance(msg_data, dict):
                        try:
                            send_chat_broadcast_to_server(msg_data)
                            print(f"[WS LOBBY CHAT -> CHAT SERVER] {msg_data.get('name')}: {msg_data.get('content')}")
                        except Exception as e:
                            print(f"[WS LOBBY CHAT ERR] {e}")
            elif t == "bind_match":
                match_id = str(pkt.get("match_id", ""))
                user_id = str(pkt.get("user_id", ""))
                is_watcher = bool(pkt.get("is_watcher"))
                is_attacker = bool(pkt.get("first") or pkt.get("is_attacker"))
                reconnected = False
                if match_id:
                    if match_id not in ACTIVE_MATCHES:
                        slot = None if is_watcher else ("p1" if is_attacker else "p2")
                        ACTIVE_MATCHES[match_id] = {
                            "p1": websocket if slot == "p1" else None,
                            "p2": websocket if slot == "p2" else None,
                            "p1_user": user_id if slot == "p1" else None,
                            "p2_user": user_id if slot == "p2" else None,
                            "p1_bound": (slot == "p1"),
                            "p2_bound": (slot == "p2"),
                            "p1_dropped_notified": False,
                            "p2_dropped_notified": False,
                            "p1_reconnect_token": 0, "p2_reconnect_token": 0,
                            "turn_bonus": 0, "pending_actions": [],
                            "pending_actions_by_slot": {},
                            "watchers": {websocket} if is_watcher else set(),
                            "action_history": [],
                            "action_seq": 0,
                            "last_action_time": time.time(),
                            "created_at": time.time(),
                            "ready_at": None
                        }
                        WS_CLIENT_META[websocket] = {"match_id": match_id, "user_id": user_id, "is_attacker": is_attacker, "is_watcher": is_watcher}
                        if is_watcher:
                            print(f"[PVP WS] Match {match_id}: watcher bound (user {user_id})")
                        else:
                            print(f"[PVP WS] Match {match_id}: {slot} bound (user {user_id}, is_attacker={is_attacker})")
                    else:
                        match = ACTIVE_MATCHES[match_id]
                        p1_uid = str(match.get("p1_user") or "")
                        p2_uid = str(match.get("p2_user") or "")
                        slot = None
                        if is_watcher:
                            slot = None
                        elif user_id != "" and (p1_uid != "" or p2_uid != ""):
                            if p1_uid == user_id:
                                slot = "p1"
                            elif p2_uid == user_id:
                                slot = "p2"
                            elif p1_uid != "" and p2_uid != "":
                                # Both player slots belong to other user_ids; do not kick an active player
                                is_watcher = True
                                slot = None
                        if not is_watcher and slot is None:
                            if is_attacker:
                                slot = "p1"
                            elif pkt.get("is_attacker") is False or pkt.get("first") is False:
                                slot = "p2"
                            elif match.get("p1") is None:
                                slot = "p1"
                            elif match.get("p2") is None:
                                slot = "p2"
                            else:
                                is_watcher = True

                        WS_CLIENT_META[websocket] = {"match_id": match_id, "user_id": user_id, "is_attacker": is_attacker, "is_watcher": is_watcher}

                        if is_watcher:
                            watchers = match.setdefault("watchers", set())
                            watchers.add(websocket)
                            print(f"[PVP WS] Match {match_id}: watcher bound (user {user_id}, total watchers={len(watchers)})")
                            for hist_pkt in list(match.get("action_history") or []):
                                try:
                                    await websocket.send(make_pvp_frame(hist_pkt))
                                except Exception as e:
                                    print(f"[PVP WATCHER HIST ERR] {e}")
                        else:
                            old_ws = match.get(slot)
                            already_bound = bool(match.get(f"{slot}_bound"))
                            was_dropped_notified = bool(match.get(f"{slot}_dropped_notified"))
                            match[f"{slot}_bound"] = True
                            match[f"{slot}_dropped_notified"] = False
                            if old_ws != websocket or was_dropped_notified:
                                reconnected = bool(already_bound and was_dropped_notified)
                                match[slot] = websocket
                                if match.get("turn_ws") == old_ws:
                                    match["turn_ws"] = websocket
                                if user_id:
                                    match[f"{slot}_user"] = user_id
                                token_key = f"{slot}_reconnect_token"
                                match[token_key] = match.get(token_key, 0) + 1
                                print(f"[PVP WS] Match {match_id}: {slot} {'reconnected' if reconnected else 'connected'} (user {user_id}, token={match[token_key]})")

                                peer_ws = match.get("p2" if slot == "p1" else "p1")
                                if peer_ws and reconnected:
                                    try:
                                        asyncio.create_task(peer_ws.send(make_pvp_frame({
                                            "t": "peer_resumed",
                                            "match_id": match_id,
                                            "slot": slot,
                                            "msg": "Đối thủ đã kết nối lại trận đấu!"
                                        })))
                                    except Exception:
                                        pass
                            else:
                                print(f"[PVP WS] Match {match_id}: {slot} confirmed (user {user_id})")

                            p1 = match.get("p1")
                            p2 = match.get("p2")
                            if p1 and p2 and match.get("p1_bound") and match.get("p2_bound") and not match.get("ready_sent"):
                                match["ready_sent"] = True
                                match["ready_at"] = time.time()
                                ready_msg = make_pvp_frame({"t": "peer_ready"})
                                try: asyncio.create_task(p1.send(ready_msg))
                                except: pass
                                try: asyncio.create_task(p2.send(ready_msg))
                                except: pass

                            # Flush pending actions for this connected player's slot in strict order
                            pending_by_slot = match.get("pending_actions_by_slot")
                            if isinstance(pending_by_slot, dict):
                                pending = pending_by_slot.pop(slot, [])
                            else:
                                pending = match.pop("pending_actions", []) if match.get("pending_actions") else []
                            if pending:
                                for act in list(pending):
                                    try:
                                        await websocket.send(make_pvp_frame(act))
                                    except Exception as e:
                                        print(f"[PVP FLUSH ERR] {e}")

                    await websocket.send(make_pvp_frame({"t": "bind_ok", "match_id": match_id, "reconnected": reconnected, "slot": slot or "watcher"}))

            elif t == "create":
                code = str(pkt.get("code") or random.randint(1000, 9999))
                PVP_ROOMS[code] = {
                    "host": websocket,
                    "host_deck": pkt.get("deck"),
                    "host_info": pkt.get("info"),
                    "hp": pkt.get("hp", 8000)
                }
                WS_CLIENT_META[websocket] = {"room_code": code}
                print(f"[PVP] Room created: {code} by {pkt.get('info', {}).get('name', 'Host')}")
                await websocket.send(make_pvp_frame({"t": "room_created", "code": code}))

            elif t == "join":
                code = str(pkt.get("code", ""))
                room = PVP_ROOMS.get(code)
                if room and room["host"] != websocket:
                    match_id = f"m_{int(time.time()*1000)}"
                    seed = random.randint(1, 65535)
                    host_ws = room["host"]
                    guest_ws = websocket
                    
                    host_user = str(WS_CLIENT_META.get(host_ws, {}).get("user_id") or "")
                    guest_user = str(pkt.get("info", {}).get("id") or pkt.get("user_id") or "")
                    ACTIVE_MATCHES[match_id] = {
                        "p1": host_ws, "p2": guest_ws,
                        "p1_user": host_user, "p2_user": guest_user,
                        "p1_reconnect_token": 0, "p2_reconnect_token": 0,
                        "turn_ws": host_ws,
                        "last_action_time": time.time()
                    }
                    WS_CLIENT_META[host_ws] = {"match_id": match_id, "user_id": host_user}
                    WS_CLIENT_META[guest_ws] = {"match_id": match_id, "user_id": guest_user}
                    
                    host_deck = room["host_deck"]
                    guest_deck = pkt.get("deck")
                    host_first = random.choice([True, False])
                    
                    await host_ws.send(make_pvp_frame({
                        "t": "matched",
                        "match_id": match_id,
                        "seed": seed,
                        "first": host_first,
                        "peer_deck": guest_deck,
                        "peer": pkt.get("info")
                    }))
                    await guest_ws.send(make_pvp_frame({
                        "t": "matched",
                        "match_id": match_id,
                        "seed": seed,
                        "first": not host_first,
                        "peer_deck": host_deck,
                        "peer": room["host_info"]
                    }))
                    del PVP_ROOMS[code]
                    print(f"[PVP] Room {code} matched! Match ID {match_id}")
                else:
                    await websocket.send(make_pvp_frame({"t": "error", "msg": "Phòng không tồn tại hoặc đã đầy!"}))

            elif t == "match":
                matched = False
                info = pkt.get("info") or {}
                my_trophy = int(info.get("trophy", 800))
                my_find_strong = bool(info.get("find_strong", False))
                valid_candidates = []
                for idx, item in enumerate(PVP_QUEUE):
                    other_ws, other_deck, other_info = item
                    if other_ws != websocket:
                        other_trophy = int((other_info or {}).get("trophy", 800))
                        other_find_strong = bool((other_info or {}).get("find_strong", False))
                        diff = abs(my_trophy - other_trophy)
                        # KHONG GHEP DAU NEU LECH TREN 1000 RANKPOINT (TRU KHI NGUOI CO RANK THAP HON BAT 'TIM DOI THU MANH')
                        if diff > 1000:
                            can_match = (other_trophy > my_trophy and my_find_strong) or (my_trophy > other_trophy and other_find_strong)
                            if not can_match:
                                continue
                        # ƯU TIÊN CÁC TÀI KHOẢN TỪ 1000 TRỞ XUỐNG BẮT CẶP VỚI NHAU
                        if my_trophy <= 1000:
                            tier = 0 if other_trophy <= 1000 else 1
                        else:
                            tier = 0 if other_trophy > 1000 else 1
                        valid_candidates.append((tier, diff, item))

                if valid_candidates:
                    valid_candidates.sort(key=lambda x: (x[0], x[1]))
                    best_tier, best_diff, best_item = valid_candidates[0]
                    PVP_QUEUE.remove(best_item)
                    other_ws, other_deck, other_info = best_item
                    try:
                        match_id = f"m_{int(time.time()*1000)}"
                        seed = random.randint(1, 65535)
                        first = random.choice([True, False])
                        p1_user = str(WS_CLIENT_META.get(websocket, {}).get("user_id") or (pkt.get("info") or {}).get("id") or "")
                        p2_user = str(WS_CLIENT_META.get(other_ws, {}).get("user_id") or (other_info or {}).get("id") or "")
                        turn_ws = websocket if first else other_ws
                        ACTIVE_MATCHES[match_id] = {
                            "p1": websocket, "p2": other_ws,
                            "p1_user": p1_user, "p2_user": p2_user,
                            "p1_reconnect_token": 0, "p2_reconnect_token": 0,
                            "turn_ws": turn_ws,
                            "last_action_time": time.time()
                        }
                        WS_CLIENT_META[websocket] = {"match_id": match_id, "user_id": p1_user}
                        WS_CLIENT_META[other_ws] = {"match_id": match_id, "user_id": p2_user}
                        
                        await websocket.send(make_pvp_frame({
                            "t": "matched",
                            "match_id": match_id,
                            "seed": seed,
                            "first": first,
                            "peer_deck": other_deck,
                            "peer": other_info
                        }))
                        await other_ws.send(make_pvp_frame({
                            "t": "matched",
                            "match_id": match_id,
                            "seed": seed,
                            "first": not first,
                            "peer_deck": pkt.get("deck"),
                            "peer": pkt.get("info")
                        }))
                        print(f"[PVP] Matched 2 players in matchmaking! Match ID {match_id} (trophy diff: {best_diff})")
                        matched = True
                    except Exception as e:
                        print(f"[PVP WS MATCH ERR] {e}")

                if not matched:
                    entry = (websocket, pkt.get("deck"), pkt.get("info"))
                    PVP_QUEUE.append(entry)
                    print(f"[PVP] Player queued for quick match ({my_trophy} pts). Queue size: {len(PVP_QUEUE)}")
                    
                    async def auto_ai_match(target_entry):
                        await asyncio.sleep(45)
                        if target_entry in PVP_QUEUE:
                            PVP_QUEUE.remove(target_entry)
                            ws, my_deck, my_info = target_entry
                            match_id = f"m_ai_{int(time.time()*1000)}"
                            seed = random.randint(1, 65535)
                            bot_raw_cards = [10001, 10001, 10002, 10003, 10004, 10005, 10006, 10007, 10008, 10009, 10010, 10011, 10012, 10013, 10014, 10015, 10016, 10017, 10018, 10019, 10020, 20001, 20002, 20003, 20004, 20005, 20006, 20007, 20008, 30001, 30002, 30003, 30004, 30005]
                            bot_deck = {
                                "name": "Duelist_Kaiba",
                                "avatar": random.choice([101, 102, 103, 104, 105]),
                                "cards": [{"info_id": c, "num": 1} for c in bot_raw_cards],
                                "levels": [{"info_id": c, "level": 1} for c in bot_raw_cards],
                                "skins": {}
                            }
                            first = random.choice([True, False])
                            try:
                                await ws.send(make_pvp_frame({
                                    "t": "matched",
                                    "match_id": match_id,
                                    "seed": seed,
                                    "first": first,
                                    "peer_deck": bot_deck,
                                    "peer": {"name": "Duelist_Kaiba", "avatar": 102}
                                }))
                                print(f"[PVP] Auto matched with AI for player (first={first}). Match ID {match_id}")
                            except:
                                pass
                    asyncio.create_task(auto_ai_match(entry))

            elif t == "action":
                match_id = pkt.get("match_id") or WS_CLIENT_META.get(websocket, {}).get("match_id")
                if match_id and match_id in ACTIVE_MATCHES:
                    match = ACTIVE_MATCHES[match_id]
                    if match.get("p1") == websocket:
                        sender_slot = "p1"
                        peer_ws = match.get("p2")
                        peer_slot = "p2"
                    elif match.get("p2") == websocket:
                        sender_slot = "p2"
                        peer_ws = match.get("p1")
                        peer_slot = "p1"
                    else:
                        continue

                    # Update activity timestamp and turn
                    match["last_action_time"] = time.time()
                    match[f"{sender_slot}_bound"] = True
                    ints = pkt.get("ints", [])
                    card_id = ints[0] if len(ints) > 0 else 0
                    if card_id == 999998:
                        continue
                    match["action_seq"] = int(match.get("action_seq", 0) or 0) + 1
                    if card_id == 1:
                        match["turn_ws"] = peer_ws
                        match["turn_bonus"] = 0
                        print(f"[PVP TURN] Match {match_id}: round ended, turn switched to peer, bonus reset to 0")
                    elif card_id not in (1, 2) and card_id != 0:
                        match["turn_ws"] = websocket
                        cur_bonus = match.get("turn_bonus", 0)
                        rem_bonus = max(0, 150 - cur_bonus)
                        if rem_bonus > 0:
                            add_sec = min(6, rem_bonus)
                            match["turn_bonus"] = cur_bonus + add_sec
                        else:
                            add_sec = 0

                        pkt["add_time"] = add_sec
                        pkt["max_time"] = 240
                        if "time_left" in pkt:
                            try:
                                pkt["time_left"] = min(240.0, float(pkt["time_left"]) + float(add_sec))
                            except:
                                pass
                        print(f"[PVP TIME] Match {match_id}: +{add_sec}s round time added on server for action card {card_id} (bonus={match['turn_bonus']}/150, time_left={pkt.get('time_left')})")

                    pkt["from"] = sender_slot
                    match.setdefault("action_history", []).append(pkt)
                    frame = make_pvp_frame(pkt)

                    if peer_ws:
                        try:
                            await peer_ws.send(frame)
                            print(f"[PVP ACTION] Match {match_id}: relayed {sender_slot}->{peer_slot} ints len={len(ints)} {ints[:4] if len(ints)>=4 else ints} seq={pkt.get('seq')}")
                        except Exception as e:
                            print(f"[PVP ACTION ERR] {e}")
                    else:
                        by_slot = match.setdefault("pending_actions_by_slot", {})
                        buf = by_slot.setdefault(peer_slot, [])
                        buf.append(pkt)
                        print(f"[PVP ACTION BUFFER] Match {match_id}: {peer_slot} not connected yet, buffered action (total {len(buf)})")

                    watchers = match.get("watchers")
                    if watchers:
                        for w_ws in list(watchers):
                            try:
                                await w_ws.send(frame)
                            except Exception:
                                watchers.discard(w_ws)


            elif t == "end":
                match_id = pkt.get("match_id") or WS_CLIENT_META.get(websocket, {}).get("match_id")
                if match_id and match_id in ACTIVE_MATCHES:
                    match = ACTIVE_MATCHES[match_id]
                    if match.get("p1") == websocket:
                        peer_ws = match.get("p2")
                    elif match.get("p2") == websocket:
                        peer_ws = match.get("p1")
                    else:
                        peer_ws = None
                    if peer_ws:
                        try:
                            raw_res = str(pkt.get("result", "1")).lower()
                            # If sender won ('1' or 'win'): peer lost ('2' / '-1')
                            # If sender lost / surrendered ('-1', '2', 'lose'): peer won ('1')
                            sender_won = (raw_res == "1" or raw_res == "win")

                            # SAFEGUARD:
                            # A player can always surrender (sender_won is False).
                            # If a player claims victory (sender_won is True), verify they are not the waiting player while the turn player is actively playing!
                            turn_ws = match.get("turn_ws")
                            last_action = match.get("last_action_time", 0)
                            reason = str(pkt.get("reason", "")).lower()
                            if sender_won and reason == "timeout":
                                print(f"[PVP END BLOCKED] Match {match_id}: claim victory via timeout blocked (both players connected)")
                                continue
                            timeout_threshold = 90.0
                            if sender_won and turn_ws and websocket != turn_ws and (time.time() - last_action < timeout_threshold):
                                print(f"[PVP END BLOCKED] Match {match_id}: non-turn player claimed victory (reason={reason}) while turn player is actively playing ({time.time()-last_action:.1f}s ago). Blocked!")
                                continue

                            peer_res = "2" if sender_won else "1"
                            peer_pkt = dict(pkt)
                            peer_pkt["result"] = peer_res
                            peer_pkt["sender_won"] = sender_won
                            peer_pkt["peer_won"] = not sender_won
                            await peer_ws.send(make_pvp_frame(peer_pkt))
                            print(f"[PVP END] Match {match_id}: sender_res={raw_res} (sender_won={sender_won}) -> peer_res={peer_res} (peer_won={not sender_won})")
                        except Exception as e:
                            print(f"[PVP END ERR] {e}")
                        for w_ws in list(match.get("watchers") or ()):
                            try:
                                await w_ws.send(make_pvp_frame(pkt))
                            except Exception:
                                pass
                        match["ended"] = True
                        ACTIVE_MATCHES.pop(match_id, None)
                        if websocket in WS_CLIENT_META:
                            WS_CLIENT_META[websocket].pop("match_id", None)
                        if peer_ws and peer_ws in WS_CLIENT_META:
                            WS_CLIENT_META[peer_ws].pop("match_id", None)

            elif t == "leave":
                match_id = WS_CLIENT_META.get(websocket, {}).get("match_id")
                if match_id and match_id in ACTIVE_MATCHES:
                    match = ACTIVE_MATCHES[match_id]
                    if websocket in (match.get("watchers") or ()):
                        match["watchers"].discard(websocket)
                        WS_CLIENT_META.get(websocket, {}).pop("match_id", None)
                        continue
                    if match.get("p1") == websocket:
                        peer_ws = match.get("p2")
                        match["p1"] = None
                    elif match.get("p2") == websocket:
                        peer_ws = match.get("p1")
                        match["p2"] = None
                    else:
                        peer_ws = None
                    if peer_ws:
                        try:
                            await peer_ws.send(make_pvp_frame({"t": "peer_left"}))
                        except:
                            pass
                    for w_ws in list(match.get("watchers") or ()):
                        try:
                            await w_ws.send(make_pvp_frame({"t": "peer_left"}))
                        except Exception:
                            pass
                    if match.get("p1") is None and match.get("p2") is None:
                        ACTIVE_MATCHES.pop(match_id, None)

    except Exception as e:
        pass
    finally:
        for code, room in list(PVP_ROOMS.items()):
            if room.get("host") == websocket:
                del PVP_ROOMS[code]
        for item in list(PVP_QUEUE):
            if item[0] == websocket:
                PVP_QUEUE.remove(item)
        match_id = WS_CLIENT_META.get(websocket, {}).get("match_id")
        if match_id and match_id in ACTIVE_MATCHES:
            match = ACTIVE_MATCHES[match_id]
            if isinstance(match.get("watchers"), set):
                match["watchers"].discard(websocket)
            is_p1 = (match.get("p1") == websocket)
            is_p2 = (match.get("p2") == websocket)
            slot_key = "p1" if is_p1 else ("p2" if is_p2 else None)
            if slot_key:
                now_dc = time.time()
                was_slot_bound = bool(match.get(f"{slot_key}_bound"))
                ref_ts = match.get("ready_at") or match.get("created_at") or now_dc
                in_startup_grace = (
                    (not was_slot_bound)
                    or (not match.get("ready_sent"))
                    or (int(match.get("action_seq", 0) or 0) == 0 and (now_dc - float(ref_ts)) < 18.0)
                )
                match[slot_key] = None
                peer_key = "p2" if slot_key == "p1" else "p1"
                token_key = f"{slot_key}_reconnect_token"
                current_token = match.get(token_key, 0) + 1
                match[token_key] = current_token

                peer_ws = match.get(peer_key)
                if peer_ws and not in_startup_grace:
                    match[f"{slot_key}_dropped_notified"] = True
                    try:
                        asyncio.create_task(peer_ws.send(make_pvp_frame({
                            "t": "peer_dropped",
                            "match_id": match_id,
                            "slot": slot_key,
                            "msg": "Đối thủ mất kết nối, đang chờ kết nối lại..."
                        })))
                    except Exception:
                        pass
                elif in_startup_grace:
                    async def delayed_startup_drop_notify(m_id, s_key, p_key, expected_token):
                        await asyncio.sleep(8.0)
                        m = ACTIVE_MATCHES.get(m_id)
                        if m and m.get(s_key) is None and m.get(f"{s_key}_reconnect_token") == expected_token:
                            if not m.get("ready_sent") and not m.get(f"{p_key}_bound"):
                                return
                            p_ws = m.get(p_key)
                            if p_ws:
                                m[f"{s_key}_dropped_notified"] = True
                                try:
                                    await p_ws.send(make_pvp_frame({
                                        "t": "peer_dropped",
                                        "match_id": m_id,
                                        "slot": s_key,
                                        "msg": "Đối thủ mất kết nối, đang chờ kết nối lại..."
                                    }))
                                except Exception:
                                    pass
                    asyncio.create_task(delayed_startup_drop_notify(match_id, slot_key, peer_key, current_token))

                async def delayed_peer_left(m_id, s_key, expected_token):
                    # Grace period 60s to allow player reconnect
                    await asyncio.sleep(60.0)
                    m = ACTIVE_MATCHES.get(m_id)
                    if m and m.get(s_key) is None and m.get(f"{s_key}_reconnect_token") == expected_token:
                        try:
                            p_ws = m.get("p2" if s_key == "p1" else "p1")
                            if p_ws:
                                await p_ws.send(make_pvp_frame({"t": "peer_left", "match_id": m_id}))
                                print(f"[PVP TIMEOUT] Match {m_id}: {s_key} failed to reconnect after 60s, declared peer_left")
                        except Exception:
                            pass
                        if m.get("p1") is None or m.get("p2") is None:
                            ACTIVE_MATCHES.pop(m_id, None)

                if peer_ws:
                    asyncio.create_task(delayed_peer_left(match_id, slot_key, current_token))
                elif match.get("p1") is None and match.get("p2") is None:
                    ACTIVE_MATCHES.pop(match_id, None)
        WS_CLIENT_META.pop(websocket, None)
        WS_CONNECTED_CLIENTS.discard(websocket)
        print(f"[WS] Client disconnected: {client_ip}")


DAILY_REWARDS_STATE_FILE = os.path.join(os.path.dirname(__file__), "daily_rewards_state.json")

def get_last_awarded_date():
    try:
        if os.path.exists(DAILY_REWARDS_STATE_FILE):
            with open(DAILY_REWARDS_STATE_FILE, "r", encoding="utf-8") as f:
                data = json.load(f)
                return data.get("last_awarded_date")
    except Exception:
        pass
    return None

def set_last_awarded_date(date_str):
    try:
        with open(DAILY_REWARDS_STATE_FILE, "w", encoding="utf-8") as f:
            json.dump({"last_awarded_date": date_str, "timestamp": time.time()}, f, ensure_ascii=False, indent=2)
    except Exception as e:
        print(f"[DAILY REWARDS STATE ERR] {e}")


def distribute_daily_leaderboard_rewards(force_reset_rank=False):
    try:
        now = datetime.datetime.now()
        today_str = now.strftime('%Y-%m-%d')
        # Reset rank hàng tuần vào 0h sáng Thứ 2 (tức 12h đêm ngày Chủ Nhật)
        is_weekly_reset = (now.weekday() == 0) or force_reset_rank
        print(f"[DAILY LEADERBOARD] Running daily rewards distribution for {today_str} (is_weekly_reset={is_weekly_reset}, force_reset_rank={force_reset_rank})...")
        with get_db() as conn:
            with conn.cursor() as cur:
                # ---------------------------------------------------------
                # BƯỚC 0: KIỂM TRA TOP 5 BẢNG XẾP HẠNG RANK POINT:
                # NẾU THI ĐẤU DƯỚI 10 TRẬN RANK SẼ BỊ PHẠT TRỪ 1,000 RANK POINT
                # ---------------------------------------------------------
                cur.execute("""
                    SELECT id, character_name, trophy, level, daily_rank_matches 
                    FROM accounts 
                    WHERE status = 1 AND trophy IS NOT NULL
                    ORDER BY trophy DESC, level DESC, id ASC 
                    LIMIT 5
                """)
                top5_candidates = cur.fetchall()
                for rank_idx, p in enumerate(top5_candidates):
                    rank_num = rank_idx + 1
                    p_matches = int(p.get('daily_rank_matches') or 0)
                    p_trophy = int(p.get('trophy') or 800)
                    if p_matches < 10:
                        new_trophy = max(0, p_trophy - 1000)
                        cur.execute("UPDATE accounts SET trophy = %s WHERE id = %s", (new_trophy, p['id']))
                        pen_mail_title = f"⚠️ Phạt Trừ Điểm Đấu Hạng Top {rank_num}"
                        pen_mail_content = (
                            f"Kết toán ngày {today_str}: Bạn đạt Top {rank_num} Đấu Hạng nhưng chỉ thi đấu "
                            f"{p_matches}/10 trận rank theo quy định. "
                            f"Bạn bị phạt trừ 1,000 Rank Point (từ {p_trophy} còn {new_trophy})."
                        )
                        cur.execute("""
                            INSERT INTO user_mails (account_id, title, content, rewards, claimed, created_at)
                            VALUES (%s, %s, %s, %s, 0, NOW())
                        """, (p['id'], pen_mail_title, pen_mail_content, json.dumps({}, ensure_ascii=False)))
                        print(f"[DAILY PENALTY] Top {rank_num}: {p['character_name']} (ID {p['id']}) thi đấu {p_matches}/10 trận -> Trừ 1000 Rank ({p_trophy} -> {new_trophy})")

                # ---------------------------------------------------------
                # BƯỚC 1: PHÁT THƯỞNG CUP CHO TOP 1, 2, 3 (VÀ TOP 10) VÀO HÒM THƯ (user_mails)
                # ---------------------------------------------------------
                cur.execute("""
                    SELECT id, character_name, trophy, level 
                    FROM accounts 
                    WHERE status = 1
                    ORDER BY trophy DESC, level DESC, id ASC 
                    LIMIT 10
                """)
                top_players = cur.fetchall()
                if not top_players:
                    print("[DAILY LEADERBOARD] No players found.")
                    return

                for idx, p in enumerate(top_players):
                    rank = idx + 1
                    pid = p['id']
                    pname = p['character_name'] or f"Duelist_{pid}"
                    if rank == 1:
                        mail_title = "🏆 Thưởng Quán Quân Top 1 Đấu Hạng"
                        rewards_dict = {"gold_cup": 1, "gold": 4800, "leya_ticket": 1}
                        if is_weekly_reset:
                            rewards_dict["inter_gold_cup"] = 1
                            rewards_dict["7201"] = 1
                            mail_content = (
                                f"Chúc mừng bài thủ đã xuất sắc đạt ngôi Quán Quân Top 1 Đấu Hạng ngày {today_str} "
                                f"(kết toán 0h sáng Thứ 2 / 12h đêm Chủ Nhật)! Bạn nhận được 1 Cúp Liên Server cùng phần thưởng Top 1!"
                            )
                            cup_icon = "🥇 Cúp Vàng + 🏆 Cúp Liên Server (7201)"
                        else:
                            mail_content = f"Chúc mừng bài thủ đã xuất sắc đạt ngôi Quán Quân Top 1 Đấu Hạng ngày {today_str}!"
                            cup_icon = "🥇 Cúp Vàng (Bonus 10749)"
                    elif rank == 2:
                        mail_title = "🥈 Thưởng Á Quân Top 2 Đấu Hạng"
                        mail_content = f"Chúc mừng bài thủ đã xuất sắc đạt ngôi Á Quân Top 2 Đấu Hạng ngày {today_str}!"
                        rewards_dict = {"silver_cup": 1, "gold": 3600, "gem": 40}
                        cup_icon = "🥈 Cúp Bạc (Bonus 10750)"
                    elif rank == 3:
                        mail_title = "🥉 Thưởng Quý Quân Top 3 Đấu Hạng"
                        mail_content = f"Chúc mừng bài thủ đã xuất sắc đạt ngôi Quý Quân Top 3 Đấu Hạng ngày {today_str}!"
                        rewards_dict = {"bronze_cup": 1, "gold": 3000, "gem": 40}
                        cup_icon = "🥉 Cúp Đồng (Bonus 10751)"
                    elif rank <= 5:
                        mail_title = f"🎖️ Thưởng Top {rank} Đấu Hạng"
                        mail_content = f"Chúc mừng bài thủ đã đạt Top {rank} Đấu Hạng ngày {today_str}!"
                        rewards_dict = {"gold": 2400, "gem": 500}
                        cup_icon = f"Hạng {rank} (Bonus 10752)"
                    else:
                        mail_title = f"🎖️ Thưởng Top {rank} Đấu Hạng"
                        mail_content = f"Chúc mừng bài thủ đã đạt Top {rank} Đấu Hạng ngày {today_str}!"
                        rewards_dict = {"gold": 1800, "gem": 400}
                        cup_icon = f"Hạng {rank} (Bonus 10753)"

                    cur.execute("""
                        INSERT INTO user_mails (account_id, title, content, rewards, claimed, created_at)
                        VALUES (%s, %s, %s, %s, 0, NOW())
                    """, (pid, mail_title, mail_content, json.dumps(rewards_dict, ensure_ascii=False)))
                    cur.execute("UPDATE accounts SET daily_rank = %s WHERE id = %s", (rank, pid))
                    print(f"[DAILY REWARD MAIL] Rank {rank}: {pname} -> Thư {cup_icon}")

                # ---------------------------------------------------------
                # BƯỚC 2: TẶNG VÀNG/LINH THẠCH CHO TẤT CẢ NGƯỜI CHƠI (VÀNG = RANKPOINT x 10) VÀO HÒM THƯ
                # ---------------------------------------------------------
                cur.execute("""
                    SELECT id, character_name, trophy, gold 
                    FROM accounts 
                    WHERE status = 1 AND trophy IS NOT NULL AND trophy > 0
                """)
                rank_players = cur.fetchall()
                rewarded_count = 0
                total_gold_distributed = 0

                for rp in rank_players:
                    pid = rp['id']
                    pname = rp['character_name'] or f"Duelist_{pid}"
                    p_trophy = int(rp['trophy']) if rp.get('trophy') is not None else 800
                    gold_bonus = max(0, p_trophy) * 10
                    if gold_bonus > 0:
                        rank_mail_title = f"💰 Thưởng Đấu Hạng ngày {today_str}"
                        rank_mail_content = f"Phần thưởng kết toán điểm Đấu Hạng ngày {today_str}: {p_trophy} điểm rank x 10 = {gold_bonus:,} Linh Thạch."
                        cur.execute("""
                            INSERT INTO user_mails (account_id, title, content, rewards, claimed, created_at)
                            VALUES (%s, %s, %s, %s, 0, NOW())
                        """, (pid, rank_mail_title, rank_mail_content, json.dumps({"gold": gold_bonus}, ensure_ascii=False)))
                        rewarded_count += 1
                        total_gold_distributed += gold_bonus
                        print(f"[RANK REWARD MAIL] Player {pid} ({pname}): Rank {p_trophy} -> Thư +{gold_bonus:,} Linh Thạch")

                # ---------------------------------------------------------
                # BƯỚC 3: RESET RANK VÀO 0H SÁNG THỨ 2 (12H ĐÊM CHỦ NHẬT)
                # ---------------------------------------------------------
                if is_weekly_reset:
                    cur.execute("UPDATE accounts SET trophy = 800 WHERE status = 1 AND (trophy IS NULL OR trophy != 800)")
                    print(f"[WEEKLY RANK RESET (MONDAY 00:00)] Đã reset toàn bộ mức Rank về 800 cho mùa giải mới!")
                else:
                    cur.execute("UPDATE accounts SET trophy = 800 WHERE status = 1 AND trophy IS NULL")
                    print(f"[DAILY RANK MAINTAINED] Hôm nay không phải 0h sáng Thứ 2 -> Giữ nguyên điểm Rank của tất cả người chơi!")

                # ---------------------------------------------------------
                # BƯỚC 4: RESET SỐ TRẬN RANK HÀNG NGÀY VỀ 0
                # ---------------------------------------------------------
                cur.execute("UPDATE accounts SET daily_rank_matches = 0")
                print(f"[DAILY RESET] Đã reset daily_rank_matches về 0 cho tất cả tài khoản.")

                # ---------------------------------------------------------
                # BƯỚC 4.5: PHÁT THƯỞNG CÔNG HỘI TOP 1, 2, 3:
                # TẤT CẢ THÀNH VIÊN TRONG GUILD TỪ TOP 1,2,3 NHẬN: 500, 300, 200 MA TINH GUILD (prop 7024)
                # ---------------------------------------------------------
                cur.execute("""
                    SELECT u.id, u.name, u.level, u.exp, COALESCE(SUM(a.trophy), 0) AS total_trophy
                    FROM unions u
                    LEFT JOIN union_members m ON u.id = m.union_id
                    LEFT JOIN accounts a ON m.account_id = a.id
                    GROUP BY u.id
                    ORDER BY total_trophy DESC, u.level DESC, u.exp DESC, u.id ASC
                    LIMIT 3
                """)
                top_guilds = cur.fetchall()
                guild_reward_map = {1: 500, 2: 300, 3: 200}
                guild_summary_lines = []

                for g_idx, g in enumerate(top_guilds):
                    g_rank = g_idx + 1
                    yubi_reward = guild_reward_map.get(g_rank, 0)
                    g_id = g['id']
                    g_name = g['name']

                    guild_summary_lines.append(f"Top {g_rank}: [{g_name}] ({yubi_reward} Ma Tinh/thành viên)")

                    cur.execute("SELECT account_id FROM union_members WHERE union_id = %s", (g_id,))
                    members = cur.fetchall()
                    for mem in members:
                        m_acc_id = mem['account_id']
                        cur.execute("""
                            INSERT INTO user_props (account_id, prop_id, count)
                            VALUES (%s, 7024, %s)
                            ON DUPLICATE KEY UPDATE count = count + %s
                        """, (m_acc_id, yubi_reward, yubi_reward))

                        g_mail_title = f"🏰 Thưởng Top {g_rank} Công Hội Ngày {today_str}"
                        g_mail_content = (
                            f"Chúc mừng Công Hội [{g_name}] đã xuất sắc đạt Top {g_rank} Bảng Xếp Hạng Công Hội "
                            f"ngày {today_str}! Mỗi thành viên được nhận thưởng {yubi_reward} Ma Tinh Công Hội."
                        )
                        cur.execute("""
                            INSERT INTO user_mails (account_id, title, content, rewards, claimed, created_at)
                            VALUES (%s, %s, %s, %s, 1, NOW())
                        """, (m_acc_id, g_mail_title, g_mail_content, json.dumps({"yubi": yubi_reward, "7024": yubi_reward}, ensure_ascii=False)))

                    print(f"[DAILY GUILD REWARD] Top {g_rank} Guild '{g_name}' (ID {g_id}): Đã trao {yubi_reward} Ma Tinh cho {len(members)} thành viên.")

                cur.execute("UPDATE union_members SET daily_exp = 0, donate_free_count = 0, donate_gold_count = 0, donate_gem_count = 0")

                conn.commit()

                print(f"[DAILY LEADERBOARD COMPLETE] Đã gửi Cúp Top 1,2,3 và tặng tổng cộng {total_gold_distributed:,} Linh Thạch vào hòm thư cho {rewarded_count} người chơi (Reset rank: {is_weekly_reset}).")

                # ---------------------------------------------------------
                # BƯỚC 5: THÔNG BÁO HỆ THỐNG TRÊN KÊNH CHAT TOÀN SERVER
                # ---------------------------------------------------------
                if guild_summary_lines:
                    guild_broadcast_text = (
                        f"🏰 [KẾT TOÁN CÔNG HỘI 12H ĐÊM - {today_str}]\n" +
                        "\n".join(guild_summary_lines) +
                        f"\n📬 Đã trao thưởng Ma Tinh Công Hội cho tất cả thành viên của Top 3 Công Hội!"
                    )
                    guild_broadcast_msg = {
                        "id": int(time.time()*1000) + 1,
                        "timestamp": int(time.time()*1000) + 1,
                        "account_id": 0,
                        "name": "Hệ Thống",
                        "level": 99,
                        "avatar": 101,
                        "content": guild_broadcast_text,
                        "msg": guild_broadcast_text,
                        "type": 2
                    }
                    send_chat_broadcast_to_server(guild_broadcast_msg)

                top1 = top_players[0]
                if is_weekly_reset:
                    broadcast_text = (
                        f"🏆 [KẾT TOÁN MÙA GIẢI TUẦN (0H SÁNG THỨ 2 / 12H ĐÊM CHỦ NHẬT) - {today_str}]\n"
                        f"🥇 Chúc mừng Tân Vương [{top1['character_name']}] đã xuất sắc đoạt Cúp Vàng và 1 Cúp Liên Server tuần này!\n"
                        f"📬 Đã gửi Cúp Top, Cúp Liên Server (Top 1) và Linh Thạch (Rank x 10) vào HÒM THƯ cho {rewarded_count} bài thủ (tổng: {total_gold_distributed:,} Linh Thạch).\n"
                        f"🔄 Toàn bộ điểm Rank đã được reset về 800 chuẩn bị cho mùa giải tuần mới!"
                    )
                else:
                    broadcast_text = (
                        f"🏆 [KẾT TOÁN ĐẤU HẠNG 12H ĐÊM - {today_str}]\n"
                        f"🥇 Chúc mừng Tân Vương [{top1['character_name']}] đang dẫn đầu bảng xếp hạng!\n"
                        f"📬 Đã gửi Cúp Top và Linh Thạch (Rank x 10) vào HÒM THƯ cho {rewarded_count} bài thủ (tổng: {total_gold_distributed:,} Linh Thạch).\n"
                        f"⭐ Điểm Rank tiếp tục được giữ nguyên trong tuần (chỉ reset vào 0h sáng Thứ 2 / 12h đêm Chủ Nhật)!"
                    )
                broadcast_msg = {
                    "id": int(time.time()*1000),
                    "timestamp": int(time.time()*1000),
                    "account_id": 0,
                    "name": "Hệ Thống",
                    "level": 99,
                    "avatar": 101,
                    "content": broadcast_text,
                    "msg": broadcast_text,
                    "type": 2
                }
                send_chat_broadcast_to_server(broadcast_msg)

    except Exception as e:
        print(f"[DAILY LEADERBOARD ERROR] {e}")


def daily_scheduler_loop():
    while True:
        try:
            now = datetime.datetime.now()
            today_str = now.strftime('%Y-%m-%d')
            last_awarded = get_last_awarded_date()
            if last_awarded != today_str and now.hour == 0 and now.minute == 0:
                set_last_awarded_date(today_str)
                distribute_daily_leaderboard_rewards()
        except Exception as e:
            print(f"[SCHEDULER LOOP ERROR] {e}")
        time.sleep(10)

def start_ws():
    async def run_server():
        global WS_LOOP
        WS_LOOP = asyncio.get_running_loop()
        async with websockets.serve(ws_handler, "0.0.0.0", WS_PORT, ping_interval=30, ping_timeout=60, max_size=10*1024*1024):
            print(f"[WS Server] Listening on ws://0.0.0.0:{WS_PORT}")
            await asyncio.Future()
    try:
        asyncio.run(run_server())
    except Exception as e:
        print(f"[WS Error] {e}")

def console_cleaner_loop():
    while True:
        time.sleep(1800)
        try:
            os.system('cls' if os.name == 'nt' else 'clear')
            print(f"[SYSTEM] Đã dọn dẹp console log định kỳ (mỗi 30 phút). Server hoạt động bình thường lúc {time.strftime('%Y-%m-%d %H:%M:%S')}")
        except Exception:
            pass

def main():
    print("==================================================================")
    print("      YU-GI-OH GATEWAY / LOBBY / API SERVER (PORT 8080)           ")
    print("==================================================================")
    print(f"      Gateway HTTP   : http://localhost:{HTTP_PORT}                ")
    print(f"      Battle Server  : ws://localhost:{WS_PORT} (Dedicated Process)")
    print(f"      Survival Server: http://localhost:{SURVIVAL_HTTP_PORT} (Port 8085)       ")
    print(f"      Shop Server    : http://localhost:{SHOP_HTTP_PORT} (Port 8082)       ")
    print(f"      Chat Server    : http://localhost:{CHAT_HTTP_PORT} (Port 8084/9193)  ")
    print(f"      MySQL Database : {DB_CONFIG['database']} @ 127.0.0.1:3306   ")
    print("      Chuc nang      : Auth, Shop, Mo Pack, Deck, Rank, Friends,  ")
    print("                       Missions, Mail, Matchmaking Lobby          ")
    print("==================================================================")
    
    db_initialized = False
    for attempt in range(1, 6):
        try:
            with get_db() as conn:
                with conn.cursor() as cur:
                    cur.execute("""
                        CREATE TABLE IF NOT EXISTS `user_levels` (
                            `account_id` INT NOT NULL,
                            `difficulty` INT NOT NULL,
                            `cur_level` INT NOT NULL DEFAULT 10101,
                            `max_level` INT NOT NULL DEFAULT 10101,
                            PRIMARY KEY (`account_id`, `difficulty`),
                            FOREIGN KEY (`account_id`) REFERENCES `accounts`(`id`) ON DELETE CASCADE
                        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
                    """)
                    cur.execute("""
                        CREATE TABLE IF NOT EXISTS `user_checkin` (
                            `account_id` INT NOT NULL,
                            `checkin_type` INT NOT NULL DEFAULT 1,
                            `day_index` INT NOT NULL DEFAULT 1,
                            `claim_date` DATE NOT NULL,
                            PRIMARY KEY (`account_id`, `checkin_type`, `day_index`)
                        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
                    """)
                    cur.execute("""
                        CREATE TABLE IF NOT EXISTS `user_achievements` (
                            `account_id` INT NOT NULL,
                            `achieve_id` INT NOT NULL,
                            `progress` INT NOT NULL DEFAULT 0,
                            `is_claimed` TINYINT NOT NULL DEFAULT 0,
                            `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                            PRIMARY KEY (`account_id`, `achieve_id`)
                        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
                    """)
                    cur.execute("""
                        CREATE TABLE IF NOT EXISTS `match_replays` (
                            `id` INT NOT NULL AUTO_INCREMENT,
                            `replay_id` VARCHAR(64) NOT NULL UNIQUE,
                            `account_id` INT NOT NULL,
                            `opponent_name` VARCHAR(64) NOT NULL DEFAULT '',
                            `opponent_level` INT NOT NULL DEFAULT 1,
                            `opponent_avatar` INT NOT NULL DEFAULT 201,
                            `result` TINYINT NOT NULL DEFAULT 1,
                            `battle_type` INT NOT NULL DEFAULT 17,
                            `trophy_change` INT NOT NULL DEFAULT 0,
                            `replay_data` LONGTEXT NOT NULL,
                            `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                            PRIMARY KEY (`id`),
                            KEY `acc_idx` (`account_id`),
                            KEY `rep_idx` (`replay_id`)
                        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
                    """)
                    # Trophy column migration
                    cur.execute("""
                        SELECT count(*) as cnt FROM information_schema.columns
                        WHERE table_schema = %s AND table_name = 'accounts' AND column_name = 'trophy'
                    """, (DB_CONFIG['database'],))
                    if cur.fetchone()['cnt'] == 0:
                        cur.execute("ALTER TABLE `accounts` ADD COLUMN `trophy` INT NOT NULL DEFAULT 800")
                    # Pity count column migration
                    cur.execute("""
                        SELECT count(*) as cnt FROM information_schema.columns
                        WHERE table_schema = %s AND table_name = 'accounts' AND column_name = 'pity_count'
                    """, (DB_CONFIG['database'],))
                    if cur.fetchone()['cnt'] == 0:
                        cur.execute("ALTER TABLE `accounts` ADD COLUMN `pity_count` INT NOT NULL DEFAULT 0")
                    
                    for col_name, col_def in [
                        ('character_id', 'INT NOT NULL DEFAULT 3'),
                        ('avatar', 'INT NOT NULL DEFAULT 301'),
                        ('gold_cup', 'INT NOT NULL DEFAULT 0'),
                        ('silver_cup', 'INT NOT NULL DEFAULT 0'),
                        ('bronze_cup', 'INT NOT NULL DEFAULT 0'),
                        ('daily_rank', 'INT NOT NULL DEFAULT 0'),
                        ('tru_tien_pity', 'INT NOT NULL DEFAULT 0'),
                        ('gr_pity', 'INT NOT NULL DEFAULT 0'),
                        ('reputation', 'INT NOT NULL DEFAULT 50'),
                        ('reputation_updated_at', 'INT NOT NULL DEFAULT 0'),
                        ('daily_rank_matches', 'INT NOT NULL DEFAULT 0')
                    ]:
                        cur.execute("""
                            SELECT count(*) as cnt FROM information_schema.columns
                            WHERE table_schema = %s AND table_name = 'accounts' AND column_name = %s
                        """, (DB_CONFIG['database'], col_name))
                        if cur.fetchone()['cnt'] == 0:
                            cur.execute(f"ALTER TABLE `accounts` ADD COLUMN `{col_name}` {col_def}")
                            print(f"[DB MIGRATION] Added column accounts.{col_name}")
                    cur.execute("UPDATE `accounts` SET `reputation` = 50 WHERE `reputation` IS NULL OR `reputation` = 0")
                    cur.execute("UPDATE `accounts` SET `reputation_updated_at` = UNIX_TIMESTAMP() WHERE `reputation_updated_at` IS NULL OR `reputation_updated_at` = 0")
                    # Fix level 10105 bug in DB
                    cur.execute("UPDATE `user_levels` SET cur_level = 10201 WHERE cur_level = 10105")
                    cur.execute("UPDATE `user_levels` SET max_level = 10201 WHERE max_level = 10105")
                    # Rebrand server name in DB
                    cur.execute("UPDATE `accounts` SET server = 'S1 - Yugihlor - trading \"Nạp\" game' WHERE server LIKE '%Quyết Chiến%'")
                    cur.execute("SELECT count(*) as cnt FROM accounts")
                    print(f"[DB] Connected successfully! Found {cur.fetchone()['cnt']} accounts in MySQL.")

                    # Startup Server 2 isolated database and classic card catalog
                    try:
                        ensure_s2_ready(force_refresh=True)
                    except Exception as s2_err:
                        print(f"[DB WARN] Server 2 catalog init warning: {s2_err}")

                    db_initialized = True
                    break
        except Exception as e:
            if attempt < 5:
                print(f"[DB WARN] Đang kết nối lại MySQL (lần {attempt}/5)... Lỗi: {e}")
                time.sleep(2)
            else:
                print(f"[DB ERROR] Cannot connect to MySQL: {e}")
                print("[HƯỚNG DẪN] Vui lòng bật MySQL trong XAMPP Control Panel rồi khởi động lại server!")
                return


    class FastThreadingHTTPServer(ThreadingHTTPServer):
        request_queue_size = 512
        daemon_threads = True
        allow_reuse_address = True

    print(f"[GATEWAY] WebSocket /ws requests will proxy to Dedicated Battle Server (Port {WS_PORT}).")
    scheduler_thread = threading.Thread(target=daily_scheduler_loop, daemon=True)
    scheduler_thread.start()
    print("[SCHEDULER] Daily leaderboard 0h midnight reward scheduler started.")

    cleaner_thread = threading.Thread(target=console_cleaner_loop, daemon=True)
    cleaner_thread.start()
    print("[CLEANER] Auto console log cleaner (every 30 mins) started.")


    try:
        preload_static_cache()
    except Exception as e:
        print(f"[CACHE PRELOAD WARN] {e}")

    httpd = FastThreadingHTTPServer(("0.0.0.0", HTTP_PORT), WebAppHandler)
    print(f"[HTTP Server] Serving {WEB_DIR} on port {HTTP_PORT}...")
    while True:
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("\nShutting down server...")
            try:
                httpd.shutdown()
            except Exception:
                pass
            break
        except Exception as e:
            print(f"[HTTP SERVER EXCEPTION] {e}")
            import time
            time.sleep(0.5)

if __name__ == '__main__':
    main()
