#!/usr/bin/env python3
"""Rebuild Yugihlor.ipa cleanly from ByteViewer.ipa:
- Auto-launches directly into fullscreen landscape https://yugihlor.online (kiosk mode, no ByteViewer menu)
- Locks landscape orientation (Info.plist + AppDelegate + OrientationMode table) matching Yugihlor.apk
- Optimizes WKWebView for smooth 60fps mobile HTML5/WebGL gameplay (no bounce/overscroll/PiP/link-preview/pull-refresh/swipe-back/inset-shift, dark launch backdrop)
- Keeps custom YugiHlor AppIcons + embeds crisp YugiHlor LaunchImage crest & syncs web/Yugihlor.ipa.
"""

import io
import os
import plistlib
import shutil
import struct
import zipfile
from PIL import Image
from capstone import Cs, CS_ARCH_ARM64, CS_MODE_ARM

ROOT = os.path.dirname(os.path.abspath(__file__))
BASE_IPA = os.path.join(ROOT, "ByteViewer.ipa")
ALT_ICON_IPA = os.path.join(ROOT, "Yugihlor.ipa")
OUT_TMP = os.path.join(ROOT, "Yugihlor.ipa.tmp")
OUT_IPA = os.path.join(ROOT, "Yugihlor.ipa")
WEB_IPA = os.path.join(ROOT, "web", "Yugihlor.ipa")
APP_DIR = "Payload/YugiHlor.app/"
EXEC_NAME = "YugiHlor"
TARGET_URL = "https://yugihlor.online"

KEEP_ICONS = [
    "AppIcon29x29@2x.png",
    "AppIcon29x29@3x.png",
    "AppIcon40x40@2x.png",
    "AppIcon40x40@3x.png",
    "AppIcon60x60@2x.png",
    "AppIcon60x60@3x.png",
    "AppIcon76x76@2x~ipad.png",
    "AppIcon83.5x83.5@2x~ipad.png",
]


def enc_b(pc: int, target: int) -> int:
    diff = target - pc
    assert diff % 4 == 0 and -(1 << 27) <= diff < (1 << 27), f"b out of range: {hex(pc)} -> {hex(target)}"
    return 0x14000000 | ((diff >> 2) & 0x03FFFFFF)


def enc_bl(pc: int, target: int) -> int:
    diff = target - pc
    assert diff % 4 == 0 and -(1 << 27) <= diff < (1 << 27), f"bl out of range: {hex(pc)} -> {hex(target)}"
    return 0x94000000 | ((diff >> 2) & 0x03FFFFFF)


def enc_adrp(pc: int, rd: int, target_page: int) -> int:
    imm_pages = (target_page >> 12) - (pc >> 12)
    assert -(1 << 20) <= imm_pages < (1 << 20), f"adrp out of range: {imm_pages}"
    immlo = imm_pages & 0x3
    immhi = (imm_pages >> 2) & 0x7FFFF
    return 0x90000000 | (immlo << 29) | (immhi << 5) | rd


def enc_add_imm(rd: int, rn: int, imm12: int, is64: bool = True) -> int:
    assert 0 <= imm12 < 4096
    return (0x91000000 if is64 else 0x11000000) | (imm12 << 10) | (rn << 5) | rd


def enc_sub_imm(rd: int, rn: int, imm12: int, is64: bool = True) -> int:
    assert 0 <= imm12 < 4096
    return (0xD1000000 if is64 else 0x51000000) | (imm12 << 10) | (rn << 5) | rd


def enc_add_reg(rd: int, rn: int, rm: int, is64: bool = True) -> int:
    return (0x8B000000 if is64 else 0x0B000000) | (rm << 16) | (rn << 5) | rd


def enc_movz(rd: int, imm16: int, hw: int = 0, is64: bool = True) -> int:
    return (0xD2800000 if is64 else 0x52800000) | (hw << 21) | (imm16 << 5) | rd


