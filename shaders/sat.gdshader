// 원본 saturation 합성: 몰입이 낮을수록 화면이 잿빛. 그리기 색의 알파가 세기
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
varying vec4 vc;
void vertex(){ vc = COLOR; }
void fragment(){
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float l = dot(c, vec3(.3, .59, .11));
	COLOR = vec4(vec3(l), vc.a);
}
