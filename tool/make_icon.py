"""Draws the GarbhMitra app icon (free, no design software needed).

Design: the app's teal colour with a white heart, and a smaller teal heart
inside it (care for mother and baby). No text, so it works in any language.

Run from the project folder:   python tool/make_icon.py
Then:                          dart run flutter_launcher_icons

Writes:
  assets/icon/icon.png             full icon (teal square + hearts)
  assets/icon/icon_foreground.png  hearts only, on transparent, sized for
                                   Android adaptive icons (phones crop these
                                   to circles or rounded squares)
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw

TEAL = (0, 121, 107, 255)  # same as the app's theme colour 0xFF00796B
WHITE = (255, 255, 255, 255)
SIZE = 1024
SCALE = 4  # draw 4x larger, then shrink, for smooth edges


def heart_points(cx, cy, width):
    """Points of a classic heart curve centred on (cx, cy), `width` wide."""
    pts = []
    for i in range(720):
        t = 2 * math.pi * i / 720
        x = 16 * math.sin(t) ** 3
        y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
        pts.append((x, -y))
    # The raw curve is about 32 wide and 29 tall; centre it on its own box.
    xs = [p[0] for p in pts]
    ys = [p[1] for p in pts]
    mid_x, mid_y = (max(xs) + min(xs)) / 2, (max(ys) + min(ys)) / 2
    k = width / (max(xs) - min(xs))
    return [(cx + (x - mid_x) * k, cy + (y - mid_y) * k) for x, y in pts]


def draw(heart_width_ratio, background):
    big = SIZE * SCALE
    img = Image.new("RGBA", (big, big), background)
    d = ImageDraw.Draw(img)
    c = big / 2
    w = big * heart_width_ratio
    d.polygon(heart_points(c, c, w), fill=WHITE)
    # Smaller teal heart inside, a little lower, like a child held close.
    # Kept small enough that the white band around it stays visible at the
    # small sizes phones show icons at.
    d.polygon(heart_points(c, c + w * 0.03, w * 0.36), fill=TEAL)
    return img.resize((SIZE, SIZE), Image.LANCZOS)


def main():
    out = Path("assets/icon")
    out.mkdir(parents=True, exist_ok=True)
    # Full icon: heart fills about 62% of the width.
    draw(0.62, TEAL).save(out / "icon.png")
    # Adaptive foreground: Android keeps only a central circle (about 61% of
    # the width) on every phone, so the heart must fit inside it. At 50% of
    # the width its outer edge stays just inside that circle.
    draw(0.50, (0, 0, 0, 0)).save(out / "icon_foreground.png")
    print("Wrote", out / "icon.png", "and", out / "icon_foreground.png")
    make_notification_icons()


def make_notification_icons():
    """Small status-bar icon for reminders. Android shows only the shape
    (white on transparent), so it is the heart with the small heart cut out.
    Written straight into the Android drawable folders at each density."""
    res = Path("android/app/src/main/res")
    sizes = {"mdpi": 24, "hdpi": 36, "xhdpi": 48, "xxhdpi": 72, "xxxhdpi": 96}
    big = 96 * SCALE * 4
    img = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = big / 2
    w = big * 0.9
    d.polygon(heart_points(c, c, w), fill=WHITE)
    d.polygon(heart_points(c, c + w * 0.03, w * 0.36), fill=(0, 0, 0, 0))
    for density, px in sizes.items():
        folder = res / f"drawable-{density}"
        folder.mkdir(parents=True, exist_ok=True)
        img.resize((px, px), Image.LANCZOS).save(folder / "ic_notification.png")
    print("Wrote ic_notification.png for", ", ".join(sizes))


if __name__ == "__main__":
    main()
