extends Spatial
# Зеркало: настоящее отражение (вторая камера в маленький Viewport) и редактор внешности по клику.

const Doll := preload("res://scripts/paperdoll.gd")
# стекло в раме: x 15–71, y 34–133 из 88×160; высота подобрана, чтобы видеть себя с головой
const H := 2.4
const GW := H * 56.0 / 160.0
const GH := H * 99.0 / 160.0
const GLASS_Y := H * (160.0 - 83.5) / 160.0

var gender_icon: TextureRect = null  # значок парня/девушки в строке «Пол»
var main
var vp: Viewport
var cam: Camera
var doll
var glass: MeshInstance
var panel: PanelContainer
var preview: Control
var info: Label
var buy_btn: Button
var nick_edit: LineEdit
var rows := {}
var edit := {}
var saved := {}
var view_i := 0
var fit_row: HBoxContainer
var fit_slot := "hat"
var fit_slot_btn: Button
var fit_info: Label
const VIEWS := ["front", "side", "back"]


func build(m) -> void:
	main = m
	var fr := Sprite3D.new()
	var t: Texture = load("res://assets/props/mirror.png")
	t.flags = 0
	fr.texture = t
	fr.pixel_size = H / t.get_height()
	fr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	fr.translation = Vector3(0, H / 2.0, 0)
	fr.layers = 4  # рамку камера зеркала не видит
	add_child(fr)
	main._clickable(fr, Vector3(0.53, 1.15, 0.06), tr("[ЛКМ/E] Зеркало: сменить внешность"), "_open_mirror")
	vp = Viewport.new()
	_apply_quality()
	Settings.connect("gfx_changed", self, "_apply_quality")
	# v_flip у вьюпорта в GLES2 переворачивает и порядок вершин: пол и стойка пропадали из отражения.
	# Поэтому картинку переворачиваем в материале стекла (uv по Y)
	vp.render_target_update_mode = Viewport.UPDATE_ALWAYS
	vp.shadow_atlas_size = 0
	vp.msaa = Viewport.MSAA_DISABLED
	add_child(vp)
	cam = Camera.new()
	cam.cull_mask = 1 | 2
	vp.add_child(cam)
	cam.current = true
	glass = MeshInstance.new()
	var q := QuadMesh.new()
	q.size = Vector2(GW, GH)
	glass.mesh = q
	var gm := SpatialMaterial.new()
	gm.flags_unshaded = true
	gm.albedo_texture = vp.get_texture()
	gm.uv1_scale = Vector3(-1, -1, 1)
	gm.uv1_offset = Vector3(1, 1, 0)
	gm.albedo_color = Color(0.92, 0.95, 1.0)
	glass.material_override = gm
	glass.translation = Vector3(0, GLASS_Y, -0.01)
	glass.layers = 4  # само стекло камера зеркала не видит
	add_child(glass)
	doll = Doll.new()
	doll.set_layers(2)
	doll.view_cam = cam
	doll.front_cos = 0.8  # в зеркале поворот заметнее: уже с ~37° видно бок
	main.add_child(doll)
	doll.set_look(Settings.look)
	if main.player and main.player.cam:
		main.player.cam.cull_mask = main.player.cam.cull_mask & ~2
	# камеру зеркала ставим последней в кадре, когда игрок (или камера трейлера) уже сдвинут:
	# иначе отражение отстаёт на кадр и дёргается
	process_priority = 1000


var _last_pos := Vector3.ZERO
var _spd := 0.0


var _frame := 0


# качество отражения: размер картинки и как часто она обновляется
func _apply_quality() -> void:
	if vp == null:
		return
	var q: int = int(clamp(Settings.mirror_q, 0, 2))
	vp.size = [Vector2(102, 180), Vector2(153, 270), Vector2(204, 360)][q]
	vp.render_target_update_mode = Viewport.UPDATE_ALWAYS


