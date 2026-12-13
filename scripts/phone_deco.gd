extends Control
## Hiasan HP bergaya anime: telinga kucing, bintang berkilau, tombol samping.

func _draw() -> void:
	var w := size.x
	var ear := Color("ff8fc0")
	var inner := Color("ffd0e4")
	draw_colored_polygon(PackedVector2Array([Vector2(36, 70), Vector2(48, -34), Vector2(150, 24)]), ear)
	draw_colored_polygon(PackedVector2Array([Vector2(56, 52), Vector2(62, -6), Vector2(116, 28)]), inner)
	draw_colored_polygon(PackedVector2Array([Vector2(w - 36, 70), Vector2(w - 48, -34), Vector2(w - 150, 24)]), ear)
	draw_colored_polygon(PackedVector2Array([Vector2(w - 56, 52), Vector2(w - 62, -6), Vector2(w - 116, 28)]), inner)
	draw_rect(Rect2(w - 2, 230, 8, 90), Color("e0679b"))
	draw_rect(Rect2(w - 2, 340, 8, 90), Color("e0679b"))
	var stars := [Vector2(-18, 300), Vector2(w + 22, 640), Vector2(-26, 760), Vector2(w + 14, 110)]
	for i in stars.size():
		var c: Vector2 = stars[i]
		var r := 16.0 + (i % 2) * 6.0
		var pts := PackedVector2Array()
		for j in 8:
			var rr := r if j % 2 == 0 else r * 0.38
			var a := -PI / 2.0 + j * PI / 4.0
			pts.append(c + Vector2(cos(a), sin(a)) * rr)
		draw_colored_polygon(pts, Color("ffe27a"))
