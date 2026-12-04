extends Node
# Моды. Ищем только в user://mods/ (%APPDATA%/<игра>/mods, кнопка «Открыть папку модов»).
# Моды из комплекта (<папка с игрой>/mods/) при первом запуске копируются туда.
# Что умеет мод (см. MODDING.md):
#   *.pck / *.zip рядом — заменяет любые ресурсы игры (собирается в Godot 3.6 как обычный экспорт)
#   папка с mod.json — {"name", "author", "version", "description", "languages": {"pl": "Polski"}}
#     lang/<код>.json — переводы (ключ — русская строка), можно добавить новый язык
#     lines.json      — новые фразы клиентов: {"orc": {"*": ["..%s.."], "en": [...]}, ...}
#     replace/...     — замена картинок (.png) и звуков (.wav/.ogg) по пути игры, без Godot:
#                       replace/assets/chars/orc_idle.png заменит res://assets/chars/orc_idle.png
#     main.gd         — скрипт мода (GDScript): подписывается на события игры ниже и меняет что хочет

# события для скриптов модов
signal menu_ready(menu)
signal level_ready(main)  # сцена пункта собрана (и в «закрыто», и в смене)
signal shift_started(main)
signal shift_ended(main)
signal customer_spawned(main, customer)
signal parcel_delivered(main, parcel, customer)
signal setting_changed(id, key, value)  # ползунок мода в окне «Моды»

const API_VERSION := 1
var main = null  # текущая сцена пункта (scripts/main.gd), null в меню
var scripts := []  # узлы скриптов модов
var _keep := []  # заменённые ресурсы держим, иначе выпадут из кэша

var mods := []  # [{name, author, version, description, path, kind}]
var extra_langs := {}  # код -> название, новые языки из модов
var lang_files := {}  # код -> [пути к json]
var lines := {}  # вид клиента -> язык ("*" = любой) -> [фразы]
var errors := []
var disabled := false
# v0.23: моды включаются и выключаются в меню (нужен перезапуск игры)
const CFG := "user://mods.cfg"
var states := {}  # id мода (имя папки/файла) -> true/false, поверх "disabled" в mod.json
var all_on := true  # общий выключатель модов
var restart_needed := false
var _cfg := ConfigFile.new()
# скрипты, которые только украшают (бумбокс из комплекта): достижения не выключают.
# Сверяем по контрольной сумме: правленый скрипт уже считается «меняющим игру»
const COSMETIC_SHA := ["4eb4f318572c6f3f51c736b155ec466378d970d10c97c603681f891425cb31bf", "ac24f879ab4512e0796d464acb7d7c53894757df716750f124c25f9aa43b9d02", "c36d5f77de428ef507ceb6fae85355d7d254a0124682cc35562fff677ac86349", "787944652e4270ebc970f46abed43bed311f4d584d5d10c24f48ee170cd02bb9", "009ea1b2bf6445453f69d2c384862f814cc3867e328d327c7f36dc9209568b9e"]


func _enter_tree() -> void:
	_migrate_old_dir()
	if _cfg.load(CFG) == OK:
		var st = _cfg.get_value("mods", "states", {})
		states = st if typeof(st) == TYPE_DICTIONARY else {}
		all_on = bool(_cfg.get_value("mods", "all_on", true))
	_install_bundled()
	if "--nomods" in OS.get_cmdline_args() or not all_on:
		disabled = true
		# список всё равно собираем, чтобы в меню можно было включить обратно
		for dir in dirs():
			_scan(dir, true)
		return
	for dir in dirs():
		_scan(dir)
	if mods.size() > 0:
		print("Mods: ", mods.size(), " loaded")
	call_deferred("_start_scripts")
	for e in errors:
		push_warning("Mods: " + e)


func dirs() -> Array:
	var out := [user_dir()]
	for a in OS.get_cmdline_args():
		if a.begins_with("--mods="):
			out.append(a.substr(7))
	return out


func user_dir() -> String:
	var d := Directory.new()
	d.make_dir_recursive("user://mods")
	return ProjectSettings.globalize_path("user://mods")


