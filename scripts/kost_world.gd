extends Node3D
## Membangun kost 3D (rumah boneka tanpa dinding depan) dari data kost.

const Build = preload("res://scripts/build.gd")
const Sim = preload("res://scripts/sim.gd")
const CELL := 3.0
const DEPTH := 4.0
const FLOOR_H := 2.4

var root: Node3D
var roof: Node3D
var shown: Dictionary = {}
var sig := ""
var roof_on := false

func show_kost(k: Dictionary) -> void:
	shown = k
	sig = ""
	refresh()

func clear() -> void:
	shown = {}
	sig = ""
	if root:
		root.queue_free()
		root = null
	roof = null

func set_roof(v: bool) -> void:
	roof_on = v
	if roof:
		roof.visible = v

func land_half(k: Dictionary) -> float:
	return (14 + int(k.land) * 6) / 2.0

func house_w(k: Dictionary) -> float:
	return (1 + int(k.house)) * CELL

func inside_house(p: Vector3, k: Dictionary) -> bool:
	return absf(p.x) < house_w(k) / 2.0 and p.z > 0.0 and p.z < DEPTH

func refresh() -> void:
	if shown.is_empty():
		return
	var s := _sig(shown)
	if s == sig:
		return
	sig = s
	_rebuild()

func _sig(k: Dictionary) -> String:
	var s := "%s|%d%d%d|%d|%s%s" % [k.name, k.level, k.land, k.house, k.items.size(), k.net.provider, str(k.installing.on)]
	for r in k.rooms:
		s += "|%d%d" % [r.seed if r.occ else -1, r.mood]
	return s

