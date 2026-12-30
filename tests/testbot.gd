## 시험용 자동 연주. main.gd가 명령줄에 bot 이 있을 때만 붙인다.
##   godot --path . -- bot [옵션...]      shots=폴더 를 주면 1.7초마다 화면을 저장한다
## 기본: 제안된 악구를 박자에 맞춰 치고, 쳐내기를 하고, 강화 화면에서 J, 결과 화면에서 J
## 진행 옵션
##   stage=n      n번 스테이지부터          ult        필살 게이지를 늘 채움
##   glass        적 체력 400 이하           die        아무것도 치지 않음
##   fixed        고정 시계(1/60초)·고정 난수 — 화면이 실행마다 같다     quit=초   그 시간 뒤 끝냄
##   log          매초 상태 출력
## 시험 (REPORT 줄로 결과를 찍는다. 영문 표시는 test_all.bat 판정용)
##   fx           악구 26개 마무리 연출            ultfx     필살기 11종 (ULTOK)
##   winflow      엔딩 → 결과 → 새 판 (glass stage=5 와 함께, WINFLOWOK)
##   textbox      그린 글자 상자끼리 겹치는지(fixed와 함께, TEXTOK)
##   hintlog      화면 위 안내 글이 무엇이 얼마나 떴는지(HINT 줄·HINTSUM), noparry 쳐내기를 하지 않음(TODO 242)
##   pausephrase  악구 직후 쉼표 화면을 찍고(pause_pre·pause_phrase) 다시 이어 치는지(PAUSEPHRASE, TODO 244)
##   pausev       pausephrase와 함께: 쉼표에서 V로 흔들림·번쩍임을 바꾸는지(PAUSEVOK, TODO 249)
##   hints        방패 안내·보스 자세 안내가 처음에만, 헛손질 안내가 마구 누를 때만 나오는지(HINTSOK, TODO 263·264·281)
##   novice=n     처음 하는 사람을 흉내 내 n판: 늦고 고르지 않게 치고(±70ms) 가끔 빼먹거나 틀린 키, 쳐내기는 두 번 맞은 뒤부터 가끔 — 판마다 언제 어디서 왜 쓰러졌는지(NOVICE 줄). nseed=난수, nskill=1 조금 익숙한 사람, --headless --fixed-fps 60 으로 빨리
##   mouse        처음 화면·쉼표·결과 화면의 글을 마우스로 눌러 보고, 손 모양과 연주 중 화살표 숨김을 봄(MOUSEOK, TODO 259·260·276·277)
##   deadtip      쓰러진 화면의 도움말 한 줄이 그 판의 기록에 맞고 바로 앞 것과 다른지 아홉 가지(DEADTIPOK, TODO 252·275)
##   book         처음 화면 B 도감: 적·컷인·필살기·악구·읽는 법 모든 칸을 하나씩 튼 뒤 처음 화면 → 새 판(BOOKOK, TODO 255). booktab=N N번째 종류부터, bookfull 적마다 모든 동작, bookbg 종류마다 배경도 바꿈
##   juice        도감 '손맛'의 모든 것을 없을 때와 있을 때로 틀어, 정말 달라지는 값이 있는지 재고 L로 끄고 켜기·저장을 봄. 자세 막대가 깜박이는 때가 규칙과 같은지도(JUICEOK, TODO 286·293). shots=폴더면 새로 넣은 것의 장면을 찍음(juall 모두, juonly=n 목록 앞의 n가지만)
##   gtip         처음 화면에서 G를 누르면 설명 한 줄이 잠깐 뜨고 시작 글이 돌아오는지(GTIPOK, TODO 251)
##   qtefail      보스 발도 QTE에서 틀린 키 (qtemiss 안 누름, qtetouch 휴대폰처럼 화면의 터치 단추로 침) — 없으면 맞게 친다
##   qtequit      발도 도중 쉼표 → Q(late면 연출 중 Q, retry면 연출 중 R) → qte·fin·falls 정리 (QTEQUITOK)
##   qtepause     발도 QTE 중 ESC 쉼표·발도 연출 중 포커스 잃음 → 풀면 이어서 성공 (fallcheck와 함께, QTEPAUSEOK)
##   fallcheck    보스 쓰러짐 — 갈라지지 않고 쓰러져 흩어지고, 강화 화면·엔딩 전에 다 사라짐 (glass stage=2/5, FALLOK)
##   cutshot      컷인 그림 8장을 차례로 띄워 찍음(shots=폴더, CUTOK)
##   deep         판이 끝날 때까지 적 체력 공식 확인 (depth=n, 쉬움은 easy) (DEEPOK)
##   golden       회귀 그림 찍기(gp=접두어, goldop 오프닝만, goldend 처음 화면·컷인·발도·엔딩·이긴 결과 화면, goldfail 발도 실패 '단죄'까지, toup 스테이지 끝 강화 화면까지 가서 g_up 찍고 끝냄) — tests/golden_check.sh
##   fallshot     보스를 벤 뒤 QTE·발도·쓰러짐 동안 매 프레임 찍기(fallshot=n 이면 n프레임마다, shots=폴더) — tools/boss_preview.sh
##   meter        화면이 얼마나 움직이고 번쩍이는지, 조각이 얼마나 떠 있는지를 잼(METER 줄, TODO 291). juiceoff 손맛 모두 끔, juice0 처음 일곱만
##   recmix=초    연주가 시작되면 모든 소리를 그만큼 녹음(shots=폴더에 mix.wav, 고정 시계 없이) — 손맛을 켜고 끈 크기를 견줄 때
##   gateshot     1스테이지를 깨고 강화를 골라 다음 스테이지가 열리는 장면을 찍고 끝냄(shots=폴더, GATEOK, TODO 291)
##   tapecheck    연주 6초 뒤 쓰러뜨려 곡이 늘어지다 멎고 반주가 돌아오는지, 그 뒤 새 판의 곡과 시계가 멀쩡한지(TAPEOK). recmix=초와 함께면 녹음
##   countin      연주 중 쉼표를 걸었다 풀어: 세 박을 세고, 센 박과 곡의 다음 박이 한 줄로 이어지며, 그 뒤에도 정확히 치는지. 세는 중 다시 쉼표·R도 봄(COUNTOK, TODO 290). shots=폴더면 시작과 세는 장면을 찍음
##   clearshot=n  보통 스테이지의 마지막 적을 벤 뒤 강화 화면이 뜰 때까지 n프레임마다 찍고, 언제 갈라졌는지 적은 뒤 끝냄(shots=폴더, TODO 288)
##   finresize    먹 화면 동안 창 크기·세로 창·F11 (shots=폴더에 fr_big·fr_tall·fr_back)
##   finshots     발도 장면 넷(iai_qte·iai_ink·iai_back·iai_fail)을 shots=폴더에    noshake 흔들림 끔    noguide 추천 음표 끔
##   keyall       약점 글쇠 늘 보이기를 켜고(TODO 246)
##   flow         화면 흐름 12가지 (FLOWFAIL=0)    title2    처음 화면 N/E/C (FLOWFAIL=0)
##   layers       곡의 네 층이 늘 같은 때에 시작하는지 400번 틀어 봄 (LAYEROK, TODO 274)
##   clock        곡 전환 20회 시계 (bad=0)        pause     쉼표 전후 판정 (pausefull: 쉼표 중 F11·창 크기, liveresize: 연주 중 창 크기 LIVEOK)
##   focus        포커스 잃으면 쉼표              calib     박자 맞추기 +40ms 입력
##   traincheck   수련 화면(T) 강화·되돌리기·반영 (TRAINOK)
##   touch        터치 연주·강화 (TOUCHOK, touchpause: 쉼표에서 눌러 계속 TPAUSEOK)         tbuttons  터치 단추 8개 (TBOK)
##   keys         한글 입력기·Shift·Ctrl·같은 프레임 두 키 (KEYSOK)
##   monkey=씨앗  봇이 연주하는 사이사이 아무 키나 마구 누름(쉼표·도감·강화·발도·되돌아가기…). 오류가 없고 화면과 소리의 상태가 늘 맞는지(MONKEYOK, TODO 294)
##               mkturn 을 더하면 연주는 봇에게 맡기고 넘어가는 때(발도·판 끝·강화·문 열림·필살기·쓰러짐)에만 몰아서 누름
##   hitshot      주인공이 맞는 네 장을 찍음 (die와 함께, shots=폴더, HITSHOTOK)
##   opvol        오프닝이 시작되면 Op 버스 끝에서 12초 녹음(shots=폴더, OPREC → tests/opvol_check.py)
##   volume       곡·효과음 음량(M·F, 처음 화면·쉼표·화면 누르기, 저장) (VOLOK)
##   debugcheck   디버그 모드(` 키): 켤 수 없으면 무시, 스테이지 이동·U·I·N·B·정보 표시·끄기 (DEBUGOK)
##   debugallow   디버그 모드를 켤 수 있는지 게임이 정한 값 그대로(DEBUGALLOW1 켤 수 있음 / DEBUGALLOW0 못 켬) — 웹판 ?debug 시험
##   songs        스테이지마다 곡이 다르고 템포·화음표·층 4개·화음별 효과음이 있는지, 지금 스테이지 곡 (stage=n, SONGSOK)
##   dare         달의 시험 (DAREOK)               save1/save2  저장 유지 (두 번 실행)
##   full         F11 전체 화면                    resize    창 크기 4가지 터치 좌표
##   sync         효과음 박자 녹음 — tests/sync_analyze.py 로 분석(실제 오디오 장치 필요, syncafter=초: 곡이 돈 뒤에)
##                 syncpause는 재기 전에 쉼표를 세 번 걸었다 풀고, synctape는 곡을 한 번 늘어뜨린다. rawkey는 웹에서 키가 전해진 때를 누른 때로 치는 예전 방식(견주기용)
##   voices       효과음 동시 재생 수·끊긴 소리·많이 되풀이된 소리    perf      프레임 준비 시간·그리기 항목
##   first        첫 25초 프레임 준비 최대          soak      긴 연주 중 메모리·예약 큐
##   startup      시작 시간                        boottime  곡·효과음 불러오기 시간
##   mem          텍스처 메모리                    fontchk   대체 글꼴    winchk  최소 창 크기
extends Node

var m          # main
var A: PackedStringArray
var sim := 0.0
var last_e := -1.0
var dir := ""
var shot_i := 0
var shot_next := 1.0
var quit_at := -1.0
# 연출 시험
var fx_i := -1
var fx_t := 0.0
var fx_name := ""
var fx_shot := false
var ult_i := -1
var ult_plan := ["void", "issen", "cross", "season", "W", "A", "S", "D", "crush", "band", "flurry"]
var ult_keys: Array = []
var ult_started := false
var report: Array = []

var first_frame_ms := -1

func _ready() -> void:
	A = OS.get_cmdline_user_args()
	for a in A:
		if a.begins_with("gp="):
			gp = a.substr(3)
	if A.has("startup"):
		report.append("엔진 시작 → main 준비 %dms" % Time.get_ticks_msec())
	for a in A:
		if a.begins_with("shots="):
			dir = a.substr(6)
		elif a == "fallshot":
			fs_every = 1
		elif a.begins_with("fallshot="):
			fs_every = maxi(1, int(a.substr(9)))
		elif a.begins_with("juonly="):
			ju_only = int(a.substr(7))
		elif a.begins_with("recmix="):
			rec_sec = float(a.substr(7))
		elif a == "juiceoff" or a == "juice0":
			for j in Juice.LIST:
				if a == "juiceoff" or j.r > 0:
					Juice.off[j.id] = true
		elif a.begins_with("clearshot="):
			cs_every = maxi(1, int(a.substr(10)))
		if a.begins_with("quit="):
			quit_at = float(a.substr(5))
		if a.begins_with("novice="):
			nov_n = int(a.substr(7))
		elif a.begins_with("nseed="):
			seed(int(a.substr(6)))
		elif a.begins_with("nskill="):
			nov_skill = int(a.substr(7))
		elif a.begins_with("monkey="):
			mk_on = true
			mk.seed = int(a.substr(7))
			seed(int(a.substr(7)))

func now() -> int:
	return Time.get_ticks_usec()

var pf := {}

var pf_last_us := 0
var pf_fin := {} # 발도 시작·먹 화면 시작 직후 프레임 간격
func _perf_sample() -> void:
	var now_us := Time.get_ticks_usec()
	var gap: float = (now_us - pf_last_us) / 1000.0 if pf_last_us > 0 else 0.0
	pf_last_us = now_us
	var k: String = m.mode
	if not m.qte.is_empty() or not m.fin.is_empty():
		k = "fin"
		# 셰이더를 처음 쓰는 프레임의 끊김은 그다음 프레임 간격에 보인다
		if not m.fin.is_empty():
			var ink: bool = m.fin.t >= m.FIN_CUT
			var key := "먹 화면 시작" if ink else "발도 시작"
			if not pf_fin.has(key):
				pf_fin[key] = []
			if pf_fin[key].size() < 4:
				pf_fin[key].append(snappedf(gap, .1))
	elif m.falls.size():
		k = "fall"
	elif m.g != null and m.g.u != null:
		k = "ult"
	elif m.g != null and m.mode == "play" and m.g.foes.any(func(f): return f.d.has("boss") and f.hp > 0):
		k = "boss"
	var pt: float = m.prep_us / 1000.0
	var dc: float = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	var it: int = m.X.idx + 1 + m.w.idx + 1
	if not pf.has(k):
		pf[k] = {"n": 0, "pt": 0.0, "ptmax": 0.0, "dc": 0.0, "dcmax": 0.0, "it": 0.0, "itmax": 0}
	var r: Dictionary = pf[k]
	r.n += 1
	r.pt += pt
	r.ptmax = maxf(r.ptmax, pt)
	r.dc += dc
	r.dcmax = maxf(r.dcmax, dc)
	r.it += it
	r.itmax = maxi(r.itmax, it)
	r.gapmax = maxf(r.get("gapmax", 0.0), gap)

var first_t := -1.0
var first_prep := 0.0
var first_dt := 0.0
var first_list: Array = []

var play_frames := 0
var mode_frames := {}
var gp := "g"

## 회귀 그림 찍기 (fixed 와 함께). 연주 프레임 golden_at 마다, 강화 화면·결과 화면·오프닝은 들어선 뒤 정해진 프레임에
var gold_cut := false
## 보스 쓰러짐(61번): 보스를 베면 slices가 아니라 falls, 강화 화면·엔딩 전에 falls가 빔
var fc_seen := 0
var fc_bad: Array = []
var fc_prev := ""
var fc_how := ""
var fc_fin := false # 발도 성공 연출을 봤는지
var fc_s0 := -1 # QTE가 시작될 때 점수
var fc_bonus := -1 # 발도 보너스
var fc_snd := {} # 발도 소리를 부른 연출 시각
## qtequit: 발도 도중(QTE 한 키 뒤, retry면 발도 연출 중) 쉼표 → Q(retry면 R). 처음 화면·새 판에 qte·fin·falls가 남지 않아야 한다 (QTEQUITOK)
var qq_state := 0
var qq_t := 0.0
func _qtequit() -> bool:
	var retry := A.has("retry")
	var late := retry or A.has("late") # 발도 연출 중에
	if qq_state == 0:
		if (not late and m.qte.get("go", false) and m.qte.i == 1) or (late and not m.fin.is_empty() and m.fin.t > .45):
			m.key("Escape", now())
			var p: bool = m.paused
			m.key("R" if retry else "Q", now())
			report.append("발도 중 쉼표 %s → %s → 화면 %s" % [p, "R" if retry else "Q", m.mode])
			if dir != "":
				_shot_go("qq_after")
			qq_t = sim
			qq_state = 1
			return true
		return false
	if qq_state == 1:
		if sim > qq_t + 3.0:
			if dir != "":
				_shot_go("qq_3s")
			var clean: bool = m.qte.is_empty() and m.fin.is_empty() and m.falls.is_empty()
			var want := "play" if retry else "title"
			var stage_ok: bool = (not retry) or m.g.stage == 0
			report.append("3초 뒤 화면 %s, qte·fin·falls 비었음 %s, 처음 스테이지 %s %s" % [m.mode, clean, stage_ok, "QTEQUITOK" if clean and m.mode == want and stage_ok and not m.paused else "QTEQUITBAD"])
			qq_state = 2
			_finish()
		return true
	return true

## qtepause: 발도 QTE 중 ESC 쉼표 → 2.5초 뒤 풀기, 발도 연출 중 포커스 잃음 → 1.5초 뒤 풀기. 그래도 발도가 성공해야 한다 (fallcheck와 함께, QTEPAUSEOK)
var qp_state := 0
var qp_t := 0.0
var qp_log: Array = []
func _qtepause() -> bool:
	match qp_state:
		0:
			if m.qte.get("go", false) and m.qte.i == 1:
				m.key("Escape", now())
				qp_log.append(m.paused) # QTE 중 ESC → 쉼표
				qp_t = sim
				qp_state = 1
				return true
		1:
			if sim > qp_t + 2.5:
				qp_log.append(not m.qte.is_empty()) # 쉼표 동안 박자가 지나 실패하지 않았다
				m.key("Escape", now())
				qp_log.append(not m.paused) # ESC로 풀림
				qp_state = 2
			return true
		2:
			if not m.fin.is_empty() and m.fin.t > .2:
				m.bot = false
				m.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
				m.bot = true
				qp_log.append(m.paused) # 발도 연출 중 포커스 잃음 → 쉼표
				qp_t = sim
				qp_state = 3
				return true
		3:
			if sim > qp_t + 1.5:
				var ft: float = m.fin.get("t", -1.0)
				m.key("Escape", now())
				qp_log.append(not m.paused and ft < .5) # 풀림, 쉼표 동안 연출이 흐르지 않았다
				qp_state = 4
			return true
	return false

