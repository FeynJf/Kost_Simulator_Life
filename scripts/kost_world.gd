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
	Build.prim(root, "box", Vector3(0, -0.25, (16.0 - G_) / 2.0), Vector3(G_, 0.5, G_), Color("8fd88a"))
	Build.prim(root, "box", Vector3(0, 0.01, -(G_ - 8.0) / 2.0 - 0.5), Vector3(2.2, 0.03, G_ - 7.0), Color("f6dfc4"))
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

	_environment(G_, W, k)

	# teknisi wifi
	if k.installing.on:
		var tech = Build.character(root, 7, true)
		tech.walker = true
		tech.home = Vector3(sx - 4.0, 0, -2.5)
		Build.set_mood(tech, 0)
		Build.label3d(tech, "Memasang WiFi...", Vector3(0, 2.4, 0), 0.0035, Color("5aa0e6"))

func _environment(G_: float, W: float, k: Dictionary) -> void:
	var zf := -(G_ - 8.0)
	# pondasi & tangga rumah
	Build.prim(root, "box", Vector3(0, -0.02, 2), Vector3(W + 0.5, 0.2, DEPTH + 0.5), Color("c9bcb0"))
	Build.prim(root, "box", Vector3(0, 0.02, -0.45), Vector3(2.0, 0.12, 0.7), Color("d8ccc0"))
	# semak & bunga di sekitar rumah
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in int(W / 1.5):
		var x := -W / 2.0 + 0.8 + i * 1.5
		if absf(x) < 1.3:
			continue
		Build.prim(root, "sphere", Vector3(x, 0.3, -0.75), Vector3(0.9, 0.6, 0.7), Color("6fcf7c"), Vector3.ZERO, true)
		Build.prim(root, "sphere", Vector3(x + 0.2, 0.55, -0.8), Vector3.ONE * 0.16, [Color("ff78af"), Color("ffd05f"), Color("ffffff")][i % 3])
	# bercak rumput & bunga kecil
	var half := G_ / 2.0
	for i in 26:
		var px := rng.randf_range(-half + 1.0, half - 1.0)
		var pz := rng.randf_range(zf + 1.0, 7.0)
		if absf(px) < 1.6 and pz < 0.5:
			continue
		if absf(px) < W / 2.0 + 0.5 and pz > -0.5 and pz < DEPTH + 0.5:
			continue
		if i % 3 == 0:
			Build.prim(root, "cyl", Vector3(px, 0.012, pz), Vector3(1.4, 0.02, 1.4), Color("a2e69c"))
		else:
			Build.prim(root, "sphere", Vector3(px, 0.1, pz), Vector3.ONE * 0.14, [Color("ff9fc8"), Color("fff08a"), Color("ffffff"), Color("c9b0ff")][i % 4])
	# jalan raya depan + marka
	var road_z := zf - 6.0
	Build.prim(root, "box", Vector3(0, -0.28, road_z), Vector3(240, 0.1, 6.0), Color("7c819e"))
	for i in range(-12, 13):
		Build.prim(root, "box", Vector3(i * 4.0, -0.22, road_z), Vector3(1.6, 0.02, 0.2), Color("fff7df"))
	# pohon sakura di luar pagar
	var spots := [Vector3(-half - 4, 0, 6), Vector3(-half - 5, 0, -3), Vector3(half + 4, 0, 4), Vector3(half + 5, 0, -5), Vector3(-half - 3, 0, zf + 2), Vector3(half + 3, 0, zf + 2), Vector3(-6, 0, 11), Vector3(7, 0, 11.5), Vector3(0, 0, 12)]
	for sp in spots:
		var t := Build.item("tree_sakura", root)
		t.position = sp
		t.scale = Vector3.ONE * 1.3
	# awan
	for i in 9:
		var cx := rng.randf_range(-45.0, 45.0)
		var cz := rng.randf_range(-30.0, 40.0)
		var cl := Node3D.new()
		cl.position = Vector3(cx, 22.0 + rng.randf_range(0, 6.0), cz)
		root.add_child(cl)
		for j in 3:
			var c := Build.prim(cl, "sphere", Vector3(j * 2.6 - 2.6, rng.randf_range(0, 0.6), 0), Vector3(4.2 + j % 2, 1.8, 2.8), Color("ffffff"))
			c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Teks pendapatan yang naik dan memudar di atas rumah (umpan balik "juice").
func pop_text(text: String, color := Color("2fbf8f")) -> void:
	if root == null or shown.is_empty():
		return
	var floors := clampi(ceili(shown.rooms.size() / float(1 + int(shown.house))), 1, 8)
	var l := Build.label3d(root, text, Vector3(randf_range(-1.5, 1.5), floors * FLOOR_H + 1.8, 2.0), 0.008, color)
	l.no_depth_test = true
	l.scale = Vector3.ONE * 0.4
	var tw := l.create_tween().set_parallel(true)
	tw.tween_property(l, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "position:y", l.position.y + 2.2, 1.6)
	tw.tween_property(l, "modulate:a", 0.0, 0.5).set_delay(1.1)
	tw.chain().tween_callback(l.queue_free)

## Konfeti warna-warni saat upgrade / perluasan.
func burst(pos := Vector3(0, 3, 1)) -> void:
	if root == null:
		return
	var p := CPUParticles3D.new()
	var m := SphereMesh.new()
	m.radius = 0.12
	m.height = 0.24
	m.radial_segments = 8
	m.rings = 4
	p.mesh = m
	p.material_override = null
	p.amount = 48
	p.lifetime = 1.6
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_min = 5.0
	p.initial_velocity_max = 9.0
	p.gravity = Vector3(0, -9.0, 0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.2
	var g := Gradient.new()
	g.colors = PackedColorArray([Color("ff78af"), Color("ffd05f"), Color("78dcbe"), Color("7dc3ff"), Color("b996ff")])
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75, 1.0])
	p.color_initial_ramp = g
	p.position = pos
	root.add_child(p)
	p.emitting = true
	get_tree().create_timer(2.5).timeout.connect(p.queue_free)
