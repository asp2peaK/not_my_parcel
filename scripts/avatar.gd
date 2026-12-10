extends Spatial
# Другой игрок в кооперативе: простая фигурка своего цвета, плавно идёт за сетевыми координатами.

const COLORS := [Color(0.3, 0.6, 1.0), Color(0.4, 0.9, 0.4), Color(1.0, 0.6, 0.2), Color(0.9, 0.4, 0.9)]
var bubble_text := ""
var bubble_color := Color(1, 1, 1)
var base_y := 0.95
var _to := Vector3.ZERO
var _rot := 0.0
var _pitch := 0.0


var doll = null
var _prev := Vector3.ZERO
var curse := ""
var stars = null
var _step_t := 0.0
var busy := ""  # "mirror" — стоит у зеркала и примеряет
var _name := ""


func setup(id: int, n: int) -> void:
	bubble_text = tr("Игрок %d") % (n + 1)
	var Doll = load("res://scripts/paperdoll.gd")
	if Doll.available():
		# персонаж из слоёв; пока не пришёл внешний вид — человек с фартуком своего цвета
		doll = Doll.new()
		add_child(doll)
		doll.set_look({"race": "human", "skin": 0, "apron": n % 8, "hat": "", "face": ""})
		bubble_color = Color(1, 1, 1)
		return
	var col: Color = COLORS[n % COLORS.size()]
	var m := SpatialMaterial.new()
	m.albedo_color = col
	var body := MeshInstance.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.28
	cap.mid_height = 0.9
	body.mesh = cap
	body.material_override = m
	body.rotation_degrees.x = 90
	body.translation.y = 0.75
	add_child(body)
	var head := MeshInstance.new()
	var sp := SphereMesh.new()
	sp.radius = 0.2
	sp.height = 0.4
	head.mesh = sp
	var hm := SpatialMaterial.new()
	hm.albedo_color = Color(1.0, 0.85, 0.7)
	head.material_override = hm
	head.translation.y = 1.55
	add_child(head)
	var cap_m := MeshInstance.new()
	var cm := CubeMesh.new()
	cm.size = Vector3(0.42, 0.1, 0.42)
	cap_m.mesh = cm
	cap_m.material_override = m
	cap_m.translation = Vector3(0, 1.72, -0.05)
	add_child(cap_m)
	bubble_text = tr("Игрок %d") % (n + 1)
	bubble_color = col.lightened(0.3)


func net_set(pos: Vector3, rot_y: float, pitch: float) -> void:
	if _to == Vector3.ZERO:
		translation = pos
	_to = pos
	_rot = rot_y
	_pitch = pitch


func hold_point() -> Vector3:
	# коробка в руках у фигурки: перед грудью, а не в метре перед носом
	var fwd := Vector3(-sin(_rot), 0, -cos(_rot))
	return global_transform.origin + Vector3(0, 0.95 + 0.15 * sin(_pitch), 0) + fwd * 0.42


func set_look(l: Dictionary) -> void:
	if doll:
		doll.set_look(l)
	var nick: String = l.get("nick", "")
	if nick != "":
		_name = nick
		set_meta("nick", nick)
		_update_bubble()


func set_busy(what: String) -> void:
	busy = what
	_update_bubble()
	if doll and busy == "":
		doll.press_t = 0.0


func _update_bubble() -> void:
	if _name == "":
		_name = bubble_text
	bubble_text = _name + ("\n" + tr("примеряет у зеркала") if busy == "mirror" else "")


func show_emote(t: Texture) -> void:
	if doll:
		doll.show_emote(t)


# напарник нажал кнопку / рычаг / табличку: рука вперёд
func press() -> void:
	if doll:
		doll.press_t = 0.45


# оглушение и проклятия напарника (приходят по сети)
func set_fx(down: String, p_curse: String) -> void:
	curse = p_curse
	if doll:
		doll.set_state(down, p_curse == "bighead")
	if down != "" and stars == null:
		stars = load("res://scripts/fun.gd").make_stars(base_y * 1.9 if doll == null else 0.5)
		add_child(stars)
	elif down == "" and stars:
		stars.queue_free()
		stars = null


func _process(delta: float) -> void:
	translation = translation.linear_interpolate(_to, min(1.0, 12.0 * delta))
	if doll:
		if busy == "mirror":
			doll.press_t = 0.45  # рука на зеркале, пока примеряет
		doll.walking = translation.distance_to(_prev) > 0.6 * delta
		var dark: bool = Game.event == "blackout"
		if dark != doll.flashlight:
			doll.flashlight = dark
			_set_torch(dark)
		if curse == "oink" and doll.walking:
			_step_t -= delta
			if _step_t <= 0.0:
				_step_t = 0.38
				Sfx.play_at("oink", global_transform.origin, 0.15, -4.0)
		_prev = translation
		if stars:
			stars.head_side = 1.0 if doll._flip else -1.0
	rotation.y = lerp_angle(rotation.y, _rot, min(1.0, 12.0 * delta))


# 0.32: в темноте у напарника свой фонарик — луч и спрайт с фонариком в руке
var _torch: SpotLight


func _set_torch(on: bool) -> void:
	if on and _torch == null:
		_torch = SpotLight.new()
		_torch.light_energy = 1.6
		_torch.spot_range = 8.0
		_torch.spot_angle = 26.0
		_torch.light_color = Color(1, 0.95, 0.8)
		_torch.translation = Vector3(0, 1.3, -0.2)
		add_child(_torch)
	if _torch:
		_torch.visible = on