func _fallcheck() -> void:
	var md: String = m.mode
	if fc_how == "" and not m.qte.is_empty(): # 보스를 벤 순간(QTE가 생길 때) 필살기 중이었는지
		fc_how = "필살기" if (m.g != null and m.g.u != null) else "베기"
	if m.qte.get("go", false) and fc_s0 < 0:
		fc_s0 = int(m.g.score)
	if not m.fin.is_empty():
		fc_fin = true
		if fc_bonus < 0:
			fc_bonus = int(m.fin.bonus)
		# 발도 소리를 부르는 순간(연출 시계 fin.t): 찰칵(납도)·베는 소리
		if m.fin.get("click", false) and not fc_snd.has("click"):
			fc_snd.click = m.fin.t
		if m.fin.get("cut", false) and not fc_snd.has("cut"):
			fc_snd.cut = m.fin.t
	if m.falls.size():
		if fc_how == "":
			fc_how = "필살기" if (m.g != null and m.g.u != null) else "베기"
		fc_seen = maxi(fc_seen, m.falls.size())
		for fa in m.falls:
			if not Core.FOE[fa.k].has("boss"):
				fc_bad.append("보스 아닌 것 " + str(fa.k))
	for s in m.slices:
		if s.boss and not fc_bad.has("보스가 갈라짐"):
			fc_bad.append("보스가 갈라짐")
	if md != fc_prev and (md == "up" or md == "win") and m.falls.size():
		fc_bad.append("%s 화면인데 쓰러짐이 남음" % md)
	if md != fc_prev and (md == "up" or md == "win"):
		if fc_fin:
			# 발도 보너스가 점수에 들어가고, 엔딩이면 최고 점수에도 들어간다
			if int(m.g.score) < fc_s0 + fc_bonus:
				fc_bad.append("점수 %d < QTE 전 %d + 보너스 %d" % [int(m.g.score), fc_s0, fc_bonus])
			if md == "win" and int(m.sget("best", 0)) < int(m.g.score):
				fc_bad.append("최고 점수 %d < 점수 %d" % [int(m.sget("best", 0)), int(m.g.score)])
			report.append("발도 보너스 %d, QTE 전 점수 %d → %s 화면 점수 %d, 최고 점수 %d" % [fc_bonus, fc_s0, md, int(m.g.score), int(m.sget("best", 0))])
			if fc_snd.size() == 2:
				# fin_step은 프레임마다 문턱을 넘었는지 보므로 소리는 문턱보다 한 프레임 안에서 늦게 불린다
				var ck: float = m.FIN_CUT * .8 # 찰칵은 넷째 박, 베는 소리는 다섯째 박(TODO 270)
				report.append("발도 소리 부른 시각: 찰칵 %.3f초(넷째 박 %.3f), 베는 소리 %.3f초(다섯째 박 %.3f) — 늦음 %.1f·%.1fms" % [fc_snd.click, ck, fc_snd.cut, m.FIN_CUT, (fc_snd.click - ck) * 1000, (fc_snd.cut - m.FIN_CUT) * 1000])
		var want_fin: bool = not (A.has("qtefail") or A.has("qtemiss"))
		if fc_fin != want_fin:
			fc_bad.append("발도 성공 %s(기대 %s)" % [fc_fin, want_fin])
		if A.has("qtepause"):
			var pok: bool = qp_log.size() == 5 and not qp_log.has(false) and fc_fin
			report.append("발도 중 쉼표 %s %s" % [str(qp_log), "QTEPAUSEOK" if pok else "QTEPAUSEBAD"])
		var ok: bool = fc_seen > 0 and fc_bad.is_empty()
		report.append("보스 쓰러짐 %d(%s로 끝냄, 발도 %s), 문제 %s %s" % [fc_seen, fc_how, "성공" if fc_fin else "실패", str(fc_bad), "FALLOK" if ok else "FALLBAD"])
		_finish()
	fc_prev = md

## fallshot(=n): 보스를 벤 뒤 QTE·발도·쓰러짐 동안 n프레임마다(기본 1) shots=폴더에 fall00001.png… — tools/boss_preview.sh 가 영상으로 만든다
var rec_sec := 0.0
var fs_every := 0
var fs_n := 0
func _fallshot() -> void:
	if m.falls.size() or not m.qte.is_empty() or not m.fin.is_empty():
		fs_n += 1
		if (fs_n - 1) % fs_every == 0:
			_shot_go("fall%05d" % fs_n)

var gs_n := 0
func _gateshot() -> void:
	if m.mode == "play" and m.open_rest >= 0:
		if m.now_ms - m.open_ms < 640:
			gs_n += 1
			if dir != "" and gs_n % 4 == 1:
				_shot_go("gate_%04d" % int(m.now_ms - m.open_ms))
		else:
			report.append("스테이지 %d이 열림, 벤 그림 %d %s" % [m.g.stage + 1, m.open_rest, "GATEOK" if m.g.stage == m.open_rest + 1 and gs_n > (30 if A.has("fixed") else 4) else "GATEBAD"])
			_finish()

var tp_state := 0
var tp_t0 := 0.0
var tp_min := 9.0
func _tapecheck() -> bool:
	match tp_state:
		0:
			if m.mode == "play" and m.st() > 6.0:
				m.g.state = "dead"
				m.g.emit("dead", {"t": m.st()})
				tp_state = 1
				tp_t0 = sim
			return false
		1:
			tp_min = minf(tp_min, m.snd.players[0].pitch_scale)
			if sim > tp_t0 + 3.0:
				_expect(m.mode == "dead" and tp_min < .4, "쓰러짐: 곡의 빠르기가 %.2f배까지 떨어짐" % tp_min)
				_expect(m.snd.bend < 0 and is_equal_approx(m.snd.players[0].pitch_scale, 1.0) and m.snd.mus > .5, "다시 제 빠르기, 반주 크기 %.2f" % m.snd.mus)
				m.key("J", now())
				tp_state = 2
				tp_t0 = sim
			return true
		2:
			if sim > tp_t0 + 4.0:
				_expect(m.mode == "play" and absf(m.st() - 4.0) < .15, "새 판의 곡 시계 %.2f초(4초쯤이어야 함)" % m.st())
				tp_state = 3
				tp_t0 = sim
				m.g.state = "dead"
				m.g.emit("dead", {"t": m.st()})
			return true
		3:
			if m.vt > m.endAt + 1.12: # 누를 수 있게 되자마자 다시 달려도(반주가 돌아오는 중)
				m.key("J", now())
				tp_state = 4
				tp_t0 = sim
			return true
		4:
			if sim > tp_t0 + 2.0:
				_expect(m.mode == "play" and m.snd.bend < 0 and is_equal_approx(m.snd.players[0].pitch_scale, 1.0) and m.snd.mus > .6 and m.snd.lp_t > 19000, "멎기 전에 다시 달려도 곡이 멀쩡함(크기 %.2f)" % m.snd.mus)
				report.append("끊기는 가락 %s" % ("TAPEOK" if fl_ok == 0 else "TAPEBAD"))
				_finish()
			return true
	return false

var mt_n := 0
var mt := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var mt_max := 0.0
func _meter() -> void:
	if m.mode != "play" or m.g == null or m.freeze > 9:
		return
	var c: Vector3 = m.cam
	mt_n += 1
	var d := Vector2(c.x, c.y).length()
	mt[0] += d
	mt[1] += c.z - 1
	mt[2] += m.flash * .5
	mt[3] += m.parts.size()
	mt[4] += 1.0 if d > 3 else 0.0
	mt[5] += 1.0 if m.impact > 0 else 0.0
	mt_max = maxf(mt_max, d)

func _meter_say() -> void:
	var k := maxf(1, mt_n)
	report.append("METER %d프레임 · 화면 밀림 평균 %.2f 최대 %.1f(단위 1/480폭) · 3단위 넘게 밀린 때 %.1f%% · 다가감 평균 %.2f%% · 번쩍임 평균 %.1f%% · 흑백 %.1f%% · 떠 있는 조각 평균 %.1f" % [mt_n, mt[0] / k, mt_max, mt[4] / k * 100, mt[1] / k * 100, mt[2] / k * 100, mt[5] / k * 100, mt[3] / k])

var rx_t := -1.0
var rx: AudioEffectRecord
func _recmix(sec: float) -> void:
	if m.mode == "play" and rx == null:
		rx = AudioEffectRecord.new()
		AudioServer.add_bus_effect(0, rx)
		rx.set_recording_active(true)
		rx_t = sim
	elif rx != null and rx_t >= 0 and sim > rx_t + sec:
		rx_t = -1.0
		rx.set_recording_active(false)
		rx.get_recording().save_to_wav(dir + "/mix.wav")
		report.append("RECMIX %.0f초 녹음, 스테이지 %d" % [sec, m.g.stage + 1 if m.g != null else 0])
		_finish()

var ci_state := 0
var ci_t := 0.0
var ci_ticks: Array = []
var ci_st := 0.0
var ci_off := []
var ci_pre := -1
func _judged() -> int:
	return m.g.st.perfect + m.g.st.great + m.g.st.good + m.g.st.off

func _countin() -> bool: # 참이면 이 프레임은 봇이 치지 않는다
	if dir != "" and m.mode == "play" and m.now_ms - m.open_ms < 610 and int(sim * 60) % 4 == 0:
		_shot_go("start_%04d" % int(m.now_ms - m.open_ms))
	if m.mode != "play" or m.g == null:
		return false
	match ci_state:
		0:
			if m.g.st.songs >= 2 and m.g.phrase != null:
				ci_st = m.st()
				m.key("Escape", now())
				ci_state = 1
				ci_t = sim
				ci_off = [m.g.st.off, m.g.st.perfect]
			return false
		1:
			if sim > ci_t + 1.0:
				m.key("Escape", now())
				_expect(not m.paused and m.count_to > 0, "쉼표를 풀면 세기 시작")
				ci_state = 2
				ci_t = sim
				ci_ticks = []
			return true
		2, 4:
			if m.count_n > ci_ticks.size():
				ci_ticks.append(m.now_ms)
				if dir != "":
					_shot_go("count_%d_%d" % [ci_state, m.count_n])
			if ci_state == 2 and ci_ticks.size() == 2 and sim > ci_t + .9: # 세는 중 다시 쉼표 → 다시 풀기
				m.key("Escape", now())
				_expect(m.paused and m.count_to == 0.0 and absf(m.st() - ci_st) < .02, "세는 중 ESC → 다시 쉼표, 곡은 그대로")
				ci_state = 3
				ci_t = sim
				return true
			if ci_state == 4 and ci_pre < 0 and m.count_to > 0 and m.count_to - m.now_ms < 60: # 이어지기 바로 앞에 친 키(TODO 307)
				ci_pre = _judged()
				m.key("J", now())
				_expect(_judged() == ci_pre, "세는 중에는 아직 판정하지 않음")
			elif ci_pre >= 0 and m.count_to == 0.0:
				_expect(_judged() == ci_pre + 1, "이어지기 바로 앞(60ms 안)에 친 키가 이어진 뒤 판정됨")
				ci_pre = -2
			if m.count_to > 0:
				_expect(absf(m.st() - ci_st) < .02, "세는 동안 곡이 멈춰 있음 (%.3f)" % (m.st() - ci_st)) if m.count_n == 1 and ci_ticks[-1] == m.now_ms else null
				return true
			if ci_state == 4 and ci_ticks.size() == 3:
				# 이어진 뒤 첫 박이 셋째 셈에서 정확히 한 박 뒤인지
				var b: float = m.bt()
				if floorf(m.st() / b) > floorf(ci_st / b): # 쉬기 전의 다음 박이 왔다
					var gap: float = (m.now_ms - fposmod(m.st() / b, 1.0) * b * 1000 - ci_ticks[2]) / 1000.0
					_expect(absf(gap - b) < .03 and absf(ci_ticks[1] - ci_ticks[0] - b * 1000) < (20 if A.has("fixed") else 100), "셈 %.3f·%.3f초, 셋째 셈 → 곡의 첫 박 %.3f초 (한 박 %.3f초)" % [(ci_ticks[1] - ci_ticks[0]) / 1000, (ci_ticks[2] - ci_ticks[1]) / 1000, gap, b])
					ci_state = 5
					ci_t = sim
				return m.st() < ci_st + .01
			return false
		3:
			if sim > ci_t + .5:
				m.key("Escape", now())
				ci_state = 4
				ci_t = sim
				ci_ticks = []
			return true
		5:
			if sim > ci_t + 6.0:
				var d: int = m.g.st.perfect - ci_off[1]
				_expect(d >= 6 and m.g.st.off - ci_off[0] <= 1, "그 뒤 6초 동안 PERFECT %d, 엇나감 %d" % [d, m.g.st.off - ci_off[0]])
				m.key("Escape", now())
				m.key("R", now())
				_expect(m.mode == "play" and not m.paused and m.count_to == 0.0 and m.g.st.songs == 0, "쉼표에서 R → 세지 않고 바로 새 판")
				report.append("세어 주기 %s" % ("COUNTOK" if fl_ok == 0 else "COUNTBAD"))
				_finish()
			return false
	return false

var cs_every := 0
var cs_n := 0
var cs_t0 := -1.0
var cs_cut := -1.0
func _clearshot() -> void:
	if m.mode == "up":
		report.append("CLEARSHOT 마지막 적을 벤 뒤 %.2f박에 갈라짐, 깬 뒤 %.2f초에 강화 화면 %s" % [cs_cut, m.vt - m.endAt, "CLEAROK" if (cs_cut >= .95 and cs_cut < 3.6 and m.stands.is_empty()) or not Juice.on("click") else "CLEARBAD"])
		_finish()
		return
	if m.g == null or not (m.mode == "cleared" or m.stands.size() or cs_n > 0):
		return
	if cs_t0 < 0:
		cs_t0 = m.stands[0].t0 if m.stands.size() else m.st()
	if m.slices.size() and cs_cut < 0:
		cs_cut = (m.st() - cs_t0) / m.bt()
	cs_n += 1
	if dir != "" and (cs_n - 1) % cs_every == 0:
		_shot_go("clear%04d" % cs_n)

## finresize: 먹 화면 동안 창 크기 1600×900 → 세로 800×1000 → F11 두 번 → 되돌림. 찍은 그림으로 먹 화면이 창을 꽉 채우는지 본다 (shots=폴더)
var fr_i := 0
var fr_w0 := Vector2i.ZERO
func _finresize() -> void:
	if m.fin.is_empty():
		return
	var ft: float = m.fin.t - m.FIN_CUT
	var steps := [[.20, "big"], [.30, "shot_big"], [.42, "tall"], [.52, "shot_tall"], [.62, "f11"], [.74, "back"], [.82, "shot_back"]]
	if fr_i >= steps.size() or ft < steps[fr_i][0]:
		return
	var st: String = steps[fr_i][1]
	fr_i += 1
	match st:
		"big":
			fr_w0 = get_window().size
			get_window().size = Vector2i(1600, 900)
		"tall":
			get_window().size = Vector2i(800, 1000)
		"f11":
			m.key("F11", now())
			m.key("F11", now())
		"back":
			get_window().size = fr_w0
		_:
			_shot_go("fr_" + st.substr(5))
	report.append("먹 화면 %.2f초에 %s (창 %s)" % [ft, st, get_window().size])

## 발도 장면을 정해진 순간에 찍는다: <접두어>_qte(첫 키를 친 뒤), _ink(먹 화면이 어긋난 채), _back(칼을 넣고 선 모습, 보스는 아직 서 있음), _fail(실패 '단죄' 카드)
var iai_shot := {}
func _iai_shots(pre: String) -> void:
	if m.qte.get("go", false) and m.qte.i == 1 and not iai_shot.has("q"):
		iai_shot.q = true
		_shot_go(pre + "_qte")
	if not m.fin.is_empty():
		var ft: float = m.fin.t
		if ft >= m.FIN_CUT + .46 and not iai_shot.has("i"):
			iai_shot.i = true
			_shot_go(pre + "_ink")
		if ft >= m.FIN_CUT + m.FIN_CUT_LEN + .45 and not iai_shot.has("b"):
			iai_shot.b = true
			_shot_go(pre + "_back")
	if m.cut != null and m.cut.get("name", "") == "단죄" and m.vt - m.cut.t > m.cut.T * .45 and not iai_shot.has("f"):
		iai_shot.f = true
		_shot_go(pre + "_fail")

func _golden() -> void:
	var md: String = m.mode
	if A.has("goldend") or A.has("goldfail"):
		_iai_shots(gp)
		if A.has("goldfail"): # 발도 실패 판은 '단죄' 카드 한 장만 찍고 끝낸다
			if iai_shot.has("f"):
				_finish()
			return
	if A.has("goldend"):
		# 처음 화면 1장, 컷인 1장, 엔딩 2장 (glass stage=5와 함께)
		var em: String = "ending" if (md == "open" and m.film == 1) else md
		mode_frames[em] = mode_frames.get(em, 0) + 1
		var k: int = mode_frames[em]
		if em == "title" and k == 40:
			_shot_go(gp + "_title")
		if not gold_cut and m.cut != null and m.vt - m.cut.t > m.cut.T * .45:
			gold_cut = true
			_shot_go(gp + "_cut")
		if em == "ending" and k in [300, 1200]:
			_shot_go("%s_ending%04d" % [gp, k])
		if em == "win" and k == 170: # 결과 정산이 끝난 뒤(TODO 289)
			_shot_go(gp + "_win") # 엔딩 뒤 이긴 결과 화면(결과 장면 그림)
		if em == "win" and k > 175:
			_finish()
		return
	mode_frames[md] = mode_frames.get(md, 0) + 1
	var n: int = mode_frames[md]
	if md == "play":
		play_frames = n
		if n in golden_at:
			_shot_go("%s%04d" % [gp, n])
		if n > golden_at[-1] + 5 and not A.has("die") and not A.has("toup"):
			_finish()
	elif md == "up" and n == 60:
		_shot_go(gp + "_up")
	elif md == "up" and n == 64 and A.has("toup"):
		_finish()
	elif md == "cleared" and n == 36 and m.g.stage == 0:
		_shot_go(gp + "_clear") # 1스테이지를 깬 뒤 칼을 넣는 자세
	elif md == "dead" and n == 170: # 결과 정산이 끝난 뒤(TODO 289)
		_shot_go(gp + "_dead")
	elif md == "dead" and n == 180:
		_finish()
	if A.has("goldop") and md != "open" and mode_frames.get("open", 0) > 0:
		_finish() # 오프닝만 찍는다
		return
	if md == "open" and A.has("goldop"):
		if n in [60, 330, 700, 1100, 1500]:
			_shot_go("%s_open%04d" % [gp, n])
		if n > 1505:
			_finish()
var golden_at := [90, 400, 700, 1000, 1300, 1600, 1900, 2200, 2500]

