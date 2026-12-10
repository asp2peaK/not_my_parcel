extends Spatial
# Персонаж игрока из слоёв: тело (раса + кожа), фартук (красится), шапка, аксессуар на лицо.
# Вид спереди/сбоку/сзади выбирается по направлению взгляда персонажа относительно камеры.

const PIXEL := 0.02
const RACES := ["human", "goblin", "orc"]
const RACE_NAMES := {"human": "Человек", "goblin": "Гоблин", "orc": "Орк"}
const RACE_PRICE := {"human": 0, "goblin": 300, "orc": 300}
const APRONS := [Color(0.2, 0.75, 0.95), Color(0.9, 0.25, 0.2), Color(0.25, 0.75, 0.3), Color(0.95, 0.75, 0.2),
	Color(0.65, 0.35, 0.9), Color(1.0, 0.5, 0.75), Color(0.95, 0.55, 0.15), Color(0.25, 0.25, 0.3)]
# узоры фартука (v0.28): рисуются кодом поверх формы фартука, вторым более тёмным тоном того же цвета
const PATTERNS := ["", "check", "stripes", "vstripes", "dots", "stars", "zigzag", "hearts"]
const PATTERN_NAMES := {"": "Без узора", "check": "Клетка", "stripes": "Полоски", "vstripes": "Полоски вдоль",
	"dots": "Горошек", "stars": "Звёздочки", "zigzag": "Зигзаг", "hearts": "Сердечки"}
# v0.29: цвет узора и крутые ткани фартука (лист 113) — покупаются за монеты
const PAT_COLORS := ["", "pc_white", "pc_black", "pc_gold", "pc_red", "pc_blue", "pc_green", "pc_pink", "pc_purple"]
const PAT_COLOR_RGB := {"pc_white": Color(0.96, 0.95, 0.9), "pc_black": Color(0.13, 0.11, 0.13), "pc_gold": Color(1.0, 0.8, 0.25),
	"pc_red": Color(0.88, 0.16, 0.14), "pc_blue": Color(0.22, 0.42, 0.95), "pc_green": Color(0.22, 0.75, 0.3),
	"pc_pink": Color(1.0, 0.55, 0.8), "pc_purple": Color(0.6, 0.3, 0.9)}
const FABRICS := ["", "fab_gold", "fab_denim", "fab_leather", "fab_camo", "fab_galaxy", "fab_flame", "fab_dragon", "fab_velvet"]
const STAR := ["..#..", ".###.", "#####", ".#.#."]
const HEART := [".#.#.", "#####", ".###.", "..#.."]
# наушники и бандану убрали в v0.18: не садились на голову ни на одной расе
const HATS := ["", "postal", "beanie", "chef", "propeller", "flowers", "wizard", "cowboy", "viking", "crown", "mouse_ears",
	"tophat", "fez", "party", "beret", "straw", "mushroom"]
