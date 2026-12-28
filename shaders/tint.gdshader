// 원본 tinted(): 그림 모양대로 한 색으로 칠한다 (source-in). 색과 투명도는 그리기 색으로 받는다
shader_type canvas_item;
varying vec4 vc;
uniform bool body = false; // 참이면 몸만: 적이 휘두른 궤적과 불(투명도 253으로 표시된 점)은 칠하지 않는다(sprites_auto/번쩍몸만)
void vertex(){ vc = COLOR; }
void fragment(){
	float a = texture(TEXTURE, UV).a;
	if (body && a > .985 && a < .996) discard;
	COLOR = vec4(vc.rgb, a * vc.a);
}