# моды из комплекта игры (<папка с игрой>/mods) переезжают в user://mods.
# Новый мод копируется целиком; у уже скопированного обновляются только main.gd и mod.json
# (музыка и свои файлы игрока не трогаются). Удалённый игроком мод не возвращается.
func _install_bundled() -> void:
	if OS.has_feature("editor"):
		return
	var src := OS.get_executable_path().get_base_dir().plus_file("mods")
	var d := Directory.new()
	if d.open(src) != OK:
		return
	var done = _cfg.get_value("mods", "installed", [])
	if typeof(done) != TYPE_ARRAY:
		done = []
	var dst := user_dir()
	d.list_dir_begin(true, true)
	var n := d.get_next()
	var changed := false
	while n != "":
		var sp := src.plus_file(n)
		var dp := dst.plus_file(n)
		if d.current_is_dir():
			if not n in done:
				_copy_tree(sp, dp)
				done.append(n)
				changed = true
			elif Directory.new().dir_exists(dp):
				for f in ["main.gd", "mod.json"]:
					if File.new().file_exists(sp.plus_file(f)):
						Directory.new().copy(sp.plus_file(f), dp.plus_file(f))
		elif n.get_extension().to_lower() in ["md", "txt", "pck", "zip"] and not n in done:
			Directory.new().copy(sp, dp)
			done.append(n)
			changed = true
		n = d.get_next()
	d.list_dir_end()
	if changed:
		_cfg.set_value("mods", "installed", done)
		_cfg.save(CFG)


# 0.28.2: папка в AppData теперь NotMyParcel (была punkt_vydachi). Один раз копируем старую,
# если новая пустая. Старая остаётся, её можно удалить руками.
func _migrate_old_dir() -> void:
	var now := OS.get_user_data_dir()
	var old := now.get_base_dir().plus_file("punkt_vydachi")
	var d := Directory.new()
	if not d.dir_exists(old) or d.dir_exists(now.plus_file("mods")) or File.new().file_exists(now.plus_file("save.json")):
		return
	_copy_tree(old, now)
	print("Moved user data from ", old, " to ", now)


func _copy_tree(src: String, dst: String) -> void:
	var d := Directory.new()
	d.make_dir_recursive(dst)
	if d.open(src) != OK:
		return
	d.list_dir_begin(true, true)
	var n := d.get_next()
	while n != "":
		if d.current_is_dir():
			_copy_tree(src.plus_file(n), dst.plus_file(n))
		elif not File.new().file_exists(dst.plus_file(n)):
			d.copy(src.plus_file(n), dst.plus_file(n))
		n = d.get_next()
	d.list_dir_end()


func _scan(dir: String, list_only := false) -> void:
	var d := Directory.new()
	if d.open(dir) != OK:
		return
	var names := []
	d.list_dir_begin(true, true)
	var n := d.get_next()
	while n != "":
		names.append(n)
		n = d.get_next()
	d.list_dir_end()
	names.sort()  # порядок загрузки — по алфавиту, поздний мод перекрывает ранний
	for nm in names:
		var p: String = dir.plus_file(nm)
		if d.dir_exists(p):
			_load_folder(p, nm, list_only)
		elif nm.get_extension().to_lower() in ["pck", "zip"]:
			if list_only or not is_on(nm, true):
				mods.append({"name": nm.get_basename(), "author": "", "version": "",
					"description": "", "path": p, "kind": "pck", "id": nm, "off": true, "def_on": true})
			elif ProjectSettings.load_resource_pack(p, true):
				mods.append({"name": nm.get_basename(), "author": "", "version": "",
					"description": "", "path": p, "kind": "pck", "id": nm})
			else:
				errors.append("can't load " + p)


func _json(path: String):
	var f := File.new()
	if f.open(path, File.READ) != OK:
		return null
	var r := JSON.parse(f.get_as_text())
	f.close()
	if r.error != OK:
		errors.append("%s: line %d: %s" % [path, r.error_line, r.error_string])
		return null
	return r.result