const FACES := ["", "glasses", "bowtie", "sunglasses", "hearts", "stars", "glasses3d"]  # повязку убрали после v0.18, монокль и усы после v0.26
# v0.28: спина (рюкзаки, крылья) и питомец на плече. Вещи без картинки в зеркале не показываются
const BACKS := ["", "bag_mail", "bag_hike", "bag_bunny", "bag_crate", "wings_bat", "wings_fairy", "wings_dragon", "wings_angel"]
const PETS := ["", "pet_rat", "pet_crow", "pet_dragon", "pet_slime"]
# монокль на одном (правом) глазу: сбоку видно только с той стороны, где этот глаз (вид без отражения)
const ONE_EYE := []
const ITEM_NAMES := {"": "Нет", "postal": "Почтовая фуражка", "beanie": "Шапка с помпоном", "chef": "Колпак повара",
	"bandana": "Пиратская бандана", "propeller": "Кепка с пропеллером", "flowers": "Венок", "headphones": "Наушники",
	"wizard": "Колпак волшебника", "cowboy": "Ковбойская шляпа", "viking": "Шлем викинга", "crown": "Корона",
	"mouse_ears": "Мышиные ушки", "glasses": "Очки", "bowtie": "Бабочка", "eyepatch": "Повязка пирата",
	"scarf": "Шарф", "mustache": "Накладные усы", "sunglasses": "Тёмные очки",
	"tophat": "Цилиндр", "fez": "Феска", "party": "Праздничный колпак", "beret": "Берет", "straw": "Соломенная шляпа",
	"mushroom": "Шляпка мухомора", "hearts": "Очки-сердечки", "stars": "Очки-звёзды", "monocle": "Монокль",
	"glasses3d": "3D-очки",
	"bag_mail": "Почтовый рюкзак", "bag_hike": "Походный рюкзак", "bag_bunny": "Рюкзак-зайка", "bag_crate": "Ящик за спиной",
	"wings_bat": "Крылья летучей мыши", "wings_fairy": "Крылья феи", "wings_dragon": "Крылья дракона", "wings_angel": "Крылья ангела",
	"pc_white": "Белый узор", "pc_black": "Чёрный узор", "pc_gold": "Золотой узор", "pc_red": "Красный узор",
	"pc_blue": "Синий узор", "pc_green": "Зелёный узор", "pc_pink": "Розовый узор", "pc_purple": "Фиолетовый узор",
	"fab_gold": "Золотая парча", "fab_denim": "Джинса", "fab_leather": "Кожа с заклёпками", "fab_camo": "Камуфляж",
	"fab_galaxy": "Галактика", "fab_flame": "Пламя", "fab_dragon": "Драконья чешуя", "fab_velvet": "Королевский бархат",
	"pet_rat": "Крыса-почтальон", "pet_crow": "Ворон", "pet_dragon": "Дракончик", "pet_slime": "Слайм"}
const PRICE := {"postal": 0, "beanie": 0, "chef": 80, "bandana": 80, "propeller": 100, "flowers": 80,
	"headphones": 120, "wizard": 160, "cowboy": 160, "viking": 200, "crown": 300, "mouse_ears": -1,
	"glasses": 0, "bowtie": 50, "eyepatch": 60, "scarf": 80, "mustache": 80, "sunglasses": 100,
	"tophat": 220, "fez": 140, "party": 90, "beret": 120, "straw": 140, "mushroom": 180,
	"hearts": 120, "stars": 120, "monocle": 200, "glasses3d": 100,
	"bag_mail": 0, "bag_hike": 150, "bag_bunny": 120, "bag_crate": 180,
	"wings_bat": 250, "wings_fairy": 250, "wings_dragon": 300, "wings_angel": 300,
	"pc_white": 60, "pc_black": 60, "pc_gold": 120, "pc_red": 60, "pc_blue": 60, "pc_green": 60, "pc_pink": 60, "pc_purple": 80,
	"fab_gold": 450, "fab_denim": 250, "fab_leather": 300, "fab_camo": 250, "fab_galaxy": 400, "fab_flame": 350,
	"fab_dragon": 400, "fab_velvet": 450,
	"pet_rat": 200, "pet_crow": 220, "pet_dragon": 350, "pet_slime": 180}
# посадка вещей: assets/acc/fit.json, ключ «раса/вид/вещь» → [dx, dy, масштаб] в пикселях кадра от центра головы (cx)
# и верха головы (top): у шапки dy — её НИЖНИЙ край, у лицевых вещей — центр. Поверх — user://fit_user.json
# (редактор посадки у зеркала), так подгонку можно поправить прямо в игре и прислать файл
const FIT_RES := "res://assets/acc/fit.json"
const FIT_USER := "user://fit_user.json"


static func _read_json(path: String) -> Dictionary:
	var f := File.new()
	if not f.file_exists(path) or f.open(path, File.READ) != OK:
		return {}
	var d = parse_json(f.get_as_text())
	f.close()
	return d if typeof(d) == TYPE_DICTIONARY else {}


# кэш в мета-данных Engine: у статических функций Godot 3 нет статических переменных
static func fits() -> Dictionary:
	if Engine.has_meta("acc_fit"):
		return Engine.get_meta("acc_fit")
	var d := _read_json(FIT_RES)
	var u := _read_json(FIT_USER)
	for k in u:
		d[k] = u[k]
	Engine.set_meta("acc_fit", d)
	Engine.set_meta("acc_fit_user", u)
	return d


