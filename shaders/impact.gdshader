// 원본 impact: 흑백으로 만든 뒤 #e8e0d0 과 difference → 반전 섬광
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
void fragment(){
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float l = dot(c, vec3(.3, .59, .11));
	COLOR = vec4(abs(vec3(.909, .878, .816) - vec3(l)), 1.0);
}
