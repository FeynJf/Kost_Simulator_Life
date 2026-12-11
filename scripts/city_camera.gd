extends Node3D
## Kamera isometrik ala SimCity: geser (WASD / seret), zoom (scroll / cubit), putar (Q-E / dua jari / klik kanan).

var cam: Camera3D
var dist := 30.0
var yaw := 25.0
var pitch := 48.0
var touches := {}

func _ready() -> void:
	cam = Camera3D.new()
	cam.fov = 35.0
	cam.far = 600.0
	add_child(cam)
	cam.current = true
	_apply()

func focus(p: Vector3) -> void:
	position = p
	_apply()

func _apply() -> void:
	dist = clampf(dist, 6.0, 45.0)
	var b := Basis(Vector3.UP, deg_to_rad(yaw))
	var off := b * Vector3(0, sin(deg_to_rad(pitch)), -cos(deg_to_rad(pitch))) * dist
	cam.position = off
	cam.look_at(global_position if is_inside_tree() else position, Vector3.UP)

func _ground_fwd() -> Vector3:
	return Basis(Vector3.UP, deg_to_rad(yaw)) * Vector3(0, 0, 1)

func _ground_right() -> Vector3:
	return Basis(Vector3.UP, deg_to_rad(yaw)) * Vector3(-1, 0, 0)

func _pan(dx: float, dy: float) -> void:
	var k := 0.03 * (dist / 15.0)
	position += -_ground_right() * dx * k + _ground_fwd() * dy * k
	position.x = clampf(position.x, -40, 40)
	position.z = clampf(position.z, -45, 25)

func _process(delta: float) -> void:
	if G.cam_block:
		return
	var mv := Vector3.ZERO
	if Input.is_key_pressed(KEY_W): mv += _ground_fwd()
	if Input.is_key_pressed(KEY_S): mv -= _ground_fwd()
	if Input.is_key_pressed(KEY_D): mv += _ground_right()
	if Input.is_key_pressed(KEY_A): mv -= _ground_right()
	if mv != Vector3.ZERO:
		position += mv.normalized() * 14.0 * delta * (dist / 15.0)
	if Input.is_key_pressed(KEY_Q): yaw -= 90.0 * delta
	if Input.is_key_pressed(KEY_E): yaw += 90.0 * delta
	_apply()

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP:
			dist -= 2.0
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			dist += 2.0
	elif e is InputEventMouseMotion:
		if touches.size() >= 2:
			return
		if (e.button_mask & MOUSE_BUTTON_MASK_RIGHT) != 0:
			yaw += e.relative.x * 0.25
		elif (e.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0 and not G.cam_block:
			_pan(e.relative.x, e.relative.y)
	elif e is InputEventScreenTouch:
		if e.pressed:
			touches[e.index] = e.position
		else:
			touches.erase(e.index)
	elif e is InputEventScreenDrag:
		if touches.size() == 2 and touches.has(e.index):
			var other_idx := -1
			for i in touches.keys():
				if i != e.index:
					other_idx = i
			var o: Vector2 = touches[other_idx]
			var old: Vector2 = touches[e.index]
			var d0: float = old.distance_to(o)
			var d1: float = e.position.distance_to(o)
			dist -= (d1 - d0) * 0.04
			yaw += e.relative.x * 0.1
		if touches.has(e.index):
			touches[e.index] = e.position
