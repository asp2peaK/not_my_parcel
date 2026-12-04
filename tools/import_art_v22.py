# v0.28: эмоции (лист 104), рюкзаки (105), крылья (106), питомцы (107)
#   python3 tools/import_art_v22.py <папка с листами s104.png s105.png ...>
import sys, os
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(__file__))
from slice_sheet import magenta_mask

SRC = sys.argv[1]
R = os.path.join(os.path.dirname(__file__), "..")

def clean(im):
    a = np.array(im.convert("RGBA")); a[magenta_mask(a)] = [0, 0, 0, 0]
    # розоватая кайма от сглаживания вокруг контура
    r, g, b = a[..., 0].astype(int), a[..., 1].astype(int), a[..., 2].astype(int)
    a[(r > 150) & (b > 150) & (g < 140) & (abs(r - b) < 110)] = [0, 0, 0, 0]
    return Image.fromarray(a)

def cells(path, cols, rows):
    im = clean(Image.open(path)); W, H = im.size; out = []
    for r in range(rows):
        row = []
        for c in range(cols):
            cell = im.crop((c * W // cols, r * H // rows, (c + 1) * W // cols, (r + 1) * H // rows))
            row.append(cell.crop(cell.getbbox()) if cell.getbbox() else None)
        out.append(row)
    return out

def shrink(im, k):
    w, h = max(1, round(im.width * k)), max(1, round(im.height * k))
    a = np.array(im.resize((w, h), Image.BOX)); a[..., 3] = np.where(a[..., 3] > 110, 255, 0)
    return Image.fromarray(a)

def save(im, rel):
    p = os.path.join(R, rel); os.makedirs(os.path.dirname(p), exist_ok=True); im.save(p); print(rel, im.size)

VIEWS = ["front", "side", "back"]
s = os.path.join(SRC, "s104.png")
if os.path.exists(s):
    g = cells(s, 4, 2)
    for i in range(8):
        im = g[i // 4][i % 4]
        save(shrink(im, 34.0 / im.height), "assets/ui/emote_%d.png" % (i + 1))
s = os.path.join(SRC, "s105.png")
if os.path.exists(s):
    g = cells(s, 3, 4)
    k = 22.0 / g[0][2].width  # почтовый рюкзак сзади ~22 px шириной (спина человека ~26)
    for i, id in enumerate(["bag_mail", "bag_hike", "bag_bunny", "bag_crate"]):
        for v in range(3):
            save(shrink(g[i][v], k), "assets/acc/%s_%s.png" % (id, VIEWS[v]))
s = os.path.join(SRC, "s106.png")
if os.path.exists(s):
    g = cells(s, 3, 4)
    k = 40.0 / g[0][2].width  # крылья летучей мыши сзади ~40 px (чуть шире плеч)
    for i, id in enumerate(["wings_bat", "wings_fairy", "wings_dragon", "wings_angel"]):
        for v in range(3):
            save(shrink(g[i][v], k), "assets/acc/%s_%s.png" % (id, VIEWS[v]))
s = os.path.join(SRC, "s107.png")
if os.path.exists(s):
    g = cells(s, 4, 4)
    k = 17.0 / g[0][0].height  # крыса спереди ~17 px ростом (голова человека ~26)
    for i, id in enumerate(["pet_rat", "pet_crow", "pet_dragon", "pet_slime"]):
        for v, nm in enumerate(["front", "side", "back", "blink"]):
            save(shrink(g[i][v], k), "assets/acc/%s_%s.png" % (id, nm))
