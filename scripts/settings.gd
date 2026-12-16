extends Node
# Настройки (автозагрузка Settings): громкость, экран, чувствительность мыши.

const PATH := "user://settings.cfg"
const RESOLUTIONS := [Vector2(960, 540), Vector2(1280, 720), Vector2(1600, 900), Vector2(1920, 1080)]

var music := 0.7
var sfx := 0.9
var fullscreen := false
var res_idx := 1
var sens := 1.0
var vsync := true
# v0.22: экран и графика
var res := Vector2.ZERO  # размер окна; ноль — сам подбираем под монитор
var aspect := "auto"  # auto — картинка на весь экран при любом соотношении сторон; "16:9" — с полосами
var fps_cap := 0  # 0 — частота монитора, -1 — без ограничения, иначе число кадров
var gfx := "medium"  # low / medium / high / custom
var msaa := 0  # 0 выкл, 1 — 2x, 2 — 4x
var mirror_q := 2  # 0..2: размер и частота отражения в зеркале
var lights_q := 1  # 0 — без фонарей над окнами и с меньшим числом ламп
const GFX_PRESETS := {
	"low": {"sharp": false, "msaa": 0, "mirror_q": 0, "lights_q": 0},
	"medium": {"sharp": true, "msaa": 0, "mirror_q": 2, "lights_q": 1},
	"high": {"sharp": true, "msaa": 2, "mirror_q": 2, "lights_q": 1},
}
const STD_RES := [Vector2(960, 540), Vector2(1024, 768), Vector2(1280, 720), Vector2(1280, 800), Vector2(1280, 960),
	Vector2(1366, 768), Vector2(1440, 900), Vector2(1600, 900), Vector2(1600, 1200), Vector2(1680, 1050),
	Vector2(1920, 1080), Vector2(1920, 1200), Vector2(2560, 1080), Vector2(2560, 1440), Vector2(3440, 1440),
	Vector2(3840, 2160)]
signal ui_resized
signal gfx_changed  # пресет графики сменился: зеркало и лампы подстраиваются
var _fitted := []  # [узел, "fit" | "cover" | "layer"]
const KEY_NAMES := {"move_forward": "Вперёд", "move_back": "Назад", "move_left": "Влево",
	"move_right": "Вправо", "grab": "Взять / зажать — швырнуть", "place": "Поставить",
	"interact": "Взять / поставить / нажать", "restart": "Переиграть смену", "shop": "Магазин после смены"}
# привязка: число > 0 — физическая клавиша, < 0 — кнопка мыши (-1 ЛКМ, -2 ПКМ, -3 колесо)
const DEFAULT_KEYS := {"move_forward": KEY_W, "move_back": KEY_S, "move_left": KEY_A,
	"move_right": KEY_D, "grab": -BUTTON_LEFT, "place": -BUTTON_RIGHT, "interact": KEY_E,
	"restart": KEY_R, "shop": KEY_N}
# геймпад (XInput-раскладка), не переназначается: кнопки и оси
const PAD_BUTTONS := {"move_forward": [JOY_DPAD_UP], "move_back": [JOY_DPAD_DOWN],
	"move_left": [JOY_DPAD_LEFT], "move_right": [JOY_DPAD_RIGHT], "grab": [JOY_R2, JOY_R],
	"place": [JOY_L2, JOY_XBOX_B], "interact": [JOY_XBOX_A], "restart": [JOY_SELECT], "shop": [JOY_XBOX_Y]}
const PAD_AXES := {"move_forward": [JOY_AXIS_1, -1.0], "move_back": [JOY_AXIS_1, 1.0],
	"move_left": [JOY_AXIS_0, -1.0], "move_right": [JOY_AXIS_0, 1.0],
	"grab": [JOY_ANALOG_R2, 1.0], "place": [JOY_ANALOG_L2, 1.0]}