static func fit_of(race: String, view: String, id: String) -> Array:
	# у девушек («orc_f») своя подгонка, если её сделали в редакторе; иначе берётся как у парня этой расы
	var a = fits().get("%s/%s/%s" % [race, view, id])
	if a == null and race.ends_with("_f"):
		a = fits().get("%s/%s/%s" % [race.trim_suffix("_f"), view, id])
	if typeof(a) == TYPE_ARRAY and a.size() >= 3:
		return [float(a[0]), float(a[1]), float(a[2])]
	return fit_default(race, view, id)


# посадка по умолчанию: шапка — нижний край, лицо — центр, спина — центр, питомец — нижний край (на плече)
static func fit_default(race: String, view: String, id: String) -> Array:
	var k: float = {"orc": 1.25, "goblin": 0.95}.get(race.trim_suffix("_f"), 1.0)
	if id in BACKS:
		var wing := id.begins_with("wings")
		var d: Array = {"front": [0.0, 36.0 if not wing else 40.0], "side": [-9.0 if not wing else -7.0, 44.0 if not wing else 40.0],
			"back": [0.0, 44.0 if not wing else 40.0]}[view]
		return [d[0] * k, d[1] * k, k]
	if id in PETS:
		var dx: float = {"front": 11.0, "side": -2.0, "back": -11.0}[view]
		return [dx * k, 30.0 * k, k]
	return [0.0, 12.0 if id in HATS else 17.0, 1.0]


static func has_art(id: String) -> bool:
	return id == "" or ResourceLoader.exists("res://assets/acc/%s_front.png" % id)


# правка из редактора: пишем в пользовательский файл и сразу в кэш
static func set_fit(race: String, view: String, id: String, v: Array) -> void:
	var k := "%s/%s/%s" % [race, view, id]
	fits()[k] = v
	var u: Dictionary = Engine.get_meta("acc_fit_user")
	u[k] = v
	_save_user(u)


static func reset_fit(race: String, view: String, id: String) -> void:
	var k := "%s/%s/%s" % [race, view, id]
	fits()
	var u: Dictionary = Engine.get_meta("acc_fit_user")
	u.erase(k)
	_save_user(u)
	Engine.remove_meta("acc_fit")
	fits()


static func user_fit_json() -> String:
	fits()
	var u: Dictionary = Engine.get_meta("acc_fit_user")
	var keys := u.keys()
	keys.sort()
	var lines := []
	for k in keys:
		lines.append("\"%s\": %s" % [k, to_json(u[k])])
	return "{\n" + PoolStringArray(lines).join(",\n") + "\n}\n"


static func _save_user(u: Dictionary) -> void:
	Engine.set_meta("acc_fit_user", u)
	var f := File.new()
	if f.open(FIT_USER, File.WRITE) == OK:
		f.store_string(user_fit_json())
		f.close()


static func meta() -> Dictionary:
	var f := File.new()
	if f.open("res://assets/players/meta.json", File.READ) != OK:
		return {}
	var d = parse_json(f.get_as_text())
	f.close()
	return d if typeof(d) == TYPE_DICTIONARY else {}


# тело: раса + пол. Женские кадры лежат как players/<раса>_f_..., пока их нет — показываем мужские.
# Шапки и очки общие на расу (голова того же размера), поэтому подгонка остаётся по расе
const GENDERS := ["m", "f"]
const GENDER_NAMES := {"m": "Парень", "f": "Девушка"}


static func body_key(l: Dictionary) -> String:
	var r: String = l.get("race", "human")
	if not r in RACES:
		r = "human"
	if l.get("gender", "m") == "f" and has_female(r):
		return r + "_f"
	return r


static func has_female(r: String) -> bool:
	return ResourceLoader.exists("res://assets/players/%s_f_0_front_idle.png" % r)


static func available() -> bool:
	return ResourceLoader.exists("res://assets/players/human_0_front_idle.png")


