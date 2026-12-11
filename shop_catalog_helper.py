"""Shared shop catalog loading, mtime reload, scoped product resolution, and gift card parsing."""

import json
import os
import random
import re

LIMITED_NON_PACK_CARD_IDS = frozenset((40805, 40806, 12451, 40825, 12458, 40831, 12459, 40839, 30632, 30634, 12437, 12470, 12471, 12472, 12473, 40840, 40841, 12474, 40842, 40843, 40844, 12475, 40845, 40846, 40847, 40848, 40849, 21216, 12476, 40850, 40851, 40852, 40853, 40854))
NON_PACK_EXCLUSIVE_CARD_IDS = LIMITED_NON_PACK_CARD_IDS | frozenset((40832,))

SHOP_DATA_FILE_MAP = {
    'depot': 'products_ex.lua',
    'rare': 'rare_products.lua',
    'diamond': 'diamond_products.lua',
    'union': 'union_products_ex.lua',
    'collect': 'collection_products.lua',
    'ancient': 'ancient_products.lua',
    'vote': 'vote_products.lua',
    'goods': 'products.lua',
    'privilege': 'privilege_products.lua',
}

_SPECIAL_FIXED_BY_SHOP = {
    'privilege': {
        15: (12330, 3500, 3),
        16: (12336, 25000, 3),
        17: (40745, 10000, 3),
        24: (12367, 2500, 3),
        25: (21179, 2500, 3),
        26: (12407, 25000, 3),
        27: (40750, 250, 3),
        28: (12443, 50000, 3),
        29: (12444, 50000, 3),
        30: (12445, 50000, 3),
        31: (12447, 25000, 3),
        32: (40832, 30000, 3),
    },
    'diamond': {
        546: (12330, 7000, 3),
        547: (12336, 50000, 3),
        548: (40745, 20000, 3),
        559: (12367, 5000, 3),
        560: (12407, 50000, 3),
        561: (12443, 100000, 3),
        562: (12444, 100000, 3),
        563: (12445, 100000, 3),
        583: (12330, 7000, 3),
    },
    'depot': {
        59: (40209, 200000, 1),
        60: (20005, 5000, 1),
        61: (20051, 100000, 1),
        62: (20030, 100000, 1),
        63: (40713, 500000, 1),
    },
}

_BASE_SPECIAL_CARD_PRICES = {
    40209: (200000, 1),
    20005: (5000, 1),
    20051: (100000, 1),
    20030: (100000, 1),
    40713: (500000, 1),
    12248: (500000, 1),
    12330: (7000, 3),
    12336: (50000, 3),
    40745: (20000, 3),
    30592: (50000, 3),
    40731: (5000, 3),
    40732: (5000, 3),
    12367: (5000, 3),
    21179: (5000, 3),
    12407: (50000, 3),
    12443: (100000, 3),
    12444: (100000, 3),
    12445: (100000, 3),
}


def parse_lua_products(fp):
    """Parse a Lua shop product table file into {product_id: fields}."""
    items = {}
    if not os.path.exists(fp):
        return items
    try:
        with open(fp, 'r', encoding='utf-8', errors='ignore') as f:
            txt = f.read()
        for m in re.finditer(r'\[(\d+)\]\s*=\s*\{([^}]+)\}', txt):
            pid = int(m.group(1))
            d = {}
            for p in re.finditer(r'\[\"_(\w+)\"\]\s*=\s*([^,]+)', m.group(2)):
                val = p.group(2).strip().strip('"')
                try:
                    val = float(val) if '.' in val else int(val)
                except ValueError:
                    pass
                d[p.group(1)] = val
            items[pid] = d
    except Exception as e:
        print(f"[SHOP LOAD ERROR] {fp}: {e}")
    return items


def refresh_shop_products_if_stale(data_dir, all_shop_products, mtime_cache, tag="[SHOP DATA]"):
    """Reload any shop catalog file whose mtime changed on disk."""
    for stype, fname in SHOP_DATA_FILE_MAP.items():
        fp = os.path.join(data_dir, fname)
        mtime = os.path.getmtime(fp) if os.path.exists(fp) else 0
        if mtime_cache.get(stype) != mtime:
            all_shop_products[stype] = parse_lua_products(fp)
            mtime_cache[stype] = mtime
            if mtime_cache:
                print(f"{tag} Loaded {stype}: {len(all_shop_products[stype])} products")


def _parse_res_type(raw):
    try:
        return int(raw)
    except (ValueError, TypeError):
        return raw


