## Firelight in the rooms that have a fire (Limner; Michael, Dec 24): the bakery's oven, the forge's coals and the
## tavern's hearth, with the bakery's and tavern's lanterns. The fire lifts the dimmed room round it, with a gentle
## flicker, and warms the side of the speaker that faces it. Used by ui/day_conversation_view.gd. Presentation only.
## Reduced motion keeps the light and stops the flicker.
extends RefCounted

## Each room's lights: where on its picture (px of 1536 x 1024), how far they reach (px), how strong. The fire is
## first. In all three rooms it's on the right, so it lights the speaker's right-hand side.
const FIRES = {
	"bakery": [[Vector2(1203, 505), 640.0, 0.95], [Vector2(485, 400), 300.0, 0.42]],
	"smithy": [[Vector2(1108, 545), 620.0, 0.95]],
	"tavern": [[Vector2(1190, 600), 660.0, 0.9], [Vector2(485, 392), 300.0, 0.42]],
}
const MAX_LIGHTS = 3

## Added to the room's own shader (SCENERY_SHADER): `lit(c, uv, base)` blends the dimmed room toward its own
## colours, warmed, near each light.
const ROOM_SHADER = """
uniform vec4 fires[3];            // x, y, reach (all as shares of the picture's height), strength
uniform float flicker = 1.0;
vec3 lit(vec3 c, vec2 uv, vec3 base) {
	vec2 at = uv * vec2(1.5, 1.0);
	float light = 0.0;
	for (int i = 0; i < 3; i++) {
		if (fires[i].w > 0.0) {
			float d = clamp(1.0 - length(at - fires[i].xy) / (fires[i].z * mix(1.0, flicker, 0.6)), 0.0, 1.0);
			light += fires[i].w * d * d * (3.0 - 2.0 * d) * flicker;
		}
	}
	light = min(light, 1.1);
	return mix(base, c * vec3(1.12, 0.96, 0.76), min(light, 0.92)) + vec3(1.0, 0.46, 0.14) * light * light * 0.035;
}
"""

const SPEAKER_SHADER = """shader_type canvas_item;
uniform float flicker = 1.0;
uniform float rim_px = 9.0;
void fragment() {
	vec4 c = COLOR;
	// The side toward the fire warms, and its very edge catches the light.
	float side = smoothstep(0.35, 1.0, UV.x);
	c.rgb *= mix(vec3(0.97, 0.95, 0.95), vec3(1.08, 0.99, 0.87), side * clamp(flicker, 0.0, 1.3));
	float open = 0.0;
	for (int i = 1; i <= 3; i++) {
		open += 1.0 - texture(TEXTURE, UV + vec2(float(i), -0.35 * float(i)) * rim_px / 3.0 * TEXTURE_PIXEL_SIZE).a;
	}
	c.rgb += vec3(1.0, 0.56, 0.22) * (open / 3.0) * 0.36 * flicker * smoothstep(0.2, 0.7, UV.x);
	COLOR = c;
}"""

static func has(loc: String) -> bool:
	return FIRES.has(loc)

## Sets the room's lights on its material (none for a room without a fire).
static func light_room(m: ShaderMaterial, loc: String) -> void:
	var v: Array = []
	for i in range(MAX_LIGHTS):
		var f: Array = FIRES.get(loc, [])
		v.append(Vector4(f[i][0].x / 1024.0, f[i][0].y / 1024.0, f[i][1] / 1024.0, f[i][2]) if i < f.size() else Vector4.ZERO)
	m.set_shader_parameter("fires", v)

static func speaker_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = SPEAKER_SHADER
	return m

## The fire's level at a moment, about 1: a few slow waves that never quite line up, and a small quick one.
static func flicker(t: float) -> float:
	return 1.0 + 0.07 * sin(t * 1.9) + 0.06 * sin(t * 3.7 + 1.3) + 0.045 * sin(t * 7.9 + 0.4) + 0.03 * sin(t * 13.1 + 2.0)