static func apron_tex(path: String, pat: String) -> Texture:
	var t := tex(path)
	if t == null or pat == "" or not pat in PATTERNS:
		return t
	var key := "apron_pat:" + path + ":" + pat
	if Settings.tex_cache.has(key):
		return Settings.tex_cache[key]
	var img: Image = t.get_data()
	if img == null:
		return t
	img = img.duplicate()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	img.lock()
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.1 or not _pat_on(pat, x, y):
				continue
			img.set_pixel(x, y, Color(c.r * 0.62, c.g * 0.62, c.b * 0.62, c.a))
	img.unlock()
	var it := ImageTexture.new()
	it.create_from_image(img, 0)
	Settings.tex_cache[key] = it  # не в Engine meta: ресурсы там падают при выходе из игры
	return it


# фартук целиком: [текстура, цвет modulate]. С цветом узора или тканью красим прямо в текстуре (modulate белый)
static func apron_full(path: String, l: Dictionary) -> Array:
	var pat := str(l.get("apron_pat", ""))
	var pc := str(l.get("pat_color", ""))
	var fab := str(l.get("apron_fab", ""))
	var ai: int = int(l.get("apron", 0)) % APRONS.size()
	if not pc in PAT_COLOR_RGB:
		pc = ""
	if not fab in FABRICS or not ResourceLoader.exists("res://assets/acc/fabric_%s.png" % fab.trim_prefix("fab_")):
		fab = ""
	if pc == "" and fab == "":
		return [apron_tex(path, pat), APRONS[ai]]
	if pat == "" and fab == "":
		return [apron_tex(path, pat), APRONS[ai]]  # цвет узора без узора ничего не меняет
	var key := "apron_full:%s:%s:%s:%s:%d" % [path, pat, pc, fab, ai]
	if Settings.tex_cache.has(key):
		return [Settings.tex_cache[key], Color(1, 1, 1)]
	var t := tex(path)
	if t == null:
		return [t, APRONS[ai]]
	var img: Image = t.get_data()
	if img == null:
		return [t, APRONS[ai]]
	img = img.duplicate()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var fimg: Image = null
	if fab != "":
		var ft: Texture = load("res://assets/acc/fabric_%s.png" % fab.trim_prefix("fab_"))
		fimg = ft.get_data().duplicate()
		if fimg.is_compressed():
			fimg.decompress()
		fimg.convert(Image.FORMAT_RGBA8)
		fimg.lock()
	var pcol: Color = PAT_COLOR_RGB.get(pc, Color(0, 0, 0))
	img.lock()
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.1:
				continue
			var lum: float = max(c.r, max(c.g, c.b))
			var base: Color = APRONS[ai]
			if fimg:
				base = fimg.get_pixel(x % fimg.get_width(), y % fimg.get_height())
				lum = min(1.0, lum * 1.05)
			var col := Color(base.r * lum, base.g * lum, base.b * lum, c.a)
			if pat != "" and _pat_on(pat, x, y):
				if pc != "":
					col = Color(pcol.r * lum, pcol.g * lum, pcol.b * lum, c.a)
				else:
					col = Color(col.r * 0.62, col.g * 0.62, col.b * 0.62, c.a)
			img.set_pixel(x, y, col)
	img.unlock()
	if fimg:
		fimg.unlock()
	var it := ImageTexture.new()
	it.create_from_image(img, 0)
	Settings.tex_cache[key] = it
	return [it, Color(1, 1, 1)]


static func _pat_on(pat: String, x: int, y: int) -> bool:
	match pat:
		"check":
			return (int(x / 3) + int(y / 3)) % 2 == 0
		"stripes":
			return y % 4 < 2
		"vstripes":
			return x % 4 < 2
		"dots":
			return x % 5 < 2 and y % 5 < 2 and (int(y / 5) % 2 == 0) == (x % 10 < 5)
		"stars", "hearts":
			var m: Array = STAR if pat == "stars" else HEART
			var cx := x % 9
			var cy := y % 8
			if int(y / 8) % 2 == 1:
				cx = (x + 4) % 9
			return cy < 4 and cx < 5 and m[cy][cx] == "#"
		"zigzag":
			var k := x % 6
			var h := k if k < 3 else 5 - k
			return (y + h) % 5 == 0
	return false


