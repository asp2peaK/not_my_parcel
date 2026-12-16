# Трейлер 2 (0.32.4): склейка клипов showcase (tr_*), титры, концовка, музыка + звуки.
# Запуск: python3 trailer2.py <en|ru> <out.mp4>
# Клипы: $MEDIA/clips/<имя>_<язык>.mp4 (1920x1080, 30 к/с), снятые scripts/showcase.gd.
# Музыка: tools/synth_trailer_music_v2.py (такт = 2 с, взрыв в кооп-сцене = BOOM).
import os, subprocess, sys, wave
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
S = os.environ.get('MEDIA', '/tmp/claude-0/media')
lang, out = sys.argv[1], sys.argv[2]
W, H, FPS = 1920, 1080, 30
FONT = ROOT + '/tools/steam_media/RussoOne-Regular.ttf'
tmp = f'{S}/tr2_{lang}'
os.makedirs(tmp, exist_ok=True)

# (клип, с какой секунды клипа, длительность, титр en, титр ru, мелкая подпись en, ru)
SEG = [
    ('fly', 0.0, 6.0, 'You run a parcel pickup point', 'Ты работаешь в пункте выдачи', '', ''),
    ('ask', 0.0, 3.5, '...for witches, orcs and skeletons', '...для ведьм, орков и скелетов', '', ''),
    ('search', 0.3, 3.5, 'Find the right box', 'Найди нужную коробку', '', ''),
    ('give', 0.0, 3.0, 'Hand it over. Get paid.', 'Выдай. Получи монеты.', '', ''),
    ('boxes', 0.6, 3.0, 'Parcels bite back', 'Посылки кусаются', '', ''),
    ('glow', 0.5, 2.0, 'Blackouts', 'Темнота', '', ''),
    ('flood', 0.5, 2.0, 'Floods!', 'Потопы!', '', ''),
    ('rush', 0.3, 2.5, 'Rush hours!', 'Наплыв клиентов!', '', ''),
    ('scam', 1.2, 2.5, 'Kick out scammers', 'Гони мошенников', '', ''),
    ('coop', 0.0, 6.0, 'Play co-op with friends', 'Играй с друзьями', '', ''),
    ('d_swamp', 0.2, 2.0, '6 districts', '6 районов', 'Rotten Swamp', 'Гнилое Болото'),
    ('d_crypt', 0.2, 2.0, '6 districts', '6 районов', 'Old Graveyard', 'Старое Кладбище'),
    ('d_castle', 0.2, 2.0, '6 districts', '6 районов', 'Royal Castle', 'Королевский Замок'),
    ('d_ice', 0.2, 2.0, '6 districts', '6 районов', 'Ice Mountains', 'Ледяные Горы'),
    ('letter', 0.3, 2.5, 'Pay tribute to the dragon', 'Плати дань дракону', '', ''),
    ('cards', 0.3, 2.5, 'Pick a card every shift', 'Выбирай карточку на смену', '', ''),
    ('boss', 1.0, 3.0, 'Beat the Dark Postmaster', 'Победи Тёмного Почтмейстера', '', ''),
    ('final', 0.0, 6.0, 'By shift 30 it is pure chaos', 'К 30-й смене начинается ад', '', ''),
]
END = 8.0
L = 1 if lang == 'ru' else 0


def run(cmd):
    subprocess.run(cmd, check=True)


def text_png(path, big, small=''):
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    f = ImageFont.truetype(FONT, 74)
    w = d.textlength(big, font=f)
    y = H - 230
    # подложка-тень для читаемости
    sh = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    ds = ImageDraw.Draw(sh)
    ds.rounded_rectangle(((W - w) / 2 - 40, y - 18, (W + w) / 2 + 40, y + 104 + (56 if small else 0)), 26, fill=(10, 5, 15, 150))
    sh = sh.filter(ImageFilter.GaussianBlur(10))
    im.alpha_composite(sh)
    d = ImageDraw.Draw(im)
    d.text(((W - w) / 2, y), big, font=f, fill=(255, 205, 90), stroke_width=6, stroke_fill=(40, 15, 45))
    if small:
        f2 = ImageFont.truetype(FONT, 44)
        w2 = d.textlength(small, font=f2)
        d.text(((W - w2) / 2, y + 96), small, font=f2, fill=(235, 235, 245), stroke_width=4, stroke_fill=(40, 15, 45))
    im.save(path)