def enc_movk(rd: int, imm16: int, hw: int = 0, is64: bool = True) -> int:
    return (0xF2800000 if is64 else 0x72800000) | (hw << 21) | (imm16 << 5) | rd


def enc_ldrsw(rt: int, rn: int, imm_bytes: int) -> int:
    assert imm_bytes % 4 == 0 and 0 <= imm_bytes < 16384
    return 0xB9800000 | ((imm_bytes >> 2) << 10) | (rn << 5) | rt


def enc_ldur(rt: int, rn: int, simm9: int, is64: bool = True) -> int:
    assert -256 <= simm9 <= 255
    return (0xF8400000 if is64 else 0xB8400000) | ((simm9 & 0x1FF) << 12) | (rn << 5) | rt


def enc_stp_off(rt1: int, rt2: int, rn: int, offset_bytes: int, is64: bool = True) -> int:
    step = 8 if is64 else 4
    assert offset_bytes % step == 0
    imm7 = offset_bytes // step
    assert -64 <= imm7 <= 63
    return (0xA9000000 if is64 else 0x29000000) | ((imm7 & 0x7F) << 15) | (rt2 << 10) | (rn << 5) | rt1


def enc_strb_reg(rt: int, rn: int, rm: int) -> int:
    return 0x38206800 | (rm << 16) | (rn << 5) | rt


def enc_orr_bit63(rd: int, rn: int) -> int:
    # Logical (immediate) 64-bit: N=1, immr=1, imms=0 selects 0x8000000000000000
    return 0xB2410000 | (rn << 5) | rd


NOP_U32 = 0xD503201F
VM_BASE = 0x100000000


def write_u32(buf: bytearray, off: int, expected_old: int, new_val: int, desc: str) -> None:
    cur = struct.unpack_from("<I", buf, off)[0]
    if cur != expected_old:
        raise RuntimeError(
            f"Mismatch at 0x{off:06x} ({desc}): got 0x{cur:08x}, expected 0x{expected_old:08x}"
        )
    struct.pack_into("<I", buf, off, new_val)
    print(f"  [u32] 0x{off:05x}: 0x{expected_old:08x} -> 0x{new_val:08x}  ({desc})")


def write_u64(buf: bytearray, off: int, expected_old: int, new_val: int, desc: str) -> None:
    cur = struct.unpack_from("<Q", buf, off)[0]
    if cur != expected_old:
        raise RuntimeError(
            f"Mismatch at 0x{off:06x} ({desc}): got 0x{cur:016x}, expected 0x{expected_old:016x}"
        )
    struct.pack_into("<Q", buf, off, new_val)
    print(f"  [u64] 0x{off:05x}: 0x{expected_old:016x} -> 0x{new_val:016x}  ({desc})")


def write_seq(buf: bytearray, start_off: int, words: list[int], desc: str) -> int:
    for i, w in enumerate(words):
        struct.pack_into("<I", buf, start_off + i * 4, w)
    end_off = start_off + len(words) * 4
    print(f"  [seq] 0x{start_off:05x}..0x{end_off:05x} ({len(words)} insns)  ({desc})")
    return end_off


def write_bytes(
    buf: bytearray, off: int, expected_prefix: bytes, new_bytes: bytes, total_len: int, desc: str
) -> None:
    cur = bytes(buf[off : off + len(expected_prefix)])
    if cur != expected_prefix:
        raise RuntimeError(f"String mismatch at 0x{off:06x} ({desc}): got {cur!r}, expected {expected_prefix!r}")
    assert len(new_bytes) <= total_len
    buf[off : off + total_len] = new_bytes + b"\x00" * (total_len - len(new_bytes))
    print(f"  [str] 0x{off:05x}: {expected_prefix!r} -> {new_bytes!r}  ({desc})")