func _process(_d: float) -> void:
	if vp and Settings.mirror_q == 0:
		# низкая графика: зеркало обновляется через кадр
		_frame += 1
		vp.render_target_update_mode = Viewport.UPDATE_ONCE if _frame % 2 == 0 else Viewport.UPDATE_DISABLED
	if main == null or main.player == null:
		return
	if doll:
		doll.flashlight = Game.event == "blackout"
	var p = main.player
	doll.global_transform.origin = p.global_transform.origin
	doll.rotation.y = p.rotation.y
	# идёт ли игрок — по сдвигу за кадр (так работает и в трейлере, где камеру двигает скрипт)
	var pos: Vector3 = p.global_transform.origin
	var spd: float = Vector2(pos.x - _last_pos.x, pos.z - _last_pos.z).length() / max(_d, 0.001)
	_last_pos = pos
	_spd = lerp(_spd, spd, 0.3)
	doll.walking = _spd > 0.4
	doll.carrying = p.held != null
	_mirror_hands(p)
	doll.set_state(p.down_dir if p.stun_t > 0.0 else "", p.curse == "bighead")
	var E: Vector3 = p.cam.global_transform.origin
	var C: Vector3 = global_transform.origin + Vector3(0, GLASS_Y, 0)
	var n: Vector3 = global_transform.basis.z.normalized()
	var d: float = (E - C).dot(n)
	var near: bool = d > 0.15 and (E - C).length() < 9.0
	vp.render_target_update_mode = Viewport.UPDATE_ALWAYS if near else Viewport.UPDATE_DISABLED
	if not near:
		return
	var E2: Vector3 = E - 2.0 * d * n
	# камера за зеркалом смотрит перпендикулярно стеклу, а несимметричный frustum
	# вырезает ровно прямоугольник стекла: картинка ложится на стекло без искажений,
	# а ближняя плоскость совпадает со стеклом и стена за зеркалом не попадает в кадр
	var b: Basis = global_transform.basis.orthonormalized().rotated(Vector3.UP, PI)
	cam.global_transform = Transform(b, E2)
	var rel: Vector3 = C - E2
	var depth: float = rel.dot(n)
	var nr: float = max(0.02, depth - 0.02)
	var k: float = nr / depth
	var ox: float = rel.dot(b.x) * k
	var oy: float = rel.dot(b.y) * k
	cam.keep_aspect = Camera.KEEP_WIDTH
	cam.set_frustum(GW * k, Vector2(ox, oy), nr, 40.0)


# коробки в руках висят перед камерой игрока, а в отражении это далеко от нарисованных рук: «летают».
# Поэтому настоящие коробки зеркалу не показываем (слой 4), а в руки кукле кладём их копию
var _hidden := []
var _proxies := []


func _mirror_hands(p) -> void:
	var now := []
	for b in p.stack:
		if is_instance_valid(b):
			now.append(b)
	for b in _hidden:
		if is_instance_valid(b) and not b in now:
			_set_vis_layers(b, 1)
	for b in now:
		if not b in _hidden:
			_set_vis_layers(b, 4)
	_hidden = now
	# 0.29: копия каждой коробки из стопки, а не только верхней
	var show: bool = doll.down == ""
	var y := 1.05
	var k_all := 1.0
	for bx in now:
		k_all = min(k_all, 0.42 / max(bx.size.x, max(bx.size.y, bx.size.z)))
	for i in max(now.size(), _proxies.size()):
		if i >= _proxies.size():
			var pm := MeshInstance.new()
			pm.mesh = CubeMesh.new()
			pm.layers = 2
			doll.add_child(pm)
			_proxies.append(pm)
		var px: MeshInstance = _proxies[i]
		px.visible = show and i < now.size()
		if not px.visible:
			continue
		var bx = now[i]
		var mi: MeshInstance = null
		for ch in bx.get_children():
			if ch is MeshInstance:
				mi = ch
				break
		if mi == null:
			px.visible = false
			continue
		var sz: Vector3 = bx.size
		# в руках кукла держит коробки поменьше: иначе они закрывают лицо
		(px.mesh as CubeMesh).size = sz * k_all
		px.material_override = mi.material_override
		px.translation = Vector3(0, y + sz.y * k_all / 2.0 - 0.1, -0.22 - sz.z * k_all / 2.0)
		y += sz.y * k_all


