extends RefCounted
## Aksi permainan: buat kost, upgrade, beli, internet, posting, harga.

const Catalog = preload("res://scripts/catalog.gd")
const Sim = preload("res://scripts/sim.gd")
const INSTALL_SECONDS := 45.0
const STORE_APPS := ["Shop", "Internet", "Toktok"]

static func create_kost(kname: String) -> void:
	var k := {
		"name": kname, "level": 1, "land": 1, "house": 1, "pending": false,
		"rooms": [], "items": [], "rating": 3.0, "likes": 0, "avatar": 0,
		"net": {"provider": "", "mbps": 0, "monthly": 0},
		"installing": {"on": false, "provider": "", "mbps": 0, "monthly": 0, "left": 0.0},
		"posts": [], "last_post": 0,
	}
	k.rooms.append(new_room(1))
	G.profile.kost = k
	G.save()

static func new_room(id: int) -> Dictionary:
	return {"id": id, "occ": false, "name": "", "seed": 0, "mood": 1, "period": 30, "left": 0, "since": 0,
		"pd": 60000, "pw": 350000, "pm": 1000000}

static func next_cost() -> int:
	var l: int = int(G.profile.kost.level) - 1
	return int(Catalog.UPGRADE_COST[l]) if l < Catalog.UPGRADE_COST.size() else -1

static func try_upgrade() -> String:
	var k: Dictionary = G.profile.kost
	var c := next_cost()
	if c < 0:
		return "Kost sudah level maksimal"
	if k.pending:
		return "Pilih dulu: perluas tanah atau rumah"
	if not G.spend(c):
		return "Uang belum cukup (butuh %s)" % G.rp(c)
	k.level = int(k.level) + 1
	k.pending = true
	k.rooms.append(new_room(k.rooms.size() + 1))
	G.save()
	G.celebrate.emit()
	return ""

static func choose_expand(land: bool) -> void:
	var k: Dictionary = G.profile.kost
	if not k.pending:
		return
	if land:
		k.land = int(k.land) + 1
	else:
		k.house = int(k.house) + 1
		for i in 2:
			k.rooms.append(new_room(k.rooms.size() + 1))
	k.pending = false
	G.save()
	G.celebrate.emit()

static func buy(id: String) -> String:
	var it := Catalog.find(id)
	if it.is_empty():
		return "Item tidak ditemukan"
	if not G.spend(int(it.price)):
		return "Uang tidak cukup"
	G.profile.owned.append(id)
	G.save()
	return ""

static func take_item(id: String) -> bool:
	var i: int = G.profile.owned.find(id)
	if i < 0:
		return false
	G.profile.owned.remove_at(i)
	G.save()
	return true

static func subscribe(p: Dictionary) -> String:
	var k: Dictionary = G.profile.kost
	if k.installing.on:
		return "Teknisi sedang bekerja"
	if not G.spend(int(p.install) + int(p.monthly)):
		return "Uang tidak cukup (biaya pasang + bulan pertama)"
	k.installing = {"on": true, "provider": p.provider, "mbps": p.mbps, "monthly": p.monthly, "left": INSTALL_SECONDS}
	G.save()
	return ""

static func upgrade_speed(p: Dictionary) -> String:
	var k: Dictionary = G.profile.kost
	if p.provider != k.net.provider or int(p.mbps) <= int(k.net.mbps):
		return "Paket tidak valid"
	if not G.spend(int(p.monthly)):
		return "Uang tidak cukup"
	k.net = {"provider": p.provider, "mbps": p.mbps, "monthly": p.monthly}
	G.save()
	return ""

## mengembalikan jumlah suka, atau -1 jika sudah posting hari ini
static func post(kind: int) -> int:
	var k: Dictionary = G.profile.kost
	if int(k.last_post) >= int(G.profile.day):
		return -1
	var q := float(k.rating) * (1.0 + Sim.decor_value(k) / 2000000.0) * (1.1 if Sim.has_net(k) else 0.8)
	var boost := 1.4 if kind == 1 else 1.0
	var n := maxi(3, roundi(randf_range(8.0, 30.0) * q * boost))
	var cap := ["Tur kamar kost", "Promo diskon sewa!", "Halaman kost cantik"]
	k.likes = int(k.likes) + n
	k.last_post = G.profile.day
	k.posts.insert(0, "Hari %d - %s  (+%d suka)" % [G.profile.day, cap[kind], n])
	if k.posts.size() > 20:
		k.posts.pop_back()
	G.save()
	return n