var keys := DEFAULT_KEYS.duplicate()
var sharp := true  # чёткая картинка (рендер в размер окна) или пиксельная 640x360
var lang := "en"
var lang_saved := false  # язык уже выбран (иначе берём из Steam или системы)
var LANGS := ["ru", "en", "de", "es"]  # моды могут добавить свои (Mods.extra_langs)
var LANG_NAMES := ["Русский", "English", "Deutsch", "Español"]
var streamer := false  # режим стримера: прятать ники чата/друзей и IP
var twitch := ""  # канал Twitch для голосования чата
var reopen_settings := false
# внешний вид игрока (зеркало) и купленные вещи — общие для всех режимов
var look := {"nick": "", "race": "human", "skin": 0, "apron": 0, "hat": "", "face": ""}
var tut_seen := false  # обучение уже проходили: новые карьеры начинаются сразу со смены 1
var wallet := 0  # личный кошелёк на внешность: в коопе капает 10% заработка смены, тратится в зеркале
var last_slot := 1  # слот сохранения, с которым играли последним (Game.slot)
const REMOVED_ITEMS := {"headphones": 120, "bandana": 80, "eyepatch": 60, "monocle": 200, "mustache": 80}
var tex_cache := {}  # текстуры, нарисованные кодом (узоры фартука)
var owned := ["human", "postal", "beanie", "glasses", "bag_mail"]  # после смены языка снова открыть настройки


func _ready() -> void:
	pause_mode = Node.PAUSE_MODE_PROCESS
	# шапка лога (user://logs/godot.log): по ней видно, на чём играл человек с ошибкой
	print("=== Not My Parcel! %s | %s | %s | %s | %s ===" % [load("res://scripts/game.gd").VERSION,
		OS.get_name(), OS.get_video_driver_name(OS.get_current_video_driver()),
		VisualServer.get_video_adapter_name(), Time.get_datetime_string_from_system()])
	_ensure_buses()
	_load_translation()
	load_cfg()
	if not lang_saved:
		lang = os_lang()
	for a in OS.get_cmdline_args():
		if a.begins_with("--gfx="):  # тест пресетов графики
			apply_preset(a.substr(6))
		if a.begins_with("--lang="):
			lang = a.substr(7)
	apply()
	apply_keys()


# переводы: ключ — русская строка, значение — перевод (res://lang/<код>.json)
func _load_translation() -> void:
	for code in Mods.extra_langs:
		if not code in LANGS:
			LANGS.append(code)
			LANG_NAMES.append(Mods.extra_langs[code])
	for code in LANGS:
		var d = {}
		var f := File.new()
		if code != "ru" and f.open("res://lang/%s.json" % code, File.READ) == OK:
			d = parse_json(f.get_as_text())
			f.close()
		if typeof(d) != TYPE_DICTIONARY:
			d = {}
		var md: Dictionary = Mods.translations(code)
		for k in md:
			d[k] = md[k]
		if d.empty():
			continue
		var t := Translation.new()
		t.locale = code
		for k in d:
			t.add_message(k, d[k])
		TranslationServer.add_translation(t)


# латиница: таблички, коробки и неон берём английские (для en/de/es)
func latin() -> bool:
	return lang != "ru"


func os_lang() -> String:
	var l: String = OS.get_locale().to_lower().substr(0, 2)
	if l in ["ru", "be", "uk", "kk"]:
		return "ru"
	if l in LANGS:
		return l
	return "en"


# язык Steam (при первом запуске через Steam), вызывается из achievements.gd
func steam_lang(name: String) -> void:
	if lang_saved:
		return
	var m := {"russian": "ru", "english": "en", "german": "de", "spanish": "es", "latam": "es",
		"ukrainian": "ru"}
	if m.has(name) and m[name] != lang:
		lang = m[name]
		apply()


