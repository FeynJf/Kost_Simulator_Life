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
	l.font_size = 64
	l.modulate = color
	l.outline_size = 10
	l.outline_modulate = Color.WHITE
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parent.add_child(l)
	return l

# ---------------- karakter anime ----------------
const SKIN := [Color("ffe0c8"), Color("facdaf"), Color("ebb491"), Color("c8916e")]
const HAIR := [Color("ff8cbe"), Color("6e96ff"), Color("aa78ff"), Color("322846"), Color("82553c"), Color("ffdc78"), Color("78e1be"), Color("ff6e6e")]
const OUTFIT := [Color("ff78af"), Color("7dc3ff"), Color("ffd05f"), Color("78dcbe"), Color("b996ff"), Color("ffa064"), Color("f0f0fa"), Color("5a5a8c")]

## Mengembalikan holder (Node3D ber-skrip Bobber). Wajah menghadap -Z (ke arah kamera).
static func character(parent: Node, seed_v: int, tech := false) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var skin: Color = SKIN[rng.randi() % SKIN.size()]
	var hair: Color = HAIR[rng.randi() % HAIR.size()]
	var outfit: Color = OUTFIT[rng.randi() % OUTFIT.size()]
	if tech:
		outfit = Color("ff9628")
	var holder := Node3D.new()
	holder.set_script(Bobber)
	parent.add_child(holder)
	var b := Node3D.new()
	holder.add_child(b)
	b.rotation.y = PI
	var ink := Color("32234b")
	prim(b, "caps", Vector3(0, 0.6, 0), Vector3(0.55, 0.5, 0.42), outfit, Vector3.ZERO, true)
	prim(b, "sphere", Vector3(-0.14, 0.12, 0), Vector3(0.2, 0.2, 0.3), Color("463760"), Vector3.ZERO, true)
	prim(b, "sphere", Vector3(0.14, 0.12, 0), Vector3(0.2, 0.2, 0.3), Color("463760"), Vector3.ZERO, true)
	prim(b, "sphere", Vector3(-0.33, 0.62, 0), Vector3.ONE * 0.16, skin, Vector3.ZERO, true)
	prim(b, "sphere", Vector3(0.33, 0.62, 0), Vector3.ONE * 0.16, skin, Vector3.ZERO, true)
	prim(b, "sphere", Vector3(0, 1.35, 0), Vector3.ONE * 0.75, skin, Vector3.ZERO, true)
	prim(b, "sphere", Vector3(0, 1.45, -0.06), Vector3(0.82, 0.72, 0.82), hair, Vector3.ZERO, true)
	prim(b, "sphere", Vector3(0, 1.62, 0.2), Vector3(0.8, 0.28, 0.35), hair, Vector3.ZERO, true)
	if rng.randi() % 2 == 0:
		prim(b, "sphere", Vector3(-0.42, 1.2, -0.05), Vector3.ONE * 0.22, hair, Vector3.ZERO, true)
		prim(b, "sphere", Vector3(0.42, 1.2, -0.05), Vector3.ONE * 0.22, hair, Vector3.ZERO, true)
	if tech:
		prim(b, "sphere", Vector3(0, 1.75, 0), Vector3(0.82, 0.4, 0.82), Color("ffdc3c"), Vector3.ZERO, true)
	var face := {}
	face["eye_l"] = prim(b, "sphere", Vector3(-0.13, 1.38, 0.31), Vector3(0.17, 0.22, 0.1), Color.WHITE)
	face["eye_r"] = prim(b, "sphere", Vector3(0.13, 1.38, 0.31), Vector3(0.17, 0.22, 0.1), Color.WHITE)
	for x in [-0.13, 0.13]:
		prim(b, "sphere", Vector3(x, 1.37, 0.355), Vector3(0.11, 0.16, 0.05), ink)
		prim(b, "sphere", Vector3(x + 0.02, 1.42, 0.385), Vector3.ONE * 0.035, Color.WHITE)
	face["brow_l"] = prim(b, "box", Vector3(-0.13, 1.56, 0.29), Vector3(0.13, 0.025, 0.02), ink)
	face["brow_r"] = prim(b, "box", Vector3(0.13, 1.56, 0.29), Vector3(0.13, 0.025, 0.02), ink)
	face["mouth"] = prim(b, "box", Vector3(0, 1.2, 0.335), Vector3(0.1, 0.025, 0.02), Color("be3c50"))
	face["blush_l"] = prim(b, "sphere", Vector3(-0.2, 1.27, 0.3), Vector3(0.1, 0.06, 0.03), Color("ff96af"))
	face["blush_r"] = prim(b, "sphere", Vector3(0.2, 1.27, 0.3), Vector3(0.1, 0.06, 0.03), Color("ff96af"))
	face["sweat"] = prim(b, "sphere", Vector3(0.3, 1.5, 0.22), Vector3(0.08, 0.13, 0.06), Color("78c8ff"))
	face["steam"] = prim(b, "sphere", Vector3(-0.32, 1.72, 0.1), Vector3.ONE * 0.15, Color("ffebeb"))
	holder.set_meta("face", face)
	set_mood(holder, 1)
	return holder

## 0 senang, 1 netral, 2 sedih, 3 marah, 4 kaget
static func set_mood(holder: Node3D, m: int) -> void:
	var f: Dictionary = holder.get_meta("face")
	var brow := 0.0
	var ey := 1.0
	var ms := Vector3(0.1, 0.025, 0.02)
	var my := 1.2
	var sw := false
	var st := false
	var mc := Color("be3c50")
	match m:
		0:
			ms = Vector3(0.17, 0.06, 0.02)
			my = 1.215
			mc = Color("eb5064")
		2:
			brow = 20.0
			ms = Vector3(0.09, 0.03, 0.02)
			my = 1.185
			sw = true
		3:
			brow = -26.0
			ey = 0.72
			ms = Vector3(0.15, 0.03, 0.02)
			st = true
			mc = Color("96283c")
		4:
			ms = Vector3(0.07, 0.1, 0.02)
			ey = 1.3
	f.brow_l.rotation_degrees.z = brow
	f.brow_r.rotation_degrees.z = -brow
	var by := 1.62 if m == 4 else 1.56
	f.brow_l.position.y = by
	f.brow_r.position.y = by
	f.eye_l.scale = Vector3(0.17, 0.22 * ey, 0.1)
	f.eye_r.scale = Vector3(0.17, 0.22 * ey, 0.1)
	f.mouth.scale = ms
	f.mouth.position.y = my
	f.mouth.material_override = Toon.mat(mc)
	f.sweat.visible = sw
	f.steam.visible = st
	var bc := Color("ff465a") if m == 3 else Color("ff96af")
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
