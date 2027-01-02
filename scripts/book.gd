## 도감 (12/27 사용자 요청: "게임내에서 어떤게 나오는지 볼수있는 공간이있으면좋겠음 / 적이나 컷인이나 기술같은거?")
## 처음 화면 B. 적·컷인·필살기·악구를 하나씩 골라 게임에서 쓰는 그림과 연출을 그대로 틀어 본다(새 그림 없음).
## 실제 판이 아니라 연습판(Core.Game)을 하나 만들어 쓴다: 적은 쓰러지지 않고, 적의 공격 예고와 웨이브는 흐르지 않는다.
## 저장값(본 필살기 수, 쳐내기 안내 등)은 바꾸지 않는다. 아직 못 본 것도 모두 보인다.
class_name BookMode
extends RefCounted

const TABS := ["적", "컷인", "필살기", "악구", "읽는 법", "손맛"]
const TW := 52.0 # 위 줄에서 종류 하나의 폭
const FOES := ["goblin", "eye", "skull", "shroom", "spear", "ronin", "king", "sorcerer"]
## 규칙(core.gd)에 있는 특징만 적는다
const TRAIT := {
	"goblin": "가장 먼저 만나는 적. 박자에 맞춰 때린다",
	"eye": "떠다니는 적. 체력이 낮다",
	"skull": "방패로 막으면 피해가 4분의 1. 강공이나 악구로 깬다",
	"shroom": "체력이 높고 한 방이 아프다",
	"spear": "박자 사이를 노려 엇박으로 찌른다",
	"ronin": "세 번 연달아 벤다",
	"king": "보스. 약점이 번개와 얼음을 오간다",
	"sorcerer": "마지막 보스. 약점이 네 속성을 돈다",
}
## [그림, 색, 이름, 언제 나오는지, 더 붙일 값]
const CUTS := [
	["cut1", "#ff5b6b", "일섬", "약공·강공으로 시작한 악구를 끝냈을 때", {}],
	["cut2", "#ff5b6b", "삼연섬", "약공·강공으로 시작한 악구를 끝냈을 때", {}],
	["cut3", "#ff5b6b", "발도", "약공·강공으로 시작한 악구를 끝냈을 때", {}],
	["cut4", "#ff5b6b", "난무", "약공·강공으로 시작한 악구를 끝냈을 때", {}],
	["cut_W", "W", "초승달", "바람 악구를 끝냈을 때", {}],
	["cut_A", "A", "서리꽃", "얼음 악구를 끝냈을 때", {}],
	["cut_S", "S", "불씨", "불 악구를 끝냈을 때", {}],
	["cut_D", "D", "뇌격", "번개 악구를 끝냈을 때", {}],
	["cut2", "#ffe27a", "필살", "필살기를 켰을 때 (넷 가운데 하나)", {"low": 1}],
	["p_king", "#6fb7ff", "망국의 여왕", "3스테이지 보스가 나올 때", {"boss": 1}],
	["p_sorcerer", "#c77dff", "달을 삼킨 자", "6스테이지 보스가 나올 때", {"boss": 1}],
]
const CUT_NAME := ["눈매 하나", "눈매 둘", "눈매 셋", "눈매 넷", "바람", "얼음", "불", "번개", "필살기", "망국의 여왕", "달을 삼킨 자"]
## 화면에 나오는 것이 무엇인지(TODO 261): [이름, 어디에 보이는지, 설명]. 규칙(core.gd)에 있는 사실만 적는다
const READ := [
	["체력", "왼쪽 위 첫째 막대", "적의 공격을 막지 못하면 줄어요. 스테이지를 깨면 최대 체력의 30%까지 되찾아요."],
	["흥", "왼쪽 위 둘째 막대 (음표)", "박자에 맞게 칠수록 차고, 엇나가거나 맞으면 줄어요. 흥, 가락, 신명, 무아지경으로 오를 때마다 위력이 12%씩 세지고 반주가 하나씩 쌓여요."],
	["필살", "왼쪽 위 셋째 막대 (달)", "치고, 쳐내고, 약점을 맞히면 차요. 가득 차면 L을 누르고 마음대로 치세요. 어떻게 쳤는지에 따라 필살기 열한 가지가 나와요."],
	["판정", "악보 줄 왼쪽", "PERFECT 1.5배, GREAT 1.2배, GOOD 1배, 엇나감 0.4배로 베요. 엇나가도 악구는 이어지지만 잠깐 비틀거려요."],
	["악구", "오른쪽 위 표", "정해진 키를 박자에 맞춰 끝까지 치면 마무리 기술이 나가요. W A S D로 시작하면 그 속성이에요. 모두 GREAT 이상이고 절반이 PERFECT면 1.3배."],
	["약점", "적의 몸 색", "같은 속성의 악구로 마무리하면 피해가 1.6배예요. 보스는 네 마디마다 색이 바뀌어요."],
	["쳐내기", "맨 아랫줄", "붉은 표시가 칸에 들어올 때 SPACE를 누르면 막으면서 되받아쳐요. 흥과 필살도 차요."],
	["방패", "도깨비가면의 무사", "방패를 들고 있으면 한 번 칠 때의 피해가 4분의 1이에요. 강공 K나 악구 마무리로 깨요."],
	["보스 자세", "보스 체력 아래 금빛 막대", "보스의 공격을 쳐내면 차요. 하얗게 깜박이면 거의 다 온 거예요. 가득 차면 두 마디 남짓 무너져서 피해가 1.8배로 들어가요."],
	["달의 시험", "강화를 고르는 화면", "W로 켜면 다음 스테이지 적의 체력이 1.3배가 되고 더 자주 공격해요. 대신 깨면 강화를 두 번 골라요."],
	["밤의 깊이", "처음 화면 (끝까지 깨면 열림)", "한 칸 깊어질 때마다 적 체력이 15%, 맞는 피해가 10%씩 늘어요."],
]
const ELN := {"W": "바람", "A": "얼음", "S": "불", "D": "번개"}
const ROWS := 11
## 손맛(12/28 "뭐넣었는지 알수있게해줘"): 같은 장면을 그것이 없을 때와 있을 때로 번갈아 보여 준다. 목록은 scripts/juice.gd
const JT := 5
const PLAY := { # 보기: [[몇 박째, 할 일] …], 한 차례의 길이(박), 적의 체력(다 맞아도 남게)
	"hits": [[[0, "J"], [1, "J"], [2, "K"], [3, "fin"]], 5.0, 100.0], # 약공 둘, 강공, 마지막 한 방
	"grade": [[[0, "good"], [1, "great"], [2, "perfect"]], 4.0, 60.0],
	"air": [[[0, "up"], [.25, "J"], [.75, "J"], [1.25, "K"]], 3.0, 60.0],
	"song": [[[0, "song"]], 5.0, 700.0],
	"chips": [[[0, "J"], [1, "J"], [2, "miss"], [3, "song"]], 7.0, 700.0],
	"thud": [[[0, "J"], [1, "miss"], [2, "K"], [3, "missK"]], 5.0, 60.0], # 맞음과 헛침을 번갈아
	"last": [[[0, "J"], [1, "die"]], 4.0, 60.0],
	"down": [[[0, "J"], [1, "die"]], 4.0, 60.0],
	"build": [[[0, "pJ"], [.5, "pJ"], [1, "pJ"], [1.5, "pJ"], [2, "pK"]], 7.0, 700.0], # 난무를 실제로 친다
	# 화면 표시: 가운데에 그 표시를 그려 보여 준다
	"ui_pop": [[[.19, "pJ"], [1.12, "pJ"], [2, "pK"], [4.31, "pJ"]], 6.0, 700.0], # GOOD, GREAT, PERFECT, 엇나감
	"ui_hp": [[[0, "hurt"], [2, "hurt"]], 4.0, 60.0],
	"ui_snap": [[[0, "cJ"], [.5, "cJ"], [1, "snap"]], 3.5, 60.0],
	"ui_heal": [[[1, "heal"]], 3.0, 60.0],
	"ui_combo": [[[0, "cJ"], [.5, "cJ"], [1, "cJ"], [1.5, "cJ"]], 4.0, 60.0],
	"ui_card": [[[0, "cards"], [2, "pick"]], 4.0, 60.0],
	"ui_tally": [[[0, "tally"]], 5.0, 60.0],
	"ui_start": [[[.5, "open"]], 3.0, 60.0],
	"ui_gate": [[[.5, "gate"]], 3.0, 60.0],
	"tune": [[[0, "cue0"], [1, "par"], [1.5, "cue1"], [2.5, "par"], [3, "eA"], [3.5, "eA"]], 5.5, 100.0], # 예고음, 쳐내기, 얼음
	"vary": [[[0, "eD"], [.5, "eD"], [1, "eD"], [1.5, "eD"], [2, "eD"], [2.5, "die"]], 5.0, 100.0], # 번개 다섯 번, 쓰러뜨림
	"rally": [[[0, "par"], [.5, "par"], [1, "par"], [1.5, "par"]], 4.0, 100.0], # 보스를 세워 자세 막대도 함께 보여 준다
	"ui_edge": [[[0, "par"], [1, "par"]], 5.0, 100.0], # 두 번 쳐내면 무너지기 직전까지 찬다
	"ui_pulse": [[[0, "J"], [1, "J"], [2, "J"], [3, "J"]], 5.0, 60.0], # 박마다 치면서 깜박임이 맞는지 본다
	"dead": [[[0, "dead"]], 6.0, 60.0],
	"enter": [[[0, "far"], [2, "in"], [4, "arrive"]], 7.5, 100.0], # 게임과 같이 둘째 박에 나타나 넷째 박에 멈춰 선다
	"ui_deal": [[[.5, "deal"]], 3.5, 60.0],
	"iai": [[[0, "iai"], [2, "q"], [3, "q"], [4, "q"], [5, "q"], [9, "click"], [10, "cut"]], 12.5, 100.0], # 보스를 발도로 벤다(쓰러지기 전까지)
	"ui_ready": [[[0, "J"], [1, "J"], [1, "full"]], 4.0, 60.0],
	"ui_last": [[[0, "pJ"], [1, "pJ"], [2, "pK"]], 5.0, 700.0], # 일섬
	"ui_count": [[[0, "stop"], [4, "J"], [5, "J"]], 7.0, 60.0], # 쉼표를 풀면 세 박을 세고 이어진다
	"ui_count0": [[[0, "stop"], [.5, "J"], [1.5, "J"]], 3.5, 60.0], # 이름 끝에 0: '없을 때'의 차례가 다를 때
	"guard": [[[0, "J"], [1, "J"], [2, "K"]], 4.0, 100.0], # 방패: 막힘 둘, 강공에 깨짐
}

