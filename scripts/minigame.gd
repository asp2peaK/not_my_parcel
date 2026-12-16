extends Node
# 0.32: мини-игра «Почтовая корзина». На дальней стене корзина с мишенью, под ней ящик со свёртками.
# E/ЛКМ по ящику — взять свёрток, зажать ЛКМ — копить силу, отпустить — бросок (как с коробкой).
# Попал — монетка, три подряд — бонус, иногда в ящике золотой конверт (+5). Денег не больше CAP за смену.

const CAP := 15
const BASKET_H := 0.9

var main
var basket: Sprite3D
var crate: Sprite3D
var plate: Sprite3D
var dots := []
var mouth := Vector3.ZERO  # центр горловины корзины
var normal := Vector3.BACK  # от стены в комнату
var has_letter := false
var gold := false
var streak := 0
var earned := 0
var hits := 0
var hand: Sprite3D  # свёрток в руке (у камеры)
var _hit_t := 0.0


func setup(p_main) -> void:
	main = p_main
	if not ResourceLoader.exists("res://assets/props/mg_basket.png"):
		return
	# корзина на задней стене склада: пробуем несколько мест, берём то, где луч упирается
	# именно в заднюю стену (а не в стеллаж или декор) — иначе корзина висела в воздухе
	var ss = main.get_world().direct_space_state
	var bz: float = Game.wh_back() + 0.1
	var wall := Vector3(3.0, 1.9, bz)
	normal = Vector3.BACK
	for x in [3.2, 2.4, 4.2, 5.2, 1.6, -3.2, -4.4]:
		var from := Vector3(x, 1.9, bz + 3.0)
		var hit = ss.intersect_ray(from, Vector3(x, 1.9, bz - 0.5), [], 1)
		if hit.empty() or hit.normal.z < 0.9 or abs(hit.position.z - bz) > 0.12:
			continue
		# под корзиной стоит ящик: на полу у стены тоже должно быть свободно
		var low = ss.intersect_ray(Vector3(x, 0.35, bz + 3.0), Vector3(x, 0.35, bz - 0.5), [], 1)
		if not low.empty() and abs(low.position.z - bz) > 0.12:
			continue
		wall = Vector3(x, 1.9, bz)
		break
	var rot := atan2(normal.x, normal.z)
	basket = main.prop("mg_basket", wall + normal * 0.03, rot, BASKET_H)
	mouth = wall + normal * 0.22 + Vector3(0, 0.36, 0)  # верх плетёной корзины (нижняя половина спрайта)
	main._clickable(basket, Vector3(0.4, 0.45, 0.05), tr("Почтовая корзина: возьми свёрток из ящика и кинь сюда (зажми ЛКМ)"), "")
	# ящик со свёртками — на полу прямо под корзиной, вплотную к стене
	var floor_at := Vector3(wall.x, 0.0, wall.z) + normal * 0.22
	crate = main.prop("mg_crate", floor_at, rot, 0.65)
	var cb := StaticBody.new()
	var cs := CollisionShape.new()
	var sh := BoxShape.new()
	sh.extents = Vector3(0.36, 0.3, 0.2)
	cs.shape = sh
	cb.add_child(cs)
	crate.add_child(cb)
	main._clickable(crate, Vector3(0.36, 0.3, 0.2), tr("[ЛКМ/E] Ящик со свёртками: взять и кинуть в корзину"), "_mg_take")
	plate = main.prop("mg_plate", wall + normal * 0.03 + Vector3(0, -0.62, 0), rot, 0.2)
	for i in 3:
		var d := Sprite3D.new()
		d.texture = _dot_tex()
		d.pixel_size = 0.075 / 8.0
		d.translation = Vector3((i - 1) * 0.16, 0.0, 0.01)
		d.visible = false
		plate.add_child(d)
		dots.append(d)


