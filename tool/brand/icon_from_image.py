"""Builds every Android launcher icon size from tool/brand/source_icon.png.

The artwork sits on a dark navy gradient. It is placed inside the adaptive
icon's safe zone (66 of 108 dp) on a square canvas whose surrounding colour
continues the image's own edge colours, with a soft feather so no seam shows.
That canvas is the adaptive icon's background layer (the foreground layer is
transparent), so every launcher mask shape crops it cleanly.

Usage: python3 tool/brand/icon_from_image.py android/app/src/main/res assets/branding
"""
import os, sys
from PIL import Image, ImageDraw, ImageFilter

RES, ASSETS = sys.argv[1], sys.argv[2]
SRC = os.path.join(os.path.dirname(__file__), 'source_icon.png')
CANVAS = 1296            # 108 dp at 12 px/dp
ART_H = 70 / 108         # artwork height as a share of the canvas

src = Image.open(SRC).convert('RGB')
h = int(CANVAS * ART_H); w = round(src.width * h / src.height)
art = src.resize((w, h), Image.LANCZOS)

# Fill: each canvas row takes the mean of the artwork's left and right edge
# colours at that height (clamped above and below the artwork).
x0 = (CANVAS - w) // 2; y0 = (CANVAS - h) // 2
canvas = Image.new('RGB', (CANVAS, CANVAS))
px = art.load(); d = ImageDraw.Draw(canvas)
def edge(y):
    y = min(max(y, 0), h - 1)
    cols = [px[x, y] for x in (0, 1, 2, w - 3, w - 2, w - 1)]
    return tuple(sum(c[i] for c in cols) // len(cols) for i in range(3))
rows = [edge(y - y0) for y in range(CANVAS)]
# Smooth vertically so clamped regions blend.
for y in range(CANVAS):
    lo, hi = max(0, y - 40), min(CANVAS, y + 41)
    c = tuple(sum(r[i] for r in rows[lo:hi]) // (hi - lo) for i in range(3))
    d.line([(0, y), (CANVAS, y)], fill=c)

# Feathered paste.
mask = Image.new('L', (w, h), 0)
f = int(min(w, h) * 0.06)
ImageDraw.Draw(mask).rectangle([f, f, w - f, h - f], fill=255)
mask = mask.filter(ImageFilter.GaussianBlur(f / 2))
canvas.paste(art, (x0, y0), mask)

def save(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True); img.save(path, optimize=True)

dens = [('mdpi', 1), ('hdpi', 1.5), ('xhdpi', 2), ('xxhdpi', 3), ('xxxhdpi', 4)]
for name, s in dens:
    # Adaptive background layer: 108 dp.
    save(canvas.resize((round(108 * s),) * 2, Image.LANCZOS),
         f'{RES}/mipmap-{name}/ic_launcher_background.png')

def legacy(px_size, round_mask=False):
    """The visible 72 dp middle, as a rounded square (or circle)."""
    m = CANVAS * 18 // 108
    crop = canvas.crop((m, m, CANVAS - m, CANVAS - m)).resize((px_size * 4,) * 2, Image.LANCZOS)
    alpha = Image.new('L', crop.size, 0); ad = ImageDraw.Draw(alpha)
    if round_mask: ad.ellipse([0, 0, crop.width - 1, crop.height - 1], fill=255)
    else: ad.rounded_rectangle([0, 0, crop.width - 1, crop.height - 1], radius=int(crop.width * 0.22), fill=255)
    out = crop.convert('RGBA'); out.putalpha(alpha)
    return out.resize((px_size,) * 2, Image.LANCZOS)

for name, s in dens:
    save(legacy(round(48 * s)), f'{RES}/mipmap-{name}/ic_launcher.png')
    save(legacy(round(48 * s), round_mask=True), f'{RES}/mipmap-{name}/ic_launcher_round.png')
save(legacy(512), f'{ASSETS}/app_icon_512.png')
save(legacy(256), f'{ASSETS}/logo.png')
