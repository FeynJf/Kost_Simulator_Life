extends Node3D
## Animasi ringan karakter: napas/lompat senang, gemetar marah, atau berjalan (teknisi).

var home := Vector3.ZERO
var mood := 1
var walker := false
var t0 := 0.0

func _ready() -> void:
	t0 = randf() * 10.0

func _process(_d: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0 + t0
	if walker:
		var x := absf(fmod(t * 0.8, 6.0) - 3.0) - 1.5
		position = home + Vector3(x, absf(sin(t * 6.0)) * 0.08, 0)
		rotation.y = -PI / 2.0 if cos(t * 0.8 * PI / 3.0) > 0.0 else PI / 2.0
		return
	var bob := sin(t * 2.0) * 0.025
	if mood == 0:
		bob = absf(sin(t * 4.0)) * 0.12
	elif mood == 4:
		bob = absf(sin(t * 10.0)) * 0.1
	var shake := sin(t * 40.0) * 0.03 if mood == 3 else 0.0
	position = home + Vector3(shake, bob, 0)
