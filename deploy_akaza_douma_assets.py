import io
import json
import os
import struct
from PIL import Image

WEB_DIR = r"D:\yugitauapk\web"
RES_DIR = os.path.join(WEB_DIR, "res")

CARDS = [
    (40785, r"D:\yugitauapk\web\res\new\thumb\dsl\akaza.png", "rare"),
    (40786, r"D:\yugitauapk\web\res\new\thumb\dsl\Douma.png", "rare"),
    (12408, r"D:\yugitauapk\web\res\new\thumb\dsl\Douma.png", "monster"),
]


def main():
    manifest_path = os.path.join(WEB_DIR, "res_manifest.json")
    with open(manifest_path, "r", encoding="utf-8") as f:
        manifest = json.load(f)

    files_set = set(manifest.setdefault("files", []))
    containers = manifest.setdefault("containers", {})
    sizes = manifest.setdefault("sizes", {})
    thumbs = manifest.setdefault("thumbs", {})

    new_icon_lines = []

    for cid, src_img, primary_kind in CARDS:
        if not os.path.exists(src_img):
            raise FileNotFoundError(src_img)

        src = Image.open(src_img)
        if src.mode != "RGBA":
            src = src.convert("RGBA")

        # 1. 256x256 JPEG & Alpha Mask
        img_256 = src.resize((256, 256), Image.Resampling.LANCZOS)
        rgb_256 = Image.new("RGB", (256, 256), (0, 0, 0))
        rgb_256.paste(img_256, mask=img_256.split()[3])

        jpg_io = io.BytesIO()
        rgb_256.save(jpg_io, format="JPEG", quality=90)
        jpg_bytes = jpg_io.getvalue()

        mask_io = io.BytesIO()
        img_256.split()[3].save(mask_io, format="PNG")
        mask_bytes = mask_io.getvalue()

        # 2. JPM\x01 + LE uint32 jpg_len + LE uint32 mask_len
        jpm_bytes = struct.pack("<4sII", b"JPM\x01", len(jpg_bytes), len(mask_bytes)) + jpg_bytes + mask_bytes

        # 3. 82x82 Icon RGBA
        ico_82 = src.resize((82, 82), Image.Resampling.LANCZOS)
        ico_io = io.BytesIO()
        ico_82.save(ico_io, format="PNG")
        ico_bytes = ico_io.getvalue()

        cid_str = str(cid)

        # Save root res files + res/new/thumb icons
        raw_writes = [
            (f"res/{cid_str}.jpg", jpg_bytes),
            (f"res/{cid_str}_3.jpg", jpg_bytes),
            (f"res/{cid_str}_mask.png", mask_bytes),
            (f"res/{cid_str}_3_mask.png", mask_bytes),
            (f"res/card_ico_{cid_str}.png", ico_bytes),
            (f"res/card_ico_{cid_str}_3.png", ico_bytes),
            (f"res/new/thumb/card_ico_{cid_str}.png", ico_bytes),
            (f"res/new/thumb/card_ico_{cid_str}_3.png", ico_bytes),
        ]
        for rel_p, data in raw_writes:
            abs_p = os.path.join(WEB_DIR, rel_p.replace("/", os.sep))
            os.makedirs(os.path.dirname(abs_p), exist_ok=True)
            with open(abs_p, "wb") as f:
                f.write(data)
            if rel_p not in files_set:
                manifest["files"].append(rel_p)
                files_set.add(rel_p)

        # Thumb folders
        thumb_folders = ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"]
        for folder in thumb_folders:
            for suffix in ("", "_3"):
                key = f"{cid_str}{suffix}"
                c_rel = f"res/{folder}/{key}.lcres"
                c_abs = os.path.join(WEB_DIR, c_rel.replace("/", os.sep))
                os.makedirs(c_abs, exist_ok=True)
                with open(os.path.join(c_abs, f"{key}.jpm"), "wb") as f:
                    f.write(jpm_bytes)
                with open(os.path.join(c_abs, f"{key}.jpg"), "wb") as f:
                    f.write(jpg_bytes)

        # Register containers & thumbs (matching 40784 / 12407 conventions)
        active_thumb_folders = ["thumb_monster", "thumb_rare"] if primary_kind == "rare" else ["thumb_monster"]
        for folder in active_thumb_folders:
            t_list = thumbs.setdefault(folder, [])
            for suffix in ("", "_3"):
                key = f"{cid_str}{suffix}"
                c_rel = f"res/{folder}/{key}.lcres"
                containers[c_rel] = [f"{key}.jpg", f"{key}.jpm"]
                if key not in t_list:
                    t_list.append(key)
                for fn in (f"{key}.jpg", f"{key}.jpm"):
                    f_rel = f"{c_rel}/{fn}"
                    if f_rel not in files_set:
                        manifest["files"].append(f_rel)
                        files_set.add(f_rel)

        # Sizes entries
        for suffix in ("", "_3"):
            key = f"{cid_str}{suffix}"
            sizes[f"res/new/thumb/card_ico_{key}.png"] = [82, 82]
            sizes[f"res/card_ico_{key}.png"] = [82, 82]
            sizes[f"card_ico_{key}.png"] = [82, 82]
            sizes[f"res/{key}.jpg"] = [256, 256]
            sizes[f"{key}.jpg"] = [256, 256]

        new_icon_lines.append(
            f"\t\t'card_ico_{cid_str}': {{ path: 'res/new/thumb/card_ico_{cid_str}.png', w: 82, h: 82 }},\n"
            f"\t\t'card_ico_{cid_str}_3': {{ path: 'res/new/thumb/card_ico_{cid_str}_3.png', w: 82, h: 82 }},"
        )
        print(f"[OK] Generated all asset files for {cid} ({primary_kind})")

    with open(manifest_path, "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2)
    print("[OK] Updated res_manifest.json")

    # Update web/js/res.js CUSTOM_ICON_REPLACEMENTS
    res_js_path = os.path.join(WEB_DIR, "js", "res.js")
    with open(res_js_path, "r", encoding="utf-8") as f:
        res_js = f.read()

    anchor = "\tvar CUSTOM_ICON_REPLACEMENTS = {"
    assert anchor in res_js, "CUSTOM_ICON_REPLACEMENTS anchor not found"
    to_insert = []
    for cid, _, _ in CARDS:
        if f"'card_ico_{cid}':" not in res_js:
            to_insert.append(
                f"\t\t'card_ico_{cid}': {{ path: 'res/new/thumb/card_ico_{cid}.png', w: 82, h: 82 }},\n"
                f"\t\t'card_ico_{cid}_3': {{ path: 'res/new/thumb/card_ico_{cid}_3.png', w: 82, h: 82 }},"
            )
    if to_insert:
        res_js = res_js.replace(anchor, anchor + "\n" + "\n".join(to_insert), 1)
        with open(res_js_path, "w", encoding="utf-8") as f:
            f.write(res_js)
        print("[OK] Updated web/js/res.js")
    else:
        print("[INFO] web/js/res.js already up-to-date")


if __name__ == "__main__":
    main()
