extends Node
# Boombox mod for NOT MY PARCEL!
# A boombox stands in the pickup point. Press E (or LMB) on it: play / stop.
# While it plays: N next track, B previous track, + / - volume (stand next to it).
# While the point is closed it can be moved like decor (grab its base).
# Music: any .ogg / .mp3 / .wav in this mod's "music" folder, in alphabetical order.
# Volume: slider in the Mods window. While it plays, the game's own music goes silent.
# Co-op: everyone hears the same track; a friend without the file gets it from you.

const DEF_POS := Vector3(-4.2, 0.98, -0.3)  # on the counter, left part (next to the returns tray, not on it)
const CHUNK := 32000  # bytes per network packet when sending a track to a friend

var api
var dir := ""
var id := ""
var tracks := []  # [{name, size, path}]
var cur := -1  # index in tracks, -1 = off
var cur_name := ""
var player: AudioStreamPlayer
var prop: Sprite3D
var tex_on: Texture
var tex_off: Texture
var _incoming := {}  # name -> {total, parts: {}}
var _streams := {}  # name -> AudioStream (cache)
var main_ref = null
var _thread: Thread = null
var _loading := ""  # track being read in the thread
var _want := ""  # track to play once it's read
var _why := {}  # track -> why it can't play


func _mod_ready(mods_api, mod_dir: String) -> void:
	api = mods_api
	dir = mod_dir
	id = mod_dir.get_file()
	_scan_tracks()
	print("Boombox: ", tracks.size(), " track(s) in ", dir.plus_file("music"))
	player = AudioStreamPlayer.new()
	player.pause_mode = Node.PAUSE_MODE_PROCESS
	add_child(player)
	player.connect("finished", self, "_next_track")
	_apply_volume()
	api.connect("setting_changed", self, "_on_setting")
	api.connect("level_ready", self, "_on_level")
	api.connect("menu_ready", self, "_on_menu")
	tex_on = load("res://assets/props/boombox_on.png") if ResourceLoader.exists("res://assets/props/boombox_on.png") else null
	tex_off = load("res://assets/props/boombox_off.png") if ResourceLoader.exists("res://assets/props/boombox_off.png") else null


func _scan_tracks() -> void:
	tracks = []
	var d := Directory.new()
	if d.open(dir.plus_file("music")) != OK:
		return
	var names := []
	d.list_dir_begin(true, true)
	var f := d.get_next()
	while f != "":
		if f.get_extension().to_lower() in ["ogg", "mp3", "wav"]:
			names.append(f)
		f = d.get_next()
	d.list_dir_end()
	names.sort()
	for n in names:
		var p: String = dir.plus_file("music").plus_file(n)
		var fl := File.new()
		var size := 0
		if fl.open(p, File.READ) == OK:
			size = fl.get_len()
			fl.close()
		tracks.append({"name": n, "size": size, "path": p})


# ---------------------------------------------------------------- in the point

func _on_level(main) -> void:
	if tex_off == null:
		return
	main_ref = main
	var root: Spatial = main._movable("boombox", DEF_POS)
	prop = main.prop("boombox_off", Vector3.ZERO, PI, 0.6)  # facing into the room
	prop.double_sided = true
	main._adopt(root, prop)
	prop.translation = Vector3(0, 0.3, 0)
	api.clickable(prop, Vector3(0.3, 0.2, 0.14), tr_mod("[LMB/E] Boombox: play / stop   [N/B] track   [+/-] volume"), self, "_press")
	main._move_handle(root, Vector3(0.2, 0.05, 0.12), 0.02)
	root.set_meta("ext", Vector3(0.3, 0, 0.14))
	_show_state()
	# came in late: ask the host what is playing
	if get_tree().has_network_peer() and not get_tree().is_network_server():
		rpc_id(1, "bb_hello")


func _on_menu(_menu) -> void:
	if cur_name != "":
		_set_local(false, "")  # left the point (or the host left): music stops
	_want = ""
	prop = null
	main_ref = null


