extends RefCounted
## Pembantu membuat UI (Control) lewat kode, bergaya pastel anime dengan sudut membulat.

const INK := Color("3e2c58")
const PINK := Color("ff78af")
const PINK_SOFT := Color("ffd0e4")
const MINT := Color("78dcbe")
const SKY := Color("7dc3ff")
const SUN := Color("ffd05f")
const LILAC := Color("b996ff")
const RED := Color("ff5f6e")
const GREY := Color("c8bed7")
const BG := Color("fff0f7")

static func box(color: Color, radius := 22, shadow := false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	if shadow:
		sb.shadow_size = 8
		sb.shadow_color = Color(0.25, 0.15, 0.35, 0.18)
		sb.shadow_offset = Vector2(0, 4)
	return sb

static func clear(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

static func place(c: Control, ax: float, ay: float, ox: float, oy: float, w: float, h: float) -> void:
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = ay
	c.anchor_bottom = ay
	c.offset_left = ox - w * ax
	c.offset_right = ox + w * (1.0 - ax)
	c.offset_top = oy - h * ay
	c.offset_bottom = oy + h * (1.0 - ay)

static func layer(parent: Node) -> Control:
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	return c

static func panel(parent: Node, color: Color, radius := 22, shadow := true) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(color, radius, shadow))
	parent.add_child(p)
	return p

static func vbox(parent: Node, sep := 12) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	parent.add_child(v)
	return v

static func hbox(parent: Node, sep := 12) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	parent.add_child(h)
	return h

static func label(parent: Node, text: String, size := 28, color := INK, align := HORIZONTAL_ALIGNMENT_LEFT, wrap := true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

static func button(parent: Node, text: String, color: Color, cb: Callable, size := 30, dark := true, min_size := Vector2.ZERO) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	var fc := INK if dark else Color.WHITE
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, fc)
	b.add_theme_stylebox_override("normal", box(color, 22, true))
	b.add_theme_stylebox_override("hover", box(color.lightened(0.08), 22, true))
	b.add_theme_stylebox_override("pressed", box(color.darkened(0.15), 22, false))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.custom_minimum_size = min_size
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

static func input(parent: Node, placeholder: String, secret := false) -> LineEdit:
	var e := LineEdit.new()
	e.placeholder_text = placeholder
	e.secret = secret
	e.add_theme_font_size_override("font_size", 32)
	e.add_theme_color_override("font_color", INK)
	e.add_theme_color_override("font_placeholder_color", Color(0.55, 0.45, 0.7, 0.7))
	e.add_theme_stylebox_override("normal", box(Color.WHITE, 22, true))
	e.add_theme_stylebox_override("focus", box(Color("fff7fb"), 22, true))
	e.custom_minimum_size = Vector2(0, 90)
	parent.add_child(e)
	return e

static func scroll(parent: Node) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.scroll_deadzone = 12
	parent.add_child(sc)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 12)
	sc.add_child(v)
	return v

## Baris kartu putih berisi HBox (untuk daftar di HP).
static func card_row(parent: Node, h := 100) -> HBoxContainer:
	var p := panel(parent, Color.WHITE, 20, false)
	p.custom_minimum_size = Vector2(0, h)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	p.add_child(hb)
	return hb

static func flex(c: Control) -> Control:
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c
