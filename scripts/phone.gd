extends RefCounted
## Handphone bergaya anime: Home, App Store, Shop, Internet, Toktok, Kost Apply.

const UIK = preload("res://scripts/uik.gd")
const Catalog = preload("res://scripts/catalog.gd")
const Svc = preload("res://scripts/svc.gd")
const Sim = preload("res://scripts/sim.gd")
const Icon = preload("res://scripts/icon_draw.gd")
const Deco = preload("res://scripts/phone_deco.gd")
const MOOD_NAME := ["Senang", "Netral", "Sedih", "Marah", "Kaget"]
const AVATAR := [Color("ff78af"), Color("7dc3ff"), Color("78dcbe"), Color("ffd05f"), Color("b996ff"), Color("ff5f6e")]

var screens: Node
var root: Control
var body: VBoxContainer
var header: HBoxContainer
var time_l: Label
var wifi_l: Label
var app := "home"
var tab := "in"
var is_open := false
var sig := ""

func _init(s: Node, r: Control) -> void:
	screens = s
	root = r

func toggle() -> void:
	if is_open:
		close()
	else:
		open()

func open() -> void:
	is_open = true
	app = "home"
	_build()

func close() -> void:
	is_open = false
	UIK.clear(root)

func _build() -> void:
	UIK.clear(root)
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(holder)
	UIK.place(holder, 1.0, 1.0, -28, -22, 640, 960)
	var deco := Control.new()
	deco.set_script(Deco)
	deco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deco.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.add_child(deco)
	var frame := UIK.panel(holder, Color("ff8fc0"), 78, true)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var m1 := MarginContainer.new()
	for k in ["left", "right", "top", "bottom"]:
		m1.add_theme_constant_override("margin_" + k, 14)
	frame.add_child(m1)
	var bezel := UIK.panel(m1, Color("fffafc"), 64, false)
	var m2 := MarginContainer.new()
	for k in ["left", "right", "top", "bottom"]:
		m2.add_theme_constant_override("margin_" + k, 10)
	bezel.add_child(m2)
	var inner := UIK.panel(m2, Color("fff0f7"), 54, false)
	inner.add_theme_stylebox_override("panel", UIK.box(Color("fff0f7"), 54))
	var notch := UIK.panel(holder, Color("3e2c58"), 8, false)
	UIK.place(notch, 0.5, 0.0, 0, 30, 120, 16)
	notch.custom_minimum_size = Vector2(120, 16)
	var v := UIK.vbox(inner, 8)
	var st := UIK.hbox(v, 8)
	time_l = UIK.label(st, "", 26, UIK.INK, HORIZONTAL_ALIGNMENT_LEFT, false)
	UIK.flex(time_l)
	wifi_l = UIK.label(st, "", 24, UIK.PINK, HORIZONTAL_ALIGNMENT_RIGHT, false)
	var bat := Control.new()
	bat.custom_minimum_size = Vector2(44, 30)
	st.add_child(bat)
	Icon.make(bat, "battery", UIK.INK)
	header = UIK.hbox(v, 8)
	header.custom_minimum_size = Vector2(0, 84)
	body = UIK.vbox(v, 8)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	render()
	holder.pivot_offset = Vector2(640, 960)
	holder.scale = Vector2(0.55, 0.55)
	holder.modulate.a = 0.0
	var tw := holder.create_tween().set_parallel(true)
	tw.tween_property(holder, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(holder, "modulate:a", 1.0, 0.2)

func tick() -> void:
	if time_l == null or G.kost() == null:
		return
	_status()
	var k: Dictionary = G.profile.kost
	var s := "%s%s%d" % [str(k.installing.on), k.net.provider, k.net.mbps]
	if app == "internet" and s != sig:
		sig = s
		render()

func _status() -> void:
	var k: Dictionary = G.profile.kost
	time_l.text = "Hari %d  %02d:00" % [G.profile.day, G.hour()]
	wifi_l.text = "WiFi: memasang..." if k.installing.on else ("WiFi %d Mbps" % k.net.mbps if Sim.has_net(k) else "Tanpa WiFi")

func go(a: String, t := "") -> void:
	app = a
	if t != "":
		tab = t
	render()

func _header(title: String) -> void:
	UIK.clear(header)
	var home := app == "home"
	var cb := func() -> void:
		if home:
			close()
		else:
			go("home")
	var b := UIK.button(header, "Tutup" if home else "<", UIK.PINK_SOFT, cb, 28, true, Vector2(120 if home else 76, 64))
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var t := UIK.panel(header, UIK.PINK, 30, false)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UIK.label(t, title, 38, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, false)
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(20, 0)
	header.add_child(sp)

func render() -> void:
	UIK.clear(body)
	_status()
	var k: Dictionary = G.profile.kost
	match app:
		"store":
			_header("App Store")
			_store()
		"shop":
			_header("Shop")
			_shop()
		"internet":
			_header("Internet")
			sig = "%s%s%d" % [str(k.installing.on), k.net.provider, k.net.mbps]
			_internet()
		"toktok":
			_header("Toktok")
			_toktok()
		"apply":
			_header("Kost Apply")
			_apply()
		_:
			_header("Handphone")
			_home()

func _note(p: Node, s: String, size := 26, color := UIK.INK) -> Label:
	return UIK.label(p, s, size, color)

func _tabs(p: Node, ids: Array, names: Array) -> void:
	var row := UIK.hbox(p, 8)
	for i in ids.size():
		var id: String = ids[i]
		var b := UIK.button(row, names[i], UIK.PINK if tab == id else UIK.PINK_SOFT, func() -> void: go(app, id), 24, tab != id, Vector2(0, 64))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _act(row: Node, text: String, color: Color, cb: Callable, w := 150) -> Button:
	var b := UIK.button(row, text, color, cb, 24, color != UIK.PINK and color != UIK.RED, Vector2(w, 64))
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return b

# ---------- Home ----------
func _home() -> void:
	var k: Dictionary = G.profile.kost
	var wid := UIK.panel(body, Color.WHITE, 34, false)
	var hb := UIK.hbox(wid, 12)
	var left := UIK.vbox(hb, 2)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIK.label(left, "%02d:00" % G.hour(), 64, UIK.PINK, HORIZONTAL_ALIGNMENT_LEFT, false)
	UIK.label(left, "Hari %d" % G.profile.day, 28, UIK.INK, HORIZONTAL_ALIGNMENT_LEFT, false)
	UIK.label(left, G.rp(int(G.profile.money)), 30, UIK.INK, HORIZONTAL_ALIGNMENT_LEFT, false)
	var cat := Control.new()
	cat.custom_minimum_size = Vector2(140, 120)
	hb.add_child(cat)
	Icon.make(cat, "cat", Color("ffe7f1"))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 26)
	grid.add_theme_constant_override("v_separation", 22)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	body.add_child(grid)
	var apps: Array = G.profile.apps
	_icon(grid, "store", "App Store", "store", UIK.SKY)
	if apps.has("Shop"):
		_icon(grid, "shop", "Shop", "shop", UIK.SUN)
	if apps.has("Internet"):
		_icon(grid, "internet", "Internet", "internet", UIK.MINT)
	if apps.has("Toktok"):
		_icon(grid, "toktok", "Toktok", "toktok", UIK.INK)
	_icon(grid, "apply", "Kost Apply", "apply", UIK.PINK)
	var hint := UIK.label(body, "Pasang aplikasi lewat App Store", 22, Color(0.5, 0.4, 0.65), HORIZONTAL_ALIGNMENT_CENTER)
	hint.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hint.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM

func _icon(grid: Node, id: String, label_text: String, glyph: String, color: Color) -> void:
	var v := UIK.vbox(grid, 6)
	var cb := func() -> void: go(id, "in" if id == "shop" else "info")
	var b := UIK.button(v, "", color, cb, 24, true, Vector2(150, 150))
	var sb := UIK.box(color, 44, true)
	for st in ["normal", "hover"]:
		b.add_theme_stylebox_override(st, sb)
	b.add_theme_stylebox_override("pressed", UIK.box(color.darkened(0.15), 44, false))
	Icon.make(b, glyph, Color.WHITE if color != UIK.SUN else Color("fffbe8"), color)
	var l := UIK.label(v, label_text, 24, UIK.INK, HORIZONTAL_ALIGNMENT_CENTER, false)
	l.custom_minimum_size = Vector2(150, 0)

# ---------- App Store ----------
func _store() -> void:
	var list := UIK.scroll(body)
	var desc := ["Beli bahan dekorasi kost", "Pasang WiFi di kost", "Promosikan kostmu"]
	for i in Svc.STORE_APPS.size():
		var a: String = Svc.STORE_APPS[i]
		var inst: bool = G.profile.apps.has(a)
		var row := UIK.card_row(list, 110)
		UIK.flex(UIK.label(row, "%s\n%s" % [a, desc[i]], 26))
		_act(row, "Terpasang" if inst else "Pasang", UIK.GREY if inst else UIK.MINT, func() -> void:
			if inst:
				return
			G.profile.apps.append(a)
			G.save()
			G.say("%s terpasang di HP" % a)
			render())