def patch_macho(raw_exec: bytes) -> bytearray:
    buf = bytearray(raw_exec)
    md = Cs(CS_ARCH_ARM64, CS_MODE_ARM)

    # 1. C-string replacements
    target_b = TARGET_URL.encode("ascii") + b"\x00"
    write_bytes(buf, 0x533B0, b"https://example.com\x00", target_b, 32, "Main URL literal")
    write_bytes(
        buf,
        0x533D0,
        b"https://github.com/isthatdhruv/ByteViewer\x00",
        target_b,
        48,
        "Secondary URL literal",
    )
    write_bytes(
        buf,
        0x53420,
        b"by ByteKnot Labs  \xc2\xb7  v\x00",
        b"by YugiHlor Apps  \xc2\xb7  v\x00",
        32,
        "Footer label (exact 23 bytes)",
    )

    edge_js = (
        b"(function(){var m=document.querySelector('meta[name=viewport]');"
        b"if(m&&!/viewport-fit/i.test(m.content))m.content+=',viewport-fit=cover';"
        b"document.documentElement.style.overscrollBehavior='none'})();"
    )
    edge_js = edge_js + b" " * (197 - len(edge_js))
    assert len(edge_js) == 197, f"edge_js len={len(edge_js)}"
    write_bytes(
        buf,
        0x538C0,
        b"(function () {\n",
        edge_js + b"\x00",
        208,
        "Edge-to-edge + overscroll-behavior:none user script",
    )

    # 2. Landscape lock in OrientationMode lookup table & AppDelegate initial mask (0x18 = Left|Right)
    write_u64(buf, 0x45800, 0x1E, 0x18, "OrientationMode.auto -> 0x18 (Landscape)")
    write_u64(buf, 0x45808, 0x02, 0x18, "OrientationMode.portrait -> 0x18 (Landscape)")
    write_u64(buf, 0x45810, 0x18, 0x18, "OrientationMode.landscape -> 0x18 (Landscape)")
    write_u64(buf, 0x61D60, 0x1E, 0x18, "AppDelegate initial supportedInterfaceOrientations -> 0x18")

    # 3. URL string length fixes for static loads of 0x533b0 / 0x533d0
    write_u32(buf, 0x0CBE8, 0xD2800520, enc_movz(0, len(TARGET_URL)), "SiteEditor repo URL len -> 0x17")
    write_u32(buf, 0x0F654, 0xD2800260, enc_movz(0, len(TARGET_URL)), "SiteEditor example URL len -> 0x17")

    # 4. Build SiteStore.autoOpenSite.getter (0x2d9bc..0x2db24) to ALWAYS return YugiHlor Site!
    # Also lays out small code caves in [0x2da7c..0x2db24] for ContentView._quickURL, openQuick flags, and placeholder.
    pc = VM_BASE + 0x2D9BC
    auto_site_insns = [
        enc_ldur(24, 29, -0x78),                   # x24 = Site metadata ptr
        enc_ldrsw(8, 24, 0x10),                    # field[0] id: UUID
        enc_add_reg(8, 20, 8),
        enc_bl(pc + 3 * 4, VM_BASE + 0x406E0),     # UUID.init()
        enc_ldrsw(9, 24, 0x14),                    # field[1] name = "YugiHlor" (len 8)
        enc_add_reg(9, 20, 9),
        enc_movz(10, 0x7559, 0),
        enc_movk(10, 0x6967, 1),
        enc_movk(10, 0x6C48, 2),
        enc_movk(10, 0x726F, 3),
        enc_movz(11, 0x0000, 0),
        enc_movk(11, 0xE800, 3),
        enc_stp_off(10, 11, 9, 0),
        enc_ldrsw(9, 24, 0x18),                    # field[2] url = "https://yugihlor.online" (0x533b0)
        enc_add_reg(9, 20, 9),
        enc_movz(10, len(TARGET_URL), 0),
        enc_movk(10, 0xD000, 3),
        enc_adrp(pc + 17 * 4, 11, VM_BASE + 0x53000),
        enc_add_imm(11, 11, 0x3B0),
        enc_sub_imm(11, 11, 0x20),
        enc_orr_bit63(11, 11),
        enc_stp_off(10, 11, 9, 0),
        enc_movz(8, 1, 0, is64=False),             # w8 = 1 (true)
        enc_movz(9, 2, 0, is64=False),             # w9 = 2 (.landscape)
        enc_ldrsw(10, 24, 0x1C), enc_strb_reg(31, 20, 10),  # desktopMode = 0 (mobile WebGL 60fps iOS cap)
        enc_ldrsw(10, 24, 0x20), enc_strb_reg(8,  20, 10),  # hideStatusBar = 1
        enc_ldrsw(10, 24, 0x24), enc_strb_reg(8,  20, 10),  # edgeToEdge = 1
        enc_ldrsw(10, 24, 0x28), enc_strb_reg(9,  20, 10),  # orientation = 2 (.landscape)
        enc_ldrsw(10, 24, 0x2C), enc_strb_reg(31, 20, 10),  # stayInSite = 0
        enc_ldrsw(10, 24, 0x30), enc_strb_reg(8,  20, 10),  # keepAwake = 1
        enc_ldrsw(10, 24, 0x34), enc_strb_reg(8,  20, 10),  # kioskMode = 1 (no toolbar/pull/swipe)
        enc_ldrsw(10, 24, 0x38), enc_strb_reg(31, 20, 10),  # requiresAuth = 0
        enc_ldrsw(10, 24, 0x3C), enc_strb_reg(31, 20, 10),  # privateMode = 0 (keep cookies & SW cache)
        enc_ldrsw(10, 24, 0x40), enc_strb_reg(8,  20, 10),  # allowHTTP = 1
        enc_ldrsw(9, 24, 0x44),                    # field[13] themeColor = nil
        enc_add_reg(9, 20, 9),
        enc_stp_off(31, 31, 9, 0),
    ]
    auto_site_insns.append(enc_b(pc + len(auto_site_insns) * 4, VM_BASE + 0x2DB24))
    cave1_off = write_seq(buf, 0x2D9BC, auto_site_insns, "SiteStore.autoOpenSite -> YugiHlor landscape kiosk Site")

    # Cave 1: ContentView.init _quickURL initializer -> "https://yugihlor.online"
    cave1_pc = VM_BASE + cave1_off
    cave1_insns = [
        enc_movz(8, len(TARGET_URL), 0),
        enc_movk(8, 0xD000, 3),
        enc_adrp(cave1_pc + 2 * 4, 9, VM_BASE + 0x53000),
        enc_add_imm(9, 9, 0x3B0),
        enc_sub_imm(9, 9, 0x20),
        enc_orr_bit63(9, 9),
        enc_stp_off(8, 9, 29, -0x60),
        enc_b(cave1_pc + 7 * 4, VM_BASE + 0x05530),
    ]
    cave2_off = write_seq(buf, cave1_off, cave1_insns, "Cave: ContentView._quickURL = https://yugihlor.online")
    write_u32(buf, 0x05528, 0xD2FC0008, enc_b(VM_BASE + 0x05528, cave1_pc), "Hook ContentView._quickURL init")
    write_u32(buf, 0x0552C, 0xA93A23BF, NOP_U32, "NOP after _quickURL branch")

    # Cave 2: ContentView.openQuick game flags (in case fallback UI is ever triggered)
    cave2_pc = VM_BASE + cave2_off
    cave2_insns = [
        enc_movz(8, 1, 0, is64=False),
        enc_movz(9, 2, 0, is64=False),
        enc_ldrsw(10, 24, 0x1C), enc_strb_reg(31, 23, 10),  # desktopMode = 0
        enc_ldrsw(10, 24, 0x20), enc_strb_reg(8,  23, 10),  # hideStatusBar = 1
        enc_ldrsw(10, 24, 0x24), enc_strb_reg(8,  23, 10),  # edgeToEdge = 1
        enc_ldrsw(10, 24, 0x28), enc_strb_reg(9,  23, 10),  # orientation = 2 (.landscape)
        enc_ldrsw(10, 24, 0x2C), enc_strb_reg(31, 23, 10),  # stayInSite = 0
        enc_ldrsw(10, 24, 0x30), enc_strb_reg(8,  23, 10),  # keepAwake = 1
        enc_ldrsw(10, 24, 0x34), enc_strb_reg(8,  23, 10),  # kioskMode = 1
        enc_ldrsw(10, 24, 0x38), enc_strb_reg(31, 23, 10),  # requiresAuth = 0
        enc_ldrsw(10, 24, 0x3C), enc_strb_reg(31, 23, 10),  # privateMode = 0
    ]
    cave2_insns.append(enc_b(cave2_pc + len(cave2_insns) * 4, VM_BASE + 0x07728))
    cave3_off = write_seq(buf, cave2_off, cave2_insns, "Cave: ContentView.openQuick game Site flags")
    write_u32(buf, 0x076E0, 0xB9801F09, enc_b(VM_BASE + 0x076E0, cave2_pc), "Hook openQuick Site fields")
    write_u32(buf, 0x076E4, 0x38296AF3, NOP_U32, "NOP openQuick old desktopMode store")

    # Cave 3: TextField placeholder -> "https://yugihlor.online"
    cave3_pc = VM_BASE + cave3_off
    cave3_insns = [
        enc_movz(0, len(TARGET_URL), 0),
        enc_movk(0, 0xD000, 3),
        enc_adrp(cave3_pc + 2 * 4, 1, VM_BASE + 0x53000),
        enc_add_imm(1, 1, 0x3B0),
        enc_sub_imm(1, 1, 0x20),
        enc_orr_bit63(1, 1),
        enc_b(cave3_pc + 6 * 4, VM_BASE + 0x06B54),
    ]
    end_off = write_seq(buf, cave3_off, cave3_insns, "Cave: placeholder = https://yugihlor.online")
    assert end_off <= 0x2DB24, f"Cave overflowed into 0x2db24: 0x{end_off:05x}"
    write_u32(buf, 0x06B38, 0xD28F0CA0, enc_b(VM_BASE + 0x06B38, cave3_pc), "Hook TextField placeholder")

    # 5. ContentView rebranding ("ByteViewer" -> "YugiHlor", "Byte"/"Viewer" -> "Yugi"/"Hlor") & 10ms auto-open delay
    write_u32(buf, 0x059D4, 0xD28F2840, enc_movz(0, 0x7559, 0), "Title 'Yu'")
    write_u32(buf, 0x059D8, 0xF2ACAE80, enc_movk(0, 0x6967, 1), "Title 'gi'")
    write_u32(buf, 0x059DC, 0xF2CD2AC0, enc_movk(0, 0x6C48, 2), "Title 'Hl'")
    write_u32(buf, 0x059E0, 0xF2EEECA0, enc_movk(0, 0x726F, 3), "Title 'or'")
    write_u32(buf, 0x059E4, 0xD28E4CA1, enc_movz(1, 0x0000, 0), "Title len high 0")
    write_u32(buf, 0x059E8, 0xF2FD4001, enc_movk(1, 0xE800, 3), "Title tag len=8")

    write_u32(buf, 0x0CEF4, 0x528F2840, enc_movz(0, 0x7559, 0, is64=False), "Brand 'Yu'")
    write_u32(buf, 0x0CEF8, 0x72ACAE80, enc_movk(0, 0x6967, 1, is64=False), "Brand 'gi'")
    write_u32(buf, 0x0CF8C, 0xD28D2AC0, enc_movz(0, 0x6C48, 0), "Brand 'Hl'")
    write_u32(buf, 0x0CF90, 0xF2AEECA0, enc_movk(0, 0x726F, 1), "Brand 'or'")
    write_u32(buf, 0x0CF94, 0xF2CE4CA0, NOP_U32, "Brand nop unused high chars")
    write_u32(buf, 0x0CF98, 0xD2FCC001, enc_movz(1, 0xE400, 3), "Brand len=4 (-0x1c00...)")

    write_u32(buf, 0x0AFAC, 0xF2E7F868, enc_movk(8, 0x3F84, 3), "autoOpenIfNeeded delay 0.15s -> ~0.01s")

    # 6. Black backgrounds & WKWebView smoothness fixes
    write_u32(
        buf,
        0x19BA0,
        0x9400A3D8,
        enc_bl(VM_BASE + 0x19BA0, VM_BASE + 0x41D00),
        "SiteView background systemBackgroundColor -> blackColor",
    )
    write_u32(buf, 0x270F4, 0x52800022, enc_movz(2, 0, is64=False), "WKWebView disable PiP controller")
    write_u32(buf, 0x272B0, 0x520002A2, enc_movz(2, 0, is64=False), "WKWebView disable back/forward swipe")
    write_u32(buf, 0x272BC, 0x520002A2, enc_movz(2, 0, is64=False), "WKWebView disable link preview")
    write_u32(
        buf,
        0x27338,
        0x94006DF2,
        enc_bl(VM_BASE + 0x27338, VM_BASE + 0x41D00),
        "WKWebView background systemBackgroundColor -> blackColor",
    )
    write_u32(buf, 0x273A4, 0xD2800002, enc_movz(2, 2), "WKWebView contentInsetAdjustmentBehavior -> .never (2)")
    write_u32(
        buf,
        0x273B0,
        0x37000355,
        enc_b(VM_BASE + 0x273B0, VM_BASE + 0x27418),
        "WKWebView bypass UIRefreshControl setup",
    )
    write_u32(buf, 0x27490, 0x940069EC, NOP_U32, "WKWebView disable 3-finger menu/FaceID gesture")

    # Quick sanity disassembly of caves
    print("Verifying synthesized ARM64 instructions with Capstone:")
    for off, end, label in [(0x2D9BC, end_off, "autoOpenSite+caves"), (0x0AFAC, 0x0AFB4, "delay"), (0x273A0, 0x273B4, "inset+refresh")]:
        print(f"  -- {label} (0x{off:05x}..0x{end:05x}) --")
        for insn in md.disasm(bytes(buf[off:end]), VM_BASE + off):
            print(f"     0x{insn.address - VM_BASE:05x}: {insn.mnemonic:7s} {insn.op_str}")

    return buf


