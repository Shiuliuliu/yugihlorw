# -*- coding: utf-8 -*-
"""Generate and register web/iOS card thumb & icon assets for Fairy Tail (12420, 40798)."""

import io
import json
import os
import struct
from PIL import Image

WEB_DIR = r"D:\yugitauapk\web"
RES_DIR = os.path.join(WEB_DIR, "res")
MANIFEST_PATH = os.path.join(WEB_DIR, "res_manifest.json")

CARDS = [
    {
        "id": 12420,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster"],
        "manifest_lcres_groups": ["thumb_monster"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "natsu.png"),
    },
    {
        "id": 40798,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster", "thumb_rare"],
        "manifest_lcres_groups": ["thumb_monster", "thumb_rare"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "natsu-loi.png"),
    },
    {
        "id": 12421,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster"],
        "manifest_lcres_groups": ["thumb_monster"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "GrayFullbuster.png"),
    },
    {
        "id": 12422,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster"],
        "manifest_lcres_groups": ["thumb_monster"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "ErzaScarlet.png"),
    },
    {
        "id": 40799,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster", "thumb_rare"],
        "manifest_lcres_groups": ["thumb_monster", "thumb_rare"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "ErzaScarlet-tl.png"),
    },
    {
        "id": 40800,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster", "thumb_rare"],
        "manifest_lcres_groups": ["thumb_monster", "thumb_rare"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "ErzaScarlet-kc.png"),
    },
    {
        "id": 40801,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster", "thumb_rare"],
        "manifest_lcres_groups": ["thumb_monster", "thumb_rare"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "ErzaScarlet-hl.png"),
    },
    {
        "id": 12423,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster"],
        "manifest_lcres_groups": ["thumb_monster"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "LucyHeartfilia.png"),
    },
    {
        "id": 12424,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster"],
        "manifest_lcres_groups": ["thumb_monster"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "WendyMarvell.png"),
    },
    {
        "id": 40802,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster", "thumb_rare"],
        "manifest_lcres_groups": ["thumb_monster", "thumb_rare"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "IreneBelserion-dr.png"),
    },
    {
        "id": 40803,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster", "thumb_rare"],
        "manifest_lcres_groups": ["thumb_monster", "thumb_rare"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "IreneBelserion.png"),
    },
    {
        "id": 40804,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster", "thumb_rare"],
        "manifest_lcres_groups": ["thumb_monster", "thumb_rare"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "WendyMarvell-dra.png"),
    },
    {
        "id": 12425,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster"],
        "manifest_lcres_groups": ["thumb_monster"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "JuviaLockser.png"),
    },
    {
        "id": 21188,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_magic"],
        "manifest_lcres_groups": ["thumb_magic"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "hoiquan.png"),
    },
    {
        "id": 30610,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_trap"],
        "manifest_lcres_groups": ["thumb_trap"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "FairySphere.png"),
    },
    {
        "id": 12426,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster"],
        "manifest_lcres_groups": ["thumb_monster"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "Loke-Leo.png"),
    },
    {
        "id": 12427,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster"],
        "manifest_lcres_groups": ["thumb_monster"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "Aquarius.png"),
    },
    {
        "id": 21189,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_magic"],
        "manifest_lcres_groups": ["thumb_magic"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "tinhlinh.png"),
    },
    {
        "id": 21190,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_magic"],
        "manifest_lcres_groups": ["thumb_magic"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "congcung.png"),
    },
    {
        "id": 30611,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_trap"],
        "manifest_lcres_groups": ["thumb_trap"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "ftlg.png"),
    },
    {
        "id": 12428,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster"],
        "manifest_lcres_groups": ["thumb_monster"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "MinervaOrland.png"),
    },
    {
        "id": 21191,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_magic"],
        "manifest_lcres_groups": ["thumb_magic"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "thapbat.png"),
    },
    {
        "id": 12429,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster"],
        "manifest_lcres_groups": ["thumb_monster"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "happy.png"),
    },
    {
        "id": 12430,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster"],
        "manifest_lcres_groups": ["thumb_monster"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "Sorano.png"),
    },
    {
        "id": 12431,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster"],
        "manifest_lcres_groups": ["thumb_monster"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "Virgo.png"),
    },
    {
        "id": 30612,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_trap"],
        "manifest_lcres_groups": ["thumb_trap"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "bangphap.png"),
    },
    {
        "id": 21192,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_magic"],
        "manifest_lcres_groups": ["thumb_magic"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "daiphep.png"),
    },
    {
        "id": 21193,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_magic"],
        "manifest_lcres_groups": ["thumb_magic"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "daihoi.png"),
    },
    {
        "id": 40805,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster", "thumb_rare"],
        "manifest_lcres_groups": ["thumb_monster", "thumb_rare"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "longvuong.png"),
    },
    {
        "id": 40806,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster", "thumb_rare"],
        "manifest_lcres_groups": ["thumb_monster", "thumb_rare"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "Zeref.png"),
    },
    {
        "id": 40819,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster", "thumb_rare"],
        "manifest_lcres_groups": ["thumb_monster", "thumb_rare"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "miras.png"),
    },
    {
        "id": 40820,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster", "thumb_rare"],
        "manifest_lcres_groups": ["thumb_monster", "thumb_rare"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "miraj.png"),
    },
    {
        "id": 40823,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster", "thumb_rare"],
        "manifest_lcres_groups": ["thumb_monster", "thumb_rare"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "sl.png"),
    },
    {
        "id": 40824,
        "thumb_dirs": ["thumb_monster", "thumb_rare", "thumb_magic", "thumb_trap"],
        "manifest_thumb_groups": ["thumb_monster", "thumb_rare"],
        "manifest_lcres_groups": ["thumb_monster", "thumb_rare"],
        "src": os.path.join(RES_DIR, "new", "thumb", "ft", "mj-se.png"),
    },
]


