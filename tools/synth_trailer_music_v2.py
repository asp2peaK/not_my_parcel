# Музыка трейлера 2 (0.32.4, кооп-трейлер). numpy, 44.1 кГц, стерео. Запуск: synth_trailer_music_v2.py out.wav [boom_sec]
# 120 BPM: такт = 2 с, 32 такта = 64 с. Разделы под монтаж tools/steam_media/trailer2.py:
#   0-2 пролёт (пэд + арпеджио), 3-7 тема A (работа у стойки), 8-13 хаос (быстрые барабаны),
#   14-16 кооп: стоп перед взрывом, удар на boom_sec, полутемп; 17-24 тема B (районы, дракон, босс),
#   25-27 кульминация (очередь), 28-31 финальный аккорд + хвост.
import numpy as np, wave, sys

SR = 44100
BPM = 120
BEAT = 60 / BPM
BAR = BEAT * 4
BARS = 32
TAIL = 1.0
OUT = sys.argv[1] if len(sys.argv) > 1 else "trailer_music.wav"
rng = np.random.default_rng(33)
L = np.zeros(int(SR * (BARS * BAR + TAIL)))
R = np.zeros_like(L)


def f(n):  # полутон от A4
    return 440.0 * 2 ** (n / 12)


def env_adsr(n, a=0.005, d=0.1, s=0.6, r=0.05):
    t = np.arange(n) / SR
    dur = n / SR
    e = np.where(t < a, t / a, np.where(t < a + d, 1 - (1 - s) * (t - a) / d, s))
    return e * np.clip((dur - t) / r, 0, 1)


def osc(kind, fr, d, duty=0.5, vib=0.0):
    n = int(SR * d)
    t = np.arange(n) / SR
    ph = np.cumsum(fr * (1 + vib * np.sin(2 * np.pi * 5.5 * t) * np.minimum(1, t / 0.25))) / SR
    if kind == "sq":
        return np.where(ph % 1 < duty, 1.0, -1.0)
    if kind == "tri":
        return 2 * np.abs(2 * (ph % 1) - 1) - 1
    if kind == "saw":
        return 2 * (ph % 1) - 1
    return np.sin(2 * np.pi * ph)


def put(x, t0, vol=1.0, pan=0.0):
    s = int(t0 * SR)
    e = min(len(L), s + len(x))
    if e <= s:
        return
    L[s:e] += x[:e - s] * vol * (1 - pan) / 2 * 2 ** 0.5
    R[s:e] += x[:e - s] * vol * (1 + pan) / 2 * 2 ** 0.5


def kick(t0, v=0.9):
    t = np.arange(int(SR * 0.35)) / SR
    fr = 150 * np.exp(-t * 30) + 42
    put(np.sin(2 * np.pi * np.cumsum(fr) / SR) * np.exp(-t * 8), t0, v)


def snare(t0, v=0.45):
    n = int(SR * 0.22)
    t = np.arange(n) / SR
    x = rng.uniform(-1, 1, n) * np.exp(-t * 18) + np.sin(2 * np.pi * 190 * t) * np.exp(-t * 30) * 0.6
    put(x, t0, v)


def hat(t0, v=0.12, pan=0.3, open_=False):
    n = int(SR * (0.25 if open_ else 0.05))
    t = np.arange(n) / SR
    x = rng.uniform(-1, 1, n)
    x = np.diff(x, prepend=0)  # ярче
    put(x * np.exp(-t * (12 if open_ else 70)), t0, v, pan)


def crash(t0, v=0.25):
    n = int(SR * 1.8)
    t = np.arange(n) / SR
    x = np.diff(rng.uniform(-1, 1, n), prepend=0)
    put(x * np.exp(-t * 2.2), t0, v, -0.2)



BOOM = float(sys.argv[2]) if len(sys.argv) > 2 else 29.6