func _load_folder(p: String, nm: String, list_only := false) -> void:
	var info = _json(p.plus_file("mod.json"))
	if typeof(info) != TYPE_DICTIONARY:
		if File.new().file_exists(p.plus_file("mod.json")):
			return  # ошибка уже записана
		info = {}
	var m := {"name": str(info.get("name", nm)), "author": str(info.get("author", "")),
		"version": str(info.get("version", "")), "description": str(info.get("description", "")),
		"path": p, "kind": "folder", "id": nm, "def_on": not bool(info.get("disabled", false))}
	var sets = info.get("settings", [])
	if typeof(sets) == TYPE_ARRAY:
		m["settings"] = sets
	if File.new().file_exists(p.plus_file("main.gd")):
		m["has_script"] = true
	if list_only or not is_on(nm, not bool(info.get("disabled", false))):
		m["off"] = true
		mods.append(m)
		return
	var langs = info.get("languages", {})
	if typeof(langs) == TYPE_DICTIONARY:
		for code in langs:
			extra_langs[str(code)] = str(langs[code])
	# переводы
	var ld := Directory.new()
	if ld.open(p.plus_file("lang")) == OK:
		ld.list_dir_begin(true, true)
		var f := ld.get_next()
		while f != "":
			if f.get_extension() == "json":
				var code := f.get_basename()
				if not lang_files.has(code):
					lang_files[code] = []
				lang_files[code].append(p.plus_file("lang").plus_file(f))
			f = ld.get_next()
		ld.list_dir_end()
	# фразы клиентов
	var l = _json(p.plus_file("lines.json"))
	if typeof(l) == TYPE_DICTIONARY:
		for kind in l:
			var per = l[kind]
			if typeof(per) == TYPE_ARRAY:
				per = {"*": per}
			if typeof(per) != TYPE_DICTIONARY:
				continue
			if not lines.has(kind):
				lines[kind] = {}
			for lc in per:
				if typeof(per[lc]) != TYPE_ARRAY:
					continue
				if not lines[kind].has(lc):
					lines[kind][lc] = []
				for s in per[lc]:
					# фраза обязана содержать один %s (номер заказа)
					if typeof(s) == TYPE_STRING and s.count("%s") == 1 and s.count("%") == 1:
						lines[kind][lc].append(s)
					else:
						errors.append("%s: a line needs exactly one %%s: %s" % [nm, str(s)])
	_load_replacements(p.plus_file("replace"), "res://", nm)
	if File.new().file_exists(p.plus_file("main.gd")):
		m["script"] = p.plus_file("main.gd")
	mods.append(m)


# переводы из модов для языка code: {русская строка: перевод}
# --- включение/выключение и настройки модов ---------------------------------

func is_on(id: String, default_on: bool) -> bool:
	return bool(states.get(id, default_on))


# что игрок выбрал для мода (применится после перезапуска)
func wanted(m: Dictionary) -> bool:
	return is_on(str(m.get("id", m.name)), bool(m.get("def_on", true)))


func set_on(id: String, on: bool) -> void:
	states[id] = on
	restart_needed = _differs()
	_save_cfg()


func set_all_on(on: bool) -> void:
	all_on = on
	restart_needed = _differs()
	_save_cfg()


# выбор игрока отличается от того, что сейчас загружено
func _differs() -> bool:
	if all_on == disabled:
		return true
	if disabled:
		return false
	for m in mods:
		if wanted(m) == bool(m.get("off", false)):
			return true
	return false


func _save_cfg() -> void:
	_cfg.set_value("mods", "states", states)
	_cfg.set_value("mods", "all_on", all_on)
	_cfg.save(CFG)


# настройка мода (ползунок в окне «Моды»): id — имя папки мода
func setting(id: String, key: String, def = null):
	var v = _cfg.get_value("set_" + id, key, null)
	if v != null:
		return v
	for m in mods:
		if m.get("id", "") == id:
			for st in m.get("settings", []):
				if typeof(st) == TYPE_DICTIONARY and st.get("key", "") == key:
					return st.get("default", def)
	return def


func set_setting(id: String, key: String, v) -> void:
	_cfg.set_value("set_" + id, key, v)
	_cfg.save(CFG)
	emit_signal("setting_changed", id, key, v)


