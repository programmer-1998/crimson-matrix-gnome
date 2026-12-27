#!/usr/bin/env python3
"""
wrap-missing-icons.py — Universal Glass-Squircle-Red icon fallback & auto-wrapper.

Scans all installed .desktop applications (system, user, Flatpak, Snap), detects
any icon missing from Glass-Squircle-Red, and automatically:
  1. Wraps its real source icon (SVG or PNG) into the exact dark smoked-glass
     squircle frame with luminance-mapped crimson-ruby shading.
  2. If no source icon exists at all, generates either a sleek crimson monogram
     badge (--fallback monogram, default) or a clean blank glass squircle
     (--fallback blank).
  3. Optionally installs a systemd user path watcher (--install-watcher) so newly
     installed apps are styled automatically.

Dependencies: python3, python3-pil, python3-numpy (optional: librsvg2-bin for SVGs)
"""
from __future__ import annotations

import argparse
import base64
import configparser
import io
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Optional

try:
    from PIL import Image
except ImportError:
    print("ERROR: python3-pil is required. Install with: sudo apt install python3-pil", file=sys.stderr)
    sys.exit(1)

try:
    import numpy as np
    HAS_NUMPY = True
except ImportError:
    HAS_NUMPY = False

# 6-stop obsidian-to-neon-crimson ramp matching Glass-Squircle-Red
RAMP = [
    (0.00, (0x38, 0x05, 0x08)),
    (0.22, (0x72, 0x09, 0x11)),
    (0.45, (0xb8, 0x11, 0x1b)),
    (0.68, (0xe5, 0x1c, 0x26)),
    (0.86, (0xff, 0x3b, 0x45)),
    (1.00, (0xff, 0x70, 0x78)),
]

DESKTOP_DIRS = [
    Path("/usr/share/applications"),
    Path("/usr/local/share/applications"),
    Path("/var/lib/flatpak/exports/share/applications"),
    Path("/var/lib/snapd/desktop/applications"),
    Path.home() / ".local/share/applications",
    Path.home() / ".local/share/flatpak/exports/share/applications",
]

SEARCH_ICON_ROOTS = [
    Path.home() / ".local/share/icons/hicolor",
    Path.home() / ".local/share/icons/Papirus-Dark",
    Path.home() / ".local/share/icons/Papirus",
    Path.home() / ".local/share/icons/Tela-circle-red-dark",
    Path.home() / ".local/share/icons/WhiteSur-red-dark",
    Path("/usr/share/icons/hicolor"),
    Path("/usr/share/icons/Papirus-Dark"),
    Path("/usr/share/icons/Papirus"),
    Path("/usr/share/icons/ZorinRed-Dark"),
    Path("/usr/share/icons/Zorin"),
    Path("/usr/share/icons/Adwaita"),
    Path("/usr/share/pixmaps"),
    Path("/var/lib/flatpak/exports/share/icons/hicolor"),
    Path.home() / ".local/share/flatpak/exports/share/icons/hicolor",
]

PREFERRED_SUBDIRS = [
    "scalable/apps",
    "512x512/apps",
    "256x256/apps",
    "128x128/apps",
    "96x96/apps",
    "64x64/apps",
    "48x48/apps",
    "128x128",
    "64x64",
    "scalable/categories",
    "scalable/places",
    "scalable/devices",
    "scalable/mimetypes",
]