# ре минор / фа мажор (полутоны от A4)
Dm, Bb, F, C, Gm, A, Am = [-7, -3, 0], [-11, -7, -4], [-4, 0, 3], [3, 7, 10], [-2, 1, 5], [0, 4, 7], [0, 3, 7]
chords = [Dm, Dm, Bb] \
    + [Dm, Bb, F, C, Dm] \
    + [Dm, Dm, Bb, Bb, C, A] \
    + [Gm, Gm, A] \
    + [Bb, C, F, Dm, Bb, C, A, A] \
    + [Dm, Bb, A] \
    + [Dm, Dm, Dm, Dm]


def sec_of(b):
    return "intro" if b < 3 else "a" if b < 8 else "chaos" if b < 14 else "coop" if b < 17 else "b" if b < 25 else "climax" if b < 28 else "end"


def tom(t0, n=0, v=0.5):
    t = np.arange(int(SR * 0.4)) / SR
    fr = (110 + n * 15) * np.exp(-t * 6) + 60
    put(np.sin(2 * np.pi * np.cumsum(fr) / SR) * np.exp(-t * 7), t0, v, 0.2 - n * 0.1)


def stab(ch, t0, v=0.07, d=0.18):
    for k, n in enumerate(ch):
        x = osc("saw", f(n), d) * env_adsr(int(SR * d), d=0.08, s=0.4, r=0.03)
        put(x, t0, v, [-0.4, 0, 0.4][k % 3])


motif_a = [(5, 1), (8, .5), (7, .5), (5, .5), (3, .5), (0, 1), (5, 1), (3, .5), (2, .5), (0, 1), (-2, 1)]
motif_a2 = [(5, 1), (8, .5), (10, .5), (12, 1), (10, .5), (8, .5), (7, 1), (5, 1), (4, 2)]
motif_b = [(12, 1.5), (10, .5), (8, 1), (7, 1), (8, 1.5), (7, .5), (5, 2), (3, 1.5), (5, .5), (7, 1), (8, 1), (7, 4)]
motif_climax = [(12, .5), (10, .5), (12, .5), (15, .5), (17, 1), (15, .5), (12, .5), (10, .5), (12, .5), (8, .5), (10, .5), (7, 2)]


def melody(seq, start_bar, vol=0.15, kind="sq", duty=0.5, oct_=0, pan=-0.15):
    t = start_bar * BAR
    for n, d in seq:
        if n is not None:
            x = osc(kind, f(n + oct_), d * BEAT * 0.92, duty, vib=0.006) * env_adsr(int(SR * d * BEAT * 0.92), d=0.15, s=0.7, r=0.04)
            put(x, t, vol, pan)
            put(x * 0.3, t + BEAT * 0.75, vol, -pan)
        t += d * BEAT


