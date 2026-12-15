shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform float blur_radius : hint_range(0.0, 12.0) = 4.5;
uniform vec4 tint_color : source_color = vec4(0.0, 0.0, 0.0, 0.28);

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * blur_radius;
	vec3 col = texture(screen_texture, SCREEN_UV).rgb * 0.20;
	col += texture(screen_texture, SCREEN_UV + vec2(px.x, 0.0)).rgb * 0.10;
	col += texture(screen_texture, SCREEN_UV + vec2(-px.x, 0.0)).rgb * 0.10;
	col += texture(screen_texture, SCREEN_UV + vec2(0.0, px.y)).rgb * 0.10;
	col += texture(screen_texture, SCREEN_UV + vec2(0.0, -px.y)).rgb * 0.10;
	col += texture(screen_texture, SCREEN_UV + vec2(px.x * 0.7, px.y * 0.7)).rgb * 0.06;
	col += texture(screen_texture, SCREEN_UV + vec2(-px.x * 0.7, px.y * 0.7)).rgb * 0.06;
	col += texture(screen_texture, SCREEN_UV + vec2(px.x * 0.7, -px.y * 0.7)).rgb * 0.06;
	col += texture(screen_texture, SCREEN_UV + vec2(-px.x * 0.7, -px.y * 0.7)).rgb * 0.06;
	col += texture(screen_texture, SCREEN_UV + vec2(px.x * 1.6, 0.0)).rgb * 0.04;
	col += texture(screen_texture, SCREEN_UV + vec2(-px.x * 1.6, 0.0)).rgb * 0.04;
	col += texture(screen_texture, SCREEN_UV + vec2(0.0, px.y * 1.6)).rgb * 0.04;
	col += texture(screen_texture, SCREEN_UV + vec2(0.0, -px.y * 1.6)).rgb * 0.04;
	COLOR = vec4(mix(col, tint_color.rgb, tint_color.a), 1.0);
}
