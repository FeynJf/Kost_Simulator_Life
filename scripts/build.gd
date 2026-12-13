extends RefCounted
## Pembuat objek 3D dari bentuk dasar: karakter anime, dekorasi, label.

const Toon = preload("res://scripts/toon.gd")
const Bobber = preload("res://scripts/bobber.gd")
static var _meshes := {}

static func _mesh(kind: String) -> Mesh:
	if _meshes.has(kind):
		return _meshes[kind]
	var m: Mesh
	match kind:
		"box":
			var b := BoxMesh.new()
			b.size = Vector3.ONE
			m = b
		"sphere":
			var s := SphereMesh.new()
			s.radius = 0.5
			s.height = 1.0
			s.radial_segments = 24
			s.rings = 12
			m = s
		"cyl":
			var c := CylinderMesh.new()
			c.top_radius = 0.5
			c.bottom_radius = 0.5
			c.height = 1.0
			c.radial_segments = 20
			m = c
		"caps":
			var c2 := CapsuleMesh.new()
			c2.radius = 0.5
			c2.height = 2.0
			c2.radial_segments = 20
			m = c2
		_:
			var p := PrismMesh.new()
			p.size = Vector3.ONE
			m = p
	_meshes[kind] = m
	return m

## kind: box | sphere | cyl | caps | prism. size = ukuran akhir (cyl: diameter, tinggi, diameter).
static func prim(parent: Node, kind: String, pos: Vector3, size: Vector3, color: Color, rot := Vector3.ZERO, outline := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh(kind)
	mi.material_override = Toon.mat(color, outline)
	mi.position = pos
	mi.scale = size
	mi.rotation_degrees = rot
	parent.add_child(mi)
	return mi

static func label3d(parent: Node, text: String, pos: Vector3, px: float, color: Color) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.position = pos
	l.pixel_size = px
	l.font = load("res://fonts/ui_font.tres")
	l.font_size = 64
	l.modulate = color
	l.outline_size = 10
	l.outline_modulate = Color.WHITE
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parent.add_child(l)
	return l

# ---------------- karakter anime ----------------
const SKIN := [Color("ffe3d0"), Color("fbd0b6"), Color("f0b998"), Color("d49a76")]
const HAIR := [Color("ff8cbe"), Color("6e96ff"), Color("aa78ff"), Color("3a2f55"), Color("8a5a40"), Color("ffd773"), Color("6fdcb8"), Color("ff7070")]
const OUTFIT := [Color("ff9ec8"), Color("8ecbff"), Color("ffd96e"), Color("86e3c6"), Color("c6a8ff"), Color("ffae80"), Color("f4f0fa"), Color("7a7fc0")]
const SKIRT := [Color("5a5f9e"), Color("ff6fa5"), Color("3f4a7a"), Color("b07cff")]
const EYE := [Color("5b8cff"), Color("3fbf9f"), Color("a15bff"), Color("d9604a"), Color("e0a030"), Color("46466e")]
static var _tapers := {}

static func _taper_mesh(top: float, bottom: float) -> Mesh:
	var key := "%.3f_%.3f" % [top, bottom]
	if _tapers.has(key):
		return _tapers[key]
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = 1.0
	c.radial_segments = 20
	_tapers[key] = c
	return c

## silinder meruncing: diameter atas/bawah, tinggi (rad = diameter / 2)
static func taper(parent: Node, pos: Vector3, top_d: float, bot_d: float, h: float, color: Color, rot := Vector3.ZERO, outline := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _taper_mesh(top_d / 2.0, bot_d / 2.0)
	mi.material_override = Toon.mat(color, outline)
	mi.position = pos
	mi.scale = Vector3(1, h, 1)
	mi.rotation_degrees = rot
	parent.add_child(mi)
	return mi

## kapsul: lebar w, panjang len
static func limb(parent: Node, pos: Vector3, w: float, len: float, color: Color, rot := Vector3.ZERO, outline := true) -> MeshInstance3D:
	return prim(parent, "caps", pos, Vector3(w, len / 2.0, w), color, rot, outline)

static func _eye(b: Node3D, sx: float, iris: Color, cheek_y: float) -> Node3D:
	var g := Node3D.new()
	g.position = Vector3(sx * 0.1, 1.4, 0.172)
	g.rotation_degrees.y = sx * 12.0
	b.add_child(g)
	var ink := Color("2d2145")
	prim(g, "sphere", Vector3.ZERO, Vector3(0.125, 0.165, 0.05), Color.WHITE)
	prim(g, "sphere", Vector3(0, -0.006, 0.018), Vector3(0.098, 0.135, 0.04), iris)
	prim(g, "sphere", Vector3(0, -0.012, 0.03), Vector3(0.06, 0.09, 0.03), ink)
	prim(g, "sphere", Vector3(-0.02, 0.03, 0.045), Vector3.ONE * 0.036, Color.WHITE)
	prim(g, "sphere", Vector3(0.022, -0.03, 0.045), Vector3.ONE * 0.017, Color.WHITE)
	prim(g, "box", Vector3(sx * 0.005, 0.082, 0.03), Vector3(0.145, 0.013, 0.025), ink, Vector3(0, 0, sx * -10.0))
	return g

## Karakter bergaya anime (proporsi ~4 kepala). Mengembalikan holder (Node3D ber-skrip Bobber).
## Wajah menghadap -Z (ke arah kamera).
static func character(parent: Node, seed_v: int, tech := false) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var female := rng.randi() % 100 < 62
	var skin: Color = SKIN[rng.randi() % SKIN.size()]
	var hair: Color = HAIR[rng.randi() % HAIR.size()]
	var outfit: Color = OUTFIT[rng.randi() % OUTFIT.size()]
	var skirt: Color = SKIRT[rng.randi() % SKIRT.size()]
	var iris: Color = EYE[rng.randi() % EYE.size()]
	var style := rng.randi() % 5 if female else 4
	var ahoge := rng.randi() % 3 == 0
	var ink := Color("2d2145")
	var shoe := Color("fdfdff") if female else Color("4a3f66")
	if tech:
		female = false
		outfit = Color("ff9628")
		style = 4
	var holder := Node3D.new()
	holder.set_script(Bobber)
	parent.add_child(holder)
	var b := Node3D.new()
	holder.add_child(b)
	b.rotation.y = PI

	# kaki & sepatu
	var leg_col := skin if female else (Color("3d4670") if not tech else Color("4a4f6e"))
	for sx in [-1.0, 1.0]:
		taper(b, Vector3(sx * 0.078, 0.34, 0), 0.088, 0.072, 0.58, leg_col)
		if female:
			taper(b, Vector3(sx * 0.078, 0.2, 0), 0.082, 0.082, 0.26, Color("fdfdff"))   # kaus panjang
		prim(b, "sphere", Vector3(sx * 0.078, 0.045, 0.035), Vector3(0.115, 0.08, 0.2), shoe, Vector3.ZERO, true)
	# rok / pinggang
	if female:
		taper(b, Vector3(0, 0.66, 0), 0.30, 0.5, 0.27, skirt)
	else:
		taper(b, Vector3(0, 0.67, 0), 0.26, 0.27, 0.16, leg_col)
	# badan
	taper(b, Vector3(0, 0.94, 0), 0.3, 0.25, 0.36, outfit)
	if tech:
		prim(b, "box", Vector3(0, 0.96, 0.13), Vector3(0.28, 0.3, 0.02), Color("ffe14a"))
	elif female:
		prim(b, "sphere", Vector3(-0.04, 1.08, 0.12), Vector3(0.09, 0.07, 0.05), Color("ff5f8f"))     # pita
		prim(b, "sphere", Vector3(0.04, 1.08, 0.12), Vector3(0.09, 0.07, 0.05), Color("ff5f8f"))
		prim(b, "sphere", Vector3(0, 1.08, 0.13), Vector3.ONE * 0.04, Color("ff3f78"))
		prim(b, "box", Vector3(0, 1.03, 0.125), Vector3(0.2, 0.05, 0.03), Color("ffffff"))        # kerah
	taper(b, Vector3(0, 1.165, 0), 0.075, 0.08, 0.1, skin)
	# lengan
	for sx in [-1.0, 1.0]:
		taper(b, Vector3(sx * 0.2, 1.02, 0), 0.1, 0.095, 0.2, outfit, Vector3(0, 0, sx * -4.0))
		limb(b, Vector3(sx * 0.218, 0.8, 0), 0.066, 0.4, skin, Vector3(0, 0, sx * -3.0))
		prim(b, "sphere", Vector3(sx * 0.228, 0.6, 0), Vector3.ONE * 0.075, skin, Vector3.ZERO, true)

	# kepala
	prim(b, "sphere", Vector3(0, 1.4, 0), Vector3(0.43, 0.47, 0.42), skin, Vector3.ZERO, true)
	for sx in [-1.0, 1.0]:
		prim(b, "sphere", Vector3(sx * 0.215, 1.39, 0), Vector3(0.05, 0.09, 0.07), skin)
	var face := {}
	face["eye_l"] = _eye(b, -1.0, iris, 0.0)
	face["eye_r"] = _eye(b, 1.0, iris, 0.0)
	face["brow_l"] = prim(b, "box", Vector3(-0.1, 1.5, 0.168), Vector3(0.1, 0.013, 0.02), hair.darkened(0.2))
	face["brow_r"] = prim(b, "box", Vector3(0.1, 1.5, 0.168), Vector3(0.1, 0.013, 0.02), hair.darkened(0.2))
	face["mouth"] = prim(b, "sphere", Vector3(0, 1.285, 0.19), Vector3(0.07, 0.012, 0.02), Color("c8506a"))
	face["blush_l"] = prim(b, "sphere", Vector3(-0.15, 1.325, 0.148), Vector3(0.07, 0.04, 0.02), Color("ff9fb8"))
	face["blush_r"] = prim(b, "sphere", Vector3(0.15, 1.325, 0.148), Vector3(0.07, 0.04, 0.02), Color("ff9fb8"))
	face["sweat"] = prim(b, "sphere", Vector3(0.2, 1.52, 0.12), Vector3(0.05, 0.085, 0.04), Color("8fd2ff"))
	face["steam"] = prim(b, "sphere", Vector3(-0.24, 1.68, 0.04), Vector3.ONE * 0.1, Color("ffe4e4"))

	# rambut
	prim(b, "sphere", Vector3(0, 1.5, -0.06), Vector3(0.49, 0.45, 0.46), hair, Vector3.ZERO, true)
	for i in 3:
		var xx := -0.125 + i * 0.125
		prim(b, "sphere", Vector3(xx, 1.575 - absf(xx) * 0.12, 0.14), Vector3(0.2, 0.15, 0.1), hair, Vector3(0, 0, (i - 1) * -10.0), true)
	for sx in [-1.0, 1.0]:
		limb(b, Vector3(sx * 0.205, 1.4, 0.04), 0.075, 0.26, hair, Vector3(0, 0, sx * 3.0))
	match style:
		0:
			for sx in [-1.0, 1.0]:
				limb(b, Vector3(sx * 0.31, 1.24, -0.06), 0.13, 0.5, hair, Vector3(0, 0, sx * 12.0))
				prim(b, "sphere", Vector3(sx * 0.27, 1.53, -0.04), Vector3.ONE * 0.06, Color("ff5f8f"))
		1:
			prim(b, "sphere", Vector3(0, 1.36, -0.06), Vector3(0.5, 0.4, 0.46), hair, Vector3.ZERO, true)
		2:
			limb(b, Vector3(0, 1.05, -0.17), 0.4, 0.8, hair)
			for sx in [-1.0, 1.0]:
				limb(b, Vector3(sx * 0.22, 1.2, -0.02), 0.09, 0.45, hair)
		3:
			limb(b, Vector3(0, 1.3, -0.3), 0.14, 0.55, hair, Vector3(-18, 0, 0))
			prim(b, "sphere", Vector3(0, 1.6, -0.24), Vector3.ONE * 0.06, Color("ff5f8f"))
		_:
			for i in 3:
				prim(b, "prism", Vector3(-0.11 + i * 0.11, 1.675, -0.01), Vector3(0.1, 0.1, 0.1), hair, Vector3(0, 0, (i - 1) * 14.0), false)
	if ahoge:
		limb(b, Vector3(0.02, 1.76, 0.03), 0.035, 0.2, hair, Vector3(0, 0, -25.0))
	if tech:
		prim(b, "sphere", Vector3(0, 1.66, -0.02), Vector3(0.5, 0.3, 0.5), Color("ffdc3c"), Vector3.ZERO, true)
		prim(b, "box", Vector3(0, 1.58, 0.17), Vector3(0.5, 0.03, 0.12), Color("ffdc3c"))
	holder.set_meta("face", face)
	set_mood(holder, 1)
	return holder

## 0 senang, 1 netral, 2 sedih, 3 marah, 4 kaget
static func set_mood(holder: Node3D, m: int) -> void:
	var f: Dictionary = holder.get_meta("face")
	var brow := 0.0
	var ey := 1.0
	var ms := Vector3(0.07, 0.012, 0.02)
	var my := 1.285
	var sw := false
	var st := false
	var mc := Color("c8506a")
	match m:
		0:
			ms = Vector3(0.1, 0.055, 0.03)
			my = 1.28
			mc = Color("e8506a")
		2:
			brow = 18.0
			ms = Vector3(0.06, 0.014, 0.02)
			my = 1.27
			sw = true
		3:
			brow = -24.0
			ey = 0.75
			ms = Vector3(0.09, 0.02, 0.02)
			st = true
			mc = Color("8a2a3c")
		4:
			ms = Vector3(0.05, 0.07, 0.03)
			ey = 1.25
	f.brow_l.rotation_degrees.z = brow
	f.brow_r.rotation_degrees.z = -brow
	var by := 1.54 if m == 4 else 1.5
	f.brow_l.position.y = by
	f.brow_r.position.y = by
	f.eye_l.scale = Vector3(1, ey, 1)
	f.eye_r.scale = Vector3(1, ey, 1)
	f.mouth.scale = ms
	f.mouth.position.y = my
	f.mouth.material_override = Toon.mat(mc)
	f.sweat.visible = sw
	f.steam.visible = st
	var bc := Color("ff5068") if m == 3 else Color("ff9fb8")
	f.blush_l.material_override = Toon.mat(bc)
	f.blush_r.material_override = Toon.mat(bc)

# ---------------- dekorasi ----------------
static func item(id: String, parent: Node) -> Node3D:
	var g := Node3D.new()
	g.name = id
	if parent != null:
		parent.add_child(g)
	var wood := Color("be8c5f")
	var dark := Color("503c64")
	var white := Color.WHITE
	var green := Color("6ec878")
	var pot := Color("c86e5a")
	var pink := Color("ff78af")
	var sky := Color("7dc3ff")
	var lilac := Color("b996ff")
	var mint := Color("78dcbe")
	var sun := Color("ffd05f")
	match id:
		"bed_basic", "bed_king":
			var bw := 1.6 if id == "bed_king" else 1.0
			prim(g, "box", Vector3(0, 0.3, 0), Vector3(bw, 0.3, 1.9), lilac if id == "bed_king" else sky)
			prim(g, "box", Vector3(0, 0.5, -0.7), Vector3(bw * 0.7, 0.12, 0.35), white)
			prim(g, "box", Vector3(0, 0.5, 0.3), Vector3(bw, 0.12, 1.2), pink)
		"desk":
			prim(g, "box", Vector3(0, 0.7, 0), Vector3(1.2, 0.08, 0.6), wood)
			for p in [Vector2(-0.55, -0.25), Vector2(0.55, -0.25), Vector2(-0.55, 0.25), Vector2(0.55, 0.25)]:
				prim(g, "box", Vector3(p.x, 0.35, p.y), Vector3(0.07, 0.7, 0.07), wood)
			prim(g, "box", Vector3(0, 0.35, -0.7), Vector3(0.45, 0.08, 0.45), mint)
			prim(g, "box", Vector3(0, 0.55, -0.9), Vector3(0.45, 0.5, 0.06), mint)
		"wardrobe":
			prim(g, "box", Vector3(0, 0.9, 0), Vector3(0.9, 1.8, 0.5), wood)
			prim(g, "box", Vector3(0, 0.9, -0.26), Vector3(0.02, 1.7, 0.02), dark)
		"sofa":
			prim(g, "box", Vector3(0, 0.25, 0), Vector3(1.8, 0.4, 0.8), mint)
			prim(g, "box", Vector3(0, 0.7, 0.3), Vector3(1.8, 0.5, 0.2), mint)
			prim(g, "box", Vector3(-0.95, 0.45, 0), Vector3(0.15, 0.5, 0.8), Color("5abea5"))
			prim(g, "box", Vector3(0.95, 0.45, 0), Vector3(0.15, 0.5, 0.8), Color("5abea5"))
		"tv":
			prim(g, "box", Vector3(0, 0.2, 0), Vector3(1.2, 0.4, 0.4), wood)
			prim(g, "box", Vector3(0, 0.85, 0), Vector3(1.1, 0.65, 0.06), dark)
			prim(g, "box", Vector3(0, 0.85, -0.04), Vector3(1.0, 0.55, 0.02), Color("82d2ff"))
		"fridge":
			prim(g, "box", Vector3(0, 0.75, 0), Vector3(0.7, 1.5, 0.7), Color("e1f0fa"))
			prim(g, "box", Vector3(0, 1.0, -0.36), Vector3(0.68, 0.02, 0.02), dark)
		"rug":
			prim(g, "cyl", Vector3(0, 0.02, 0), Vector3(1.6, 0.04, 1.6), Color("ffd0e4"))
		"plant_in":
			prim(g, "cyl", Vector3(0, 0.15, 0), Vector3(0.3, 0.3, 0.3), pot)
			prim(g, "sphere", Vector3(0, 0.6, 0), Vector3(0.55, 0.5, 0.55), green)
		"lamp_neon":
			prim(g, "cyl", Vector3(0, 0.7, 0), Vector3(0.06, 1.4, 0.06), dark)
			prim(g, "sphere", Vector3(0, 1.5, 0), Vector3.ONE * 0.3, Color("fff596"))
		"bench":
			prim(g, "box", Vector3(0, 0.45, 0), Vector3(1.4, 0.1, 0.5), wood)
			prim(g, "box", Vector3(0, 0.8, 0.22), Vector3(1.4, 0.4, 0.08), wood)
			prim(g, "box", Vector3(-0.6, 0.22, 0), Vector3(0.08, 0.45, 0.4), dark)
			prim(g, "box", Vector3(0.6, 0.22, 0), Vector3(0.08, 0.45, 0.4), dark)
		"fence_wood":
			for i in range(-2, 3):
				prim(g, "box", Vector3(i * 0.5, 0.4, 0), Vector3(0.12, 0.8, 0.1), white)
			prim(g, "box", Vector3(0, 0.3, 0), Vector3(2.2, 0.08, 0.06), Color("ffd0e4"))
			prim(g, "box", Vector3(0, 0.6, 0), Vector3(2.2, 0.08, 0.06), Color("ffd0e4"))
		"tree_sakura":
			prim(g, "cyl", Vector3(0, 0.9, 0), Vector3(0.28, 1.8, 0.28), Color("785546"))
			prim(g, "sphere", Vector3(0, 2.3, 0), Vector3(1.9, 1.5, 1.9), Color("ffafcd"))
			prim(g, "sphere", Vector3(0.6, 2.0, 0.3), Vector3(1.2, 1.0, 1.2), Color("ffc3d7"))
			prim(g, "sphere", Vector3(-0.6, 2.1, -0.3), Vector3(1.2, 1.0, 1.2), Color("ffa0c3"))
		"flower_bed":
			prim(g, "box", Vector3(0, 0.12, 0), Vector3(1.4, 0.24, 0.6), Color("966950"))
			var fc := [pink, sun, lilac, white]
			for i in 6:
				prim(g, "sphere", Vector3(-0.55 + i * 0.22, 0.3, 0.1 if i % 2 == 0 else -0.1), Vector3.ONE * 0.2, fc[i % 4])
		"lamp_post":
			prim(g, "cyl", Vector3(0, 1.4, 0), Vector3(0.08, 2.8, 0.08), dark)
			prim(g, "sphere", Vector3(0, 2.9, 0), Vector3.ONE * 0.4, Color("fff096"))
		"mailbox":
			prim(g, "cyl", Vector3(0, 0.5, 0), Vector3(0.07, 1.0, 0.07), dark)
			prim(g, "box", Vector3(0, 1.1, 0), Vector3(0.5, 0.35, 0.35), Color("ff5f6e"))
		"parasol":
			prim(g, "cyl", Vector3(0, 1.1, 0), Vector3(0.05, 2.2, 0.05), white)
			prim(g, "sphere", Vector3(0, 2.2, 0), Vector3(2.3, 0.55, 2.3), sun)
			prim(g, "cyl", Vector3(0.9, 0.35, 0), Vector3(0.5, 0.7, 0.5), wood)
		"fountain":
			prim(g, "cyl", Vector3(0, 0.15, 0), Vector3(2.2, 0.3, 2.2), Color("d7d7e6"))
			prim(g, "cyl", Vector3(0, 0.32, 0), Vector3(1.9, 0.1, 1.9), sky)
			prim(g, "cyl", Vector3(0, 0.7, 0), Vector3(0.25, 1.0, 0.25), Color("d7d7e6"))
			prim(g, "sphere", Vector3(0, 1.3, 0), Vector3(0.6, 0.35, 0.6), sky)
		_:
			prim(g, "box", Vector3(0, 0.25, 0), Vector3.ONE * 0.5, Color("c8bed7"))
	return g
