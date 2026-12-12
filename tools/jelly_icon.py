#!/usr/bin/env python3
"""Generate a Candy-Crush jelly squircle icon from an app logo.

Usage:
  python jelly_icon.py logo.png --color "#7c3aed" --out myapp_jelly.png
  python jelly_icon.py logo.png --color "#22c55e" --color2 "#0ea5e9"

The logo should be a PNG with transparency (extract it from the app's .exe
at 256px for best results). Output is a 512x512 translucent jelly tile:
vivid gradient, strong white specular highlight on top, soft 3D volume,
caustic glow at the bottom, juicy rim light, logo floating inside.
"""
import argparse
from PIL import Image, ImageDraw, ImageFilter

S = 512

def hex2rgb(h):
    h = h.lstrip('#')
    return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))

def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))

def squircle_mask(size, radius_ratio=0.225):
    m = Image.new('L', (size, size), 0)
    d = ImageDraw.Draw(m)
    r = int(size * radius_ratio)
    d.rounded_rectangle([0, 0, size - 1, size - 1], radius=r, fill=255)
    return m

def make_jelly(logo_path, color, color2=None, out='jelly.png'):
    c1 = hex2rgb(color)
    c2 = hex2rgb(color2) if color2 else lerp(c1, (255, 255, 255), 0.35)
    # vertical gradient body
    body = Image.new('RGBA', (S, S))
    px = body.load()
    for y in range(S):
        col = lerp(c2, c1, y / S)
        for x in range(S):
            px[x, y] = col + (235,)
    mask = squircle_mask(S)
    tile = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    tile.paste(body, (0, 0), mask)
    # inner shading: darker bottom, lighter top
    shade = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    sp = shade.load()
    for y in range(S):
        t = y / S
        a = int(70 * max(0.0, t - 0.55) / 0.45)
        for x in range(S):
            sp[x, y] = (0, 0, 0, a)
    tile.alpha_composite(Image.composite(shade, Image.new('RGBA', (S, S), (0, 0, 0, 0)), mask))
    # specular highlight (glossy jelly top)
    gloss = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    gd = ImageDraw.Draw(gloss)
    gd.ellipse([S*0.08, -S*0.28, S*0.92, S*0.42], fill=(255, 255, 255, 165))
    gloss = gloss.filter(ImageFilter.GaussianBlur(28))
    tile.alpha_composite(Image.composite(gloss, Image.new('RGBA', (S, S), (0, 0, 0, 0)), mask))
    # caustic glow at bottom
    glow = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([S*0.15, S*0.72, S*0.85, S*1.05], fill=(255, 255, 255, 90))
    glow = glow.filter(ImageFilter.GaussianBlur(36))
    tile.alpha_composite(Image.composite(glow, Image.new('RGBA', (S, S), (0, 0, 0, 0)), mask))
    # logo floating inside with soft shadow
    logo = Image.open(logo_path).convert('RGBA')
    target = int(S * 0.62)
    logo.thumbnail((target, target), Image.LANCZOS)
    lx, ly = (S - logo.width) // 2, (S - logo.height) // 2 + 6
    shadow = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    sil = Image.new('RGBA', logo.size, (0, 0, 0, 140))
    sil.putalpha(logo.split()[3].point(lambda a: int(a * 0.55)))
    shadow.paste(sil, (lx, ly + 10), sil)
    tile.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(10)))
    tile.alpha_composite(logo, (lx, ly))
    # rim light border
    rim = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rim)
    r = int(S * 0.225)
    rd.rounded_rectangle([2, 2, S - 3, S - 3], radius=r, outline=(255, 255, 255, 120), width=4)
    tile.alpha_composite(rim.filter(ImageFilter.GaussianBlur(2)))
    tile.save(out)
    print(f'wrote {out}')

if __name__ == '__main__':
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('logo')
    ap.add_argument('--color', required=True, help='base color, e.g. #7c3aed')
    ap.add_argument('--color2', help='top gradient color (default: lighter base)')
    ap.add_argument('--out', default='jelly.png')
    a = ap.parse_args()
    make_jelly(a.logo, a.color, a.color2, a.out)