def optimize_icon_png(raw_png: bytes) -> bytes:
    im = Image.open(io.BytesIO(raw_png))
    if im.mode != "RGB":
        if im.mode == "RGBA":
            bg = Image.new("RGB", im.size, (9, 15, 29))
            bg.paste(im, mask=im.split()[3])
            im = bg
        else:
            im = im.convert("RGB")
    out = io.BytesIO()
    im.save(out, format="PNG", optimize=True, compress_level=9)
    return out.getvalue()


def make_launch_images() -> dict[str, bytes]:
    icon_src = None
    for candidate in (
        os.path.join(ROOT, "web", "favicon-512x512.png"),
        os.path.join(ROOT, "web", "apple-touch-icon.png"),
    ):
        if os.path.exists(candidate):
            icon_src = candidate
            break
    if not icon_src:
        return {}
    im = Image.open(icon_src).convert("RGBA")
    bg_color = (14, 15, 18)  # Matches LaunchBackground (#0e0f12) in Assets.car
    result = {}
    for fname, px in [("LaunchImage.png", 160), ("LaunchImage@2x.png", 320), ("LaunchImage@3x.png", 480)]:
        canvas = Image.new("RGB", (px, px), bg_color)
        resized = im.resize((px, px), Image.Resampling.LANCZOS)
        canvas.paste(resized, mask=resized.split()[3])
        buf = io.BytesIO()
        canvas.save(buf, format="PNG", optimize=True, compress_level=9)
        result[fname] = buf.getvalue()
    return result


