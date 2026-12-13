extends CanvasLayer
## Semua layar 2D: login, pilihan mode, nama kost, HUD, popup, toast, bar pasang dekorasi.

const UIK = preload("res://scripts/uik.gd")
const Svc = preload("res://scripts/svc.gd")
const Sim = preload("res://scripts/sim.gd")
const Phone = preload("res://scripts/phone.gd")
const Icon = preload("res://scripts/icon_draw.gd")

var world: Node3D
var cam: Node3D
var placement: Node
var menu_root: Control
var hud_root: Control
var phone_root: Control
var place_root: Control
var popup_root: Control
var toast_box: VBoxContainer
var phone
var info_l: Label
var money_l: Label
var up_l: Button
var ph_btn: Button
var roof_b: Button
var badge: PanelContainer
var badge_l: Label
var _tick := 0.0
var _money_disp := 0.0
var _money_target := 0

func setup() -> void:
	layer = 10
	menu_root = UIK.layer(self)
	hud_root = UIK.layer(self)
	phone_root = UIK.layer(self)
	place_root = UIK.layer(self)
	popup_root = UIK.layer(self)
	var tl := UIK.layer(self)
	toast_box = VBoxContainer.new()
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_box.add_theme_constant_override("separation", 8)
	UIK.place(toast_box, 0.5, 0.0, 0, 130, 1000, 10)
	tl.add_child(toast_box)
	phone = Phone.new(self, phone_root)
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()
	G.toast.connect(toast)
	G.changed.connect(update_hud)
	placement.active_changed.connect(_on_place_active)
	if G.has_session():
		G.load_profile(G.session_user())
		show_mode()
	else:
		show_auth()

## Area aman (notch / bar sistem) — hanya relevan di HP. UI penting digeser masuk.
func _apply_safe_area() -> void:
	if not OS.has_feature("mobile"):
		return
	var safe := Rect2(DisplayServer.get_display_safe_area())
	var win := Rect2(Rect2i(DisplayServer.window_get_position(), DisplayServer.window_get_size()))
	if win.size.x <= 0.0 or win.size.y <= 0.0:
		return
	var inner := safe.intersection(win)
	var to_ui := get_viewport().get_visible_rect().size / win.size
	for c in [menu_root, hud_root, phone_root, place_root]:
		c.offset_left = (inner.position.x - win.position.x) * to_ui.x
		c.offset_top = (inner.position.y - win.position.y) * to_ui.y
		c.offset_right = -(win.end.x - inner.end.x) * to_ui.x
		c.offset_bottom = -(win.end.y - inner.end.y) * to_ui.y

func _process(d: float) -> void:
	if money_l and is_instance_valid(money_l) and G.running and not G.profile.is_empty():
		_money_target = int(G.profile.money)
		var diff := float(_money_target) - _money_disp
		if absf(diff) > 0.5:
			_money_disp += diff * minf(1.0, d * 8.0) if absf(diff) > 50.0 else diff
			money_l.text = G.rp(int(_money_disp))
	_tick += d
	if _tick < 0.5:
		return
	_tick = 0.0
	update_hud()
	if ph_btn and is_instance_valid(ph_btn):
		ph_btn.visible = not phone.is_open
	if badge and is_instance_valid(badge) and phone.is_open:
		badge.visible = false
	if phone.is_open:
		phone.tick()

# ================= util =================
func toast(msg: String) -> void:
	var p := UIK.panel(toast_box, Color(0.24, 0.17, 0.35, 0.93), 22, false)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := UIK.label(p, msg, 28, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	l.custom_minimum_size = Vector2(900, 0)
	p.pivot_offset = Vector2(450, 30)
	p.scale = Vector2(0.85, 0.85)
	p.modulate.a = 0.0
	var tw := p.create_tween().set_parallel(true)
	tw.tween_property(p, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(p, "modulate:a", 1.0, 0.15)
	get_tree().create_timer(3.5).timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free())

func _bg() -> void:
	var c := ColorRect.new()
	c.color = UIK.BG
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_root.add_child(c)

func _title(big: String, small := "") -> void:
	var v := UIK.vbox(menu_root, 6)
	UIK.place(v, 0.5, 0.0, 0, 50, 1500, 200)
	UIK.label(v, big, 92, UIK.PINK, HORIZONTAL_ALIGNMENT_CENTER, false)
	if small != "":
		UIK.label(v, small, 32, UIK.INK, HORIZONTAL_ALIGNMENT_CENTER, false)

func _center_card(w: float, h: float) -> VBoxContainer:
	var p := UIK.panel(menu_root, Color.WHITE, 36)
	UIK.place(p, 0.5, 0.5, 0, 50, w, h)
	var m := MarginContainer.new()
	for s in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + s, 30)
	p.add_child(m)
	return UIK.vbox(m, 16)

