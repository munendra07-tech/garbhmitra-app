"""Draws GarbhMitra's original illustrations in a soft, clay-like style.

Free and repeatable: no downloads, no AI model, no licence questions.
Everything is drawn from shapes with gentle gradients, highlights and soft
shadows in the Gentle Garden palette.

Run from the project folder:   python tool/make_illustrations.py
Writes WebP files into assets/images/.
"""
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = Path("assets/images")
S = 4  # draw 4x larger, then shrink, for smooth edges
W, H = 800, 600  # final card size

# Gentle Garden palette
IVORY = (251, 247, 240)
SAGE = (168, 191, 163)
SAGE_LIGHT = (196, 214, 190)
SAGE_DEEP = (78, 107, 83)
PEACH = (247, 211, 193)
PEACH_DEEP = (226, 160, 132)
TERRACOTTA = (205, 128, 98)
LAVENDER = (217, 208, 238)
LAVENDER_DEEP = (150, 132, 200)
WHITE = (255, 255, 255)


# ---------------------------------------------------------------- helpers

def canvas(w=W, h=H):
    """Ivory background with a soft peach glow behind the subject."""
    w, h = w * S, h * S
    y, x = np.mgrid[0:h, 0:w]
    cx, cy = w * 0.5, h * 0.55
    d = np.sqrt(((x - cx) / (w * 0.55)) ** 2 + ((y - cy) / (h * 0.6)) ** 2)
    t = np.clip(1 - d, 0, 1) ** 1.6
    base = np.array(IVORY, float)
    glow = np.array(PEACH, float)
    img = base + (glow - base) * (t[..., None] * 0.55)
    return Image.fromarray(img.astype(np.uint8), "RGB").convert("RGBA")


def mask_from(draw_fn, size):
    m = Image.new("L", size, 0)
    draw_fn(ImageDraw.Draw(m))
    return m


def gradient_fill(size, top, bottom, angle=90):
    """Linear gradient image (RGBA) from `top` to `bottom` colour."""
    w, h = size
    y, x = np.mgrid[0:h, 0:w]
    a = math.radians(angle)
    proj = x * math.cos(a) + y * math.sin(a)
    t = (proj - proj.min()) / max(1, proj.max() - proj.min())
    c0, c1 = np.array(top, float), np.array(bottom, float)
    rgb = c0 + (c1 - c0) * t[..., None]
    alpha = np.full((h, w, 1), 255.0)
    return Image.fromarray(np.concatenate([rgb, alpha], 2).astype(np.uint8), "RGBA")


def paste_shape(img, mask, top, bottom, angle=90, highlight=None):
    """Fill `mask` on `img` with a gradient; optional soft highlight."""
    box = mask.getbbox()
    if not box:
        return
    fill = gradient_fill((box[2] - box[0], box[3] - box[1]), top, bottom, angle)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    layer.paste(fill, box[:2])
    layer.putalpha(mask)
    img.alpha_composite(layer)
    if highlight:
        hx, hy, hr, strength = highlight
        hl = Image.new("L", img.size, 0)
        ImageDraw.Draw(hl).ellipse((hx - hr, hy - hr * 0.7, hx + hr, hy + hr * 0.7), fill=int(255 * strength))
        hl = hl.filter(ImageFilter.GaussianBlur(hr * 0.6))
        hl = Image.fromarray(np.minimum(np.array(hl), np.array(mask)), "L")
        white = Image.new("RGBA", img.size, WHITE + (0,))
        white.putalpha(hl)
        img.alpha_composite(white)


def soft_shadow(img, box, strength=0.28, blur=18):
    """Blurred oval shadow on the ground."""
    sh = Image.new("L", img.size, 0)
    ImageDraw.Draw(sh).ellipse(box, fill=int(255 * strength))
    sh = sh.filter(ImageFilter.GaussianBlur(blur * S))
    dark = Image.new("RGBA", img.size, SAGE_DEEP + (0,))
    dark.putalpha(sh)
    img.alpha_composite(dark)