func _set_vis_layers(n: Node, l: int) -> void:
	for ch in n.get_children():
		if ch is VisualInstance:
			ch.layers = l
		_set_vis_layers(ch, l)


# ---------------------------------------------------------------- редактор
# окно всегда целиком на экране: если не влезает (маленькое окно, длинные строки, подгонка) — уменьшаем
func _fit_panel(_a = null) -> void:
	if panel == null or not is_instance_valid(panel):
		return
	var scr: Vector2 = panel.get_viewport_rect().size
	var sz: Vector2 = panel.rect_size
	if sz.x < 1 or sz.y < 1:
		return
	var k: float = min(1.0, min((scr.x - 8.0) / sz.x, (scr.y - 8.0) / sz.y))
	panel.rect_scale = Vector2(k, k)
	panel.rect_global_position = ((scr - sz * k) / 2.0).floor()


func open() -> void:
	saved = Settings.look.duplicate()
	edit = Settings.look.duplicate()
	if not edit.get("face", "") in Doll.FACES:
		edit["face"] = ""
	if not edit.get("hat", "") in Doll.HATS:
		edit["hat"] = ""
	if not edit.get("gender", "m") in Doll.GENDERS:
		edit["gender"] = "m"
	if panel:
		panel.queue_free()
	panel = PanelContainer.new()
	panel.theme = load("res://scripts/ui_theme.gd").make()
	panel.pause_mode = Node.PAUSE_MODE_PROCESS
	panel.rect_position = Vector2(40, 4)
	panel.rect_min_size = Vector2(420, 300)
	panel.set_meta("keep", true)  # редактор видно и в трейлере
	panel.connect("resized", self, "_fit_panel")
	if not get_viewport().is_connected("size_changed", self, "_fit_panel"):
		get_viewport().connect("size_changed", self, "_fit_panel")
	main.pause_panel.get_parent().add_child(panel)
	var font: Font = main.font_big.duplicate()
	if font is DynamicFont:
		font.outline_size = 0
	var v := VBoxContainer.new()
	panel.add_child(v)
	var title := Label.new()
	title.text = tr("ЗЕРКАЛО")
	title.align = Label.ALIGN_CENTER
	title.add_font_override("font", font)
	load("res://scripts/ui_theme.gd").banner(title)
	v.add_child(title)
	var h := HBoxContainer.new()
	v.add_child(h)
	var left := VBoxContainer.new()
	h.add_child(left)
	preview = Control.new()
	preview.rect_min_size = Vector2(160, 236)
	preview.rect_clip_content = true
	left.add_child(preview)
	var rot := Button.new()
	rot.text = tr("Повернуть")
	rot.add_font_override("font", font)
	rot.connect("pressed", self, "_rotate")
	left.add_child(rot)
	var r := VBoxContainer.new()
	r.add_constant_override("separation", 1)  # строка «Пол» (v0.25): иначе с подгонкой окно не влезает
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(r)
	var nr := HBoxContainer.new()
	r.add_child(nr)
	var nl := Label.new()
	nl.text = tr("Ник")
	nl.rect_min_size = Vector2(78, 0)
	nl.add_font_override("font", font)
	nr.add_child(nl)
	nick_edit = LineEdit.new()
	nick_edit.text = edit.get("nick", "")
	nick_edit.max_length = 16
	nick_edit.placeholder_text = tr("Игрок")
	nick_edit.rect_min_size = Vector2(230, 0)
	nick_edit.add_font_override("font", font)
	nr.add_child(nick_edit)
	for key in ["race", "gender", "skin", "apron", "apron_fab", "apron_pat", "pat_color", "hat", "face", "back", "pet"]:
		var row := HBoxContainer.new()
		r.add_child(row)
		var l := Label.new()
		l.text = tr({"race": "Раса", "gender": "Пол", "skin": "Кожа", "apron": "Фартук", "apron_fab": "Ткань", "apron_pat": "Узор", "pat_color": "Цвет", "hat": "Шапка", "face": "Лицо", "back": "Спина", "pet": "Питомец"}[key])
		l.rect_min_size = Vector2(78, 0)
		l.add_font_override("font", font)
		row.add_child(l)
		var a := Button.new()
		a.text = "<"
		a.add_font_override("font", font)
		a.connect("pressed", self, "_step", [key, -1])
		row.add_child(a)
		if key == "gender" and ResourceLoader.exists("res://assets/ui/gender_m.png"):
			gender_icon = TextureRect.new()
			gender_icon.rect_min_size = Vector2(20, 20)
			gender_icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			row.add_child(gender_icon)
		var val := Label.new()
		val.rect_min_size = Vector2(196 if key != "gender" or gender_icon == null else 172, 0)
		val.align = Label.ALIGN_CENTER
		val.clip_text = true
		val.add_font_override("font", font)
		row.add_child(val)
		var b := Button.new()
		b.text = ">"
		b.add_font_override("font", font)
		b.connect("pressed", self, "_step", [key, 1])
		row.add_child(b)
		rows[key] = val
	info = Label.new()
	info.autowrap = true
	info.rect_min_size = Vector2(330, 34)
	info.add_font_override("font", font)
	r.add_child(info)
	var br := HBoxContainer.new()
	r.add_child(br)
	buy_btn = Button.new()
	buy_btn.add_font_override("font", font)
	buy_btn.connect("pressed", self, "_buy")
	br.add_child(buy_btn)
	var fb := Button.new()
	fb.text = tr("Подгонка")
	fb.hint_tooltip = tr("Подвинуть шапку или очки, если сидят криво")
	fb.add_font_override("font", font)
	fb.connect("pressed", self, "_toggle_fit")
	br.add_child(fb)
	var ok := Button.new()
	ok.text = tr("Готово")
	ok.add_font_override("font", font)
	ok.connect("pressed", self, "close")
	br.add_child(ok)
	_build_fit_row(v, font)
	if Net.active and main.has_method("net_busy"):
		main.rpc("net_busy", "mirror")  # напарники видят: стоит у зеркала, примеряет
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_refresh()
	call_deferred("_fit_panel")


