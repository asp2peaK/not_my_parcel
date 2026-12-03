# Листы 77-79: значки кусков склада, бумбокс, шкала силы броска.
# Запуск: python3 tools/import_art_v18.py  (из корня проекта)
import os, sys, json
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from import_art import load_rgba, save, OUT


def spans(mask1d, min_gap):
    """Отрезки, где есть пиксели; дырки короче min_gap склеиваем (пунктир, ноты)."""
    idx = np.where(mask1d)[0]
    if len(idx) == 0:
        return []
    out = [[idx[0], idx[0]]]
    for i in idx[1:]:
        if i - out[-1][1] <= min_gap:
            out[-1][1] = i
        else:
            out.append([i, i])
    return [(a, b + 1) for a, b in out]


def bbox(a, x1, x2, y1=0, y2=None):
    sub = a[y1:y2, x1:x2, 3] > 0
    ys = np.where(sub.any(1))[0]
    xs = np.where(sub.any(0))[0]
    return (x1 + xs[0], y1 + ys[0], x1 + xs[-1] + 1, y1 + ys[-1] + 1)


def scaled(a, box, scale):
    x1, y1, x2, y2 = box
    im = Image.fromarray(a[y1:y2, x1:x2])
    w, h = max(1, round(im.width * scale)), max(1, round(im.height * scale))
    arr = np.array(im.resize((w, h), Image.BOX))
    arr[..., 3] = np.where(arr[..., 3] > 110, 255, 0)
    return arr


def items_in_row(a, min_gap=40, y1=0, y2=None):
    cols = (a[y1:y2, :, 3] > 0).sum(0) > 1
    return [bbox(a, x1, x2, y1, y2) for x1, x2 in spans(cols, min_gap) if x2 - x1 > 20]


def icon(a, box, h=24):
    return scaled(a, box, h / (box[3] - box[1]))


def sheet77():
    a = load_rgba(77)
    it = items_in_row(a)
    assert len(it) == 4, it
    for name, b in zip(["up_wing_l", "up_wing_r", "up_expand", "up_pieces"], it):
        save(icon(a, b), "ui/%s.png" % name)
    print("77:", len(it))


def sheet78():
    a = load_rgba(78)
    it = items_in_row(a)
    assert len(it) == 3, it
    off, on = it[0], it[1]
    # выкл и вкл — одним масштабом и на одном холсте, низ корпуса совпадает
    scale = 96 / (off[3] - off[1])
    f_off, f_on = scaled(a, off, scale), scaled(a, on, scale)
    W = max(f_off.shape[1], f_on.shape[1])
    H = max(f_off.shape[0], f_on.shape[0])
    for name, f in (("boombox_off", f_off), ("boombox_on", f_on)):
        c = np.zeros((H, W, 4), np.uint8)
        x = (W - f.shape[1]) // 2
        c[H - f.shape[0]:, x:x + f.shape[1]] = f
        save(c, "props/%s.png" % name)
    save(icon(a, it[2]), "ui/up_boombox.png")
    print("78: boombox", W, H)


def sheet79():
    a = load_rgba(79)
    rows = spans((a[..., 3] > 0).sum(1) > 1, 12)
    assert len(rows) == 3, rows
    frame = items_in_row(a, 40, *rows[0])[0]
    fill = items_in_row(a, 40, *rows[1])[0]
    # указатель и значки по высоте задевают друг друга: указатель — средняя колонка сверху,
    # значки — всё, что ниже его острия
    y1, y2 = rows[2]
    mid = [b for b in items_in_row(a, 40, y1, y2) if b[0] < a.shape[1] / 2 < b[2]][0]
    col = (a[y1:y2, mid[0]:mid[2], 3] > 0).sum(1)
    # острие указателя: первая почти пустая строка после его верха
    tip = y1 + int(np.where(col[5:] < 3)[0][0]) + 5
    marker = bbox(a, mid[0], mid[2], y1, tip)
    icons = items_in_row(a, 40, tip, y2)
    assert len(icons) == 3, icons
    scale = 300 / (frame[2] - frame[0])  # шкала ~300 px в окне 640x360
    f = scaled(a, frame, scale)
    save(f, "ui/throw_frame.png")
    save(scaled(a, fill, scale), "ui/throw_fill.png")
    # где в рамке тёмная прорезь: туда кладём заливку
    # прорезь — серая (без синевы обводки), ищем в исходнике и переводим в масштаб
    src = a[frame[1]:frame[3], frame[0]:frame[2], :3].astype(int)
    mx, mn = src.max(-1), src.min(-1)
    sl = (mx - mn < 14) & (src.mean(-1) > 22) & (src.mean(-1) < 70)
    rr = np.where(sl.sum(1) > sl.shape[1] * 0.5)[0]
    cc = np.where(sl[rr].sum(0) > len(rr) * 0.5)[0]
    slot = [int(round(v * scale)) for v in (cc[0], rr[0], cc[-1] + 1 - cc[0], rr[-1] + 1 - rr[0])]
    save(scaled(a, marker, scale * 0.8), "ui/throw_marker.png")
    for name, b in zip(["weak", "normal", "strong"], icons):
        save(icon(a, b, 22), "ui/throw_%s.png" % name)
    with open(os.path.join(OUT, "ui", "throw_meter.json"), "w") as fh:
        json.dump({"slot": slot}, fh)
    print("79: frame", f.shape[1], f.shape[0], "slot", slot)


if __name__ == "__main__":
    sheet77()
    sheet78()
    sheet79()
