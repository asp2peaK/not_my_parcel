# Листы 82-87: девушки-игроки (тело 12 кадров, жест «нажать», лежат после удара) и значки пола.
# Файлы как у парней, но с суффиксом _f у расы: players/human_f_0_front_idle.png, meta["human_f"].
# Масштаб подбирается так, чтобы голова была той же ширины, что у парня этой расы: шапки и очки общие.
# Запуск: python3 tools/import_art_v20.py  (из корня проекта)
import os, sys, json
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from import_art import load_rgba, find_items, crop_scaled, save, OUT
from import_art_v10 import clean_specks, frames_on_canvas, detect_skin, is_apron, head_info, SKINS, VIEWS, POSES
from import_art_v17 import fill_holes, legs_cx
from recolor_skins import skin_mask, recolor

RACES = [(82, "human"), (83, "goblin"), (84, "orc")]


def write_frame(meta_r, race, key, f, ref, name):
    """Фартук отдельным серым слоем, кожа в 3 оттенка (оттенок 0 = как у парня)."""
    if name is not None:
        meta_r["frames"][name] = head_info(f)
    ap = is_apron(f)
    apron = np.zeros_like(f)
    lum = f[..., :3].astype(float).mean(2)
    norm = np.clip(lum / max(1.0, lum[ap].max() if ap.any() else 1.0) * 255, 0, 255).astype(np.uint8)
    for c in range(3):
        apron[ap, c] = norm[ap]
    apron[ap, 3] = 255
    save(apron, "players/%s_f_%s_apron.png" % (race, key))
    body = f.copy()
    body[ap] = 0
    m = skin_mask(body, ref, race)
    for si, tgt in enumerate(SKINS[race]):
        save(recolor(body, m, ref, tgt), "players/%s_f_%d_%s.png" % (race, si, key))


def bodies(meta):
    out = {}
    for sheet, race in RACES:
        a = clean_specks(load_rgba(sheet))
        it = find_items(a, 3, 4)
        raw = crop_scaled(a, it[0], 1.0)
        male_w = meta[race]["frames"]["front_idle"]["w"]
        s_head = male_w / float(head_info(raw)["w"])
        s_h = (meta[race]["h"] - 1) / float(it[0][3] - it[0][1])
        # компромисс: голова почти как у парня (шапки садятся), но и рост почти тот же
        scale = (s_head * s_h) ** 0.5
        fr = frames_on_canvas([crop_scaled(a, b, scale) for b in it])
        ref = detect_skin(fr, race)
        k = race + "_f"
        meta[k] = {"h": fr[0].shape[0], "w": fr[0].shape[1], "frames": {}, "skin_ref": [int(v) for v in ref]}
        for i, f in enumerate(fr):
            name = "%s_%s" % (VIEWS[i // 4], POSES[i % 4])
            write_frame(meta[k], race, name, f, ref, name)
        h_body = fr[0].shape[0]
        print(race, "female scale %.3f" % scale, "h", h_body, "(male h %d)" % meta[race]["h"],
              "head w", meta[k]["frames"]["front_idle"]["w"], "male", male_w)
        out[race] = h_body
    return out


def press(meta, heights):
    a = clean_specks(load_rgba(85))
    it = find_items(a, 3, 3)
    for r, (_, race) in enumerate(RACES):
        k = race + "_f"
        boxes = it[r * 3:r * 3 + 3]
        for b in boxes:
            x1, y1, x2, y2 = b
            sub = a[y1:y2, x1:x2].copy()
            fill_holes(sub, 400)
            a[y1:y2, x1:x2] = sub
        scale = (heights[race] - 1) / float(boxes[0][3] - boxes[0][1])
        frames = [crop_scaled(a, b, scale) for b in boxes]
        ref = np.array(meta[k]["skin_ref"])
        H = max(f.shape[0] for f in frames) + 1
        for view, f in zip(VIEWS, frames):
            cx = legs_cx(f)
            half = int(np.ceil(max(cx, f.shape[1] - cx))) + 1
            W = max(2 * half, meta[k]["w"])
            c = np.zeros((H, W, 4), np.uint8)
            x = int(round(W / 2.0 - cx)); y = H - f.shape[0]
            c[y:y + f.shape[0], x:x + f.shape[1]] = f
            write_frame(meta[k], race, "%s_press" % view, c, ref, "%s_press" % view)


def down(meta, heights):
    a = clean_specks(load_rgba(86))
    it = find_items(a, 3, 2)
    for r, (_, race) in enumerate(RACES):
        k = race + "_f"
        boxes = it[r * 2:r * 2 + 2]
        scale = heights[race] * 0.95 / float(boxes[0][2] - boxes[0][0])
        ref = np.array(meta[k]["skin_ref"])
        for name, b in zip(["down_back", "down_front"], boxes):
            write_frame(meta[k], race, name, crop_scaled(a, b, scale), ref, None)


def icons():
    a = load_rgba(87)
    it = find_items(a, 1, 2)
    for name, b in zip(["gender_m", "gender_f"], it):
        save(crop_scaled(a, b, 20.0 / (b[3] - b[1])), "ui/%s.png" % name)


def main():
    mp = os.path.join(OUT, "players", "meta.json")
    meta = json.load(open(mp))
    h = bodies(meta)
    press(meta, h)
    down(meta, h)
    icons()
    json.dump(meta, open(mp, "w"))


if __name__ == "__main__":
    main()