# ---------- Shop ----------
func _shop() -> void:
	var list := UIK.scroll(body)
	_note(list, "Saldo: %s" % G.rp(int(G.profile.money)), 30, UIK.PINK)
	_tabs(list, ["in", "out", "inv"], ["Dalam", "Luar", "Punya"])
	if tab == "inv":
		var counts := {}
		for id in G.profile.owned:
			counts[id] = int(counts.get(id, 0)) + 1
		if counts.is_empty():
			_note(list, "Belum punya barang. Beli dulu di tab Dalam / Luar.")
		for id in counts.keys():
			var it := Catalog.find(str(id))
			var row := UIK.card_row(list, 96)
			UIK.flex(UIK.label(row, "%s  x%d" % [it.label, counts[id]], 26))
			var iid: String = id
			_act(row, "Pasang", UIK.SKY, func() -> void: screens.begin_place(iid))
		return
	for it in Catalog.ITEMS:
		if bool(it.out) != (tab == "out"):
			continue
		var row := UIK.card_row(list, 96)
		UIK.flex(UIK.label(row, "%s\n%s" % [it.label, G.rp(int(it.price))], 26))
		var can: bool = int(G.profile.money) >= int(it.price)
		var iid: String = it.id
		var lbl: String = it.label
		_act(row, "Beli", UIK.MINT if can else UIK.GREY, func() -> void:
			var e := Svc.buy(iid)
			G.say(e if e != "" else "%s dibeli! Pasang lewat tab Punya" % lbl)
			render())

# ---------- Internet ----------
func _internet() -> void:
	var list := UIK.scroll(body)
	var k: Dictionary = G.profile.kost
	var plans := Catalog.plans()
	if k.installing.on:
		_note(list, "Teknisi %s sedang memasang WiFi %d Mbps di kostmu..." % [k.installing.provider, k.installing.mbps], 28, UIK.PINK)
		_note(list, "Lihat teknisi yang datang di halaman kost. Sisa waktu: %d detik." % ceili(float(k.installing.left)))
		return
	if not Sim.has_net(k):
		_note(list, "Kost kamu belum punya WiFi. Pilih provider dan kecepatan:")
		var last := ""
		for p in plans:
			if p.provider != last:
				last = p.provider
				_note(list, str(p.provider), 32, UIK.PINK)
			var row := UIK.card_row(list, 96)
			UIK.flex(UIK.label(row, "%d Mbps\n%s/bln + pasang %s" % [p.mbps, G.rp(int(p.monthly)), G.rp(int(p.install))], 22))
			var pl: Dictionary = p
			_act(row, "Daftar", UIK.MINT, func() -> void:
				var e := Svc.subscribe(pl)
				G.say(e if e != "" else "Teknisi %s dalam perjalanan!" % pl.provider)
				render(), 130)
		return
	_note(list, "Terhubung ke %s" % k.net.provider, 34, UIK.PINK)
	_note(list, "Kecepatan: %d Mbps\nTagihan: %s tiap 30 hari (otomatis dari saldo)" % [k.net.mbps, G.rp(int(k.net.monthly))])
	_note(list, "Upgrade kecepatan", 30)
	var any := false
	for p in plans:
		if p.provider != k.net.provider or int(p.mbps) <= int(k.net.mbps):
			continue
		any = true
		var row := UIK.card_row(list, 96)
		UIK.flex(UIK.label(row, "%d Mbps\n%s/bln" % [p.mbps, G.rp(int(p.monthly))], 24))
		var pl: Dictionary = p
		_act(row, "Upgrade", UIK.SKY, func() -> void:
			var e := Svc.upgrade_speed(pl)
			G.say(e if e != "" else "Kecepatan naik ke %d Mbps" % pl.mbps)
			render())
	if not any:
		_note(list, "Sudah paket tertinggi!")

