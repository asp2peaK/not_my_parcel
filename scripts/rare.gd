extends Node
# Редкие события посреди смены (одно за смену, со смены 3, примерно в каждой третьей):
#  inspector — инспектор встаёт у края стойки и 30 с смотрит: бросок -5, удар в лицо -15; без нарушений +25
#  rats      — крысы утаскивают мелкие коробки в нору; подбеги — бросят коробку
#  flood     — лужи на складе: наступил — поскользнулся и уронил коробки
#  mimic     — одна обычная коробка на полке оказывается мимиком
#  vip       — следующий клиент VIP: платит втрое, но ждёт меньше
# v0.29: работает и в коопе. Решает и считает всё хост, гостям шлёт старт/конец, крыс, лужи, мимика и VIP.
# Поскальзывается каждый игрок у себя (лужи у всех в одних местах).

const EVENTS := ["inspector", "rats", "flood", "mimic", "vip"]
const NAMES := {"inspector": "ПРОВЕРКА! Инспектор смотрит: не швыряй коробки и не попадай в лицо",
	"rats": "КРЫСЫ! Тащат коробки в нору. Догони — бросят",
	"flood": "ПОТОП! Лужи на складе: не наступай, поскользнёшься",
	"mimic": "Одна из коробок на полке — МИМИК!",
	"vip": "VIP-клиент! Платит втрое, но ждать не любит"}
const HOLE := Vector3(6.6, 0.0, -1.0)

var main
var event := ""
var fire_at := -1.0  # секунда смены, когда случится
var t := 0.0
var left := 0.0
var icon: TextureRect
var vip_next := false
# инспектор
var insp = null
var insp_bad := 0
# крысы: [sprite, parcel|null, state, target]
var rats := []
var _rat_anim := 0.0
# лужи: [sprite, pos]
var puddles := []
var _slip_cd := 0.0
var scared := true  # крысы убегают от игрока (для съёмки трейлера выключаем)
var _net_t := 0.0


func _guest() -> bool:
	return Net.active and not Net.is_host


func _say(text: String, dur: float) -> void:
	# сообщение всем игрокам
	main._flash(text, dur)
	if Net.active and Net.is_host:
		rpc("net_say", text, dur)


remote func net_say(text: String, dur: float) -> void:
	if get_tree().get_rpc_sender_id() == 1:
		main._flash(text, dur)


func setup(p_main) -> void:
	main = p_main
	var forced := ""
	for a in OS.get_cmdline_args():
		if a.begins_with("--rare="):
			forced = a.substr(7)
	if forced != "":
		event = forced
		fire_at = 3.0
		return
	if Game.mode != "career" or _guest() or Game.day < 3 or Game.is_boss_day() or Game.event != "":
		return
	if randf() < 0.35:
		event = EVENTS[randi() % EVENTS.size()]
		fire_at = rand_range(35.0, 80.0)


func _process(delta: float) -> void:
	if event == "" or main.shift_over or not main.is_open:
		return
	t += delta
	if _guest():
		_update_puddles(delta)
		_net_rats_lerp(delta)
		return
	if fire_at > 0.0 and t >= fire_at:
		fire_at = -1.0
		_start()
	if left > 0.0:
		left -= delta
		if left <= 0.0:
			_end()
	_update_rats(delta)
	_update_puddles(delta)
	if Net.active and not rats.empty():
		_net_t += delta
		if _net_t >= 0.1:
			_net_t = 0.0
			var arr := []
			for r in rats:
				if is_instance_valid(r[0]):
					arr.append([r[0].global_transform.origin, r[0].flip_h])
			rpc_unreliable("net_rats", arr)


func _start() -> void:
	Sfx.play("event", 0.0, -2.0)
	main._flash(tr(NAMES[event]), 4.0)
	_show_icon(event)
	_start_body()
	if Net.active:
		var pp := []
		for pd in puddles:
			pp.append(pd[1])
		rpc("net_start", event, pp)


# 0.32.3: напарник зашёл посреди события — показываем ему то же событие (раньше был рассинхрон)
func catchup(id: int) -> void:
	if event == "" or fire_at > 0.0 or left <= 0.0:
		return
	var pp := []
	for pd in puddles:
		pp.append(pd[1])
	rpc_id(id, "net_start", event, pp)


