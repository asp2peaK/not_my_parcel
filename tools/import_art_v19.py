# Нарезка листов 80 (шапки, часть 3) и 81 (очки и монокль) для игрока.
# Запуск: python3 tools/import_art_v19.py  (из корня проекта)
import os, sys, json
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from import_art import load_rgba, find_items, crop_scaled, save, OUT, SRC
from PIL import Image


def load_strict(n):
    # розовые стёкла сердечек близки к фону: фоном считаем только почти чистую мадженту
    a = np.array(Image.open(os.path.join(SRC, "sheet%02d.png" % n)).convert("RGBA"))
    r, g, b = a[..., 0].astype(int), a[..., 1].astype(int), a[..., 2].astype(int)
    a[(r > 200) & (b > 200) & (g < 90)] = [0, 0, 0, 0]
    return a
from import_art_v10 import clean_specks, RACE_ACC

VIEWS = ["front", "side", "back"]
HATS3 = ["tophat", "fez", "party", "beret", "straw", "mushroom"]
FACE2 = ["hearts", "stars", "monocle", "glasses3d"]
# ширина вещи относительно ширины головы человека (у монокля — по ширине одного глаза с цепочкой)
W = {"tophat": 0.95, "fez": 0.7, "party": 0.65, "beret": 1.1, "straw": 1.4, "mushroom": 1.15,
     "hearts": 0.8, "stars": 0.82, "monocle": 0.42, "glasses3d": 0.88}


def main():
    meta_p = os.path.join(OUT, "players", "meta.json")
    meta = json.load(open(meta_p))
    head_w = meta["human"]["frames"]["front_idle"]["w"]
    for sheet, names, nviews in [(80, HATS3, 3), (81, FACE2, 2)]:
        a = clean_specks(load_strict(sheet) if sheet == 81 else load_rgba(sheet), 150)
        it = find_items(a, nviews, len(names))
        for vi in range(nviews):
            for k, name in enumerate(names):
                b = it[vi * len(names) + k]
                fb = it[k]
                scale = head_w * W[name] / (fb[2] - fb[0])
                f = crop_scaled(a, b, scale)
                save(f, "acc/%s_%s.png" % (name, VIEWS[vi]))
                for race, (hk, fk) in RACE_ACC.items():
                    save(crop_scaled(a, b, scale * (hk if name in HATS3 else fk)), "acc/%s/%s_%s.png" % (race, name, VIEWS[vi]))
                meta.setdefault("acc", {}).setdefault(name, {})[VIEWS[vi]] = [int(f.shape[1]), int(f.shape[0])]
    json.dump(meta, open(meta_p, "w"), indent=1)


if __name__ == "__main__":
    main()
