// Basado en "Replace Color" de edo0xff, godotshaders.com/shader/replace-color (CC0)
shader_type canvas_item;

uniform float tolerance: hint_range(0.0, 1.0, 0.01) = 0.1;
uniform vec4 prev_color: source_color = vec4(1.0);
uniform vec4 new_color: source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float flash: hint_range(0.0, 1.0, 0.01) = 0.0; // Parpadeo de todo el sprite hacia new_color

void fragment() {
    vec4 color = texture(TEXTURE, UV);
    vec4 initial_color = color;

	float color_distance = distance(prev_color, color);

    if (color_distance <= tolerance) {
		color = mix(new_color, color, color_distance);
		color.a = initial_color.a;
    }

	color.rgb = mix(color.rgb, new_color.rgb, flash * (0.5 + 0.5 * sin(TIME * 12.0)));
    COLOR = color;
}