def bezier(p0, p1, p2, steps=60):
    return [
        ((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t ** 2 * p2[0],
         (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t ** 2 * p2[1])
        for t in (i / steps for i in range(steps + 1))
    ]


def stem(img, p0, p1, p2, width):
    d = ImageDraw.Draw(img)
    pts = bezier(p0, p1, p2)
    for i in range(len(pts) - 1):
        w = width * (1 - 0.45 * i / len(pts))
        d.line([pts[i], pts[i + 1]], fill=SAGE_DEEP + (255,), width=int(w))
        r = w / 2
        d.ellipse((pts[i][0] - r, pts[i][1] - r, pts[i][0] + r, pts[i][1] + r), fill=SAGE_DEEP + (255,))


def leaf(img, base, angle_deg, length, width_ratio=0.38, light=SAGE_LIGHT, dark=SAGE_DEEP):
    """A plump leaf with gradient shading and a midrib."""
    a = math.radians(angle_deg)
    ux, uy = math.cos(a), math.sin(a)
    nx, ny = -uy, ux
    tip = (base[0] + ux * length, base[1] + uy * length)
    wv = length * width_ratio
    side1 = bezier(base, (base[0] + ux * length * 0.45 + nx * wv, base[1] + uy * length * 0.45 + ny * wv), tip)
    side2 = bezier(tip, (base[0] + ux * length * 0.45 - nx * wv, base[1] + uy * length * 0.45 - ny * wv), base)
    poly = side1 + side2
    m = mask_from(lambda d: d.polygon(poly, fill=255), img.size)
    mid = (base[0] + ux * length * 0.45, base[1] + uy * length * 0.45)
    paste_shape(img, m, light, dark, angle=angle_deg + 90,
                highlight=(mid[0] + nx * wv * 0.3, mid[1] + ny * wv * 0.3, wv * 0.6, 0.35))
    ImageDraw.Draw(img).line(bezier(base, (mid[0] + nx * wv * 0.1, mid[1] + ny * wv * 0.1), tip, 30),
                             fill=SAGE_DEEP + (120,), width=max(2, int(length * 0.025)))


def flower(img, centre, r, petal=LAVENDER, petal_deep=LAVENDER_DEEP, centre_col=PEACH_DEEP, rot=0):
    cx, cy = centre
    for i in range(5):
        a = math.radians(rot + i * 72)
        px, py = cx + math.cos(a) * r * 0.62, cy + math.sin(a) * r * 0.62
        m = mask_from(lambda d: d.ellipse((px - r * 0.55, py - r * 0.55, px + r * 0.55, py + r * 0.55), fill=255), img.size)
        paste_shape(img, m, petal, petal_deep, angle=90 + rot + i * 72, highlight=(px, py - r * 0.15, r * 0.3, 0.45))
    m = mask_from(lambda d: d.ellipse((cx - r * 0.32, cy - r * 0.32, cx + r * 0.32, cy + r * 0.32), fill=255), img.size)
    paste_shape(img, m, PEACH, centre_col, highlight=(cx - r * 0.1, cy - r * 0.12, r * 0.15, 0.6))


def pot(img, cx, top_y, w, h):
    """Rounded terracotta pot with a rim, soft shading and soil."""
    bw = w * 0.72
    body = [(cx - w / 2, top_y + h * 0.18), (cx + w / 2, top_y + h * 0.18),
            (cx + bw / 2, top_y + h), (cx - bw / 2, top_y + h)]
    soft_shadow(img, (cx - w * 0.62, top_y + h * 0.9, cx + w * 0.62, top_y + h * 1.12))
    m = mask_from(lambda d: d.rounded_rectangle(
        (min(p[0] for p in body), body[0][1], max(p[0] for p in body), body[2][1]), radius=int(w * 0.08), fill=255), img.size)
    m2 = mask_from(lambda d: d.polygon(body, fill=255), img.size)
    m = Image.fromarray(np.minimum(np.array(m), np.array(m2.filter(ImageFilter.GaussianBlur(2)))), "L")
    paste_shape(img, m, (232, 160, 128), TERRACOTTA, angle=0, highlight=(cx - w * 0.2, top_y + h * 0.5, w * 0.14, 0.4))
    # rim
    rim = (cx - w * 0.56, top_y, cx + w * 0.56, top_y + h * 0.24)
    m = mask_from(lambda d: d.rounded_rectangle(rim, radius=int(h * 0.1), fill=255), img.size)
    paste_shape(img, m, (240, 182, 152), (214, 140, 108), angle=90, highlight=(cx - w * 0.25, top_y + h * 0.07, w * 0.18, 0.5))
    # soil
    m = mask_from(lambda d: d.ellipse((cx - w * 0.46, top_y - h * 0.02, cx + w * 0.46, top_y + h * 0.1), fill=255), img.size)
    paste_shape(img, m, (122, 92, 74), (92, 68, 54), angle=90)


def finish(img, name, size=(W, H)):
    OUT.mkdir(parents=True, exist_ok=True)
    out = img.resize(size, Image.LANCZOS).convert("RGB")
    path = OUT / f"{name}.webp"
    out.save(path, "WEBP", quality=86, method=6)
    print(f"wrote {path} ({path.stat().st_size // 1024} KB)")


# ------------------------------------------------------- the illustrations

def journey(stage):
    """Baby Journey: one plant growing over the three trimesters."""
    img = canvas()
    cx = W * S / 2
    pot_top = H * S * 0.6
    pot(img, cx, pot_top, W * S * 0.34, H * S * 0.33)
    base = (cx, pot_top + 4 * S)
    if stage == 1:
        stem(img, base, (cx - 6 * S, pot_top - 30 * S), (cx + 4 * S, pot_top - 60 * S), 9 * S)
        leaf(img, (cx + 4 * S, pot_top - 58 * S), -150, 70 * S)
        leaf(img, (cx + 4 * S, pot_top - 58 * S), -30, 64 * S)
    elif stage == 2:
        top = (cx + 6 * S, pot_top - 190 * S)
        stem(img, base, (cx - 30 * S, pot_top - 100 * S), top, 14 * S)
        for (y, ang, ln) in [(40, -160, 110), (70, -20, 115), (110, -165, 100), (140, -15, 95), (170, -150, 80)]:
            leaf(img, (cx - 14 * S + (y / 6) * S, pot_top - y * S), ang, ln * S)
        m = mask_from(lambda d: d.ellipse((top[0] - 16 * S, top[1] - 26 * S, top[0] + 16 * S, top[1] + 8 * S), fill=255), img.size)
        paste_shape(img, m, PEACH, PEACH_DEEP, highlight=(top[0] - 4 * S, top[1] - 14 * S, 6 * S, 0.6))
        leaf(img, (top[0], top[1]), -125, 34 * S, 0.5)
        leaf(img, (top[0], top[1]), -55, 34 * S, 0.5)
    else:
        main_top = (cx + 10 * S, pot_top - 250 * S)
        stem(img, base, (cx - 40 * S, pot_top - 130 * S), main_top, 16 * S)
        side = (cx - 120 * S, pot_top - 190 * S)
        stem(img, (cx - 18 * S, pot_top - 90 * S), (cx - 70 * S, pot_top - 120 * S), side, 10 * S)
        side2 = (cx + 120 * S, pot_top - 170 * S)
        stem(img, (cx - 10 * S, pot_top - 120 * S), (cx + 60 * S, pot_top - 130 * S), side2, 10 * S)
        for (x, y, ang, ln) in [(-10, 50, -165, 120), (-6, 80, -15, 125), (-26, 130, -160, 105),
                                (-20, 160, -25, 100), (-40, 205, -150, 85), (-60, 110, -120, 80)]:
            leaf(img, (cx + x * S, pot_top - y * S), ang, ln * S)
        flower(img, main_top, 46 * S, rot=10)
        flower(img, side, 36 * S, petal=PEACH, petal_deep=PEACH_DEEP, centre_col=(200, 120, 90), rot=30)
        flower(img, side2, 34 * S, rot=50)
    finish(img, ["journey_stage1_seed", "journey_stage2_sprout", "journey_stage3_bloom"][stage - 1])


def water_glass():
    """Companion: a steel tumbler of water with a sprig of mint."""
    img = canvas()
    cx, top, bot = W * S / 2, H * S * 0.28, H * S * 0.82
    wt, wb = 190 * S, 150 * S
    soft_shadow(img, (cx - wt * 0.75, bot - 20 * S, cx + wt * 0.75, bot + 40 * S), 0.3)
    body = [(cx - wt / 2, top), (cx + wt / 2, top), (cx + wb / 2, bot), (cx - wb / 2, bot)]
    m = mask_from(lambda d: d.polygon(body, fill=255), img.size).filter(ImageFilter.GaussianBlur(1.5))
    # Round steel tumbler: smooth light/dark shading across its width,
    # brightest a little left of centre, darker at both edges.
    w_img, h_img = img.size
    xs = np.arange(w_img)
    u = np.clip((xs - (cx - wt / 2)) / wt, 0, 1)  # 0 at left edge, 1 at right
    shade = 0.55 + 0.45 * np.cos((u - 0.35) * math.pi * 1.1)
    shade += 0.25 * np.exp(-((u - 0.28) ** 2) / 0.002)  # crisp highlight streak
    shade = np.clip(shade, 0, 1.15)
    dark_c, light_c = np.array((120, 132, 128), float), np.array((236, 240, 238), float)
    row = dark_c + (light_c - dark_c) * np.clip(shade, 0, 1)[:, None]
    row = np.clip(row + 30 * np.clip(shade - 1, 0, 1)[:, None], 0, 255)
    steel = np.broadcast_to(row, (h_img, w_img, 3))
    layer = Image.fromarray(np.dstack([steel, np.array(m)]).astype(np.uint8), "RGBA")
    img.alpha_composite(layer)
    # water surface
    m = mask_from(lambda d: d.ellipse((cx - wt * 0.47, top + 20 * S, cx + wt * 0.47, top + 52 * S), fill=255), img.size)
    paste_shape(img, m, (214, 236, 240), (160, 200, 210), angle=90, highlight=(cx - 30 * S, top + 30 * S, 20 * S, 0.7))
    # rim
    ImageDraw.Draw(img).ellipse((cx - wt / 2, top - 6 * S, cx + wt / 2, top + 30 * S), outline=(200, 206, 203, 255), width=6 * S)
    # A few mint leaves lying on the table beside the tumbler.
    base = (cx + 135 * S, bot - 4 * S)
    stem(img, base, (base[0] + 40 * S, base[1] - 6 * S), (base[0] + 80 * S, base[1] - 22 * S), 6 * S)
    leaf(img, (base[0] + 30 * S, base[1] - 4 * S), -70, 70 * S, 0.5)
    leaf(img, (base[0] + 55 * S, base[1] - 10 * S), -20, 72 * S, 0.5)
    leaf(img, (base[0] + 78 * S, base[1] - 20 * S), -55, 60 * S, 0.5)
    finish(img, "wellbeing_water")


if __name__ == "__main__":
    for s in (1, 2, 3):
        journey(s)
    water_glass()