# 1. отрезки клипов, каждый со своим титром
parts = []
t = 0.0
times = {}
for i, (clip, off, dur, en, ru, sen, sru) in enumerate(SEG):
    src = f'{S}/clips/{clip}_{lang}.mp4'
    cap = f'{tmp}/cap{i:02d}.png'
    big = [en, ru][L]
    small = [sen, sru][L]
    text_png(cap, big, small)
    seg = f'{tmp}/s{i:02d}.mp4'
    # титр появляется через 0.15 с и держится почти до конца отрезка; у районов — без мигания между ними
    same_prev = i > 0 and SEG[i - 1][3] == en
    fin = 0.0 if same_prev else 0.15
    vf = (f"[0:v]scale={W}:{H}:flags=lanczos,setsar=1[v];[1:v]format=rgba,fade=t=in:st={fin}:d=0.2:alpha=1[c];"
          f"[v][c]overlay=0:0:enable='gte(t,{fin})'")
    if i == 0:
        vf += ",fade=t=in:st=0:d=0.8"
    run(['ffmpeg', '-y', '-v', 'error', '-ss', str(off), '-t', str(dur), '-i', src, '-loop', '1', '-t', str(dur), '-i', cap,
         '-filter_complex', vf, '-r', str(FPS), '-an', '-c:v', 'libx264', '-crf', '16', '-preset', 'medium', '-pix_fmt', 'yuv420p', seg])
    parts.append(seg)
    times[clip] = t
    t += dur
end_start = t

# 2. концовка: размытый кадр очереди, логотип, призыв
subprocess.run(['ffmpeg', '-y', '-v', 'error', '-sseof', '-0.5', '-i', f'{S}/clips/final_{lang}.mp4', '-frames:v', '1', f'{tmp}/endsrc.png'], check=True)
bg = Image.open(f'{tmp}/endsrc.png').convert('RGB').resize((W, H)).filter(ImageFilter.GaussianBlur(18))
bg = Image.blend(bg, Image.new('RGB', (W, H), (18, 8, 20)), 0.55)
lg = Image.open(ROOT + '/assets/ui/logo.png').convert('RGBA')
k = 3
lg = lg.resize((lg.width * k, lg.height * k), Image.NEAREST)
card = bg.copy().convert('RGBA')
card.alpha_composite(lg, ((W - lg.width) // 2, 250))
d = ImageDraw.Draw(card)
for s_, size, y, col in [(['Solo or co-op for up to 4 players', 'Один или в коопе до 4 игроков'][L], 46, 640, (235, 235, 245)),
                          (['Wishlist now on Steam', 'Добавь в желаемое в Steam'][L], 70, 730, (255, 205, 90)),
                          ("2peaK's Studio", 34, 900, (200, 190, 210))]:
    f = ImageFont.truetype(FONT, size)
    w = d.textlength(s_, font=f)
    d.text(((W - w) / 2, y), s_, font=f, fill=col, stroke_width=max(3, size // 14), stroke_fill=(40, 15, 45))
card.convert('RGB').save(f'{tmp}/end.png')
endseg = f'{tmp}/send.mp4'
run(['ffmpeg', '-y', '-v', 'error', '-loop', '1', '-framerate', str(FPS), '-t', str(END), '-i', f'{tmp}/end.png', '-vf',
     f"zoompan=z='1+0.0006*on':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=1:s={W}x{H}:fps={FPS},fade=t=in:st=0:d=0.5,fade=t=out:st={END - 1.2}:d=1.2",
     '-c:v', 'libx264', '-crf', '16', '-preset', 'medium', '-pix_fmt', 'yuv420p', endseg])
parts.append(endseg)
total = end_start + END

# 3. склейка видео
with open(f'{tmp}/list.txt', 'w') as fl:
    for p in parts:
        fl.write(f"file '{p}'\n")
run(['ffmpeg', '-y', '-v', 'error', '-f', 'concat', '-safe', '0', '-i', f'{tmp}/list.txt', '-c', 'copy', f'{tmp}/video.mp4'])

# 4. звук: музыка (взрыв подогнан под кадр) + звуки игры
boom_t = times['coop'] + float(os.environ.get('BOOM_OFF', '1.53'))
music = f'{tmp}/music.wav'
run(['python3', ROOT + '/tools/synth_trailer_music_v2.py', music, str(boom_t)])
SR = 44100


def load(path):
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', path, '-f', 's16le', '-ac', '2', '-ar', str(SR), '-'], capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.int16).reshape(-1, 2).astype(np.float32) / 32767


mix = load(music)
n = int(SR * total)
if len(mix) < n:
    mix = np.vstack([mix, np.zeros((n - len(mix), 2), np.float32)])
mix = mix[:n] * 0.9


def sfx(name, at, vol):
    x = load(f'{ROOT}/assets/sfx/{name}.wav') * vol
    s = int(at * SR)
    e = min(n, s + len(x))
    if e > s:
        mix[s:e] += x[:e - s]


sfx('doorbell', 0.6, 0.5)
sfx('coin', times['give'] + 1.1, 0.6)
sfx('coin', times['give'] + 1.3, 0.5)
sfx('boom', boom_t, 0.9)
mix = np.tanh(mix * 1.1) * 0.92
with wave.open(f'{tmp}/audio.wav', 'wb') as w:
    w.setnchannels(2)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes((mix * 32767).astype(np.int16).tobytes())
run(['ffmpeg', '-y', '-v', 'error', '-i', f'{tmp}/video.mp4', '-i', f'{tmp}/audio.wav', '-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k',
     '-shortest', '-movflags', '+faststart', out])
print(out, round(total, 1), 's', 'boom at', round(boom_t, 2))