func apply_keys() -> void:
	var arrows := {"move_forward": KEY_UP, "move_back": KEY_DOWN, "move_left": KEY_LEFT, "move_right": KEY_RIGHT}
	for a in DEFAULT_KEYS:
		if not InputMap.has_action(a):
			InputMap.add_action(a)
		InputMap.action_erase_events(a)
		InputMap.action_set_deadzone(a, 0.3)
		InputMap.action_add_event(a, bind_event(int(keys.get(a, DEFAULT_KEYS[a]))))
		if arrows.has(a):
			var ev2 := InputEventKey.new()
			ev2.physical_scancode = arrows[a]
			InputMap.action_add_event(a, ev2)
		for btn in PAD_BUTTONS.get(a, []):
			var jb := InputEventJoypadButton.new()
			jb.button_index = btn
			InputMap.action_add_event(a, jb)
		if PAD_AXES.has(a):
			var jm := InputEventJoypadMotion.new()
			jm.axis = PAD_AXES[a][0]
			jm.axis_value = PAD_AXES[a][1]
			InputMap.action_add_event(a, jm)
	# пауза и меню с геймпада
	var st := InputEventJoypadButton.new()
	st.button_index = JOY_START
	if not InputMap.action_has_event("ui_cancel", st):
		InputMap.action_add_event("ui_cancel", st)


func bind_event(code: int) -> InputEvent:
	if code < 0:
		var mb := InputEventMouseButton.new()
		mb.button_index = -code
		return mb
	var ev := InputEventKey.new()
	ev.physical_scancode = code  # физические клавиши: работает на любой раскладке
	return ev


func bind_name(code: int) -> String:
	if code < 0:
		match -code:
			BUTTON_LEFT:
				return tr("ЛКМ")
			BUTTON_RIGHT:
				return tr("ПКМ")
			BUTTON_MIDDLE:
				return tr("Колесо")
		return tr("Мышь %d") % -code
	return OS.get_scancode_string(code)


func _ensure_buses() -> void:
	for name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(name) == -1:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, name)
			AudioServer.set_bus_send(i, "Master")


func apply() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear2db(max(music, 0.001)))
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), music <= 0.01)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear2db(max(sfx, 0.001)))
	AudioServer.set_bus_mute(AudioServer.get_bus_index("SFX"), sfx <= 0.01)
	OS.vsync_enabled = vsync
	# 0.30: в полноэкранном режиме разрешение — это размер картинки (меньше — быстрее, но мягче),
	# экран растягивает её на себя; интерфейс при этом остаётся в своих 640x360
	_render_res = fs_render_res()
	if _render_res != Vector2.ZERO:
		get_tree().set_screen_stretch(SceneTree.STRETCH_MODE_VIEWPORT,
			SceneTree.STRETCH_ASPECT_EXPAND if aspect == "auto" else SceneTree.STRETCH_ASPECT_KEEP, _render_res)
	else:
		get_tree().set_screen_stretch(SceneTree.STRETCH_MODE_2D if sharp else SceneTree.STRETCH_MODE_VIEWPORT,
			SceneTree.STRETCH_ASPECT_EXPAND if aspect == "auto" else SceneTree.STRETCH_ASPECT_KEEP, Vector2(640, 360))
	# кадры: при вертикальной синхронизации их держит монитор, без неё — наш предел
	if fps_cap == 0:
		Engine.target_fps = 0 if vsync else monitor_hz()
	else:
		Engine.target_fps = max(0, fps_cap)
	get_viewport().msaa = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][int(clamp(msaa, 0, 2))]
	if not get_viewport().is_connected("size_changed", self, "_on_root_resized"):
		get_viewport().connect("size_changed", self, "_on_root_resized")
	call_deferred("_on_root_resized")
	TranslationServer.set_locale(lang)
	if OS.has_feature("standalone") or not OS.has_feature("editor"):
		OS.window_fullscreen = fullscreen
		if not fullscreen:
			# окно размером с экран уходит под панель задач и заголовок: низ картинки пропадал.
			# Если выбранный размер не влезает в рабочую область — просто разворачиваем окно
			var scr: Vector2 = OS.get_screen_size()
			var want: Vector2 = res
			if want == Vector2.ZERO:
				# первый запуск: самое большое из 16:9, что влезает с запасом под панель задач
				want = Vector2(960, 540)
				for r in [Vector2(1280, 720), Vector2(1600, 900), Vector2(1920, 1080)]:
					if r.x <= scr.x - 80 and r.y <= scr.y - 120:
						want = r
			if want.x > scr.x - 20 or want.y > scr.y - 90:
				OS.window_maximized = true
			else:
				OS.window_maximized = false
				OS.window_size = want
				OS.center_window()


