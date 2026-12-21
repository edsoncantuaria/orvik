# Gera favicon, PWA, Android, iOS e og a partir do glifo Icons.assignment_turned_in_outlined (MaterialIcons-Regular.otf do Flutter SDK, Apache-2.0).
# Uso: python3 -I app/tool/gerar_icones.py "$PWD" (na raiz do repo)
import sys
from PIL import Image, ImageDraw, ImageFont
ROOT = sys.argv[1]
FONT = '/home/edson/development/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'
CP = 0xee9b  # Icons.assignment_turned_in_outlined (Flutter Material Icons)
BAND = (0x1E, 0x2A, 0x32); MARK = (0xE8, 0x80, 0x2F); PAPER = (0xEE, 0xF1, 0xF2)

def glyph(size_px, color):
    f = ImageFont.truetype(FONT, size_px)
    im = Image.new('RGBA', (size_px * 2, size_px * 2), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.text((size_px, size_px), chr(CP), font=f, fill=color, anchor='mm')
    return im.crop(im.getbbox())

def tile(px, radius_frac, glyph_frac):
    S = px * 4
    base = Image.new('RGBA', (S, S), BAND + (255,))
    if radius_frac is not None:
        m = Image.new('L', (S, S), 0)
        ImageDraw.Draw(m).rounded_rectangle([0, 0, S - 1, S - 1], int(S * radius_frac), fill=255)
        base.putalpha(m)
    g = glyph(int(S * glyph_frac * 1.2), MARK)
    scale = S * glyph_frac / max(g.size)
    g = g.resize((int(g.width * scale), int(g.height * scale)), Image.LANCZOS)
    base.alpha_composite(g, ((S - g.width) // 2, (S - g.height) // 2))
    return base.resize((px, px), Image.LANCZOS)

def save(img, rel, flat=False):
    if flat:
        bg = Image.new('RGB', img.size, BAND); bg.paste(img, mask=img.split()[3]); img = bg
    img.save(f'{ROOT}/{rel}')

for px in (192, 512):
    save(tile(px, 0.1875, 0.58), f'app/web/icons/Icon-{px}.png')
    save(tile(px, None, 0.42), f'app/web/icons/Icon-maskable-{px}.png', flat=True)
save(tile(64, 0.1875, 0.66), 'app/web/favicon.png')
for d, px in (('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)):
    save(tile(px, 0.1875, 0.58), f'app/android/app/src/main/res/mipmap-{d}/ic_launcher.png')
ios = f'{ROOT}/app/ios/Runner/Assets.xcassets/AppIcon.appiconset'
import json, os
for e in json.load(open(f'{ios}/Contents.json'))['images']:
    w = float(e['size'].split('x')[0]) * int(e['scale'][0])
    px = int(round(w))
    # iOS aplica a mascara; arquivo opaco quadrado
    save(tile(px, None, 0.54), f'app/ios/Runner/Assets.xcassets/AppIcon.appiconset/{e["filename"]}', flat=True)

# og 1200x630: faixa carvao, marca + nome + foto
og = Image.new('RGB', (1200, 630), BAND)
t = tile(220, 0.1875, 0.58)
og.paste(t, (90, 205), t)
d = ImageDraw.Draw(og)
H = lambda s, w: ImageFont.truetype(f'{ROOT}/app/assets/fonts/Heebo-{w}.ttf', s)
d.text((350, 250), 'Orvik', font=H(120, 'SemiBold'), fill=PAPER)
d.text((354, 395), 'Ordens de serviço de campo, mesmo sem sinal', font=H(34, 'Regular'), fill=(0xB9, 0xC4, 0xCA))
d.rectangle([0, 618, 1200, 630], fill=(0xC7, 0x51, 0x09))
og.save(f'{ROOT}/app/web/og.png')
