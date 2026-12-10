extends Node
# Новые улучшения v0.14, которым нужен предмет в мире: кофемашина, камера, лежанка для кота.

var main
var coffee_used := false
var cam_on := false
var _t := 0.0
# камера не светит всё время: 6 с сканирует (воры и мимики мигают красным), потом 20 с перезаряжается
const CAM_SCAN := 6.0
const CAM_CD := 20.0
var cam_cycle := 0.0
var cam_led: MeshInstance
var _scan_was := false
var cam_scams := 0  # сколько мошенников камера ещё раскроет за эту смену (уровень улучшения: 1/2/3)


func setup(p_main) -> void:
	main = p_main
	if Game.lvl("coffee") > 0:
		var cm: Sprite3D = _icon_prop("up_coffee", Vector3(5.35, 0.98, -0.15), 0.42)  # не на откидной доске (x > 5.7): она поднимается
		if cm:
			main._clickable(cm, Vector3(0.16, 0.2, 0.16), tr("[ЛКМ/E] Кофемашина: чашка кофе (15 с бега, раз за смену)"), "_drink_coffee")
	cam_scams = Game.lvl("camera")
	if Game.lvl("camera") > 0:
		cam_on = true
		# висит в углу зала над окнами, смотрит на клиентов: видно сразу из-за стойки
		var cs: Sprite3D = _icon_prop("up_camera", Vector3(-6.5, 2.35, 0.8), 0.6)
		if cs:
			cs.billboard = SpatialMaterial.BILLBOARD_DISABLED
			cs.rotation.y = PI * 0.75
			cs.double_sided = true
		cam_led = MeshInstance.new()
		var sm := SphereMesh.new()
		sm.radius = 0.045
		sm.height = 0.09
		sm.radial_segments = 8
		sm.rings = 4
		cam_led.mesh = sm
		var lm := SpatialMaterial.new()
		lm.flags_unshaded = true
		lm.albedo_color = Color(0.2, 1.0, 0.3)
		cam_led.material_override = lm
		cam_led.translation = Vector3(-6.3, 2.95, 1.0)
		main.add_child(cam_led)
	if Game.lvl("catbed") > 0 and main.cat and main.cat.spr:
		# кот сидит В лежанке: вся лежанка за котом, передний бортик отдельным спрайтом перед ним
		var bed: Sprite3D = _icon_prop("up_catbed", Vector3(4.8, 0.98, -0.05), 0.34)
		if bed:
			var rim := Sprite3D.new()
			rim.texture = bed.texture
			rim.pixel_size = bed.pixel_size
			rim.billboard = bed.billboard
			rim.alpha_cut = bed.alpha_cut
			var th: float = bed.texture.get_height()
			var cut := floor(th * 0.52)
			rim.region_enabled = true
			rim.region_rect = Rect2(0, cut, bed.texture.get_width(), th - cut)
			rim.translation = Vector3(4.8, 0.98 + (th - cut) * bed.pixel_size / 2.0, -0.15)
			main.add_child(rim)
			main.cat.base_pos.y += 0.07
			main.cat.spr.translation.y += 0.07


func _icon_prop(name: String, pos: Vector3, h: float) -> Sprite3D:
	if not ResourceLoader.exists("res://assets/ui/%s.png" % name):
		return null
	var s := Sprite3D.new()
	var t: Texture = load("res://assets/ui/%s.png" % name)
	t.flags = 0
	s.texture = t
	s.pixel_size = h / t.get_height()
	s.billboard = SpatialMaterial.BILLBOARD_FIXED_Y
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.translation = pos + Vector3(0, h / 2.0, 0)
	main.add_child(s)
	return s


func drink() -> void:
	if coffee_used:
		main._flash(tr("Кофе на сегодня всё. Завтра ещё."), 1.5)
		return
	coffee_used = true
	main.player.coffee_t = 15.0
	Sfx.play("coffee", 0.05, -2.0)
	main._flash(tr("Кофе! 15 секунд бегаешь быстрее."), 2.0)


func scanning() -> bool:
	return cam_on and cam_cycle < CAM_SCAN


func _process(delta: float) -> void:
	if not cam_on:
		return
	_t += delta
	if main.is_open and not get_tree().paused:
		cam_cycle = fmod(cam_cycle + delta, CAM_SCAN + CAM_CD)
	var scan := scanning()
	if cam_led:
		cam_led.material_override.albedo_color = (Color(1, 0.15, 0.1) if fmod(_t, 0.4) < 0.2 else Color(0.35, 0.05, 0.05)) if scan else Color(0.2, 1.0, 0.3)
	if scan != _scan_was:
		_scan_was = scan
		if not scan:
			# перезарядка: вернуть обычный цвет
			for c in main.customers:
				if is_instance_valid(c) and (c.kind == "thief" or c.has_meta("cam_scam")) and c.sprite:
					c.sprite.modulate = Color(1, 1, 1)
			for p in main.parcels:
				if is_instance_valid(p) and p.box_type == "mimic" and not p.delivered and p._mat:
					p._mat.albedo_color = Color(1, 1, 1)
	if not scan or Game.card == "nohints":
		return
	var k := 0.5 + 0.5 * sin(_t * 6.0)
	var red := Color(1, 1, 1).linear_interpolate(Color(1, 0.35, 0.35), k)
	# мошенник у окна: камера раскрывает его, пока хватает заряда на смену
	for c in main.waiting():
		if is_instance_valid(c) and c.scammer and not c.has_meta("cam_scam") and cam_scams > 0:
			c.set_meta("cam_scam", true)
			cam_scams -= 1
			main._flash(tr("КАМЕРА: у окна мошенник! Жми «ВОН!»") + "  " + (tr("(камера раскроет ещё %d)") % cam_scams if cam_scams > 0 else tr("(на эту смену всё)")), 3.0)
	for c in main.customers:
		if is_instance_valid(c) and (c.kind == "thief" or (c.has_meta("cam_scam") and c.scammer)) and c.sprite:
			c.sprite.modulate = red
	for p in main.parcels:
		if is_instance_valid(p) and p.box_type == "mimic" and not p.delivered and p._mat:
			p._mat.albedo_color = red
