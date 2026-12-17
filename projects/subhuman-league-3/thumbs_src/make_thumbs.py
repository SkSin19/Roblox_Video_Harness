"""9:16 Short thumbnails: frame + grade + vignette + big two-line text + PART badge."""
import sys
from PIL import Image, ImageDraw, ImageFont, ImageEnhance, ImageFilter

S = __import__('os').path.dirname(__file__).replace('\\', '/') + '/'
OUT = sys.argv[1]
FONT = "C:/Windows/Fonts/ariblk.ttf"
W, H = 1080, 1920
RED = (235, 20, 20)
YEL = (255, 222, 0)
SAFE_X = 140  # same side margin as the editor

jobs = [
    ("p1.png", "part1_thumb.jpg", "PART 1", ("WEAKER THAN", "A CAT"), (150, 300)),
    ("p2.png", "part2_thumb.jpg", "PART 2", ("SLOWEST", "PUNCH EVER"), (150, 240)),
    ("p3.png", "part3_thumb.jpg", "PART 3", ("2 TITANS.", "0 STUDS"), (150, 280)),
]
old_jobs = [
    ("full_a.png", "part1_thumb.jpg", "PART 1", ("1,000 GUESTS.", "1,001"), (120, 330)),
    ("full_c.png", "part2_thumb.jpg", "PART 2", ("NOBODY", "MOVED"), (130, 330)),
    ("q0.png", "part3_thumb.jpg", "PART 3", ("NOTHING", "UNDER IT"), (130, 300)),
]


def fit(draw, text, max_w, size):
    while size > 40:
        f = ImageFont.truetype(FONT, size)
        if draw.textlength(text, font=f) <= max_w:
            return f
        size -= 4
    return ImageFont.truetype(FONT, size)


def text_c(draw, y, text, font, fill, stroke):
    w = draw.textlength(text, font=font)
    draw.text(((W - w) / 2, y), text, font=font, fill=fill, stroke_width=stroke, stroke_fill=(0, 0, 0))


for src, name, badge, (l1, l2), (s1, s2) in jobs:
    im = Image.open(S + src).convert("RGB").resize((W, H), Image.LANCZOS)
    if False:  # push the stranger down so the text sits above his mask
        sh = 300
        base = im.resize((W, H), Image.LANCZOS).filter(ImageFilter.GaussianBlur(30))
        base.paste(im.crop((0, 0, W, H - sh)), (0, sh))
        im = base
    im = ImageEnhance.Contrast(im).enhance(1.12)
    im = ImageEnhance.Color(im).enhance(1.08)
    # vignette + darker top band so the text pops
    mask = Image.new("L", (W, H), 0)
    md = ImageDraw.Draw(mask)
    md.ellipse((-250, -150, W + 250, H + 350), fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(160))
    dark = Image.new("RGB", (W, H), (0, 0, 0))
    im = Image.composite(im, dark, mask)
    top = Image.new("L", (W, H), 0)
    td = ImageDraw.Draw(top)
    for y in range(0, 900):
        td.line([(0, y), (W, y)], fill=int(170 * max(0, 1 - y / 900) ** 1.4))
    im = Image.composite(dark, im, top)

    d = ImageDraw.Draw(im)
    maxw = W - 2 * SAFE_X
    # PART badge
    bf = ImageFont.truetype(FONT, 58)
    bw = d.textlength(badge, font=bf)
    bx, by = (W - bw) / 2 - 28, 150
    d.rounded_rectangle((bx, by, bx + bw + 56, by + 92), radius=14, fill=RED)
    d.text((bx + 28, by + 8), badge, font=bf, fill=(255, 255, 255))
    # two lines: white, then big red
    f1 = fit(d, l1, maxw, s1)
    f2 = fit(d, l2, maxw, s2)
    y1 = 300
    text_c(d, y1, l1, f1, (255, 255, 255), 10)
    y2 = y1 + f1.size + 20
    text_c(d, y2, l2, f2, YEL, 14)
    im.save(OUT + "/" + name, quality=92)
    print("wrote", name)
