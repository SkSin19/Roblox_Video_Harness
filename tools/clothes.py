"""Draw original classic-template (585x559) shirts and pants for the cast."""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)
W, H = 585, 559
# classic template regions (x, y, w, h)
TORSO_FRONT = (231, 74, 128, 128)
TORSO_BACK = (427, 74, 128, 128)
TORSO_L, TORSO_R = (165, 74, 64, 128), (361, 74, 64, 128)
TORSO_UP, TORSO_DOWN = (231, 8, 128, 64), (231, 204, 128, 64)
ARM_R = [(217, 355, 64, 128), (19, 355, 64, 128), (85, 355, 64, 128), (151, 355, 64, 128), (217, 289, 64, 64), (217, 485, 64, 64)]
ARM_L = [(308, 355, 64, 128), (506, 355, 64, 128), (374, 355, 64, 128), (440, 355, 64, 128), (308, 289, 64, 64), (308, 485, 64, 64)]


def shade(c, f):
    return tuple(max(0, min(255, int(v * f))) for v in c)


def base(color):
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for r in [TORSO_FRONT, TORSO_BACK, TORSO_L, TORSO_R, TORSO_UP, TORSO_DOWN] + ARM_R + ARM_L:
        x, y, w, h = r
        d.rectangle([x, y, x + w - 1, y + h - 1], fill=color + (255,))
    return im, d


def hoodie(name, color, logo=None, sleeves_short=False, skin=None):
    im, d = base(color)
    x, y, w, h = TORSO_FRONT
    dark = shade(color, 0.75)
    # hood edge + drawstrings
    d.polygon([(x + 34, y), (x + 64, y + 26), (x + 94, y)], fill=shade(color, 0.85))
    d.line([(x + 34, y), (x + 64, y + 26), (x + 94, y)], fill=dark, width=3)
    d.line([(x + 56, y + 22), (x + 54, y + 56)], fill=(245, 245, 245), width=3)
    d.line([(x + 72, y + 22), (x + 74, y + 56)], fill=(245, 245, 245), width=3)
    # kangaroo pocket
    d.rounded_rectangle([x + 22, y + 78, x + 106, y + 118], 8, fill=shade(color, 0.9), outline=dark, width=3)
    # hem + cuffs
    d.rectangle([x, y + h - 10, x + w - 1, y + h - 1], fill=dark)
    for arm in ARM_R[:4] + ARM_L[:4]:
        ax, ay, aw, ah = arm
        if sleeves_short and skin:
            d.rectangle([ax, ay + 56, ax + aw - 1, ay + ah - 1], fill=skin + (255,))
            d.rectangle([ax, ay + 48, ax + aw - 1, ay + 56], fill=dark)
        else:
            d.rectangle([ax, ay + ah - 12, ax + aw - 1, ay + ah - 1], fill=dark)
    if logo:
        logo(d, x, y)
    im.save(OUT / f"{name}_shirt.png")


def cardigan(name, color, under):
    im, d = base(color)
    x, y, w, h = TORSO_FRONT
    dark = shade(color, 0.72)
    d.polygon([(x + 40, y), (x + 88, y), (x + 76, y + 128), (x + 52, y + 128)], fill=under)
    d.line([(x + 40, y), (x + 52, y + 128)], fill=dark, width=4)
    d.line([(x + 88, y), (x + 76, y + 128)], fill=dark, width=4)
    for by in (30, 60, 90):
        d.ellipse([x + 32, y + by, x + 40, y + by + 8], fill=(250, 230, 160))
    d.rectangle([x + 10, y + 84, x + 34, y + 104], outline=dark, width=3)
    d.rectangle([x + 94, y + 84, x + 118, y + 104], outline=dark, width=3)
    im.save(OUT / f"{name}_shirt.png")


def suit(name, color, tie):
    im, d = base(color)
    x, y, w, h = TORSO_FRONT
    dark = shade(color, 0.7)
    d.polygon([(x + 38, y), (x + 90, y), (x + 64, y + 70)], fill=(250, 250, 250))
    d.polygon([(x + 58, y + 6), (x + 70, y + 6), (x + 74, y + 60), (x + 64, y + 72), (x + 54, y + 60)], fill=tie)
    d.line([(x + 38, y), (x + 64, y + 70), (x + 64, y + 128)], fill=dark, width=3)
    d.line([(x + 90, y), (x + 64, y + 70)], fill=dark, width=3)
    for by in (84, 104):
        d.ellipse([x + 70, y + by, x + 78, y + by + 8], fill=dark)
    d.rectangle([x + 92, y + 30, x + 116, y + 36], fill=dark)
    im.save(OUT / f"{name}_shirt.png")