static func tex(path: String) -> Texture:
	if not ResourceLoader.exists(path):
		return null
	var t: Texture = load(path)
	t.flags = 0
	return t


# у гоблина и орка свои версии вещей, нарисованные сразу нужного размера
static func acc_tex(race: String, id: String, view: String) -> Texture:
	var t := tex("res://assets/acc/%s/%s_%s.png" % [race, id, view])
	return t if t else tex("res://assets/acc/%s_%s.png" % [id, view])


static func owns(id: String) -> bool:
	return id == "" or id in Settings.owned


var look := {}
var M := {}
var body: Sprite3D
var apron: Sprite3D
var hat: Sprite3D
var face: Sprite3D
var backspr: Sprite3D
var petspr: Sprite3D
var _pet_tex := []  # [обычная, моргает] для вида спереди
var _blink := false
var view_cam: Camera  # для зеркала: вид считаем от этой камеры
var front_cos := 0.5  # с какого угла (косинус) спереди/сзади переходим на вид сбоку
var walking := false
var carrying := false
var flashlight := false  # 0.32: в темноте держит фонарик (кадры *_flash, *_flash_walk, *_flash_walk2)
var press_t := 0.0  # нажимает кнопку: рука вперёд (кадры *_press, пока их нет — поза с ношей)
var down := ""  # оглушён: "back" — лежит на спине, "front" — лицом в пол
var big_head := false  # проклятие «большая голова»
var headspr: Sprite3D
var _t := 0.0
var _view := ""
var _pose := ""
var _flip := false
var _bw := 0.0


func _init() -> void:
	M = meta()
	body = _layer(0)
	apron = _layer(1)
	hat = _layer(3)
	face = _layer(2)
	backspr = _layer(2)
	petspr = _layer(4)
	headspr = _layer(0)
	headspr.region_enabled = true
	headspr.visible = false


func _layer(prio: int) -> Sprite3D:
	var s := Sprite3D.new()
	s.pixel_size = PIXEL
	s.billboard = SpatialMaterial.BILLBOARD_FIXED_Y
	# тело непрозрачное, остальные слои — прозрачный проход поверх (иначе мерцают в одной плоскости)
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD if prio == 0 else SpriteBase3D.ALPHA_CUT_DISABLED
	s.render_priority = prio
	s.centered = false
	add_child(s)
	return s


var _emote_spr: Sprite3D
var _emote_tw: SceneTreeTween


# эмоция: облачко над головой на пару секунд
func show_emote(t: Texture) -> void:
	if _emote_spr == null:
		_emote_spr = Sprite3D.new()
		_emote_spr.pixel_size = PIXEL
		_emote_spr.billboard = SpatialMaterial.BILLBOARD_ENABLED
		_emote_spr.render_priority = 6
		_emote_spr.no_depth_test = true
		_emote_spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		_emote_spr.layers = body.layers
		add_child(_emote_spr)
	var H := 94.0
	if body.texture:
		H = body.texture.get_height()
	_emote_spr.texture = t
	_emote_spr.translation = Vector3(0, (H + 38.0) * PIXEL, 0)
	_emote_spr.modulate.a = 1.0
	_emote_spr.visible = true
	if _emote_tw and _emote_tw.is_valid():
		_emote_tw.kill()
	_emote_tw = create_tween()
	_emote_tw.tween_property(_emote_spr, "translation:y", (H + 46.0) * PIXEL, 0.25)
	_emote_tw.tween_interval(2.0)
	_emote_tw.tween_property(_emote_spr, "modulate:a", 0.0, 0.4)


func set_layers(mask: int) -> void:
	for s in [body, apron, hat, face, headspr, backspr, petspr]:
		s.layers = mask
	if _emote_spr:
		_emote_spr.layers = mask


func set_look(l: Dictionary) -> void:
	look = l.duplicate()
	if not look.get("race", "") in RACES:
		look["race"] = "human"
	_view = ""
	_refresh(true)


func _process(delta: float) -> void:
	_t += delta
	press_t = max(0.0, press_t - delta)
	_refresh(false)
	_nudge()
	var bl := fmod(_t + float(get_instance_id() % 7), 3.7) < 0.16
	if bl != _blink and _pet_tex.size() == 2 and petspr.visible:
		_blink = bl
		petspr.texture = _pet_tex[1] if bl else _pet_tex[0]


