extends Node
## Autoload "G": data pemain, penyimpanan lokal, akun offline, jam game.

signal changed
signal new_day
signal toast(msg: String)
signal earned(amount: int)
signal celebrate

const DAY_LEN := 45.0
var profile: Dictionary = {}
var user := ""
var running := false
var cam_block := false
var settings: Dictionary = {}
var _autosave := 0.0

func _ready() -> void:
	settings = _read("user://settings.dat", {})

# ---------------- penyimpanan ----------------
func _write(path: String, data: Variant) -> void:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_var(data)
	f.close()
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	DirAccess.rename_absolute(tmp, path)

func _read(path: String, default: Variant) -> Variant:
	if not FileAccess.file_exists(path):
		return default
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return default
	var v: Variant = f.get_var()
	f.close()
	return v if v != null else default

# ---------------- akun (offline) ----------------
func _hash(pw: String, salt: String) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update((salt + pw).to_utf8_buffer())
	return ctx.finish().hex_encode()

func has_session() -> bool:
	var s: String = str(settings.get("session", ""))
	if s == "":
		return false
	var acc: Dictionary = _read("user://accounts.dat", {})
	return acc.has(s)

func session_user() -> String:
	return str(settings.get("session", ""))

func _set_session(u: String) -> void:
	settings["session"] = u
	_write("user://settings.dat", settings)

func register(u: String, pw: String) -> String:
	u = u.strip_edges().to_lower()
	if u.length() < 3 or pw.length() < 4:
		return "Username min 3 huruf, password min 4 karakter"
	var acc: Dictionary = _read("user://accounts.dat", {})
	if acc.has(u):
		return "Username sudah dipakai"
	var salt := str(randi()) + str(Time.get_ticks_usec())
	acc[u] = {"salt": salt, "hash": _hash(pw, salt)}
	_write("user://accounts.dat", acc)
	_set_session(u)
	load_profile(u)
	return ""

func login(u: String, pw: String) -> String:
	u = u.strip_edges().to_lower()
	var acc: Dictionary = _read("user://accounts.dat", {})
	if not acc.has(u) or acc[u]["hash"] != _hash(pw, acc[u]["salt"]):
		return "Username atau password salah"
	_set_session(u)
	load_profile(u)
	return ""

func logout() -> void:
	running = false
	_set_session("")
	profile = {}
	user = ""

# ---------------- profil ----------------
func _new_profile(u: String) -> Dictionary:
	return {"username": u, "money": 500000, "day": 1, "day_t": 0.0, "kost": null,
		"apps": [], "owned": [], "inbox": [], "read": 0, "version": 1}

func load_profile(u: String) -> void:
	user = u
	var p: Dictionary = _read("user://profile_%s.dat" % u, {})
	var d := _new_profile(u)
	for k in d.keys():
		if not p.has(k):
			p[k] = d[k]
	profile = p
	changed.emit()

func save() -> void:
	if user == "" or profile.is_empty():
		return
	_write("user://profile_%s.dat" % user, profile)
	changed.emit()

func save_quiet() -> void:
	if user != "" and not profile.is_empty():
		_write("user://profile_%s.dat" % user, profile)

func kost() -> Variant:
	return profile.get("kost", null)

func spend(amount: int) -> bool:
	if int(profile.money) < amount:
		return false
	profile.money = int(profile.money) - amount
	save()
	return true

func earn(amount: int) -> void:
	profile.money = int(profile.money) + amount
	earned.emit(amount)
	save()

func hour() -> int:
	if profile.is_empty():
		return 6
	return clampi(int(float(profile.day_t) / DAY_LEN * 24.0), 0, 23)

static func rp(v: int) -> String:
	var s := str(absi(v))
	var out := ""
	var n := s.length()
	for i in n:
		out += s[i]
		var rem := n - i - 1
		if rem > 0 and rem % 3 == 0:
			out += "."
	return "Rp " + ("-" if v < 0 else "") + out

func say(msg: String) -> void:
	toast.emit(msg)

# ---------------- jam game ----------------
func _process(delta: float) -> void:
	if not running or profile.is_empty() or kost() == null:
		return
	var k: Dictionary = profile.kost
	profile.day_t = float(profile.day_t) + delta
	if float(profile.day_t) >= DAY_LEN:
		profile.day_t = float(profile.day_t) - DAY_LEN
		profile.day = int(profile.day) + 1
		new_day.emit()
		save()
	var ins: Dictionary = k.installing
	if ins.on:
		ins.left = float(ins.left) - delta
		if float(ins.left) <= 0.0:
			ins.on = false
			k.net = {"provider": ins.provider, "mbps": ins.mbps, "monthly": ins.monthly}
			save()
			say("WiFi %s sudah terpasang!" % ins.provider)
	_autosave += delta
	if _autosave > 10.0:
		_autosave = 0.0
		save_quiet()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if running:
			save_quiet()
