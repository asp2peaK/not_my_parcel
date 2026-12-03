extends Node
# Boombox mod for NOT MY PARCEL!
# A boombox stands in the pickup point. Press E (or LMB) on it: play / stop. N: next track.
# While the point is closed it can be moved like decor (grab its base).
# Music: any .ogg / .mp3 / .wav in this mod's "music" folder, in alphabetical order.
# Volume: slider in the Mods window. While it plays, the game's own music goes silent.
# Co-op: everyone hears the same track; a friend without the file gets it from you.

const DEF_POS := Vector3(-5.0, 0.98, -0.3)  # on the counter, left end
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
	api.clickable(prop, Vector3(0.3, 0.2, 0.14), tr_mod("[LMB/E] Boombox: play / stop   [N] next track"), self, "_press")
	main._move_handle(root, Vector3(0.2, 0.05, 0.12), 0.02)
	root.set_meta("ext", Vector3(0.3, 0, 0.14))
	_show_state()
	# came in late: ask the host what is playing
	if get_tree().has_network_peer() and not get_tree().is_network_server():
		rpc_id(1, "bb_hello")


func _on_menu(_menu) -> void:
	prop = null
	main_ref = null


# N (the "shop" key): next track while the boombox plays
func _unhandled_input(event: InputEvent) -> void:
	if cur_name == "" or main_ref == null or not is_instance_valid(main_ref):
		return
	if main_ref.shift_over or not event.is_action_pressed("shop"):
		return
	get_tree().set_input_as_handled()
	if tracks.size() < 2:
		api.flash(tr_mod("Only one track in the music folder."), 1.5)
		return
	_next_track()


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
	var st = _stream_for(n)
	if st == null:
		print("Boombox: can't load ", n)
		api.flash(tr_mod("Can't play this file: ") + n + "\n" + tr_mod("Use .ogg or PCM 16-bit .wav."), 4.0)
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

func _stream_for(n: String):
	if _streams.has(n):
		return _streams[n]
	var path := ""
	var i := _index_of(n)
	if i >= 0:
		path = tracks[i].path
	elif File.new().file_exists(_cache_path(n)):
		path = _cache_path(n)
	if path == "":
		return null
	var st = _load_stream(path)
	if st:
		_streams[n] = st
	return st


func _load_stream(path: String):
	var ext := path.get_extension().to_lower()
	if ext == "wav":
		return api.load_file(path)
	var f := File.new()
	if f.open(path, File.READ) != OK:
		return null
	var data := f.get_buffer(f.get_len())
	f.close()
	if ext == "ogg":
		var o := AudioStreamOGGVorbis.new()
		o.data = data
		return o
	if ext == "mp3" and ClassDB.class_exists("AudioStreamMP3"):
		var m = ClassDB.instance("AudioStreamMP3")
		m.data = data
		return m
	return null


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
	"[LMB/E] Boombox: play / stop   [N] next track": {"ru": "[ЛКМ/E] Бумбокс: вкл / выкл   [N] следующий трек", "de": "[LMT/E] Boombox: an / aus   [N] nächster Track", "es": "[Clic/E] Radiocasete: on / off   [N] siguiente pista"},
	"Only one track in the music folder.": {"ru": "В папке music только один трек.", "de": "Nur ein Track im Ordner music.", "es": "Solo hay una pista en la carpeta music."},
	"No music yet: put .ogg / .mp3 / .wav into the boombox mod's music folder.": {"ru": "Музыки нет: положи .ogg / .mp3 / .wav в папку music мода «Бумбокс».", "de": "Keine Musik: leg .ogg / .mp3 / .wav in den Ordner music des Boombox-Mods.", "es": "No hay música: pon .ogg / .mp3 / .wav en la carpeta music del mod."},
	"Can't play this file: ": {"ru": "Не получается включить файл: ", "de": "Datei lässt sich nicht abspielen: ", "es": "No se puede reproducir: "},
	"Use .ogg or PCM 16-bit .wav.": {"ru": "Нужен .ogg или .wav PCM 16 бит.", "de": "Nimm .ogg oder PCM-16-Bit-.wav.", "es": "Usa .ogg o .wav PCM de 16 bits."},
	"A friend's boombox: getting the track...": {"ru": "Бумбокс напарника: получаем трек...", "de": "Boombox des Partners: Track wird geladen...", "es": "Radiocasete del compañero: recibiendo la pista..."},
}


func tr_mod(s: String) -> String:
	return str(TR.get(s, {}).get(Settings.lang, s))
