extends CanvasLayer
# v0.29: титры после победы над Тёмным Почтмейстером.
# Строки плывут снизу вверх под спокойную музыку, по низу экрана проходят наши клиенты.
# «Пропустить» (или Esc / пробел) — сразу к концу; в конце «Продолжить» (бесконечный режим) или «В меню».

signal finished(to_menu)

const SCROLL_SEC := 48.0
const WALKERS := ["goblin", "skeleton", "orc", "witch", "ghost", "granny", "imp", "boss"]

var main
var root: Control
var col: VBoxContainer
var skip_btn: Button
var end_box: VBoxContainer
var _tw: SceneTreeTween
var _walk := []  # [TextureRect, frames, speed]
var _t := 0.0
var _done := false


func lines() -> Array:
	# [текст, вид]: h — заголовок, n — имя, s — подпись, gap — пустая строка
	return [
		["NOT MY PARCEL!", "title"],
		[tr("Пункт выдачи закрыт. До завтра."), "s"],
		["", "gap"],
		[tr("Игра"), "h"], ["2peaK", "n"],
		["", "gap"],
		[tr("Студия"), "h"], ["2peaK's Studio", "n"],
		["", "gap"],
		[tr("Идея, геймдизайн, арт-направление"), "h"], ["2peaK", "n"],
		["", "gap"],
		[tr("Тестировщик"), "h"], [tr("Мага"), "n"],
		["", "gap"],
		[tr("Особая благодарность"), "h"],
		[tr("Софе, моей жене, за веру в меня"), "n"],
		[tr("Зефиру, моему коту, за моральную поддержку и шерсть на клавиатуре"), "n"],
		["", "gap"],
		[tr("Сделано на"), "h"], ["Godot Engine", "n"],
		["", "gap"],
		[tr("Шрифты"), "h"], ["DejaVu Sans, Caveat (SIL Open Font License)", "n"],
		["", "gap"],
		[tr("Отдельное спасибо"), "h"], [tr("всем, кто ждал свою посылку"), "n"],
		["", "gap"], ["", "gap"],
		[tr("Ни одна посылка не пострадала. Почти."), "s"],
		["", "gap"], ["", "gap"],
		[tr("Спасибо за игру!"), "title"],
	]


func setup(p_main) -> void:
	main = p_main
	layer = 20
	pause_mode = Node.PAUSE_MODE_PROCESS
	root = Control.new()
	root.theme = load("res://scripts/ui_theme.gd").make()
	add_child(root)
	Settings.fit_ui(root)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.02, 0.04, 1.0)
	bg.rect_position = Vector2(-2000, -2000)
	bg.rect_size = Vector2(4640, 4360)  # и поля при любом соотношении сторон
	bg.modulate.a = 0.0
	root.add_child(bg)
	var ft := create_tween()
	ft.tween_property(bg, "modulate:a", 1.0, 1.2)
	# колонка строк
	var clip := Control.new()
	clip.rect_size = Vector2(640, 360)
	clip.rect_clip_content = true
	root.add_child(clip)
	col = VBoxContainer.new()
	col.rect_min_size = Vector2(520, 0)
	col.rect_position = Vector2(60, 370)
	col.alignment = BoxContainer.ALIGN_CENTER
	col.add_constant_override("separation", 3)
	clip.add_child(col)
	for ln in lines():
		var l := Label.new()
		l.text = ln[0]
		l.align = Label.ALIGN_CENTER
		l.autowrap = true
		l.rect_min_size = Vector2(520, 0)
		var f: DynamicFont = main.font_big.duplicate()
		match ln[1]:
			"title":
				f.size = 26
				l.add_color_override("font_color", Color(1.0, 0.78, 0.3))
			"h":
				f.size = 10
				l.add_color_override("font_color", Color(0.75, 0.65, 0.9))
			"n":
				f.size = 15
				l.add_color_override("font_color", Color(1, 1, 1))
			"s":
				f.size = 12
				l.add_color_override("font_color", Color(0.85, 0.85, 0.8))
			"gap":
				f.size = 10
		l.add_font_override("font", f)
		col.add_child(l)
	# идущие клиенты
	var k := 0
	for kind in WALKERS:
		var fr: Dictionary = main._char_frames(kind)
		if not fr.has("walk") and not fr.has("idle"):
			continue
		var tr_ := TextureRect.new()
		tr_.texture = fr.get("walk", fr.get("idle"))
		tr_.expand = true
		tr_.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		var h := 54.0 if kind != "boss" else 70.0
		var tex_sz: Vector2 = tr_.texture.get_size()
		tr_.rect_size = Vector2(h * tex_sz.x / tex_sz.y, h)
		tr_.rect_position = Vector2(-80 - k * 110, 356 - h)
		tr_.modulate = Color(0.55, 0.5, 0.6)
		clip.add_child(tr_)
		_walk.append([tr_, fr, 640.0 / (SCROLL_SEC * 0.9) * 1.1])
		k += 1
	skip_btn = Button.new()
	skip_btn.text = tr("Пропустить")
	skip_btn.add_font_override("font", main.font_small)
	skip_btn.rect_position = Vector2(560, 334)
	skip_btn.connect("pressed", self, "_finish_scroll")
	root.add_child(skip_btn)
	Sfx.play_music("music_menu")
	yield(get_tree(), "idle_frame")
	var travel: float = col.rect_size.y + 380.0
	_tw = create_tween()
	_tw.tween_property(col, "rect_position:y", 370.0 - travel, SCROLL_SEC)
	_tw.tween_callback(self, "_finish_scroll")


func _process(delta: float) -> void:
	_t += delta
	for w in _walk:
		var r: TextureRect = w[0]
		r.rect_position.x += w[2] * delta
		var fr: Dictionary = w[1]
		if fr.has("walk") and fr.has("walk2"):
			r.texture = fr["walk2"] if int(_t / 0.25) % 2 == 1 else fr["walk"]


func _input(event: InputEvent) -> void:
	if _done or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.scancode in [KEY_ESCAPE, KEY_SPACE]:
		get_tree().set_input_as_handled()
		_finish_scroll()


func _finish_scroll() -> void:
	if _done:
		return
	_done = true
	if _tw and _tw.is_valid():
		_tw.kill()
	col.visible = false
	skip_btn.visible = false
	for w in _walk:
		w[0].visible = false
	end_box = VBoxContainer.new()
	end_box.rect_position = Vector2(170, 90)
	end_box.rect_min_size = Vector2(300, 0)
	end_box.alignment = BoxContainer.ALIGN_CENTER
	end_box.add_constant_override("separation", 10)
	root.add_child(end_box)
	if ResourceLoader.exists("res://assets/ui/logo.png"):
		var lg := TextureRect.new()
		lg.texture = load("res://assets/ui/logo.png")
		lg.expand = true
		lg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lg.rect_min_size = Vector2(300, 110)
		end_box.add_child(lg)
	var thanks := Label.new()
	thanks.text = tr("Спасибо за игру!")
	thanks.align = Label.ALIGN_CENTER
	thanks.add_font_override("font", main.font_big)
	end_box.add_child(thanks)
	var b1 := Button.new()
	b1.text = tr("Продолжить (бесконечный режим)")
	b1.add_font_override("font", main.font_big)
	b1.connect("pressed", self, "_close", [false])
	end_box.add_child(b1)
	var b2 := Button.new()
	b2.text = tr("В меню")
	b2.add_font_override("font", main.font_big)
	b2.connect("pressed", self, "_close", [true])
	end_box.add_child(b2)
	b1.grab_focus()


func _close(to_menu: bool) -> void:
	emit_signal("finished", to_menu)
	queue_free()
