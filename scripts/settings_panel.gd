extends PanelContainer
# Окно настроек (используется в главном меню и в паузе).

signal closed

var font: Font
var _res_list := []
var _gfx_opt: OptionButton
var _aa_opt: OptionButton
var _sharp_opt: OptionButton
var _res_opt: OptionButton


func build(f: Font) -> void:
	theme = load("res://scripts/ui_theme.gd").make()
	font = f.duplicate()
	if font is DynamicFont:
		font.outline_size = 0  # тёмный текст на пергаменте без обводки
	pause_mode = Node.PAUSE_MODE_PROCESS
	# две колонки, чтобы всё влезало в 640x360 при любом размере окна
	rect_position = Vector2(14, 24)
	rect_min_size = Vector2(612, 0)
	var v := VBoxContainer.new()
	add_child(v)
	_title(v, tr("НАСТРОЙКИ"))
	var cols := HBoxContainer.new()
	cols.add_constant_override("separation", 14)
	v.add_child(cols)
	var left := VBoxContainer.new()
	cols.add_child(left)
	var right := VBoxContainer.new()
	cols.add_child(right)
	var grid := GridContainer.new()
	grid.columns = 2
	left.add_child(grid)
	_slider(grid, tr("Музыка"), Settings.music, "_on_music")
	_slider(grid, tr("Звуки"), Settings.sfx, "_on_sfx")
	_slider(grid, tr("Мышь"), (Settings.sens - 0.3) / 1.7, "_on_sens")
	var fs := CheckBox.new()
	fs.text = tr("Полный экран")
	fs.pressed = Settings.fullscreen
	fs.add_font_override("font", font)
	fs.connect("toggled", self, "_on_fs")
	left.add_child(fs)
	var vs := CheckBox.new()
	vs.text = tr("V-Sync")
	vs.pressed = Settings.vsync
	vs.add_font_override("font", font)
	vs.connect("toggled", self, "_on_vsync")
	left.add_child(vs)
	var hz := Settings.monitor_hz()
	var caps := [0, 30, 60, 120, 144, -1]
	var cap_names := [tr("Монитор (%d Гц)") % hz, "30", "60", "120", "144", tr("Без ограничения")]
	_opt_row(left, tr("Кадры/с  "), cap_names, max(0, caps.find(Settings.fps_cap)), "_on_fps")
	var row := HBoxContainer.new()
	right.add_child(row)
	var l := Label.new()
	l.text = tr("Разрешение  ")
	l.add_font_override("font", font)
	row.add_child(l)
	var ob := OptionButton.new()
	ob.add_font_override("font", font)
	_res_list = Settings.resolutions()
	ob.add_item(tr("Авто"))
	for r in _res_list:
		ob.add_item("%d x %d" % [r.x, r.y])
	ob.selected = _res_list.find(Settings.res) + 1
	ob.connect("item_selected", self, "_on_res")
	_res_opt = ob
	ob.hint_tooltip = tr("В окне — размер окна. На весь экран — чёткость картинки: меньше — быстрее, но размытее.")
	row.add_child(ob)
	# соотношение сторон: на весь экран (4:3, 16:10, 21:9 — интерфейс по центру) или 16:9 с полосами
	var ar := _opt_row(left, tr("Экран  "), [tr("Весь экран"), tr("16:9 с полосами")], 0 if Settings.aspect == "auto" else 1, "_on_aspect")
	ar.hint_tooltip = tr("«Весь экран»: картинка заполняет монитор при любом соотношении сторон, интерфейс остаётся по центру.")
	# пресет графики
	_gfx_opt = _opt_row(right, tr("Графика  "), [tr("Низкая"), tr("Средняя"), tr("Высокая"), tr("Своя")],
		["low", "medium", "high"].find(Settings.gfx) if Settings.gfx in ["low", "medium", "high"] else 3, "_on_gfx")
	_gfx_opt.hint_tooltip = tr("Низкая: пиксельная картинка 640x360, без сглаживания, зеркало попроще. Для слабых видеокарт.")
	_aa_opt = _opt_row(left, tr("Сглаживание  "), [tr("Выкл"), "2x", "4x"], Settings.msaa, "_on_msaa")
	_aa_opt.hint_tooltip = tr("Сглаживает «лесенку» на краях стен, полок и коробок. Спрайты персонажей не трогает. Нагружает видеокарту.")
	var row2 := HBoxContainer.new()
	right.add_child(row2)
	var l2 := Label.new()
	l2.text = tr("Картинка  ")
	l2.add_font_override("font", font)
	row2.add_child(l2)
	var q := OptionButton.new()
	q.add_font_override("font", font)
	q.add_item(tr("Чёткая (как окно)"))
	q.add_item(tr("Пиксельная 640x360"))
	q.selected = 0 if Settings.sharp else 1
	q.connect("item_selected", self, "_on_sharp")
	row2.add_child(q)
	_sharp_opt = q
	var row3 := HBoxContainer.new()
	right.add_child(row3)
	var l3 := Label.new()
	l3.text = tr("Язык / Language  ")
	l3.add_font_override("font", font)
	row3.add_child(l3)
	var lg := OptionButton.new()
	lg.add_font_override("font", font)
	for nm in Settings.LANG_NAMES:
		lg.add_item(nm)
	lg.selected = max(0, Settings.LANGS.find(Settings.lang))
	lg.connect("item_selected", self, "_on_lang")
	row3.add_child(lg)
	var row4 := HBoxContainer.new()
	right.add_child(row4)
	var l4 := Label.new()
	l4.text = tr("Twitch-канал  ")
	l4.add_font_override("font", font)
	row4.add_child(l4)
	var tw := LineEdit.new()
	tw.text = Settings.twitch
	tw.placeholder_text = tr("ник канала")
	tw.secret = Settings.streamer
	tw.rect_min_size = Vector2(150, 0)
	tw.add_font_override("font", font)
	tw.connect("text_entered", self, "_on_twitch")
	tw.connect("focus_exited", self, "_on_twitch_focus", [tw])
	row4.add_child(tw)
	# статус подключения и как это работает
	var ts := Label.new()
	var small: DynamicFont = font.duplicate()
	small.size = 12
	small.use_filter = true
	ts.add_font_override("font", small)
	ts.autowrap = true
	ts.rect_min_size = Vector2(290, 0)
	ts.modulate = Color(1, 1, 1, 0.85)
	right.add_child(ts)
	_tw_status = ts
	_on_tw_status(Twitch.status)
	Twitch.connect("status_changed", self, "_on_tw_status")
	var kb := Button.new()
	kb.text = tr("Управление (клавиши)")
	kb.add_font_override("font", font)
	kb.connect("pressed", self, "_open_keys")
	var row5 := HBoxContainer.new()
	row5.alignment = BoxContainer.ALIGN_CENTER
	v.add_child(row5)
	row5.add_child(kb)
	var lb := Button.new()
	lb.text = tr("Папка с логами")
	lb.add_font_override("font", font)
	lb.connect("pressed", Settings, "open_logs")
	row5.add_child(lb)
	var sm := CheckBox.new()
	sm.text = tr("Режим стримера")
	sm.hint_tooltip = tr("Режим стримера (скрыть ники и IP)")
	sm.pressed = Settings.streamer
	sm.add_font_override("font", font)
	sm.connect("toggled", self, "_on_streamer")
	left.add_child(sm)
	var close := Button.new()
	close.text = tr("Готово")
	close.add_font_override("font", font)
	close.connect("pressed", self, "_close")
	row5.add_child(close)


