"""Shared shop catalog loading, mtime reload, scoped product resolution, and gift card parsing."""

import json
import os
import random
import re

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
        15: (12330, 7000, 3),
        16: (12336, 50000, 3),
        17: (40745, 20000, 3),
        24: (12367, 5000, 3),
        25: (21179, 5000, 3),
        26: (12407, 50000, 3),
        27: (40750, 500, 3),
        28: (12443, 100000, 3),
        29: (12444, 100000, 3),
        30: (12445, 100000, 3),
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

    pool = all_shop_products.get(shop_type, {})
    if prod_id > 0 and prod_id in pool:
        pinfo = pool[prod_id]
        cid = int(pinfo.get('cardId', 0) or pinfo.get('infoId', 0))
        c_cost = int(pinfo.get('cost', 0) or pinfo.get('price', 0))
        c_type = _parse_res_type(pinfo.get('resType', 1))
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
    """Return True if cid is a UR or GR card whose owned/batch count reached its ownership cap."""
    cobj = cards_map.get(cid)
    if not cobj or cobj.get('quality') not in ('UR', 'GR'):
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
