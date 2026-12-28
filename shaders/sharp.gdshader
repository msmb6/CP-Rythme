// 창이 딱 맞는 배수가 아닐 때(브라우저 창이 거의 그렇다) 점이 두 칸, 세 칸으로 들쭉날쭉해지는 것을 고르게(sprites_auto/점고르게).
// 점 안쪽은 제 색 그대로 두고, 점과 점이 만나는 화면 점 하나만 두 색을 섞는다. 딱 맞는 배수에서는 쓰지 않는다(main.gd 의 even_px)
shader_type canvas_item;
varying vec4 vc;
void vertex(){ vc = COLOR; }
void fragment(){
	vec2 n = vec2(textureSize(TEXTURE, 0));
	vec2 p = UV * n;
	vec2 fw = fwidth(p); // 화면 점 하나가 그림에서 차지하는 폭
	ivec2 m = ivec2(n) - 1;
	if (max(fw.x, fw.y) > .8) { // 글자처럼 1:1로 그리는 것은 예전 그대로
		COLOR = vc * texelFetch(TEXTURE, clamp(ivec2(floor(p)), ivec2(0), m), 0);
	} else {
		vec2 seam = floor(p + .5); // 가장 가까운 점의 가장자리
		vec2 q = seam + clamp((p - seam) / max(fw, vec2(1e-5)), -.5, .5) - .5;
		ivec2 a = ivec2(floor(q));
		vec2 f = q - floor(q);
		ivec2 b = clamp(a + 1, ivec2(0), m);
		a = clamp(a, ivec2(0), m);
		vec4 t0 = texelFetch(TEXTURE, a, 0), t1 = texelFetch(TEXTURE, ivec2(b.x, a.y), 0);
		vec4 t2 = texelFetch(TEXTURE, ivec2(a.x, b.y), 0), t3 = texelFetch(TEXTURE, b, 0);
		// 투명한 이웃의 색이 묻어나지 않게 투명도를 곱해서 섞는다
		vec4 c = mix(mix(vec4(t0.rgb * t0.a, t0.a), vec4(t1.rgb * t1.a, t1.a), f.x), mix(vec4(t2.rgb * t2.a, t2.a), vec4(t3.rgb * t3.a, t3.a), f.x), f.y);
		COLOR = vc * vec4(c.a > 0.0 ? c.rgb / c.a : vec3(0.0), c.a);
	}
}