# слои в одной плоскости с телом спорят за глубину, и тело местами просвечивает сквозь шапку
# (у орка — чёрный пучок волос сквозь шлем). Чуть выдвигаем слои к камере: на экране
# они остаются на месте, но всегда оказываются ближе тела.
func _nudge() -> void:
	if not is_inside_tree():
		return
	var cam: Camera = view_cam if view_cam else get_viewport().get_camera()
	if cam == null:
		return
	var d: Vector3 = cam.global_transform.origin - global_transform.origin
	if d.length() < 0.01:
		return
	var dl: Vector3 = global_transform.basis.orthonormalized().xform_inv(d.normalized())
	apron.translation = dl * 0.006
	face.translation = dl * 0.012
	hat.translation = dl * 0.018
	headspr.translation = dl * 0.009
	# рюкзак сбоку — за спиной (дальше тела), спереди лямки и сзади сам рюкзак — поверх
	backspr.translation = dl * (-0.03 if _view == "side" else 0.01)
	petspr.translation = dl * 0.024


func _refresh(force: bool) -> void:
	if M.empty() or look.empty():
		return
	if not is_inside_tree():
		return
	var cam: Camera = view_cam if view_cam else get_viewport().get_camera()
	var view := "front"
	var flip := false
	if cam:
		var to_cam: Vector3 = cam.global_transform.origin - global_transform.origin
		to_cam.y = 0
		var fwd: Vector3 = -global_transform.basis.z
		fwd.y = 0
		if to_cam.length() > 0.01 and fwd.length() > 0.01:
			var a := fwd.normalized().dot(to_cam.normalized())
			var side := fwd.normalized().cross(to_cam.normalized()).y
			if a > front_cos:
				view = "front"
			elif a < -front_cos:
				view = "back"
			else:
				view = "side"
				flip = side > 0.0  # спрайт сбоку смотрит вправо
	var pose := "idle"
	if down != "":
		pose = "down_" + down
	elif carrying:
		pose = "carry"
	elif press_t > 0.0:
		pose = "press" if ResourceLoader.exists("res://assets/players/%s_0_%s_press.png" % [body_key(look), view]) else "carry"
	elif walking:
		pose = "walk" if int(_t * 5.0) % 2 == 0 else "walk2"
	if flashlight and down == "" and (pose == "idle" or pose.begins_with("walk")):
		var fp: String = "flash" if pose == "idle" else "flash_" + pose
		if ResourceLoader.exists("res://assets/players/%s_0_%s_%s.png" % [body_key(look), view, fp]):
			pose = fp
	if not force and view == _view and pose == _pose and flip == _flip:
		return
	_view = view
	_pose = pose
	_flip = flip
	var race: String = look["race"]
	var bk := body_key(look)
	var key := "%s_%s" % [view, pose]
	scale = Vector3.ONE
	if down != "":
		if _refresh_down(bk):
			return
		key = "front_idle"
		scale = Vector3(1.25, 0.35, 1.0)  # кадров «лёжа» ещё нет: просто сплющиваем
	var bt := tex("res://assets/players/%s_%d_%s.png" % [bk, int(look.get("skin", 0)), key])
	if bt == null:
		return
	body.texture = bt
	var af := apron_full("res://assets/players/%s_%s_apron.png" % [bk, key], look)
	apron.texture = af[0]
	apron.modulate = af[1]
	var W: float = bt.get_width()
	var H: float = bt.get_height()
	_bw = W
	for s in [body, apron]:
		s.flip_h = flip
		s.offset = Vector2(-W / 2.0, 0)
	var hi: Dictionary = M.get(bk, M[race])["frames"].get(key, {"top": 2, "cx": W / 2.0})
	var sg := -1.0 if flip else 1.0
	var cx: float = (hi["cx"] - W / 2.0) * sg
	var top: float = hi["top"]
	var h_id: String = look.get("hat", "")
	if not h_id in HATS:
		h_id = ""
	var hf: Array = fit_of(bk, view, h_id)
	_place(hat, h_id, view, flip, hf[2], cx + hf[0] * sg, H - (top + hf[1]), "bottom")
	var f: String = look.get("face", "")
	if view == "back" or not f in FACES or (f in ONE_EYE and view == "side" and flip):
		f = ""
	var ff: Array = fit_of(bk, view, f)
	_place(face, f, view, flip, ff[2], cx + ff[0] * sg, H - (top + ff[1]), "center")
	var b_id: String = look.get("back", "")
	if not b_id in BACKS:
		b_id = ""
	var bf: Array = fit_of(bk, view, b_id)
	_place(backspr, b_id, view, flip, bf[2], cx + bf[0] * sg, H - (top + bf[1]), "center")
	backspr.render_priority = -1 if view == "side" else 2
	var p_id: String = look.get("pet", "")
	if not p_id in PETS:
		p_id = ""
	var pf: Array = fit_of(bk, view, p_id)
	_place(petspr, p_id, view, flip, pf[2], cx + pf[0] * sg, H - (top + pf[1]), "bottom")
	_pet_tex = []
	if p_id != "" and view == "front" and petspr.visible:
		var bt2 := acc_tex(race, p_id, "blink")
		if bt2:
			_pet_tex = [petspr.texture, bt2]
			_blink = false
	headspr.visible = false
	if down != "":
		hat.visible = false
		face.visible = false
		backspr.visible = false
		petspr.visible = false
	elif big_head:
		_apply_big_head(bt, flip, W, H, float(hi.get("neck", top + 26)))