# ---------- Toktok ----------
func _toktok() -> void:
	var list := UIK.scroll(body)
	var k: Dictionary = G.profile.kost
	_note(list, "Total suka kost: %d\nPosting kostmu supaya makin banyak yang mau ngekos!" % k.likes, 26, UIK.PINK)
	var done: bool = int(k.last_post) >= int(G.profile.day)
	if done:
		_note(list, "Kamu sudah posting hari ini. Tunggu hari berikutnya ya.")
	var names := ["Tur kamar kost", "Promo diskon sewa", "Halaman kost cantik"]
	for i in 3:
		var kind := i
		var row := UIK.card_row(list, 90)
		UIK.flex(UIK.label(row, names[i], 26))
		_act(row, "Posting", UIK.GREY if done else UIK.PINK, func() -> void:
			var n := Svc.post(kind)
			G.say("Sudah posting hari ini" if n < 0 else "Postinganmu viral! +%d suka" % n)
			render())
	_note(list, "Postingan kamu", 30)
	if k.posts.size() == 0:
		_note(list, "Belum ada postingan.")
	for p in k.posts:
		var row := UIK.card_row(list, 80)
		UIK.flex(UIK.label(row, str(p), 22))

# ---------- Kost Apply ----------
func _apply() -> void:
	var list := UIK.scroll(body)
	var k: Dictionary = G.profile.kost
	var top := UIK.card_row(list, 140)
	var av := UIK.panel(top, AVATAR[int(k.avatar) % AVATAR.size()], 50, false)
	av.custom_minimum_size = Vector2(100, 100)
	av.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UIK.label(av, str(k.name).substr(0, 1).to_upper(), 52, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, false)
	UIK.flex(UIK.label(top, "%s\nLevel %d" % [k.name, k.level], 28))
	_act(top, "Ganti Foto", UIK.PINK_SOFT, func() -> void:
		k.avatar = (int(k.avatar) + 1) % AVATAR.size()
		G.save()
		render(), 150)
	_tabs(list, ["info", "price", "msg"], ["Ringkasan", "Harga", "Pesan"])
	if tab == "info":
		var vac := 0
		for r in k.rooms:
			if not r.occ:
				vac += 1
		var net := "%s %d Mbps" % [k.net.provider, k.net.mbps] if Sim.has_net(k) else "belum ada"
		_note(list, "Kamar kosong: %d dari %d\nSuka: %d\nRating: %.1f / 5\nWiFi: %s\nHarga wajar per bulan: %s" % [vac, k.rooms.size(), k.likes, float(k.rating), net, G.rp(Sim.fair_monthly(k))], 28)
	elif tab == "price":
		for r in k.rooms:
			var room: Dictionary = r
			_note(list, "Kamar %d - %s" % [r.id, ("dihuni " + str(r.name)) if r.occ else "kosong"], 26, UIK.PINK)
			_price_row(list, "Per hari", room, "pd", 5000)
			_price_row(list, "Per minggu", room, "pw", 25000)
			_price_row(list, "Per bulan", room, "pm", 100000)
	else:
		G.profile.read = G.profile.inbox.size()
		G.save_quiet()
		if G.profile.inbox.size() == 0:
			_note(list, "Belum ada pesan. Penghuni akan mengirim saran dan komentar di sini.")
		for i in range(G.profile.inbox.size() - 1, -1, -1):
			var m: Dictionary = G.profile.inbox[i]
			var mi := clampi(int(m.mood), 0, 4)
			var p := UIK.panel(list, Color.WHITE, 20, false)
			var v := UIK.vbox(p, 4)
			UIK.label(v, "%s  (hari %d)  [%s]" % [m.from, m.day, MOOD_NAME[mi]], 22, UIK.RED if mi == 3 else UIK.PINK)
			UIK.label(v, str(m.text), 24)

func _price_row(list: Node, label_text: String, room: Dictionary, key: String, step: int) -> void:
	var row := UIK.card_row(list, 76)
	UIK.flex(UIK.label(row, label_text, 24))
	var val := UIK.label(row, G.rp(int(room[key])), 22, UIK.INK, HORIZONTAL_ALIGNMENT_CENTER, false)
	val.custom_minimum_size = Vector2(190, 0)
	row.move_child(val, 1)
	var minus := _act(row, "-", UIK.PINK_SOFT, func() -> void:
		room[key] = maxi(step, int(room[key]) - step)
		val.text = G.rp(int(room[key]))
		G.save_quiet(), 64)
	row.move_child(minus, 1)
	_act(row, "+", UIK.MINT, func() -> void:
		room[key] = int(room[key]) + step
		val.text = G.rp(int(room[key]))
		G.save_quiet(), 64)