var _render_res := Vector2.ZERO
var _in_override := false


func fs_render_res() -> Vector2:
	if fullscreen and sharp and res != Vector2.ZERO:
		return res
	return Vector2.ZERO


# картинка рендерится в _render_res, а интерфейс по-прежнему думает, что экран ~640x360
func _ui_override() -> void:
	if _render_res == Vector2.ZERO or _in_override:
		return
	var vp := get_viewport()
	var sz: Vector2 = vp.size
	if sz.x < 1 or sz.y < 1:
		return
	var r: float = sz.x / sz.y
	var ui := Vector2(640, 360)
	if r > 640.0 / 360.0:
		ui = Vector2(round(360.0 * r), 360)
	else:
		ui = Vector2(640, round(640.0 / r))
	if vp.get_size_override() == ui:
		return
	_in_override = true
	vp.set_size_override_stretch(true)
	vp.set_size_override(true, ui)
	_in_override = false


# размеры окна, которые влезают в монитор (плюс родной размер монитора)
func resolutions() -> Array:
	var scr: Vector2 = OS.get_screen_size()
	var out := []
	for r in STD_RES:
		if r.x <= scr.x and r.y <= scr.y:
			out.append(r)
	if not scr in out and scr.x >= 640:
		out.append(scr)
	if out.empty():
		out.append(Vector2(960, 540))
	out.sort_custom(self, "_res_less")
	return out


func _res_less(a: Vector2, b: Vector2) -> bool:
	return a.x < b.x or (a.x == b.x and a.y < b.y)


func monitor_hz() -> int:
	var hz: float = OS.get_screen_refresh_rate()
	if is_nan(hz) or hz < 24.0:
		return 60
	return int(round(hz))


func apply_preset(name: String) -> void:
	gfx = name
	if GFX_PRESETS.has(name):
		for k in GFX_PRESETS[name]:
			set(k, GFX_PRESETS[name][k])


# смещение интерфейса 640x360 к центру экрана, когда соотношение сторон не 16:9
func ui_offset() -> Vector2:
	var vs: Vector2 = get_viewport().get_visible_rect().size
	return ((vs - Vector2(640, 360)) / 2.0).floor()


# интерфейс рисуется в прямоугольнике 640x360 по центру, 3D — на весь экран
func fit_ui(c: Control) -> void:
	_fitted.append([c, "fit"])
	_refit_one(c, "fit")


# фон или затемнение внутри fit_ui-узла: растягиваем на весь экран
func cover(c: Control) -> void:
	_fitted.append([c, "cover"])
	_refit_one(c, "cover")


func fit_layer(l: CanvasLayer) -> void:
	_fitted.append([l, "layer"])
	_refit_one(l, "layer")


func _refit_one(n, how: String) -> void:
	var off := ui_offset()
	if how == "fit":
		n.anchor_left = 0
		n.anchor_top = 0
		n.anchor_right = 0
		n.anchor_bottom = 0
		n.rect_position = off
		n.rect_size = Vector2(640, 360)
	elif how == "cover":
		n.anchor_left = 0
		n.anchor_top = 0
		n.anchor_right = 1
		n.anchor_bottom = 1
		n.margin_left = -off.x
		n.margin_top = -off.y
		n.margin_right = off.x
		n.margin_bottom = off.y
	else:
		n.offset = off