const BIG_K := 1.7


# большая голова: верх кадра (до шеи) рисуем ещё раз крупнее, шапку и очки растягиваем от шеи
func _apply_big_head(bt: Texture, flip: bool, W: float, H: float, neck: float) -> void:
	headspr.texture = bt
	headspr.region_rect = Rect2(0, 0, W, neck)
	headspr.pixel_size = PIXEL * BIG_K
	headspr.flip_h = flip
	headspr.offset = Vector2(-W / 2.0, (H - neck) / BIG_K)
	headspr.visible = true
	var nw := (H - neck) * PIXEL
	for s in [hat, face]:
		if not s.visible:
			continue
		var ps: float = s.pixel_size
		var wy: float = s.offset.y * ps
		var wx: float = s.offset.x * ps
		s.pixel_size = ps * BIG_K
		s.offset = Vector2(wx * BIG_K / s.pixel_size, (nw + (wy - nw) * BIG_K) / s.pixel_size)


# кадр «лежит»: свой спрайт на расу/кожу, если уже нарисован
func _refresh_down(race: String) -> bool:
	var key := "down_" + down
	var bt := tex("res://assets/players/%s_%d_%s.png" % [race, int(look.get("skin", 0)), key])
	if bt == null:
		return false
	body.texture = bt
	var af2 := apron_full("res://assets/players/%s_%s_apron.png" % [race, key], look)
	apron.texture = af2[0]
	apron.modulate = af2[1]
	var W: float = bt.get_width()
	for s in [body, apron]:
		s.flip_h = _flip
		s.offset = Vector2(-W / 2.0, 0)
	hat.visible = false
	face.visible = false
	headspr.visible = false
	return true


func set_state(p_down: String, p_big: bool) -> void:
	if p_down == down and p_big == big_head:
		return
	down = p_down
	big_head = p_big
	_view = ""


func _place(s: Sprite3D, id: String, view: String, flip: bool, sc: float, cx: float, y: float, align: String) -> void:
	if id == "":
		s.visible = false
		return
	var t := acc_tex(look.get("race", "human"), id, view)
	if t == null:
		s.visible = false
		return
	s.visible = true
	s.texture = t
	s.pixel_size = PIXEL * sc
	s.flip_h = flip
	var w: float = t.get_width()
	var h: float = t.get_height()
	# смещение в пикселях самого слоя: позиция задаётся в пикселях тела, переводим через масштаб
	var px := cx / sc - w / 2.0
	if sc == 1.0:
		# ровно по пиксельной сетке тела, иначе вещь выглядит кривой
		px = round(px + _bw / 2.0) - _bw / 2.0
	# у Sprite3D ось y смотрит вверх: offset.y — нижний край слоя
	var py := y / sc
	if align == "center":
		py -= h / 2.0
	elif align == "top":
		py -= h
	if sc == 1.0:
		py = round(py)
	s.offset = Vector2(px, py)