def make_glass_svg(inner_svg: str, uid: str = "wr") -> str:
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" '
        f'width="128" height="128" viewBox="0 0 128 128">'
        f'<defs>'
        f'<linearGradient id="bg_{uid}" x1="0" y1="0" x2="0" y2="1">'
        f'<stop offset="0%" stop-color="#1b1a1f" stop-opacity="0.96"/>'
        f'<stop offset="48%" stop-color="#0b0a0e" stop-opacity="0.97"/>'
        f'<stop offset="100%" stop-color="#050507" stop-opacity="0.98"/>'
        f'</linearGradient>'
        f'<linearGradient id="rim_{uid}" x1="0" y1="0" x2="1" y2="1">'
        f'<stop offset="0%" stop-color="#ff6b72" stop-opacity="0.60"/>'
        f'<stop offset="35%" stop-color="#b81b24" stop-opacity="0.28"/>'
        f'<stop offset="70%" stop-color="#3f0b0e" stop-opacity="0.34"/>'
        f'<stop offset="100%" stop-color="#e01b24" stop-opacity="0.48"/>'
        f'</linearGradient>'
        f'<linearGradient id="sheen_{uid}" x1="0.2" y1="0" x2="0.6" y2="1">'
        f'<stop offset="0%" stop-color="#ffffff" stop-opacity="0.16"/>'
        f'<stop offset="55%" stop-color="#ffffff" stop-opacity="0.04"/>'
        f'<stop offset="100%" stop-color="#ffffff" stop-opacity="0.0"/>'
        f'</linearGradient>'
        f'<radialGradient id="glow_{uid}" cx="50%" cy="55%" r="48%">'
        f'<stop offset="0%" stop-color="#e01b24" stop-opacity="0.24"/>'
        f'<stop offset="100%" stop-color="#e01b24" stop-opacity="0.0"/>'
        f'</radialGradient>'
        f'<linearGradient id="glyph_{uid}" x1="0" y1="0" x2="0.35" y2="1">'
        f'<stop offset="0%" stop-color="#ff525c"/>'
        f'<stop offset="52%" stop-color="#e01b24"/>'
        f'<stop offset="100%" stop-color="#9b0b13"/>'
        f'</linearGradient>'
        f'<clipPath id="clip_{uid}">'
        f'<rect x="6" y="6" width="116" height="116" rx="28" ry="28"/>'
        f'</clipPath>'
        f'</defs>'
        f'<rect x="7" y="9" width="114" height="114" rx="28" ry="28" fill="#000000" fill-opacity="0.42"/>'
        f'<rect x="6" y="6" width="116" height="116" rx="28" ry="28" fill="url(#bg_{uid})"/>'
        f'<g clip-path="url(#clip_{uid})">'
        f'<ellipse cx="64" cy="68" rx="46" ry="44" fill="url(#glow_{uid})"/>'
        f'<path d="M 6,6 L 122,6 L 122,48 Q 64,68 6,48 Z" fill="url(#sheen_{uid})"/>'
        f'<rect x="8.5" y="8.5" width="111" height="111" rx="25.5" ry="25.5" fill="none" stroke="#ffffff" stroke-opacity="0.05" stroke-width="1"/>'
        f'</g>'
        f'{inner_svg}'
        f'<rect x="6.75" y="6.75" width="114.5" height="114.5" rx="27.25" ry="27.25" fill="none" stroke="url(#rim_{uid})" stroke-width="1.5"/>'
        f'</svg>'
    )


def map_luminance_to_crimson(im: Image.Image) -> Image.Image:
    """Convert any RGBA image into a rich crimson-ruby tinted RGBA glyph preserving depth & alpha."""
    im = im.convert("RGBA")
    if HAS_NUMPY:
        arr = np.array(im, dtype=np.float32)
        r, g, b, a = arr[:, :, 0] / 255.0, arr[:, :, 1] / 255.0, arr[:, :, 2] / 255.0, arr[:, :, 3]
        lum = 0.2126 * r + 0.7152 * g + 0.0722 * b
        cmax = np.maximum(np.maximum(r, g), b)
        cmin = np.minimum(np.minimum(r, g), b)
        sat = np.where(cmax > 0, (cmax - cmin) / np.maximum(cmax, 1e-6), 0.0)
        lum = np.maximum(lum, cmax * (0.48 + 0.22 * sat))
        lum = np.clip(0.18 + 0.82 * lum, 0.0, 1.0)

        xp = np.array([s[0] for s in RAMP], dtype=np.float32)
        out = np.zeros_like(arr, dtype=np.uint8)
        for ch in range(3):
            fp = np.array([s[1][ch] for s in RAMP], dtype=np.float32)
            out[:, :, ch] = np.clip(np.interp(lum, xp, fp), 0, 255).astype(np.uint8)
        out[:, :, 3] = np.clip(a, 0, 255).astype(np.uint8)
        return Image.fromarray(out, mode="RGBA")

    # Pure-PIL fallback if numpy isn't installed
    px = im.load()
    w, h = im.size
    for y in range(h):
        for x in range(w):
            rv, gv, bv, av = px[x, y]
            if av == 0:
                continue
            rn, gn, bn = rv / 255.0, gv / 255.0, bv / 255.0
            cmax = max(rn, gn, bn)
            cmin = min(rn, gn, bn)
            sat = (cmax - cmin) / cmax if cmax > 0 else 0.0
            lum = max(0.2126 * rn + 0.7152 * gn + 0.0722 * bn, cmax * (0.48 + 0.22 * sat))
            lum = max(0.0, min(1.0, 0.18 + 0.82 * lum))
            # linear interp
            nr, ng, nb = RAMP[-1][1]
            for i in range(len(RAMP) - 1):
                l0, c0 = RAMP[i]
                l1, c1 = RAMP[i + 1]
                if l0 <= lum <= l1:
                    t = (lum - l0) / (l1 - l0) if l1 > l0 else 0.0
                    nr = int(round(c0[0] + (c1[0] - c0[0]) * t))
                    ng = int(round(c0[1] + (c1[1] - c0[1]) * t))
                    nb = int(round(c0[2] + (c1[2] - c0[2]) * t))
                    break
            px[x, y] = (nr, ng, nb, av)
    return im