func _rebuild() -> void:
	if root:
		root.queue_free()
	root = Node3D.new()
	add_child(root)
	var k: Dictionary = shown
	var G_ := 14.0 + int(k.land) * 6.0
	var walls := [Color("fff6e8"), Color("ffdeea"), Color("dcf6ec"), Color("deeeff"), Color("eee4ff")]
	var roofs := [Color("eb5a5a"), Color("fa78aa"), Color("46bea0"), Color("5a96f0"), Color("966eeb")]
	var wall: Color = walls[(int(k.level) - 1) % walls.size()]
	var roof_c: Color = roofs[(int(k.level) - 1) % roofs.size()]

	# tanah & sekitar
	Build.prim(root, "box", Vector3(0, -0.55, 0), Vector3(240, 0.5, 240), Color("d2dff0"))
	Build.prim(root, "box", Vector3(0, -0.25, (16.0 - G_) / 2.0), Vector3(G_, 0.5, G_), Color("96de8c"))
	Build.prim(root, "box", Vector3(0, 0.01, -(G_ - 8.0) / 2.0 - 0.5), Vector3(2.2, 0.03, G_ - 7.0), Color("ffecd0"))
	var zf := -(G_ - 8.0)
	var zb := 8.0
	var fc := Color.WHITE
	Build.prim(root, "box", Vector3(0, 0.25, zb), Vector3(G_, 0.5, 0.12), fc)
	Build.prim(root, "box", Vector3(-G_ / 2.0, 0.25, (zf + zb) / 2.0), Vector3(0.12, 0.5, G_), fc)
	Build.prim(root, "box", Vector3(G_ / 2.0, 0.25, (zf + zb) / 2.0), Vector3(0.12, 0.5, G_), fc)
	Build.prim(root, "box", Vector3(-G_ / 4.0 - 0.8, 0.25, zf), Vector3(G_ / 2.0 - 1.6, 0.5, 0.12), fc)
	Build.prim(root, "box", Vector3(G_ / 4.0 + 0.8, 0.25, zf), Vector3(G_ / 2.0 - 1.6, 0.5, 0.12), fc)

	# rumah
	var cells := 1 + int(k.house)
	var floors := clampi(ceili(k.rooms.size() / float(cells)), 1, 8)
	var W := cells * CELL
	for f in floors:
		var y := f * FLOOR_H
		Build.prim(root, "box", Vector3(0, y + 0.075, 2), Vector3(W, 0.15, DEPTH), Color("d6beaa"))
		Build.prim(root, "box", Vector3(0, y + 1.3, 3.925), Vector3(W, 2.3, 0.15), wall)
		Build.prim(root, "box", Vector3(-W / 2.0 + 0.075, y + 1.3, 2), Vector3(0.15, 2.3, DEPTH), wall)
		Build.prim(root, "box", Vector3(W / 2.0 - 0.075, y + 1.3, 2), Vector3(0.15, 2.3, DEPTH), wall)
		for c in range(1, cells):
			Build.prim(root, "box", Vector3(-W / 2.0 + c * CELL, y + 1.3, 2), Vector3(0.1, 2.3, DEPTH), wall)
		for c in cells:
			var i := f * cells + c
			var cx := -W / 2.0 + CELL / 2.0 + c * CELL
			if i >= k.rooms.size():
				Build.prim(root, "box", Vector3(cx, y + 0.17, 2), Vector3(CELL - 0.15, 0.03, DEPTH - 0.15), Color("eee2f4"))
				continue
			var r: Dictionary = k.rooms[i]
			Build.prim(root, "box", Vector3(cx, y + 0.17, 2), Vector3(CELL - 0.15, 0.03, DEPTH - 0.15), Color("ffeebe") if r.occ else Color("eee2f4"))
			Build.prim(root, "box", Vector3(cx, y + 1.5, 3.82), Vector3(1.0, 0.7, 0.04), Color("aadcff"))
			var bed := Build.item("bed_basic", root)
			bed.position = Vector3(cx - 0.8, y + 0.15, 2.85)
			var desk := Build.item("desk", root)
			desk.position = Vector3(cx + 0.85, y + 0.15, 3.4)
			desk.rotation.y = PI
			Build.label3d(root, "Kamar %d" % r.id, Vector3(cx, y + 2.1, 0.02), 0.0032, Color("3e2c58"))
			if r.occ:
				var ch = Build.character(root, int(r.seed))
				var home := Vector3(cx + 0.2, y + 0.17, 1.4)
				ch.home = home
				ch.mood = int(r.mood)
				ch.position = home
				Build.set_mood(ch, int(r.mood))
				Build.label3d(root, str(r.name), Vector3(cx + 0.2, y + 2.0, 1.4), 0.0035, Color("ff78af"))

	# atap (bisa disembunyikan)
	roof = Node3D.new()
	root.add_child(roof)
	roof.position = Vector3(0, floors * FLOOR_H, 0)
	Build.prim(roof, "prism", Vector3(0, 0.6, 2.0), Vector3(DEPTH + 0.8, 1.2, W + 0.8), roof_c, Vector3(0, 90, 0))
	Build.prim(roof, "box", Vector3(0, 0.05, 2.0), Vector3(W + 0.6, 0.12, DEPTH + 0.6), Color.WHITE)
	roof.visible = roof_on

	# papan nama & info wifi
	var sx := W / 2.0 + 1.8
	Build.prim(root, "cyl", Vector3(sx, 0.7, -1.5), Vector3(0.1, 1.4, 0.1), Color("785546"))
	Build.prim(root, "box", Vector3(sx, 1.7, -1.5), Vector3(2.8, 0.9, 0.1), Color("ffd0e4"))
	Build.label3d(root, str(k.name), Vector3(sx, 1.8, -1.62), 0.0042, Color("3e2c58"))
	var wifi := "WiFi %s %d Mbps" % [k.net.provider, k.net.mbps] if Sim.has_net(k) else "Belum ada WiFi"
	Build.label3d(root, wifi, Vector3(sx, 1.42, -1.62), 0.0028, Color("ff78af"))

	# dekorasi
	for it in k.items:
		var o := Build.item(str(it.id), root)
		o.position = Vector3(it.x, it.y, it.z)
		o.rotation_degrees.y = float(it.rot)

	# teknisi wifi
	if k.installing.on:
		var tech = Build.character(root, 7, true)
		tech.walker = true
		tech.home = Vector3(sx - 4.0, 0, -2.5)
		Build.set_mood(tech, 0)
		Build.label3d(tech, "Memasang WiFi...", Vector3(0, 2.4, 0), 0.0035, Color("5aa0e6"))