# while it plays: N (the "shop" key) next, B previous, + / - volume when you stand close
func _unhandled_input(event: InputEvent) -> void:
	if cur_name == "" or main_ref == null or not is_instance_valid(main_ref):
		return
	if main_ref.shift_over and not main_ref.get("evening"):
		return
	var key := 0
	if event is InputEventKey and event.pressed and not event.echo:
		key = event.physical_scancode if event.physical_scancode != 0 else event.scancode
	if event.is_action_pressed("shop") or key == KEY_B:
		get_tree().set_input_as_handled()
		if tracks.size() < 2:
			api.flash(tr_mod("Only one track in the music folder."), 1.5)
			return
		if key == KEY_B:
			_prev_track()
		else:
			_next_track()
	elif key in [KEY_EQUAL, KEY_PLUS, KEY_KP_ADD, KEY_MINUS, KEY_KP_SUBTRACT] and _near():
		get_tree().set_input_as_handled()
		var v: float = float(api.setting(id, "volume", 0.7))
		v = clamp(v + (0.1 if key in [KEY_EQUAL, KEY_PLUS, KEY_KP_ADD] else -0.1), 0.0, 1.0)
		api.set_setting(id, "volume", stepify(v, 0.05))
		api.flash(tr_mod("Boombox volume: ") + str(int(round(v * 100))) + "%", 1.0)


func _near() -> bool:
	var pl = main_ref.get("player")
	if pl == null or prop == null or not is_instance_valid(prop):
		return false
	return pl.global_transform.origin.distance_to(prop.global_transform.origin) < 3.5


func _press(_body) -> void:
	print("Boombox: pressed, playing=", cur_name, " tracks=", tracks.size())
	if cur >= 0 or cur_name != "":
		_set_local(false, "")
		_send(false, "", 0)
		return
	if tracks.empty():
		api.flash(tr_mod("No music yet: put .ogg / .mp3 / .wav into the boombox mod's music folder."), 3.5)
		return
	var t: Dictionary = tracks[0]
	_set_local(true, t.name)
	_send(true, t.name, t.size)


func _next_track() -> void:
	if cur_name == "":
		return
	var i := _index_of(cur_name)
	if i < 0:
		# a friend's track we only have in cache: just loop it
		player.play()
		return
	var t: Dictionary = tracks[(i + 1) % tracks.size()]
	_set_local(true, t.name)
	_send(true, t.name, t.size)


func _prev_track() -> void:
	var i := _index_of(cur_name)
	if i < 0:
		return
	var t: Dictionary = tracks[(i - 1 + tracks.size()) % tracks.size()]
	_set_local(true, t.name)
	_send(true, t.name, t.size)


func _index_of(n: String) -> int:
	for i in tracks.size():
		if tracks[i].name == n:
			return i
	return -1


func _set_local(on: bool, n: String) -> void:
	if not on:
		player.stop()
		cur = -1
		cur_name = ""
		_mute_game_music(false)
		_show_state()
		return
	if not _streams.has(n):
		_load_async(n)
		return
	var st = _streams[n]
	if st == null:
		print("Boombox: can't load ", n, " ", _why.get(n, ""))
		api.flash(tr_mod("Can't play this file: ") + n + "\n" + tr_mod(_why.get(n, "Use .ogg (Vorbis), .mp3 or .wav.")), 5.0)
		if cur_name == n:
			_set_local(false, "")
		return
	cur = _index_of(n)
	cur_name = n
	player.stream = st
	player.play()
	_mute_game_music(true)
	_show_state()
	print("Boombox: play ", n, " len=", st.get_length(), " vol_db=", player.volume_db, " bus=", player.bus, " master_mute=", AudioServer.is_bus_mute(0), " master_db=", AudioServer.get_bus_volume_db(0))
	api.flash("♪ " + n.get_basename(), 2.0)


func _show_state() -> void:
	if prop and is_instance_valid(prop) and tex_on and tex_off:
		prop.texture = tex_on if cur_name != "" else tex_off


func _mute_game_music(on: bool) -> void:
	var b := AudioServer.get_bus_index("Music")
	if b >= 0:
		AudioServer.set_bus_mute(b, on or Settings.music <= 0.01)


func _apply_volume() -> void:
	var v: float = float(api.setting(id, "volume", 0.7))
	player.volume_db = linear2db(max(v, 0.001))


func _on_setting(mod_id, key, _v) -> void:
	if mod_id == id and key == "volume":
		_apply_volume()


# ---------------------------------------------------------------- loading tracks

func _path_for(n: String) -> String:
	var i := _index_of(n)
	if i >= 0:
		return tracks[i].path
	if File.new().file_exists(_cache_path(n)):
		return _cache_path(n)
	return ""


# big or unusual files take a few seconds to read: do it in a thread, the game keeps running
func _load_async(n: String) -> void:
	_want = n
	if _loading != "":
		return  # the current load ends first, then _want starts
	var path := _path_for(n)
	if path == "":
		_streams[n] = null
		_set_local(true, n)
		return
	_loading = n
	api.flash(tr_mod("Loading the track...") + "  " + n.get_basename(), 1.5)
	_thread = Thread.new()
	_thread.start(self, "_bg_load", [n, path])