# ---- редактор посадки: двигает надетую вещь для текущей расы и ракурса, пишет user://fit_user.json
func _build_fit_row(v: VBoxContainer, font: Font) -> void:
	fit_row = HBoxContainer.new()
	fit_row.visible = false
	v.add_child(fit_row)
	fit_slot_btn = Button.new()
	fit_slot_btn.add_font_override("font", font)
	fit_slot_btn.rect_min_size = Vector2(64, 0)
	fit_slot_btn.connect("pressed", self, "_fit_slot")
	fit_row.add_child(fit_slot_btn)
	for b in [["<", -1, 0, 0], [">", 1, 0, 0], ["^", 0, -1, 0], ["v", 0, 1, 0], ["-", 0, 0, -1], ["+", 0, 0, 1]]:
		var bt := Button.new()
		bt.text = b[0]
		bt.add_font_override("font", font)
		bt.connect("pressed", self, "_fit_nudge", [b[1], b[2], b[3]])
		fit_row.add_child(bt)
	fit_info = Label.new()
	fit_info.rect_min_size = Vector2(70, 0)
	fit_info.add_font_override("font", font)
	fit_row.add_child(fit_info)
	var rs := Button.new()
	rs.text = tr("Сброс")
	rs.add_font_override("font", font)
	rs.connect("pressed", self, "_fit_reset")
	fit_row.add_child(rs)
	var cp := Button.new()
	cp.text = tr("Копировать")
	cp.hint_tooltip = tr("Скопировать все правки посадки (файл fit_user.json в папке сохранений)")
	cp.add_font_override("font", font)
	cp.connect("pressed", self, "_fit_copy")
	fit_row.add_child(cp)


func _toggle_fit() -> void:
	fit_row.visible = not fit_row.visible
	_refresh()


const FIT_SLOTS := ["hat", "face", "back", "pet"]
const FIT_SLOT_NAMES := {"hat": "Шапка", "face": "Лицо", "back": "Спина", "pet": "Питомец"}


func _fit_slot() -> void:
	fit_slot = FIT_SLOTS[(FIT_SLOTS.find(fit_slot) + 1) % FIT_SLOTS.size()]
	_refresh()


