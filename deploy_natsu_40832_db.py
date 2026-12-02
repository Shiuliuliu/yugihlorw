import pymysql
import sys

sys.stdout.reconfigure(encoding='utf-8')

TARGET_NAMES = ('shiuliuliu', 'vulapro3')
CARD_ID = 40832


def main():
    conn = pymysql.connect(
        host='127.0.0.1',
        user='root',
        password='',
        database='yugioh_game',
        charset='utf8mb4',
    )
    cur = conn.cursor(pymysql.cursors.DictCursor)

    # 1. Insert or update Natsu Dragneel Fire Fury (40832) in card_extra
    desc_40832 = (
        '[Phù Thủy / Hiệu Ứng / Link 4]\n'
        'Nguyên liệu: 3+ quái thú, trong đó có ít nhất 1 quái thú có từ khóa "Fairy Tail".\n'
        'độc quyền TranPhu'
    )
    sql_extra = """
    INSERT INTO card_extra (
        id, name, summon_type, category, attribute, keyword,
        stars, atk, def, quality, materials, link_arrows, pinyin, description, guide
    )
    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
    ON DUPLICATE KEY UPDATE
        name=VALUES(name),
        summon_type=VALUES(summon_type),
        category=VALUES(category),
        attribute=VALUES(attribute),
        keyword=VALUES(keyword),
        stars=VALUES(stars),
        atk=VALUES(atk),
        def=VALUES(def),
        quality=VALUES(quality),
        materials=VALUES(materials),
        link_arrows=VALUES(link_arrows),
        pinyin=VALUES(pinyin),
        description=VALUES(description),
        guide=VALUES(guide)
    """
    cur.execute(
        sql_extra,
        (
            CARD_ID,
            'Natsu Dragneel Fire Fury',
            'Link',
            'Phù Thủy',
            'Hỏa',
            'Fairy Tail',
            0,
            4000,
            0,
            'HR',
            '["3+ quái thú, trong đó có ít nhất 1 quái thú có từ khóa \\"Fairy Tail\\""]',
            '[1,3,7,9]',
            'natsudragneelfirefury',
            desc_40832,
            '',
        ),
    )
    print(f"[OK] Upserted card {CARD_ID} (Natsu Dragneel Fire Fury) in card_extra")

    # 2. Resolve target accounts (username or character_name, case-insensitive)
    cur.execute(
        """
        SELECT id, username, character_name
        FROM accounts
        WHERE LOWER(TRIM(username)) IN %s OR LOWER(TRIM(character_name)) IN %s
        ORDER BY id ASC
        """,
        (TARGET_NAMES, TARGET_NAMES),
    )
    accounts = cur.fetchall()
    matched_ids = [int(a['id']) for a in accounts]
    matched_names = {
        str(a.get('username') or '').strip().lower() for a in accounts
    } | {
        str(a.get('character_name') or '').strip().lower() for a in accounts
    }

    for target in TARGET_NAMES:
        if target not in matched_names:
            print(f"[WARN] Account '{target}' not found in local accounts table (will auto-grant x3 on /api/enter_game)")

    # 3. Grant x3 copies to matched exclusive accounts only
    for a in accounts:
        cur.execute(
            """
            INSERT INTO user_cards (account_id, card_id, count)
            VALUES (%s, %s, 3)
            ON DUPLICATE KEY UPDATE count = GREATEST(count, 3)
            """,
            (a['id'], CARD_ID),
        )
        print(f"[OK] Granted x3 card {CARD_ID} to id={a['id']} username={a['username']!r} character_name={a['character_name']!r}")

    # 4. Ensure no unauthorized accounts own exclusive card 40832
    if matched_ids:
        cur.execute(
            "DELETE FROM user_cards WHERE card_id = %s AND account_id NOT IN %s",
            (CARD_ID, tuple(matched_ids)),
        )
        if cur.rowcount > 0:
            print(f"[CLEANUP] Removed card {CARD_ID} from {cur.rowcount} non-authorized accounts")

    conn.commit()

    # 5. Verify final DB state
    cur.execute("SELECT id, name, summon_type, category, attribute, keyword, atk, quality FROM card_extra WHERE id = %s", (CARD_ID,))
    print("VERIFY card_extra:", cur.fetchone())
    cur.execute(
        """
        SELECT uc.account_id, a.username, a.character_name, uc.card_id, uc.count
        FROM user_cards uc
        JOIN accounts a ON a.id = uc.account_id
        WHERE uc.card_id = %s
        ORDER BY uc.account_id ASC
        """,
        (CARD_ID,),
    )
    print("VERIFY user_cards:", cur.fetchall())
    conn.close()


if __name__ == '__main__':
    main()