for b, ch in enumerate(chords):
    t0 = b * BAR
    sec = sec_of(b)
    root = ch[0]
    pad_v = {"intro": 0.08, "coop": 0.06, "end": 0.08}.get(sec, 0.05)
    for k, n in enumerate(ch):
        x = osc("saw", f(n - 12), BAR, vib=0.002) * env_adsr(int(SR * BAR), a=0.3 if sec == "intro" else 0.1, d=0.3, s=0.8, r=0.3)
        x = np.convolve(x, np.ones(20) / 20, mode="same")
        put(x, t0, pad_v, [-0.5, 0, 0.5][k % 3])
    if sec in ("intro", "a", "chaos", "b", "climax"):
        for k in range(16):
            n = ch[[0, 1, 2, 1][k % 4]] + (12 if k % 8 >= 4 else 0)
            x = osc("sq", f(n), BEAT * 0.2, 0.25) * env_adsr(int(SR * BEAT * 0.2), d=0.05, s=0.3)
            vv = 0.03 + 0.03 * (b / 3) if sec == "intro" else 0.055
            put(x, t0 + k * BEAT / 4, vv, 0.4 if k % 2 else -0.4)
    if sec in ("a", "chaos", "b", "climax"):
        step = 0.25 if sec in ("chaos", "climax") else 0.5
        for k in range(int(4 / step)):
            n = root - 24 + (12 if (k % 2 and step == 0.25) else 0)
            x = osc("tri", f(n), BEAT * step * 0.85) * env_adsr(int(SR * BEAT * step * 0.85), s=0.9)
            put(x, t0 + k * step * BEAT, 0.42)
    if sec in ("a", "chaos", "b", "climax"):
        for k in range(4):
            tb = t0 + k * BEAT
            if k in (0, 2) or sec in ("chaos", "climax"):
                kick(tb, 0.85 if k in (0, 2) else 0.6)
            if k in (1, 3):
                snare(tb)
            hat(tb + BEAT / 2, 0.11)
            if sec in ("chaos", "climax"):
                hat(tb + BEAT / 4, 0.07, -0.3)
                hat(tb + 3 * BEAT / 4, 0.07, -0.3)
        if sec == "chaos":
            stab(ch, t0 + BEAT * 1.5)
            stab(ch, t0 + BEAT * 3.5)
        if sec == "b" and b % 2 == 1:
            for k in range(4):
                tom(t0 + 3 * BEAT + k * BEAT / 4, k, 0.35)
    # кооп: первый такт тихий, потом стоп, удар на взрыве и полутемп
    if sec == "coop":
        for k in range(8):
            if t0 + k * BEAT / 2 < BOOM - 0.6:
                hat(t0 + k * BEAT / 2, 0.08)
        if b >= 15:
            for k in range(4):
                tb = t0 + k * BEAT
                if tb >= BOOM + 0.3:
                    if k == 0:
                        kick(tb, 0.9)
                    if k == 2:
                        snare(tb, 0.5)
                    hat(tb + BEAT / 2, 0.1)
            for k in range(8):
                tb = t0 + k * BEAT / 2
                if tb >= BOOM + 0.3:
                    n = root - 24
                    x = osc("tri", f(n), BEAT * 0.4) * env_adsr(int(SR * BEAT * 0.4), s=0.9)
                    put(x, tb, 0.38)
    if b in (3, 8, 17, 25):
        crash(t0)
    if b in (7, 24):
        for k in range(8):
            snare(t0 + 2 * BEAT + k * BEAT / 4, 0.18 + k * 0.04)
    if b == 2:
        for k in range(8):
            hat(t0 + 2 * BEAT + k * BEAT / 4, 0.03 + k * 0.012)

# подъём перед взрывом и сам удар
n = int(SR * 0.6)
t = np.arange(n) / SR
riser = np.diff(rng.uniform(-1, 1, n), prepend=0) * (t / 0.6) ** 2
put(riser, BOOM - 0.6, 0.25)
kick(BOOM, 1.2)
crash(BOOM, 0.4)
tom(BOOM, 0, 0.7)

melody([(None, 4)] + [(5, 2), (3, 1), (2, 1), (0, 4)], 0, 0.10, "tri")
melody(motif_a + motif_a2 + motif_a, 3, 0.15)
melody(motif_climax * 3, 8, 0.12, duty=0.25)
melody([(None, 4), (12, 1), (10, 1), (8, 2)], 15, 0.12, "tri")
melody(motif_b * 2, 17, 0.15, duty=0.25)
melody(motif_climax + [(12, 2), (15, 2), (17, 4)], 25, 0.15, duty=0.25)
# финальный аккорд на 28-м такте
for n in [-7, -3, 0, 5]:
    put(osc("sq", f(n + 12), 6.0, 0.5, vib=0.004) * np.exp(-np.arange(int(SR * 6.0)) / SR * 0.7), 28 * BAR, 0.06)
kick(28 * BAR, 1.0)
crash(28 * BAR, 0.35)
# мастер: мягкий лимитер и плавный хвост
mx = max(np.max(np.abs(L)), np.max(np.abs(R)))
L = np.tanh(L / mx * 1.6) / np.tanh(1.6) * 0.85
R = np.tanh(R / mx * 1.6) / np.tanh(1.6) * 0.85
n = len(L)
fade = np.ones(n)
fade[-int(SR * 1.0):] = np.linspace(1, 0, int(SR * 1.0))
L *= fade
R *= fade
data = np.empty(n * 2, dtype=np.int16)
data[0::2] = (L * 32767).astype(np.int16)
data[1::2] = (R * 32767).astype(np.int16)
with wave.open(OUT, "wb") as w:
    w.setnchannels(2)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes(data.tobytes())
print(OUT, round(n / SR, 1), "s")