func _on_streamer(on: bool) -> void:
	Settings.streamer = on
	Settings.save_cfg()


var _tw_status: Label


func _on_tw_status(st: String) -> void:
	if _tw_status == null or not is_instance_valid(_tw_status):
		return
	var hint := tr("Во время смены чат голосует за события: зрители пишут 1, 2 или 3.")
	_tw_status.text = (st + "\n" + hint) if st != "" else tr("Впиши ник своего канала и нажми Enter.") + " " + hint


func _exit_tree() -> void:
	if Twitch.is_connected("status_changed", self, "_on_tw_status"):
		Twitch.disconnect("status_changed", self, "_on_tw_status")


func _on_twitch(t: String) -> void:
	t = t.strip_edges()
	if t == Settings.twitch:
		return
	Settings.twitch = t
	Settings.save_cfg()
	Twitch.start(t)


func _on_twitch_focus(e: LineEdit) -> void:
	_on_twitch(e.text)


func _title(v: Control, t: String) -> void:
	var l := Label.new()
	l.text = t
	l.align = Label.ALIGN_CENTER
	l.add_font_override("font", font)
	load("res://scripts/ui_theme.gd").banner(l)
	v.add_child(l)


func _slider(row: Control, text: String, value: float, cb: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_font_override("font", font)
	row.add_child(l)
	var s := HSlider.new()
	s.min_value = 0
	s.max_value = 1
	s.step = 0.05
	s.value = value
	s.rect_min_size = Vector2(90, 16)
	s.connect("value_changed", self, cb)
	row.add_child(s)


func _on_music(v: float) -> void:
	Settings.music = v
	Settings.apply()


func _on_sfx(v: float) -> void:
	Settings.sfx = v
	Settings.apply()
	Sfx.play("coin", 0.0, -6.0)


func _on_sens(v: float) -> void:
	Settings.sens = 0.3 + v * 1.7


func _on_fs(on: bool) -> void:
	Settings.fullscreen = on
	if on:
		# 0.32.3: на весь экран — сразу родное разрешение и чёткая картинка. Раньше сюда переносился
		# размер окна (например 960x540) и растягивался на монитор — выглядело пиксельно и мыльно
		var was_sharp: bool = Settings.sharp
		Settings.res = Vector2.ZERO
		Settings.sharp = true
		if _res_opt:
			_res_opt.selected = 0
		if _sharp_opt:
			_sharp_opt.selected = 0
		if not was_sharp:
			_custom_gfx()
	Settings.apply()


func _on_vsync(on: bool) -> void:
	Settings.vsync = on
	Settings.apply()


func _on_res(i: int) -> void:
	Settings.res = Vector2.ZERO if i == 0 else _res_list[i - 1]
	if Settings.fullscreen and not Settings.sharp and i > 0:
		Settings.sharp = true  # в пиксельной картинке разрешение ни на что не влияет
		if _sharp_opt:
			_sharp_opt.selected = 0
		_custom_gfx()
	Settings.apply()


func _on_sharp(i: int) -> void:
	Settings.sharp = i == 0
	_custom_gfx()
	Settings.apply()


func _on_aspect(i: int) -> void:
	Settings.aspect = "auto" if i == 0 else "16:9"
	Settings.apply()


func _on_fps(i: int) -> void:
	Settings.fps_cap = [0, 30, 60, 120, 144, -1][i]
	Settings.apply()


func _on_gfx(i: int) -> void:
	if i == 3:
		Settings.gfx = "custom"
		return
	Settings.apply_preset(["low", "medium", "high"][i])
	if _sharp_opt:
		_sharp_opt.selected = 0 if Settings.sharp else 1
	if _aa_opt:
		_aa_opt.selected = Settings.msaa
	Settings.apply()
	Settings.emit_signal("gfx_changed")


func _on_msaa(i: int) -> void:
	Settings.msaa = i
	_custom_gfx()
	Settings.apply()


# ручная правка после пресета — уже «Своя»
func _custom_gfx() -> void:
	Settings.gfx = "custom"
	if _gfx_opt:
		_gfx_opt.selected = 3


func _opt_row(parent: Control, text: String, items: Array, sel: int, cb: String) -> OptionButton:
	var r := HBoxContainer.new()
	parent.add_child(r)
	var l := Label.new()
	l.text = text
	l.add_font_override("font", font)
	r.add_child(l)
	var o := OptionButton.new()
	o.add_font_override("font", font)
	for it in items:
		o.add_item(it)
	o.selected = sel
	o.connect("item_selected", self, cb)
	r.add_child(o)
	return o


func _on_lang(i: int) -> void:
	Settings.lang = Settings.LANGS[i]
	Settings.apply()
	Settings.save_cfg()
	# перезапускаем сцену, чтобы все надписи и коробки сменили язык, и снова открываем настройки
	var sc = get_tree().current_scene
	if sc.name == "Menu":
		Settings.reopen_settings = true
		get_tree().reload_current_scene()
	elif sc.has_method("relang") and sc.relang():
		Settings.reopen_settings = true
	else:
		# посреди смены сцену не перезапускаем: обновляем составные надписи на месте
		_on_tw_status(Twitch.status)
		if sc.has_method("_refresh_hud"):
			sc._refresh_hud()


# ---- переназначение клавиш
var keys_panel: PanelContainer
var _wait_action := ""
var _key_buttons := {}


func _open_keys() -> void:
	if keys_panel:
		keys_panel.queue_free()
	keys_panel = PanelContainer.new()
	keys_panel.pause_mode = Node.PAUSE_MODE_PROCESS
	keys_panel.theme = load("res://scripts/ui_theme.gd").make()  # тот же пергамент, что и у настроек
	keys_panel.rect_position = Vector2(30, 20)
	keys_panel.rect_min_size = Vector2(580, 0)
	get_parent().add_child(keys_panel)
	var v := VBoxContainer.new()
	keys_panel.add_child(v)
	_title(v, tr("УПРАВЛЕНИЕ"))
	_key_buttons = {}
	var grid := GridContainer.new()  # две колонки: окно влезает в экран
	grid.columns = 4
	v.add_child(grid)
	for a in Settings.DEFAULT_KEYS:
		var row := grid
		var l := Label.new()
		l.text = tr(Settings.KEY_NAMES[a])
		l.rect_min_size = Vector2(150, 0)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.autowrap = true
		l.add_font_override("font", font)
		row.add_child(l)
		var b := Button.new()
		b.rect_min_size = Vector2(110, 0)
		b.add_font_override("font", font)
		b.text = Settings.bind_name(int(Settings.keys[a]))
		b.connect("pressed", self, "_wait_key", [a])
		row.add_child(b)
		_key_buttons[a] = b
	var info := Label.new()
	info.text = tr("Можно назначать клавиши и кнопки мыши. Геймпад: левый стик — ходить, правый — смотреть, RT — взять/бросить, LT/B — поставить, A — нажать, Start — пауза.")
	info.autowrap = true
	info.rect_min_size = Vector2(560, 0)
	info.add_font_override("font", font)
	info.modulate = Color(1, 1, 1, 0.75)
	v.add_child(info)
	var row2 := HBoxContainer.new()
	row2.alignment = BoxContainer.ALIGN_CENTER
	v.add_child(row2)
	var rs := Button.new()
	rs.text = tr("Сбросить")
	rs.add_font_override("font", font)
	rs.connect("pressed", self, "_reset_keys")
	row2.add_child(rs)
	var ok := Button.new()
	ok.text = tr("Готово")
	ok.add_font_override("font", font)
	ok.connect("pressed", self, "_close_keys")
	row2.add_child(ok)


func _wait_key(a: String) -> void:
	_wait_action = a
	_key_buttons[a].text = tr("нажми клавишу...")


func _input(event: InputEvent) -> void:
	if _wait_action == "" and event.is_action_pressed("ui_cancel"):
		# Esc: сначала окно клавиш, потом сами настройки
		if keys_panel and is_instance_valid(keys_panel):
			_close_keys()
		else:
			_close()
		get_tree().set_input_as_handled()
		return
	if _wait_action == "" or not event.pressed:
		return
	var code := 0
	if event is InputEventKey:
		if event.physical_scancode != KEY_ESCAPE:
			code = event.physical_scancode
	elif event is InputEventMouseButton:
		if event.button_index in [BUTTON_WHEEL_UP, BUTTON_WHEEL_DOWN]:
			return
		code = -event.button_index
	else:
		return
	if code != 0:
		# эта кнопка уже занята другим действием — меняем их местами
		var old: int = int(Settings.keys[_wait_action])
		for a in Settings.keys:
			if a != _wait_action and int(Settings.keys[a]) == code:
				Settings.keys[a] = old
				if _key_buttons.has(a):
					_key_buttons[a].text = Settings.bind_name(old)
		Settings.keys[_wait_action] = code
		Settings.apply_keys()
		Settings.save_cfg()
	_key_buttons[_wait_action].text = Settings.bind_name(int(Settings.keys[_wait_action]))
	_wait_action = ""
	get_tree().set_input_as_handled()


func _reset_keys() -> void:
	Settings.keys = Settings.DEFAULT_KEYS.duplicate()
	Settings.apply_keys()
	Settings.save_cfg()
	for a in _key_buttons:
		_key_buttons[a].text = Settings.bind_name(int(Settings.keys[a]))


func _close_keys() -> void:
	keys_panel.queue_free()
	keys_panel = null


func _close() -> void:
	Settings.save_cfg()
	visible = false
	emit_signal("closed")