var tab := 0
var sel := [0, 0, 0, 0, 0, 0]
var side := 1       # 손맛: 0 없을 때, 1 있을 때
var j_t := -INF     # 이번 차례가 시작된 곡 시각
var j_i := 0
var j_lab := ""     # 지금 무엇을 쳤는지
var tint := "" # 적 칸에서 L로 바꿔 보는 약점 색(빈 글이면 기본)
var bg := 0
var at := -1.0      # 이 시각(vt)이 되면 고른 것을 튼다
var plan: Array = [] # 적: [이름, 할 일, 몇 박]
var step_i := -1
var step_t := 0.0
var hit_n := 0
var ids := 1000
var shown := 0      # 시험용: 튼 횟수

func ults() -> Array:
	return Core.ULT.keys()

func count(i: int) -> int:
	return [FOES.size(), CUTS.size(), Core.ULT.size(), Core.SONG_ORDER.size(), READ.size(), Juice.LIST.size()][i]

func open(m) -> void:
	m.reset_run()
	m.g = Core.Game.new({"bpmOf": func(n): return Sound.BPM[n]})
	m.hero.x = m.HX
	m.mode = "book"
	if m.snd.cur == null or m.snd.cur.name != Core.STAGES[0].music:
		m.snd.play(Core.STAGES[0].music)
	m.g.start_stage(0, m.st())
	m.g.next_bar = 1 << 40 # 적의 공격 예고가 나오지 않게
	m.g.drain()
	pick(m)

