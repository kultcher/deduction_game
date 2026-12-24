shader_type canvas_item;
// Slides an eyelid or its lash down along the curve of the eye; the corners stay put
// (Claude-Artisan, Dec 23). Set up from `lid` metadata in ui/paper_puppet.gd.
uniform sampler2D mask : hint_default_white; // the eye opening: keeps the lid inside it
uniform float left_px;
uniform float right_px;
uniform float skew = 1.0;    // moves the lowest point left (<1) or right (>1)
uniform float drop_px = 44.0;
uniform float blink = 0.0;   // 0 open, 1 closed

void fragment() {
	float u = clamp((UV.x / TEXTURE_PIXEL_SIZE.x - left_px) / (right_px - left_px), 0.0, 1.0);
	float d = blink * drop_px * pow(sin(3.14159 * pow(u, skew)), 0.8);
	COLOR = texture(TEXTURE, vec2(UV.x, max(UV.y - d * TEXTURE_PIXEL_SIZE.y, 0.0)));
	COLOR.a *= texture(mask, UV).r;
}
