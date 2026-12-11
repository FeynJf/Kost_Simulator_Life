extends Node
## Mode pasang dekorasi: ghost mengikuti kursor/jari; tombol Taruh/Putar/Batal ada di UI.

const Build = preload("res://scripts/build.gd")
const Svc = preload("res://scripts/svc.gd")

signal active_changed(on: bool)
var cam: Camera3D
var world: Node3D
var holder: Node3D
var ghost: Node3D
var item_id := ""
var rot := 0.0
var pos := Vector3.ZERO

func is_active() -> bool:
	return ghost != null

func begin(id: String) -> void:
	cancel()
	item_id = id
	rot = 0.0
	ghost = Build.item(id, holder)
	G.cam_block = true
	active_changed.emit(true)
	_move(get_viewport().get_visible_rect().size / 2.0)

func rotate_item() -> void:
	rot = fmod(rot + 45.0, 360.0)

func cancel() -> void:
	if ghost:
		ghost.queue_free()
	ghost = null
	G.cam_block = false
	active_changed.emit(false)

func confirm() -> void:
	if ghost == null:
		return
	if not Svc.take_item(item_id):
		cancel()
		return
	G.profile.kost.items.append({"id": item_id, "x": pos.x, "y": pos.y, "z": pos.z, "rot": rot})
	G.save()
	var more: bool = G.profile.owned.has(item_id)
	var id := item_id
	cancel()
	if more:
		begin(id)

func _move(screen: Vector2) -> void:
	if cam == null or G.kost() == null:
		return
	var k: Dictionary = G.profile.kost
	var o := cam.project_ray_origin(screen)
	var d := cam.project_ray_normal(screen)
	var plane := Plane(Vector3.UP, 0.0)
	var hit: Variant = plane.intersects_ray(o, d)
	if hit == null:
		return
	var p: Vector3 = hit
	var half: float = world.land_half(k) - 0.4
	var zmax := 7.6
	var zmin := -(half * 2.0 - 8.0) + 0.4
	p.x = clampf(roundf(p.x * 2.0) / 2.0, -half, half)
	p.z = clampf(roundf(p.z * 2.0) / 2.0, zmin, zmax)
	p.y = 0.17 if world.inside_house(p, k) else 0.0
	pos = p

func _unhandled_input(e: InputEvent) -> void:
	if ghost == null:
		return
	if e is InputEventMouseMotion or e is InputEventScreenDrag:
		_move(e.position)
	elif (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
		_move(e.position)
	elif e is InputEventKey and e.pressed:
		if e.keycode == KEY_R:
			rotate_item()
		elif e.keycode == KEY_ESCAPE:
			cancel()
		elif e.keycode == KEY_ENTER:
			confirm()

func _process(_d: float) -> void:
	if ghost:
		ghost.position = pos + Vector3.UP * (0.05 + absf(sin(Time.get_ticks_msec() / 250.0)) * 0.08)
		ghost.rotation_degrees.y = rot