func close(m) -> void:
	clear(m)
	m.g = null
	m.to_title()

func clear(m) -> void:
	var g = m.g
	Juice.demo = []
	m.offers = null
	m.pickT = -1.0
	m.pops = []
	m.judge = null
	m.my_lag = 1.0
	m.hurt_ms = -1e9
	m.combo_ms = -1e9
	m.snap_ms = -1e9
	m.heal_ms = -1e9
	m.ult_ms = -1e9
	m.open_ms = -1e9
	m.count_to = 0.0
	g.combo = 0
	if not m.qte.is_empty() or not m.fin.is_empty(): # 발도 보기 도중
		m.qte = {}
		m.fin = {}
		m.snd.hush(1)
	if g.u != null:
		g.u = null
		m.snd.ult_out()
	g.queue = []
	g.strikes = []
	g.phrase = null
	g.shield = 0
	g.posture = 0.0
	g.foes = []
	m.wipe_fx()
	m.hero.fx = null
	m.hero.an = "run"
	m.hero.t = -9.0
	m.hero.erase("ub")

## 고른 것을 처음부터
func pick(m) -> void:
	clear(m)
	m.g.stage = bg
	at = m.vt + .3 # 빠르게 넘길 때는 틀지 않는다
	step_i = -1
	step_t = -INF
	side = 1
	j_t = -INF
	j_lab = ""
	if tab == 0:
		plan = foe_plan(m, FOES[sel[0]])
	elif tab == JT:
		jfoes(m)
	elif tab == 2 or tab == 3:
		for k in ["goblin", "spear"]:
			m.g.foes.append(foe(m, k, m.g.foes.size(), m.st() - 9))

func foe(_m, k: String, i: int, born: float) -> Dictionary:
	var d: Dictionary = Core.FOE[k]
	ids += 1
	return {"k": k, "id": ids, "hp": 1e6, "max": 1e6, "d": d, "born": born, "arrive": born + 1.0, "i": i, "weak": tint if tint != "" and tab == 0 else d.weak, "guard": d.has("guard"), "burn": 0, "hitT": -9.0}

func foe_plan(m, k: String) -> Array:
	var r := [["나타남", "in", 3.0], ["기다림", "idle", 3.0], ["공격", "atk", 4.0]]
	if m.MAN[k].an.has("atk2"):
		r.append(["다른 공격", "atk2", 4.0])
	if Core.FOE[k].has("guard"):
		r.append(["방패가 깨짐", "break", 2.0])
		r.append(["방패 없이 공격", "atk", 4.0])
	r.append(["맞음: 약공, 강공, 마지막 한 방", "hit", 4.0])
	r.append(["쓰러짐", "end", 5.0])
	return r

