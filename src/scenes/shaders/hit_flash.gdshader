shader_type canvas_item;

uniform vec4 blink_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float blink_intensity : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	// Original color
	vec4 color = COLOR;
	// Mix original color with flash_color
	color.rgb = mix(color.rgb, blink_color.rgb, blink_intensity);
	COLOR = color;
}