def resolve_shop_card_item(
    shop_type,
    prod_id,
    card_id,
    all_shop_products,
    fixed_depot_prices,
    extra_special_card_prices=None,
):
    """Resolve (normalized_shop_type, card_id, cost, cost_type, is_legit) strictly within shop_type."""
    if shop_type == 'month_card5':
        shop_type = 'privilege'
    if card_id and int(card_id) in LIMITED_NON_PACK_CARD_IDS:
        return shop_type, int(card_id), 0, 1, False

    pool = all_shop_products.get(shop_type, {})
    if prod_id > 0 and prod_id in pool:
        pinfo = pool[prod_id]
        cid = int(pinfo.get('cardId', 0) or pinfo.get('infoId', 0))
        c_cost = int(pinfo.get('cost', 0) or pinfo.get('price', 0))
        c_type = _parse_res_type(pinfo.get('resType', 1))
        if cid in LIMITED_NON_PACK_CARD_IDS:
            return shop_type, cid, 0, 1, False
        if cid > 0 and c_cost > 0 and (card_id <= 0 or card_id == cid):
            return shop_type, cid, c_cost, c_type, True

    shop_overrides = _SPECIAL_FIXED_BY_SHOP.get(shop_type, {})
    if prod_id in shop_overrides:
        ov_cid, ov_cost, ov_type = shop_overrides[prod_id]
        return shop_type, ov_cid, ov_cost, ov_type, True

    if card_id > 0 and pool:
        for pinfo in pool.values():
            cid = int(pinfo.get('cardId', 0) or pinfo.get('infoId', 0))
            c_cost = int(pinfo.get('cost', 0) or pinfo.get('price', 0))
            c_type = _parse_res_type(pinfo.get('resType', 1))
            if cid == card_id and c_cost > 0:
                return shop_type, cid, c_cost, c_type, True

    if card_id in _BASE_SPECIAL_CARD_PRICES:
        s_cost, s_type = _BASE_SPECIAL_CARD_PRICES[card_id]
        return shop_type, card_id, s_cost, s_type, True

    if extra_special_card_prices and card_id in extra_special_card_prices:
        s_cost, s_type = extra_special_card_prices[card_id]
        return shop_type, card_id, s_cost, s_type, True

    if card_id in fixed_depot_prices and fixed_depot_prices[card_id] > 0:
        return shop_type, card_id, fixed_depot_prices[card_id], 1, True

    return shop_type, card_id, 0, 1, False


def get_card_max_count(cur, card_id, max_counts_cache):
    """Return card ownership limit from cache, falling back to DB tables if uncached."""
    if card_id in max_counts_cache:
        return max_counts_cache[card_id]
    for tbl in ('card_monsters', 'card_spells', 'card_traps'):
        cur.execute(f"SELECT max_count FROM {tbl} WHERE id = %s LIMIT 1", (card_id,))
        row = cur.fetchone()
        if row is not None:
            mc = int(row['max_count']) if row.get('max_count') is not None else 3
            max_counts_cache[card_id] = mc
            return mc
    return 3


def parse_gift_cards(reward_cards):
    """Parse gift_codes.cards (JSON list or CSV) and aggregate quantities by card ID."""
    if not reward_cards:
        return []
    card_counts = {}
    try:
        parsed = json.loads(reward_cards)
        if isinstance(parsed, list):
            for item in parsed:
                if isinstance(item, dict):
                    cid = int(item.get('card_id') or item.get('id') or item.get('info_id') or 0)
                    cnt = int(item.get('count') or item.get('num') or 1)
                elif isinstance(item, (int, str)):
                    cid, cnt = int(item), 1
                else:
                    continue
                if cid > 0 and cnt > 0:
                    card_counts[cid] = card_counts.get(cid, 0) + cnt
            return list(card_counts.items())
    except Exception:
        pass

    for part in str(reward_cards).split(','):
        part = part.strip()
        if not part:
            continue
        if ':' in part:
            p_cid, p_cnt = part.split(':', 1)
            cid, cnt = int(p_cid.strip()), int(p_cnt.strip())
        else:
            cid, cnt = int(part), 1
        if cid > 0 and cnt > 0:
            card_counts[cid] = card_counts.get(cid, 0) + cnt
    return list(card_counts.items())


QUALITY_FALLBACK_ORDER = {
    'HR': ('HR', 'GR', 'UR', 'UR_ANCIENT', 'SR', 'R', 'N'),
    'GR': ('GR', 'UR', 'UR_ANCIENT', 'SR', 'R', 'N'),
    'UR_ANCIENT': ('UR_ANCIENT', 'UR', 'GR', 'SR', 'R', 'N'),
    'UR': ('UR', 'UR_ANCIENT', 'GR', 'SR', 'R', 'N'),
    'SR': ('SR', 'R', 'N', 'UR', 'UR_ANCIENT'),
    'R': ('R', 'N', 'SR', 'UR', 'UR_ANCIENT'),
    'N': ('N', 'R', 'SR', 'UR', 'UR_ANCIENT'),
}


def fetch_owned_card_counts(cur, account_id):
    """Return {card_id: owned_count} for account_id from user_cards."""
    if not account_id:
        return {}
    cur.execute("SELECT card_id, count FROM user_cards WHERE account_id = %s", (account_id,))
    return {int(r['card_id']): int(r['count'] or 0) for r in cur.fetchall()}


def get_effective_copy_cap(cid, max_copies=3, max_counts_map=None):
    """Return max allowed copies for UR/GR lottery drops, clamped to positive DB max_count."""
    if max_counts_map and cid in max_counts_map:
        mc = int(max_counts_map[cid] or 0)
        if mc > 0:
            return min(max_copies, mc)
    return max_copies


def is_ur_capped(cid, running_counts, cards_map, max_ur_copies=3, max_counts_map=None):
    """Return True if cid is a UR, GR, or HR card whose owned/batch count reached its ownership cap."""
    cobj = cards_map.get(cid)
    if not cobj or cobj.get('quality') not in ('UR', 'GR', 'HR'):
        return False
    return running_counts.get(cid, 0) >= get_effective_copy_cap(cid, max_ur_copies, max_counts_map)


