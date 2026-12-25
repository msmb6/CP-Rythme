## 디버그 모드 (12/26 사용자 요청). ` 키(숫자 1 왼쪽)로 켜고 끈다.
## 켤 수 있을 때: Godot 편집기에서 실행했을 때(디버그 빌드), 실행 파일 뒤에 `-- debug`를 붙였을 때, 웹 주소 뒤에 `?debug`를 붙였을 때.
## 그 밖에는(내보낸 게임을 그냥 켜면) ` 키가 아무 일도 하지 않는다.
## 규칙(core.gd)은 건드리지 않는다: 단축키는 이미 있는 함수(start_stage, damage)를 부르거나 값(필살 게이지·체력)을 채울 뿐이다.
class_name DebugMode
extends RefCounted

const HELP := "` 끄기  1~6 스테이지  N 웨이브 넘김  B 보스 체력 1  I 무적  U 필살 가득"

var allowed := false
var on := false
var god := false # 무적: 박자마다 체력을 가득 채운다(맞는 연출·판정은 그대로)
var drawn := 0   # 시험용: 정보를 그린 프레임 수

func _init() -> void:
	allowed = OS.is_debug_build() or OS.get_cmdline_user_args().has("debug")
	if OS.has_feature("web"):
		var q = JavaScriptBridge.eval("location.search", true)
		if typeof(q) == TYPE_STRING and q.contains("debug"):
			allowed = true

## 키 하나를 받는다. 디버그가 쓴 키면 true(게임에는 넘기지 않는다)
func key(m, k: String) -> bool:
	if not allowed:
		return false
	if k == "Backquote":
		on = not on
		if not on:
			god = false
		return true
	if not on or m.paused:
		return false
	var n := int(k) if k.length() == 1 and "123456".contains(k) else 0
	if n > 0 and m.mode == "title":
		m.new_run()
		m.start_stage(n - 1)
		return true
	if m.mode != "play" or m.g == null:
		return false
	var g = m.g
	var t: float = m.st() - m.cal
	if n > 0:
		m.start_stage(n - 1)
		return true
	match k:
		"N": # 지금 웨이브의 보스 아닌 적을 모두 쓰러뜨린다(게임의 피해 함수로 — 쓰러짐 연출·다음 웨이브가 그대로 온다)
			for f in g.alive():
				if not f.d.has("boss"):
					g.damage(f, f.hp + 1, t, "debug")
			return true
		"B": # 보스 체력을 1로 — 다음 한 번에 쓰러지며 발도 QTE
			for f in g.alive():
				if f.d.has("boss"):
					f.hp = minf(f.hp, 1.0)
			return true
		"I":
			god = not god
			return true
		"U":
			g.ult = 100.0
			return true
	return false

## 게임이 한 박을 나아가기 직전(main._frame)
func before_tick(m) -> void:
	if on and god and m.g != null:
		m.g.hp = m.g.maxhp

## 화면 맨 위에 정보를 그린다(main._draw_frame 끝)
func draw(m, t: float) -> void:
	if not on:
		return
	drawn += 1
	var L: Array[String] = []
	L.append("디버그  FPS %d  준비 %.2fms  메모리 %.0fMB" % [Engine.get_frames_per_second(), m.prep_us / 1000.0, OS.get_static_memory_usage() / 1048576.0])
	if m.snd.cur != null:
		var nm: String = m.snd.cur.name
		var bpm: float = Sound.BPM.get(nm, 120.0)
		var bt: float = maxf(0.0, t - m.cal) / (60.0 / bpm)
		L.append("곡 %s %d BPM  %d마디 %d박  화음 %s  층 %d" % [nm, int(bpm), int(bt / 4) + 1, int(bt) % 4 + 1, m.snd.chord(t), m.g.level() if m.g != null else 0])
	if m.judge != null and m.judge.has("g") and m.judge.has("dt"):
		L.append("마지막 판정 %s  %+.0fms %s" % [m.judge.g, m.judge.dt * 1000.0, "빠름" if m.judge.dt < 0 else "느림"])
	if m.g != null:
		var g = m.g
		var foes: Array[String] = []
		for f in g.alive():
			if foes.size() < 4:
				foes.append("%s %d/%d" % [f.k, int(ceil(f.hp)), int(f.get("max", f.hp))])
		L.append("스테이지 %d/%d  웨이브 %d/%d  적 %s" % [g.stage + 1, Core.STAGES.size(), g.wave + 1, g.def.waves.size() if g.def else 0, ", ".join(foes) if foes.size() else "없음"])
		L.append("체력 %d/%d  필살 %d  무적 %s  모드 %s" % [int(g.hp), int(g.maxhp), int(g.ult), "켬" if god else "끔", m.mode])
	L.append(HELP)
	var y0 := 98.0
	m.box(2, y0 - 8, 236, L.size() * 9 + 4, "rgba(6,4,14,.72)")
	for i in range(L.size()):
		m.text(L[i], 6, y0 + i * 9, "#9fe8ff" if i == 0 else ("#cfc8dc" if i < L.size() - 1 else "#ffd75e"), .62, "left", null)