func _dot_tex() -> Texture:
	var im := Image.new()
	im.create(8, 8, false, Image.FORMAT_RGBA8)
	im.lock()
	for y in 8:
		for x in 8:
			var r := Vector2(x - 3.5, y - 3.5).length()
			im.set_pixel(x, y, Color(1.0, 0.82, 0.25, 1.0) if r < 3.6 else Color(0, 0, 0, 0))
	im.unlock()
	var t := ImageTexture.new()
	t.create_from_image(im, 0)
	return t


func take() -> void:
	if has_letter:
		main._flash(tr("Свёрток уже в руке: зажми ЛКМ и отпусти — бросок."), 1.5)
		return
	if main.player.held:
		main._flash(tr("Руки заняты коробкой."), 1.2)
		return
	has_letter = true
	gold = randf() < 0.1
	Sfx.play("paper", 0.1, -4.0)
	if hand == null:
		hand = Sprite3D.new()
		hand.pixel_size = 0.0045
		hand.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		hand.no_depth_test = true
		hand.render_priority = 10
		hand.translation = Vector3(0.2, -0.17, -0.42)
		main.player.cam.add_child(hand)
	if Net.active:
		rpc("net_hold", true, gold)
	hand.texture = main.tex("props/" + ("mg_gold" if gold else "mg_letter"), false)
	hand.pixel_size = (0.11 if gold else 0.13) / hand.texture.get_height()
	hand.visible = true
	if gold:
		main._flash(tr("ЗОЛОТОЙ КОНВЕРТ! Попадёшь — +5."), 2.0)


func throw(charge: float) -> void:
	if not has_letter:
		return
	has_letter = false
	if hand:
		hand.visible = false
	var cam: Camera = main.player.cam
	var b := RigidBody.new()
	b.mass = 0.2
	b.collision_layer = 64
	b.collision_mask = 1
	b.continuous_cd = true
	var cs := CollisionShape.new()
	var sh := BoxShape.new()
	sh.extents = Vector3(0.06, 0.04, 0.06)
	cs.shape = sh
	b.add_child(cs)
	var s := Sprite3D.new()
	s.texture = main.tex("props/" + ("mg_gold" if gold else "mg_letter"), false)
	s.pixel_size = (0.11 if gold else 0.13) / s.texture.get_height()
	s.billboard = SpatialMaterial.BILLBOARD_ENABLED
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	b.add_child(s)
	b.set_meta("gold", gold)
	main.add_child(b)
	var fwd: Vector3 = -cam.global_transform.basis.z
	b.global_transform.origin = cam.global_transform.origin + fwd * 0.4 + Vector3(0, -0.1, 0)
	b.linear_velocity = fwd * lerp(4.0, 11.0, charge) + Vector3(0, 1.2, 0)
	b.angular_velocity = Vector3(rand_range(-6, 6), rand_range(-6, 6), 0)
	Sfx.play("whoosh", 0.1, -6.0)
	if Net.active:
		rpc("net_hold", false, gold)
		rpc("net_throw", b.global_transform.origin, b.linear_velocity, gold)
	_fly(b)


# 0.32.3: напарники видят свёрток в руке у фигурки и сам бросок (раньше всё было видно только бросающему)
var _held_by := {}  # id игрока -> спрайт свёртка у его фигурки


remote func net_hold(on: bool, g: bool) -> void:
	var id := get_tree().get_rpc_sender_id()
	var av = main.avatars.get(id)
	if av == null or not is_instance_valid(av):
		return
	var s: Sprite3D = _held_by.get(id)
	if s == null or not is_instance_valid(s):
		s = Sprite3D.new()
		s.billboard = SpatialMaterial.BILLBOARD_ENABLED
		s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		main.add_child(s)
		_held_by[id] = s
	s.texture = main.tex("props/" + ("mg_gold" if g else "mg_letter"), false)
	s.pixel_size = (0.11 if g else 0.13) / s.texture.get_height()
	s.visible = on