func key(m, k: String) -> void:
	var n := count(tab)
	match k:
		"Escape", "Q", "B":
			close(m)
			return
		"A", "ArrowLeft":
			tab = posmod(tab - 1, TABS.size())
		"D", "ArrowRight":
			tab = posmod(tab + 1, TABS.size())
		"W", "ArrowUp":
			sel[tab] = posmod(sel[tab] - 1, n)
		"S", "ArrowDown":
			sel[tab] = posmod(sel[tab] + 1, n)
		"L": # 다른 약점 색: 보통 적은 4스테이지부터 네 색, 보스는 도는 색(TODO 267). 손맛에서는 게임에서 켜고 끄기
			if tab == JT:
				Juice.flip(Juice.LIST[sel[JT]].id)
				m.sset("juice", Juice.off.keys())
				m.snd.ui(1)
				return
			if tab != 0:
				return
			var cyc: String = Core.FOE[FOES[sel[0]]].get("cyc", "WASD")
			tint = cyc[(cyc.find(tint if tint != "" else Core.FOE[FOES[sel[0]]].weak) + 1) % cyc.length()]
			for f in m.g.foes:
				f.weak = tint
				f.sh = m.vt
			m.snd.ui(2)
			return
		"K":
			bg = (bg + 1) % Core.STAGES.size()
			m.g.stage = bg
			m.snd.ui(1)
			return
		"J", "Enter", " ":
			if tab == 0:
				step_t = -INF # 다음 동작으로
			else:
				pick(m)
				at = m.vt
			return
		"M", "F":
			m.vol_step(k)
			return
		_:
			return
	tint = ""
	m.snd.ui(0)
	pick(m)

## 마우스: 위 줄은 종류, 오른쪽 목록은 고르기, 그 밖은 다시 보기
func click(m, x: float, y: float) -> void:
	if y < 24:
		if x < 60:
			key(m, "Escape")
		elif x < 60 + TW * TABS.size():
			tab = clampi(int((x - 60) / TW), 0, TABS.size() - 1)
			tint = ""
			m.snd.ui(0)
			pick(m)
	elif x > 366 and y > 30 and y < 30 + 8 + ROWS * 16:
		var i := top() + int((y - 34) / 16)
		if i < count(tab):
			sel[tab] = i
			tint = ""
			m.snd.ui(0)
			pick(m)
	else:
		key(m, "J")

## 누르면 바뀌는 자리(위 줄의 종류, 오른쪽 목록)인가 — 마우스 모양(TODO 277)
func hot(x: float, y: float) -> bool:
	if y < 24:
		return x < 60 + TW * TABS.size()
	return x > 366 and y > 30 and y < 30 + 8 + ROWS * 16 and top() + int((y - 34) / 16) < count(tab)

func top() -> int:
	return clampi(sel[tab] - (ROWS >> 1), 0, maxi(0, count(tab) - ROWS))

## 매 프레임: 연습판을 한 걸음 돌린다
func step(m, t: float) -> void:
	var g = m.g
	if tab != JT or not ["ui_hp", "ui_heal", "ui_pulse"].has(Juice.LIST[sel[JT]].v):
		g.hp = g.maxhp
	g.groove = 50.0
	for f in g.foes:
		if f.hp > 0 and tab != JT: # 손맛에서는 깎이는 것도 보여 준다
			f.hp = f.max
	if tab == 0:
		foe_step(m, t)
	elif tab == JT:
		juice_step(m, t)
	elif tab == 1:
		if m.cut == null and m.vt >= at:
			var c: Array = CUTS[sel[1]]
			m.cut = {"im": c[0], "t": m.vt, "T": 3.0, "c": m.KC.get(c[1], c[1]), "name": c[2]}
			m.cut.merge(c[4])
			at = m.vt + 3.5
			shown += 1
	elif at >= 0 and m.vt >= at:
		at = -1.0
		shown += 1
		if tab == 2:
			play_ult(g, t, ults()[sel[2]])
		elif tab == 3:
			play_song(g, t, Core.SONG_ORDER[sel[3]])
	for s in g.strikes: # 칼이 지나가는 순간 끝난 것으로 해 두면 휘두른 뒤 동작만 보이고 맞지는 않는다
		if s.done == null and t >= s.T:
			s.done = "hit"
	if tab == JT: # 손맛에서는 곡도 그대로 들린다(곡 비킴, 끊기는 가락을 들을 수 있게)
		if m.snd.lp_t < 20000.0 and m.snd.bend < 0 and m.hero.an != "death" and m.qte.is_empty() and m.fin.is_empty() and Juice.LIST[sel[JT]].v != "enter":
			m.snd.muffle(false)
	elif g.u == null:
		m.snd.muffle(true)
	if g.alive().size():
		g.tick(t)
	m.handle()
	m.banner = null
	if tab != 1:
		m.cut = null