def load_source_image(path: Path) -> Optional[Image.Image]:
    suffix = path.suffix.lower()
    if suffix == ".svg" or suffix == ".svgz":
        rsvg = shutil.which("rsvg-convert")
        if rsvg:
            with tempfile.NamedTemporaryFile(suffix=".png", delete=False) as tf:
                tmp_png = tf.name
            try:
                res = subprocess.run([rsvg, "-w", "192", "-h", "192", str(path), "-o", tmp_png],
                                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                if res.returncode == 0 and os.path.exists(tmp_png):
                    return Image.open(tmp_png).convert("RGBA")
            finally:
                if os.path.exists(tmp_png):
                    os.unlink(tmp_png)
        return None
    try:
        return Image.open(path).convert("RGBA")
    except Exception:
        return None


def find_icon_source(icon_name: str) -> Optional[Path]:
    if not icon_name:
        return None
    # Direct absolute path
    if os.path.isabs(icon_name):
        p = Path(icon_name)
        return p if p.is_file() else None

    exts = (".svg", ".png", ".xpm")
    for root in SEARCH_ICON_ROOTS:
        if not root.is_dir():
            continue
        # Direct match inside pixmaps or flat dirs
        if root.name == "pixmaps":
            for ext in exts:
                cand = root / f"{icon_name}{ext}"
                if cand.is_file():
                    return cand
            continue
        # Preferred size/context order
        for sub in PREFERRED_SUBDIRS:
            d = root / sub
            if not d.is_dir():
                continue
            for ext in exts:
                cand = d / f"{icon_name}{ext}"
                if cand.is_file():
                    return cand
        # Deeper scan fallback (only if needed)
        for ext in (".svg", ".png"):
            matches = list(root.glob(f"*/apps/{icon_name}{ext}"))
            if matches:
                return sorted(matches)[-1]
    return None


def render_wrapped_raster_svg(im: Image.Image, uid: str) -> Optional[str]:
    bbox = im.getbbox()
    if not bbox:
        return None
    cropped = im.crop(bbox)
    w, h = cropped.size
    # If icon is a solid opaque full-bleed square (e.g., an iOS-style PNG tile),
    # mask rounded corners cleanly so it nests harmoniously inside the dark glass squircle.
    if HAS_NUMPY:
        alpha = np.array(cropped)[:, :, 3]
        solid_ratio = float((alpha > 200).mean())
    else:
        solid_ratio = 0.0

    target = 68 if solid_ratio > 0.85 else 74
    scale = target / max(w, h)
    nw, nh = max(1, int(round(w * scale))), max(1, int(round(h * scale)))
    resized = cropped.resize((nw, nh), Image.LANCZOS)
    tinted = map_luminance_to_crimson(resized)

    buf = io.BytesIO()
    tinted.save(buf, format="PNG", optimize=True)
    b64 = base64.b64encode(buf.getvalue()).decode("ascii")
    x = (128 - nw) * 0.5
    y = (128 - nh) * 0.5

    if solid_ratio > 0.85:
        clip_id = f"ic_{uid}"
        rx = min(nw, nh) * 0.22
        inner = (
            f'<clipPath id="{clip_id}"><rect x="{x:.1f}" y="{y:.1f}" width="{nw}" height="{nh}" rx="{rx:.1f}" ry="{rx:.1f}"/></clipPath>'
            f'<image x="{x:.1f}" y="{y:.1f}" width="{nw}" height="{nh}" clip-path="url(#{clip_id})" '
            f'href="data:image/png;base64,{b64}" xlink:href="data:image/png;base64,{b64}"/>'
        )
    else:
        inner = (
            f'<image x="{x:.1f}" y="{y:.1f}" width="{nw}" height="{nh}" '
            f'href="data:image/png;base64,{b64}" xlink:href="data:image/png;base64,{b64}"/>'
        )
    return make_glass_svg(inner, uid=uid)


def render_monogram_svg(app_name: str, uid: str) -> str:
    words = re.findall(r"[A-Za-z0-9]+", app_name or "?")
    if len(words) >= 2:
        letters = (words[0][0] + words[1][0]).upper()
    elif words:
        letters = words[0][:2].upper() if len(words[0]) > 1 else words[0][0].upper()
    else:
        letters = "•"
    font_size = 44 if len(letters) == 2 else 54
    text_y = 64.0 + font_size * 0.34
    inner = (
        f'<text x="64" y="{text_y:.1f}" text-anchor="middle" '
        f'font-family="JetBrains Mono, Inter, DejaVu Sans, sans-serif" font-weight="700" '
        f'font-size="{font_size}" letter-spacing="-1" fill="url(#glyph_{uid})">{letters}</text>'
    )
    return make_glass_svg(inner, uid=uid)


def scan_desktop_entries() -> list[tuple[str, str, Path]]:
    seen_icons: set[str] = set()
    results: list[tuple[str, str, Path]] = []
    for d in DESKTOP_DIRS:
        if not d.is_dir():
            continue
        for f in sorted(d.glob("*.desktop")):
            cp = configparser.ConfigParser(interpolation=None)
            try:
                cp.read(f, encoding="utf-8")
                if not cp.has_section("Desktop Entry"):
                    continue
                nodisp = cp.get("Desktop Entry", "NoDisplay", fallback="false").strip().lower()
                if nodisp == "true":
                    continue
                icon = cp.get("Desktop Entry", "Icon", fallback="").strip()
                name = cp.get("Desktop Entry", "Name", fallback=f.stem).strip()
                if not icon or icon in seen_icons:
                    continue
                seen_icons.add(icon)
                results.append((icon, name, f))
            except Exception:
                continue
    return results


def install_systemd_watcher(script_path: Path, theme_dir: Path) -> None:
    unit_dir = Path.home() / ".config/systemd/user"
    unit_dir.mkdir(parents=True, exist_ok=True)
    watch_paths = [
        "/usr/share/applications",
        "/var/lib/flatpak/exports/share/applications",
        str(Path.home() / ".local/share/applications"),
        str(Path.home() / ".local/share/flatpak/exports/share/applications"),
    ]
    path_lines = "\n".join(f"PathModified={p}" for p in watch_paths)
    (unit_dir / "crimson-icon-wrapper.path").write_text(
        f"[Unit]\nDescription=Watch app directories and wrap missing icons in Glass-Squircle-Red\n\n"
        f"[Path]\n{path_lines}\nUnit=crimson-icon-wrapper.service\n\n"
        f"[Install]\nWantedBy=default.target\n",
        encoding="utf-8",
    )
    (unit_dir / "crimson-icon-wrapper.service").write_text(
        f"[Unit]\nDescription=Generate Glass-Squircle-Red icons for newly installed apps\n\n"
        f"[Service]\nType=oneshot\n"
        f"ExecStart=/usr/bin/python3 {script_path.resolve()} --theme-dir {theme_dir.resolve()} --rewrite-desktop\n",
        encoding="utf-8",
    )
    subprocess.run(["systemctl", "--user", "daemon-reload"], check=False)
    subprocess.run(["systemctl", "--user", "enable", "--now", "crimson-icon-wrapper.path"], check=False)
    print("Installed systemd user watcher: crimson-icon-wrapper.path")


def main() -> None:
    ap = argparse.ArgumentParser(description="Wrap missing app icons into Glass-Squircle-Red style.")
    ap.add_argument("--theme-dir", type=Path,
                    default=Path.home() / ".local/share/icons/Glass-Squircle-Red",
                    help="Target Glass-Squircle-Red theme directory.")
    ap.add_argument("--fallback", choices=["monogram", "blank"], default="monogram",
                    help="Fallback style when an app has no source icon on disk.")
    ap.add_argument("--rewrite-desktop", action="store_true",
                    help="Override user ~/.local/share/applications/*.desktop entries with absolute Icon=/... paths so they use the wrapped theme icon.")
    ap.add_argument("--force", action="store_true", help="Re-generate even if icon already exists.")
    ap.add_argument("--dry-run", action="store_true", help="Only report what would be generated.")
    ap.add_argument("--install-watcher", action="store_true", help="Enable systemd user path watcher for future app installs.")
    args = ap.parse_args()

    if args.install_watcher:
        install_systemd_watcher(Path(__file__), args.theme_dir)
        return

    out_apps = args.theme_dir / "scalable/apps"
    out_apps.mkdir(parents=True, exist_ok=True)
    existing = {p.stem for p in out_apps.glob("*.svg")} if not args.force else set()

    entries = scan_desktop_entries()
    wrapped, fallbacks, skipped = 0, 0, 0

    for idx, (icon_val, app_name, desktop_path) in enumerate(entries):
        is_abs = os.path.isabs(icon_val)
        icon_key = Path(icon_val).stem if is_abs else icon_val
        # Sanitize filename safely
        safe_key = re.sub(r"[^A-Za-z0-9._+-]", "_", icon_key)
        if not safe_key:
            continue
        if safe_key in existing:
            skipped += 1
            continue

        src = find_icon_source(icon_val)
        uid = f"w{idx}"
        svg_text: Optional[str] = None
        kind = "fallback"

        if src is not None:
            im = load_source_image(src)
            if im is not None:
                svg_text = render_wrapped_raster_svg(im, uid=uid)
                if svg_text:
                    kind = "wrapped"

        if svg_text is None:
            if args.fallback == "blank":
                svg_text = make_glass_svg("", uid=uid)
                kind = "blank"
            else:
                svg_text = render_monogram_svg(app_name, uid=uid)
                kind = "monogram"

        if args.dry_run:
            print(f"[DRY-RUN] {kind:8s}: {app_name} ({icon_val}) -> {safe_key}.svg (src={src})")
        else:
            (out_apps / f"{safe_key}.svg").write_text(svg_text, encoding="utf-8")
            if is_abs and args.rewrite_desktop:
                user_desktop = Path.home() / ".local/share/applications" / desktop_path.name
                if not user_desktop.exists():
                    user_desktop.parent.mkdir(parents=True, exist_ok=True)
                    content = desktop_path.read_text(encoding="utf-8", errors="ignore")
                    content = re.sub(r"^Icon=.*$", f"Icon={safe_key}", content, flags=re.MULTILINE)
                    user_desktop.write_text(content, encoding="utf-8")
                    # uninstall.sh deletes the launchers listed here
                    record = Path.home() / ".local/state/crimson-matrix/launchers"
                    record.parent.mkdir(parents=True, exist_ok=True)
                    with record.open("a", encoding="utf-8") as f:
                        f.write(f"{user_desktop}\n")
            print(f"[{kind:8s}] {app_name} -> {safe_key}.svg")

        if kind == "wrapped":
            wrapped += 1
        else:
            fallbacks += 1

    if not args.dry_run and (wrapped or fallbacks):
        updater = shutil.which("gtk-update-icon-cache")
        if updater and (args.theme_dir / "index.theme").is_file():
            subprocess.run([updater, "-f", "-t", str(args.theme_dir)],
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    print(f"\nSummary: {skipped} already covered, {wrapped} wrapped from real icons, {fallbacks} {args.fallback} fallbacks.")


if __name__ == "__main__":
    main()
