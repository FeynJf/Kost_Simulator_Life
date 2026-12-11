shader_type spatial;
render_mode cull_front, unshaded;

uniform vec4 line_color : source_color = vec4(0.24, 0.17, 0.35, 1.0);
uniform float thickness = 0.03;

void vertex() {
	VERTEX += NORMAL * thickness;
}

void fragment() {
	ALBEDO = line_color.rgb;
}
