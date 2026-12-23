// 원본 tinted(): 그림 모양대로 한 색으로 칠한다 (source-in). 색과 투명도는 그리기 색으로 받는다
shader_type canvas_item;
varying vec4 vc;
void vertex(){ vc = COLOR; }
void fragment(){
	float a = texture(TEXTURE, UV).a;
	COLOR = vec4(vc.rgb, a * vc.a);
}
