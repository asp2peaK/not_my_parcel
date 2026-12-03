extends CanvasLayer
# Меню отладки для разработчиков (F3 или F10): деньги, жетоны, дни, все улучшения.
# Работает только в debug-сборке или при запуске с ключом --admin, в коопе только у хоста.
# Кто им воспользовался, у того в этом сейве выключаются достижения и рекорды (как при правке сейва).

var main
var panel: PanelContainer
var day_lbl: Label
var day_to := 1


static func allowed() -> bool:
	return OS.is_debug_build() or "--admin" in OS.get_cmdline_args()


func setup(m) -> void:
	main = m
	layer = 60
	pause_mode = Node.PAUSE_MODE_PROCESS


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.scancode in [KEY_F3, KEY_F10]:
		toggle()
		get_tree().set_input_as_handled()


func toggle() -> void:
	if panel and is_instance_valid(panel):
		_close()
		return
	if main.net_client():
		main._flash(tr("Меню отладки есть только у хоста."), 1.5)
		return
	_build()
	if not Net.active:
		get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _close() -> void:
	if panel and is_instance_valid(panel):
		panel.queue_free()
	panel = null
	if not Net.active and not main.pause_panel.visible:
		get_tree().paused = false
	if not main.shift_over and not main.pause_panel.visible:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _build() -> void:
	var root := Control.new()
	root.rect_size = Vector2(640, 360)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	Settings.fit_ui(root)
	panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.07, 0.1, 0.94)
	sb.border_color = Color(1, 0.8, 0.3)
	sb.set_border_width_all(2)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	panel.add_stylebox_override("panel", sb)
	panel.rect_position = Vector2(150, 30)
	panel.rect_min_size = Vector2(340, 0)
	root.add_child(panel)
	panel.connect("tree_exited", root, "queue_free")
	var v := VBoxContainer.new()
	panel.add_child(v)
	var t := Label.new()
	t.text = tr("МЕНЮ ОТЛАДКИ (F3)")
	t.align = Label.ALIGN_CENTER
	t.add_font_override("font", main.font_big)
	t.add_color_override("font_color", Color(1, 0.85, 0.35))
	v.add_child(t)
	var note := Label.new()
	note.text = tr("В этом сейве выключатся достижения.")
	note.align = Label.ALIGN_CENTER
	note.add_font_override("font", main.font_small)
	note.add_color_override("font_color", Color(0.8, 0.75, 0.7))
	v.add_child(note)
	var g := GridContainer.new()
	g.columns = 2
	v.add_child(g)
	_btn(g, tr("+500 в кассу"), "_money", [500])
	_btn(g, tr("+5000 в кассу"), "_money", [5000])
	_btn(g, tr("+5 жетонов"), "_tokens")
	_btn(g, tr("+500 в кошелёк"), "_wallet")
	_btn(g, tr("Все улучшения"), "_all_up")
	_btn(g, tr("Весь декор"), "_all_decor")
	_btn(g, tr("Репутация 100"), "_rep")
	_btn(g, tr("Позвать клиента"), "_customer")
	_btn(g, tr("Закончить смену"), "_end_shift")
	_btn(g, tr("Следующий день"), "_next_day")
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGN_CENTER
	v.add_child(h)
	day_to = Game.day
	_btn(h, "<", "_day_step", [-1])
	day_lbl = Label.new()
	day_lbl.add_font_override("font", main.font_big)
	day_lbl.rect_min_size = Vector2(90, 0)
	day_lbl.align = Label.ALIGN_CENTER
	h.add_child(day_lbl)
	_btn(h, ">", "_day_step", [1])
	_btn(h, tr("Перейти"), "_go_day")
	_day_step(0)
	_btn(v, tr("Закрыть"), "_close")


func _btn(parent: Control, text: String, method: String, args := []) -> Button:
	var b := Button.new()
	b.text = text
	b.add_font_override("font", main.font_small)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.connect("pressed", self, method, args)
	parent.add_child(b)
	return b


# всё, что меняет прогресс, помечает сейв: достижения и рекорды в нём больше не засчитываются
func _mark() -> void:
	if not Game.tampered:
		Game.tampered = true
		print("[admin] save marked: achievements off")


func _done(text: String) -> void:
	_mark()
	Game.save_game()
	main._refresh_hud()
	main._flash(text, 1.5)


func _money(n: int) -> void:
	Game.bank += n
	_done(tr("В кассе: %d монет") % Game.bank)


func _tokens() -> void:
	Game.tokens += 5
	_done(tr("Жетоны: %d") % Game.tokens)


func _wallet() -> void:
	Settings.wallet += 500
	Settings.save_cfg()
	_done(tr("Личный кошелёк: %d") % Settings.wallet)


func _all_up() -> void:
	for id in Game.UPGRADES:
		Game.upgrades[id] = int(Game.UPGRADES[id][2])
	_done(tr("Все улучшения куплены. Перезайди в пункт, чтобы всё появилось."))


func _all_decor() -> void:
	for id in main.Career.DECOR:
		Game.decor[id] = true
	_done(tr("Весь декор куплен."))


func _rep() -> void:
	Game.rep = 100
	_done(tr("Репутация: 100"))


func _customer() -> void:
	if main.is_open and not main.shift_over:
		main._spawn_customer()
		main._flash(tr("Клиент позван."), 1.0)
	else:
		main._flash(tr("Пункт закрыт: клиенты не придут."), 1.5)


func _end_shift() -> void:
	if main.shift_over or not main.is_open:
		main._flash(tr("Смена уже не идёт."), 1.5)
		return
	_mark()
	_close()
	main._end_shift()


func _next_day() -> void:
	_set_day(Game.day + 1)


func _day_step(d: int) -> void:
	day_to = int(clamp(day_to + d, 1, Game.CAREER_DAYS))
	day_lbl.text = tr("День %d") % day_to


func _go_day() -> void:
	_set_day(day_to)


func _set_day(d: int) -> void:
	if Net.active or Game.mode != "career":
		main._flash(tr("Менять день можно только в одиночной карьере."), 1.8)
		return
	_mark()
	Game.bank += main.money
	main.money = 0
	Game.day = int(clamp(d, 1, Game.CAREER_DAYS))
	Game.roll_event()
	Game.phase = "closed"
	Game.save_game()
	get_tree().paused = false
	get_tree().reload_current_scene()
