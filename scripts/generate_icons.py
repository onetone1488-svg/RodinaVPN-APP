"""
RodinaVPN icon generator.
Generates PNG icons in all required sizes from the SVG logo.
Requires: pip install cairosvg Pillow
"""

import os
import sys
import struct
import zlib

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(SCRIPT_DIR)
SVG_PATH = os.path.join(ROOT, "assets", "images", "logo.svg")

try:
    import cairosvg
    HAS_CAIRO = True
except ImportError:
    HAS_CAIRO = False

try:
    from PIL import Image
    import io
    HAS_PIL = True
except ImportError:
    HAS_PIL = False


def svg_to_png_bytes(size):
    if not HAS_CAIRO:
        raise RuntimeError("cairosvg not installed. Run: pip install cairosvg")
    return cairosvg.svg2png(url=SVG_PATH, output_width=size, output_height=size)


def save_png(path, size):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    data = svg_to_png_bytes(size)
    with open(path, "wb") as f:
        f.write(data)
    print(f"  ✓ {path} ({size}x{size})")


def create_ico(output_path, sizes=(16, 32, 48, 64, 128, 256)):
    """Create .ico file from SVG at multiple sizes."""
    if not HAS_PIL:
        raise RuntimeError("Pillow not installed. Run: pip install Pillow")
    images = []
    for s in sizes:
        data = svg_to_png_bytes(s)
        img = Image.open(io.BytesIO(data)).convert("RGBA")
        images.append(img)
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    images[0].save(output_path, format="ICO", sizes=[(s, s) for s in sizes],
                   append_images=images[1:])
    print(f"  ✓ {output_path} (multi-size ICO)")


def main():
    print("=== RodinaVPN Icon Generator ===\n")

    if not HAS_CAIRO or not HAS_PIL:
        missing = []
        if not HAS_CAIRO: missing.append("cairosvg")
        if not HAS_PIL: missing.append("Pillow")
        print(f"Missing packages: {', '.join(missing)}")
        print(f"Install with: pip install {' '.join(missing)}")
        sys.exit(1)

    assets = os.path.join(ROOT, "assets", "images")

    # Main app icon (for flutter_launcher_icons)
    print("Generating app icons...")
    save_png(os.path.join(assets, "icon_512.png"), 512)
    save_png(os.path.join(assets, "icon_foreground.png"), 512)

    # Android mipmap icons
    android_sizes = {
        "mdpi":    48,
        "hdpi":    72,
        "xhdpi":   96,
        "xxhdpi":  144,
        "xxxhdpi": 192,
    }
    android_res = os.path.join(ROOT, "android", "app", "src", "main", "res")
    print("\nGenerating Android icons...")
    for density, size in android_sizes.items():
        folder = os.path.join(android_res, f"mipmap-{density}")
        save_png(os.path.join(folder, "ic_launcher.png"), size)
        save_png(os.path.join(folder, "ic_launcher_round.png"), size)

    # Android banner (for TV)
    save_png(os.path.join(android_res, "mipmap-xhdpi", "ic_banner.png"), 320)

    # Windows tray icons
    print("\nGenerating Windows tray icons...")
    win_assets = os.path.join(ROOT, "assets", "images")
    for name in ["tray_icon", "tray_icon_connected", "tray_icon_disconnected",
                 "tray_icon_dark", "tray_icon_connected_dark", "tray_icon_disconnected_dark"]:
        save_png(os.path.join(win_assets, f"{name}.png"), 32)

    # Windows .ico
    print("\nGenerating Windows .ico file...")
    create_ico(os.path.join(ROOT, "windows", "runner", "resources", "app_icon.ico"))

    # iOS icons
    print("\nGenerating iOS icons...")
    ios_sizes = {
        "Icon-App-20x20@1x.png": 20,
        "Icon-App-20x20@2x.png": 40,
        "Icon-App-20x20@3x.png": 60,
        "Icon-App-29x29@1x.png": 29,
        "Icon-App-29x29@2x.png": 58,
        "Icon-App-29x29@3x.png": 87,
        "Icon-App-40x40@1x.png": 40,
        "Icon-App-40x40@2x.png": 80,
        "Icon-App-40x40@3x.png": 120,
        "Icon-App-60x60@2x.png": 120,
        "Icon-App-60x60@3x.png": 180,
        "Icon-App-76x76@1x.png": 76,
        "Icon-App-76x76@2x.png": 152,
        "Icon-App-83.5x83.5@2x.png": 167,
        "Icon-App-1024x1024@1x.png": 1024,
    }
    ios_dir = os.path.join(ROOT, "ios", "Runner", "Assets.xcassets",
                           "AppIcon.appiconset")
    for fname, size in ios_sizes.items():
        save_png(os.path.join(ios_dir, fname), size)

    print("\n✅ All icons generated successfully!")
    print("Next: run 'dart run flutter_launcher_icons' to apply icons via Flutter")


if __name__ == "__main__":
    main()