var hole_spr: Sprite3D


# 0.31: нора в стене, куда бегут крысы (видна только во время крыс)
func _make_hole() -> void:
	if hole_spr and is_instance_valid(hole_spr):
		return
	var img := Image.new()
	img.create(32, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.lock()
	for y in 24:
		for x in 32:
			var dx: float = (x - 15.5) / 15.5
			var dy: float = (24.0 - y) / 22.0
			var r: float = dx * dx + dy * dy
			if r <= 1.0:
				img.set_pixel(x, y, Color(0.03, 0.02, 0.02) if r < 0.75 else Color(0.25, 0.15, 0.1))
	img.unlock()
	var t := ImageTexture.new()
	t.create_from_image(img, 0)
	hole_spr = Sprite3D.new()
	hole_spr.texture = t
	hole_spr.pixel_size = 0.4 / 32.0
	hole_spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	hole_spr.rotation.y = -PI / 2  # смотрит в склад от правой стены
	main.add_child(hole_spr)
	# ставим на ближайшую стену справа от норы (склад может быть расширен)
	var wx := 7.0
	var hit: Dictionary = main.get_world().direct_space_state.intersect_ray(Vector3(HOLE.x - 0.5, 0.15, HOLE.z), Vector3(HOLE.x + 3.0, 0.15, HOLE.z), [], 1)
	if not hit.empty():
		wx = hit.position.x
	hole_spr.global_transform.origin = Vector3(wx - 0.01, 0.15, HOLE.z)


func _start_body() -> void:
	match event:
		"inspector":
			left = 30.0
			_spawn_inspector()
		"rats":
			left = 40.0
			_make_hole()
			for k in 3:
				_spawn_rat(k)
		"flood":
			left = 60.0
			Sfx.play("splash", 0.1, 0.0)
			if not _guest():
				_spawn_puddles()
		"mimic":
			if not _guest():
				_make_mimic()
			left = 4.0
		"vip":
			vip_next = not _guest()
			left = 4.0


# --- гость: хост начал событие
remote func net_start(ev: String, pp: Array) -> void:
	if get_tree().get_rpc_sender_id() != 1:
		return
	if event != "":
		_end_visual()
	event = ev
	fire_at = -1.0
	Sfx.play("event", 0.0, -2.0)
	main._flash(tr(NAMES[event]), 4.0)
	_show_icon(event)
	_start_body()
	if ev == "flood":
		var tex: Texture = load("res://assets/props/puddle.png") if ResourceLoader.exists("res://assets/props/puddle.png") else null
		for sp in pp:
			_puddle_sprite(sp, tex)


remote func net_end(insp_text: String, happy: bool) -> void:
	if get_tree().get_rpc_sender_id() != 1:
		return
	if event == "inspector" and insp and is_instance_valid(insp):
		insp.leave_with(insp_text, happy)
	_end_visual()


func _end_visual() -> void:
	if icon and is_instance_valid(icon):
		icon.queue_free()
	for r in rats:
		if is_instance_valid(r[0]):
			r[0].queue_free()
	rats = []
	for pd in puddles:
		if is_instance_valid(pd[0]):
			pd[0].queue_free()
	puddles = []
	if hole_spr and is_instance_valid(hole_spr):
		hole_spr.queue_free()
	event = ""
	left = 0.0


# --- гость: крысы рисуются там, где их видит хост
remote func net_rats(arr: Array) -> void:
	if get_tree().get_rpc_sender_id() != 1 or event != "rats":
		return
	while rats.size() < arr.size():
		_spawn_rat(rats.size())
		if rats.empty():
			return
	for k in arr.size():
		var r = rats[k]
		r[3] = arr[k][0]
		r[0].flip_h = arr[k][1]
		r[4] = 0.0


func _net_rats_lerp(delta: float) -> void:
	if rats.empty():
		return
	_rat_anim += delta
	for r in rats:
		if not is_instance_valid(r[0]) or r[3] == null:
			continue
		var pos: Vector3 = r[0].global_transform.origin
		if pos.distance_to(r[3]) > 0.01:
			r[0].texture = _rat_tex(int(_rat_anim * 10.0) % 2)
		r[0].global_transform.origin = pos.linear_interpolate(r[3], min(1.0, delta * 12.0))


remote func net_mimic(code: String) -> void:
	if get_tree().get_rpc_sender_id() != 1:
		return
	var p = main._parcel_by_code(code)
	if p:
		p.box_type = "mimic"
		p.calm = 0.0
		Sfx.play_at("bite", p.global_transform.origin, 0.1, 0.0)


remote func net_vip(id: int) -> void:
	if get_tree().get_rpc_sender_id() != 1:
		return
	for c in main.customers:
		if is_instance_valid(c) and c.net_id == id:
			c.set_meta("vip", true)
			_crown(c)


func _end() -> void:
	if _guest():
		return  # гостю конец присылает хост
	if icon and is_instance_valid(icon):
		icon.queue_free()
	var it := ""
	var ih := false
	match event:
		"inspector":
			if insp and is_instance_valid(insp):
				if insp_bad == 0:
					main.money += 25
					_say(tr("Инспектор доволен: нарушений нет. +25 монет"), 2.5)
					it = tr("Образцовый пункт. Так и запишу.")
					ih = true
				else:
					_say(tr("Инспектор ушёл. Нарушений: %d") % insp_bad, 2.5)
					it = tr("Я всё записал!")
				insp.leave_with(it, ih)
			main._refresh_hud()
		"rats":
			for r in rats:
				if is_instance_valid(r[0]):
					_rat_drop(r)
					r[0].queue_free()
			rats = []
			if hole_spr and is_instance_valid(hole_spr):
				hole_spr.queue_free()
		"flood":
			for pd in puddles:
				if is_instance_valid(pd[0]):
					pd[0].queue_free()
			puddles = []
	event = ""
	if Net.active:
		rpc("net_end", it, ih)


func _show_icon(ev: String) -> void:
	var path := "res://assets/ui/ev_%s.png" % ev
	if not ResourceLoader.exists(path):
		return
	icon = TextureRect.new()
	icon.texture = load(path)
	icon.rect_position = Vector2(305, 26)
	main.hud_center.get_parent().add_child(icon)


# ---------------------------------------------------------------- инспектор
func _spawn_inspector() -> void:
	var c = load("res://scripts/customer.gd").new()
	c.setup("inspector", main._char_frames("inspector"), "", tr("Проверка. Работайте, работайте..."), 999.0)
	c.remote = true  # сам не уходит по терпению
	c.door = main.DOOR
	c.translation = main.DOOR
	main.add_child(c)
	c.walk_to(Vector3(6.2, 0, 1.3), "arrive")
	insp = c
	insp_bad = 0


func watching() -> bool:
	return event == "inspector" and insp != null and is_instance_valid(insp) and left > 0.0


func on_throw() -> void:
	if watching() and not _guest():
		insp_bad += 1
		main.money = int(max(0, main.money - 5))
		_say(tr("Инспектор: «Швырять посылки запрещено!» -5"), 2.0)
		main._refresh_hud()


func on_face_hit() -> bool:
	if watching() and not _guest():
		insp_bad += 1
		main.money = int(max(0, main.money - 15))
		_say(tr("Инспектор всё видел! -15 монет"), 2.0)
		return true
	return false


# ---------------------------------------------------------------- крысы
func _rat_tex(k: int) -> Texture:
	var p := "res://assets/props/rat_run%d.png" % k
	if ResourceLoader.exists(p):
		var t: Texture = load(p)
		return t
	return null


func _spawn_rat(k: int) -> void:
	var s := Sprite3D.new()
	s.texture = _rat_tex(0)
	if s.texture == null:
		return
	s.pixel_size = 0.14 / s.texture.get_height()
	s.billboard = SpatialMaterial.BILLBOARD_FIXED_Y
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	main.add_child(s)
	s.global_transform.origin = HOLE + Vector3(0, 0.07, -k * 0.4)
	rats.append([s, null, "hunt", null, k * 1.5])


func _small_parcel(taken: Array):
	var best = null
	var bd := 999.0
	for p in main.parcels:
		if not is_instance_valid(p) or p.held or p.delivered or p.duo or p in taken or p.has_meta("ret"):
			continue
		if p.box_type in ["chest", "heavy", "cow"] or p.mode != RigidBody.MODE_RIGID:
			continue
		var d: float = p.global_transform.origin.distance_to(HOLE)
		if d < bd:
			bd = d
			best = p
	return best


func _update_rats(delta: float) -> void:
	if rats.empty():
		return
	_rat_anim += delta
	var taken := []
	for r in rats:
		if r[1]:
			taken.append(r[1])
	var pls := [main.player.global_transform.origin]
	if Net.active:
		for id in main.avatars:
			var av = main.avatars[id]
			if is_instance_valid(av):
				pls.append(av.global_transform.origin)
	for r in rats:
		var s: Sprite3D = r[0]
		if not is_instance_valid(s):
			continue
		if r[4] > 0.0:
			r[4] -= delta
			continue
		s.texture = _rat_tex(int(_rat_anim * 10.0) % 2)
		var pos: Vector3 = s.global_transform.origin
		var target: Vector3
		if r[2] == "hunt":
			if r[1] == null or not is_instance_valid(r[1]) or r[1].held or r[1].delivered:
				r[1] = _small_parcel(taken)
				if r[1]:
					taken.append(r[1])
			if r[1] == null:
				target = HOLE
			else:
				target = r[1].global_transform.origin
				if Vector2(target.x - pos.x, target.z - pos.z).length() < 0.35 and target.y < 0.8:
					r[2] = "carry"
					r[1].mode = RigidBody.MODE_KINEMATIC
					Sfx.play_at("squeak", pos, 0.2, -4.0)
		elif r[2] == "carry":
			target = HOLE + Vector3(0, 0, rand_range(-0.1, 0.1))
			if not is_instance_valid(r[1]) or r[1].held:
				r[2] = "hunt"
				r[1] = null
			else:
				r[1].global_transform.origin = pos + Vector3(0, r[1].size.y / 2.0, 0)
				if Vector2(HOLE.x - pos.x, HOLE.z - pos.z).length() < 0.4:
					# дотащила до норы: бросает в углу (ищи её там) и бежит за следующей
					_rat_drop(r)
					_say(tr("Крыса утащила коробку в угол у норы!"), 1.8)
					r[2] = "hunt"
		else:  # flee
			target = HOLE
			if Vector2(HOLE.x - pos.x, HOLE.z - pos.z).length() < 0.4:
				r[2] = "hunt"
				r[4] = 4.0
		# игрок рядом: бросает коробку и удирает
		var near := false
		for pl_pos in pls:
			if Vector2(pl_pos.x - pos.x, pl_pos.z - pos.z).length() < 0.9:
				near = true
		if scared and r[2] != "flee" and near:
			if r[2] == "carry":
				_rat_drop(r)
				_say(tr("Поймал! Крыса бросила коробку."), 1.5)
			r[2] = "flee"
			Sfx.play_at("squeak", pos, 0.2, 0.0)
		var dir := Vector3(target.x - pos.x, 0, target.z - pos.z)
		var spd := 2.6 if r[2] == "flee" else 1.7
		if dir.length() > 0.05:
			var step: Vector3 = dir.normalized() * min(dir.length(), spd * delta)
			s.global_transform.origin = Vector3(pos.x + step.x, 0.07, pos.z + step.z)
			# смотрит в сторону бега (кадры нарисованы влево)
			var cam = main.get_viewport().get_camera()
			if cam:
				var right: Vector3 = cam.global_transform.basis.x
				s.flip_h = step.dot(right) > 0.0


func _rat_drop(r) -> void:
	if r[1] and is_instance_valid(r[1]) and not r[1].held and not r[1].delivered:
		r[1].mode = RigidBody.MODE_RIGID
		r[1].sleeping = false
	r[1] = null


# ---------------------------------------------------------------- лужи
func _spawn_puddles() -> void:
	# лужи только на свободном полу: не под раскладушкой, стеллажами, декором и мебелью
	var spots := [Vector3(0, 0.02, -2.0), Vector3(-2.2, 0.02, -2.8), Vector3(2.4, 0.02, -1.6)]
	for z in [-2.2, -3.0, -3.8, -4.6]:
		for x in [-3.6, -1.8, 0.0, 1.8, 3.6]:
			spots.append(Vector3(x, 0.02, z))
	var first := spots.slice(0, 2)
	var rest := spots.slice(3, spots.size() - 1)
	first.shuffle()
	rest.shuffle()
	spots = first + rest
	var tex: Texture = load("res://assets/props/puddle.png") if ResourceLoader.exists("res://assets/props/puddle.png") else null
	var placed := []
	for sp in spots:
		if placed.size() >= 3:
			break
		if not _floor_free(sp, placed):
			continue
		_puddle_sprite(sp, tex)
		placed.append(sp)
	print("puddles at ", placed)


func _puddle_sprite(sp: Vector3, tex: Texture) -> void:
	var s := Sprite3D.new()
	if tex:
		s.texture = tex
		s.pixel_size = 1.3 / tex.get_width()
	s.axis = Vector3.AXIS_Y  # лежит на полу
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	main.add_child(s)
	s.global_transform.origin = sp
	puddles.append([s, sp])


func _floor_free(p: Vector3, placed: Array) -> bool:
	for q in placed:
		if Vector2(p.x - q.x, p.z - q.z).length() < 1.6:
			return false
	var box := BoxShape.new()
	box.extents = Vector3(0.75, 0.6, 0.6)  # лужа 1.3 м + запас, по высоте до ~1.2 м
	var q := PhysicsShapeQueryParameters.new()
	q.set_shape(box)
	q.transform = Transform(Basis(), p + Vector3(0, 0.65, 0))
	q.collision_mask = 1
	q.collide_with_areas = false
	for hit in main.get_world().direct_space_state.intersect_shape(q, 8):
		var c = hit.collider
		if c == main.player or c is RigidBody or c is KinematicBody:
			continue  # игрок, коробки и клиенты двигаются, им можно
		return false
	return true


func _update_puddles(delta: float) -> void:
	if puddles.empty():
		return
	_slip_cd -= delta
	if _slip_cd > 0.0:
		return
	var pl = main.player
	var pp: Vector3 = pl.global_transform.origin
	for pd in puddles:
		if Vector2(pp.x - pd[1].x, pp.z - pd[1].z).length() < 0.55 and pl.velocity.length() > 1.0:
			_slip_cd = 2.5
			Sfx.play("splash", 0.1, -2.0)
			var had: bool = not pl.stack.empty()
			pl.drop_all()
			pl.stun_t = 1.6  # 0.31: падает, как от коробки напарника
			pl.down_dir = "back"
			if main.get("fun"):
				main.fun.send_fx()  # напарники видят, как ты шлёпнулся
			main._flash(tr("Поскользнулся!") + (" " + tr("Коробки на полу.") if had else ""), 1.5)
			return


# ---------------------------------------------------------------- мимик и VIP
func _make_mimic() -> void:
	var cand := []
	for p in main.parcels:
		if is_instance_valid(p) and p.box_type == "normal" and not p.held and not p.delivered and p.global_transform.origin.y > 0.6:
			cand.append(p)
	if cand.empty():
		return
	var p = cand[randi() % cand.size()]
	p.box_type = "mimic"
	p.calm = 0.0
	Sfx.play_at("bite", p.global_transform.origin, 0.1, 0.0)
	if Net.active:
		rpc("net_mimic", p.code)


func on_spawn(c) -> void:
	if not vip_next:
		return
	vip_next = false
	c.set_meta("vip", true)
	c.max_patience *= 0.6
	c.patience = c.max_patience
	_crown(c)


func _crown(c) -> void:
	var path := "res://assets/ui/ev_vip.png"
	if ResourceLoader.exists(path):
		var cr := Sprite3D.new()
		cr.texture = load(path)
		cr.pixel_size = 0.3 / cr.texture.get_height()
		cr.billboard = SpatialMaterial.BILLBOARD_ENABLED
		cr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		cr.translation.y = c.base_y * 2.0 + 0.45
		c.add_child(cr)


func vip_bonus(c, earned: int) -> int:
	if c.has_meta("vip"):
		return earned * 2  # итого втрое
	return 0