def has_eligible_in_pool(pool, running_counts, cards_map, max_ur_copies=3, max_counts_map=None):
    """Return True if pool contains at least one card valid in cards_map below copy cap."""
    if not pool:
        return False
    return any(
        (cid in cards_map) and (not is_ur_capped(cid, running_counts, cards_map, max_ur_copies, max_counts_map))
        for cid in pool
    )


def pick_eligible_from_pools(candidate_pools, running_counts, cards_map, rng=None, max_ur_copies=3, max_counts_map=None):
    """Pick a random card ID from the first candidate pool containing non-capped UR/GR (or non-UR/GR) cards."""
    chooser = (rng or random).choice
    for pool in candidate_pools:
        if not pool:
            continue
        eligible = [
            cid for cid in pool
            if (cid in cards_map) and (not is_ur_capped(cid, running_counts, cards_map, max_ur_copies, max_counts_map))
        ]
        if eligible:
            return chooser(eligible)
    return None


def pick_fairy_non_ur_fallback(sr_pool, r_pool, n_pool, rng=None):
    """Fallback non-UR roll for Fairy Hero packs when all URs are already capped."""
    rand_mod = rng or random
    if sr_pool and rand_mod.random() < 0.20:
        return 'SR', rand_mod.choice(sr_pool)
    if r_pool and (not n_pool or rand_mod.random() < 0.60):
        return 'R', rand_mod.choice(r_pool)
    if n_pool:
        return 'N', rand_mod.choice(n_pool)
    if sr_pool:
        return 'SR', rand_mod.choice(sr_pool)
    return None, None


def pick_gr_card(gr_pool, running_counts, cards_map, max_counts_map=None, rng=None):
    """Pick an eligible GR card below copy cap from gr_pool, or any valid GR card in gr_pool once all GRs hit cap."""
    valid_gr = [cid for cid in (gr_pool or []) if cid in cards_map]
    if not valid_gr:
        return None
    picked_cid = pick_eligible_from_pools([valid_gr], running_counts, cards_map, rng=rng, max_counts_map=max_counts_map)
    if picked_cid is not None:
        return picked_cid
    return (rng or random).choice(valid_gr)


def pick_fairy_ur_or_gr(ur_pool, gr_pool, sr_pool, r_pool, n_pool, running_counts, cards_map, max_counts_map=None, rng=None):
    """Pick an eligible UR card; once all pack URs reach their copy cap (x3), guarantee a GR card from gr_pool if available."""
    picked_cid = pick_eligible_from_pools([ur_pool], running_counts, cards_map, rng=rng, max_counts_map=max_counts_map)
    if picked_cid is not None:
        return 'UR', picked_cid
    gr_cid = pick_gr_card(gr_pool, running_counts, cards_map, max_counts_map=max_counts_map, rng=rng)
    if gr_cid is not None:
        return 'GR', gr_cid
    target_quality, picked_cid = pick_fairy_non_ur_fallback(sr_pool, r_pool, n_pool, rng=rng)
    if picked_cid is not None:
        return target_quality, picked_cid
    if ur_pool:
        return 'UR', (rng or random).choice(ur_pool)
    return None, None


def pick_fairy_gr_or_fallback(gr_pool, ur_pool, sr_pool, r_pool, n_pool, running_counts, cards_map, max_counts_map=None, rng=None):
    """Pick an eligible GR card below copy cap, downgrading cleanly to UR or SR/R/N when all GRs are maxed."""
    picked_cid = pick_eligible_from_pools([gr_pool], running_counts, cards_map, rng=rng, max_counts_map=max_counts_map)
    if picked_cid is not None:
        return 'GR', picked_cid
    picked_cid = pick_eligible_from_pools([ur_pool], running_counts, cards_map, rng=rng, max_counts_map=max_counts_map)
    if picked_cid is not None:
        return 'UR', picked_cid
    target_quality, picked_cid = pick_fairy_non_ur_fallback(sr_pool, r_pool, n_pool, rng=rng)
    if picked_cid is not None:
        return target_quality, picked_cid
    return None, None


