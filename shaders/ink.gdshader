shader_type canvas_item;
render_mode unshaded;
// 화면을 수묵화로: 어두운 배경은 한지, 밝은 것은 먹. 농담 16단계
varying float va;
void vertex() {
	va = COLOR.a;
}
void fragment() {
	vec3 y = clamp(0.5 - 1.05 * (texture(TEXTURE, UV).rgb * 1.45 - 0.5), 0.0, 1.0);
	float g = floor((y.r + y.g + y.b) / 3.0 * 15.0 + 0.5) / 15.0;
	COLOR = vec4(g * vec3(0.91, 0.875, 0.80), va);
}
