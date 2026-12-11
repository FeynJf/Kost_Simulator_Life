extends Node
## Simulasi penghuni: datang, bayar sewa, menilai kost, mengirim saran lewat chat.

const Catalog = preload("res://scripts/catalog.gd")
const NAMES := ["Rina", "Budi", "Sari", "Andi", "Mika", "Dewi", "Raka", "Nadia", "Fajar", "Putri", "Yuki", "Hana", "Dimas", "Lia", "Bayu", "Citra"]

func _ready() -> void:
	G.new_day.connect(_on_new_day)

# ---------- penilaian ----------
static func decor_value(k: Dictionary) -> int:
	var s := 0
	for it in k.items:
		var c := Catalog.find(str(it.id))
		if not c.is_empty():
			s += int(c.price)
	return s

static func fair_monthly(k: Dictionary) -> int:
	return 600000 + int(k.level) * 350000 + int(decor_value(k) / 15.0)

static func has_net(k: Dictionary) -> bool:
	return str(k.net.provider) != ""

static func attractiveness(k: Dictionary) -> float:
	var a: float = clampf(float(k.rating), 1.0, 5.0) / 3.0
	a *= 1.0 + int(k.likes) / 300.0
	a *= 1.25 if has_net(k) else 0.7
	return a * clampf(decor_value(k) / (int(k.level) * 600000.0 + 1.0), 0.6, 1.6)

## mengembalikan mood: 0 senang, 1 netral, 2 sedih, 3 marah
static func evaluate(k: Dictionary, r: Dictionary, issues: Array) -> int:
	if not has_net(k):
		issues.append("Belum ada WiFi, aku butuh internet buat kerja dan kuliah!")
	elif int(k.net.mbps) < 100 and int(k.level) >= 3:
		issues.append("WiFi-nya lemot buat kost segede ini, tolong upgrade speed-nya.")
	if int(r.pm) > fair_monthly(k) * 1.4:
		issues.append("Harga sewanya kemahalan buat fasilitas segini.")
	if decor_value(k) < int(k.level) * 400000:
		issues.append("Kostnya masih sepi dekorasi, tambahin furnitur dan tanaman dong.")
	var outdoor := 0
	for it in k.items:
		var c := Catalog.find(str(it.id))
		if not c.is_empty() and c.out:
			outdoor += 1
	if int(k.level) >= 2 and outdoor < 2:
		issues.append("Halaman depan gersang, kasih taman atau lampu ya.")
	return 0 if issues.size() == 0 else (1 if issues.size() == 1 else (2 if issues.size() == 2 else 3))

# ---------- chat ----------
static func chat(from: String, text: String, mood: int) -> void:
	var inbox: Array = G.profile.inbox
	for i in range(maxi(0, inbox.size() - 15), inbox.size()):
		if inbox[i].from == from and inbox[i].text == text:
			return
	inbox.append({"from": from, "text": text, "mood": mood, "day": G.profile.day})
	if inbox.size() > 60:
		inbox.remove_at(0)

static func price_of(r: Dictionary, period: int) -> int:
	return int(r.pd) if period == 1 else (int(r.pw) if period == 7 else int(r.pm))

# ---------- hari baru ----------
func _on_new_day() -> void:
	if G.kost() == null:
		return
	var k: Dictionary = G.profile.kost
	var day := int(G.profile.day)
	if has_net(k) and day % 30 == 0:
		if G.spend(int(k.net.monthly)):
			G.say("Tagihan WiFi dibayar %s" % G.rp(int(k.net.monthly)))
		else:
			k.net = {"provider": "", "mbps": 0, "monthly": 0}
			chat("Sistem", "WiFi diputus karena saldo tidak cukup untuk bayar tagihan.", 2)
			G.say("WiFi diputus! Saldo kurang.")
	for r in k.rooms:
		if not r.occ:
			continue
		r.left = int(r.left) - 1
		r.since = int(r.since) + 1
		if int(r.since) >= 3:
			r.since = 0
			_evaluate(k, r)
		if int(r.left) <= 0:
			if int(r.mood) <= 1 and randf() < 0.6:
				var pay := price_of(r, int(r.period))
				G.earn(pay)
				r.left = int(r.period)
				G.say("%s perpanjang sewa +%s" % [r.name, G.rp(pay)])
			else:
				var nm := str(r.name)
				chat(nm, "Terima kasih sudah jadi tempat tinggalku selama ini!", int(r.mood))
				r.occ = false
				r.name = ""
				G.say("%s pindah kost" % nm)
	var attract := attractiveness(k)
	var fair := fair_monthly(k)
	for r in k.rooms:
		if r.occ:
			continue
		var p := clampf(0.12 * attract, 0.0, 1.0)
		if int(r.pm) > fair * 1.6:
			p *= 0.2
		elif int(r.pm) < fair * 0.7:
			p *= 1.4
		if randf() < p:
			_new_tenant(r)
	G.save()

func _new_tenant(r: Dictionary) -> void:
	var v := randf()
	r.period = 1 if v < 0.4 else (7 if v < 0.7 else 30)
	r.occ = true
	r.name = NAMES[randi() % NAMES.size()]
	r.seed = randi() % 9999
	r.mood = 4
	r.left = int(r.period)
	r.since = 0
	var pay := price_of(r, int(r.period))
	G.earn(pay)
	var per := "harian" if r.period == 1 else ("mingguan" if r.period == 7 else "bulanan")
	G.say("%s sewa Kamar %d (%s) +%s" % [r.name, r.id, per, G.rp(pay)])
	chat(str(r.name), "Halo! Aku baru pindah ke Kamar %d. Mohon bantuannya ya!" % r.id, 4)

func _evaluate(k: Dictionary, r: Dictionary) -> void:
	var issues := []
	r.mood = evaluate(k, r, issues)
	var target := clampf(5.0 - issues.size() * 1.1, 1.0, 5.0)
	k.rating = lerpf(float(k.rating), target, 0.3)
	var sent := 0
	for s in issues:
		if sent >= 2:
			break
		sent += 1
		chat(str(r.name), str(s), int(r.mood))
	if issues.size() == 0 and randf() < 0.6:
		chat(str(r.name), "Kostnya nyaman banget, betah di sini! Bintang 5!", 0)
		k.likes = int(k.likes) + 2