def tee(name, color, art, skin):
    hoodie_like = False
    im, d = base(color)
    x, y, w, h = TORSO_FRONT
    dark = shade(color, 0.75)
    d.arc([x + 40, y - 14, x + 88, y + 18], 0, 180, fill=dark, width=4)
    for arm in ARM_R[:4] + ARM_L[:4]:
        ax, ay, aw, ah = arm
        d.rectangle([ax, ay + 50, ax + aw - 1, ay + ah - 1], fill=skin + (255,))
        d.rectangle([ax, ay + 44, ax + aw - 1, ay + 50], fill=dark)
    art(d, x, y)
    im.save(OUT / f"{name}_shirt.png")


def pants(name, color, belt=(60, 40, 30), shoes=None):
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    dark = shade(color, 0.75)
    # torso region (lower) + legs use the same layout as arms
    for r in [TORSO_FRONT, TORSO_BACK, TORSO_L, TORSO_R, TORSO_DOWN] + ARM_R + ARM_L:
        rx, ry, rw, rh = r
        d.rectangle([rx, ry, rx + rw - 1, ry + rh - 1], fill=color + (255,))
    x, y, w, h = TORSO_FRONT
    d.rectangle([x, y + 96, x + w - 1, y + 106], fill=belt)
    d.rectangle([x + 56, y + 95, x + 72, y + 107], outline=(220, 190, 80), width=3)
    d.line([(x + 64, y + 106), (x + 64, y + 127)], fill=dark, width=3)
    for leg in ARM_R[:4] + ARM_L[:4]:
        lx, ly, lw, lh = leg
        d.line([(lx + 4, ly + 6), (lx + 20, ly + 26)], fill=dark, width=3)
        if shoes:
            d.rectangle([lx, ly + lh - 18, lx + lw - 1, ly + lh - 1], fill=shoes)
    im.save(OUT / f"{name}_pants.png")


def star(d, x, y):
    cx, cy = x + 64, y + 52
    import math
    pts = []
    for i in range(10):
        r = 18 if i % 2 == 0 else 8
        a = -math.pi / 2 + i * math.pi / 5
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    d.polygon(pts, fill=(255, 220, 60), outline=(200, 150, 20))


def controller(d, x, y):
    d.rounded_rectangle([x + 36, y + 40, x + 92, y + 72], 14, fill=(40, 40, 50))
    d.rectangle([x + 46, y + 53, x + 58, y + 57], fill=(240, 240, 240))
    d.rectangle([x + 50, y + 49, x + 54, y + 61], fill=(240, 240, 240))
    d.ellipse([x + 72, y + 48, x + 78, y + 54], fill=(230, 70, 70))
    d.ellipse([x + 80, y + 56, x + 86, y + 62], fill=(70, 150, 230))


def heart(d, x, y):
    d.ellipse([x + 46, y + 36, x + 66, y + 56], fill=(255, 255, 255))
    d.ellipse([x + 62, y + 36, x + 82, y + 56], fill=(255, 255, 255))
    d.polygon([(x + 47, y + 50), (x + 81, y + 50), (x + 64, y + 74)], fill=(255, 255, 255))


def sun(d, x, y):
    d.ellipse([x + 46, y + 36, x + 82, y + 72], fill=(255, 140, 40))
    d.rectangle([x + 30, y + 80, x + 98, y + 84], fill=(255, 140, 40))


hoodie("pip", (35, 170, 195), logo=star)
cardigan("grandma", (170, 120, 200), (250, 245, 235))
tee("tobi", (80, 190, 90), controller, (150, 100, 70))
tee("mila", (255, 130, 180), heart, (255, 215, 185))
suit("teacher", (130, 90, 60), (200, 40, 40))
hoodie("mom", (220, 60, 70))
tee("kid", (255, 210, 60), sun, (250, 210, 170))
pants("pip", (55, 65, 110), shoes=(240, 240, 240))
pants("grandma", (120, 85, 150), belt=(120, 85, 150))
pants("tobi", (70, 60, 60), shoes=(230, 60, 60))
pants("mila", (80, 110, 200), shoes=(255, 255, 255))
pants("teacher", (90, 60, 40))
pants("mom", (50, 50, 70))
pants("kid", (60, 90, 160))
print("ok")
