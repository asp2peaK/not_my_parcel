# Листы 74-76: игрок жмёт кнопку (спереди, сбоку, сзади) для человека, гоблина и орка.
# Масштаб и холст подгоняются под уже нарезанные кадры игрока (ноги на месте, тело по центру холста),
# мелкие дырки внутри силуэта (кончик пальца гоблина на листе 75) заливаются цветом соседей.
# Запуск: python3 tools/import_art_v17.py  (из корня проекта)
import os, sys, json
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from import_art import load_rgba, find_items, crop_scaled, save, OUT
from import_art_v10 import clean_specks, SKINS, HEIGHTS, is_skin, is_apron, head_info


def _label(mask):
    """Связные области (4-соседство) без scipy: возвращает список массивов координат."""
    h, w = mask.shape
    seen = np.zeros_like(mask)
    comps = []
    for y0, x0 in zip(*np.where(mask)):
        if seen[y0, x0]:
            continue
        stack = [(y0, x0)]; seen[y0, x0] = True; comp = []
        while stack:
            y, x = stack.pop(); comp.append((y, x))
            for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                ny, nx = y + dy, x + dx
                if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True; stack.append((ny, nx))
        comps.append(np.array(comp))
    return comps


def fill_holes(f, max_px):
    """Прозрачные островки внутри фигуры меньше max_px пикселей закрашиваем цветом соседей."""
    tr = f[..., 3] == 0
    # всё прозрачное, что касается края кадра — фон; остальное — дырки
    h, w = tr.shape
    filled = 0
    for comp in _label(tr):
        ys, xs = comp[:, 0], comp[:, 1]
        if ys.min() == 0 or xs.min() == 0 or ys.max() == h - 1 or xs.max() == w - 1:
            continue
        if len(comp) > max_px:
            continue
        hole = np.zeros_like(tr); hole[ys, xs] = True
        # заливаем снаружи внутрь: каждый проход — среднее непрозрачных соседей
        while hole.any():
            nxt = hole.copy()
            for y, x in zip(*np.where(hole)):
                cols = []
                for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    ny, nx = y + dy, x + dx
                    if 0 <= ny < h and 0 <= nx < w and f[ny, nx, 3] > 0 and not hole[ny, nx]:
                        cols.append(f[ny, nx, :3].astype(int))
                if cols:
                    f[y, x, :3] = np.mean(cols, 0).astype(np.uint8); f[y, x, 3] = 255
                    nxt[y, x] = False
            if (nxt == hole).all():
                break
            hole = nxt
        filled += len(comp)
    return filled


def legs_cx(f):
    al = f[..., 3] > 0
    rows = np.where(al.any(1))[0]
    y0 = rows[-1] - int((rows[-1] - rows[0]) * 0.22)
    xs = np.where(al[y0:rows[-1] + 1])[1]
    return float(xs.min() + xs.max()) / 2.0


def press():
    meta = json.load(open(os.path.join(OUT, "players", "meta.json")))
    for sheet, race in [(74, "human"), (75, "goblin"), (76, "orc")]:
        a = clean_specks(load_rgba(sheet))
        it = find_items(a, 1, 4)[:3]  # 4-й кадр — зеркальный бок, он не нужен
        frames = []
        for b in it:
            x1, y1, x2, y2 = b
            sub = a[y1:y2, x1:x2].copy()
            n = fill_holes(sub, 400)
            if n:
                print(race, "filled hole px", n)
            a[y1:y2, x1:x2] = sub
        scale = HEIGHTS[race] / (it[0][3] - it[0][1])
        frames = [crop_scaled(a, b, scale) for b in it]
        ref = np.array(meta[race]["skin_ref"])
        H = max(f.shape[0] for f in frames) + 1
        for view, f in zip(["front", "side", "back"], frames):
            # холст: ноги по центру (как в кадре «стоит»), рука может торчать вбок
            cx = legs_cx(f)
            half = int(np.ceil(max(cx, f.shape[1] - cx))) + 1
            W = max(2 * half, meta[race]["w"])
            c = np.zeros((H, W, 4), np.uint8)
            x = int(round(W / 2.0 - cx)); y = H - f.shape[0]
            c[y:y + f.shape[0], x:x + f.shape[1]] = f
            name = "%s_press" % view
            meta[race]["frames"][name] = head_info(c)
            ap = is_apron(c)
            sk = is_skin(c, ref, race)
            apron = np.zeros_like(c)
            lum = c[..., :3].astype(float).mean(2)
            norm = np.clip(lum / max(1.0, lum[ap].max() if ap.any() else 1.0) * 255, 0, 255).astype(np.uint8)
            for k in range(3):
                apron[ap, k] = norm[ap]
            apron[ap, 3] = 255
            save(apron, "players/%s_%s_apron.png" % (race, name))
            for si, tgt in enumerate(SKINS[race]):
                out = c.copy()
                out[ap] = 0
                if si > 0:
                    l2 = c[..., :3].astype(float)[sk] @ np.array([0.3, 0.59, 0.11])
                    rl = float(np.dot(ref.astype(float), [0.3, 0.59, 0.11]))
                    out[sk, :3] = np.clip((l2 / max(1.0, rl))[:, None] * np.array(tgt, float), 0, 255).astype(np.uint8)
                save(out, "players/%s_%d_%s.png" % (race, si, name))
            print(race, view, c.shape, meta[race]["frames"][name])
    with open(os.path.join(OUT, "players", "meta.json"), "w") as fo:
        json.dump(meta, fo)


if __name__ == "__main__":
    press()