func _bg_load(args: Array) -> void:
	var st = _load_stream(args[0], args[1])
	call_deferred("_loaded", args[0], st)


func _loaded(n: String, st) -> void:
	if _thread:
		_thread.wait_to_finish()
		_thread = null
	_loading = ""
	_streams[n] = st
	var w := _want
	_want = ""
	if w == n:
		_set_local(true, n)
	elif w != "":
		_load_async(w)


func _exit_tree() -> void:
	if _thread:
		_thread.wait_to_finish()


func _load_stream(n: String, path: String):
	var ext := path.get_extension().to_lower()
	if ext == "wav":
		var w = api.load_file(path)
		if w == null:
			_why[n] = "This .wav format is not supported. Save it as PCM .wav or .ogg."
		return w
	var f := File.new()
	if f.open(path, File.READ) != OK:
		_why[n] = "The file can't be opened."
		return null
	var data := f.get_buffer(f.get_len())
	f.close()
	if ext == "ogg":
		if _has_bytes(data, "OpusHead", 200):
			_why[n] = "This .ogg is Opus inside, the game reads only Ogg Vorbis. Convert it to .ogg Vorbis, .mp3 or .wav."
			return null
		var o := AudioStreamOGGVorbis.new()
		o.data = data
		if o.get_length() <= 0.0:
			_why[n] = "This .ogg can't be read. Convert it to .ogg Vorbis, .mp3 or .wav."
			return null
		return o
	if ext == "mp3" and ClassDB.class_exists("AudioStreamMP3"):
		var m = ClassDB.instance("AudioStreamMP3")
		m.data = data
		if m.get_length() <= 0.0:
			_why[n] = "This .mp3 can't be read. Convert it to .ogg or .wav."
			return null
		return m
	_why[n] = "Use .ogg (Vorbis), .mp3 or .wav."
	return null


func _has_bytes(data: PoolByteArray, what: String, within: int) -> bool:
	var w := what.to_ascii()
	for i in range(0, min(within, data.size() - w.size())):
		var ok := true
		for j in w.size():
			if data[i + j] != w[j]:
				ok = false
				break
		if ok:
			return true
	return false


func _cache_path(n: String) -> String:
	return "user://boombox_cache".plus_file(n.get_file())


# ---------------------------------------------------------------- co-op

func _send(on: bool, n: String, size: int) -> void:
	if get_tree().has_network_peer():
		rpc("bb_set", on, n, size)


remote func bb_set(on: bool, n: String, size: int) -> void:
	if not on:
		_set_local(false, "")
		return
	var have := false
	var i := _index_of(n)
	if i >= 0 and tracks[i].size == size:
		have = true
	elif File.new().file_exists(_cache_path(n)):
		var f := File.new()
		if f.open(_cache_path(n), File.READ) == OK:
			have = f.get_len() == size
			f.close()
	if have:
		_set_local(true, n)
	else:
		api.flash(tr_mod("A friend's boombox: getting the track..."), 2.0)
		rpc_id(get_tree().get_rpc_sender_id(), "bb_req", n)


remote func bb_hello() -> void:
	if cur_name != "":
		var st_size := 0
		var i := _index_of(cur_name)
		if i >= 0:
			st_size = tracks[i].size
		rpc_id(get_tree().get_rpc_sender_id(), "bb_set", true, cur_name, st_size)


remote func bb_req(n: String) -> void:
	var to := get_tree().get_rpc_sender_id()
	var i := _index_of(n)
	if i < 0:
		return
	var f := File.new()
	if f.open(tracks[i].path, File.READ) != OK:
		return
	var data := f.get_buffer(f.get_len())
	f.close()
	var total := int(ceil(float(data.size()) / CHUNK))
	for k in total:
		rpc_id(to, "bb_chunk", n, k, total, data.subarray(k * CHUNK, min(data.size(), (k + 1) * CHUNK) - 1))
		if k % 8 == 7:
			yield(get_tree(), "idle_frame")  # don't flood the connection


remote func bb_chunk(n: String, k: int, total: int, part: PoolByteArray) -> void:
	if not _incoming.has(n):
		_incoming[n] = {"total": total, "parts": {}}
	_incoming[n]["parts"][k] = part
	if _incoming[n]["parts"].size() < total:
		return
	var all := PoolByteArray()
	for j in total:
		all.append_array(_incoming[n]["parts"][j])
	_incoming.erase(n)
	var d := Directory.new()
	d.make_dir_recursive("user://boombox_cache")
	var f := File.new()
	if f.open(_cache_path(n), File.WRITE) == OK:
		f.store_buffer(all)
		f.close()
	_streams.erase(n)
	_set_local(true, n)