func _wide(p: Node, text: String, color: Color, cb: Callable, dark := false) -> Button:
	return UIK.button(p, text, color, cb, 34, dark, Vector2(0, 90))

func _err(p: Node, e: String) -> void:
	var l := UIK.label(p, e, 26, UIK.RED, HORIZONTAL_ALIGNMENT_CENTER)
	l.custom_minimum_size = Vector2(0, 40)

# ================= Menu 1: login =================
func show_auth(err := "", user := "") -> void:
	UIK.clear(menu_root)
	UIK.clear(hud_root)
	_bg()
	_title("Kost Simulator Life", "Bangun kost impianmu dari rumah kecil sampai besar!")
	var c := _center_card(760, 640)
	UIK.label(c, "Masuk atau Daftar", 40, UIK.INK, HORIZONTAL_ALIGNMENT_CENTER, false)
	var u := UIK.input(c, "Username")
	u.text = user
	var p := UIK.input(c, "Password", true)
	_err(c, err)
	_wide(c, "Masuk", UIK.PINK, func() -> void:
		var e := G.login(u.text, p.text)
		if e == "":
			show_mode()
		else:
			show_auth(e, u.text))
	_wide(c, "Daftar Akun Baru", UIK.MINT, func() -> void:
		var e := G.register(u.text, p.text)
		if e == "":
			show_mode()
		else:
			show_auth(e, u.text), true)

