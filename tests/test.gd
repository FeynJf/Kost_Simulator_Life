extends Node
const Svc = preload("res://scripts/svc.gd")
const Catalog = preload("res://scripts/catalog.gd")
const Sim = preload("res://scripts/sim.gd")

func check(c: bool, msg: String) -> void:
	if not c:
		push_error("GAGAL: " + msg)
		print("GAGAL: ", msg)
		get_tree().quit(1)
	else:
		print("ok: ", msg)

func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func _ready() -> void:
	for f in ["accounts.dat", "settings.dat", "profile_tester.dat"]:
		DirAccess.remove_absolute("user://" + f)
	G.settings = {}
	var main = load("res://main.tscn").instantiate()
	add_child(main)
	await frames(2)
	var s = main.screens
	check(G.register("tester", "abcd") == "", "daftar akun")
	check(G.register("tester", "abcd") != "", "username ganda ditolak")
	check(G.login("tester", "salah") != "", "password salah ditolak")
	check(G.login("tester", "abcd") == "", "login benar")
	s.show_mode()
	s.start_solo()
	await frames(2)
	Svc.create_kost("Kost Tes")
	s.enter_game()
	await frames(3)
	check(main.world.root != null, "dunia 3D terbangun")
	G.profile.money = 80000000
	check(Svc.try_upgrade() == "", "upgrade level 2")
	check(Svc.try_upgrade() != "", "upgrade ditolak saat belum pilih perluasan")
	Svc.choose_expand(false)
	check(G.profile.kost.rooms.size() == 4, "rumah diperluas +2 kamar (4 kamar)")
	check(Svc.try_upgrade() == "", "upgrade level 3")
	Svc.choose_expand(true)
	await frames(3)
	# beli & pasang semua dekorasi
	for it in Catalog.ITEMS:
		var e: String = Svc.buy(it.id)
		if e != "":
			G.profile.money += 5000000
			e = Svc.buy(it.id)
		check(e == "", "beli " + it.id)
	var n0: int = G.profile.kost.items.size()
	for it in Catalog.ITEMS:
		main.placement.begin(it.id)
		main.placement.pos = Vector3(randf_range(-5, 5), 0, randf_range(-6, 6))
		main.placement.rotate_item()
		main.placement.confirm()
	check(G.profile.kost.items.size() == n0 + Catalog.ITEMS.size(), "semua dekorasi terpasang")
	check(not main.placement.is_active(), "mode pasang selesai")
	await frames(3)
	# internet
	var plan: Dictionary = Catalog.plans()[0]
	check(Svc.subscribe(plan) == "", "daftar internet")
	await frames(2)
	check(G.profile.kost.installing.on, "teknisi sedang memasang")
	G._process(50.0)
	check(not G.profile.kost.installing.on and G.profile.kost.net.provider == "XL One", "wifi terpasang")
	check(Svc.upgrade_speed(Catalog.plans()[1]) == "", "upgrade kecepatan")
	check(Svc.post(1) > 0, "posting toktok")
	check(Svc.post(0) < 0, "posting kedua di hari yang sama ditolak")
	# simulasi 150 hari
	G.profile.money = 100000000
	var rooms_taken := 0
	for d in 150:
		G.profile.day += 1
		G.new_day.emit()
		for r in G.profile.kost.rooms:
			if r.occ:
				rooms_taken += 1
	print("kamar terisi (akumulasi hari): ", rooms_taken, " rating: ", G.profile.kost.rating, " pesan: ", G.profile.inbox.size(), " uang: ", G.profile.money)
	check(rooms_taken > 0, "penghuni datang")
	check(G.profile.inbox.size() > 0, "ada pesan dari penghuni")
	await frames(3)
	# HP
	for a in ["Shop", "Internet", "Toktok"]:
		G.profile.apps.append(a)
	s.phone.open()
	await frames(2)
	for a in ["home", "store", "shop", "internet", "toktok", "apply"]:
		s.phone.go(a, "in" if a == "shop" else "info")
		await frames(1)
	for t in ["out", "inv"]:
		s.phone.go("shop", t)
	for t in ["price", "msg", "info"]:
		s.phone.go("apply", t)
	s.phone.tick()
	s.phone.close()
	# HUD & popup
	s.update_hud()
	s.show_game_menu()
	s.on_upgrade()
	s.show_expand_choice()
	s.close_popup()
	# simpan & muat
	var m: int = G.profile.money
	G.save()
	G.load_profile("tester")
	check(int(G.profile.money) == m, "data tersimpan dan terbaca ulang")
	check(G.has_session(), "sesi login tersimpan (tanpa login ulang)")
	s.exit_to_menu()
	await frames(2)
	G.logout()
	check(not G.has_session(), "logout menghapus sesi")
	print("SEMUA TES LULUS")
	get_tree().quit(0)