# 0.30: страховка для ВСЕХ окон игры и модов: если окно (Panel/PanelContainer) вылезло за экран,
# оно само уменьшается и встаёт по центру. Так не надо подгонять каждое окно по отдельности.
var _guard_t := 0.0


func _process(delta: float) -> void:
	_guard_t -= delta
	if _guard_t > 0.0:
		return
	_guard_t = 0.25
	var vis: Rect2 = get_viewport().get_visible_rect()
	_guard_walk(get_tree().root, vis)


func _guard_walk(n: Node, vis: Rect2) -> void:
	for c in n.get_children():
		if (c is Spatial and c != get_tree().current_scene) or c is Viewport:
			continue  # 3D-мир не обходим, только сцену и её интерфейс
		if c is CanvasItem and not c.visible:
			continue
		if (c is Panel or c is PanelContainer) and not c.has_meta("no_guard"):
			_guard_one(c, vis)
			continue  # внутренние панели двигает родитель
		if c is ScrollContainer:
			continue
		_guard_walk(c, vis)


func _guard_one(p: Control, vis: Rect2) -> void:
	var sz: Vector2 = p.rect_size
	if sz.x < 40 or sz.y < 40 or sz.x > 3000 or sz.y > 3000:
		return
	var xf: Transform2D = p.get_global_transform()
	var ps: Vector2 = xf.get_scale()
	var gp: Vector2 = xf.origin
	var end: Vector2 = gp + sz * ps
	var pad := 4.0
	if p.has_meta("guard_pos"):
		# окно уменьшали раньше: если в обычном размере оно теперь влезает — возвращаем как было
		var parent_s0: Vector2 = ps / p.rect_scale if p.rect_scale.x > 0.01 else ps
		var gp0: Vector2 = p.get_parent().get_global_transform().xform(p.get_meta("guard_pos")) if p.get_parent() is CanvasItem else p.get_meta("guard_pos")
		var end0: Vector2 = gp0 + sz * parent_s0
		if gp0.x >= vis.position.x - 1 and gp0.y >= vis.position.y - 1 and end0.x <= vis.end.x + 1 and end0.y <= vis.end.y + 1:
			p.rect_scale = Vector2.ONE
			p.rect_position = p.get_meta("guard_pos")
			p.remove_meta("guard_pos")
			return
	if gp.x >= vis.position.x - 1 and gp.y >= vis.position.y - 1 and end.x <= vis.end.x + 1 and end.y <= vis.end.y + 1:
		return
	if not p.has_meta("guard_pos") and p.rect_scale == Vector2.ONE:
		p.set_meta("guard_pos", p.rect_position)
	# во сколько раз ужать (с учётом масштаба родителей), чтобы влезло с полями
	var parent_s: Vector2 = ps / p.rect_scale if p.rect_scale.x > 0.01 else ps
	var k: float = min(1.0, min((vis.size.x - pad * 2) / (sz.x * parent_s.x), (vis.size.y - pad * 2) / (sz.y * parent_s.y)))
	k = min(k, p.rect_scale.x) if k < 1.0 else p.rect_scale.x
	p.rect_scale = Vector2(k, k)
	var real: Vector2 = sz * parent_s * k
	p.rect_global_position = (vis.position + (vis.size - real) / 2.0).floor()


func _on_root_resized() -> void:
	_ui_override()
	var keep := []
	for e in _fitted:
		if is_instance_valid(e[0]):
			_refit_one(e[0], e[1])
			keep.append(e)
	_fitted = keep
	emit_signal("ui_resized")