# ================= Menu 2: pilih mode =================
func _mode_card(p: Node, color: Color, title: String, desc: String, btn: String, cb: Callable) -> void:
	var card := UIK.panel(p, Color.WHITE, 30)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var v := UIK.vbox(card, 16)
	var head := UIK.panel(v, color, 24, false)
	head.custom_minimum_size = Vector2(0, 150)
	UIK.label(head, title, 42, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	var d := UIK.label(v, desc, 28)
	d.size_flags_vertical = Control.SIZE_EXPAND_FILL
	d.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	UIK.button(v, btn, color, cb, 36, false, Vector2(0, 100))

func show_mode(err := "") -> void:
	UIK.clear(menu_root)
	UIK.clear(hud_root)
	_bg()
	_title("Halo, %s!" % G.user, "Mau main bagaimana hari ini?")
	var row := UIK.hbox(menu_root, 30)
	UIK.place(row, 0.5, 0.5, 0, 60, 1740, 600)
	var has := G.kost() != null
	var desc := "Lanjutkan kost \"%s\" (level %d)." % [G.profile.kost.name, G.profile.kost.level] if has else "Mulai dari rumah kecil, kumpulkan uang, lalu upgrade jadi kost besar!"
	_mode_card(row, UIK.PINK, "Buat Kost Sendiri", desc, "Lanjutkan" if has else "Mulai", start_solo)
	_mode_card(row, UIK.SKY, "Mampir ke Kost Teman", "Lihat dan beri suka kost milik temanmu.\n\nSegera hadir: butuh internet dan server online.", "Segera hadir", func() -> void: toast("Mode online menyusul di update berikutnya"))
	_mode_card(row, UIK.MINT, "Co-op Kost", "Bangun satu kost bersama temanmu.\n\nSegera hadir: butuh internet dan server online.", "Segera hadir", func() -> void: toast("Mode online menyusul di update berikutnya"))
	var lo := UIK.button(menu_root, "Logout", UIK.PINK_SOFT, func() -> void:
		G.logout()
		show_auth(), 30, true, Vector2(260, 76))
	UIK.place(lo, 0.5, 1.0, 0, -40, 260, 76)
	if err != "":
		var e := UIK.label(menu_root, err, 28, UIK.RED, HORIZONTAL_ALIGNMENT_CENTER)
		UIK.place(e, 0.5, 1.0, 0, -140, 1400, 50)

# ================= Menu 3: nama kost =================
func show_name() -> void:
	UIK.clear(menu_root)
	_bg()
	_title("Beri Nama Kost", "Kost kecilmu akan langsung dibuat otomatis")
	var c := _center_card(760, 520)
	UIK.label(c, "Nama kost kamu", 38, UIK.INK, HORIZONTAL_ALIGNMENT_CENTER, false)
	var f := UIK.input(c, "Contoh: Kost Sakura")
	f.max_length = 24
	_wide(c, "Buat Kost!", UIK.PINK, func() -> void:
		var n := f.text.strip_edges()
		if n.length() < 2:
			toast("Nama kost minimal 2 huruf")
			return
		Svc.create_kost(n)
		enter_game())
	_wide(c, "Kembali", UIK.PINK_SOFT, func() -> void: show_mode(), true)

func start_solo() -> void:
	if G.kost() == null:
		show_name()
	else:
		enter_game()

func enter_game() -> void:
	UIK.clear(menu_root)
	world.show_kost(G.profile.kost)
	G.running = true
	cam.focus(Vector3(0, 0, -1))
	build_hud()
	if G.profile.kost.pending:
		show_expand_choice()

func exit_to_menu() -> void:
	placement.cancel()
	phone.close()
	close_popup()
	G.save()
	G.running = false
	world.clear()
	UIK.clear(hud_root)
	show_mode()

# ================= HUD =================
func build_hud() -> void:
	UIK.clear(hud_root)
	var info := UIK.panel(hud_root, Color(1, 1, 1, 0.93), 26)
	UIK.place(info, 0, 0, 24, 24, 640, 140)
	info_l = UIK.label(info, "", 28)
	var money := UIK.panel(hud_root, Color(1, 1, 1, 0.93), 26)
	UIK.place(money, 0, 0, 24, 176, 640, 90)
	money_l = UIK.label(money, "", 36, UIK.INK, HORIZONTAL_ALIGNMENT_CENTER)
	var menu := UIK.button(hud_root, "Menu", UIK.LILAC, show_game_menu, 32, false, Vector2(200, 80))
	UIK.place(menu, 0.5, 0, 0, 24, 200, 80)
	up_l = UIK.button(hud_root, "", UIK.SUN, on_upgrade, 30, true, Vector2(480, 120))
	UIK.place(up_l, 0, 1, 24, -24, 480, 120)
	var ph := UIK.button(hud_root, "", UIK.PINK, func() -> void: phone.toggle(), 44, false, Vector2(150, 150))
	UIK.place(ph, 1, 1, -24, -24, 150, 150)
	Icon.make(ph, "phone", Color.WHITE)
	ph_btn = ph
	badge = UIK.panel(hud_root, UIK.RED, 28, false)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIK.place(badge, 1, 1, -24, -150, 56, 56)
	badge_l = UIK.label(badge, "0", 26, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, false)
	roof_b = UIK.button(hud_root, "", UIK.SKY, func() -> void:
		world.set_roof(not world.roof_on)
		roof_b.text = "Atap: ON" if world.roof_on else "Atap: OFF", 30, false, Vector2(260, 90))
	roof_b.text = "Atap: ON" if world.roof_on else "Atap: OFF"
	UIK.place(roof_b, 0.5, 1, 0, -24, 260, 90)
	_money_disp = float(G.profile.money)
	money_l.text = G.rp(int(_money_disp))
	update_hud()

func update_hud() -> void:
	if not G.running or G.kost() == null or info_l == null or not is_instance_valid(info_l):
		return
	var k: Dictionary = G.profile.kost
	var p: Dictionary = G.profile
	info_l.text = "%s  (Level %d)\nRating %.1f/5  |  Suka %d\nHari %d  %02d:00" % [k.name, k.level, float(k.rating), k.likes, p.day, G.hour()]
	var c := Svc.next_cost()
	up_l.text = "Pilih perluasan!" if k.pending else ("Level Maksimal" if c < 0 else "Upgrade  %s" % G.rp(c))
	var unread := maxi(0, p.inbox.size() - int(p.read))
	badge.visible = unread > 0
	badge_l.text = "9+" if unread > 9 else str(unread)

# ================= popup =================
func close_popup() -> void:
	UIK.clear(popup_root)

func _popup(w: float, h: float) -> VBoxContainer:
	UIK.clear(popup_root)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	popup_root.add_child(dim)
	var p := UIK.panel(popup_root, Color.WHITE, 36)
	UIK.place(p, 0.5, 0.5, 0, 0, w, h)
	var m := MarginContainer.new()
	for s in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + s, 30)
	p.add_child(m)
	return UIK.vbox(m, 16)