def build_info_plist(orig_plist: dict) -> bytes:
    pl = dict(orig_plist)
    pl["CFBundleDisplayName"] = "YugiHlor"
    pl["CFBundleExecutable"] = EXEC_NAME
    pl["CFBundleName"] = EXEC_NAME
    pl["CFBundleIdentifier"] = "com.yugihlor.game"
    pl["CFBundleShortVersionString"] = "1.2.1"
    pl["CFBundleVersion"] = "7"
    pl["MinimumOSVersion"] = "16.0"
    pl["LSApplicationCategoryType"] = "public.app-category.games"
    pl["NSHumanReadableCopyright"] = "Copyright (c) 2026 YugiHlor"
    pl["CFBundleIcons"] = {
        "CFBundlePrimaryIcon": {
            "CFBundleIconFiles": ["AppIcon60x60", "AppIcon40x40", "AppIcon29x29"],
            "UIPrerenderedIcon": True,
        }
    }
    pl["CFBundleIcons~ipad"] = {
        "CFBundlePrimaryIcon": {
            "CFBundleIconFiles": [
                "AppIcon60x60",
                "AppIcon76x76",
                "AppIcon83.5x83.5",
                "AppIcon40x40",
                "AppIcon29x29",
            ],
            "UIPrerenderedIcon": True,
        }
    }
    pl["UIRequiresFullScreen"] = True
    pl["UIStatusBarHidden"] = True
    pl["UIViewControllerBasedStatusBarAppearance"] = False
    pl["UIRequiresPersistentWiFi"] = True
    pl["UIPrerenderedIcon"] = True
    pl["UISupportedInterfaceOrientations~iphone"] = [
        "UIInterfaceOrientationLandscapeLeft",
        "UIInterfaceOrientationLandscapeRight",
    ]
    pl["UISupportedInterfaceOrientations~ipad"] = [
        "UIInterfaceOrientationLandscapeLeft",
        "UIInterfaceOrientationLandscapeRight",
    ]
    pl["UILaunchScreen"] = {
        "UIColorName": "LaunchBackground",
        "UIImageName": "LaunchImage",
        "UIImageRespectsSafeAreaInsets": False,
    }
    pl["CFBundleURLTypes"] = [
        {
            "CFBundleTypeRole": "Viewer",
            "CFBundleURLName": "com.yugihlor.game",
            "CFBundleURLSchemes": ["yugihlor"],
        }
    ]
    pl["UIApplicationSceneManifest"] = {
        "UIApplicationSupportsMultipleScenes": False,
        "UISceneConfigurations": {},
    }
    pl["NSAppTransportSecurity"] = {
        "NSAllowsArbitraryLoads": True,
        "NSAllowsArbitraryLoadsInWebContent": True,
    }
    return plistlib.dumps(pl, fmt=plistlib.FMT_BINARY)


