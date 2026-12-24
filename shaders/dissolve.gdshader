// 보스 쓰러짐: 그림이 먼지처럼 흩어진다. 그리기 색의 투명도 = 남은 비율(1 → 0), 색 = 흩어지는 가장자리 빛
shader_type canvas_item;
varying vec4 vc;
void vertex(){ vc = COLOR; }
float h(vec2 p){ return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment(){
	vec4 t = texture(TEXTURE, UV);
	// 게임 화면 한 점(시트 2배 밀도라 2×2 텍셀)마다 사라지는 순서가 다르다
	vec2 cell = floor(UV / TEXTURE_PIXEL_SIZE / 2.0);
	float n = h(cell);
	float keep = vc.a;
	if (n > keep) discard;
	vec3 c = t.rgb;
	if (n > keep - .12 && keep < .999) c = mix(c, vc.rgb, .75); // 곧 흩어질 점은 빛난다
	COLOR = vec4(c, t.a);
}