func on_upgrade() -> void:
	var k: Dictionary = G.profile.kost
	if k.pending:
		show_expand_choice()
		return
	var c := Svc.next_cost()
	if c < 0:
		toast("Kost sudah level maksimal")
		return
	var v := _popup(780, 460)
	UIK.label(v, "Upgrade ke Level %d?" % (int(k.level) + 1), 44, UIK.PINK, HORIZONTAL_ALIGNMENT_CENTER, false)
	var b := UIK.label(v, "Biaya %s. Dapat 1 kamar baru, lalu pilih perluas tanah atau rumah." % G.rp(c), 30, UIK.INK, HORIZONTAL_ALIGNMENT_CENTER)
	b.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var row := UIK.hbox(v, 20)
	var no := UIK.button(row, "Batal", UIK.PINK_SOFT, close_popup, 34, true, Vector2(0, 100))
	no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var yes := UIK.button(row, "Ya", UIK.PINK, func() -> void:
		close_popup()
		var e := Svc.try_upgrade()
		if e != "":
			toast(e)
		else:
			toast("Upgrade berhasil!")
			show_expand_choice(), 34, false, Vector2(0, 100))
	yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func show_expand_choice() -> void:
	var v := _popup(900, 560)
	UIK.label(v, "Upgrade berhasil! Mau perluas apa?", 42, UIK.PINK, HORIZONTAL_ALIGNMENT_CENTER)
	var d := UIK.label(v, "Perluas Tanah = lahan makin luas untuk taman dan dekorasi.\nPerluas Rumah = rumah melebar, dapat +2 kamar baru.", 30, UIK.INK, HORIZONTAL_ALIGNMENT_CENTER)
	d.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_wide(v, "Perluas Tanah", UIK.MINT, func() -> void:
		Svc.choose_expand(true)
		close_popup()
		toast("Tanah kost diperluas!"), true)
	_wide(v, "Perluas Rumah (+2 kamar)", UIK.SKY, func() -> void:
		Svc.choose_expand(false)
		close_popup()
		toast("Rumah kost diperluas!"), true)

func show_game_menu() -> void:
	var v := _popup(700, 520)
	UIK.label(v, "Menu", 46, UIK.PINK, HORIZONTAL_ALIGNMENT_CENTER, false)
	_wide(v, "Lanjut Main", UIK.MINT, close_popup, true)
	_wide(v, "Simpan & Keluar ke Menu", UIK.SKY, func() -> void:
		close_popup()
		exit_to_menu(), true)
	_wide(v, "Logout", UIK.PINK_SOFT, func() -> void:
		close_popup()
		exit_to_menu()
		G.logout()
		show_auth(), true)

# ================= pasang dekorasi =================
func begin_place(id: String) -> void:
	phone.close()
	placement.begin(id)

func _on_place_active(on: bool) -> void:
	UIK.clear(place_root)
	if not on:
		return
	var row := UIK.hbox(place_root, 16)
	UIK.place(row, 0.5, 1.0, 0, -130, 820, 110)
	UIK.button(row, "Putar", UIK.SKY, func() -> void: placement.rotate_item(), 34, false, Vector2(0, 110)).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIK.button(row, "Taruh di sini", UIK.MINT, func() -> void: placement.confirm(), 34, true, Vector2(0, 110)).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIK.button(row, "Batal", UIK.RED, func() -> void: placement.cancel(), 34, false, Vector2(0, 110)).size_flags_horizontal = Control.SIZE_EXPAND_FILL