func foe_step(m, t: float) -> void:
	var g = m.g
	var b: float = g.beat
	if step_i >= 0 and step_t > -INF and plan[step_i][1] == "hit" and hit_n < 3 and t >= step_t + hit_n * b:
		m.heavy_key = hit_n == 1
		m.hero.an = "atk1" if hit_n else "atk2"
		m.hero.t = m.vt
		m.hero.el = null
		m.trails.append({"x": m.hero.x, "an": m.hero.an, "t": .2, "T": .2, "el": null})
		g.damage(g.foes[0], 1.0, t, "fin" if hit_n == 2 else "slash", hit_n == 2)
		hit_n += 1
	if step_i >= 0 and t < step_t + plan[step_i][2] * b:
		return
	step_i = (step_i + 1) % plan.size()
	step_t = t
	hit_n = 0
	shown += 1
	var k: String = FOES[sel[0]]
	if step_i == 0 or g.alive().is_empty():
		step_i = 0
		clear(m)
		g.foes.append(foe(m, k, 0, t))
		g.foes[0].arrive = t + 2 * b
	var f: Dictionary = g.foes[0]
	match plan[step_i][1]:
		"atk", "atk2":
			f.erase("alt2")
			f.alt = plan[step_i][1] == "atk2"
			g.strikes.append({"T": g.grid_up(t + b * 1.3, 2), "foe": f, "slot": 0, "cued": true, "done": null, "dmg": 0.0})
		"break":
			f.guard = false
			g.emit("guard", {"t": t, "f": f})
			f.hitT = t
		"end":
			f.hp = 0.0
			if f.d.has("boss"): # 보스는 발도 뒤처럼 천천히 쓰러지며 흩어진다
				m.falls.append({"k": k, "x": m.foeX.get(f.id, 206.0), "y": m.GY, "t": 0.0, "dust": 0.0, "F": m.FIN_FALL_F, "E": m.FIN_FALL_END})
			else:
				m.kill({"f": f})

func jfoes(m) -> void:
	m.g.foes = []
	var v: String = Juice.LIST[sel[JT]].v
	for k in ["king"] if v == "rally" or v == "ui_edge" or v == "iai" or v == "enter" else ["goblin"] if v == "last" else ["skull" if v == "guard" else "goblin", "spear"]:
		var f := foe(m, k, m.g.foes.size(), m.st() - 9)
		f.max = PLAY[v][2]
		f.hp = f.max
		if v == "enter": # 부를 때까지 화면 밖에
			f.born = 1e6
			f.arrive = 1e6 + 1
		m.g.foes.append(f)

## 손맛: 다음 박부터 한 차례씩. 없을 때 → 있을 때 → 없을 때 …
func juice_step(m, t: float) -> void:
	var g = m.g
	if at >= 0 and m.vt < at:
		return
	var J: Dictionary = Juice.LIST[sel[JT]]
	var P := jplan(J.v)
	if t >= j_t + P[1] * g.beat - .004:
		at = -1.0
		side = 1 - side
		P = jplan(J.v)
		shown += 1
		j_t = g.grid_up(t + (.05 if j_t == -INF else -.02), 2)
		j_i = 0
		j_lab = ""
		Juice.demo = [J.id, side == 1]
		g.phrase = null
		g.combo = 8 if J.v == "ui_combo" else 22 if J.v == "ui_snap" else 0
		m.combo_was = 0
		g.hp = g.maxhp * (.35 if J.v == "ui_heal" else .25 if J.v == "ui_pulse" else 1.0)
		m.my_r = g.hp / g.maxhp
		m.my_lag = m.my_r
		m.offers = null
		m.pickT = -1.0
		m.count_to = 0.0
		g.ult = 100.0 if J.v == "ui_pulse" else 88.0
		g.shield = 1 if J.v == "ui_pulse" else 0
		g.posture = 52.0 if J.v == "ui_edge" else 10.0
		m.par_t = -9.0
		if J.v == "iai" or J.v == "enter":
			m.qte = {}
			m.fin = {}
			m.wipe_fx()
			m.snd.hush(1)
		m.hero.an = "run"
		m.hero.t = -9.0
		jfoes(m)
	while j_i < P[0].size() and t >= j_t + P[0][j_i][0] * g.beat - .004:
		juice_do(m, t, P[0][j_i][1])
		j_i += 1
	if J.v == "ui_tally" and j_i > 0:
		m.tally_step()
	if J.v == "ui_deal":
		m.deal_step()
	if J.v == "ui_pop" and m.judge != null:
		j_lab = {"perfect": "PERFECT", "great": "GREAT", "good": "GOOD", "off": "엇나감"}.get(m.judge.g, "")
	if m.pickT >= 0 and m.vt > m.pickT + g.beat * .5: # 고른 뒤에는 다음 스테이지로 넘어간다
		m.offers = null
		m.pickT = -1.0

func jplan(v: String) -> Array:
	return PLAY[v + "0"] if side == 0 and PLAY.has(v + "0") else PLAY[v]

