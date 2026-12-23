shader_type canvas_item;
// Bends a piece away from its root, more toward its tip, so a curl swings without tearing loose
// where it's fixed (Claude-Artisan, Dec 23). Set up from `bend` metadata in ui/paper_puppet.gd.
uniform vec2 root_px;
uniform float reach_px = 150.0;
uniform float bend = 0.0; // radians at the tip

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE - root_px;
	float a = -bend * smoothstep(0.1, 1.0, length(p) / reach_px);
	p = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p;
	vec2 uv = (p + root_px) * TEXTURE_PIXEL_SIZE;
	vec4 c = texture(TEXTURE, uv);
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) c.a = 0.0;
	COLOR = c;
}
