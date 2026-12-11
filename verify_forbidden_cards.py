import json
import sys
sys.stdout.reconfigure(encoding='utf-8')

forbidden_cids = {
    20841, 20842, 20843, 20844, 20845, # Mắt Đỏ-Chiến Đao I..V
    20961, 20962, 20963, 20964, 20965, # Lưỡi Thần Nộ I..V
    20981, 20982, 20983, 20984, 20985, # Kiếm Diệt Chủng I..V
    20525,                              # Kỵ Binh·Kỵ Sĩ Rồng Quyền Trượng II
    20804, 20805, 20806, 20807, 20808, 20809, 20810, # Substitute Crystal Beast spells
    30439, 11309,
    20233,                              # Cú Đấm Thần Thánh
    20236,                              # Trao Đổi Linh Hồn
    11753,                              # Token Link
    40805,                              # Long Vương - Acnologia (Limited - Không mở bán)
    40806,                              # Hắc Pháp Sư - Zeref (Limited - Không mở bán)
    12458,                              # Nguyệt tinh Long (Độc quyền Hphuc - Không mở bán)
    40831,                              # Selene (Độc quyền Hphuc - Không mở bán)
    12459,                              # Quang Minh Valentine - D4C (Độc quyền LGBT - Không mở bán)
    40832,                              # Natsu Dragneel Fire Fury (Shop Linh Thạch Cao Cấp - Không mở gói)
    40839,                              # Erza Ataraxia (Độc quyền vulapro5 & shiuliuliu - Không mở bán)
    30632,                              # Bức tranh kiếm thần (Độc quyền shiuliuliu - Hiện tại chưa mở bán)
    12470,                              # Tô Mặc Già (Độc quyền shiuliuliu - Hiện tại chưa mở bán)
    12471,                              # Lão điếc (Độc quyền shiuliuliu x3 - Hiện tại chưa mở bán)
    12472,                              # Token Mục Thần Ký (Triệu hồi bởi Lão điếc)
    12437,                              # Token Tiên Nghịch (Forbidden)
    12473,                              # Lý Mộ Uyển - Tân nương (Độc quyền Bảo Ngọc - Không mở bán)
    40840,                              # Thanh sương (Độc quyền Bảo Ngọc - Không mở bán)
    40841,                              # Hồng Điệp - chuyển thế (Độc quyền Bảo Ngọc - Không mở bán)
    12474,                              # Diêu tích tuyết (Độc quyền Bảo Ngọc - Không mở bán)
    40842,                              # Vương Lâm - Tán ma (Độc quyền Bảo Ngọc - Không mở bán)
    40843,                              # Tiên đế Bạch Phàm (Độc quyền Bảo Ngọc - Không mở bán)
    40844,                              # Thiên vận tử (Độc quyền Bảo Ngọc - Không mở bán)
    12475,                              # Token Tát Đậu Thành Binh (Triệu hồi bởi Tiên đế Bạch Phàm)
    30634,                              # Đấu đạo niệm (Độc quyền Bảo Ngọc - Không mở bán)
    40845,                              # TrickStar-Rhyder (Độc quyền TuongDuy - Không mở bán)
    40846,                              # TrickStar-Phuong Amecica Cheese (Độc quyền TuongDuy - Không mở bán)
    40847,                              # TrickStar-chây chín bẩy (Độc quyền TuongDuy - Không mở bán)
    40848,                              # TrickStar-Rô Sè (Độc quyền TuongDuy - Không mở bán)
    40849,                              # Es Karmael (Độc quyền Linh Nhi - Không mở bán)
    21216,                              # ES - Betrayal (Độc quyền Linh Nhi - Không mở bán)
    12476,                              # Es - Stella-Chan (Độc quyền Linh Nhi - Không mở bán)
    40850,                              # TrickStar-The Shorekeeper (Độc quyền TuongDuy - Không mở bán)
    40851,                              # TrickStar-Thanh Tiêu (Độc quyền TuongDuy - Không mở bán)
    40852,                              # TrickStar-cantarella (Độc quyền TuongDuy - Không mở bán)
    40853,                              # ES-Dân chủ (Độc quyền Linh Nhi - Không mở bán)
    40854,                              # ES-Chị chị em em (Độc quyền Linh Nhi - Không mở bán)
}