func juice_do(m, t: float, what: String) -> void:
	var g = m.g
	var f: Dictionary = g.foes[0]
	match what:
		"J", "K", "miss", "missK", "good", "great", "perfect", "eA", "eD": # 게임에서 친 것과 똑같이 처리되게 규칙의 사건을 그대로 낸다
			var el = what[1] if what.begins_with("e") else null # 속성 키
			var k: String = el if el != null else "K" if what.ends_with("K") else "J"
			var miss := what.begins_with("miss")
			var gr := what if Core.GM.has(what) else "great"
			j_lab = ("헛친 " if miss else "") + ("강공" if k == "K" else what.to_upper() if Core.GM.has(what) else "얼음" if k == "A" else "번개" if k == "D" else "약공") + (", 방패에 막힘" if f.guard and k == "J" else "")
			g.emit("note", {"t": t, "e": t, "dt": 0.0, "g": gr, "key": k, "el": el, "n": 1, "c": [], "fin": null, "hit": null if miss else f, "song": null})
			if not miss:
				if k == "K" and f.guard:
					j_lab = "강공, 방패가 깨짐"
					f.guard = false
					g.emit("guard", {"t": t, "f": f})
				g.damage(f, (9.0 if k == "K" else 5.0) * Core.GM[gr], t, "slash", false, null)
		"cue0", "cue1": # 적이 치기 전에 울리는 소리(박, 엇박)
			m.snd.cue(t, int(what[3]))
			j_lab = "적의 예고음"
		"pJ", "pK": # 규칙에 그대로 누른다
			if not g.songs.has("petals"):
				g.songs.append("petals")
			g.press(what[1], t + g.bias)
			j_lab = "%d번째 음" % (j_i + 1)
		"cJ":
			g.combo += 1
			juice_do(m, t, "J")
			j_lab = "%d연속" % g.combo
		"snap":
			j_lab = "엇나감"
			g.combo = 0
			m.hero.an = "hit"
			m.hero.t = m.vt
		"heal":
			j_lab = "체력 30 회복"
			g.hp += 30
		"hurt":
			j_lab = "맞음"
			g.hp -= 26
			g.emit("hurt", {"t": t, "s": null})
		"cards":
			j_lab = "강화 고르기"
			m.offers = [{"k": "boon", "id": "leech"}, {"k": "boon", "id": "metro"}]
			m.sel = 1
			m.upAt = m.vt - .3
		"deal":
			j_lab = "강화 화면"
			m.offers = [{"k": "boon", "id": "leech"}, {"k": "boon", "id": "metro"}]
			m.sel = -1
			m.upAt = m.vt
			m.deal()
		"far":
			j_lab = "보스 스테이지가 열림"
			if Juice.on("enter"):
				m.snd.hush(.4)
		"in":
			j_lab = "보스가 나타남"
			f.born = t
			f.arrive = t + g.beat * 2
			if Juice.on("enter"):
				m.enter_t = j_t + 4 * g.beat
			else:
				m.trauma = .5
		"arrive":
			j_lab = "멈춰 섬"
		"pick":
			j_lab = "고름"
			m.snd.ui(3)
			if Juice.on("pick"):
				m.pickT = m.vt
			else: # 예전에는 고르는 순간 바로 넘어갔다
				m.offers = null
		"tally":
			j_lab = "결과 화면"
			m.tally_at = m.endAt
			m.tally_b0 = t + g.beat
			m.tally_n = 0
		"gate":
			j_lab = "강화를 고름"
			if Juice.on("gate"):
				m.open_ms = m.now_ms
				m.open_rest = 0
				m.snd.draw_blade()
		"par": # 적의 공격을 쳐냄
			g.strikes = g.strikes.filter(func(s): return t - s.T < g.beat)
			g.strikes.append({"T": t, "foe": f, "slot": 0, "cued": true, "done": "parry", "dmg": 0.0})
			g.emit("parry", {"t": t, "e": t, "s": null, "p": true, "dt": 0.0})
			g.damage(f, 4.0, t, "parry")
			if f.d.has("boss"): # 완벽한 쳐내기가 채우는 만큼
				g.posture = minf(99, g.posture + 17)
			j_lab = "%d번째 쳐내기" % (j_i + 1)
		"iai": # 게임에서 보스를 벤 것과 같은 상태로 두고, 키도 게임과 같은 자리로 넣는다
			j_lab = "보스를 벰"
			f.hp = 0.0
			m.qte = {"k": f.k, "x": m.foeX.get(f.id, 206.0), "y": m.GY, "go": false}
			m.qte_begin(t)
			m.qte.b0 = int(roundf(j_t / g.beat)) + 2
		"q":
			m.qte_press(m.qte.keys[m.qte.i], t)
			j_lab = "%d번째 키" % (j_i)
		"click":
			j_lab = "칼을 넣음"
		"cut":
			j_lab = "베는 순간"
		"dead":
			j_lab = "쓰러짐"
			m.hero.an = "death"
			m.hero.t = m.vt
			if Juice.on("tape"):
				m.snd.tape()
			else:
				m.snd.muffle(true)
		"open":
			j_lab = "시작을 누름"
			if Juice.on("start"):
				m.open_ms = m.now_ms
				m.open_rest = -1
				m.snd.draw_blade()
		"full":
			j_lab = "필살기가 참"
			g.ult = 100.0
			if Juice.on("ready"):
				m.ult_ms = m.now_ms
				m.snd.ready()
		"stop":
			j_lab = "쉼표를 풂"
			if Juice.on("count"):
				m.count_in()
		"die":
			j_lab = "쓰러뜨림"
			f.hp = 1.0
			juice_do(m, t, "fin")
			j_lab = "쓰러뜨림"
		"up": # 바람 악구처럼 띄운다
			j_lab = "띄우기"
			f.lv = -230.0
		"fin":
			j_lab = "마지막 한 방"
			m.heavy_key = false
			m.hero.an = "atk1"
			m.hero.t = m.vt
			m.hero.el = null
			m.trails.append({"x": m.hero.x, "an": "atk1", "t": .32, "T": .32, "el": null})
			m.blow_k = 1.0
			g.damage(f, 38.0, t, "fin", true, null)
		"song":
			j_lab = "악구 마무리"
			play_song(g, t, "petals")

