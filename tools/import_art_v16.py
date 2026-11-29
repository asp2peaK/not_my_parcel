# Листы 71–72 (v0.16): шесть предметов декора и десять значков для магазина декора.
from import_art import load_rgba, find_items, crop_scaled, save
from import_art_v10 import clean_specks

PROPS = ["cactus", "gumball", "fishbowl", "piggy", "snowglobe", "candle"]
ICONS = ["lamp", "armchair", "barrel", "bookcase", "cactus", "gumball", "fishbowl", "piggy", "snowglobe", "candle"]


def props():
    a = clean_specks(load_rgba(71))
    items = find_items(a, 2, 3)
    for name, b in zip(PROPS, items):
        save(crop_scaled(a, b, 64.0 / (b[3] - b[1])), "props/decor_%s.png" % name)
    print("props", len(items))


def icons():
    a = clean_specks(load_rgba(72))
    items = find_items(a, 2, 5)
    for name, b in zip(ICONS, items):
        save(crop_scaled(a, b, 24.0 / (b[3] - b[1])), "decor/icon_%s.png" % name)
    print("icons", len(items))


if __name__ == "__main__":
    props()
    icons()
