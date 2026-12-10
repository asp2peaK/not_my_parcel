# v0.31.1: доска позора (лист 114), второй шаг фермера/бабки/пастушки (115), карточки смены (116)
#   python3 tools/import_art_v25.py <папка с листами s114.png s115.png s116.png>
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


s = os.path.join(SRC, "s114.png")
if os.path.exists(s):
    g = cells(s, 3, 1)[0]
    if not os.path.exists(os.path.join(SRC, "s125.png")):  # новая доска из листа 125
        save(shrink(g[0], 96.0 / g[0].height), "assets/props/shame_board.png")
    save(shrink(g[1], 28.0 / g[1].height), "assets/ui/shame_star.png")
    save(shrink(g[2], 28.0 / g[2].height), "assets/ui/shame_box.png")

s = os.path.join(SRC, "s115.png")
if os.path.exists(s):
    g = cells(s, 4, 1)[0]
    for im, ref, dst in zip(g, ["farmer_walk", "farmer_back_walk", "granny_walk", "shepherd_back_walk"],
                            ["farmer_walk2", "farmer_back_walk2", "granny_walk2", "shepherd_back_walk2"]):
        old = Image.open(os.path.join(R, "assets/chars/%s.png" % ref)).convert("RGBA")
        bb = old.getbbox()
        new = shrink(im, float(bb[3] - bb[1]) / im.height)
        canvas = Image.new("RGBA", old.size, (0, 0, 0, 0))
        cx = (bb[0] + bb[2]) // 2
        x = int(min(max(0, cx - new.width // 2), max(0, old.width - new.width)))
        if new.width > old.width:
            new = new.crop(((new.width - old.width) // 2, 0, (new.width - old.width) // 2 + old.width, new.height))
            x = 0
        canvas.alpha_composite(new, (x, bb[3] - new.height))
        save(canvas, "assets/chars/%s.png" % dst)

s = os.path.join(SRC, "s116.png")
if os.path.exists(s):
    g = cells(s, 3, 3)
    flat = [g[r][c] for r in range(3) for c in range(3)]
    save(shrink(flat[0], 120.0 / flat[0].height), "assets/ui/card_frame.png")
    for im, id in zip(flat[1:], ["fragile", "full", "nohints", "calm", "night", "scam", "dragon", "silence"]):
        save(shrink(im, 64.0 / im.height), "assets/ui/card_%s.png" % id)

# 0.32: мини-игра «Почтовая корзина» (лист 123)
s = os.path.join(SRC, "s123.png")
if os.path.exists(s):
    g = cells(s, 3, 2)
    flat = [g[r][c] for r in range(2) for c in range(3)]
    # у свёртка в клетке были случайные точки сверху — режем по строкам/столбцам с заметной заливкой
    def trim(im):
        a = np.array(im)[..., 3] > 0
        def run(v):  # самый длинный сплошной отрезок
            best, cur, st = (0, 0), 0, 0
            for i, x in enumerate(list(v) + [False]):
                if x:
                    if cur == 0: st = i
                    cur += 1
                else:
                    if cur > best[1] - best[0]: best = (st, st + cur)
                    cur = 0
            return best
        r0, r1 = run(a.sum(1) > 4)
        im = im.crop((0, r0, im.width, r1)); a = a[r0:r1]
        c0, c1 = run(a.sum(0) > 4)
        return im.crop((c0, 0, c1, im.height))
    flat = [trim(im) for im in flat]
    for im, id, h in zip(flat, ["mg_basket", "mg_basket_hit", "mg_crate", "mg_letter", "mg_plate", "mg_gold"],
                         [96, 96, 80, 32, 24, 32]):
        save(shrink(im, float(h) / im.height), "assets/props/%s.png" % id)

# 0.32.2: прыжок голема (лист 124: присел / в воздухе / приземлился) и новая доска почёта (125)
s = os.path.join(SRC, "s124.png")
if os.path.exists(s):
    g = cells(s, 3, 1)[0]
    k = 88.0 / g[0].height  # присевший голем чуть ниже стоящего (стоит ~104 px)
    for im, id in zip(g, ["jump_crouch", "jump_air", "jump_land"]):
        save(shrink(im, k), "assets/chars/golem_%s.png" % id)

s = os.path.join(SRC, "s125.png")
if os.path.exists(s):
    im = clean(Image.open(s)); im = im.crop(im.getbbox())
    save(shrink(im, 104.0 / im.height), "assets/props/shame_board.png")
