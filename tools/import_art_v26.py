# v0.32: фонарик у игрока (листы 117-122: стоит/шаг спереди, сбоку, сзади; 117b-122b: второй шаг)
# Фартук на листах — пурпурные дырки внутри силуэта: делаем из них маску фартука (как *_apron.png).
#   python3 tools/import_art_v26.py <папка с листами s117.png s117b.png ...>
import os, sys, json
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from import_art import find_items, crop_scaled, save, OUT
from import_art_v10 import SKINS, is_skin, head_info, _hsv
from import_art_v17 import _label, legs_cx

SRC = sys.argv[1]
BODIES = [(117, "human"), (118, "human_f"), (119, "goblin"), (120, "goblin_f"), (121, "orc"), (122, "orc_f")]


def load(path):
    a = np.array(Image.open(path).convert("RGBA"))
    r, g, b = [a[..., i].astype(int) for i in range(3)]
    a[(np.minimum(r, b) - g > 70) & (r > 140) & (b > 140)] = 0
    # белые поля по краям листа
    wh = (r > 228) & (g > 228) & (b > 228)
    h, w = wh.shape
    for comp in _label(wh):
        ys, xs = comp[:, 0], comp[:, 1]
        if ys.min() == 0 or ys.max() == h - 1 or xs.min() == 0 or xs.max() == w - 1:
            a[ys, xs] = 0
    return a


def holes(c):
    """Прозрачные области внутри фигуры (не касаются края) — это фартук."""
    tr = c[..., 3] == 0
    h, w = tr.shape
    m = np.zeros_like(tr)
    for comp in _label(tr):
        ys, xs = comp[:, 0], comp[:, 1]
        if ys.min() == 0 or xs.min() == 0 or ys.max() == h - 1 or xs.max() == w - 1 or len(comp) < 6:
            continue
        m[ys, xs] = True
    return m


def span_fill(c, rows):
    """Запасной вариант, если в контуре фартука дырка: прозрачное между краями фигуры в строках rows."""
    m = np.zeros(c.shape[:2], bool)
    al = c[..., 3] > 0
    for y in rows:
        xs = np.where(al[y])[0]
        if len(xs) > 1:
            m[y, xs[0]:xs[-1] + 1] = ~al[y, xs[0]:xs[-1] + 1]
    return m


def cone(c):
    h, sat, v = _hsv(c[..., :3])
    return (h > 38) & (h < 64) & (v > 0.85) & (c[..., 3] > 0)


def target_h(bk, key):
    im = np.array(Image.open(os.path.join(OUT, "players", "%s_0_%s.png" % (bk, key))).convert("RGBA"))
    rows = np.where((im[..., 3] > 0).any(1))[0]
    return rows[-1] - rows[0] + 1


def main():
    meta = json.load(open(os.path.join(OUT, "players", "meta.json")))
    for n, bk in BODIES:
        race = bk.replace("_f", "")
        out = []  # (имя кадра, массив)
        a = load(os.path.join(SRC, "s%d.png" % n))
        it = find_items(a, 1, 6)[:6]
        k = target_h(bk, "front_idle") / float(it[0][3] - it[0][1])
        names = ["front_flash", "front_flash_walk", "side_flash", "side_flash_walk", "back_flash", "back_flash_walk"]
        out += [(nm, crop_scaled(a, b, k)) for nm, b in zip(names, it)]
        p2 = os.path.join(SRC, "s%db.png" % n)
        if os.path.exists(p2):
            a2 = load(p2)
            it2 = find_items(a2, 1, 3)[:3]
            k2 = target_h(bk, "front_walk2") / float(it2[0][3] - it2[0][1])
            out += [(nm, crop_scaled(a2, b, k2)) for nm, b in
                    zip(["front_flash_walk2", "side_flash_walk2", "back_flash_walk2"], it2)]
        H = max(f.shape[0] for _, f in out) + 1
        ref = np.array(meta[bk]["skin_ref"])
        canv = []
        for name, f in out:
            cx = legs_cx(f)
            half = int(np.ceil(max(cx, f.shape[1] - cx))) + 1
            W = max(2 * half, meta[bk]["w"])
            c = np.zeros((H, W, 4), np.uint8)
            x = int(round(W / 2.0 - cx)); y = H - f.shape[0]
            c[y:y + f.shape[0], x:x + f.shape[1]] = f
            canv.append((name, c, holes(c)))
        best = {}
        for name, c, ap in canv:
            v = name.split("_")[0]
            if ap.sum() > best.get(v, (0, None))[0]:
                best[v] = (ap.sum(), np.where(ap.any(1))[0])
        for name, c, ap in canv:
            v = name.split("_")[0]
            if ap.sum() < best[v][0] * 0.4:
                ap = span_fill(c, best[v][1])
            meta[bk]["frames"][name] = head_info(c)
            apron = np.zeros_like(c)
            apron[ap] = [235, 235, 235, 255]
            save(apron, "players/%s_%s_apron.png" % (bk, name))
            sk = is_skin(c, ref, race) & ~cone(c)
            for si, tgt in enumerate(SKINS[race]):
                o = c.copy()
                if si > 0:
                    l2 = c[..., :3].astype(float)[sk] @ np.array([0.3, 0.59, 0.11])
                    rl = float(np.dot(ref.astype(float), [0.3, 0.59, 0.11]))
                    o[sk, :3] = np.clip((l2 / max(1.0, rl))[:, None] * np.array(tgt, float), 0, 255).astype(np.uint8)
                save(o, "players/%s_%d_%s.png" % (bk, si, name))
            print(bk, name, c.shape, int(ap.sum()))
    with open(os.path.join(OUT, "players", "meta.json"), "w") as fo:
        json.dump(meta, fo)


if __name__ == "__main__":
    main()