remote func net_throw(at: Vector3, vel: Vector3, g: bool) -> void:
	var b := RigidBody.new()
	b.mass = 0.2
	b.collision_layer = 64
	b.collision_mask = 1
	var cs := CollisionShape.new()
	var sh := BoxShape.new()
	sh.extents = Vector3(0.06, 0.04, 0.06)
	cs.shape = sh
	b.add_child(cs)
	var s := Sprite3D.new()
	s.texture = main.tex("props/" + ("mg_gold" if g else "mg_letter"), false)
	s.pixel_size = (0.11 if g else 0.13) / s.texture.get_height()
	s.billboard = SpatialMaterial.BILLBOARD_ENABLED
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	b.add_child(s)
	main.add_child(b)
	b.global_transform.origin = at
	b.linear_velocity = vel
	Sfx.play_at("whoosh", at, 0.1, -6.0)
	# только картинка: очки и монеты считает сам бросающий
	var t := 0.0
	while t < 2.5 and is_instance_valid(b):
		yield(get_tree(), "physics_frame")
		t += get_physics_process_delta_time()
		var d: Vector3 = b.global_transform.origin - mouth
		var side := d - normal * d.dot(normal)
		if abs(d.dot(normal)) < 0.22 and Vector2(side.x, side.z).length() < 0.26 and abs(d.y) < 0.16 and b.linear_velocity.y < 0.5:
			basket.texture = main.tex("props/mg_basket_hit", false)
			_hit_t = 0.5
			break
	if is_instance_valid(b):
		b.queue_free()


func _fly(b: RigidBody) -> void:
	var t := 0.0
	var scored := false
	while t < 3.0 and is_instance_valid(b):
		yield(get_tree(), "physics_frame")
		t += get_physics_process_delta_time()
		var p: Vector3 = b.global_transform.origin
		var d: Vector3 = p - mouth
		var side := d - normal * d.dot(normal)
		if not scored and abs(d.dot(normal)) < 0.22 and Vector2(side.x, side.z).length() < 0.26 and abs(d.y) < 0.16 and b.linear_velocity.y < 0.5:
			scored = true
			_score(bool(b.get_meta("gold")))
			b.queue_free()
			return
	if is_instance_valid(b):
		if not scored:
			streak = 0
			_dots()
		var tw := create_tween()
		tw.tween_interval(0.5)
		tw.tween_callback(b, "queue_free")


func _score(was_gold: bool) -> void:
	hits += 1
	streak += 1
	var add := 5 if was_gold else 1
	if streak >= 3:
		add += 3
		streak = 0
	_dots()
	basket.texture = main.tex("props/mg_basket_hit", false)
	_hit_t = 0.5
	var paid: int = int(min(add, max(0, CAP - earned)))
	if Net.active and not Net.is_host:
		paid = 0  # у гостя касса не его: только очки
	earned += paid
	if paid > 0:
		if main.is_open or main.shift_over:
			main.money += paid
		else:
			Game.bank += paid  # пункт закрыт: сразу в кассу
		main._refresh_hud()
		Sfx.play("coin", 0.05, -2.0)
		main._flash(tr("Попал! +%d") % paid + ("  " + tr("(серия!)") if add >= 4 and not was_gold else ""), 1.2)
	else:
		Sfx.play("coin", 0.05, -8.0)
		main._flash(tr("Попал! Попаданий: %d (монетки на сегодня всё)") % hits, 1.2)


func _dots() -> void:
	for i in dots.size():
		dots[i].visible = i < streak


func _process(delta: float) -> void:
	for id in _held_by:
		var hs = _held_by[id]
		var av = main.avatars.get(id)
		if hs and is_instance_valid(hs) and hs.visible:
			if av and is_instance_valid(av):
				hs.global_transform.origin = av.hold_point() + Vector3(0, 0.1, 0)
			else:
				hs.visible = false
	if _hit_t > 0.0:
		_hit_t -= delta
		if _hit_t <= 0.0 and basket:
			basket.texture = main.tex("props/mg_basket", false)
	if has_letter and main.player and main.player.held:
		has_letter = false  # взял коробку — свёрток вернулся в ящик
		if hand:
			hand.visible = false
		if Net.active:
			rpc("net_hold", false, false)