# какую вещь сейчас двигаем; сзади лица не видно — тогда только шапка
func _fit_id() -> String:
	var view: String = VIEWS[view_i]
	if fit_slot == "face" and view == "back":
		return ""
	return edit.get(fit_slot, "")


func _fit_nudge(dx: int, dy: int, ds: int) -> void:
	var id := _fit_id()
	if id == "":
		return
	var a: Array = Doll.fit_of(Doll.body_key(edit), VIEWS[view_i], id)
	a[0] += dx
	a[1] += dy
	a[2] = clamp(stepify(a[2] + ds * 0.05, 0.01), 0.4, 2.5)
	Doll.set_fit(Doll.body_key(edit), VIEWS[view_i], id, a)
	_fit_changed()


func _fit_reset() -> void:
	var id := _fit_id()
	if id != "":
		Doll.reset_fit(Doll.body_key(edit), VIEWS[view_i], id)
		_fit_changed()


func _fit_copy() -> void:
	OS.clipboard = Doll.user_fit_json()
	main._flash(tr("Скопировано: пришли это разработчику"), 2.5)


func _fit_changed() -> void:
	doll._view = ""  # отражение перерисует вещь
	_refresh()


func is_open() -> bool:
	return panel != null and is_instance_valid(panel) and panel.visible


func _rotate() -> void:
	view_i = (view_i + 1) % VIEWS.size()
	_refresh()


func _list(key: String) -> Array:
	match key:
		"race":
			return Doll.RACES
		"gender":
			return Doll.GENDERS
		"skin":
			return [0, 1, 2]
		"apron":
			return range(Doll.APRONS.size())
		"apron_pat":
			return Doll.PATTERNS
		"pat_color":
			return Doll.PAT_COLORS
		"apron_fab":
			var fo := []
			for id in Doll.FABRICS:
				if id == "" or ResourceLoader.exists("res://assets/acc/fabric_%s.png" % id.trim_prefix("fab_")):
					fo.append(id)
			return fo
		"hat":
			return Doll.HATS
		"face":
			return Doll.FACES
		"back", "pet":
			var out := []
			for id in (Doll.BACKS if key == "back" else Doll.PETS):
				if Doll.has_art(id):
					out.append(id)
			return out
	return []


func _step(key: String, d: int) -> void:
	var arr: Array = _list(key)
	var i: int = arr.find(edit.get(key))
	if i < 0:
		i = 0
	edit[key] = arr[(i + d + arr.size()) % arr.size()]
	_refresh()


func _cur_locked() -> String:
	# первая некупленная вещь в текущем наборе
	for key in ["race", "hat", "face", "back", "pet", "apron_fab", "pat_color"]:
		var id: String = edit.get(key, "")
		if not Doll.owns(id):
			return id
	return ""


func _price(id: String) -> int:
	if id in Doll.RACES:
		return Doll.RACE_PRICE[id]
	return Doll.PRICE.get(id, 0)


