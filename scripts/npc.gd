extends Spatial
# Помощник (голем или гоблин-работник): спрайт, который ходит по точкам и несёт коробку.

signal arrived

var frames := {}
var sprite: Sprite3D
var base_y := 1.0
var carry = null  # коробка над головой
var busy := false
var pose := ""  # особая поза: hold/point/steal, иначе idle/walk
var bubble_text := ""
var bubble_color := Color(1, 1, 1)
var _say_timer := 0.0
var _t := 0.0
var _walking := false
var _tw: SceneTreeTween
var _last_pos := Vector3.ZERO
var _away := false  # идёт от камеры: показываем спину
const PIXEL := 0.02
var hop_counter := false  # голем: над стойкой (|z| < 0.6) прыгает дугой, а не проходит сквозь


func setup(p_frames: Dictionary) -> void:
	frames = p_frames
	sprite = Sprite3D.new()
	sprite.texture = frames["idle"]
	sprite.pixel_size = PIXEL
	base_y = frames["idle"].get_height() * PIXEL / 2.0
	sprite.billboard = SpatialMaterial.BILLBOARD_FIXED_Y
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.shaded = false
	sprite.translation.y = base_y
	add_child(sprite)


func go(points: Array, speed := 2.0) -> void:
	# идёт по точкам по очереди, в конце шлёт arrived
	if _tw and _tw.is_valid():
		_tw.kill()
	_tw = create_tween()
	var from := translation
	for p in points:
		_tw.tween_property(self, "translation", p, max(0.05, from.distance_to(p) / speed))
		from = p
	_tw.tween_callback(self, "_done")
	_walking = true


func _done() -> void:
	_walking = false
	emit_signal("arrived")


func say(t: String, col := Color(1, 1, 1), dur := 2.0) -> void:
	bubble_text = t
	bubble_color = col
	_say_timer = dur


func _process(delta: float) -> void:
	_t += delta
	if _say_timer > 0.0:
		_say_timer -= delta
		if _say_timer <= 0.0:
			bubble_text = ""
	var mv := translation - _last_pos
	_last_pos = translation
	var cam := get_viewport().get_camera()
	if _walking and cam and mv.length() > 0.0005:
		var to_me := global_transform.origin - cam.global_transform.origin
		_away = mv.dot(to_me) > 0.0  # уходит от камеры: видим спину
	var back := _walking and _away and frames.has("back")
	var f := "idle"
	if pose == "sleep" and frames.has("sleep"):
		f = "sleep2" if int(_t / 1.3) % 2 == 1 and frames.has("sleep2") else "sleep"
	elif pose != "" and frames.has(pose):
		f = pose
	elif carry and frames.has("carry"):
		f = "back_carry" if back and frames.has("back_carry") else "carry"
	elif back:
		f = "back"
	sprite.flip_h = false
	if _walking:
		var step := int(_t / 0.22) % 2
		var base := f
		if f == "idle":
			base = "walk"
		elif f == "back":
			base = "back_walk"
		var second := step == 1
		if base == "carry":
			f = "carry2" if second and frames.has("carry2") else "carry"
		elif base == "back_carry":
			f = "back_carry2" if second and frames.has("back_carry2") else "back_carry"
		elif base in ["walk", "back_walk"] and frames.has(base):
			f = base + "2" if second and frames.has(base + "2") else base
			sprite.flip_h = second and not frames.has(base + "2")
		sprite.translation.y = base_y + abs(sin(_t * 9.0)) * 0.04
		var az: float = abs(translation.z)
		if hop_counter and az < 0.95 and abs(translation.x) < 7.0 and frames.has("jump_air"):
			# прыжок через стойку (лист 124): у стойки присел, над ней в воздухе, за ней приземлился
			var toward: bool = mv.z * translation.z < 0.0  # движемся к стойке
			if az < 0.6:
				f = "jump_air"
			else:
				f = "jump_crouch" if toward else "jump_land"
			sprite.flip_h = false
			sprite.translation.y = frames[f].get_height() * PIXEL / 2.0
			if az < 0.6:
				sprite.translation.y += 1.15 * cos(translation.z / 0.6 * PI / 2.0)
		elif hop_counter and az < 0.6 and abs(translation.x) < 7.0:
			sprite.translation.y += 1.15 * cos(translation.z / 0.6 * PI / 2.0)
	else:
		# кадр другой высоты (сидит, спит): ставим ногами на пол
		sprite.translation.y = frames.get(f, frames["idle"]).get_height() * PIXEL / 2.0
	sprite.texture = frames.get(f, frames["idle"])
	_update_zzz(pose == "sleep" and frames.has("zzz"))
	if carry and is_instance_valid(carry):
		carry.global_transform.origin = global_transform.origin + Vector3(0, base_y * 2.0 + 0.25, 0)


# «Z-z-z» над спящим (голем после поимки вора)
var _zzz: Sprite3D = null


func _update_zzz(on: bool) -> void:
	if not on:
		if _zzz:
			_zzz.visible = false
		return
	if _zzz == null:
		_zzz = Sprite3D.new()
		_zzz.texture = frames["zzz"]
		_zzz.pixel_size = PIXEL
		_zzz.billboard = SpatialMaterial.BILLBOARD_ENABLED
		_zzz.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		add_child(_zzz)
	_zzz.visible = true
	var k := fmod(_t, 2.0) / 2.0
	_zzz.translation = Vector3(0.25 + k * 0.1, frames["sleep"].get_height() * PIXEL + 0.1 + k * 0.25, 0)
	_zzz.modulate.a = 1.0 - k * 0.8