files = ['char_cards_map.json', 'liya_cards_map.json', 'extra_cards_map.json', 'expansion_cards_map.json', 'fairy_hero_cards_map.json']
violations = []
for fn in files:
    with open(fn, 'r', encoding='utf-8') as f:
        data = json.load(f)
    for k, cids in data.items():
        for cid in cids:
            if cid in forbidden_cids:
                violations.append((fn, k, cid))

import shop_catalog_helper
for sdef in shop_catalog_helper.FAIRY_HERO_SERIES_DEFS:
    for pool_name in ('gr_pool', 'ur_pool', 'sr_pool'):
        for cid in sdef.get(pool_name, ()):
            if cid in forbidden_cids:
                violations.append(('shop_catalog_helper.FAIRY_HERO_SERIES_DEFS', sdef['series_name'], pool_name, cid))

with open('pack_quality_distribution.json', 'r', encoding='utf-8') as f:
    qmap = json.load(f)
for k, qdata in qmap.items():
    for qk in ['GR', 'UR_ANCIENT', 'UR', 'SR', 'R', 'N']:
        for cid in qdata[qk]:
            if cid in forbidden_cids:
                violations.append(('pack_quality_distribution', k, qk, cid))

all_shop_products = {}
for stype, fname in shop_catalog_helper.SHOP_DATA_FILE_MAP.items():
    p = shop_catalog_helper.parse_lua_products(f'web/data/{fname}')
    all_shop_products[stype] = p
    for pid, pinfo in p.items():
        cid = int(pinfo.get('cardId', 0) or pinfo.get('infoId', 0) or 0)
        if cid in shop_catalog_helper.LIMITED_NON_PACK_CARD_IDS:
            violations.append((f'web/data/{fname}', stype, pid, cid))

with open('fixed_depot_prices.json', 'r', encoding='utf-8') as f:
    raw_fixed = json.load(f)
fixed_depot_prices = {int(k): int(v) for k, v in raw_fixed.items()}
for cid in fixed_depot_prices:
    if cid in shop_catalog_helper.LIMITED_NON_PACK_CARD_IDS:
        violations.append(('fixed_depot_prices.json', cid))

for stype, overrides in shop_catalog_helper._SPECIAL_FIXED_BY_SHOP.items():
    for pid, entry in overrides.items():
        if entry[0] in shop_catalog_helper.LIMITED_NON_PACK_CARD_IDS:
            violations.append(('shop_catalog_helper._SPECIAL_FIXED_BY_SHOP', stype, pid, entry[0]))

for cid in shop_catalog_helper._BASE_SPECIAL_CARD_PRICES:
    if cid in shop_catalog_helper.LIMITED_NON_PACK_CARD_IDS:
        violations.append(('shop_catalog_helper._BASE_SPECIAL_CARD_PRICES', cid))

tien_nghich_exclusives = (12437, 12473, 12474, 12475, 40840, 40841, 40842, 40843, 40844, 30634, 40845, 40846, 40847, 40848, 40849, 21216, 12476, 40850, 40851, 40852)
for cid in tien_nghich_exclusives:
    if cid not in shop_catalog_helper.LIMITED_NON_PACK_CARD_IDS:
        violations.append(('MISSING_FROM_LIMITED_NON_PACK_CARD_IDS', cid))
    for stype in shop_catalog_helper.SHOP_DATA_FILE_MAP:
        _, _, _, _, is_legit = shop_catalog_helper.resolve_shop_card_item(
            stype, 0, cid, all_shop_products, fixed_depot_prices
        )
        if is_legit:
            violations.append(('resolve_shop_card_item_allowed', stype, cid))

if violations:
    print(f"FAILED! Found {len(violations)} forbidden cards:", violations)
    sys.exit(1)
else:
    print("SUCCESS: 0 FORBIDDEN CARDS FOUND ACROSS ALL PACKS, QUALITY MAPS, AND SHOPS!")