# ---------------------------------------------------------------- tiny translations

const TR := {
	"[LMB/E] Boombox: play / stop": {"ru": "[ЛКМ/E] Бумбокс: включить / выключить", "de": "[LMT/E] Boombox: an / aus", "es": "[Clic/E] Radiocasete: encender / apagar"},
	"[LMB/E] Boombox: play / stop   [N/B] track   [+/-] volume": {"ru": "[ЛКМ/E] Бумбокс: вкл / выкл   [N/B] трек   [+/-] громкость", "de": "[LMT/E] Boombox: an / aus   [N/B] Track   [+/-] Lautstärke", "es": "[Clic/E] Radiocasete: on / off   [N/B] pista   [+/-] volumen"},
	"Only one track in the music folder.": {"ru": "В папке music только один трек.", "de": "Nur ein Track im Ordner music.", "es": "Solo hay una pista en la carpeta music."},
	"No music yet: put .ogg / .mp3 / .wav into the boombox mod's music folder.": {"ru": "Музыки нет: положи .ogg / .mp3 / .wav в папку music мода «Бумбокс».", "de": "Keine Musik: leg .ogg / .mp3 / .wav in den Ordner music des Boombox-Mods.", "es": "No hay música: pon .ogg / .mp3 / .wav en la carpeta music del mod."},
	"Loading the track...": {"ru": "Загружаю трек...", "de": "Track wird geladen...", "es": "Cargando la pista..."},
	"Boombox volume: ": {"ru": "Громкость бумбокса: ", "de": "Boombox-Lautstärke: ", "es": "Volumen del radiocasete: "},
	"This .wav format is not supported. Save it as PCM .wav or .ogg.": {"ru": "Такой .wav не поддерживается. Сохрани как обычный PCM .wav или .ogg.", "de": "Dieses .wav-Format geht nicht. Speichere es als PCM-.wav oder .ogg.", "es": "Este formato .wav no es compatible. Guárdalo como .wav PCM u .ogg."},
	"The file can't be opened.": {"ru": "Файл не открывается.", "de": "Die Datei lässt sich nicht öffnen.", "es": "No se puede abrir el archivo."},
	"This .ogg is Opus inside, the game reads only Ogg Vorbis. Convert it to .ogg Vorbis, .mp3 or .wav.": {"ru": "Внутри этого .ogg кодек Opus, а игра читает только Ogg Vorbis. Перегони в .ogg Vorbis, .mp3 или .wav.", "de": "In dieser .ogg steckt Opus, das Spiel liest nur Ogg Vorbis. Wandle sie in .ogg Vorbis, .mp3 oder .wav um.", "es": "Este .ogg lleva Opus dentro, el juego solo lee Ogg Vorbis. Conviértelo a .ogg Vorbis, .mp3 o .wav."},
	"This .ogg can't be read. Convert it to .ogg Vorbis, .mp3 or .wav.": {"ru": "Этот .ogg не читается. Перегони в .ogg Vorbis, .mp3 или .wav.", "de": "Diese .ogg ist unlesbar. Wandle sie in .ogg Vorbis, .mp3 oder .wav um.", "es": "No se puede leer este .ogg. Conviértelo a .ogg Vorbis, .mp3 o .wav."},
	"This .mp3 can't be read. Convert it to .ogg or .wav.": {"ru": "Этот .mp3 не читается. Перегони в .ogg или .wav.", "de": "Diese .mp3 ist unlesbar. Wandle sie in .ogg oder .wav um.", "es": "No se puede leer este .mp3. Conviértelo a .ogg o .wav."},
	"Use .ogg (Vorbis), .mp3 or .wav.": {"ru": "Подходят .ogg (Vorbis), .mp3 и .wav.", "de": "Nimm .ogg (Vorbis), .mp3 oder .wav.", "es": "Usa .ogg (Vorbis), .mp3 o .wav."},
	"Can't play this file: ": {"ru": "Не получается включить файл: ", "de": "Datei lässt sich nicht abspielen: ", "es": "No se puede reproducir: "},
	"A friend's boombox: getting the track...": {"ru": "Бумбокс напарника: получаем трек...", "de": "Boombox des Partners: Track wird geladen...", "es": "Radiocasete del compañero: recibiendo la pista..."},
}


func tr_mod(s: String) -> String:
	return str(TR.get(s, {}).get(Settings.lang, s))
