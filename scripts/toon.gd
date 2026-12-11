extends RefCounted
## Material toon (gaya anime). Outline hanya untuk bentuk membulat (karakter).

static var _cache := {}
static var _toon: Shader
static var _line: Shader

static func mat(c: Color, outline := false) -> ShaderMaterial:
	var key := c.to_html() + ("o" if outline else "")
	if _cache.has(key):
		return _cache[key]
	if _toon == null:
		_toon = load("res://shaders/toon.gdshader")
		_line = load("res://shaders/outline.gdshader")
	var m := ShaderMaterial.new()
	m.shader = _toon
	m.set_shader_parameter("albedo", c)
	if outline:
		var o := ShaderMaterial.new()
		o.shader = _line
		m.next_pass = o
	_cache[key] = m
	return m
