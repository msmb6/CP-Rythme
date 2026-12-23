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
	b = mix(b, set_lum(s, lum(b)), .88);
	vec3 ov = mix(2.0 * b * s, 1.0 - 2.0 * (1.0 - b) * (1.0 - s), step(.5, b));
	b = mix(b, ov, .55);
	b = mix(b, s + b - s * b, .16);
	COLOR = vec4(b, t.a * vc.a);
}
