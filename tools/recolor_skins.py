# v0.18: чистая перекраска кожи игроков. Берёт оригинальные кадры *_0_*.png (кожа 0) и заново
# делает *_1_* и *_2_*: маска кожи по оттенку + дорастание на соседние пиксели того же оттенка
# (кончики ушей, кайма у шеи, румянец), перекраска по яркости в целевой цвет.
# Запуск: python3 tools/recolor_skins.py  (из корня проекта)
import os, sys, json, glob
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from import_art_v10 import SKINS, _hsv

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "players")
TOL = {"human": (30, 0.62), "goblin": (42, 0.0), "orc": (40, 0.0)}  # допуск по оттенку, мин. яркость от эталона


def skin_mask(f, ref, race):
    h, s, v = _hsv(f[..., :3])
    rh, rs, rv = [float(x.ravel()[0]) for x in _hsv(np.array(ref, np.uint8).reshape(1, 3))]
    dh, vk = TOL[race]
    dhue = np.abs((h - rh + 180) % 360 - 180)
    a = f[..., 3] > 0
    vmin = max(0.2, rv * vk)
    m = a & (dhue < dh) & (s > 0.1) & (v > vmin)
    if race == "human":
        # волосы и ботинки того же оттенка, но насыщеннее и темнее; светлая тень кожи насыщенная, но яркая
        m &= (s < 0.55) | ((s < 0.68) & (v > 0.8))
    lim = ((s < 0.6) | ((s < 0.7) & (v > 0.8))) if race == "human" else (s < 2.0)
    # дорастаем на соседей близкого оттенка (без тёмной обводки и одежды)
    for _ in range(2):
        nb = np.zeros_like(m)
        nb[1:] |= m[:-1]
        nb[:-1] |= m[1:]
        nb[:, 1:] |= m[:, :-1]
        nb[:, :-1] |= m[:, 1:]
        add = nb & ~m & a & lim & (dhue < dh + 15) & (s > 0.08) & (v > max(0.2, vmin * 0.8))
        m |= add
    return m


def recolor(f, m, ref, tgt):
    out = f.copy()
    lum = f[..., :3].astype(float) @ np.array([0.3, 0.59, 0.11])
    rl = float(np.dot(np.array(ref, float), [0.3, 0.59, 0.11]))
    k = (lum[m] / max(1.0, rl))[:, None]
    out[m, :3] = np.clip(k * np.array(tgt, float), 0, 255).astype(np.uint8)
    return out


def main():
    meta = json.load(open(os.path.join(OUT, "meta.json")))
    n = 0
    for race in ["human", "goblin", "orc"]:
        ref = meta[race]["skin_ref"]
        for p in glob.glob(os.path.join(OUT, "%s_0_*.png" % race)):
            f = np.array(Image.open(p).convert("RGBA"))
            m = skin_mask(f, ref, race)
            for si in (1, 2):
                Image.fromarray(recolor(f, m, ref, SKINS[race][si])).save(p.replace("_0_", "_%d_" % si))
                n += 1
    print("frames", n)


if __name__ == "__main__":
    main()