# перезапуск игры (моды подгружаются только при старте)
func restart_game() -> void:
	OS.execute(OS.get_executable_path(), OS.get_cmdline_args(), false)
	get_tree().quit()


func active() -> Array:
	var out := []
	for m in mods:
		if not m.get("off", false):
			out.append(m)
	return out


# что сверяем в коопе: моды, которые меняют игру
func signature() -> Array:
	var out := []
	for m in active():
		if _affects(m):
			out.append("%s %s" % [m.name, m.version])
	out.sort()
	return out


# кнопка/предмет мода в пункте: нажатие (ЛКМ/E) вызывает target.method(body)
func clickable(spr: Spatial, ext: Vector3, look: String, target: Object, method: String) -> StaticBody:
	if main == null:
		return null
	var b: StaticBody = main._clickable(spr, ext, look, method)
	b.set_meta("press_target", target)
	return b


func translations(code: String) -> Dictionary:
	var out := {}
	for path in lang_files.get(code, []):
		var d = _json(path)
		if typeof(d) == TYPE_DICTIONARY:
			for k in d:
				out[k] = str(d[k])
	return out


# дополнительные фразы клиента для текущего языка
func lines_for(kind: String, lang: String) -> Array:
	var out := []
	var per: Dictionary = lines.get(kind, {})
	out += per.get("*", [])
	out += per.get(lang, [])
	return out


# --- замена ресурсов -------------------------------------------------------

func _load_replacements(dir: String, res: String, nm: String) -> void:
	var d := Directory.new()
	if d.open(dir) != OK:
		return
	d.list_dir_begin(true, true)
	var f := d.get_next()
	while f != "":
		var full := dir.plus_file(f)
		if d.current_is_dir():
			_load_replacements(full, res.plus_file(f), nm)
		else:
			var r = load_file(full)
			if r:
				replace(res.plus_file(f), r)
			elif not f.get_extension() in ["import", "txt", "md"]:
				errors.append("%s: can't use %s (png, jpg, wav, ogg only)" % [nm, f])
		f = d.get_next()
	d.list_dir_end()


# загрузить картинку или звук с диска (не из игры): для модов без Godot
func load_file(path: String) -> Resource:
	match path.get_extension().to_lower():
		"png", "jpg", "jpeg", "webp":
			var img := Image.new()
			if img.load(path) != OK:
				return null
			var t := ImageTexture.new()
			t.create_from_image(img, 0)  # пиксель-арт: без фильтра и мипмапов
			return t
		"ogg":
			var f := File.new()
			if f.open(path, File.READ) != OK:
				return null
			var o := AudioStreamOGGVorbis.new()
			o.data = f.get_buffer(f.get_len())
			f.close()
			return o
		"wav":
			return _load_wav(path)
	return null


# res-путь игры теперь отдаёт этот ресурс: load("res://...") вернёт замену
func replace(res_path: String, r: Resource) -> void:
	if r == null:
		return
	r.take_over_path(res_path)
	_keep.append(r)


func _load_wav(path: String) -> AudioStreamSample:
	var f := File.new()
	if f.open(path, File.READ) != OK:
		return null
	if f.get_buffer(4).get_string_from_ascii() != "RIFF":
		f.close()
		return null
	f.get_32()
	f.get_buffer(4)  # WAVE
	var fmt := 1
	var ch := 1
	var rate := 44100
	var bits := 16
	var data := PoolByteArray()
	while f.get_position() + 8 <= f.get_len():
		var id := f.get_buffer(4).get_string_from_ascii()
		var size := f.get_32()
		var next := f.get_position() + size + (size % 2)
		if id == "fmt ":
			fmt = f.get_16()
			ch = f.get_16()
			rate = f.get_32()
			f.get_32()
			f.get_16()
			bits = f.get_16()
			if fmt == 0xFFFE and size >= 40:
				f.get_16()  # cbSize
				f.get_16()  # valid bits
				f.get_32()  # channel mask
				fmt = f.get_16()  # настоящий формат из SubFormat GUID
		elif id == "data":
			data = f.get_buffer(min(size, f.get_len() - f.get_position()))
		f.seek(next)
	f.close()
	if data.empty() or ch < 1 or not ((fmt == 1 and bits in [8, 16, 24, 32]) or (fmt == 3 and bits in [32, 64])):
		errors.append("%s: unsupported wav (format %d, %d-bit)" % [path.get_file(), fmt, bits])
		return null
	var s := AudioStreamSample.new()
	s.mix_rate = rate
	s.stereo = ch >= 2
	if fmt == 1 and bits == 8 and ch <= 2:
		# wav хранит 8 бит без знака, Godot ждёт со знаком
		for i in data.size():
			data[i] = (data[i] - 128) & 0xFF
		s.format = AudioStreamSample.FORMAT_8_BITS
		s.data = data
		return s
	s.format = AudioStreamSample.FORMAT_16_BITS
	if fmt == 1 and bits == 16 and ch <= 2:
		s.data = data
		return s
	s.data = _wav_to16(data, fmt, bits, ch)
	return s


