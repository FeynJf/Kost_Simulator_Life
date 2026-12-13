extends Control
## Ikon gambar sendiri (tanpa file gambar): dipakai di HP dan HUD.

var kind := ""
var fg := Color.WHITE
var bg := Color(0, 0, 0, 0)

func _draw() -> void:
	var s := minf(size.x, size.y)
	var o := (size - Vector2(s, s)) / 2.0
	var P := func(x: float, y: float) -> Vector2: return o + Vector2(x, y) * s
	var w := maxf(3.0, s * 0.06)
	match kind:
		"store":
			draw_arc(P.call(0.5, 0.5), s * 0.3, 0, TAU, 40, fg, w)
			draw_line(P.call(0.36, 0.67), P.call(0.5, 0.3), fg, w)
			draw_line(P.call(0.64, 0.67), P.call(0.5, 0.3), fg, w)
			draw_line(P.call(0.41, 0.55), P.call(0.59, 0.55), fg, w)
		"shop":
			draw_rect(Rect2(P.call(0.27, 0.4), Vector2(0.46, 0.36) * s), fg)
			draw_arc(P.call(0.5, 0.4), s * 0.13, PI, TAU, 20, fg, w)
			draw_circle(P.call(0.42, 0.5), s * 0.025, Color(0, 0, 0, 0.35))
			draw_circle(P.call(0.58, 0.5), s * 0.025, Color(0, 0, 0, 0.35))
		"internet":
			for r in [0.13, 0.24, 0.35]:
				draw_arc(P.call(0.5, 0.72), s * r, PI * 1.22, PI * 1.78, 20, fg, w)
			draw_circle(P.call(0.5, 0.72), s * 0.05, fg)
		"toktok":
			draw_circle(P.call(0.4, 0.7), s * 0.1, fg)
			draw_line(P.call(0.49, 0.7), P.call(0.49, 0.28), fg, w)
			draw_colored_polygon(PackedVector2Array([P.call(0.49, 0.28), P.call(0.7, 0.38), P.call(0.49, 0.45)]), fg)
		"apply":
			draw_colored_polygon(PackedVector2Array([P.call(0.5, 0.2), P.call(0.8, 0.46), P.call(0.2, 0.46)]), fg)
			draw_rect(Rect2(P.call(0.28, 0.46), Vector2(0.44, 0.3) * s), fg)
			draw_circle(P.call(0.45, 0.6), s * 0.045, bg if bg.a > 0 else Color("ff78af"))
			draw_circle(P.call(0.55, 0.6), s * 0.045, bg if bg.a > 0 else Color("ff78af"))
			draw_colored_polygon(PackedVector2Array([P.call(0.4, 0.62), P.call(0.6, 0.62), P.call(0.5, 0.72)]), bg if bg.a > 0 else Color("ff78af"))
		"phone":
			draw_rect(Rect2(P.call(0.3, 0.16), Vector2(0.4, 0.68) * s), fg, false, w)
			draw_circle(P.call(0.5, 0.74), s * 0.03, fg)
			draw_line(P.call(0.44, 0.24), P.call(0.56, 0.24), fg, w * 0.6)
		"cat":
			draw_colored_polygon(PackedVector2Array([P.call(0.18, 0.42), P.call(0.2, 0.1), P.call(0.45, 0.25)]), fg)
			draw_colored_polygon(PackedVector2Array([P.call(0.82, 0.42), P.call(0.8, 0.1), P.call(0.55, 0.25)]), fg)
			draw_circle(P.call(0.5, 0.58), s * 0.34, fg)
			draw_circle(P.call(0.38, 0.55), s * 0.05, Color("3e2c58"))
			draw_circle(P.call(0.62, 0.55), s * 0.05, Color("3e2c58"))
			draw_circle(P.call(0.33, 0.66), s * 0.045, Color("ffb3cc"))
			draw_circle(P.call(0.67, 0.66), s * 0.045, Color("ffb3cc"))
			draw_circle(P.call(0.5, 0.64), s * 0.025, Color("ff78af"))
		"battery":
			draw_rect(Rect2(P.call(0.1, 0.3), Vector2(0.72, 0.4) * s), fg, false, w * 0.7)
			draw_rect(Rect2(P.call(0.14, 0.34), Vector2(0.5, 0.32) * s), fg)
			draw_rect(Rect2(P.call(0.84, 0.42), Vector2(0.08, 0.16) * s), fg)
		"heart":
			draw_circle(P.call(0.38, 0.4), s * 0.16, fg)
			draw_circle(P.call(0.62, 0.4), s * 0.16, fg)
			draw_colored_polygon(PackedVector2Array([P.call(0.24, 0.48), P.call(0.76, 0.48), P.call(0.5, 0.78)]), fg)
		"star":
			var pts := PackedVector2Array()
			for i in 10:
				var r := 0.42 if i % 2 == 0 else 0.18
				var a := -PI / 2.0 + i * PI / 5.0
				pts.append(P.call(0.5 + cos(a) * r, 0.5 + sin(a) * r))
			draw_colored_polygon(pts, fg)

static func make(parent: Node, k: String, color: Color, bgc := Color(0, 0, 0, 0)) -> Control:
	var c: Control = load("res://scripts/icon_draw.gd").new()
	c.kind = k
	c.fg = color
	c.bg = bgc
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	return c
