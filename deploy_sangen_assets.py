#!/usr/bin/env python3
"""Generate card icons, 256x256 artwork + masks, JPM .lcres bundles, and res_manifest entries for Sangen cards."""

import io
import json
import os
import struct
from PIL import Image

BASE_DIR = r"D:\yugitauapk"
RES_DIR = os.path.join(BASE_DIR, "web", "res")
NEW_THUMB_DIR = os.path.join(RES_DIR, "new", "thumb")
MANIFEST_PATH = os.path.join(BASE_DIR, "web", "res_manifest.json")

CARDS = [
    (21194, ("thumb_magic",), os.path.join(NEW_THUMB_DIR, "ten", "SangenFuro.png")),
    (21195, ("thumb_magic",), os.path.join(NEW_THUMB_DIR, "ten", "sangenkaimen.png")),
    (21196, ("thumb_magic",), os.path.join(NEW_THUMB_DIR, "ten", "SangenSummoning.png")),
    (30613, ("thumb_trap",), os.path.join(NEW_THUMB_DIR, "ten", "SangenKaiho.png")),
    (12432, ("thumb_monster",), os.path.join(NEW_THUMB_DIR, "ten", "TenpaiDragonChundra.png")),
    (12433, ("thumb_monster",), os.path.join(NEW_THUMB_DIR, "ten", "TenpaiDragonFadra.png")),
    (12434, ("thumb_monster",), os.path.join(NEW_THUMB_DIR, "ten", "TenpaiDragonPaidra.png")),
    (12435, ("thumb_monster",), os.path.join(NEW_THUMB_DIR, "ten", "TenpaiDragonGenroku.png")),
    (40807, ("thumb_rare", "thumb_monster"), os.path.join(NEW_THUMB_DIR, "ten", "SangenpaiBidentDragion.png")),
    (40808, ("thumb_rare", "thumb_monster"), os.path.join(NEW_THUMB_DIR, "ten", "SangenpaiTranscendentDragon.png")),
    (40809, ("thumb_rare", "thumb_monster"), os.path.join(NEW_THUMB_DIR, "ten", "TridentDragion.png")),
]


def center_crop_square(img: Image.Image) -> Image.Image:
    w, h = img.size
    side = min(w, h)
    left = (w - side) // 2
    top = (h - side) // 2
    return img.crop((left, top, left + side, top + side))


def build_jpg_and_mask(src_img: Image.Image):
    rgba = center_crop_square(src_img.convert("RGBA")).resize((256, 256), Image.Resampling.LANCZOS)
    rgb = Image.new("RGB", (256, 256), (0, 0, 0))
    rgb.paste(rgba, mask=rgba.split()[3])
    alpha = rgba.split()[3]

    jpg_buf = io.BytesIO()
    rgb.save(jpg_buf, format="JPEG", quality=92)
    mask_buf = io.BytesIO()
    alpha.save(mask_buf, format="PNG")
    return jpg_buf.getvalue(), mask_buf.getvalue()


def main():
    with open(MANIFEST_PATH, "r", encoding="utf-8") as f:
        manifest = json.load(f)

    files_set = set(manifest["files"])

    def add_file(rel_path: str):
        if rel_path not in files_set:
            manifest["files"].append(rel_path)
            files_set.add(rel_path)

    for cid, thumb_groups, src_path in CARDS:
        if not os.path.isfile(src_path):
            raise FileNotFoundError(f"Missing art source: {src_path}")
        src_img = Image.open(src_path)
        ico_img = center_crop_square(src_img.convert("RGBA")).resize((82, 82), Image.Resampling.LANCZOS)
        jpg_bytes, mask_bytes = build_jpg_and_mask(src_img)
        jpm_bytes = b"JPM\x01" + struct.pack("<II", len(jpg_bytes), len(mask_bytes)) + jpg_bytes + mask_bytes

        for suffix in ("", "_3"):
            stem = f"{cid}{suffix}"

            # 1. Flat icon & full card files under web/res & web/res/new/thumb
            ico_name = f"card_ico_{stem}.png"
            for d in (RES_DIR, NEW_THUMB_DIR):
                os.makedirs(d, exist_ok=True)
                ico_img.save(os.path.join(d, ico_name), format="PNG")

            with open(os.path.join(RES_DIR, f"{stem}.jpg"), "wb") as f:
                f.write(jpg_bytes)
            with open(os.path.join(RES_DIR, f"{stem}_mask.png"), "wb") as f:
                f.write(mask_bytes)

            for rel in (
                f"res/{stem}.jpg",
                f"res/{stem}_mask.png",
                f"res/card_ico_{stem}.png",
                f"res/new/thumb/card_ico_{stem}.png",
            ):
                add_file(rel)

            for sk in (f"res/new/thumb/card_ico_{stem}.png", f"res/card_ico_{stem}.png", f"card_ico_{stem}.png"):
                manifest["sizes"][sk] = [82, 82]
            for sk in (f"res/{stem}.jpg", f"{stem}.jpg"):
                manifest["sizes"][sk] = [256, 256]

            # 2. Container .lcres directory under each configured thumb group
            for thumb_group in thumb_groups:
                lcres_dir = os.path.join(RES_DIR, thumb_group, f"{stem}.lcres")
                os.makedirs(lcres_dir, exist_ok=True)
                with open(os.path.join(lcres_dir, f"{stem}.jpg"), "wb") as f:
                    f.write(jpg_bytes)
                with open(os.path.join(lcres_dir, f"{stem}.jpm"), "wb") as f:
                    f.write(jpm_bytes)

                c_key = f"res/{thumb_group}/{stem}.lcres"
                manifest["containers"][c_key] = [f"{stem}.jpg", f"{stem}.jpm"]
                add_file(f"res/{thumb_group}/{stem}.lcres/{stem}.jpg")
                add_file(f"res/{thumb_group}/{stem}.lcres/{stem}.jpm")

                thumbs_list = manifest["thumbs"].setdefault(thumb_group, [])
                if stem not in thumbs_list:
                    thumbs_list.append(stem)

        print(f"[OK] Generated assets for {cid} -> {thumb_groups}")

    with open(MANIFEST_PATH, "w", encoding="utf-8") as f:
        json.dump(manifest, f, ensure_ascii=False, separators=(",", ":"))
    print("[OK] Updated web/res_manifest.json")


if __name__ == "__main__":
    main()