def add_dir_entry(zf: zipfile.ZipFile, arcname: str) -> None:
    zi = zipfile.ZipInfo(arcname, date_time=(2026, 11, 25, 0, 0, 0))
    zi.create_system = 3
    zi.external_attr = (0o40755 << 16) | 0x10
    zf.writestr(zi, b"", compress_type=zipfile.ZIP_STORED)


def add_file_entry(
    zf: zipfile.ZipFile,
    arcname: str,
    data: bytes,
    mode: int = 0o100644,
    compress: bool = True,
) -> None:
    zi = zipfile.ZipInfo(arcname, date_time=(2026, 11, 25, 0, 0, 0))
    zi.create_system = 3
    zi.external_attr = mode << 16
    if compress:
        zf.writestr(zi, data, compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
    else:
        zf.writestr(zi, data, compress_type=zipfile.ZIP_STORED)


def load_icons() -> dict[str, bytes]:
    icons: dict[str, bytes] = {}
    if os.path.exists(ALT_ICON_IPA):
        with zipfile.ZipFile(ALT_ICON_IPA, "r") as z:
            names = set(z.namelist())
            for prefix in ("Payload/YugiHlor.app/", "Payload/ByteViewer.app/"):
                for icon_name in KEEP_ICONS:
                    if icon_name not in icons and (prefix + icon_name) in names:
                        icons[icon_name] = optimize_icon_png(z.read(prefix + icon_name))
    # Fallback synthesis from web/favicon-512x512.png for any missing icon
    if len(icons) < len(KEEP_ICONS) and os.path.exists(os.path.join(ROOT, "web", "favicon-512x512.png")):
        base_img = Image.open(os.path.join(ROOT, "web", "favicon-512x512.png")).convert("RGB")
        sizes = {
            "AppIcon29x29@2x.png": 58,
            "AppIcon29x29@3x.png": 87,
            "AppIcon40x40@2x.png": 80,
            "AppIcon40x40@3x.png": 120,
            "AppIcon60x60@2x.png": 120,
            "AppIcon60x60@3x.png": 180,
            "AppIcon76x76@2x~ipad.png": 152,
            "AppIcon83.5x83.5@2x~ipad.png": 167,
        }
        for icon_name in KEEP_ICONS:
            if icon_name not in icons:
                px = sizes[icon_name]
                out = io.BytesIO()
                base_img.resize((px, px), Image.Resampling.LANCZOS).save(out, format="PNG", optimize=True)
                icons[icon_name] = out.getvalue()
    return icons


def main() -> None:
    base_path = BASE_IPA if os.path.exists(BASE_IPA) else ALT_ICON_IPA
    print(f"Building Yugihlor.ipa cleanly from: {base_path}")
    icons = load_icons()
    launch_imgs = make_launch_images()

    with zipfile.ZipFile(base_path, "r") as zin:
        names = set(zin.namelist())
        prefix = "Payload/ByteViewer.app/"
        if prefix + "ByteViewer" in names:
            exec_src = prefix + "ByteViewer"
        else:
            prefix = "Payload/YugiHlor.app/"
            exec_src = prefix + "YugiHlor"
        raw_exec = zin.read(exec_src)
        raw_plist = zin.read(prefix + "Info.plist")
        raw_assets = zin.read(prefix + "Assets.car")
        raw_pkginfo = zin.read(prefix + "PkgInfo")

    print("Patching ARM64 Mach-O binary:")
    patched_exec = bytes(patch_macho(raw_exec))
    orig_plist = plistlib.loads(raw_plist)
    bin_plist = build_info_plist(orig_plist)
    print(f"  [Info.plist] -> Binary bplist00 {len(bin_plist)} B")

    with zipfile.ZipFile(OUT_TMP, "w") as zout:
        add_dir_entry(zout, "Payload/")
        add_dir_entry(zout, APP_DIR)
        add_file_entry(zout, APP_DIR + EXEC_NAME, patched_exec, mode=0o100755, compress=True)
        add_file_entry(zout, APP_DIR + "Info.plist", bin_plist, mode=0o100644, compress=True)
        add_file_entry(zout, APP_DIR + "PkgInfo", raw_pkginfo, mode=0o100644, compress=False)
        add_file_entry(zout, APP_DIR + "Assets.car", raw_assets, mode=0o100644, compress=True)
        for icon_name, icon_data in icons.items():
            add_file_entry(zout, APP_DIR + icon_name, icon_data, mode=0o100644, compress=False)
        for lname, ldata in launch_imgs.items():
            add_file_entry(zout, APP_DIR + lname, ldata, mode=0o100644, compress=False)

    os.replace(OUT_TMP, OUT_IPA)
    shutil.copy2(OUT_IPA, WEB_IPA)
    out_size = os.path.getsize(OUT_IPA)
    print(f"Built {OUT_IPA}: {out_size:,} bytes")
    print(f"Synced {WEB_IPA}: {os.path.getsize(WEB_IPA):,} bytes")


if __name__ == "__main__":
    main()