# 24/32-бит, float и многоканальные wav -> 16 бит стерео/моно (медленно: зовите из потока)
func _wav_to16(data: PoolByteArray, fmt: int, bits: int, ch: int) -> PoolByteArray:
	var bps := bits / 8
	var keep: int = int(min(ch, 2))
	var frames := data.size() / (bps * ch)
	var inp := StreamPeerBuffer.new()
	inp.data_array = data
	var out := StreamPeerBuffer.new()
	out.resize(frames * keep * 2)
	for fr in frames:
		var base: int = fr * bps * ch
		for c in keep:
			var at: int = base + c * bps
			var v := 0
			if fmt == 3:
				inp.seek(at)
				var x: float = inp.get_float() if bits == 32 else inp.get_double()
				v = int(clamp(x, -1.0, 1.0) * 32767.0)
			elif bits == 16:
				v = data[at] | (data[at + 1] << 8)
			elif bits == 24:
				v = data[at + 1] | (data[at + 2] << 8)
			elif bits == 32:
				v = data[at + 2] | (data[at + 3] << 8)
			else:
				v = (data[at] - 128) << 8
			if v > 32767:
				v -= 65536
			out.put_16(v)
	return out.data_array


# --- скрипты модов ---------------------------------------------------------

func _start_scripts() -> void:
	for m in mods:
		if m.get("off", false) or not m.has("script"):
			continue
		var sc = load(m.script)
		if sc == null or not sc is Script or not sc.can_instance():
			errors.append("%s: main.gd has errors, see the log (Settings, Logs folder)" % m.name)
			continue
		var n = sc.new()
		if not n is Node:
			errors.append("%s: main.gd must start with 'extends Node'" % m.name)
			continue
		n.name = "mod_" + m.path.get_file().replace(".", "_")
		add_child(n)
		scripts.append(n)
		if n.has_method("_mod_ready"):
			n._mod_ready(self, m.path)
		print("Mods: script started: ", m.name)


# моды, меняющие игру (скрипты и паки ресурсов), выключают достижения и рекорды.
# Переводы, фразы и замена картинок/звуков — только внешний вид, их можно.
func affects_play() -> bool:
	for m in active():
		if _affects(m):
			return true
	return false


func _affects(m: Dictionary) -> bool:
	if m.kind == "pck":
		return true
	if m.has("script"):
		return not File.new().get_sha256(m.script) in COSMETIC_SHA
	return false


# вызывается игрой
func on_menu(menu) -> void:
	main = null
	emit_signal("menu_ready", menu)


func on_level(m) -> void:
	main = m
	emit_signal("level_ready", m)


# --- помощь для скриптов модов ---------------------------------------------

func flash(text: String, sec := 2.5) -> void:
	if main:
		main._flash(text, sec)


func add_money(n: int) -> void:
	if main:
		main.money = int(max(0, main.money + n))
		main._refresh_hud()


func add_line(kind: String, text: String, lang := "*") -> void:
	if text.count("%s") != 1:
		errors.append("add_line: a line needs exactly one %s: " + text)
		return
	if not lines.has(kind):
		lines[kind] = {}
	if not lines[kind].has(lang):
		lines[kind][lang] = []
	lines[kind][lang].append(text)