# ---- 2D-превью для редактора (слои как TextureRect); масштаб подбирается, чтобы влезло всё вместе с шапкой
static func _preview_layer(race: String, bk: String, view: String, id: String, hi: Dictionary, top: float) -> Array:
	var t: Texture = acc_tex(race, id, view)
	if t == null:
		return []
	var a: Array = fit_of(bk, view, id)
	var sz: Vector2 = Vector2(t.get_width(), t.get_height()) * a[2]
	var dy: float = sz.y if (id in HATS or id in PETS) else sz.y / 2.0
	var p: Vector2 = Vector2(hi["cx"] + a[0] - sz.x / 2.0, top + a[1] - dy)
	if a[2] == 1.0:
		p = p.round()
	return [t, p, a[2], Color(1, 1, 1)]


static func preview_into(box: Control, l: Dictionary, view: String, zoom: float) -> void:
	for ch in box.get_children():
		ch.queue_free()
	var M2 := meta()
	if M2.empty():
		return
	var race: String = l.get("race", "human")
	if not race in RACES:
		race = "human"
	var key := "%s_idle" % view
	var bk := body_key(l)
	var bt := tex("res://assets/players/%s_%d_%s.png" % [bk, int(l.get("skin", 0)), key])
	if bt == null:
		return
	var W: float = bt.get_width()
	var H: float = bt.get_height()
	var layers := [[bt, Vector2.ZERO, 1.0, Color(1, 1, 1)]]
	var af3 := apron_full("res://assets/players/%s_%s_apron.png" % [bk, key], l)
	layers.append([af3[0], Vector2.ZERO, 1.0, af3[1]])
	var hi: Dictionary = M2.get(bk, M2[race])["frames"].get(key, {"top": 2, "cx": W / 2.0})
	var top: float = hi["top"]
	var face_id: String = l.get("face", "")
	if view == "back" or not face_id in FACES:
		face_id = ""
	var hat_id: String = l.get("hat", "")
	if not hat_id in HATS:
		hat_id = ""
	var back_id: String = l.get("back", "")
	if not back_id in BACKS:
		back_id = ""
	var pet_id: String = l.get("pet", "")
	if not pet_id in PETS:
		pet_id = ""
	if view == "side" and back_id != "":
		# сбоку рюкзак за спиной: рисуем первым, под телом
		var lb := _preview_layer(race, bk, view, back_id, hi, top)
		if not lb.empty():
			layers.push_front(lb)
		back_id = ""
	for id in [back_id, face_id, hat_id, pet_id]:
		if id == "":
			continue
		var L := _preview_layer(race, bk, view, id, hi, top)
		if not L.empty():
			layers.append(L)
	# общий прямоугольник всех слоёв
	var r := Rect2(Vector2.ZERO, Vector2(W, H))
	for L in layers:
		if L[0] != null:
			r = r.merge(Rect2(L[1], Vector2(L[0].get_width(), L[0].get_height()) * L[2]))
	var bw: float = box.rect_min_size.x
	var bh: float = box.rect_min_size.y
	var z: float = min(zoom, min((bw - 6.0) / r.size.x, (bh - 6.0) / r.size.y))
	# только целый масштаб: экран 640×360 растягивается целиком, дробный масштаб делает пиксели кривыми
	z = max(1.0, floor(z))
	var o := Vector2(bw / 2.0 - (r.position.x + r.size.x / 2.0) * z, bh - 3.0 - (r.position.y + r.size.y) * z)
	for L in layers:
		if L[0] == null:
			continue
		var tr := TextureRect.new()
		tr.texture = L[0]
		tr.expand = true
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.rect_size = Vector2(L[0].get_width(), L[0].get_height()) * L[2] * z
		tr.rect_position = o + L[1] * z
		tr.modulate = L[3]
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(tr)