func _process(delta: float) -> void:
	if A.has("startup") and first_frame_ms < 0:
		first_frame_ms = Time.get_ticks_msec()
		report.append("엔진 시작 → 첫 화면 %dms (그중 main 준비 %.0fms)" % [first_frame_ms, m.ready_ms])
	if A.has("fixed"):
		delta = 1.0 / 60.0
	sim += delta
	if A.has("finshots"):
		_iai_shots("iai")
	if fs_every > 0:
		_fallshot()
	if cs_every > 0:
		_clearshot()
	if A.has("meter"):
		_meter()
	if rec_sec > 0:
		_recmix(rec_sec)
	if A.has("countin") and _countin():
		return
	if A.has("gateshot"):
		_gateshot()
	if A.has("tapecheck") and _tapecheck():
		return
	if A.has("finresize"):
		_finresize()
	if A.has("fallcheck"):
		_fallcheck()
	if A.has("golden"):
		_golden()
	if A.has("hitshot"):
		_hitshot()
	if A.has("songs") and not songs_done and m.mode == "play" and sim > 1.0:
		songs_done = true
		_songs_check()
	if A.has("first") and m.mode == "play":
		if first_t < 0:
			first_t = sim
		if sim - first_t < 25.0:
			first_prep = maxf(first_prep, m.prep_us / 1000.0)
			first_dt = maxf(first_dt, delta * 1000.0)
			first_list.append(m.prep_us / 1000.0)
		elif first_list.size() > 0:
			first_list.sort()
			report.append("첫 25초: 준비 최대 %.2fms, 상위 5개 %s, 프레임 간격 최대 %.1fms" % [first_prep, str(first_list.slice(-5).map(func(x): return snappedf(x, .01))), first_dt])
			first_list = []
			_finish()
	if A.has("perf") and sim > 5:
		_perf_sample()
	if A.has("voices"):
		var n := 0
		for p in m.snd.pool:
			if p.playing:
				n += 1
		poly_max = maxi(poly_max, n)
		if m.snd.slog == null:
			m.snd.slog = []
		for e in m.snd.slog: # 같은 소리가 얼마나 되풀이되는지(TODO 307)
			var nm: String = e.get_slice(" ", 0)
			var v: Array = vo.get(nm, [0, 0, -9.0])
			v[0] += 1
			if sim - v[2] < .7:
				v[1] += 1
			v[2] = sim
			vo[nm] = v
		m.snd.slog.clear()
	if mk_on:
		_monkey(delta)
	if quit_at > 0 and sim > quit_at:
		_finish()
		return
	_step()
	if dir != "" and sim >= shot_next and not A.has("fx") and not A.has("ultfx") and not A.has("golden"):
		shot_next = sim + 1.7
		shot_i += 1
		_shot_go("s%03d_%s" % [shot_i, m.mode])
	if A.has("log") and Engine.get_process_frames() % 60 == 0 and m.g != null:
		print("LOG t=%.2f mode=%s stage=%d hp=%.0f foes=%d" % [m.st(), m.mode, m.g.stage, m.g.hp, m.g.alive().size()])

var poly_max := 0
var vo := {} # 소리 이름 → [몇 번, 0.7초 안에 되풀이된 번, 마지막 때]
var hint_last := "?" # hintlog: 지금 화면 위 안내 글
var hint_sec := {} # hintlog: 안내 글마다 보인 시간(초)
var hint_parry_strikes := 0 # hintlog: 쳐내기 안내가 떠 있는 동안 다가온 공격 수
var hint_seen_strikes := {}

var finished := false

func _finish() -> void:
	# 끝내는 중(quit_clean이 두 프레임 기다림)에 다시 불려도 한 번만 알린다 — 화면 없이(--headless) 돌리면 보스 쓰러짐 줄이 두 번 찍혔다
	if finished:
		return
	finished = true
	if mk_on:
		_monkey_say()
	if A.has("meter"):
		_meter_say()
	if A.has("textbox"):
		report.append("글자 겹침 %d쌍 %s" % [tb_pairs.size(), "TEXTOK" if tb_pairs.is_empty() else "TEXTBAD"])
	if A.has("numlog"):
		report.append("NUMS 피해 숫자 겹친 프레임 %d / %d, 한 프레임 최대 %d쌍, 떠 있는 숫자 최대 %d개·평균 %.1f개, 띄운 피해 합 %d / 난 피해 합 %d %s" % [nl_bad, nl_frames, nl_max, nl_vis_max, float(nl_vis_sum) / maxi(1, nl_frames), int(m.get("dmg_shown") if m.get("dmg_shown") != null else -1), int(m.get("dmg_made") if m.get("dmg_made") != null else -1), "SUMOK" if m.get("dmg_shown") != null and m.get("dmg_shown") == m.get("dmg_made") else "SUMBAD"])
	if A.has("hintlog") and m.g != null:
		var parts: Array = []
		for k in hint_sec:
			parts.append("%s=%.1fs" % [k if k != "" else "없음", hint_sec[k]])
		report.append("HINTSUM %s | 쳐내기 안내 중 다가온 공격 %d | songs=%d parry=%d hurt=%d stage=%d parried저장=%s" % [" ".join(parts), hint_parry_strikes, m.g.st.songs, m.g.st.parry, m.g.st.hurt, m.g.stage, str(m.sget("parried", false))])
	if A.has("voices"):
		report.append("효과음 동시 최대 %d / %d, 끊긴 소리 %d" % [poly_max, m.snd.pool.size(), m.snd.steals])
		var ks := vo.keys()
		ks.sort_custom(func(a, b): return vo[a][0] > vo[b][0])
		report.append("되풀이(%.0f초): %s" % [sim, " · ".join(ks.slice(0, 24).map(func(k): return "%s %d번(잇달아 %d)" % [k, vo[k][0], vo[k][1]]))])
	for k in pf:
		var r: Dictionary = pf[k]
		report.append("perf %-6s 프레임 %4d  준비 평균 %.2fms 최대 %.2fms  그리기 호출 평균 %.0f 최대 %.0f  캔버스 항목 평균 %.1f 최대 %d  프레임 간격 최대 %.1fms" % [k, r.n, r.pt / r.n, r.ptmax, r.dc / r.n, r.dcmax, r.it / r.n, r.itmax, r.get("gapmax", 0.0)])
	for k in pf_fin:
		report.append("perf %s 직후 프레임 간격 %s ms" % [k, str(pf_fin[k])])
	for r in report:
		print("REPORT ", r)
	report = []
	set_process(false)
	m.quit_clean.call_deferred()

## 아무 키나 마구 누르기(monkey). 화면·소리·연출의 상태가 서로 어긋나면 적어 둔다
var mk_on := false
var mk := RandomNumberGenerator.new()
var mk_n := 0
var mk_burst := 0
var mk_seen := {} # 화면마다 머문 초
var mk_bad := {} # 어긋남 → [프레임 수, 처음 본 때]
var mk_t := {} # 상태마다 이어진 초
var mk_last := ""
const MK_PLAY := "WASDJKWASDJKWASDJK     LLL"
const MK_ELSE := ["Escape", "Escape", "Escape", "Escape", "P", "Enter", "Enter", "1", "2", "3", "ArrowLeft", "ArrowRight", "ArrowUp", "ArrowDown", "R", "Q", "B", "B", "E", "N", "G", "G", "V", "V", "X", "X", "M", "F", "C", "O", "Backspace", "Tab"]

func _mk_for(k: String, on: bool, dt: float) -> float: # 그 상태가 이어진 시간
	mk_t[k] = mk_t.get(k, 0.0) + dt if on else 0.0
	return mk_t[k]

func _mk_ok(ok: bool, why: String) -> void:
	if ok:
		return
	if not mk_bad.has(why):
		mk_bad[why] = [0, sim]
		print("MONKEYSEE %.2f초 %s (mode=%s paused=%s)" % [sim, why, m.mode, m.paused])
	mk_bad[why][0] += 1

func _monkey(dt: float) -> void:
	if m.mode == "load":
		return
	mk_seen[m.mode] = mk_seen.get(m.mode, 0.0) + dt
	if mk_burst <= 0 and mk.randf() < .004: # 4초에 한 번쯤은 여러 키를 잇달아
		mk_burst = mk.randi_range(3, 14)
	if m.mode == "title" and mk_last != "title" and mk.randf() < .6: # 처음 화면에 돌아올 때마다 절반 넘게 도감에 들른다(봇이 곧바로 새 판을 시작하므로)
		m.key("B", now())
	mk_last = m.mode
	var p := .5 if mk_burst > 0 else .12 if m.mode == "book" or m.mode == "up" else .03
	if A.has("mkturn"):
		var turn: bool = m.mode != "play" or not m.qte.is_empty() or not m.fin.is_empty() or not m.stands.is_empty() or m.paused or m.count_to > 0 or m.now_ms - m.open_ms < 1500 or (m.g != null and m.g.u != null)
		p = .15 if turn else .001
	if mk.randf() < p:
		mk_burst -= 1
		var k: String = MK_PLAY[mk.randi() % MK_PLAY.length()] if mk.randf() < .6 else MK_ELSE[mk.randi() % MK_ELSE.size()]
		m.key(k, now())
		mk_n += 1
	var play: bool = m.mode == "play" or m.mode == "cleared"
	var held: bool = m.paused or m.count_to > 0
	_mk_ok(not play or m.snd.paused == held, "쉼표인데 소리가 나거나, 아닌데 소리가 멎어 있음")
	_mk_ok(play or not m.paused, "연주 밖에서 쉼표가 걸려 있음")
	_mk_ok(play or not m.snd.paused, "연주 밖에서 소리가 멎어 있음")
	_mk_ok(m.mode == "book" or Juice.demo.is_empty(), "도감을 나왔는데 손맛 보기가 남음")
	_mk_ok(not play or (is_finite(m.hero.x) and absf(m.hero.x) < 2000), "주인공 자리가 이상함")
	_mk_ok(m.mode == "up" or m.pickT < 0, "강화 화면 밖에서 카드가 골라지는 중")
	_mk_ok(play or m.mode == "book" or m.qte.is_empty(), "연주 밖에서 발도가 남음")
	_mk_ok(play or m.mode == "book" or m.fin.is_empty(), "연주 밖에서 발도 연출이 남음")
	_mk_ok(_mk_for("quiet", (m.mode == "title" or m.mode == "up" or (m.mode == "book" and m.qte.is_empty() and m.fin.is_empty() and m.g != null and m.g.u == null)) and m.snd.bend < 0, dt) < .5 or m.snd.mus_t > .7, "곡이 작아진 채 남음")
	_mk_ok(_mk_for("cleared", m.mode == "cleared" and not held, dt) < 25, "판이 끝났는데 넘어가지 않음")
	_mk_ok(_mk_for("count", m.count_to > 0, dt) < 3.5, "박을 세다가 멈춰 있음")
	_mk_ok(_mk_for("pick", m.pickT >= 0, dt) < 2, "고른 카드가 떠 있는 채 멈춤")
	_mk_ok(_mk_for("stand", play and not held and m.g != null and m.g.u == null and not m.stands.is_empty(), dt) < 6, "마지막 적이 갈라지지 않고 서 있음")
	var calm: float = _mk_for("calm", m.mode == "play" and not held and m.g != null and m.g.u == null and m.qte.is_empty() and m.fin.is_empty() and not (m.g.stage in [2, 5] and m.st() < 8 * m.bt()), dt) # 발도 동안과 보스가 들어설 때까지는 일부러 작아진다
	if calm > 1.5:
		_mk_ok(m.snd.bend < 0, "늘어지던 곡이 되돌아오지 않음")
		_mk_ok(m.snd.mus_t > .7, "필살기가 끝났는데 곡이 작음")
		_mk_ok(m.snd.lp_t > 19000, "연주 중인데 곡이 먹먹함")

func _monkey_say() -> void:
	var L := []
	for k in mk_seen:
		L.append("%s %.0f" % [k, mk_seen[k]])
	report.append("MONKEY 키 %d번, 머문 초(%s), 어긋남 %s %s" % [mk_n, ", ".join(L), str(mk_bad) if mk_bad.size() else "없음", "MONKEYOK" if mk_bad.is_empty() and mk_n > 50 else "MONKEYBAD"])

func _shot_go(nm: String) -> void:
	_shot.call_deferred(nm)