def parse_buy_package_request(raw_count, pack_count=None):
    """Decode /api/buy_package count and optional pack_count into (packs, total_cards)."""
    explicit_packs = int(pack_count) if pack_count is not None and str(pack_count).lstrip('-').isdigit() else 0
    if explicit_packs > 0:
        packs = explicit_packs
        return packs, packs * 3

    count_val = int(raw_count) if raw_count is not None and str(raw_count).lstrip('-').isdigit() else 1
    if count_val >= 10000:
        packs = max(1, count_val % 100)
        return packs, packs * 3
    if count_val in (1, 10, 50, 250):
        packs = count_val
        return packs, packs * 3

    total_cards = max(3, count_val)
    packs = max(1, total_cards // 3)
    return packs, total_cards


def compute_package_gold_cost(packs, is_rare_or_extra):
    """Compute server gold price for a pack count (1, 10, 50, 250, ...)."""
    packs = max(1, int(packs))
    unit = 600 if is_rare_or_extra else 500
    bulk10 = 6000 if is_rare_or_extra else 4500
    bulk50 = 28500 if is_rare_or_extra else 22500
    if packs >= 250:
        return bulk50 * (packs // 50) + unit * (packs % 50)
    if packs >= 50:
        return bulk50
    if packs >= 10:
        return bulk10
    return unit * packs


def compute_fairy_hero_ur_target(packs, total_cards, rng=None):
    """Scale guaranteed UR draws proportionally across 50-pack batches (1-2 UR per 50 packs)."""
    rand_mod = rng or random
    batches = max(1, int(packs) // 50)
    target = sum(rand_mod.choice((1, 2)) for _ in range(batches))
    return min(int(total_cards), target)


FAIRY_HERO_R_POOL = (10034, 10036, 10037, 10041, 10049, 10055, 10077, 10083, 10088, 20004)
FAIRY_HERO_N_POOL = (10001, 10004, 10006, 10018, 10020)
_LUA_QUALITY_MAP = {1: 'N', 2: 'R', 3: 'SR', 4: 'UR', 5: 'GR', 6: 'HR'}

# Canonical pools shared by both shop and web servers so series drops stay aligned.
FAIRY_HERO_SERIES_DEFS = (
    {
        'pkg_range': (226001, 226050),
        'alias_ids': (6,),
        'series_name': '7 Viên Bi Rồng',
        'gr_pool': (21166, 21171, 40779),
        'ur_pool': (12358, 12359, 12360, 12363, 12364, 12365, 12366, 21165, 21167, 21168, 21169, 21170, 40767, 40768, 40769, 40770, 40771, 40774, 40780),
        'sr_pool': (12361, 40775),
    },
    {
        'pkg_range': (227001, 227050),
        'alias_ids': (7,),
        'series_name': 'Liên Quân',
        'gr_pool': (40781, 12394),
        'ur_pool': (12382, 12383, 12384, 12385, 12386, 12387, 12388, 12393, 40782, 21174, 21175, 21204, 30606),
        'sr_pool': (),
    },
    {
        'pkg_range': (228001, 228050),
        'alias_ids': (8,),
        'series_name': 'Mê Cung Labrynth',
        'gr_pool': (12381,),
        'ur_pool': (12371, 12372, 12373, 12374, 12375, 12376, 12377, 12378, 12379, 12380, 21172, 21173, 30598, 30599, 30600, 30601, 30602, 30603, 30604, 30605),
        'sr_pool': (),
    },
    {
        'pkg_range': (229001, 229050),
        'alias_ids': (),
        'series_name': 'Sát Quỷ Đoàn',
        'gr_pool': (),
        'ur_pool': (12395, 12397, 12398, 12399, 12400, 12401, 12402, 12403, 12404, 12405, 12406, 21180, 21181, 21182, 30608, 40784, 40785, 40786, 40787, 40788),
        'sr_pool': (12396,),
    },
    {
        'pkg_range': (231001, 231050),
        'alias_ids': (),
        'series_name': 'Fairy Tail',
        'gr_pool': (40803, 21191, 40823),
        'ur_pool': (12420, 12421, 12422, 12423, 12424, 12425, 12426, 12427, 12428, 12429, 12430, 12431, 40798, 40799, 40800, 40801, 40802, 40804, 40819, 40820, 40824, 21188, 21189, 21190, 21192, 21193, 30610, 30611, 30612),
        'sr_pool': (),
    },
    {
        'pkg_range': (232001, 232050),
        'alias_ids': (),
        'series_name': 'Tenpai Dragon',
        'gr_pool': (40808,),
        'ur_pool': (12432, 12433, 12434, 12435, 40807, 40809, 21194, 21195, 21196, 30613),
        'sr_pool': (),
    },
    {
        'pkg_range': (233001, 233050),
        'alias_ids': (),
        'series_name': 'Plant vs Zombie',
        'gr_pool': (12440, 12446),
        'ur_pool': (12390, 12391, 12392, 12439, 12441, 12442, 40783, 40812, 40813, 40814, 40815, 40816, 40817, 40818, 21177, 21178, 21201, 21202, 30607, 30616, 30617),
        'sr_pool': (12389, 21176, 21203, 30618),
    },
    {
        'pkg_range': (234001, 234050),
        'alias_ids': (),
        'series_name': 'Giới hạn 1',
        'gr_pool': (12450,),
        'ur_pool': (12367, 12368, 12369, 12370, 12409, 12410, 30619, 12444, 12447, 12448, 12449, 40821, 40822),
        'sr_pool': (),
    },
    {
        'pkg_range': (236001, 236050),
        'alias_ids': (),
        'series_name': 'Đại Cổ sinh',
        'gr_pool': (40838,),
        'ur_pool': (21215, 30624, 30625, 30626, 30627, 30628, 30629, 30630, 30631, 40834, 40835, 40836, 40837),
        'sr_pool': (),
    },
    {
        'pkg_range': (235001, 235050),
        'alias_ids': (),
        'series_name': 'Maliss',
        'gr_pool': (30623, 40830),
        'ur_pool': (12454, 12455, 12456, 12457, 40827, 40828, 40829, 21212, 21213, 30620, 30621, 30622),
        'sr_pool': (),
    },
    {
        'pkg_range': (230001, 230050),
        'alias_ids': (),
        'series_name': 'One Piece',
        'gr_pool': (12415, 40793, 40794, 40795, 40796, 40797),
        'ur_pool': (12411, 12412, 12413, 12414, 12416, 12417, 12418, 12419, 21183, 21184, 21185, 21186, 21187, 30609, 40789, 40790, 40791, 40792),
        'sr_pool': (),
    },
    {
        'pkg_range': (225001, 225050),
        'alias_ids': (5,),
        'series_name': 'Thiên Không Hoàng',
        'gr_pool': (40766,),
        'ur_pool': (12349, 12350, 12351, 12352, 12353, 12354, 12355, 12356, 21151, 21152, 21153, 21155, 21156, 21157, 21158, 21159, 21160, 21161, 21162, 21163, 21164, 40755, 40756, 40758, 40759, 40760, 40761, 40762, 40763, 40764, 40765),
        'sr_pool': (21154, 40757),
    },
    {
        'pkg_range': (224001, 224050),
        'alias_ids': (4,),
        'series_name': 'Minecraft',
        'gr_pool': (12339, 40753),
        'ur_pool': (12337, 12338, 12340, 12341, 12342, 12343, 12344, 12345, 12346, 12347, 12348, 21148, 21149, 21150, 21199, 21200, 30596, 30597, 40747, 40748, 40749, 40750, 40751, 40752, 40754, 40811),
        'sr_pool': (),
    },
    {
        'pkg_range': (223001, 223050),
        'alias_ids': (3,),
        'series_name': 'Hiệp sĩ mặt nạ',
        'gr_pool': (40739,),
        'ur_pool': (12331, 12332, 12333, 12334, 12335, 21143, 21144, 21147, 40734, 40735, 40737, 40738, 40740, 40741),
        'sr_pool': (),
    },
    {
        'pkg_range': (222001, 222050),
        'alias_ids': (2,),
        'series_name': 'Tiên Nghịch',
        'gr_pool': (40730, 40810, 21198, 30615),
        'ur_pool': (12322, 12323, 12324, 12325, 12326, 12327, 12328, 12329, 12436, 12438, 21141, 21134, 40732, 21142, 40733, 21197, 30614, 40833, 12460, 21214, 30633),
        'sr_pool': (12461,),
    },
    {
        'pkg_range': (221001, 221050),
        'alias_ids': (1,),
        'series_name': 'Tru Tiên',
        'gr_pool': (12316, 12320, 21139),
        'ur_pool': (12314, 12315, 12317, 12318, 12319, 21135, 21136, 21137, 21138, 30244, 12321, 30593, 40728),
        'sr_pool': (),
    },
)


def _to_series_pools(entry):
    return {
        'series_name': entry['series_name'],
        'gr_pool': list(entry['gr_pool']),
        'ur_pool': list(entry['ur_pool']),
        'sr_pool': list(entry['sr_pool']),
        'r_pool': list(FAIRY_HERO_R_POOL),
        'n_pool': list(FAIRY_HERO_N_POOL),
    }


def resolve_fairy_hero_series(pkg_num, fairy_hero_cards_map=None):
    """Return canonical Fairy Hero pool dict for pkg_num, or None if not a Fairy Hero pack."""
    for entry in FAIRY_HERO_SERIES_DEFS:
        lo, hi = entry['pkg_range']
        if (lo <= pkg_num <= hi) or (pkg_num in entry['alias_ids']):
            return _to_series_pools(entry)
    if fairy_hero_cards_map and (pkg_num in fairy_hero_cards_map):
        return _to_series_pools(FAIRY_HERO_SERIES_DEFS[-1])
    return None


def _get_fairy_hero_card_qualities():
    """Return {card_id: quality} derived from FAIRY_HERO_SERIES_DEFS."""
    qmap = {}
    for cid in FAIRY_HERO_N_POOL:
        qmap[cid] = 'N'
    for cid in FAIRY_HERO_R_POOL:
        qmap[cid] = 'R'
    for entry in FAIRY_HERO_SERIES_DEFS:
        for cid in entry['sr_pool']:
            qmap[cid] = 'SR'
        for cid in entry['ur_pool']:
            qmap[cid] = 'UR'
        for cid in entry['gr_pool']:
            qmap[cid] = 'GR'
    return qmap


def _parse_lua_card_metadata(base_dir):
    """Extract {cid: {'id', 'name', 'quality', 'max_count'}} from Lua data and h5_patch.lua."""
    sid_map = {}
    for rel in ('web/data/sid.lua', 'web/data/sid_en.lua', 'web/src/h5_patch.lua'):
        path = os.path.join(base_dir, rel)
        if not os.path.isfile(path):
            continue
        with open(path, 'r', encoding='utf-8', errors='replace') as f:
            txt = f.read()
        for m in re.finditer(r'\[(\d+)\]\s*=\s*"([^"\n]*)"', txt):
            sid_map[int(m.group(1))] = m.group(2)

    parsed = {}
    for rel in ('web/data/monster.lua', 'web/data/magic.lua', 'web/data/trap.lua', 'web/data/rare.lua'):
        path = os.path.join(base_dir, rel)
        if not os.path.isfile(path):
            continue
        with open(path, 'r', encoding='utf-8', errors='replace') as f:
            for line in f:
                m = re.match(r'\s*\[(\d+)\]\s*=\s*\{(.*)', line)
                if not m:
                    continue
                cid = int(m.group(1))
                body = m.group(2)
                ns = re.search(r'_nameSid\s*=\s*(\d+)', body)
                qm = re.search(r'_quality\s*=\s*(\d+)', body)
                mc = re.search(r'_maxCount\s*=\s*(\d+)', body)
                parsed[cid] = {
                    'id': cid,
                    'name': sid_map.get(int(ns.group(1)), f'Card {cid}') if ns else f'Card {cid}',
                    'quality': _LUA_QUALITY_MAP.get(int(qm.group(1)), 'N') if qm else 'N',
                    'max_count': int(mc.group(1)) if mc else 3,
                }

    patch_path = os.path.join(base_dir, 'web/src/h5_patch.lua')
    if os.path.isfile(patch_path):
        with open(patch_path, 'r', encoding='utf-8', errors='replace') as f:
            patch_txt = f.read()
        for m in re.finditer(r'Data\._(?:monsterInfo|magicInfo|trapInfo|rareInfo)\[(\d+)\]\s*=\s*\{(.*?)\n\s*\}', patch_txt, re.S):
            cid = int(m.group(1))
            body = m.group(2)
            ns = re.search(r'_nameSid\s*=\s*(\d+)', body)
            qm = re.search(r'_quality\s*=\s*(\d+)', body)
            mc = re.search(r'_maxCount\s*=\s*(\d+)', body)
            cur = parsed.get(cid, {'id': cid, 'name': f'Card {cid}', 'quality': 'N', 'max_count': 3})
            if ns:
                cur['name'] = sid_map.get(int(ns.group(1)), cur['name'])
            if qm:
                cur['quality'] = _LUA_QUALITY_MAP.get(int(qm.group(1)), cur['quality'])
            if mc:
                cur['max_count'] = int(mc.group(1))
            parsed[cid] = cur
    return parsed


def supplement_cards_map_from_lua(base_dir, cards_map, cards_by_quality, sr_and_below, max_counts_map, extra_ids=None):
    """Fill any Fairy Hero or pack card IDs missing from DB using Lua card definitions."""
    pool_qualities = _get_fairy_hero_card_qualities()
    target_ids = set(pool_qualities.keys())
    for shop_items in _SPECIAL_FIXED_BY_SHOP.values():
        for cid, _, _ in shop_items.values():
            target_ids.add(int(cid))
    if extra_ids:
        target_ids.update(int(x) for x in extra_ids)
    missing = [cid for cid in target_ids if cid not in cards_map]
    if not missing:
        return 0

    lua_meta = _parse_lua_card_metadata(base_dir)
    added = 0
    for cid in missing:
        meta = lua_meta.get(cid)
        if not meta and cid not in pool_qualities:
            continue
        cq = pool_qualities.get(cid) or (meta['quality'] if meta else 'N')
        cname = meta['name'] if meta else f'Card {cid}'
        cobj = {'id': cid, 'name': cname, 'quality': cq}
        cards_map[cid] = cobj
        max_counts_map.setdefault(cid, meta['max_count'] if meta else 3)
        bucket = cards_by_quality.get(cq, cards_by_quality['N'])
        bucket.append(cobj)
        if cq in ('SR', 'R', 'N'):
            sr_and_below.append(cobj)
        added += 1
    return added


# =========================================================================
# SERVER 2 (CLASSIC FULL-CARD SERVER) SHARED CATALOG & DB HELPERS
# =========================================================================

SERVER_2_ID = 2

S2_CARD_RANGES = (
    (10001, 11904),  # Monsters
    (20001, 20917),  # Spells
    (30001, 30489),  # Traps
    (40001, 40524),  # Extra
)

# Non-collectible tokens / forbidden placeholders inside S2 numeric ranges
S2_FORBIDDEN_CARD_IDS = frozenset((
    10089, 11309, 11753,
    20233, 20236, 20525,
    20804, 20805, 20806, 20807, 20808, 20809, 20810,
    20841, 20842, 20843, 20844, 20845,
    20961, 20962, 20963, 20964, 20965,
    20981, 20982, 20983, 20984, 20985,
    30439,
))

# GR (and HR) cards inside S2 numeric ranges are excluded from Server 2 ("không dùng bài gr")
S2_GR_CARD_IDS = frozenset((
    # Monsters (27)
    10270, 10293, 10304, 10305, 10306, 10307, 10308, 10407, 10446, 10639,
    10763, 10790, 10895, 10896, 10902, 10967, 10969, 11083, 11145, 11225,
    11308, 11338, 11365, 11513, 11662, 11695, 11853,
    # Spells (12)
    20142, 20233, 20352, 20549, 20551, 20552, 20566, 20641, 20711, 20742, 20778, 20779,
    # Traps (1)
    30383,
    # Extra (2)
    40250, 40336,
))

S2_DYNAMIC_EXCLUDED_IDS = set()

S2_STARTER_MAIN_CARDS = (
    10001, 10002, 10003, 10004, 10005, 10006, 10007, 10008, 10009, 10010,
    10011, 10012, 10013, 10014, 10015, 10016, 10017, 10018, 10019, 10020,
    20001, 20002, 20003, 20004, 20005, 20006, 20007, 20008, 20009, 20010,
    30001, 30002, 30003, 30004, 30005, 30006, 30007, 30008, 30009, 30010,
)
S2_STARTER_EXTRA_CARDS = (40001, 40002, 40004, 40005, 40006)


def normalize_server_id(raw_server_id):
    """Normalize arbitrary server_id input into canonical 1 (S1) or 2 (S2)."""
    try:
        sid = int(str(raw_server_id or 1).strip())
    except (ValueError, TypeError):
        sid = 1
    return SERVER_2_ID if sid == SERVER_2_ID else 1


def is_s2_allowed_card_id(card_id, max_counts_map=None):
    """Return True iff card_id is within S2 classic ranges, not GR/forbidden/0-limit."""
    try:
        cid = int(card_id)
    except (ValueError, TypeError):
        return False
    if cid in S2_FORBIDDEN_CARD_IDS or cid in S2_GR_CARD_IDS or cid in S2_DYNAMIC_EXCLUDED_IDS:
        return False
    in_range = any(lo <= cid <= hi for lo, hi in S2_CARD_RANGES)
    if not in_range:
        return False
    if max_counts_map and cid in max_counts_map:
        try:
            if int(max_counts_map[cid]) <= 0:
                return False
        except (ValueError, TypeError):
            pass
    return True


def filter_s2_cards(card_ids, max_counts_map=None):
    """Keep only S2-allowed card IDs as integers in order."""
    out = []
    for raw_c in (card_ids or ()):
        try:
            cid = int(raw_c)
        except (ValueError, TypeError):
            continue
        if is_s2_allowed_card_id(cid, max_counts_map):
            out.append(cid)
    return out


def init_s2_database_and_catalog(s1_db_config, s2_db_config, pymysql_mod, max_counts_map=None):
    """Create yugioh_game_s2 database/tables idempotently and sync classic card catalog.

    Returns a list of (card_id, grant_count) pairs for all allowed S2 cards.
    """
    s1_db = s1_db_config['database']
    s2_db = s2_db_config['database']
    root_cfg = {
        k: v for k, v in s1_db_config.items()
        if k not in ('database',)
    }
    conn = pymysql_mod.connect(**root_cfg, cursorclass=pymysql_mod.cursors.DictCursor)
    try:
        conn.autocommit(True)
        with conn.cursor() as cur:
            cur.execute(
                f"CREATE DATABASE IF NOT EXISTS `{s2_db}` "
                "CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
            )
            cur.execute(f"USE `{s2_db}`")

            # Card catalog tables cloned from S1 schema
            for tbl in ('card_monsters', 'card_spells', 'card_traps', 'card_extra'):
                cur.execute(f"CREATE TABLE IF NOT EXISTS `{s2_db}`.`{tbl}` LIKE `{s1_db}`.`{tbl}`")

            # Isolated player data tables (account_id references shared yugioh_game.accounts)
            cur.execute("""
                CREATE TABLE IF NOT EXISTS `user_cards` (
                    `id` INT NOT NULL AUTO_INCREMENT,
                    `account_id` INT NOT NULL,
                    `card_id` INT NOT NULL,
                    `count` INT NOT NULL DEFAULT 1,
                    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    PRIMARY KEY (`id`),
                    UNIQUE KEY `uk_acc_card` (`account_id`, `card_id`),
                    KEY `idx_acc` (`account_id`),
                    KEY `idx_card` (`card_id`)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
            """)
            cur.execute("""
                CREATE TABLE IF NOT EXISTS `user_decks` (
                    `id` INT NOT NULL AUTO_INCREMENT,
                    `account_id` INT NOT NULL,
                    `deck_slot` INT NOT NULL DEFAULT 1,
                    `deck_name` VARCHAR(100) NOT NULL DEFAULT 'Bộ Bài Cổ Điển',
                    `cards` LONGTEXT NOT NULL,
                    `extra_cards` LONGTEXT DEFAULT NULL,
                    `is_active` TINYINT NOT NULL DEFAULT 0,
                    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                    PRIMARY KEY (`id`),
                    UNIQUE KEY `uq_acc_slot` (`account_id`, `deck_slot`),
                    KEY `idx_acc` (`account_id`)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
            """)
            cur.execute("""
                CREATE TABLE IF NOT EXISTS `user_levels` (
                    `account_id` INT NOT NULL,
                    `difficulty` INT NOT NULL,
                    `cur_level` INT NOT NULL DEFAULT 10101,
                    `max_level` INT NOT NULL DEFAULT 10101,
                    PRIMARY KEY (`account_id`, `difficulty`)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
            """)
            cur.execute("""
                CREATE TABLE IF NOT EXISTS `user_expedition_state` (
                    `account_id` INT NOT NULL,
                    `period_key` VARCHAR(32) NOT NULL DEFAULT '',
                    `defeated_ids` TEXT DEFAULT NULL,
                    `lottery_power` INT NOT NULL DEFAULT 0,
                    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                    PRIMARY KEY (`account_id`)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
            """)
            cur.execute("""
                CREATE TABLE IF NOT EXISTS `match_replays` (
                    `id` INT NOT NULL AUTO_INCREMENT,
                    `replay_id` VARCHAR(64) NOT NULL,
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
                    UNIQUE KEY `replay_id` (`replay_id`),
                    KEY `acc_idx` (`account_id`),
                    KEY `rep_idx` (`replay_id`),
                    KEY `idx_acc_btype` (`account_id`, `battle_type`)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
            """)
            cur.execute("""
                CREATE TABLE IF NOT EXISTS `match_replay_reactions` (
                    `replay_id` VARCHAR(64) NOT NULL,
                    `account_id` INT NOT NULL,
                    `reaction_type` TINYINT NOT NULL DEFAULT 1,
                    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    PRIMARY KEY (`replay_id`, `account_id`, `reaction_type`),
                    KEY `rep_react_idx` (`replay_id`)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
            """)

            # Collect all GR/HR quality cards from S1 DB so S2 excludes them everywhere
            S2_DYNAMIC_EXCLUDED_IDS.clear()
            for q_tbl in ('card_monsters', 'card_spells', 'card_traps', 'card_extra'):
                cur.execute(
                    f"SELECT id FROM `{s1_db}`.`{q_tbl}` WHERE UPPER(COALESCE(quality, '')) IN ('GR', 'HR')"
                )
                for qrow in cur.fetchall():
                    try:
                        S2_DYNAMIC_EXCLUDED_IDS.add(int(qrow['id']))
                    except (ValueError, TypeError, KeyError):
                        pass

            # Sync S2 allowed card catalog from S1 DB (strict numeric bounds & exclusions, no GR/HR)
            all_excluded = S2_FORBIDDEN_CARD_IDS | S2_GR_CARD_IDS | S2_DYNAMIC_EXCLUDED_IDS
            forb_sql = ','.join(str(int(x)) for x in sorted(all_excluded))
            sync_specs = [
                ('card_monsters', S2_CARD_RANGES[0][0], S2_CARD_RANGES[0][1], True),
                ('card_spells', S2_CARD_RANGES[1][0], S2_CARD_RANGES[1][1], True),
                ('card_traps', S2_CARD_RANGES[2][0], S2_CARD_RANGES[2][1], True),
                ('card_extra', S2_CARD_RANGES[3][0], S2_CARD_RANGES[3][1], False),
            ]
            for tbl, lo, hi, has_max in sync_specs:
                max_filter = " AND max_count > 0" if has_max else ""
                cur.execute(
                    f"DELETE FROM `{s2_db}`.`{tbl}` WHERE id < %s OR id > %s OR id IN ({forb_sql}) "
                    + "OR UPPER(COALESCE(quality, '')) IN ('GR', 'HR')"
                    + (" OR max_count <= 0" if has_max else ""),
                    (lo, hi),
                )
                cur.execute(
                    f"REPLACE INTO `{s2_db}`.`{tbl}` "
                    f"SELECT * FROM `{s1_db}`.`{tbl}` "
                    f"WHERE id BETWEEN %s AND %s AND id NOT IN ({forb_sql}) "
                    f"AND UPPER(COALESCE(quality, '')) NOT IN ('GR', 'HR'){max_filter}",
                    (lo, hi),
                )

            # Prune any existing user_cards and user_decks in S2 that fall outside rules (incl. GR cards)
            range_conds = " OR ".join(f"(card_id BETWEEN {int(lo)} AND {int(hi)})" for lo, hi in S2_CARD_RANGES)
            cur.execute(
                f"DELETE FROM `{s2_db}`.`user_cards` WHERE NOT ({range_conds}) OR card_id IN ({forb_sql})"
            )

            cur.execute(f"SELECT id, cards, extra_cards FROM `{s2_db}`.`user_decks`")
            for drow in cur.fetchall():
                try:
                    raw_cards = json.loads(drow.get('cards') or '[]')
                except Exception:
                    raw_cards = []
                try:
                    raw_extra = json.loads(drow.get('extra_cards') or '[]')
                except Exception:
                    raw_extra = []
                clean_cards = filter_s2_cards(raw_cards, max_counts_map)
                clean_extra = filter_s2_cards(raw_extra, max_counts_map)
                if clean_cards != raw_cards or clean_extra != raw_extra:
                    cur.execute(
                        f"UPDATE `{s2_db}`.`user_decks` SET cards = %s, extra_cards = %s WHERE id = %s",
                        (json.dumps(clean_cards), json.dumps(clean_extra), drow['id']),
                    )

            cur.execute(f"""
                SELECT id, max_count FROM (
                    SELECT id, max_count FROM `{s2_db}`.`card_monsters`
                    UNION ALL SELECT id, max_count FROM `{s2_db}`.`card_spells`
                    UNION ALL SELECT id, max_count FROM `{s2_db}`.`card_traps`
                    UNION ALL SELECT id, 3 AS max_count FROM `{s2_db}`.`card_extra`
                ) AS s2_cards
                ORDER BY id ASC
            """)
            grants = []
            for row in cur.fetchall():
                cid = int(row['id'])
                if not is_s2_allowed_card_id(cid, max_counts_map):
                    continue
                cnt = int(row.get('max_count') or 3)
                if max_counts_map and cid in max_counts_map:
                    cnt = min(cnt, int(max_counts_map[cid]))
                cnt = max(1, min(3, cnt))
                grants.append((cid, cnt))
            return grants
    finally:
        conn.close()

