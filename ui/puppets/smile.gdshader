shader_type canvas_item;
// Lifts or drops the corners of a mouth, for a puppet's moods (Limner, Dec 24). Set by
// ui/paper_puppet.gd. The quad grows a little so a lifted corner isn't cut off at its edge.
uniform float curve_px = 0.0; // how far the corners rise (negative: fall), in texture px
uniform float slant_px = 0.0; // tips the mouth: the right corner rises by this, the left falls
const float PAD = 24.0;

void vertex() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 side = UV * 2.0 - 1.0;
	VERTEX += side * PAD;
	UV += side * PAD / size;
}

void fragment() {
	float x = clamp(UV.x, 0.0, 1.0) * 2.0 - 1.0;
	vec2 uv = vec2(UV.x, UV.y + (curve_px * (x * x - 0.3) + slant_px * x) * TEXTURE_PIXEL_SIZE.y);
	vec2 inside = step(vec2(0.0), uv) * step(uv, vec2(1.0));
	COLOR = texture(TEXTURE, uv);
	COLOR.a *= inside.x * inside.y;
}
