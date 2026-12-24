// 원본 dyed(): 약점 색으로 몸을 물들인다. color 합성(.88) → overlay(.55) → screen(.16), 투명도는 원래대로
shader_type canvas_item;
varying vec4 vc;
void vertex(){ vc = COLOR; }
float lum(vec3 c){ return dot(c, vec3(.3, .59, .11)); }
vec3 clip_color(vec3 c){
	float l = lum(c); float n = min(min(c.r, c.g), c.b); float x = max(max(c.r, c.g), c.b);
	if (n < 0.0) c = l + (c - l) * l / (l - n);
	if (x > 1.0) c = l + (c - l) * (1.0 - l) / (x - l);
	return c;
}
vec3 set_lum(vec3 c, float l){ return clip_color(c + (l - lum(c))); }
void fragment(){
	vec4 t = texture(TEXTURE, UV);
	vec3 s = vc.rgb, b = t.rgb;
	// 투명도 253 은 궤적·불꽃 표시: 원본처럼 진하게 물들인다
	bool fx = t.a > .985 && t.a < .996;
	if (fx) {
		b = mix(b, set_lum(s, lum(b)), .88);
		vec3 o2 = mix(2.0 * b * s, 1.0 - 2.0 * (1.0 - b) * (1.0 - s), step(.5, b));
		b = mix(mix(b, o2, .55), vec3(1.0), 0.0);
		b = mix(b, s + b - s * b, .16);
		COLOR = vec4(b, vc.a);
	} else {
	b = mix(b, set_lum(s, lum(b)), .28);
	vec3 ov = mix(2.0 * b * s, 1.0 - 2.0 * (1.0 - b) * (1.0 - s), step(.5, b));
	b = mix(b, ov, .18);
	b = mix(b, s + b - s * b, .06);
	vec2 p = TEXTURE_PIXEL_SIZE;
	float n = 1.0;
	for (int i = 1; i <= 2; i++) { float f = float(i);
		n = min(n, min(min(texture(TEXTURE, UV + vec2(p.x * f, 0)).a, texture(TEXTURE, UV - vec2(p.x * f, 0)).a), min(texture(TEXTURE, UV + vec2(0, p.y * f)).a, texture(TEXTURE, UV - vec2(0, p.y * f)).a)));
	}
	if (n < .5) b = mix(s, vec3(1.0), .12);
	COLOR = vec4(b, t.a * vc.a);
	}
}
