extends Node3D
## Titik masuk: membangun lingkungan 3D, kamera, dunia kost, simulasi, dan UI.

const KostWorld = preload("res://scripts/kost_world.gd")
const CityCamera = preload("res://scripts/city_camera.gd")
const Placement = preload("res://scripts/placement.gd")
const Sim = preload("res://scripts/sim.gd")
const Screens = preload("res://scripts/screens.gd")

var world
var cam
var placement
var screens

func _ready() -> void:
	randomize()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("ffe2ee")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c8bcd6")
	env.ambient_light_energy = 0.5
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, 32, 0)
	sun.light_color = Color(1.0, 0.96, 0.9)
	sun.light_energy = 0.75
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 70.0
	add_child(sun)

	cam = CityCamera.new()
	add_child(cam)
	cam.position = Vector3(0, 0, -1)

	world = KostWorld.new()
	add_child(world)

	var holder := Node3D.new()
	add_child(holder)
	placement = Placement.new()
	placement.cam = cam.cam
	placement.world = world
	placement.holder = holder
	add_child(placement)

	add_child(Sim.new())

	screens = Screens.new()
	screens.world = world
	screens.cam = cam
	screens.placement = placement
	add_child(screens)
	screens.setup()

	G.changed.connect(world.refresh)
