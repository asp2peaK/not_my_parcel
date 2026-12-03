# Листы 88-103: по два клиента на листе (4 ряда по 4 кадра), свои клиенты районов и приспешники босса.
# Нарезает только те листы, что уже лежат в art_src. Запуск: python3 tools/import_art_v21.py
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from import_art import load_rgba, find_items, crop_scaled, save, SRC
from import_art_v10 import clean_specks, frames_on_canvas

SHEETS = {88: ("farmer", "granny"), 89: ("bard", "miller"), 90: ("shepherd", "frogprince"),
          91: ("kikimora", "shroom"), 92: ("leshy", "lizard"), 93: ("mummy", "necro"),
          94: ("undertaker", "banshee"), 95: ("zombie", "knight"), 96: ("princess", "jester"),
          97: ("wizard", "guard"), 98: ("yeti", "snowman"), 99: ("icewitch", "polarbear"),
          100: ("berserker", "cultist"), 101: ("imp", "darkknight"), 102: ("gargoyle", "puppet"),
          103: ("minion_a", "minion_b")}
# рост в пикселях кадра (человек-клиент ~95)
H = {"farmer": 96, "granny": 76, "bard": 94, "miller": 100, "shepherd": 88, "frogprince": 80,
     "kikimora": 92, "shroom": 66, "leshy": 118, "lizard": 96, "mummy": 96, "necro": 92,
     "undertaker": 110, "banshee": 98, "zombie": 94, "knight": 102, "princess": 100, "jester": 90,
     "wizard": 104, "guard": 100, "yeti": 124, "snowman": 90, "icewitch": 100, "polarbear": 112,
     "berserker": 116, "cultist": 98, "imp": 70, "darkknight": 120, "gargoyle": 88, "puppet": 92,
     "minion_a": 80, "minion_b": 82}
# второй вариант листа: из него берётся только этот клиент (93: некромант лучше вышел на другой попытке)
ALT = {"necro": "93b"}
NAMES = ["idle", "walk", "walk2", "happy", "angry", "back", "back_walk", "back_walk2"]


def main():
    for n, kinds in sorted(SHEETS.items()):
        if not os.path.exists(os.path.join(SRC, "sheet%d.png" % n)):
            continue
        a0 = clean_specks(load_rgba(n))
        it0 = find_items(a0, 4, 4)
        for ki, kind in enumerate(kinds):
            a, it = a0, it0
            if kind in ALT and os.path.exists(os.path.join(SRC, "sheet%s.png" % ALT[kind])):
                a = clean_specks(load_rgba(ALT[kind]))
                it = find_items(a, 4, 4)
            boxes = it[ki * 8:ki * 8 + 8]
            scale = H[kind] / float(boxes[0][3] - boxes[0][1])
            fr = frames_on_canvas([crop_scaled(a, b, scale) for b in boxes])
            for name, f in zip(NAMES, fr):
                save(f, "chars/%s_%s.png" % (kind, name))
            print(n, kind, fr[0].shape)


if __name__ == "__main__":
    main()