## 필살기: 그 필살기가 나오게 누른 것으로 치고, 다음 박부터 마무리 연출
func play_ult(g, t: float, kind: String) -> void:
	var ks := ""
	match kind:
		"void": ks = ""
		"issen": ks = "K"
		"cross": ks = "JKJ"
		"season": ks = "WASDJKW"
		"crush": ks = "KKKJKK"
		"band": ks = "JKJKJKJK"
		"flurry": ks = "WJKAJKWJKAJKWJKAJKWJ"
		_: ks = kind + kind + "J" + kind + kind + "K" + kind
	var e: float = g.grid_up(t + g.beat * .4, 2)
	var keys: Array = []
	for i in range(ks.length()):
		keys.append({"k": ks[i], "t": e - (ks.length() - i) * g.e8})
	g.u = {"t0": e - g.beat * 2, "end": e, "keys": keys, "kind": null}

## 악구: 모두 PERFECT로 친 것으로 치고 마무리
func play_song(g, t: float, id: String) -> void:
	var S: Dictionary = Core.SONGS[id]
	var e: float = g.grid_up(t + .05, 2)
	var k0: String = S.keys[0]
	var P := {"t0": e, "c": [id], "n": S.keys.length(), "g": [], "el": null}
	if Core.ELEM.has(k0):
		P.el = k0
	for i in range(S.keys.length()):
		P.g.append("perfect")
	g.finish(id, P, t, e)

func item(m, i: int) -> String:
	match tab:
		0: return m.FOE_NAME[FOES[i]]
		1: return CUT_NAME[i]
		2: return Core.ULT[ults()[i]].name
		4: return READ[i][0]
		JT: return Juice.LIST[i].n
	return Core.SONGS[Core.SONG_ORDER[i]].name

