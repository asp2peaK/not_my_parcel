# v0.29: голем спит (108), кот в шляпе (109), значок букв (110), декор (111), посылка-телепорт (112), ткани фартуков (113)
#   python3 tools/import_art_v23.py <папка с листами s108.png ...>
import sys, os, json
import numpy as np
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, os.path.dirname(__file__))
from import_art_v22 import clean, cells, shrink, save, R

SRC = sys.argv[1]

def sq(path, cols, rows, size):
    # квадратные образцы (ткань, грань коробки): режем по сетке, срезаем рамку, ужимаем без порога альфы
    im = Image.open(path).convert("RGB"); W, H = im.size; out = []
    a = np.array(im).astype(int)
    for r in range(rows):
        for c in range(cols):
            x0, y0, x1, y1 = c * W // cols, r * H // rows, (c + 1) * W // cols, (r + 1) * H // rows
            cell = a[y0:y1, x0:x1]
            mag = (cell[..., 0] > 200) & (cell[..., 2] > 200) & (cell[..., 1] < 90)
            ys, xs = np.where(~mag)
            if len(xs) == 0:
                out.append(None); continue
            m = 6  # отступ от края, чтобы не захватить кайму
            crop = im.crop((x0 + xs.min() + m, y0 + ys.min() + m, x0 + xs.max() - m, y0 + ys.max() - m))
            out.append(crop.resize((size, size), Image.BOX))
    return out

s = os.path.join(SRC, "s108.png")
if os.path.exists(s):
    g = cells(s, 4, 1)[0]
    k = 84.0 / g[0].height  # сидящий голем ~84 px (стоя 106)
    for im, nm in zip(g, ["golem_sleep", "golem_sleep2", "golem_wake", "golem_zzz"]):
        save(shrink(im, k), "assets/chars/%s.png" % nm)
s = os.path.join(SRC, "s109.png")
if os.path.exists(s):
    g = cells(s, 3, 2)
    fr = g[0] + g[1]
    k = 51.0 / fr[0].width  # как старый cat_hat.png (51 px)
    for im, nm in zip(fr, ["sleep", "wake", "purr", "belly", "stretch", "angry"]):
        save(shrink(im, k), "assets/props/cat_hat_%s.png" % nm)
    save(shrink(fr[0], k), "assets/props/cat_hat.png")
s = os.path.join(SRC, "s110.png")
if os.path.exists(s):
    g = cells(s, 2, 1)[0]
    save(shrink(g[0], 24.0 / g[0].height), "assets/ui/up_letters.png")
s = os.path.join(SRC, "s111.png")
if os.path.exists(s):
    g = cells(s, 4, 1)[0]
    for im, nm, h in zip(g, ["barrel", "lamp", "armchair", "bookcase"], [72, 110, 80, 110]):
        save(shrink(im, float(h) / im.height), "assets/props/decor_%s.png" % nm)
s = os.path.join(SRC, "s112.png")
if os.path.exists(s):
    faces = sq(s, 3, 1, 128)[:2]
    g = cells(s, 3, 1)[0]
    save(shrink(g[2], 64.0 / g[2].height), "assets/props/tele_flash.png")
    font = ImageFont.truetype(os.path.join(R, "fonts", "DejaVuSans-Bold.ttf"), 30)
    lat = {"А": "A", "Б": "B", "В": "V", "Г": "G", "Д": "D", "К": "K", "М": "M"}
    for idx, code in [(36, "Б-41"), (37, "К-37")]:
        for folder, cd in [("boxes", code), ("boxes_en", lat[code[0]] + code[1:])]:
            for fi, suffix in [(0, ""), (1, "_b")]:
                atlas = Image.new("RGB", (384, 256))
                for fy in range(2):
                    for fx in range(3):
                        f = faces[fi].copy(); d = ImageDraw.Draw(f)
                        bb = d.textbbox((0, 0), cd, font=font); tw, th = bb[2] - bb[0], bb[3] - bb[1]
                        d.rectangle([64 - tw // 2 - 8, 64 - th // 2 - 6, 64 + tw // 2 + 8, 64 + th // 2 + 8], fill=(255, 250, 240),
                                    outline=(20, 10, 10), width=3)
                        d.text((64 - tw // 2 - bb[0], 64 - th // 2 - bb[1]), cd, font=font, fill=(20, 10, 10))
                        atlas.paste(f, (fx * 128, fy * 128))
                p = os.path.join(R, "assets", folder, "box_%02d%s.png" % (idx, suffix)); atlas.save(p); print(p)
s = os.path.join(SRC, "s113.png")
if os.path.exists(s):
    for im, nm in zip(sq(s, 4, 2, 32), ["gold", "denim", "leather", "camo", "galaxy", "flame", "dragon", "velvet"]):
        save(im.convert("RGBA"), "assets/acc/fabric_%s.png" % nm)