@warning_ignore("redundant_await")
func _shot(nm: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	img.save_png("%s/%s.png" % [dir, nm])

var sync_on := false
var sync_key := 0
var sync_pre := 0
var sync_pt := 0.0
var web_sync := OS.has_feature("web")
var sync_list: Array = []
var rec_m: AudioEffectRecord
var rec_s: AudioEffectRecord
var sync_end := 0.0

## 효과음이 박자 위에 떨어지는지: 곡 층과 효과음 버스를 동시에 녹음해 마디 첫 박의 북과 비교한다
func _sync() -> void:
	var snd = m.snd
	var bar: float = 4 * 60.0 / 112.0
	if not sync_on:
		# syncpause: 재기 전에 쉼표를 세 번 걸었다 푼다. synctape: 재기 전에 곡이 한 번 늘어진다(TODO 307)
		if A.has("syncpause") and sync_pre < 6:
			if snd.now_song() > .5 and sim > sync_pt:
				sync_pre += 1
				sync_pt = sim + .5 + randf() * .3
				snd.pause(sync_pre % 2 == 1)
			return
		if A.has("synctape") and sync_pre < 2:
			if snd.now_song() > .5 and sim > sync_pt:
				sync_pre += 1
				sync_pt = sim + 2.5
				if sync_pre == 1:
					snd.tape()
			return
		# syncafter=초: 곡이 그만큼 돈 뒤에 녹음을 시작한다(곡이 여러 번 돈 뒤에도 박자가 맞는지)
		for a in A:
			if a.begins_with("syncafter=") and snd.now_song() < float(a.substr(10)):
				return
		sync_on = true
		report.append("녹음 시작: 곡 시각 %.1f초" % snd.now_song())
		snd.muffle(false)
		snd.lp_t = 20000
		snd.lp = 20000
		snd.level(0)
		if not web_sync: # 웹판에서는 버스 녹음이 되지 않아 브라우저 쪽에서 녹음한다(tests/web_sync.js)
			rec_m = AudioEffectRecord.new()
			rec_s = AudioEffectRecord.new()
			AudioServer.add_bus_effect(1, rec_m)
			AudioServer.add_bus_effect(2, rec_s)
			rec_m.set_recording_active(true)
			rec_s.set_recording_active(true)
		var k0 := int(ceil((snd.now_song() + 1.0) / bar))
		for i in range(10):
			var early := randf() * .06
			sync_list.append({"at": (k0 + i) * bar, "kind": "near" if i % 2 == 0 else "at", "early": early, "done": false})
		sync_end = (k0 + 10) * bar + 1.0
		if web_sync:
			print("SYNCPLAN " + JSON.stringify({"bar": bar, "list": sync_list}))
			return
		var f := FileAccess.open(dir + "/sync_plan.json", FileAccess.WRITE)
		f.store_string(JSON.stringify({"bar": bar, "list": sync_list}))
		f.close()
		return
	var ns: float = snd.now_song()
	snd.web_raw = A.has("rawkey")
	if web_sync and m.last_key == "V" and m.last_ts != sync_key: # 브라우저가 보낸 키(tests/web_sync.js)를 언제 누른 것으로 아는지
		sync_key = m.last_ts
		print("SYNCKEY %.3f" % (float(JavaScriptBridge.eval("performance.now()")) - (Time.get_ticks_usec() - m.last_ts) / 1000.0))
	if web_sync and Engine.get_process_frames() % 5 == 0: # 브라우저의 소리 시계와 게임이 아는 곡 시각을 나란히
		print("SYNCCLK %s %.5f %.5f %.5f" % [str(JavaScriptBridge.eval("window.__ctx ? window.__ctx.currentTime : 0")), snd.now_song(), snd.mix_pos(), snd.time()])
	for e in sync_list:
		if e.done:
			continue
		if e.kind == "near" and ns >= e.at - e.early:
			e.done = true
			snd.parry(e.at)
		elif e.kind == "at" and ns >= e.at - .5:
			e.done = true
			snd.finish(e.at, 1, false)
	if ns > sync_end:
		if web_sync:
			report.append("SYNCEND")
			_finish()
			return
		rec_m.set_recording_active(false)
		rec_s.set_recording_active(false)
		rec_m.get_recording().save_to_wav(dir + "/sync_music.wav")
		rec_s.get_recording().save_to_wav(dir + "/sync_sfx.wav")
		_finish()

var clk_prev := -1.0
var clk_n := 0
var clk_next := 3.0
var clk_bad := 0
var clk_switch := false
var clk_jit_max := 0.0
var clk_jit_sum := 0.0
var clk_jit_n := 0

## 곡 시계 점프 시험: 3초마다 스테이지(곡)를 바꾸며 매 프레임 곡 시간이 매끈한지 본다
func _clock(g) -> void:
	_keep_alive(g)
	var t: float = m.st()
	var dt := get_process_delta_time()
	if clk_prev >= 0 and not clk_switch:
		var d := t - clk_prev
		if d < -0.001 or d > dt + .06:
			clk_bad += 1
			report.append("jump n=%d prev=%.3f t=%.3f dt=%.3f" % [clk_n, clk_prev, t, dt])
	if clk_prev >= 0 and not clk_switch:
		var j := absf((t - clk_prev) - dt)
		clk_jit_max = maxf(clk_jit_max, j)
		clk_jit_sum += j
		clk_jit_n += 1
	clk_switch = false
	clk_prev = t
	if sim > clk_next:
		clk_next = sim + 3.0
		clk_n += 1
		if clk_n > 20:
			report.append("clock switches=20 bad=%d  프레임당 흔들림 평균 %.2fms 최대 %.2fms (장치 %s, 벽시계 %s)" % [clk_bad, clk_jit_sum / maxi(1, clk_jit_n) * 1000, clk_jit_max * 1000, AudioServer.get_driver_name(), m.snd.wall])
			_finish()
			return
		m.start_stage([2, 3, 5, 0, 1][clk_n % 5])
		clk_switch = true
		clk_prev = -1.0

var cal_n := 0
var cal_last := -1

## 박자 맞추기 시험: 박보다 정확히 40ms 늦은 시각의 입력 16개를 넣으면 보정값이 +40ms 근처가 되어야 한다
func _calib() -> void:
	if m.mode == "title" and sim > 6.5 and cal_n == 0:
		m.key("C", now())
		cal_n = 1
		return
	if m.mode == "calib":
		var b: float = m.bt()
		var t: float = m.snd.time()
		var k := int(floor(t / b))
		if k != cal_last and t - k * b > .02 and t - k * b < .2:
			cal_last = k
			# 같은 프레임 안의 시각: time(ts) = est + (ts - frame_us)/1e6 - lat → 박 + 40ms 가 되는 ts
			var want := k * b + .040
			var ts: int = m.snd.frame_us + int((want - (m.snd.est - m.snd.lat())) * 1e6)
			m.key("J", ts)
	elif m.mode == "title" and cal_n == 1 and m.calib != null and m.calib.size() >= 16:
		report.append("calib cal=%+.1fms" % (m.cal * 1000))
		m.cal = 0.0
		m.sset("cal", 0.0) # 다른 시험에 영향이 없게 되돌린다
		_finish()

var tr_step := 0
func _train_test() -> void:
	if m.mode == "title" and sim > 6.2 and tr_step == 0:
		m.moon = 100
		m.train = {}
		m.key("T", now())
		_expect(m.mode == "train", "T → 수련 화면")
		m.key("J", now()) # 체력 1단 (달빛 -20 → 80)
		m.key("S", now())
		m.key("J", now()) # 위력 1단 (달빛 -20 → 60)
		_expect(m.moon == 60 and m.train.get("hp", 0) == 1 and m.train.get("atk", 0) == 1, "수련 강화 및 달빛 차감")
		var gg := Core.Game.new({"train": m.train})
		_expect(is_equal_approx(gg.maxhp, 110.0) and is_equal_approx(gg.mult(), 1.05), "수련이 규칙에 반영됨")
		tr_step = 1
		return
	if m.mode == "train" and tr_step == 1 and sim > 6.4:
		if dir != "":
			_shot_go("train_ui")
		tr_step = 2
		return
	if m.mode == "train" and tr_step == 2 and sim > 6.6:
		m.key("R", now()) # 모두 되돌리기 (달빛 100 복구)
		_expect(m.moon == 100 and m.train.is_empty(), "R → 수련 되돌리기 및 달빛 환불")
		m.key("Escape", now())
		_expect(m.mode == "title", "ESC → 처음 화면")
		m.moon = 0
		report.append("수련 %s" % ("TRAINOK" if fl_ok == 0 else "TRAINBAD"))
		tr_step = 3
		_finish()

## 저장 시험: save1 은 설정을 바꾸고 끝내고, save2 는 다시 읽은 값을 보고한다
func _save_test() -> bool:
	if m.mode != "title":
		return false
	if A.has("save1"):
		m.easy = false # 앞의 시험이 남긴 설정과 상관없이 같은 값에서 시작한다
		m.guide = true
		m.shakeOn = true
		m.keyAll = false
		m.key("E", now())
		m.key("G", now())
		m.key("V", now())
		m.key("X", now())
		var u: Dictionary = m.sget("ult", {})
		u["band"] = u.get("band", 0) + 1
		m.sset("ult", u)
		m.sset("best", 4321)
		report.append("save1 easy=%s guide=%s shake=%s keyall=%s" % [m.easy, m.guide, m.shakeOn, m.keyAll])
		_finish()
		return true
	if A.has("save2"):
		var c := ConfigFile.new()
		c.load("user://save.cfg")
		report.append("save2 easy=%s guide=%s shake=%s best=%s ult=%s | game easy=%s guide=%s shake=%s keyall=%s" % [c.get_value("cp", "easy", null), c.get_value("cp", "guide", null), c.get_value("cp", "shake", null), c.get_value("cp", "best", null), c.get_value("cp", "ult", null), m.easy, m.guide, m.shakeOn, m.keyAll])
		_finish()
		return true
	return false

var tc_state := 0
var tc_t := 0.0
var qt_i := -1 # qtetouch: 마지막으로 누른 QTE 키 순번

func _tap(x: float, y: float) -> void:
	var e := InputEventScreenTouch.new()
	e.pressed = true
	# 480x270 좌표 → 960x540 → 실제 창 좌표 (창 크기·레터박스 반영)
	e.position = get_viewport().get_final_transform() * (Vector2(x, y) * 2.0)
	Input.parse_input_event(e)
	var r := InputEventScreenTouch.new()
	r.pressed = false
	r.position = e.position
	Input.parse_input_event(r)

## 터치 시험: 화면을 눌러 시작 → 화면의 J/K 단추로 연주 → 쳐내기 단추 → 결과
var tp_done := false
var tp_p1 := false
var tp_t := 0.0
func _touch_test() -> bool:
	var g = m.g
	if m.mode == "title" and tc_state == 0:
		_tap(240, 150)
		tc_state = 1
		tc_t = sim
		return true
	if (m.mode == "play" or m.mode == "cleared") and tc_state == 1 and g != null:
		if m.mode == "cleared":
			return true
		var tt: float = m.st() - m.cal
		var P = g.phrase
		var id = null
		var t0 := 0.0
		var n := 0
		if P != null:
			id = P.c[0]; t0 = P.t0; n = P.n
		elif g.sug != null:
			id = g.sug.id; t0 = g.sug.t0
		if id != null:
			var S: Dictionary = Core.SONGS[id]
			if n < S.keys.length():
				var e: float = t0 + S.slots[n] * g.e8
				if tt >= e - .004 and tt < e + .05 and last_e != e:
					last_e = e
					var k: String = S.keys[n]
					for b in m.TB:
						if b[0] == k:
							_tap(b[1], b[2])
		for s in g.strikes:
			if s.done == null and absf(s.T - tt) < .02:
				_tap(420, 232)
				break
		if sim > tc_t + 150:
			report.append("touch(시간 초과) mode=%s touch=%s songs_done=%d notes=%d parry=%d" % [m.mode, m.touch, g.st.songs, g.st.perfect + g.st.great + g.st.good + g.st.off, g.st.parry])
			_finish()
		return true
	if m.mode == "up" and tc_state == 1 and m.vt > m.upAt + 1.0:
		var stage0: int = g.stage
		_tap(240, 140)
		var sel_after: int = m.sel
		_tap(240, 140)
		report.append("touch up: 첫 탭 sel=%d, 두 번째 탭 뒤 mode=%s stage %d→%d" % [sel_after, m.mode, stage0, g.stage])
		tc_state = 2
		tc_t = sim
		return true
	if m.mode == "play" and tc_state == 2 and sim > tc_t + 2 and A.has("touchpause") and not tp_done:
		# 앱을 바꿔 쉼표가 된 뒤(웹에서 탭 숨김) 화면을 누르면 계속되는지
		tp_done = true
		m.pause(true)
		tp_p1 = m.paused
		_tap(240, 140) # 입력은 다음 프레임에 처리된다
		tp_t = sim
		return true
	if tp_done and tp_t > 0 and sim > tp_t + .3:
		report.append("touch pause: 쉼표 %s → 화면 누른 뒤 %s %s" % [tp_p1, m.paused, "TPAUSEOK" if tp_p1 and not m.paused else "TPAUSEBAD"])
		tp_t = -1.0
		tc_t = sim - 2
		return true
	if m.mode == "play" and tc_state == 2 and sim > tc_t + 2 and (not A.has("touchpause") or tp_t < 0):
		report.append("touch mode=%s touch=%s songs_done=%d notes=%d parry=%d %s" % [m.mode, m.touch, g.st.songs, g.st.perfect + g.st.great + g.st.good + g.st.off, g.st.parry, "TOUCHOK" if m.mode == "play" and m.touch else ""])
		_finish()
		return true
	if tc_state == 2:
		return true
	return false

var fl_i := 0
var fl_t := 0.0
var fl_ok := 0

func _expect(cond: bool, what: String) -> void:
	report.append(("OK   " if cond else "FAIL ") + what)
	fl_ok += 0 if cond else 1

## 흐름 시험: 쉼표 R/Q, 결과 화면 J/Q, 오프닝 다시 보기
func _flow() -> void:
	if sim < fl_t:
		return
	var g = m.g
	match fl_i:
		0:
			if m.mode != "title":
				return
			m.key("J", now())
			fl_t = sim + 3
		1:
			_expect(m.mode == "play", "J → 연주")
			m.key("Escape", now())
			_expect(m.paused, "ESC → 쉼표")
			m.key("R", now())
			_expect(not m.paused and m.mode == "play" and m.g.st.songs == 0 and m.g.stage == 0, "쉼표에서 R → 처음부터")
			fl_t = sim + 2
		2:
			m.key("Escape", now())
			m.key("Q", now())
			_expect(not m.paused and m.mode == "title", "쉼표에서 Q → 처음 화면")
			fl_t = sim + 1
		3:
			m.key("O", now())
			_expect(m.mode == "open" and m.film == 0, "O → 오프닝 다시 보기")
			fl_t = sim + 1.5
		4:
			m.key("Enter", now())
			_expect(m.mode == "title", "오프닝 중 키 → 처음 화면")
			fl_t = sim + 1
		5, 8:
			m.key("J", now())
			_expect(m.mode == "play", "처음 화면에서 J → 연주")
			fl_t = sim + 4
		6, 9:
			# 맞으면 죽는 공격을 넣는다
			var t: float = m.st() - m.cal
			var f = null
			for x in g.foes:
				if x.hp > 0:
					f = x
			if f == null:
				return
			g.strikes.append({"T": t + .3, "foe": f, "slot": 0, "cued": true, "done": null, "dmg": 999.0})
			fl_t = sim + 2.5
		7:
			_expect(m.mode == "dead", "죽으면 결과 화면")
			m.key("Q", now())
			_expect(m.mode == "title", "결과 화면에서 Q → 처음 화면")
			fl_t = sim + 1
		10:
			_expect(m.mode == "dead", "죽으면 결과 화면")
			m.key("J", now())
			_expect(m.mode == "play" and m.g.stage == 0 and m.g.st.songs == 0, "결과 화면에서 J → 다시 달리기")
			fl_t = sim + 1
		11:
			report.append("flow 실패 %d (FLOWFAIL=%d)" % [fl_ok, fl_ok])
			_finish()
			return
	fl_i += 1

var rs_i := -1
var rs_t := 0.0
var rs_sizes := [Vector2i(640, 360), Vector2i(1920, 1080), Vector2i(800, 1000), Vector2i(1280, 540)]
var rs_easy := false

var rs_ph := 0

## 창 크기 시험: 창 크기마다 처음 화면의 'E 보통/쉬움' 글자를 창 좌표로 눌러 바뀌는지 본다
func _resize() -> void:
	if sim < rs_t:
		return
	if rs_ph == 0:
		rs_i += 1
		if rs_i >= rs_sizes.size():
			_finish()
			return
		get_window().size = rs_sizes[rs_i]
		rs_ph = 1
		rs_t = sim + .6
	elif rs_ph == 1:
		var ws := Vector2(get_window().size)
		var sc := minf(ws.x / 960.0, ws.y / 540.0)
		var off := (ws - Vector2(960, 540) * sc) / 2
		var p := off + Vector2(50 * 2, 226 * 2) * sc
		rs_easy = m.easy
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = true
		e.position = p
		e.global_position = p
		Input.parse_input_event(e)
		var r: InputEventMouseButton = e.duplicate()
		r.pressed = false
		Input.parse_input_event(r)
		rs_ph = 2
		rs_t = sim + .4
	elif rs_ph == 2:
		var real := get_window().size
		report.append("창 %s(실제 %s): 'E' 자리를 누름 → 쉬움 %s→%s %s" % [rs_sizes[rs_i], real, rs_easy, m.easy, "OK" if m.easy != rs_easy else "FAIL"])
		if dir != "":
			_shot_go("resize_%d" % rs_i)
		if m.easy != rs_easy:
			m.key("E", now()) # 되돌리기
		rs_ph = 0
		rs_t = sim + .4

var tb_i := -1
var tb_ok := 0

## 터치 단추 8개 시험: 단추 자리를 누르면 맞는 키가 들어오는지
func _tb_test() -> void:
	if m.mode == "title":
		_tap(240, 150)
		return
	if m.mode != "play" or sim < fx_t:
		return
	if tb_i >= 0:
		var want: String = m.TB[tb_i][0]
		var got: String = m.last_key
		report.append("단추 %s → %s %s" % ["SPACE" if want == " " else want, "SPACE" if got == " " else got, "OK" if got == want else "FAIL"])
		tb_ok += 1 if got == want else 0
	tb_i += 1
	if tb_i >= m.TB.size():
		report.append("touch buttons %d/%d %s" % [tb_ok, m.TB.size(), "TBOK" if tb_ok == m.TB.size() else ""])
		_finish()
		return
	m.last_key = ""
	_tap(m.TB[tb_i][1], m.TB[tb_i][2])
	fx_t = sim + .3

var dr_state := 0
var dr_t := 0.0
var dr_st0 := 0
var dr_after1 := ""

## 달의 시험 시험: 강화 화면에서 W → 다음 판 적 체력 1.3배 → 깨면 강화 두 번
func _dare(g) -> bool:
	if dr_state == 4 and sim > dr_t + .2:
		report.append("J 한 번 → %s, 두 번 → %s, 스테이지 %d→%d %s" % [dr_after1, m.mode, dr_st0, g.stage, "DAREOK" if dr_after1 == "up" and m.mode == "play" and g.stage == dr_st0 + 1 else "FAIL"])
		_finish()
		return true
	if m.mode == "play" and g != null:
		# 빨리 깨려고 도착한 적의 체력을 1로 (처음 본 최대 체력은 기록)
		for f in g.foes:
			if f.hp > 1 and not f.has("_seen"):
				f._seen = true
				if dr_state == 1 and not f.d.has("boss"):
					# 원본 공식: 체력 × (쉬움 .75) × 스테이지 pow × (1 + 깊이×0.15) × 달의 시험 1.3
					var want: float = f.d.hp * (.75 if g.easy else 1.0) * g.def.get("pow", 1.0) * (1 + g.depth * .15) * 1.3
					report.append("달의 시험 판 %s 최대 체력 %.1f, 기대 %.1f (깊이 %d) %s" % [f.k, f.max, want, g.depth, "OK" if absf(f.max - want) < .01 else "FAIL"])
					dr_state = 2
			if f.hp > 1 and m.st() > f.arrive:
				f.hp = 1
		return false
	if m.mode == "up" and m.vt > m.upAt + .5 and sim > dr_t:
		dr_t = sim + .5
		if dr_state == 0:
			m.key("W", now())
			report.append("강화 화면 W → 달의 시험 %s" % ("켬 OK" if g.dare else "FAIL"))
			m.key("J", now())
			dr_state = 1
		elif dr_state == 2:
			report.append("시험을 넘긴 뒤 강화 고르기 %d번 %s" % [m.picks, "OK" if m.picks == 2 else "FAIL"])
			dr_st0 = g.stage
			m.key("J", now())
			dr_after1 = m.mode
			dr_state = 3 # 고른 뒤 0.35초는 키를 받지 않는다(원본과 같음). 기다렸다가 한 번 더
		elif dr_state == 3:
			m.key("J", now())
			dr_state = 4 # 고른 카드를 보여 주는 반 박(TODO 289) 뒤에 넘어간다
		return true
	return false

## 키 입력 시험: 한글 입력기(글자 'ㅁ', 물리 키 A), Shift·Ctrl, 같은 프레임 두 키
func _keys_test() -> void:
	if m.mode != "title" or sim < 6.0:
		return
	var seen: Array = []
	var mk := func(pk: int, uni: int, shift := false, ctrl := false) -> InputEventKey:
		var e := InputEventKey.new()
		e.pressed = true
		e.physical_keycode = pk as Key
		e.keycode = KEY_NONE if uni > 127 else pk as Key
		e.unicode = uni
		e.shift_pressed = shift
		e.ctrl_pressed = ctrl
		return e
	m.key("C", now()) # 박자 맞추기 화면: 들어온 키를 그대로 받아 last_key로 볼 수 있다
	for c in [[KEY_A, 0x3141, false, false, "A"], [KEY_S, 0x3134, true, false, "S"], [KEY_D, 0x44, false, true, ""]]:
		m.last_key = ""
		m._input(mk.call(c[0], c[1], c[2], c[3]))
		seen.append(m.last_key)
		report.append("물리키 %s 글자 %s shift=%s ctrl=%s → '%s' %s" % [OS.get_keycode_string(c[0]), char(c[1]), c[2], c[3], m.last_key, "OK" if m.last_key == c[4] else "FAIL"])
	m.key("Escape", now())
	m.key("J", now()) # 연주 시작
	report.append("keys-title done")
	keys_phase = 1

var keys_phase := 0
var keys_log: Array = []

func _keys_play() -> void:
	var g = m.g
	if keys_phase == 1 and g != null and g.here(m.st()).size() and g.phrase == null:
		# 같은 프레임에 두 키: 두 번째 키가 첫 키로 시작한 악구를 잇는지로 순서를 본다
		var n0: int = g.st.perfect + g.st.great + g.st.good + g.st.off
		var e1 := InputEventKey.new()
		e1.pressed = true
		e1.physical_keycode = KEY_W
		e1.keycode = KEY_W
		var e2 := e1.duplicate()
		e2.physical_keycode = KEY_J
		e2.keycode = KEY_J
		m._input(e1)
		var first = g.phrase.c.duplicate() if g.phrase != null else []
		m._input(e2)
		var n1: int = g.st.perfect + g.st.great + g.st.good + g.st.off
		report.append("같은 프레임 W·J: 판정 %d개, W 뒤 후보 %d개 → J 뒤 %s %s" % [n1 - n0, first.size(), "악구 이어짐" if g.phrase != null and g.phrase.n == 2 else "끊김/다른 처리", "KEYSOK" if n1 - n0 == 2 else "FAIL"])
		_finish()

## 엔딩까지 깬 뒤: 깸 → 엔딩 영상 → 결과 화면 → J → 새 판(1스테이지, 점수 0). 화면 차례를 기록해 맞는지 본다
var wf_seq: Array = []
func _winflow() -> void:
	var md: String = m.mode + ("(엔딩)" if m.mode == "open" and m.film == 1 else "")
	if wf_seq.is_empty() or wf_seq[-1] != md:
		wf_seq.append(md)
		report.append("화면: %s (st=%.1f)" % [md, sim])
	var j: int = wf_seq.find("open(엔딩)")
	if j >= 0 and m.mode == "play" and m.g != null and m.g.stage == 0 and wf_seq.size() > j + 2:
		var ok: bool = wf_seq[j - 1] in ["win", "cleared"] and wf_seq[j + 1] == "win" and m.g.score == 0 and m.g.st.songs == 0
		report.append("엔딩 흐름 %s → %s" % [" → ".join(wf_seq.slice(maxi(0, j - 2))), "WINFLOWOK" if ok else "WINFLOWBAD"])
		_finish()

## 깊이 시험: 나오는 적마다 최대 체력이 원본 공식(체력×쉬움×pow×(1+깊이×0.15)×달의 시험)과 같은지, 판이 끝날 때까지
var dp_seen := {}
var dp_bad := 0
var dp_hit := 0.0
func _deep() -> void:
	var g = m.g
	if g == null:
		return
	if m.mode == "play":
		for f in g.foes:
			if not dp_seen.has(f.id):
				dp_seen[f.id] = 1
				var want: float = f.d.hp * (.75 if g.easy else 1.0) * g.def.get("pow", 1.0) * (1 + g.depth * .15) * (1.3 if g.dare else 1.0)
				if absf(f.max - want) > .01:
					dp_bad += 1
					report.append("체력 다름 %s %.1f / %.1f" % [f.k, f.max, want])
	if m.mode == "win" or m.mode == "dead" or (m.mode == "open" and m.film == 1):
		report.append("깊이 %d 쉬움 %s: %s, 스테이지 %d, 체력 %.0f, 맞은 횟수 %d, 적 %d마리 체력 다름 %d %s" % [g.depth, str(g.easy), "깸" if m.mode != "dead" else "죽음", g.stage + 1, g.hp, g.st.hurt, dp_seen.size(), dp_bad, "DEEPOK" if dp_bad == 0 else "DEEPBAD"])
		_finish()

## 글자 겹침 검사(textbox): 매 프레임 그린 글자 상자끼리 겹치는 쌍을 모은다(큰 연출 글자·떠오르는 숫자는 뺀다)
var tb_pairs := {}
func _textbox() -> void:
	if m.text_log == null:
		m.text_log = []
		return
	# 큰 연출 글자(1.6 이상), 숫자, 피해 숫자에 붙어 떠오르는 '약점'(크기 .8)은 잠깐 지나가는 연출이라 뺀다
	var L: Array = m.text_log.filter(func(e): return e[2] < 1.6 and not e[0].is_valid_int() and e[0].strip_edges() != "" and not (e[0] == "약점" and is_equal_approx(e[2], .8)))
	for i in range(L.size()):
		for j in range(i + 1, L.size()):
			var a: Rect2 = L[i][1]
			var b: Rect2 = L[j][1]
			var r := a.intersection(b)
			if r.size.x > 2 and r.size.y > 2:
				var key: String = "%s | %s @%s" % [L[i][0], L[j][0], m.mode]
				# 허용: 한 글자 키 표시(적 머리 위·보스 약점처럼 적을 따라 움직이거나 잠깐 커지는 것),
				# 스테이지 시작 띠('n / 6')와 악구 마무리 글자가 겹치는 순간(둘 다 1초 안쪽 연출)
				if L[i][0].length() == 1 or L[j][0].length() == 1 or (L[i][0] + L[j][0]).contains(" / 6"):
					continue
				if not tb_pairs.has(key):
					tb_pairs[key] = 1
					report.append("겹침: " + key + " (%.0fx%.0f) %s %s" % [r.size.x, r.size.y, a, b])
	m.text_log = []

var songs_done := false
var ov_rec: AudioEffectRecord
var ov_t := -1.0

## 오프닝 음량 녹음(opvol, shots=폴더): 오프닝이 시작되면 Op 버스 끝(한계기 뒤)에서 12초를 녹음해 op_rec.wav로 저장 → tests/opvol_check.py 가 원본보다 4dB 크고 봉우리가 -1dBFS 아래인지 본다
func _opvol() -> void:
	if m.mode == "load":
		if sim > .3:
			m.boot()
		return
	if ov_t < 0:
		if m.mode == "open" and m.snd.op_player.playing:
			ov_rec = AudioEffectRecord.new()
			AudioServer.add_bus_effect(3, ov_rec)
			ov_rec.set_recording_active(true)
			ov_t = sim
		return
	if sim - ov_t < 12.0:
		return
	ov_rec.set_recording_active(false)
	ov_rec.get_recording().save_to_wav(dir + "/op_rec.wav")
	report.append("오프닝 녹음 %s (재생 볼륨 %+.1fdB) OPREC" % [dir + "/op_rec.wav", m.snd.op_player.volume_db])
	_finish()

var vo_state := 0
var vo_t := 0.0
var vo_shot := false
var vo_log: Array = []

func _db_ok(bus: int, lin: float) -> bool:
	return absf(AudioServer.get_bus_volume_db(bus) - linear_to_db(maxf(1e-5, lin))) < .6

## 음량 시험(volume, VOLOK): 처음 화면 M·F로 한 단계씩(100→75→50→25→0→100), 버스 음량·소리 끄기·저장, 화면을 눌러서도, 쉼표에서도. 끝나면 100%로 되돌린다
func _volume() -> void:
	var sn = m.snd
	if m.mode == "load":
		if sim > .3:
			m.boot()
		return
	if m.mode == "open":
		if sim > 1.0:
			m.key("Enter", now())
		return
	match vo_state:
		0:
			if m.mode != "title":
				return
			m.mvol = 1.0
			m.svol = 1.0
			sn.set_volumes(1.0, 1.0)
			m.key("M", now())
			vo_log.append(["M 한 번 → 곡 75%%(버스 %.1fdB)" % AudioServer.get_bus_volume_db(1), is_equal_approx(m.mvol, .75) and _db_ok(1, sn.mus * .75)])
			for i in range(3):
				m.key("M", now())
			vo_log.append(["M 네 번 → 곡 0% 소리 끔", m.mvol == 0.0 and AudioServer.is_bus_mute(1) and AudioServer.is_bus_mute(3)])
			m.key("M", now())
			vo_log.append(["M 다섯 번 → 다시 100%", m.mvol == 1.0 and not AudioServer.is_bus_mute(1)])
			m.key("F", now())
			m.key("F", now())
			vo_log.append(["F 두 번 → 효과음 50%%(버스 %.1fdB)" % AudioServer.get_bus_volume_db(2), is_equal_approx(m.svol, .5) and _db_ok(2, 2.5 * .5)])
			vo_log.append(["저장(곡 %s, 효과음 %s)" % [str(m.sget("mvol", -1.0)), str(m.sget("svol", -1.0))], is_equal_approx(float(m.sget("mvol", -1.0)), 1.0) and is_equal_approx(float(m.sget("svol", -1.0)), .5)])
			m.pointer(Vector2(40, 194), now())
			vo_log.append(["처음 화면 음량 줄 왼쪽을 누르면 곡 75%", is_equal_approx(m.mvol, .75) and m.mode == "title"])
			m.pointer(Vector2(120, 194), now())
			vo_log.append(["오른쪽을 누르면 효과음 25%", is_equal_approx(m.svol, .25) and m.mode == "title"])
			m.key("J", now())
			vo_state = 1
		1:
			if m.mode != "play" or sim < 8.0:
				return
			m.key("Escape", now())
			var s0: float = m.svol
			m.key("F", now())
			vo_log.append(["쉼표에서 F → 효과음 %d%% → %d%%" % [int(s0 * 100), int(m.svol * 100)], m.paused and is_equal_approx(m.svol, 0.0) and AudioServer.is_bus_mute(2)])
			vo_state = 2
			vo_t = sim
		2:
			if sim - vo_t < .2:
				if dir != "" and sim - vo_t > .05 and not vo_shot:
					vo_shot = true
					_shot_go("vol_pause") # 쉼표 화면이 그려진 다음 프레임에 찍는다
				return
			m.key("Escape", now())
			vo_log.append(["쉼표 풀림", not m.paused])
			m.mvol = 1.0
			m.svol = 1.0
			m.sset("mvol", 1.0)
			m.sset("svol", 1.0)
			sn.set_volumes(1.0, 1.0)
			var bad: Array = vo_log.filter(func(x): return not x[1])
			for x in vo_log:
				report.append("volume %s %s" % [x[0], "OK" if x[1] else "FAIL"])
			report.append("음량 %d가지 중 실패 %d %s" % [vo_log.size(), bad.size(), "VOLOK" if bad.is_empty() else "VOLBAD"])
			_finish()

var dc_state := 0
var dc_t := 0.0
var dc_log: Array = []
var dc_hurts := 0
var dc_hurt_last := -9.0
var dc_minhp := 999.0
var dc_w0 := 0

## 디버그 모드 시험(debugcheck, DEBUGOK): 켤 수 없을 때(내보낸 게임) ` 무시 → 켬 → 처음 화면에서 4 → 4스테이지,
## U 필살 가득, I 무적(아무것도 치지 않는 12초 동안 맞아도 체력이 쌓여 줄지 않음), N 웨이브 넘김 → 다음 웨이브,
## 3 → 3스테이지에서 B 보스 체력 1, 정보를 그렸는지, ` 로 끔
## 디버그 모드를 켤 수 있는지(봇이 바꾸지 않고 게임이 스스로 정한 값) — 웹판에서 주소에 ?debug가 있을 때와 없을 때를 견준다(tests/web_bot.sh)
func _debugallow() -> void:
	if m.mode == "load":
		if sim > .3:
			m.boot()
		return
	if m.mode == "open":
		if sim > 1.0:
			m.key("Enter", now())
		return
	if m.mode != "title" or sim < 2.0:
		return
	var d = m.dbg
	var al: bool = d.allowed
	m.key("Backquote", now())
	var on: bool = d.on
	report.append("디버그 켤 수 있음 %s, ` 뒤 켜짐 %s %s" % [al, on, "DEBUGALLOW1" if al and on else ("DEBUGALLOW0" if not al and not on else "DEBUGALLOWBAD")])
	_finish()

func _debugcheck() -> void:
	var d = m.dbg
	if m.mode == "load":
		if sim > .3:
			m.boot()
		return
	if m.mode == "open":
		if sim > 1.0:
			m.key("Enter", now())
		return
	match dc_state:
		0:
			if m.mode != "title":
				return
			d.allowed = false
			m.key("Backquote", now())
			dc_log.append(["켤 수 없을 때(내보낸 게임) ` 무시", not d.on])
			d.allowed = true
			m.key("Backquote", now())
			dc_log.append(["` 로 켬", d.on])
			m.key("4", now())
			dc_log.append(["처음 화면에서 4 → 4스테이지", m.mode == "play" and m.g != null and m.g.stage == 3])
			dc_state = 1
			dc_t = sim
		1:
			if sim - dc_t < 2.0:
				return
			m.key("U", now())
			dc_log.append(["U 필살 가득(%d)" % int(m.g.ult), m.g.ult >= 100])
			m.key("I", now())
			dc_log.append(["I 무적 켬", d.god])
			dc_hurt_last = m.hurtT
			dc_state = 2
			dc_t = sim
		2:
			if m.hurtT != dc_hurt_last:
				dc_hurt_last = m.hurtT
				dc_hurts += 1
			dc_minhp = minf(dc_minhp, m.g.hp)
			if sim - dc_t < 12.0:
				return
			dc_log.append(["무적: 12초 동안 %d번 맞고 가장 낮은 체력 %d/%d" % [dc_hurts, int(dc_minhp), int(m.g.maxhp)], dc_hurts >= 2 and dc_minhp > m.g.maxhp - 35 and m.g.state == "play"])
			m.key("I", now())
			dc_w0 = m.g.wave
			var n0: int = m.g.alive().size()
			m.key("N", now())
			dc_log.append(["N 웨이브 넘김: 적 %d → %d" % [n0, m.g.alive().size()], n0 > 0 and m.g.alive().is_empty()])
			dc_state = 3
			dc_t = sim
		3:
			if sim - dc_t < 5.0:
				return
			dc_log.append(["다음 웨이브 %d → %d" % [dc_w0 + 1, m.g.wave + 1], m.g.wave > dc_w0])
			m.key("3", now())
			dc_log.append(["3 → 3스테이지", m.g.stage == 2])
			dc_state = 4
			dc_t = sim
		4:
			var boss: Array = m.g.alive().filter(func(f): return f.d.has("boss"))
			if boss.is_empty():
				if sim - dc_t > 20.0:
					dc_log.append(["보스가 나오지 않음", false])
					dc_state = 5
				return
			m.key("B", now())
			dc_log.append(["B 보스 체력 %.0f" % boss[0].hp, boss[0].hp <= 1.0])
			dc_state = 5
		5:
			dc_log.append(["정보를 그림 %d프레임" % d.drawn, d.drawn > 60])
			m.key("Backquote", now())
			dc_log.append(["` 로 끔(무적도 꺼짐)", not d.on and not d.god])
			var bad: Array = dc_log.filter(func(x): return not x[1])
			for x in dc_log:
				report.append("debug %s %s" % [x[0], "OK" if x[1] else "FAIL"])
			report.append("디버그 모드 %d가지 중 실패 %d %s" % [dc_log.size(), bad.size(), "DEBUGOK" if bad.is_empty() else "DEBUGBAD"])
			_finish()
var hit_shots := 0

## 주인공이 맞는 네 장을 찍는다(hitshot, die와 함께): 맞은 뒤 .02·.09·.16·.23초 — 그림 시트의 hit 줄 0~3칸
func _hitshot() -> void:
	if dir == "" or hit_shots >= 4 or m.hero.get("an", "") != "hit":
		return
	var a: float = m.vt - m.hero.t
	if a >= [.02, .09, .16, .23][hit_shots] and a < .26:
		_shot_go("hit%d" % hit_shots)
		hit_shots += 1
		if hit_shots == 4:
			report.append("맞는 자세 4장 HITSHOTOK")
			_finish()

## 스테이지마다 곡(songs, SONGSOK): 여섯 스테이지 곡 이름이 모두 다르고, 곡마다 템포·마디별 화음표(8마디)가 있고,
## 층 4개가 읽혔고, 화음마다 타격 효과음이 있는지 + 지금 스테이지(stage=n)에서 그 곡이 실제로 도는지
func _songs_check() -> void:
	var bad: Array = []
	var names: Array = []
	for st in Core.STAGES:
		var nm: String = st.music
		names.append(nm)
		if not Sound.BPM.has(nm) or not Sound.CH.has(nm) or Sound.CH[nm].size() != 8:
			bad.append(nm + " 템포·화음표 없음")
			continue
		if not m.snd.stems.has(nm) or m.snd.stems[nm].size() != 4 or m.snd.stems[nm].any(func(x): return x == null):
			bad.append(nm + " 층 4개가 안 읽힘")
		for ch in Sound.CH[nm]:
			if not ResourceLoader.exists("res://audio/sfx/note_J_%s_perfect.ogg" % ch):
				bad.append("%s 화음 %s 효과음 없음" % [nm, ch])
	var uniq := {}
	for nm in names:
		uniq[nm] = true
	if uniq.size() != names.size():
		bad.append("스테이지 곡이 겹침")
	var want: String = Core.STAGES[m.g.stage].music
	var playing: String = m.snd.cur.name if m.snd.cur != null else "-"
	if playing != want:
		bad.append("%d스테이지 곡 %s(기대 %s)" % [m.g.stage + 1, playing, want])
	report.append("스테이지 곡 %s, 지금 %d스테이지 %s(템포 %.0f, 화음 %s), 문제 %s %s" % [str(names), m.g.stage + 1, playing, Sound.BPM.get(playing, 0.0), m.snd.chord(m.st()) if m.snd.cur != null else "-", str(bad), "SONGSOK" if bad.is_empty() else "SONGSBAD"])
	_finish()

## 컷인 그림 8장(cut1~4, cut_W·A·S·D)을 차례로 띄우고 찍는다(cutshot, CUTOK)
var cs_i := -1
var cs_t := 0.0
const CUTS := ["cut1", "cut2", "cut3", "cut4", "cut_W", "cut_A", "cut_S", "cut_D"]
func _cutshot() -> void:
	if m.mode != "play" or m.g == null or sim < 8:
		return
	if cs_i >= 0 and sim < cs_t + .5:
		return
	if cs_i >= 0:
		_shot_go("cut_" + CUTS[cs_i])
	cs_i += 1
	if cs_i >= CUTS.size():
		var miss: Array = CUTS.filter(func(c): return not m.I.has(c))
		report.append("컷인 %d장, 없는 그림 %s %s" % [CUTS.size(), str(miss), "CUTOK" if miss.is_empty() else "CUTBAD"])
		_finish()
		return
	m.cut = {"im": CUTS[cs_i], "t": m.vt, "T": 1.0, "c": "#ff5b6b", "name": CUTS[cs_i]}
	cs_t = sim

func _step() -> void:
	var g = m.g
	if A.has("debugcheck"):
		_debugcheck() # 디버그 모드 시험은 봇이 따로 치지 않고 정해진 키만 누른다
		return
	if A.has("debugallow"):
		_debugallow()
		return
	if A.has("volume"):
		_volume()
		return
	if A.has("opvol"):
		_opvol()
		return
	if A.has("qtequit") and qq_state >= 1:
		_qtequit() # Q 뒤에는 처음 화면에서 J를 누르지 않고 지켜본다
		return
	if A.has("qtequit") and _qtequit():
		return
	if A.has("cutshot"):
		_cutshot()
	if A.has("textbox"):
		_textbox()
	if A.has("winflow"):
		_winflow()
	if A.has("deep"):
		_deep()
	if A.has("keys") and (m.mode == "title" or m.mode == "play"):
		if keys_phase == 0:
			_keys_test()
		elif m.mode == "play":
			_keys_play()
		return
	if A.has("dare") and _dare(g):
		return
	if A.has("tbuttons"):
		if m.mode == "title" or m.mode == "play":
			_tb_test()
			return
	if A.has("resize"):
		if m.mode == "title":
			_resize()
			return
	if A.has("flow"):
		if m.mode == "load" or (m.mode == "open" and fl_i == 0):
			pass
		else:
			_flow()
			return
	if A.has("fontchk") and m.mode == "title":
		var f: Font = m.font
		report.append("글꼴 대체: '가' 폭 %.0f, Galmuri에 없는 '뷁' 폭 %.0f, '漢' 폭 %.0f" % [f.get_string_size("가", HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x, f.get_string_size("뷁", HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x, f.get_string_size("漢", HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x])
		_finish()
		return
	if A.has("hints") and _hints():
		return
	if A.has("mouse") and _mouse():
		return
	if A.has("deadtip") and m.mode != "load" and m.mode != "open":
		_deadtip()
		return
	if A.has("book") and _book(): # 도감(TODO 255)
		return
	if A.has("juice") and _juice(): # 손맛(TODO 286)
		return
	if A.has("gtip") and m.mode == "title": # 처음 화면 G 설명(TODO 251): G → 0.5초 뒤 찍기 → 3초 뒤 시작 글이 돌아왔는지
		if gt_state == 0 and sim > 1.0:
			gt_g0 = m.guide
			m.key("G", now())
			gt_state = 1
			gt_t = sim
		elif gt_state == 1 and sim > gt_t + .5:
			_shot_go("title_g")
			gt_state = 10
		elif gt_state == 10 and sim > gt_t + .8: # E·N 설명(TODO 265)
			m.key("E", now())
			gt_state = 11
		elif gt_state == 11 and sim > gt_t + 1.3:
			_shot_go("title_e")
			_expect(m.tipS.begins_with("쉬움" if m.easy else "보통") and m.vt - m.tipT < 1.0, "E → " + m.tipS)
			m.deepMax = 3
			gt_state = 12
		elif gt_state == 12 and sim > gt_t + 1.6:
			m.key("N", now())
			_expect(m.tipS.begins_with("깊이 1") and m.tipS.contains("+15%") and m.tipS.contains("+10%"), "N → " + m.tipS)
			gt_state = 13
		elif gt_state == 13 and sim > gt_t + 2.1:
			_shot_go("title_n")
			gt_state = 2
			gt_t = sim
		elif gt_state == 2 and sim > gt_t + 3.2:
			report.append("GTIP G → 추천 음표 %s → %s, 설명 뜬 때 %.1f초 전, 지금 시작 글 %s %s" % [gt_g0, m.guide, sim - gt_t, "보임" if m.vt - m.tipT >= 2.5 else "안 보임", "GTIPOK" if gt_g0 != m.guide and m.vt - m.tipT >= 2.5 and fl_ok == 0 else "GTIPBAD"])
			_shot_go("title_back")
			gt_state = 3
			gt_t = sim
		elif gt_state == 3 and sim > gt_t + .3:
			_finish()
		return
	if A.has("title2") and m.mode == "title" and fl_i == 0:
		fl_i = 1
		var d0: int = m.depth
		var dm: int = m.deepMax
		var seq: Array = []
		for i in range(dm + 1):
			m.key("N", now())
			seq.append(m.depth)
		_expect(dm == 0 or (seq[-1] == d0 and seq.size() == dm + 1), "N을 %d번 누르면 깊이가 한 바퀴(%s → %s)" % [dm + 1, d0, str(seq)])
		var c := ConfigFile.new()
		c.load("user://save.cfg")
		_expect(int(c.get_value("cp", "depth", -1)) == m.depth or dm == 0, "깊이 저장")
		var e0: bool = m.easy
		m.key("E", now())
		c.load("user://save.cfg")
		_expect(m.easy != e0 and bool(c.get_value("cp", "easy", e0)) == m.easy, "E → 쉬움 바뀌고 저장")
		m.key("E", now())
		_expect(m.easy == e0, "E 한 번 더 → 원래대로")
		var cal0: float = m.cal
		m.key("C", now())
		_expect(m.mode == "calib", "C → 박자 맞추기")
		for i in range(3):
			m.key("J", m.snd.frame_us + 30000)
		m.key("Escape", now())
		_expect(m.mode == "title" and m.cal == cal0, "3번만 누르고 ESC → 처음 화면, 보정값 그대로(%.3f)" % m.cal)
		m.key("C", now())
		m.key("Enter", now())
		_expect(m.mode == "title" and m.cal == cal0, "아무것도 안 누르고 Enter → 처음 화면, 보정값 그대로")
		report.append("title2 FLOWFAIL=%d" % fl_ok)
		_finish()
		return
	if A.has("mem") and m.mode == "title":
		report.append("메모리: 텍스처 %.1fMB, 정적 %.1fMB" % [Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, OS.get_static_memory_usage() / 1048576.0])
		_finish()
		return
	if A.has("startup") and m.mode == "title":
		report.append("키 → 곡·효과음 불러오기 %.0fms" % m.snd.init_ms)
		_finish()
		return
	if A.has("boottime") and m.mode == "title":
		report.append("불러오기(곡 16개 + 효과음 %d개) %.0fms" % [m.snd.cache.size(), m.snd.init_ms])
		_finish()
		return
	if A.has("winchk") and m.mode == "title":
		var w0 := get_window().size
		get_window().size = Vector2i(200, 100)
		report.append("처음 창 %s, 200x100으로 줄이면 %s (최소 %s)" % [w0, get_window().size, get_window().min_size])
		_finish()
		return
	if A.has("full") and m.mode == "title":
		m.key("F11", now())
		var a := DisplayServer.window_get_mode()
		m.key("F11", now())
		var b := DisplayServer.window_get_mode()
		report.append("F11: 한 번 → %s, 두 번 → %s (3=전체 화면, 0=창)" % [a, b])
		_finish()
		return
	if A.has("touch") and _touch_test():
		return
	if (A.has("save1") or A.has("save2")) and _save_test():
		return
	if A.has("calib") and (m.mode == "title" or m.mode == "calib"):
		_calib()
		return
	if A.has("traincheck") and (m.mode == "title" or m.mode == "train"):
		_train_test()
		return
	if A.has("layers") and m.mode == "title":
		_layers()
		return
	if A.has("sync") and (m.mode == "title" or sync_on):
		if sim < 6.5:
			return
		_sync()
		return
	if m.mode == "load" and sim > .3:
		m.boot()
	elif m.mode == "open" and sim > 4.0 and m.film == 0 and not A.has("goldop"):
		m.key("Enter", now())
	elif m.mode == "title" and sim > 6.0:
		for a in A:
			if a.begins_with("depth="):
				m.depth = int(a.substr(6))
		if A.has("easy"):
			m.easy = true
		if A.has("noshake"):
			m.shakeOn = false
		if A.has("noguide"):
			m.guide = false
		if A.has("keyall"):
			m.keyAll = true
		m.key("J", now())
		for a in A:
			if a.begins_with("stage="):
				m.start_stage(int(a.substr(6)))
	elif A.has("qtepause") and _qtepause():
		pass
	elif m.qte.get("go", false) and (m.mode == "play" or m.mode == "cleared"):
		# 발도 QTE: 박자에 맞춰 나온 키를 친다(qtefail 틀린 키, qtemiss 안 누름, qtetouch 휴대폰처럼 화면의 터치 단추를 누름)
		var q: Dictionary = m.qte
		var tq: float = m.st() - m.cal
		var target: float = (q.b0 + q.i) * m.bt()
		if A.has("qtetouch"):
			m.touch = true
		if not A.has("qtemiss") and tq >= target - .008 and qt_i != q.i:
			var k: String = q.keys[q.i]
			if A.has("qtefail"):
				k = "K"
			if A.has("qtetouch"):
				qt_i = q.i # 탭은 다음 프레임에 처리되므로 같은 키를 두 번 누르지 않게
				for b in m.TB:
					if b[0] == k:
						_tap(b[1], b[2])
			else:
				m.key(k, now())
	elif m.mode == "play" and g != null:
		if A.has("numlog"):
			_numlog(g)
		if A.has("fx"):
			_fx(g)
			return
		if A.has("ultfx"):
			_ultfx(g)
			return
		if A.has("clock"):
			_clock(g)
			return
		var tt: float = m.st() - m.cal
		if A.has("focus") and sim > 12.0:
			m.bot = false
			m.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
			m.bot = true
			report.append("focus out -> paused=%s" % m.paused)
			m.key("Escape", now())
			report.append("escape -> paused=%s" % m.paused)
			_finish()
			return
		if A.has("pause"):
			@warning_ignore("missing_await")
			_pause_test(g)
			if m.paused:
				return
		if A.has("pausephrase"):
			_keep_alive(g)
			if pp_state == -1:
				m.key("Escape", now()) # 악구를 끝낸 바로 뒤에 쉼표(큰 악구 이름이 떠 있을 때)
				pp_state = 1
				pp_t = sim
			elif pp_state == 0 and m.fmsg != null and m.fmsg.get("big") and m.vt - m.fmsg.t < .15:
				_shot_go("pause_pre") # 쉼표 바로 앞 장면(견주어 보려고)
				pp_state = -1
			if pp_state >= 1:
				_pausephrase()
				if m.paused or finished:
					return
		if A.has("ult") and g.u == null and g.ult < 100 and g.alive().size():
			g.ult = 100
		if A.has("glass"):
			for f in g.foes:
				if f.hp > 400:
					f.hp = 400
					f.max = 400
		if A.has("hintlog"):
			var hk: String = m.hint_pick(tt)
			hint_sec[hk] = hint_sec.get(hk, 0.0) + 1.0 / 60.0
			if hk != hint_last:
				print("HINT t=%.2f %s -> %s songs=%d parry=%d hurt=%d wave=%d" % [tt, hint_last, hk if hk != "" else "없음", g.st.songs, g.st.parry, g.st.hurt, g.wave])
				hint_last = hk
			if hk == "parry":
				for s in g.strikes:
					if s.done == null and s.T - tt < m.bt() * 1.5 and not hint_seen_strikes.has(str(s.T)):
						hint_seen_strikes[str(s.T)] = true
						hint_parry_strikes += 1
		if nov_n > 0:
			_novice(g, tt)
			return
		if A.has("die"):
			return
		for s in g.strikes:
			if A.has("noparry"):
				break
			if s.done == null and absf(s.T - tt) < .02:
				m.key(" ", now())
				break
		if g.ult >= 100 and g.u == null and g.alive().size() and randf() < .02:
			m.key("L", now())
			return
		if g.u != null:
			if g.u.kind == null and randf() < .15:
				m.key("WASDJK"[randi() % 6], now())
			return
		_follow(g, tt)
	elif m.mode == "up" and m.vt > m.upAt + 1.0:
		m.key("J", now())
	elif (m.mode == "dead" or m.mode == "win") and m.vt > m.endAt + 2.0 and not A.has("golden"): # 기준 그림은 정산이 끝난 뒤에 찍는다
		if nov_n > 0 and _novice_end():
			return
		m.key("J", now())
	if A.has("soak"):
		if not m.fin.is_empty() and not soak_fin_on:
			soak_fins += 1
		soak_fin_on = not m.fin.is_empty()
	if A.has("soak") and Engine.get_process_frames() % 600 == 0:
		var fsz := 0 # 글꼴의 크기별 글자 캐시 수(스테이지가 바뀔 때 비워진다)
		var ff: FontFile = m.font as FontFile
		if ff != null:
			for ci in range(ff.get_cache_count()):
				fsz += ff.get_size_cache_list(ci).size()
		print("SOAK sim=%.0f mode=%s stage=%s sched=%d parts=%d slashes=%d ghosts=%d items=%d/%d mem=%.1fMB tex=%.1fMB fps=%d fins=%d fontsizes=%d" % [sim, m.mode, str(m.g.stage) if m.g else "-", m.snd.sched.size(), m.parts.size(), m.slashes.size(), m.ghosts.size(), m.X.pool.size(), m.w.pool.size(), OS.get_static_memory_usage() / 1048576.0, Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, Engine.get_frames_per_second(), soak_fins, fsz])

var soak_fins := 0 # 긴 연주 중 발도 성공 연출 횟수
var soak_fin_on := false
## 제안된 악구(또는 치던 악구)를 박자에 맞춰 친다
func _follow(g, tt: float) -> void:
	var P = g.phrase
	var id = null
	var t0 := 0.0
	var n := 0
	if P != null:
		id = P.c[0]
		t0 = P.t0
		n = P.n
	elif g.sug != null:
		id = g.sug.id
		t0 = g.sug.t0
	if id != null:
		var s: Dictionary = Core.SONGS[id]
		if n < s.keys.length():
			var e: float = t0 + s.slots[n] * g.e8
			if tt >= e - .004 and tt < e + .05 and last_e != e:
				last_e = e
				m.key(s.keys[n], now())

var pz_state := 0
var pz_before: Array = []
var pz_after: Array = []
var pz_seen := 0
var pz_full := false
var pz_w0 := Vector2i.ZERO
var pz_i := -1
var pz_paused := false

## 쉼표 시험: 쉬기 전과 뒤의 판정 오차(dt)를 비교한다
func _pause_test(g) -> void:
	_keep_alive(g)
	var hs: Array = m.hits
	if hs.size() and hs[-1].t != (pz_before[-1][0] if pz_before.size() else -1.0) and hs[-1].t != (pz_after[-1][0] if pz_after.size() else -1.0):
		var rec := [hs[-1].t, absf(hs[-1].dt)]
		if pz_state < 2:
			pz_before.append(rec)
		elif pz_state == 3:
			pz_after.append(rec)
	if A.has("liveresize"):
		# 쉬지 않고 연주하는 중에 창 크기를 0.4초마다 바꾸고(F11 두 번 포함) 판정 오차를 앞뒤로 비교
		if pz_state == 0 and pz_before.size() >= 12:
			pz_state = 1
			fx_t = sim
			pz_w0 = get_window().size
		elif pz_state == 1:
			var i := int((sim - fx_t) / .4)
			if i != pz_i:
				pz_i = i
				if i == 3:
					m.key("F11", now())
				elif i == 4:
					m.key("F11", now())
				else:
					get_window().size = [Vector2i(640, 360), Vector2i(1920, 1080), Vector2i(800, 1000), Vector2i(1280, 540), Vector2i(1600, 900)][i % 5]
				pz_paused = pz_paused or m.paused
			if sim > fx_t + 4.0:
				get_window().size = pz_w0
				pz_state = 3
				report.append("연주 중 창 크기 %d번·F11 두 번 → 쉼표로 바뀐 적 %s, 연주 이어짐 %s" % [pz_i - 1, pz_paused, m.mode == "play"])
		elif pz_state == 3 and pz_after.size() >= 12:
			var a := 0.0
			var b := 0.0
			for r in pz_before:
				a += r[1]
			for r in pz_after:
				b += r[1]
			report.append("live resize before mean|dt|=%.1fms after=%.1fms %s" % [a / pz_before.size() * 1000, b / pz_after.size() * 1000, "LIVEOK" if not pz_paused and absf(b - a) / pz_before.size() < .01 else "LIVEBAD"])
			_finish()
		return
	if pz_state == 0 and pz_before.size() >= 12:
		pz_state = 1
		m.key("Escape", now())
		fx_t = sim
	elif pz_state == 1 and A.has("pausefull") and sim > fx_t + .8 and not pz_full:
		pz_full = true
		var w0 := get_window().size
		m.key("F11", now())
		var a: bool = m.paused
		m.key("F11", now())
		get_window().size = Vector2i(1600, 900)
		await get_tree().process_frame
		get_window().size = w0 # 같은 조건에서 앞뒤를 비교하려고 되돌린다
		report.append("쉼표 중 F11 두 번·창 크기 바꿈 → 쉼표 유지 %s %s, 창 %s로 되돌림" % [a, m.paused, get_window().size])
	elif pz_state == 1 and sim > fx_t + 2.5:
		pz_state = 2
		m.key("Escape", now())
		fx_t = sim
	elif pz_state == 2 and sim > fx_t + 1.0:
		pz_state = 3
	elif pz_state == 3 and pz_after.size() >= 12:
		var a := 0.0
		var b := 0.0
		for r in pz_before:
			a += r[1]
		for r in pz_after:
			b += r[1]
		report.append("pause before mean|dt|=%.1fms after=%.1fms" % [a / pz_before.size() * 1000, b / pz_after.size() * 1000])
		_finish()

## numlog: 떠 있는 피해 숫자끼리 겹치는 쌍을 센다(TODO 247, 그림 56번부터는 필살기가 아닐 때도). 끝날 때 NUMS 줄
var nl_frames := 0
var nl_bad := 0
var nl_max := 0
var nl_vis_max := 0 # 필살기 동안 한 프레임에 떠 있는(t<0.5) 피해 숫자 수의 최대
var nl_vis_sum := 0
func _numlog(_g) -> void:
	nl_frames += 1
	var L: Array = m.nums.filter(func(n): return n.t < .5)
	var pairs := 0
	for i in range(L.size()):
		var a: Dictionary = L[i]
		var ba: Vector2 = m.num_box(a)
		var ya: float = a.y - m.ez(a.t * 2) * 14 / 1.5
		for j in range(i + 1, L.size()):
			var b: Dictionary = L[j]
			var bb: Vector2 = m.num_box(b)
			var yb: float = b.y - m.ez(b.t * 2) * 14 / 1.5
			if absf(a.x - b.x) < (ba.x + bb.x) / 2 - 1 and yb - bb.y < ya - 1 and ya - ba.y < yb - 1: # y는 글자의 아랫변(그림 56번)
				pairs += 1
	if pairs > 0:
		nl_bad += 1
	nl_max = maxi(nl_max, pairs)
	var vis: int = m.nums.filter(func(n): return n.t < .5).size()
	nl_vis_max = maxi(nl_vis_max, vis)
	nl_vis_sum += vis

var gt_state := 0
var gt_t := 0.0
var gt_g0 := true
## hints: 방패 안내(TODO 264)와 보스 자세 안내(TODO 263)가 처음에만 나오고, 해 보면 안 나오는지
var hn_i := 0
var hn_t := 0.0
var hn_seen := {}
func _hints() -> bool:
	if m.mode == "load" or m.mode == "open" or sim < 1.0:
		return false
	if m.g != null and m.mode == "play":
		m.g.hp = m.g.maxhp
		var h: String = m.hint_pick(m.st() - m.cal)
		if h != "" and not hn_seen.has(h):
			hn_seen[h] = true
			if dir != "":
				_shot_go("hint_" + h + "_%d" % hn_i)
	var t: float = m.st() - m.cal if m.snd.cur != null else 0.0
	match hn_i:
		0:
			m.sset("parried", true)
			m.new_run()
			m.start_stage(1)
			hn_i = 1
			hn_t = -1.0
		1, 3: # 방패 든 적을 약공으로만 친다 → 안내, K로 깨면 저장
			var f = m.g.here(t)[0] if m.g.here(t).size() else null
			if f == null or not f.guard:
				return true
			f.hp = f.max
			if hn_t < 0:
				hn_t = m.g.grid_up(t + .2, 2)
				hn_seen = {}
			if t >= hn_t:
				hn_t += m.g.beat
				m.g.phrase = null
				m.g.press("J", hn_t - m.g.beat)
				m.handle()
				f.n = f.get("n", 0) + 1
				if f.n >= 5:
					_expect(hn_seen.has("guard") == (hn_i == 1), "방패 안내 %s (%s)" % [hn_seen.has("guard"), "처음" if hn_i == 1 else "깨 본 뒤"])
					if hn_i == 3:
						m.start_stage(2)
						hn_t = -1.0
						hn_seen = {}
						hn_i = 4
						return true
					m.g.phrase = null
					m.g.press("K", hn_t - m.g.beat)
					m.handle()
					_expect(m.sget("guarded", false), "방패를 깨면 저장")
					hn_i = 2
		2:
			m.start_stage(1)
			hn_t = -1.0
			hn_i = 3
		4, 5: # 보스: 공격이 올 때 안내, 자세를 무너뜨리면 저장되어 안 나옴
			for f in m.g.alive():
				f.hp = f.max
			for s in m.g.strikes:
				if s.done == null and absf(s.T - t) < .02:
					if hn_i == 4 and m.g.st.parry >= 5:
						m.g.posture = 99.0
					m.key(" ", now())
					if hn_i == 4 and m.sget("broke", false):
						_expect(hn_seen.has("posture"), "보스 자세 안내가 나옴")
						_expect(m.seen.get("pN", 0) <= 4, "안내는 네 번까지(%d)" % m.seen.get("pN", 0))
						hn_i = 5
						hn_seen = {}
						hn_t = sim
					break
			if hn_i == 5 and sim > hn_t + 20:
				_expect(not hn_seen.has("posture"), "한 번 무너뜨린 뒤에는 안 나옴")
				_expect(not hn_seen.has("whiff"), "잘 막는 동안 헛손질 안내는 안 나옴")
				m.new_run()
				hn_seen = {}
				hn_t = sim + 1.0
				hn_i = 6
		6: # 공격이 없을 때 스페이스를 마구 누른다(TODO 281)
			if sim >= hn_t:
				hn_t += .13
				m.key(" ", now())
			if hn_seen.has("whiff") or sim > hn_t + 6:
				_expect(hn_seen.has("whiff"), "마구 누르면 헛손질 안내가 나옴")
				report.append("안내 %s" % ("HINTSOK" if fl_ok == 0 else "HINTSBAD"))
				hn_i = 7
				hn_t = sim
		7:
			if sim > hn_t + .4: # 찍을 때까지 잠깐
				_finish()
	return true

## mouse: 처음 화면·쉼표 화면의 글을 마우스로 눌러 그 키와 같은 일이 되는지(TODO 259·260). 누를 자리는 화면에 그려진 글 상자에서 잰다
var ms_i := 0
var ms_t := 0.0
func _click_text(line: String, part: String) -> bool:
	var kl: Array = m.keys_log if m.get("keys_log") != null else [] # 글쇠 그림이 섞인 줄(sprites_auto/글쇠안내)
	for q in range(kl.size() - 1, -1, -1):
		var i0: int = str(kl[q][0]).find(part)
		if str(kl[q][0]).begins_with(line) and i0 >= 0:
			var at := []
			for i in [i0, i0 + part.length()]:
				for c in kl[q][3]:
					if i >= c[0] and i <= c[0] + c[1].length() and not (i == i0 and i == c[0] + c[1].length()):
						at.append(c[2] + (c[3] if i > c[0] else 0.0) if c[4] else c[2] + m.key_w([c[1].substr(0, i - c[0]), false], kl[q][2]))
						break
			m.pointer(Vector2((at[0] + at[1]) / 2, kl[q][1] - 4 * kl[q][2]), now())
			return true
	for e in m.text_log:
		if str(e[0]).begins_with(line):
			var sz := int(round(12 * e[2] * m.S))
			var w0: float = m.font.get_string_size(str(e[0]).substr(0, str(e[0]).find(part)), HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
			var w1: float = m.font.get_string_size(part, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
			var r: Rect2 = e[1]
			var q: Vector2 = Vector2(r.position.x + 2 + w0 + w1 / 2, r.get_center().y) / m.S
			if not m.hot(q.x, q.y): # 누를 수 있는 글이면 손 모양이 되어야 한다(TODO 277)
				_expect(false, "손 모양이 아님: %s %s" % [line, part])
			m.pointer(q, now())
			return true
	_expect(false, "글을 못 찾음: " + line)
	return false
func _mouse() -> bool:
	if m.mode == "load" or (m.mode == "open" and ms_i == 0) or sim < 1.0:
		return false
	if m.text_log == null:
		m.text_log = []
	if sim < ms_t:
		return true
	ms_t = sim + .15
	ms_i += 1
	var L := "ESC 계속    R 처음부터"
	match ms_i:
		1: m.deepMax = maxi(m.deepMax, 1) # 다음 프레임에 'N 밤의 깊이' 줄이 그려진다
		2:
			_click_text("X 약점 글쇠", "늘")
			_expect(m.keyAll, "X 줄 → 약점 글쇠")
			_click_text("X 약점 글쇠", "늘")
		3:
			var d0: int = m.depth
			_click_text("N 밤의 깊이", "깊이")
			_expect(m.depth != d0 and m.mode == "title", "N 줄 → 깊이")
			m.depth = 0
		4:
			_click_text("O 오프닝", "B 도감")
			_expect(m.mode == "book", "B 도감 → 도감")
			m.key("Escape", now())
		5:
			_click_text("O 오프닝", "다시")
			_expect(m.mode == "open", "O 줄 → 오프닝")
			ms_t = sim + 1.0
		6: m.key("J", now())
		7:
			var e0: bool = m.easy
			_click_text("E 난이도", "난이도")
			_expect(m.easy != e0, "E 줄 → 난이도")
			m.easy = false
		8:
			m.pointer(Vector2(300, 100), now())
			_expect(m.mode == "play", "빈 곳 → 시작")
			ms_t = sim + 1.5
		9: m.key("Escape", now())
		10:
			var v0: float = m.mvol
			_click_text("M 곡", "곡")
			_expect(m.mvol != v0 and m.paused, "쉼표 M → 곡 음량")
		11:
			var v1: float = m.svol
			_click_text("M 곡", "효과음")
			_expect(m.svol != v1 and m.paused, "쉼표 F → 효과음 음량")
		12:
			_click_text("V 흔들림", "흔들림")
			_expect(not m.shakeOn and m.paused, "쉼표 V → 흔들림")
		13:
			_click_text("V 흔들림", "→")
			_expect(is_equal_approx(m.cal, .005) and m.paused, "쉼표 → 화살표 → 박자 +5ms")
		14:
			_click_text("V 흔들림", "←")
			_expect(absf(m.cal) < .0001 and m.paused, "쉼표 ← 화살표 → 박자 −5ms")
		15:
			_click_text(L, "처음부터")
			_expect(m.mode == "play" and not m.paused, "쉼표 R → 처음부터")
			ms_t = sim + 1.5
		16: m.key("Escape", now())
		17:
			m.pointer(Vector2(100, 40), now())
			_expect(m.mode == "play" and not m.paused, "쉼표 빈 곳 → 계속")
		18: m.key("Escape", now())
		19:
			_click_text(L, "처음 화면")
			_expect(m.mode == "title" and not m.paused, "쉼표 Q → 처음 화면")
			_expect(not m.hot(300, 100), "빈 곳은 화살표")
		20, 23, 26: # 결과 화면(TODO 276)
			if ms_i == 23:
				_expect(m.mode == "title", "결과 화면 Q → 처음 화면")
			if ms_i == 26:
				_expect(m.mode == "play", "결과 화면 J → 다시 달리기")
				ms_t = sim + 2.4
			else:
				m.key("J", now())
				ms_t = sim + 1.0
		21, 24:
			m.g.state = "dead"
			m.g.emit("dead", {"t": m.st()})
			ms_t = sim + 1.8
		22: _click_text("J 다시 달리기", "처음 화면")
		25: _click_text("J 다시 달리기", "다시")
		27:
			_expect(m.mhide and Input.mouse_mode == Input.MOUSE_MODE_HIDDEN, "연주 중 2초 뒤 화살표 숨김")
			var ev := InputEventMouseMotion.new()
			ev.position = Vector2(200, 200)
			m._input(ev)
		28:
			_expect(not m.mhide and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "움직이면 다시 보임")
			report.append("마우스 %s" % ("MOUSEOK" if fl_ok == 0 else "MOUSEBAD"))
			_finish()
	m.text_log = []
	return true

## deadtip: 쓰러진 화면의 도움말이 그 판의 기록에 맞게 나오는지(TODO 252). 기록을 넣고 쓰러뜨려 본다
var dt_i := -1
var dt_t := 0.0
var dt_shot := true
func _deadtip() -> void:
	# [이름, 넣을 기록, 게이지, 쉬움, 나와야 하는 말, 새 기록인지, 점수] — 점수로 최고 기록 남기기(TODO 262)도 함께 본다
	# 바로 앞에서 본 도움말은 건너뛰므로(TODO 275) 같은 기록을 두 번 넣으면 다음 것이 나온다. 마지막 칸은 몇 번째 스테이지로 시작할지
	var L := [["쳐내기없음", {"perfect": 20, "parry": 0, "hurt": 6, "songs": 8, "weak": 6}, 40, false, "SPACE", false, 100, 0],
		["엇나감", {"perfect": 6, "off": 14, "parry": 3, "hurt": 6, "songs": 5, "weak": 4}, 40, false, "C 박자", true, 250, 0],
		["필살안씀", {"perfect": 20, "parry": 13, "hurt": 6, "songs": 8, "weak": 6}, 100, false, "L을", false, 200, 0],
		["약점모름", {"perfect": 20, "parry": 13, "hurt": 6, "songs": 8, "weak": 1}, 40, false, "1.6배", false, 250, 0],
		["헛손질", {"perfect": 20, "parry": 6, "hurt": 6, "songs": 8, "weak": 6, "whiff": 9}, 40, false, "빈 곳에서", false, 240, 0],
		["반만막음", {"perfect": 20, "parry": 4, "hurt": 6, "songs": 8, "weak": 6}, 40, false, "10번 가운데 4번", false, 230, 0],
		["보통난이도", {"perfect": 20, "parry": 4, "hurt": 6, "songs": 8, "weak": 6}, 40, false, "쉬움", true, 900, 0],
		["쉬움", {"perfect": 20, "parry": 13, "hurt": 6, "songs": 8, "weak": 6}, 40, true, "읽는 법", false, 10, 0],
		["보스", {"perfect": 20, "parry": 13, "hurt": 6, "songs": 8, "weak": 6}, 40, true, "금빛 막대", true, 0, 2]]
	if dt_i >= 0 and not dt_shot and sim > dt_t + 1.6:
		dt_shot = true
		var tip: String = m.deadTip
		_expect(m.newRec == L[dt_i][5], "새 기록 표시 %s (점수 %d)" % [m.newRec, m.g.score])
		_expect(m.mode == "dead" and (tip.contains(L[dt_i][4]) if L[dt_i][4] != "" else tip == ""), "%s → \"%s\"" % [L[dt_i][0], tip])
		if dir != "":
			_shot_go("dead_%s" % L[dt_i][0])
		dt_t = sim
		return
	if m.mode == "load" or m.mode == "open" or sim < 1.0 or not dt_shot or sim < dt_t + .3:
		return
	dt_i += 1
	if dt_i >= L.size():
		_expect(m.far_best() == [3, 0], "가장 멀리 간 기록 %s" % str(m.far_best()))
		report.append("쓰러진 화면 도움말 %s" % ("DEADTIPOK" if fl_ok == 0 else "DEADTIPBAD"))
		_finish()
		return
	m.easy = L[dt_i][3]
	m.new_run()
	m.g.st.merge(L[dt_i][1], true)
	m.g.ult = L[dt_i][2]
	m.g.score = L[dt_i][6]
	if L[dt_i][7]: # 보스가 서 있는 채로
		m.g.start_stage(L[dt_i][7], m.st())
		m.g.spawn(m.st())
	m.g.state = "dead"
	m.g.emit("dead", {"t": m.st()})
	dt_shot = false
	dt_t = sim

## book: 처음 화면 B로 도감에 들어가 다섯 종류의 모든 칸을 하나씩 튼다. 끝나면 처음 화면 → 새 판이 멀쩡한지(BOOKOK)
var bk_state := 0
var bk_t := 0.0
var bk_i := 0
var bk_shot := false
var bk_ult := ""
func _book() -> bool:
	var bk = m.book
	match bk_state:
		0:
			if m.mode == "title" and sim > 1.0:
				bk_ult = str(m.sget("ult", {}))
				m.key("B", now())
				_expect(m.mode == "book", "B로 도감에 들어감")
				for a in A:
					if a.begins_with("booktab="): # 그 종류부터 본다(그림만 찍을 때)
						bk.tab = int(a.substr(8))
						bk.pick(m)
						for i in range(bk.tab):
							bk_i += bk.count(i)
				bk_state = 1
				bk_t = sim
			return m.mode == "title"
		1:
			var k: String = bk.FOES[bk.sel[0]]
			var full: bool = bk.tab == 0 and (k == "skull" or (k == "king" and dir != "") or A.has("bookfull"))
			var q: float = 1.0 if dir != "" else .5 # 그림을 찍지 않을 때는 빨리
			var stay: float = (1.6 if dir == "" else 3.0) if bk.tab == bk.JT else (15.5 if full else 3.2 * q) if bk.tab == 0 else (1.8 if dir != "" else .5) if bk.tab == 1 else (4.0 if dir != "" else 2.6) if bk.tab == 2 else (2.6 if dir != "" else .9) if bk.tab == 3 else .5
			var when: float = 2.4 if bk.tab == 0 else 1.5 if bk.tab == 1 else 2.1 if bk.tab == 2 else 1.15 if bk.tab == 3 else .3
			if full and dir != "" and int((sim - bk_t) / .5) != int((sim - bk_t - 1.0 / 60) / .5):
				_shot_go("book_0%s_%04.1f" % [k, sim - bk_t])
			if not bk_shot and sim > bk_t + when:
				bk_shot = true
				if bk.tab == 0: # 약점 색을 바꿔 본다(TODO 267)
					var w0: String = m.g.foes[0].weak
					m.key("L", now())
					if m.g.foes[0].weak == w0:
						_expect(false, k + " L로 색이 바뀌지 않음")
				if dir != "":
					_shot_go("book_%d_%02d" % [bk.tab, bk.sel[bk.tab]])
			if sim < bk_t + stay:
				return true
			bk_t = sim
			bk_shot = false
			bk_i += 1
			if bk.sel[bk.tab] < bk.count(bk.tab) - 1:
				m.key("S", now())
			elif bk.tab < bk.TABS.size() - 1:
				m.key("D", now())
				if A.has("bookbg"):
					m.key("K", now())
			else:
				var want := 0
				for i in range(bk.TABS.size()):
					want += bk.count(i)
				_expect(bk_i == want, "모든 칸 %d개를 봄(%d)" % [want, bk_i])
				_expect(str(m.sget("ult", {})) == bk_ult, "본 필살기 수는 그대로")
				m.key("Escape", now())
				_expect(m.mode == "title" and m.g == null, "ESC로 처음 화면")
				bk_state = 2
			return true
		2:
			if sim > bk_t + 1.0:
				m.key("J", now())
				_expect(m.mode == "play" and m.g.stage == 0 and m.g.hp == m.g.maxhp and m.g.st.songs == 0, "그 뒤 새 판이 처음부터")
				bk_state = 3
				bk_t = sim
			return true
		3:
			if sim > bk_t + 6.0:
				_expect(m.mode == "play" and m.g.wave == 0, "새 판의 첫 적이 나옴(웨이브 %d)" % m.g.wave)
				report.append("도감 %s" % ("BOOKOK" if fl_ok == 0 else "BOOKBAD"))
				_finish()
			return true
	return false

## juice: 도감 '손맛'에서 하나씩 한 바퀴(없을 때 → 있을 때)를 틀며 재고, 이름표마다 달라져야 하는 값이 정말 다른지 본다
const JU_WANT := {"tune": "sfx", "vary": "sfx", "grade": "push", "hold": "early", "air": "dy", "grow": "jw", "calm": "puff", "shake": "dx", "squash": "sq", "push": "push", "kick": "kick", "stamp": "pop", "lag": "lag", "dip": "dip", "thud": "sfx", "clang": "sfx", "click": "cut", "lean": "lean", "flinch": "x2", "lamp": "lamp", "pop": "pops", "combo": "hot", "mybar": "mylag", "pick": "pick", "tally": "tally", "start": "open", "last": "last", "ready": "ready", "count": "count", "gate": "open", "rally": "sfx", "tape": "bend", "heal": "heal", "snap": "snap", "edge": "edge", "pulse": "pulse", "hush": "hush", "close": "lean", "enter": "soft", "deal": "sfx"} # 이름표: 달라져야 하는 값
var ju_only := 0
var ju_state := 0
var ju_t := 0.0
var ju_side := -1
var ju_v := [{}, {}]
var ju_puff := 0
var ju_h := -9.0
var ju_h0 := -9.0 # 바로 앞 프레임의 값: 차례가 바뀌는 프레임에 맞은 것도 새 차례로 센다
var ju_x := 0.0
var ju_x2 := 0.0
var ju_n := 0
func _ju_add(k: String, v: float) -> void:
	ju_v[ju_side][k] = ju_v[ju_side].get(k, 0.0) + v

func _ju_list(k: String, v: float) -> void: # 맞을 때마다 하나씩
	if not ju_v[ju_side].has(k):
		ju_v[ju_side][k] = []
	ju_v[ju_side][k].append(snappedf(v, .01))

## 손맛 edge(무너지기 직전)가 규칙과 같은가: 완벽한 쳐내기 한 번에 정말 무너지는 자세에서만 켜져야 한다
func _edge_rule() -> void:
	for k in ["king", "sorcerer"]:
		var bad := 0
		var lo := -1
		for p in range(60, 100):
			var q = Core.Game.new({"bpmOf": func(n): return Sound.BPM[n]})
			q.start_stage(2 if k == "king" else 5, 0.0)
			var f := {"k": k, "id": 1, "hp": 1e6, "max": 1e6, "d": Core.FOE[k], "born": 0.0, "arrive": 0.0, "i": 0, "weak": "D", "guard": false, "burn": 0, "hitT": -9.0}
			q.foes = [f]
			q.posture = p
			var g0 = m.g
			m.g = q
			var e: bool = m.edge(f, 10.0)
			m.g = g0
			q.strikes = [{"T": 10.0, "foe": f, "slot": 0, "cued": true, "done": null, "dmg": 0.0}]
			q.guard_key(10.0)
			if e != (q.break_until > 10.0):
				bad += 1
			if e and lo < 0:
				lo = p
		_expect(bad == 0 and lo > 0, "자세 %s: %d부터 깜박임, 완벽한 쳐내기 한 번에 무너지는 때와 같음(다른 값 %d개)" % [k, lo, bad])

func _juice() -> bool:
	var bk = m.book
	match ju_state:
		0:
			if m.mode == "title" and sim > 1.0:
				m.key("B", now())
				m.key("A", now()) # 왼쪽으로 한 칸 = 맨 끝의 손맛
				_expect(m.mode == "book" and bk.tab == bk.JT and bk.count(bk.tab) == Juice.LIST.size(), "B, A → 손맛 (%d가지)" % Juice.LIST.size())
				for j in Juice.LIST:
					_expect(JU_WANT.has(j.id) and bk.PLAY.has(j.v), "%s: 재는 값과 보기가 정해져 있음" % j.id)
				_edge_rule()
				ju_state = 1
			return m.mode == "title"
		1:
			var J: Dictionary = Juice.LIST[bk.sel[bk.JT]]
			var f: Dictionary = m.g.foes[0] if m.g.foes.size() else {}
			if bk.j_t == -INF or f.is_empty():
				return true
			if ju_side == 1 and bk.side == 0: # 한 바퀴가 끝났다
				var k: String = JU_WANT.get(J.id, "")
				var a = ju_v[0].get(k, 0.0)
				var b = ju_v[1].get(k, 0.0)
				if a is Array or b is Array:
					_expect(str(a) != str(b) and a is Array and b is Array, "손맛 %s(%s): 칠 때마다 %s 없을 때 %s → 있을 때 %s" % [J.n, J.id, k, a, b])
				else:
					_expect(absf(a - b) > .05 * maxf(absf(a), absf(b)) and absf(a - b) > .01, "손맛 %s(%s): %s 합 없을 때 %.2f → 있을 때 %.2f" % [J.n, J.id, k, a, b])
				ju_side = -1
				ju_n += 1
				var on0: bool = Juice.on(J.id)
				m.key("L", now())
				_expect(Juice.off.has(J.id) and m.sget("juice", []).has(J.id), J.id + " L → 끔, 저장됨") if ju_n < 3 else null
				m.key("L", now())
				_expect(not Juice.off.has(J.id) and not m.sget("juice", []).has(J.id), J.id + " L → 켬, 저장됨") if ju_n < 3 else null
				if ju_only > 0 and ju_n >= ju_only: # 앞의 몇 가지만 보고 끝냄(찍어 볼 때)
					report.append("손맛 앞의 %d가지만 봄" % ju_n)
					_finish()
					return true
				if ju_n == Juice.LIST.size():
					m.key("Escape", now())
					_expect(m.mode == "title" and Juice.demo.is_empty() and Juice.off.is_empty(), "나오면 모두 켜진 채")
					ju_state = 2
					ju_t = sim
				else:
					m.key("S", now())
				return true
			if bk.side != ju_side and (ju_side >= 0 or bk.side == 0):
				ju_side = bk.side
				ju_v[ju_side] = {}
				m.snd.slog = []
				ju_v[ju_side].sfx = m.snd.slog # 이 차례에 난 소리
				ju_puff = m.puffed
				ju_h = ju_h0
			if ju_side < 0:
				return true
			var x: float = m.foeX.get(f.id, 0.0)
			ju_h0 = f.get("hx", -9.0)
			if f.get("hx", -9.0) != ju_h: # 새로 맞음
				ju_h = f.get("hx", -9.0)
				ju_x = x
				_ju_list("push", f.get("push", 0.0))
				_ju_list("jw", f.get("jw", 0.0))
			if m.vt - ju_h < .05:
				_ju_add("early", absf(x - ju_x))
			_ju_add("dx", absf(f.get("px", x) - x - f.get("dx0", 0.0)))
			_ju_add("dy", absf(f.get("py", 0.0) - (m.GY + f.get("ly", 0.0))))
			_ju_add("sq", f.get("sq", 0.0))
			f.sq = 0.0
			_ju_add("kick", absf(m.kick) + m.kzoom * 100)
			_ju_add("lag", m.hp_lag(f) - f.hp / f.max)
			_ju_add("dip", m.snd.dipv)
			_ju_add("lean", m.lean * 100)
			_ju_add("hush", 1.0 if m.snd.mus_t < .1 else 0.0)
			_ju_add("soft", 1.0 if m.snd.mus_t < .5 else 0.0)
			_ju_add("lamp", absi(m.lamp_sway()))
			if m.slices.size() and not ju_v[ju_side].has("cut"): # 갈라진 때(차례가 시작된 뒤 몇 박)
				ju_v[ju_side]["cut"] = snappedf((m.st() - bk.j_t) / m.g.beat, .01)
			_ju_add("pops", m.pops.filter(func(q): return m.vt - q.t < m.bt() / 3).size())
			_ju_add("hot", 1.0 if m.combo_hot() else 0.0)
			_ju_add("mylag", (maxf(0.0, m.my_lag - m.g.hp / m.g.maxhp)) if Juice.on("mybar") else 0.0)
			_ju_add("pick", 1.0 if m.pickT >= 0 else 0.0)
			_ju_add("open", 1.0 if m.now_ms - m.open_ms < 600 else 0.0)
			_ju_add("ready", 1.0 if m.now_ms - m.ult_ms < 300 else 0.0)
			_ju_add("count", 1.0 if m.count_to > 0 else 0.0)
			_ju_add("bend", 1.0 if m.snd.bend >= 0 else 0.0)
			_ju_add("heal", 1.0 if m.now_ms - m.heal_ms < 600 and Juice.on("heal") else 0.0)
			_ju_add("snap", 1.0 if m.now_ms - m.snap_ms < 550 and Juice.on("snap") else 0.0)
			_ju_add("last", m.last_n)
			m.last_n = 0
			_ju_add("edge", m.edge_n)
			m.edge_n = 0
			_ju_add("pulse", 1.0 if m.lit(10) != (fposmod(m.st() / m.bt(), 1.0) < .5) else 0.0) # 박과 어긋나게 켜져 있거나 꺼져 있는 프레임
			_ju_add("tally", 1.0 if J.id == "tally" and m.tally_q() < 2 else 0.0)
			if m.g.foes.size() > 1 and f.hp > 0: # 앞의 적이 쓰러진 뒤 여섯 프레임 동안 뒤의 적이 나온 거리(움찔하면 그동안은 멈춰 있다)
				ju_x2 = m.foeX.get(m.g.foes[1].id, 0.0)
				ju_v[ju_side].n2 = 0
			elif m.g.foes.size() > 1 and ju_v[ju_side].get("n2", 9) < 6:
				ju_v[ju_side].n2 += 1
				ju_v[ju_side].x2 = ju_x2 - m.foeX.get(m.g.foes[1].id, 0.0)
			for n in m.nums:
				_ju_add("pop", m.num_pop(n) - 1.0)
			if m.puffed != ju_puff:
				_ju_list("puff", m.puffed - ju_puff)
				ju_puff = m.puffed
			if dir != "" and int(sim * 60) % 4 == 0:
				var bi: float = (m.st() - bk.j_t) / m.g.beat
				if bi >= 0 and (A.has("juall") or J.r == Juice.LAST):
					_shot_go("ju_%s_%d_%05.2f" % [J.id, ju_side, bi])
			return true
		2:
			if sim > ju_t + .5:
				m.key("J", now())
				_expect(m.mode == "play", "그 뒤 새 판")
				report.append("손맛 %d가지 %s" % [ju_n, "JUICEOK" if fl_ok == 0 else "JUICEBAD"])
				_finish()
			return true
	return false

## pausephrase: 악구 직후 쉼표 화면을 찍고(pause_phrase.png) 다시 이어 치는지 본다(TODO 244)
var pp_state := 0
var pp_t := 0.0
func _pausephrase() -> void:
	if pp_state == 1 and sim > pp_t + .6:
		_shot_go("pause_phrase")
		report.append("PAUSEPHRASE 쉼표 %s, 악구 이름 %s" % [m.paused, m.fmsg.s if m.fmsg != null else "-"])
		pp_state = 2
		pp_t = sim
	elif pp_state == 2 and sim > pp_t + .4:
		if A.has("pausev"): # 쉼표에서 V(TODO 249): 흔들림·번쩍임이 바뀌고 저장값도 같은지
			var a0: bool = m.shakeOn
			m.key("V", now())
			report.append("PAUSEV 쉼표에서 V → 흔들림 %s → %s, 저장값 %s, 쉼표 그대로 %s %s" % [a0, m.shakeOn, m.sget("shake", true), m.paused, "PAUSEVOK" if a0 != m.shakeOn and m.sget("shake", true) == m.shakeOn and m.paused else "PAUSEVBAD"])
			pp_state = 5 # 바뀐 쉼표 화면을 조금 뒤에 찍는다
			pp_t = sim
			return
		m.key("Escape", now())
		pp_state = 3
		pp_t = sim
	elif pp_state == 5 and sim > pp_t + .3:
		if A.has("pausev"): # 쉼표에서 → 두 번, ← 한 번(TODO 250): 박자 보정이 +5ms 되고 저장되는지
			var c0: float = m.cal
			m.key("ArrowRight", now())
			m.key("ArrowRight", now())
			m.key("ArrowLeft", now())
			var dc := int(roundf((m.cal - c0) * 1000))
			report.append("PAUSECAL 쉼표에서 → → ← : 박자 %+dms → %+dms (차 %+dms), 저장값 %+dms %s" % [int(roundf(c0 * 1000)), int(roundf(m.cal * 1000)), dc, int(roundf(m.sget("cal", 0.0) * 1000)), "PAUSECALOK" if dc == 5 and is_equal_approx(m.sget("cal", 0.0), m.cal) and m.paused else "PAUSECALBAD"])
		pp_state = 7 # 바뀐 화면은 한 걸음 뒤에 찍는다(같은 걸음에 찍으면 바뀌기 전 화면이 찍힘)
		pp_t = sim
	elif pp_state == 7 and sim > pp_t + .2:
		_shot_go("pause_v")
		pp_state = 6
		pp_t = sim
	elif pp_state == 6 and sim > pp_t + .3:
		m.key("Escape", now())
		pp_state = 3
		pp_t = sim
	elif pp_state == 3 and sim > pp_t + 1.0:
		report.append("PAUSEPHRASE 다시 연주 %s" % [m.mode == "play" and not m.paused])
		_finish()

func _keep_alive(g) -> void:
	g.hp = g.maxhp
	for f in g.foes:
		if f.hp > 0:
			f.hp = maxf(f.hp, f.max * .9)

## 악구 26개의 마무리 연출을 차례로 강제한다. 마무리 뒤 0.7박에서 화면을 저장
func _fx(g) -> void:
	_keep_alive(g)
	if g.alive().is_empty() or g.here(m.st()).is_empty():
		return
	var t: float = m.st() - m.cal
	if fx_i < 0 or (t > fx_t + g.beat * 4 and g.queue.is_empty() and m.hero.fx == null):
		fx_i += 1
		if fx_i >= Core.SONG_ORDER.size():
			_finish()
			return
		var id: String = Core.SONG_ORDER[fx_i]
		var S: Dictionary = Core.SONGS[id]
		if not g.songs.has(id):
			g.songs.append(id)
		var e: float = g.grid_up(t + .05, 2)
		var k0: String = S.keys[0]
		var P := {"t0": e, "c": [id], "n": S.keys.length(), "g": [], "el": null}
		if Core.ELEM.has(k0):
			P.el = k0
		for i in range(S.keys.length()):
			P.g.append("perfect")
		g.phrase = null
		g.finish(id, P, t, e)
		m.handle()
		fx_t = t
		fx_name = id
		fx_shot = false
		report.append("fx %s ok" % id)
	elif not fx_shot and t > fx_t + g.beat * .7:
		fx_shot = true
		if dir != "":
			_shot_go("fx_%02d_%s" % [fx_i, fx_name])

## 필살기 11종을 차례로. 자유 입력은 원본 판정(readUlt)에 맞는 키를 넣는다
func _ultfx(g) -> void:
	_keep_alive(g)
	var t: float = m.st() - m.cal
	if g.u == null:
		if g.here(t).is_empty():
			return
		if ult_started:
			ult_started = false
		ult_i += 1
		if ult_i >= ult_plan.size():
			_finish()
			return
		g.ult = 100
		g.phrase = null
		m.key("L", now())
		if g.u == null:
			ult_i -= 1
			return
		ult_started = true
		var plan: String = ult_plan[ult_i]
		var ks: Array = []
		match plan:
			"void": ks = []
			"issen": ks = ["K"]
			"cross": ks = ["J", "K", "J"]
			"season": ks = ["W", "A", "S", "D", "J", "K", "W"]
			"crush": ks = ["K", "K", "K", "J", "K", "K"]
			"band": ks = ["J", "K", "J", "K", "J", "K", "J", "K"]
			"flurry":
				for i in range(20):
					ks.append(["W", "J", "K", "A", "J", "K"][i % 6])
			_: ks = [plan, plan, "J", plan, plan, "K", plan]
		ult_keys = []
		var base: float = g.grid_up(g.u.t0 + .3, 1)
		for i in range(ks.size()):
			var at: float = base + i * g.e8 if plan == "band" else (g.u.t0 + .2 + i * .07 if plan == "flurry" else base + i * g.e8 * (.6 if plan == "season" else 1.5) + .013)
			ult_keys.append([at, ks[i]])
		fx_shot = false
		return
	if g.u.kind == null:
		while ult_keys.size() and t >= ult_keys[0][0]:
			m.key(ult_keys[0][1], now())
			ult_keys.pop_front()
		return
	if not fx_shot and t > g.u.fin + g.beat * 1.6:
		fx_shot = true
		report.append("ult plan=%s kind=%s %s" % [ult_plan[ult_i], g.u.kind, "ULTOK" if ult_plan[ult_i] == g.u.kind else "ULTBAD"])
		if dir != "":
			_shot_go("ult_%02d_%s" % [ult_i, g.u.kind])

# ---------- novice: 처음 하는 사람 흉내
var nov_n := 0
var nov_skill := 0
var nov_i := 0
var nov_t0 := -1.0
var nov_e := -9.0       # 지금 치려는 음의 시각
var nov_at := INF       # 실제로 누를 시각
var nov_key := ""
var nov_ps := {}        # 공격 시각 → 스페이스를 누를 시각
var nov_ult := -1.0
var nov_hint := {}
var nov_first_hurt := -1.0
var nov_stage_t := {}
var nov_miss := 0

func _novice(g, tt: float) -> void:
	if nov_t0 < 0:
		nov_t0 = sim
		nov_e = -9.0
		nov_at = INF
		nov_ps = {}
		nov_ult = -1.0
		nov_hint = {}
		nov_first_hurt = -1.0
		nov_stage_t = {}
		nov_miss = 0
	var el: float = sim - nov_t0
	if not nov_stage_t.has(g.stage):
		nov_stage_t[g.stage] = el
	if g.st.hurt > 0 and nov_first_hurt < 0:
		nov_first_hurt = el
	var hk: String = m.hint_pick(tt)
	nov_hint[hk] = nov_hint.get(hk, 0.0) + 1.0 / 60.0
	var sd: float = [.07, .045][nov_skill]
	# 쳐내기: 두 번 맞은 뒤에야 알아차리고, 그 뒤에도 절반쯤만
	for s in g.strikes:
		if s.done == null and not nov_ps.has(s.T):
			var p: float = [.0 if g.st.hurt < 2 else .5, .75][nov_skill]
			nov_ps[s.T] = s.T + randfn(.015, sd) if randf() < p else INF
		if s.done == null and tt >= nov_ps.get(s.T, INF):
			nov_ps[s.T] = INF
			m.key(" ", now())
	# 필살: 찬 뒤 한참 있다가 누르고 아무 키나 마구
	if g.ult >= 100 and g.u == null and g.alive().size():
		if nov_ult < 0:
			nov_ult = el
		elif el - nov_ult > [6.0, 2.0][nov_skill]:
			m.key("L", now())
			nov_ult = -1.0
			return
	if g.u != null:
		if g.u.kind == null and randf() < .1:
			m.key("WASDJK"[randi() % 6], now())
		return
	# 음: 제안된 악구를 따라가되 늦고 고르지 않게
	var id = null
	var t0 := 0.0
	var n := 0
	if g.phrase != null:
		id = g.phrase.c[0]
		t0 = g.phrase.t0
		n = g.phrase.n
	elif g.sug != null:
		id = g.sug.id
		t0 = g.sug.t0
	if id != null:
		var so: Dictionary = Core.SONGS[id]
		if n < so.keys.length():
			var e: float = t0 + so.slots[n] * g.e8
			if absf(e - nov_e) > .001 and e - tt < .35:
				nov_e = e
				var miss: bool = randf() < [.15, .06][nov_skill]
				nov_at = INF if miss else e + randfn(.015, sd)
				nov_miss += 1 if miss else 0
				nov_key = so.keys[n] if randf() > [.06, .02][nov_skill] else "WASDJK"[randi() % 6]
	if tt >= nov_at:
		nov_at = INF
		m.key(nov_key, now())

func _novice_end() -> bool:
	var g = m.g
	var s: Dictionary = g.st
	var L: Array = []
	for k in nov_hint:
		L.append("%s=%.0f" % [k if k != "" else "없음", nov_hint[k]])
	nov_i += 1
	print("REPORT NOVICE %d판 %s %.0f초 %d스테이지 웨이브 %d 점수 %d | 완벽 %d·좋음 %d·보통 %d·엇나감 %d·빼먹음 %d | 악구 %d 쳐내기 %d 맞음 %d(처음 %.0f초) | 스테이지 시각 %s | 안내(초) %s | 도움말 %s" % [
		nov_i, m.mode, sim - nov_t0, g.stage + 1, g.wave + 1, g.score, s.perfect, s.great, s.good, s.off, nov_miss, s.songs, s.parry, s.hurt, nov_first_hurt,
		str(nov_stage_t.values().map(func(x): return int(x))), " ".join(L), m.deadTip if m.mode == "dead" else "-"])
	nov_t0 = -1.0
	if nov_i >= nov_n:
		_finish()
		return true
	return false

# ---------- layers: 네 층을 트는 사이에 소리 섞기가 끼어들면 층끼리 어긋난 채 간다(12/28에 1000번 가운데 11번이던 것)
var ly_i := 0
var ly_w := 0
var ly_bad := 0
var ly_max := 0.0
func _layers() -> void:
	if ly_w > 0:
		ly_w -= 1
		if ly_w == 0:
			AudioServer.lock()
			var L: Array = m.snd.players.map(func(p): return p.get_playback_position())
			AudioServer.unlock()
			var d: float = L.max() - L.min()
			ly_max = maxf(ly_max, d)
			if d > .001:
				ly_bad += 1
		return
	if ly_i >= 400:
		report.append("곡 층 400번 가운데 어긋나게 시작 %d번, 가장 크게 %.1fms %s" % [ly_bad, ly_max * 1000, "LAYEROK" if ly_bad == 0 else "LAYERBAD"])
		_finish()
		return
	ly_i += 1
	m.snd.play(["road", "mist", "king", "fire", "shrine", "moon"][ly_i % 6])
	ly_w = 5