func draw(m, _t: float) -> void:
	if tab == 1:
		m.cutin()
	# 위: 종류
	m.box(0, 0, m.W, 24, "rgba(6,4,14,.78)")
	m.text("도감", 12, 17, "#f4ecd8", 1.25)
	for i in range(TABS.size()):
		var x := 86.0 + i * TW
		m.text(TABS[i], x, 16, "#ffe27a" if i == tab else "#b8b0c8", 1.0, "center")
		if i == tab:
			m.box(x - 20, 21, 40, 1.5, "#ffe27a")
	m.text("배경  " + Core.STAGES[bg].name, 470, 16, "#b8b0c8", .85, "right")
	if tab == 4: # 가운데: 읽는 법
		m.box(24, 32, 330, 102, "rgba(6,4,14,.8)") # 아래 끝은 쿠노이치의 머리(138) 위까지(sprites_auto/읽는법자리)
		m.box(24, 32, 2, 102, "#ffe27a")
		m.text(READ[sel[4]][0], 38, 54, "#ffe27a", 1.35)
		var ls: Array = m.wrapw(READ[sel[4]][2], 29)
		for i in range(ls.size()):
			m.text(ls[i], 38, 76 + i * 16, "#f4ecd8", .95)
	elif tab == JT: # 가운데 위: 지금 보는 것이 없을 때인지 있을 때인지, 그리고 배운 것
		var J: Dictionary = Juice.LIST[sel[JT]]
		var live: bool = not Juice.off.has(J.id)
		m.foe_bars(m.st())
		m.dmg_nums()
		match J.v:
			"ui_pop", "ui_last": m.lane(m.st(), -146.0, true)
			"ui_ready": m.ult_bar(18, 82)
			"ui_hp": m.my_bar(18, 82)
			"ui_combo", "ui_snap": m.combo_num(18, 100)
			"ui_heal": m.my_bar(18, 82)
			"iai":
				if m.qte.get("go", false):
					m.qte_ring(m.st(), 183, 96)
					m.qte_keys(183, 96)
			"ui_pulse":
				m.my_bar(18, 82)
				m.ult_bar(18, 98)
			"rally", "ui_edge":
				if m.g.foes.size():
					m.boss_bar(m.g.foes[0], m.st(), -146.0, 78.0)
			"ui_card", "ui_deal":
				m.box(8, 72, 350, 146, "rgba(6,4,14,.72)")
				if m.offers != null:
					m.cards(70.0, 2)
			"ui_tally":
				m.box(8, 72, 350, 146, "rgba(6,4,14,.8)")
				if j_i > 0:
					m.rank_medal("A", 74, 124, true)
					m.tally_rows([["PERFECT", 182], ["GREAT", 64], ["GOOD", 21], ["엇나감", 9], ["쳐내기", 17], ["최고 연속", 58]], 150, 262, 96)
					m.text("점수 " + m.num(m.tally_val(1.5, .5, 48210)), 183, 204, "#ffe27a", 1.3, "center")
		m.box(8, 30, 350, 40, "rgba(6,4,14,.8)")
		m.box(8, 30, 2, 40, "#ffe27a" if side else "#8b83a0")
		m.text("있을 때" if side else "없을 때", 18, 47, "#ffe27a" if side else "#b8b0c8", 1.25)
		m.text(j_lab, 84, 46, "#f4ecd8", .95)
		m.text("게임에서  " + ("켬" if live else "끔"), 350, 46, "#9dffb0" if live else "#ff9aa6", .9, "right")
		m.text("배운 것   " + J.p, 18, 63, "#d9d2e6", .9)
	# 오른쪽: 고르기
	var n := count(tab)
	var a := top()
	var rows := mini(ROWS, n)
	m.box(368, 30, 106, rows * 16 + 8, "rgba(6,4,14,.72)")
	for r in range(rows):
		var i := a + r
		var y := 34.0 + r * 16
		if i == sel[tab]:
			m.box(370, y, 102, 15, "rgba(255,226,122,.2)")
			m.box(370, y, 2, 15, "#ffe27a")
		m.text(item(m, i), 377, y + 11.5, "#fff3cf" if i == sel[tab] else "#b8b0c8", .85)
		if tab == JT: # 새로 넣은 것, 켜고 끈 것
			if Juice.LIST[i].r == Juice.LAST:
				m.text("새", 458, y + 11, "#ffe27a", .75, "right")
			m.box(461, y + 5, 5, 5, "#9dffb0" if not Juice.off.has(Juice.LIST[i].id) else "#5a4f6e")
	if n > rows:
		m.box(471, 34 + (rows * 16.0) * a / n, 2, rows * 16.0 * rows / n, "#8b83a0")
	# 아래: 설명
	m.box(0, 220, m.W, 50, "rgba(6,4,14,.82)")
	var nm := item(m, sel[tab])
	if not m.ink_name(nm, 14, 249, "#f4ecd8", "left"):
		m.text(nm, 14, 242, "#f4ecd8", 1.25 if nm.length() < 9 else 1.15)
	var x0 := 164.0
	match tab:
		0:
			var k: String = FOES[sel[0]]
			m.text(TRAIT[k], x0, 234, "#d9d2e6", .9)
			var on: Array = []
			for i in range(Core.STAGES.size()):
				if Core.STAGES[i].waves.any(func(q): return q.has(k)):
					on.append(str(i + 1))
			m.text("약점", x0, 249, "#b8b0c8", .85)
			var cyc: String = Core.FOE[k].get("cyc", tint if tint != "" else Core.FOE[k].weak)
			for i in range(cyc.length()):
				m.keycap(cyc[i], x0 + 32 + i * 14, 245, .85)
			if tint != "" and not Core.FOE[k].has("cyc"):
				m.text("4스테이지부터는 네 색 가운데 하나로도 나와요", 12, 54, "#d9d2e6", .85)
			m.text("나오는 곳 %s스테이지" % "·".join(on), x0 + 98, 249, "#b8b0c8", .85)
			if step_i >= 0:
				m.text(plan[step_i][0], 12, 40, "#ffe27a", .95)
		1:
			m.text(CUTS[sel[1]][3], x0, 234, "#d9d2e6", .9)
			m.text("게임에서는 한순간에 지나가요. 여기서는 천천히 보여요", x0, 249, "#b8b0c8", .85)
		2:
			var id: String = ults()[sel[2]]
			var U: Dictionary = Core.ULT[id]
			m.text("L을 누른 뒤 " + U.how, x0, 234, "#d9d2e6", .9)
			var el: String = "모든 속성" if id == "season" else ELN[id] + " 속성" if ELN.has(id) else "속성 없음"
			m.text("모든 적을 %d번 · %s%s" % [U.hits.size(), el, " · 체력 회복" if id == "void" else ""], x0, 249, "#b8b0c8", .85)
		3:
			var S: Dictionary = Core.SONGS[Core.SONG_ORDER[sel[3]]]
			m.text(S.desc, x0, 234, "#d9d2e6", .9)
			for i in range(1, S.keys.length()):
				if int(S.slots[i]) - int(S.slots[i - 1]) == 1:
					m.box(x0 + 7 + S.slots[i - 1] * 15, 244.25, 15, 1.5, "rgba(255,226,122,.65)")
			for i in range(S.keys.length()): # 여덟 칸(한 마디) 안에서 치는 자리
				m.keycap(S.keys[i], x0 + 7 + S.slots[i] * 15, 245, .75 if int(S.slots[i]) % 2 == 1 else .86)
			m.text("%d단" % S.tier, x0 + 124, 249, "#b8b0c8", .85)
		4:
			m.text("어디에: " + READ[sel[4]][1], x0, 234, "#d9d2e6", .9)
		JT:
			var J: Dictionary = Juice.LIST[sel[JT]]
			m.text(J.s, x0, 234, "#d9d2e6", .9)
			m.text(J.w, x0, 249, "#b8b0c8", .85)
			m.text("%d차" % J.r if J.r else "처음", 470, 249, "#ffe27a" if J.r == Juice.LAST else "#8b83a0", .85, "right")
	m.keyline("[A] [D] 종류    [W] [S] 고르기    %s[K] 배경    [ESC] 처음 화면" % ("[J] 다음 동작    [L] 약점 색    " if tab == 0 else "" if tab == 4 else "[J] 다시 보기    [L] 켜고 끄기    " if tab == JT else "[J] 다시 보기    "), 240, 265, "#8b83a0", .8, "center")