func _refresh() -> void:
	if Net.active and main and main.has_method("net_look"):
		main.rpc("net_look", edit)  # напарники сразу видят примерку
	rows["race"].text = tr(Doll.RACE_NAMES[edit["race"]])
	rows["gender"].text = tr(Doll.GENDER_NAMES[edit.get("gender", "m")])
	if gender_icon:
		gender_icon.texture = load("res://assets/ui/gender_%s.png" % edit.get("gender", "m"))
	if edit.get("gender", "m") == "f" and not Doll.has_female(edit["race"]):
		rows["gender"].text += "*"  # кадров девушки этой расы ещё нет: пока показывается парень
	rows["skin"].text = "%d / 3" % (int(edit["skin"]) + 1)
	rows["apron"].text = "■■■"
	rows["apron"].add_color_override("font_color", Doll.APRONS[int(edit["apron"])])
	rows["apron_pat"].text = tr(Doll.PATTERN_NAMES.get(str(edit.get("apron_pat", "")), "Без узора"))
	rows["hat"].text = tr(Doll.ITEM_NAMES[edit["hat"]])
	rows["face"].text = tr(Doll.ITEM_NAMES[edit["face"]])
	rows["back"].text = tr(Doll.ITEM_NAMES.get(str(edit.get("back", "")), "Нет"))
	rows["pet"].text = tr(Doll.ITEM_NAMES.get(str(edit.get("pet", "")), "Нет"))
	rows["apron_fab"].text = tr(Doll.ITEM_NAMES.get(str(edit.get("apron_fab", "")), "Нет")) if str(edit.get("apron_fab", "")) != "" else tr("Обычная")
	var pcid := str(edit.get("pat_color", ""))
	rows["pat_color"].text = tr(Doll.ITEM_NAMES.get(pcid, "Нет")) if pcid != "" else tr("Тон фартука")
	for key in ["race", "hat", "face", "back", "pet", "apron_fab", "pat_color"]:
		var locked: bool = not Doll.owns(str(edit.get(key, "")))
		rows[key].add_color_override("font_color", Color(0.55, 0.35, 0.3) if locked else Color(0.24, 0.14, 0.07))
	Doll.preview_into(preview, edit, VIEWS[view_i], 2.0)
	if fit_row and fit_row.visible:
		fit_slot_btn.text = tr(FIT_SLOT_NAMES.get(fit_slot, "Шапка"))
		var id := _fit_id()
		if id == "":
			fit_info.text = tr("нет вещи")
		else:
			var a: Array = Doll.fit_of(Doll.body_key(edit), VIEWS[view_i], id)
			fit_info.text = "%d,%d x%.2f" % [a[0], a[1], a[2]]
	var lk := _cur_locked()
	if lk == "":
		info.text = (tr("Личный кошелёк: %d") if Net.active else tr("Монеты: %d")) % _coins()
		buy_btn.visible = false
	else:
		var pr := _price(lk)
		var nm: String = tr(Doll.RACE_NAMES[lk]) if lk in Doll.RACES else tr(Doll.ITEM_NAMES[lk])
		buy_btn.visible = true
		if pr < 0:
			info.text = tr("«%s» — секрет. Найди, кто их носит...") % nm
			buy_btn.visible = false
		elif Game.mode != "career" and not Net.active:
			info.text = tr("«%s»: %d монет. Купить можно в карьере.") % [nm, pr]
			buy_btn.visible = false
		else:
			info.text = (tr("«%s»: %d монет (в личном кошельке %d)") if Net.active else tr("«%s»: %d монет (у тебя %d)")) % [nm, pr, _coins()]
			buy_btn.text = tr("Купить")
			buy_btn.disabled = _coins() < pr


func _buy() -> void:
	var lk := _cur_locked()
	if lk == "":
		return
	var pr := _price(lk)
	if pr < 0 or _coins() < pr:
		return
	if Net.active:
		Settings.wallet -= pr  # в коопе касса общая: внешность — из личного кошелька
	else:
		Game.bank -= pr
	Settings.owned.append(lk)
	Ach.unlock("ACH_MIRROR")
	var all_hats := true
	for h in Doll.HATS:
		if h != "" and Doll.PRICE.get(h, 0) > 0 and not h in Settings.owned:
			all_hats = false
	if all_hats:
		Ach.unlock("ACH_ALL_HATS")
	Game.save_game()
	Settings.save_cfg()
	Sfx.play("coin", 0.0, -4.0)
	main._refresh_hud()
	_refresh()


# чем платим за внешность: в коопе личный кошелёк, в одиночной карьере касса
func _coins() -> int:
	return Settings.wallet if Net.active else Game.bank


func close() -> void:
	edit["nick"] = nick_edit.text.strip_edges()
	# некупленное не надеваем: возвращаем то, что было
	for key in ["race", "hat", "face", "back", "pet", "apron_fab", "pat_color"]:
		if not Doll.owns(str(edit.get(key, ""))):
			edit[key] = saved.get(key, "")
	Settings.look = edit.duplicate()
	Settings.save_cfg()
	doll.set_look(Settings.look)
	panel.queue_free()
	panel = null
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if main.has_method("_send_look"):
		main._send_look()
	if Net.active and main.has_method("net_busy"):
		main.rpc("net_busy", "")