def save_assets_for_variant(base_img: Image.Image, stem: str, card_cfg: dict, manifest: dict):
    """Save 82x82 icons, 256x256 JPG + mask PNG + JPM\x01 lcres files, and update manifest."""
    ico = base_img.resize((82, 82), Image.LANCZOS)
    ico_paths = [
        f"res/card_ico_{stem}.png",
        f"res/new/thumb/card_ico_{stem}.png",
    ]
    for rel in ico_paths:
        abs_p = os.path.join(WEB_DIR, rel.replace("/", os.sep))
        os.makedirs(os.path.dirname(abs_p), exist_ok=True)
        ico.save(abs_p, "PNG")

    card_256 = base_img.resize((256, 256), Image.LANCZOS)
    alpha = card_256.split()[3]
    black_bg = Image.new("RGB", (256, 256), (0, 0, 0))
    rgb = Image.composite(card_256.convert("RGB"), black_bg, alpha)

    jpg_buf = io.BytesIO()
    rgb.save(jpg_buf, format="JPEG", quality=90)
    jpg_bytes = jpg_buf.getvalue()

    mask_buf = io.BytesIO()
    alpha.save(mask_buf, format="PNG")
    mask_bytes = mask_buf.getvalue()

    jpm_bytes = b"JPM\x01" + struct.pack("<II", len(jpg_bytes), len(mask_bytes)) + jpg_bytes + mask_bytes

    jpg_rel = f"res/{stem}.jpg"
    mask_rel = f"res/{stem}_mask.png"
    with open(os.path.join(WEB_DIR, jpg_rel.replace("/", os.sep)), "wb") as f:
        f.write(jpg_bytes)
    with open(os.path.join(WEB_DIR, mask_rel.replace("/", os.sep)), "wb") as f:
        f.write(mask_bytes)

    files_list = manifest.setdefault("files", [])
    files_set = set(files_list)
    for rel in [jpg_rel, mask_rel] + ico_paths:
        if rel not in files_set:
            files_list.append(rel)
            files_set.add(rel)

    for td in card_cfg["thumb_dirs"]:
        lcres_rel = f"res/{td}/{stem}.lcres"
        lcres_dir = os.path.join(WEB_DIR, lcres_rel.replace("/", os.sep))
        os.makedirs(lcres_dir, exist_ok=True)
        with open(os.path.join(lcres_dir, f"{stem}.jpg"), "wb") as f:
            f.write(jpg_bytes)
        with open(os.path.join(lcres_dir, f"{stem}.jpm"), "wb") as f:
            f.write(jpm_bytes)

    containers = manifest.setdefault("containers", {})
    for td in card_cfg["manifest_lcres_groups"]:
        lcres_rel = f"res/{td}/{stem}.lcres"
        containers[lcres_rel] = [f"{stem}.jpg", f"{stem}.jpm"]
        for inner in [f"{lcres_rel}/{stem}.jpg", f"{lcres_rel}/{stem}.jpm"]:
            if inner not in files_set:
                files_list.append(inner)
                files_set.add(inner)

    thumbs = manifest.setdefault("thumbs", {})
    for tg in card_cfg["manifest_thumb_groups"]:
        tlist = thumbs.setdefault(tg, [])
        if stem not in tlist:
            tlist.append(stem)

    sizes = manifest.setdefault("sizes", {})
    sizes[f"res/new/thumb/card_ico_{stem}.png"] = [82, 82]
    sizes[f"res/card_ico_{stem}.png"] = [82, 82]
    sizes[f"card_ico_{stem}.png"] = [82, 82]
    sizes[jpg_rel] = [256, 256]
    sizes[f"{stem}.jpg"] = [256, 256]


def main():
    with open(MANIFEST_PATH, "r", encoding="utf-8") as f:
        manifest = json.load(f)

    for cfg in CARDS:
        cid = cfg["id"]
        src_path = cfg["src"]
        if not os.path.exists(src_path):
            raise FileNotFoundError(src_path)
        src_img = Image.open(src_path).convert("RGBA")
        for suffix in ["", "_3"]:
            stem = f"{cid}{suffix}"
            save_assets_for_variant(src_img, stem, cfg, manifest)
            print(f"[OK] Generated assets & manifest for {stem}")

    with open(MANIFEST_PATH, "w", encoding="utf-8") as f:
        json.dump(manifest, f, ensure_ascii=False, separators=(",", ":"))
    print("[OK] Updated res_manifest.json")


if __name__ == "__main__":
    main()
