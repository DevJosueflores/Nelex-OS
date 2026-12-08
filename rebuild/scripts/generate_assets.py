#!/usr/bin/env python3
"""Generate provisional Nelex branding assets (logo + circuit wallpaper).

These are placeholders faithful to Joe's reference image until the official
transparent logo arrives. Deterministic output; requires Pillow.
"""
import json
import random
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
INK = (22, 24, 29, 255)
TRACE = (196, 202, 210, 255)
NODE = (168, 176, 186, 255)
BG = (247, 248, 250, 255)


def draw_n(draw, cx, cy, w, h, ink=INK):
    """Bold geometric N centered at (cx, cy)."""
    x0, x1 = cx - w // 2, cx + w // 2
    y0, y1 = cy - h // 2, cy + h // 2
    bar = max(18, w // 5)
    draw.rectangle([x0, y0, x0 + bar, y1], fill=ink)
    draw.rectangle([x1 - bar, y0, x1, y1], fill=ink)
    draw.polygon(
        [(x0, y0), (x0 + bar, y0), (x1, y1), (x1 - bar, y1)], fill=ink
    )


def draw_side_circuits(draw, cx, cy, reach, ink=INK, scale=1.0):
    """Horizontal circuit traces with nodes on both sides of the N."""
    for side in (-1, 1):
        for i, dy in enumerate((-110, -55, 0, 55, 110)):
            y = cy + int(dy * scale)
            x_start = cx + side * int(150 * scale)
            x_mid = cx + side * int((230 + (i % 3) * 40) * scale)
            x_end = cx + side * reach
            wdt = max(3, int(7 * scale))
            draw.line([(x_start, y), (x_mid, y)], fill=ink, width=wdt)
            jog = int((30 if i % 2 else -30) * scale)
            draw.line([(x_mid, y), (x_mid, y + jog), (x_end, y + jog)],
                      fill=ink, width=wdt)
            r = max(5, int(11 * scale))
            draw.ellipse([x_end - r, y + jog - r, x_end + r, y + jog + r],
                         fill=ink)


def make_logo(width=1024, height=640):
    img = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cx, cy = width // 2, height // 2
    scale = width / 1024
    draw_side_circuits(d, cx, cy, int(470 * scale), scale=scale)
    draw_n(d, cx, cy, int(250 * scale), int(340 * scale))
    return img


def make_wallpaper(width=1920, height=1080, seed=45):
    img = Image.new("RGBA", (width, height), BG)
    d = ImageDraw.Draw(img)
    rng = random.Random(seed)
    # Orthogonal circuit traces on a grid, light gray like the reference.
    for _ in range(90):
        x = rng.randrange(0, width // 40) * 40
        y = rng.randrange(0, height // 40) * 40
        points = [(x, y)]
        for _ in range(rng.randrange(2, 6)):
            step = rng.choice([80, 120, 160, 240])
            if rng.random() < 0.5:
                x += rng.choice([-step, step])
            else:
                y += rng.choice([-step, step])
            x = max(0, min(width, x))
            y = max(0, min(height, y))
            points.append((x, y))
        d.line(points, fill=TRACE, width=3, joint="curve")
        for px, py in (points[0], points[-1]):
            r = rng.choice([5, 7, 9])
            d.ellipse([px - r, py - r, px + r, py + r], outline=NODE, width=3)
    return img


def main():
    branding = ROOT / "overlay/usr/share/nelex/branding"
    plymouth = ROOT / "overlay/usr/share/plymouth/themes/nelex"
    wallpaper_dir = ROOT / "overlay/usr/share/wallpapers/Nelex"
    for p in (branding, plymouth, wallpaper_dir / "contents/images"):
        p.mkdir(parents=True, exist_ok=True)

    logo = make_logo()
    logo.save(branding / "logo.png")
    logo.resize((512, 320), Image.LANCZOS).save(plymouth / "logo.png")

    wallpaper = make_wallpaper()
    wallpaper.save(branding / "wallpaper.png", optimize=True)
    wallpaper.save(
        wallpaper_dir / "contents/images/1920x1080.png", optimize=True
    )
    (wallpaper_dir / "metadata.json").write_text(json.dumps({
        "KPlugin": {
            "Id": "Nelex",
            "Name": "Nelex Circuits",
            "Description": "Light circuit wallpaper of Nelex OS",
            "Authors": [{"Name": "Nelex OS"}],
        }
    }, indent=2) + "\n")
    print("assets written: logo.png, plymouth logo.png, wallpaper 1920x1080")


if __name__ == "__main__":
    main()