func save_cfg() -> void:
	var c := ConfigFile.new()
	c.set_value("audio", "music", music)
	c.set_value("audio", "sfx", sfx)
	c.set_value("video", "fullscreen", fullscreen)
	c.set_value("video", "vsync", vsync)
	c.set_value("video", "sharp", sharp)
	c.set_value("video", "fs_native", true)
	c.set_value("video", "res", res)
	c.set_value("video", "aspect", aspect)
	c.set_value("video", "fps_cap", fps_cap)
	c.set_value("video", "gfx", gfx)
	c.set_value("video", "msaa", msaa)
	c.set_value("video", "mirror_q", mirror_q)
	c.set_value("video", "lights_q", lights_q)
	c.set_value("game", "lang", lang)
	lang_saved = true
	c.set_value("game", "twitch", twitch)
	c.set_value("game", "streamer", streamer)
	c.set_value("game", "slot", last_slot)
	c.set_value("input", "sens", sens)
	c.set_value("input", "keys", keys)
	c.set_value("player", "look", look)
	c.set_value("player", "owned", owned)
	c.set_value("player", "wallet", wallet)
	c.set_value("player", "tut_seen", tut_seen)
	c.save(PATH)


func load_cfg() -> void:
	var c := ConfigFile.new()
	if c.load(PATH) != OK:
		return
	music = c.get_value("audio", "music", music)
	sfx = c.get_value("audio", "sfx", sfx)
	fullscreen = c.get_value("video", "fullscreen", fullscreen)
	res_idx = int(clamp(c.get_value("video", "res_idx", res_idx), 0, RESOLUTIONS.size() - 1))
	vsync = c.get_value("video", "vsync", vsync)
	sharp = c.get_value("video", "sharp", sharp)
	if c.has_section_key("video", "res"):
		var rv = c.get_value("video", "res", res)
		res = rv if typeof(rv) == TYPE_VECTOR2 else Vector2.ZERO
	elif c.has_section_key("video", "res_idx"):
		res = RESOLUTIONS[res_idx]  # старый список размеров
	if fullscreen and not c.has_section_key("video", "fs_native"):
		# 0.32.3: старые настройки растягивали маленькую картинку на весь экран — один раз ставим родное разрешение
		res = Vector2.ZERO
		sharp = true
	aspect = str(c.get_value("video", "aspect", aspect))
	fps_cap = int(c.get_value("video", "fps_cap", fps_cap))
	gfx = str(c.get_value("video", "gfx", gfx))
	msaa = int(c.get_value("video", "msaa", msaa))
	mirror_q = int(c.get_value("video", "mirror_q", mirror_q))
	lights_q = int(c.get_value("video", "lights_q", lights_q))
	if c.has_section_key("game", "lang"):
		lang = str(c.get_value("game", "lang", lang))
		lang_saved = lang in LANGS
		if not lang_saved:
			lang = "en"
	twitch = str(c.get_value("game", "twitch", twitch))
	streamer = bool(c.get_value("game", "streamer", streamer))
	last_slot = int(clamp(int(c.get_value("game", "slot", 1)), 1, 5))
	sens = c.get_value("input", "sens", sens)
	var lk = c.get_value("player", "look", {})
	if typeof(lk) == TYPE_DICTIONARY:
		for key in lk:
			look[key] = lk[key]
	wallet = int(max(0, int(c.get_value("player", "wallet", 0))))
	tut_seen = bool(c.get_value("player", "tut_seen", false))
	var ow = c.get_value("player", "owned", [])
	if typeof(ow) == TYPE_ARRAY:
		for it in ow:
			if not it in owned:
				owned.append(it)
	if not "bag_mail" in owned:
		owned.append("bag_mail")  # v0.28: почтовый рюкзак у всех бесплатно
	# v0.18: наушники и бандану убрали (не садились на голову) — купленные возвращаем деньгами в личный кошелёк
	for it in REMOVED_ITEMS:
		if it in owned:
			owned.erase(it)
			wallet += int(REMOVED_ITEMS[it])
		for slot in ["hat", "face"]:
			if look.get(slot, "") == it:
				look[slot] = ""
	var k = c.get_value("input", "keys", {})
	if typeof(k) == TYPE_DICTIONARY:
		for a in k:
			if DEFAULT_KEYS.has(a):
				keys[a] = int(k[a])


func open_logs() -> void:
	OS.shell_open(ProjectSettings.globalize_path("user://logs"))
