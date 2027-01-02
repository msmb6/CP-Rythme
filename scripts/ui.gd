## 달 베는 가락 — 화면 바탕. main.gd가 이것을 이어받는다.
## 상태 변수, 저장 읽기·쓰기, 그리기 도구(글자·상자·스프라이트·입자), 글자와 악보·판정 줄·HUD·컷인·강화·결과 화면.
extends Node2D


const W := 480.0
const H := 270.0
const GY := 206.0
const HX := 96.0
const LX := 112.0
const LY := 232.0
const DY := 257.0
const PB := 54.0
const S := 2.0
const VX := 34.0
const VY := 61.0
const KI := "SADJKW"
const KC := {"W": "#7dea8c", "A": "#74d8ff", "S": "#ff8a3d", "D": "#ffe04d", "J": "#f1e9f5", "K": "#ff4f7b", "L": "#ffe27a", "*": "#e9b3ff"}
const MAN := {
	"hero": {"w": 153, "h": 102, "ax": 44, "ay": 100, "top": 55, "an": {"idle": [0, 8], "run": [1, 8], "atk1": [2, 6], "atk2": [3, 6], "jump": [4, 2], "hit": [5, 4], "death": [6, 6], "iai_ready": [7, 3], "iai": [8, 2], "sheathe": [9, 4], "turn": [10, 2], "dash": [11, 6]}, "sw": 306, "sh": 204},
	"goblin": {"w": 107, "h": 75, "ax": 47, "ay": 73, "top": 56, "an": {"idle": [0, 4], "run": [1, 8], "atk": [2, 8], "hit": [3, 4], "death": [4, 4]}, "sw": 214, "sh": 150},
	"eye": {"w": 104, "h": 61, "ax": 33, "ay": 59, "top": 47, "an": {"idle": [0, 8], "run": [1, 8], "atk": [2, 8], "hit": [3, 4], "death": [4, 4]}, "sw": 208, "sh": 122},
	"skull": {"w": 121, "h": 73, "ax": 59, "ay": 71, "top": 56, "an": {"idle": [0, 4], "run": [1, 4], "atk": [2, 8], "hit": [3, 4], "death": [4, 4], "guard": [5, 4], "atkb": [6, 8]}, "sw": 242, "sh": 146},
	"shroom": {"w": 105, "h": 68, "ax": 34, "ay": 66, "top": 56, "an": {"idle": [0, 4], "run": [1, 8], "atk": [2, 8], "hit": [3, 4], "death": [4, 4]}, "sw": 210, "sh": 136},
	"spear": {"w": 122, "h": 79, "ax": 52, "ay": 77, "top": 55, "an": {"idle": [0, 8], "run": [1, 8], "atk": [2, 5], "hit": [3, 3], "death": [4, 8]}, "sw": 244, "sh": 158},
	"ronin": {"w": 136, "h": 88, "ax": 66, "ay": 86, "top": 58, "an": {"idle": [0, 10], "run": [1, 8], "atk": [2, 7], "atk2": [3, 7], "hit": [4, 3], "death": [5, 7]}, "sw": 272, "sh": 176},
	"king": {"w": 169, "h": 99, "ax": 84, "ay": 97, "top": 74, "an": {"idle": [0, 8], "run": [1, 8], "atk": [2, 4], "atk2": [3, 4], "hit": [4, 4], "death": [5, 6]}, "sw": 338, "sh": 198},
	"sorcerer": {"w": 180, "h": 113, "ax": 56, "ay": 111, "top": 72, "an": {"idle": [0, 8], "run": [1, 8], "atk": [2, 8], "atk2": [3, 8], "hit": [4, 3], "death": [5, 7]}, "sw": 360, "sh": 226},
}
# 궤적 투명도: TRAIL_BACK 몸 뒤(바깥쪽 진하기), TRAIL_OVER 몸 위(낮을수록 몸이 잘 보임)
const TRAIL_BACK := .8
const TRAIL_OVER := .45
const TB := [["W", 44, 168], ["A", 18, 196], ["D", 70, 196], ["S", 44, 224], ["J", 376, 206], ["K", 414, 190], ["L", 452, 174], [" ", 420, 232]]

var I := {}
var snd: Sound
var X: Gfx      # 화면
var w: Gfx      # 세계
var wvp: SubViewport
var wnode: Node2D
var TINT: ShaderMaterial
var FLASH: ShaderMaterial # TINT와 같되 몸만
var DYE: ShaderMaterial
var SAT: ShaderMaterial
var DISSOLVE: ShaderMaterial
var falls: Array = [] # 보스 쓰러짐(먼지처럼 흩어짐)
const FALL_F := .13 # 쓰러짐 한 장 시간(초)
const FALL_END := .45 # 마지막 장 뒤 다 사라질 때까지(초)
# 보스 마무리 발도 QTE (사용자 요청 12/24 19:59 · 거합 v2 그림, 시간표는 스프라이트 대화 README)
const QTE_KEYS := "WASDJ" # 나오는 키
const QTE_N := 4 # 누를 개수(한 박에 하나)
const QTE_LEAD := 2 # 시작 뒤 몇 박 뒤부터
const FIN_NAME := "월하일섬" # 성공했을 때 이름 카드
const FIN_FALL_F := .32 # 발도로 벤 뒤 쓰러짐 한 장(초) — 사용자 12/24 20:24 "베고 나서 좀 더 뒤, 천천히"
const FIN_FALL_END := .60
var qte: Dictionary = {} # 보스를 벤 뒤 키 입력 중
var fin: Dictionary = {} # 발도 성공 연출 중
var IMPACT: ShaderMaterial
var SHARP: ShaderMaterial
var font: Font
var cfg := ConfigFile.new()
var nosave := false
var text_log = null # 시험용: 배열이면 그린 글자 상자를 모은다

var mode := "load"
var prog := 0.0
var g = null
var vt := 0.0
var freeze := 0.0
var trauma := 0.0
# 타격감(TODO 257): 파티클·번쩍임은 더하지 않고, 이미 있는 그림·화면·소리가 맞은 세기에 따라 다르게 움직이게만 한다
var kick := 0.0 # 화면이 베는 쪽(오른쪽)으로 밀렸다 돌아오는 크기
var kzoom := 0.0 # 묵직한 한 방에 화면이 살짝 다가갔다 돌아오는 크기
var heavy_key := false # 방금 친 음이 강공(K)인지
var scroll := 0.0
var speed := 1.0
var parts: Array = []
var slices: Array = []
var slashes: Array = []
var ghosts: Array = []
var nums: Array = []
var dulls: Array = []
var mashT := -9.0
var parT := -9.0
var ultN = null
var split := -9.0
var tone := .6
var impact := 0.0
var ink = null
var lvl := 0
var cut = null
var banner = null
var dim := 0.0
var flash := 0.0
var judge = null
var offers = null
var sel := 0
var upAt := 0.0
var dealAt := 0.0 # 강화 카드의 첫 장이 놓이는 때(손맛 deal)
var deal_n := 0 # 놓인 장 수
var hero := {}
var rowA := {}
var foeX := {}
var easy := false
var depth := 0
var deepMax := 0
var touch := false
var flawN := 0
var seen := {}
var endAt := 0.0
var hurtT := -9.0
var calib = null
var paused := false
var shakeOn := true
var mvol := 1.0 # 곡 음량 (M)
var svol := 1.0 # 효과음 음량 (F)
const VOLS := [1.0, .75, .5, .25, 0.0]
var fmsg = null
var hits: Array = []
var pops: Array = []       # 방금 친 글쇠(손맛 pop) [{k, g, t, x}]
var my_lag := 1.0          # 내 체력 막대에 남은 자국(손맛 mybar)
var my_r := 1.0            # 바로 앞 프레임의 내 체력 비율
var hurt_ms := -1e9        # 맞은 진짜 시각
var combo_ms := -1e9       # 연속 고비를 넘은 진짜 시각(손맛 combo)
var combo_was := 0
var snap_n := 0            # 방금 끊긴 연속(손맛 snap)
var snap_ms := -1e9
var heal_from := 1.0       # 되찾기 전의 체력 비율(손맛 heal)
var heal_ms := -1e9
var pickT := -1.0          # 강화 카드를 고른 때(손맛 pick)
var moon := 0              # 수련용 재화 '달빛'(저장값 moon)
var train := {}            # 영구 강화 단계(저장값 train)
var trainSel := 0
var moonEarn := 0          # 이번 판에 얻은 달빛
var trainMsg := ""
var trainMsgT := -9.0
var ult_ms := -1e9         # 필살기가 막 찬 진짜 시각(손맛 ready)
var ult_was := 0.0
var last_n := 0            # 시험용: 마지막 음의 테를 그린 횟수
var edge_n := 0            # 시험용: 자세 막대를 하얗게 그린 횟수(손맛 edge)
var open_ms := -1e9        # 화면을 벤 진짜 시각(손맛 start·gate)
var open_rest := -1        # 벤 것이 쉼터 그림이면 그 번호, 처음 화면이면 -1
var par_ms := -1e9         # 쳐낸 진짜 시각(보스 자세 막대가 튄다. 손맛 rally)
var count_to := 0.0        # 쉼표에서 돌아올 때: 이 진짜 시각에 이어 간다(0이면 세지 않는 중. 손맛 count)
var count_ms := 0.0        # 첫 박을 센 시각
var count_n := 0           # 지금까지 센 박
var learned: Array = []
var cal := 0.0
var picks := 1
var guide := true
var tipT := -9.0 # 처음 화면 G·E·N 설명을 띄운 때(TODO 251·265)
var tipS := ""
var tipC := "#d9d2e6"
var newRec := false # 이번 판이 최고 기록을 넘었는지(TODO 262)
var keyAll := false # 약점 글쇠를 모든 스테이지에서 적 머리 위에(색만으로 가리기 어려운 사람을 위해, 처음 화면 X. TODO 246)
var newDeep := 0
var booting := false
var opBuf := false
var film := 0
var now_ms := 0.0
var bot := false

# ---------- 저장
## 저장 값 읽기. 파일이 깨졌거나 값의 형이 기본값과 다르면 기본값을 쓴다
func sget(k: String, d):
	if not cfg.has_section_key("cp", k):
		return d
	var v = cfg.get_value("cp", k, d)
	if d == null:
		return v
	var nums_t := [TYPE_INT, TYPE_FLOAT]
	if typeof(v) != typeof(d):
		if typeof(d) in nums_t and typeof(v) in nums_t:
			return type_convert(v, typeof(d))
		return d
	return v

func sset(k: String, v) -> void:
	cfg.set_value("cp", k, v)
	if not nosave:
		cfg.save("user://save.cfg")


## 완주하지 못한 판 가운데 가장 멀리 간 [스테이지, 점수]. 저장 파일이 이상하면 없는 것으로
func far_best() -> Array:
	var a: Array = sget("far", [0, 0])
	return a if a.size() == 2 and typeof(a[0]) == TYPE_INT and typeof(a[1]) == TYPE_INT else [0, 0]

static func cl(x: float, a := 0.0, b := 1.0) -> float:
	return maxf(a, minf(b, x))

static func ez(x: float) -> float:
	return 1 - pow(1 - cl(x), 3)

static func rnd(a: float, b: float) -> float:
	return a + randf() * (b - a)

const F12 := preload("res://scripts/foe12.gd") # 적 12원칙 동작(sprites_auto/적_12원칙)

static func jr(x: float) -> float:
	return floor(x + .5)

func st() -> float:
	return snd.time() if snd.cur != null else 0.0

func bpm() -> float:
	return Sound.BPM[snd.cur.name]

func bt() -> float:
	return 60.0 / bpm()

static func num(n: int) -> String:
	var s := str(absi(n))
	var o := ""
	while s.length() > 3:
		o = "," + s.substr(s.length() - 3) + o
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + o

# ---------- 그리기 도구
func text(s, x: float, y: float, c = "#fff", sz := 1.0, al := "left", o = "#0b0a14") -> void:
	var size := int(jr(12 * sz * S))
	var oc: Color = Gfx.C(o) if o != null else Color(0, 0, 0, 0)
	var ow := 2.4 * S * maxf(.8, sz * .8) if o != null else 0.0
	X.text_px(str(s), jr(x * S), jr(y * S), size, Gfx.C(c), 1 if al == "center" else 2 if al == "right" else 0, oc, ow)
	if text_log != null and X.alpha > .3:
		# 시험용(bot textbox): 이번 프레임에 그린 글자 상자(외곽선 포함, 960x540 좌표)
		var wd: float = font.get_string_size(str(s), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var x0: float = x * S - (wd / 2 if al == "center" else wd if al == "right" else 0.0)
		text_log.append([str(s), Rect2(x0 - ow / 2, y * S - size * .8 - ow / 2, wd + ow, size * .95 + ow), sz])

func box(x: float, y: float, ww: float, h: float, c) -> void:
	var k: Color = Gfx.C(c)
	k.a *= X.alpha
	X.rect_px(jr(x * S), jr(y * S), jr(ww * S), jr(h * S), k)

func frame(x: float, y: float, ww: float, h: float, c, t := 1.0) -> void:
	box(x, y, ww, t, c)
	box(x, y + h - t, ww, t, c)
	box(x, y, t, h, c)
	box(x + ww - t, y, t, h, c)

## 원본 spr(). o: {img(텍스처), mat, col, a, sy}
const H12 := preload("res://scripts/hero12.gd") # 쿠노이치 12원칙 동작(sprites_auto/쿠노이치_12원칙)

func spr(ctx: Gfx, c: String, an: String, f: float, x: float, y: float, flip: bool, o := {}) -> void:
	if c == "hero" and not o.has("row0") and not H12.cur.is_empty():
		H12.spr(ctx, H12.cur, x, y, flip, o)
		return
	var m: Dictionary = MAN[c]
	var a: Array = m.an.get(an, m.an.idle)
	var n: int = a[1]
	if F12.has(c, an) and not o.has("row0"):
		F12.spr(ctx, c, F12.frame(c, an, f, n, bt() if snd.cur != null else .5), m, x, y, flip, o)
		return
	var fi := clampi(int(floor(f)), 0, n - 1)
	ctx.use(o.get("mat"))
	ctx.save()
	ctx.translate(jr(x), jr(y))
	if flip:
		ctx.scale(-1, 1)
	if o.has("a"):
		ctx.alpha = o.a
	var sw: float = m.get("sw", m.w)
	var sh: float = m.get("sh", m.h)
	if o.has("sy") and o.sy: # 박마다 눌림: 윗몸은 점 그대로 내려앉고 치마와 다리에서만 줄을 뺀다(sprites_auto/고침)
		var q: float = sh / m.h
		var nn := roundf((1.0 - o.sy) * m.top * q)
		if nn > 0:
			var c1 := roundf((m.ay - m.top * .45) * q)
			var c2 := roundf((m.ay - 3) * q)
			var im: Texture2D = o.get("img", I[c])
			var u0 := fi * sw
			var v0: float = (a[0] - o.get("row0", 0)) * sh
			var cc: Color = o.get("col", Color.WHITE)
			ctx.image(im, u0, v0, sw, c1, -m.ax, -m.ay + nn / q, m.w, c1 / q, cc)
			ctx.image(im, u0, v0 + c1, sw, c2 - c1, -m.ax, -m.ay + (c1 + nn) / q, m.w, (c2 - c1 - nn) / q, cc)
			ctx.image(im, u0, v0 + c2, sw, sh - c2, -m.ax, -m.ay + c2 / q, m.w, (sh - c2) / q, cc)
			ctx.restore()
			return
	ctx.image(o.get("img", I[c]), fi * sw, (a[0] - o.get("row0", 0)) * sh, sw, sh, -m.ax, -m.ay, m.w, m.h, o.get("col", Color.WHITE))
	ctx.restore()

func tinted(c: String, col, a = null, sy = null) -> Dictionary:
	var o := {"img": I[c], "mat": TINT, "col": Gfx.C(col)}
	if a != null:
		o.a = a
	if sy != null:
		o.sy = sy
	return o

## 적이 번쩍일 때(맞은 순간의 흰빛, 약점이 바뀔 때, 얼 때): 몸만 칠한다. 궤적까지 칠하면 커다란 한 색 덩어리가 된다(sprites_auto/번쩍몸만)
func flashed(c: String, col, a: float, sy = null) -> Dictionary:
	var o := tinted(c, col, a, sy)
	o.mat = FLASH
	return o

func dyed(c: String, e: String, sy = null) -> Dictionary:
	var o := {"img": I[c], "mat": DYE, "col": Gfx.C(KC[e])}
	if sy != null:
		o.sy = sy
	return o

## 칼자국(순백 부분)만 속성 색으로. 미리 칠해 둔 시트를 고른다
func hero_img(e) -> Texture2D:
	if e == null or not KC.has(e) or not I.has("hero_t_" + e):
		return I.hero_t
	return I["hero_t_" + e]

var puffed := 0 # 시험용: 지금까지 튄 조각 수
func puff(x: float, y: float, n: int, c, v := 60.0, gr := 120.0, life := .5, sz := 2.0) -> void:
	puffed += n
	for i in range(n):
		if parts.size() >= 500:
			break
		var a := randf() * 6.28
		var s := v * (.3 + randf())
		parts.append({"x": x, "y": y, "vx": cos(a) * s, "vy": sin(a) * s - 20, "g": gr, "t": life * (.5 + randf()), "T": life, "c": c[i % c.size()] if c is Array else c, "s": sz * (.6 + randf() * .8)})

const CLOTH := {
	"goblin": ["#a89448", "#3a4a6a"],
	"eye": ["#e8e4f6", "#5a4e86"],
	"skull": ["#9e3540", "#3a354a"],
	"shroom": ["#f4dae6", "#cc5d80"],
	"spear": ["#daa860", "#eee6d6"],
	"ronin": ["#cbd6ea", "#303e60"],
	"king": ["#f2c84b", "#ebe6f4"],
	"sorcerer": ["#9c6ad8", "#f0eaf8"],
}

## 맞을 때 적의 옷 색깔로 튀어 흩날리는 옷자락 조각(12/30)
func cloth_puff(x: float, y: float, k: String, n: int) -> void:
	var cols: Array = CLOTH.get(k, ["#e8e4f6", "#8a8498"])
	for i in range(n):
		if parts.size() >= 500:
			break
		var vx := 28.0 + randf() * 58.0
		var vy := -52.0 - randf() * 38.0
		var life := .55 + randf() * .35
		parts.append({"x": x + (randf() - .5) * 12.0, "y": y + (randf() - .5) * 16.0, "vx": vx, "vy": vy, "g": 82.0, "t": life, "T": life, "c": cols[i % cols.size()], "s": 2.0, "cloth": true, "ph": randf() * TAU, "cw": 2.5 if i % 2 == 0 else 2.0, "ch": 1.0 if i % 2 == 0 else 1.5})

func cres(x: float, y: float, r: float, a0: float, a1: float, th: float, c, life := .18) -> void:
	slashes.append({"x": x, "y": y, "r": r, "a0": a0, "a1": a1, "th": th, "c": c, "t": 0.0, "T": life})

# ---------- 이름 붓글씨(sprites_auto/이름붓글씨). names.png 위 절반은 글자, 아래 절반은 테두리. 점 하나가 .75단위
const NMH := 556
const NM := {
	"일섬": [300, 268, 47, 38],
	"초승달": [347, 268, 73, 38],
	"서리꽃": [420, 268, 73, 38],
	"불씨": [0, 310, 51, 38],
	"뇌격": [51, 310, 42, 38],
	"삼연섬": [93, 310, 74, 38],
	"돌개바람": [167, 310, 99, 38],
	"질풍": [266, 310, 51, 38],
	"고드름": [317, 310, 77, 38],
	"맑은 샘": [394, 310, 84, 38],
	"얼음벽": [0, 348, 70, 38],
	"불꽃놀이": [70, 348, 91, 38],
	"업화": [161, 348, 50, 38],
	"연쇄뇌격": [211, 348, 86, 38],
	"발도": [297, 348, 53, 38],
	"쌍월": [350, 348, 53, 38],
	"빙주": [403, 348, 44, 38],
	"불새": [447, 348, 53, 38],
	"낙뢰": [0, 386, 49, 38],
	"뇌우": [49, 386, 49, 38],
	"난무": [98, 386, 51, 38],
	"천풍": [149, 386, 52, 38],
	"설경": [201, 386, 48, 38],
	"화룡": [249, 386, 55, 38],
	"뇌룡": [304, 386, 49, 38],
	"진혼곡": [353, 386, 68, 38],
	"필살": [421, 386, 49, 38],
	"기회!": [0, 424, 57, 38],
	"단죄": [57, 424, 50, 38],
	"월하일섬": [107, 424, 92, 38],
	"비결을 고르세요": [199, 424, 173, 38],
	"무념": [0, 0, 60, 46],
	"달 가르기": [60, 0, 129, 46],
	"십자월": [189, 0, 89, 46],
	"사계": [278, 0, 70, 46],
	"태풍의 눈": [348, 0, 138, 46],
	"만년설": [0, 46, 98, 46],
	"홍염": [98, 46, 59, 46],
	"뇌신": [157, 46, 57, 46],
	"산 무너뜨리기": [214, 46, 179, 46],
	"달맞이 합주": [0, 92, 145, 46],
	"천화난무": [145, 92, 123, 46],
	"달빛 대숲": [0, 184, 118, 42],
	"안개 고개": [118, 184, 128, 42],
	"망국의 여왕": [246, 184, 143, 42],
	"불타는 성하": [0, 226, 148, 42],
	"구름 위 신사": [148, 226, 143, 42],
	"달을 삼킨 자": [291, 226, 157, 42],
	"잠깐 쉼표": [268, 92, 127, 46],
	"박자 맞추기": [0, 138, 150, 46],
	"달이 돌아왔다": [150, 138, 185, 46],
	"가락이 끊겼다": [335, 138, 174, 46],
	"흥이 오른다": [145, 462, 94, 30],
	"가락을 탄다": [239, 462, 94, 30],
	"신명이 난다": [333, 462, 95, 30],
	"무아지경": [428, 462, 72, 30],
	"완벽한 쳐내기!": [0, 496, 118, 30],
	"쳐내기!": [118, 496, 63, 30],
	"반향벽!": [181, 496, 63, 30],
	"격노! 쉬지 않고 몰아친다": [244, 496, 184, 30],
	"방패 파괴": [0, 526, 86, 30],
	"자세 붕괴! 몰아쳐라": [86, 526, 166, 30],
	"베었다": [252, 526, 60, 30],
	"헛손질": [312, 526, 57, 30],
	"마음대로 쳐라": [0, 462, 145, 34],
	"망국의 여왕*": [0, 268, 143, 42],
	"달을 삼킨 자*": [143, 268, 157, 42],
}

## 표에 있는 이름이면 그림으로 그리고 true. y 는 글자 칸의 아래, z 는 배율, was 는 글꼴로 쓰던 크기(글자 겹침 시험용)
func ink_name(s: String, x: float, y: float, c, al := "center", o = "#0b0a14", z := 1.0, was := 2.0) -> bool:
	if not NM.has(s) or I.get("names") == null:
		return false
	var r: Array = NM[s]
	var ww: float = r[2] * .75 * z
	var hh: float = r[3] * .75 * z
	var x0 := jr((x - (ww / 2 if al == "center" else 0.0)) * S)
	var y0 := jr((y - hh) * S)
	X.image(I["names"], r[0], r[1] + NMH, r[2], r[3], x0, y0, ww * S, hh * S, Gfx.C(o))
	X.image(I["names"], r[0], r[1], r[2], r[3], x0, y0, ww * S, hh * S, Gfx.C(c))
	if text_log != null and X.alpha > .3:
		text_log.append([s, Rect2(x0 + 2 * S, y0 + 2 * S, (ww - 4) * S, (hh - 4) * S), was])
	return true

# ---------- 화면: 글자와 악보
func keycap(k: String, x: float, y: float, s := 1.0, a := 1.0, fil := 1) -> void:
	var ga := X.alpha # 밖에서 정한 투명도 위에 얹고, 다 그리면 되돌린다. 1로 돌려놓던 때는 강화 카드가 나타나기 전과 물러난 뒤에 글쇠와 설명만 남아 보였다(그림 55번)
	X.alpha = ga * a
	var r := 6.5 * s
	box(x - r, y - r, r * 2, r * 2, "#0b0a14")
	if fil:
		box(x - r + 1, y - r + 1, r * 2 - 2, r * 2 - 2, KC[k])
		box(x - r + 1, y - r + 1, r * 2 - 2, .75, Gfx.C(KC[k]).lightened(.5)) # 건반 모서리: 위는 밝게 아래는 어둡게
		box(x - r + 1, y + r - 2.5, r * 2 - 2, 1.5, Gfx.C(KC[k]).darkened(.35))
	else:
		frame(x - r + 1, y - r + 1, r * 2 - 2, r * 2 - 2, KC[k])
	# 글자를 안쪽 칸(채운 것은 아래 그늘 위까지)에 맞춰 위아래로 한 점씩 띄운다. 칸보다 크면 D 가 U 로, 속이 빈 J 가 네모로 보인다(sprites_auto/글쇠글자)
	var kh := (r * 2 - 3.5) * .87 if fil else (r * 2 - 4) * .84
	text(k, x + .2, y - (.75 if fil else 0.0) + kh / 2, "#14101f" if fil else KC[k], kh / 11, "center", null)
	X.alpha = ga

## 안내 글 속의 글쇠를 그림으로(sprites_auto/글쇠안내): "[E] 난이도" 처럼 대괄호 안은 글쇠로, 나머지는 글로. 폭을 재서 al 에 맞춘다
var keys_log := [] # 시험용: 글쇠가 섞인 줄 [글, y, 크기, [[몇째 글자부터, 글, x, 폭, 글쇠인지]]]
func key_parts(s: String) -> Array:
	var L := []
	for p in s.split("["):
		var q := p.split("]")
		if q.size() > 1:
			L.append([q[0], true])
		if q[-1] != "":
			L.append([q[-1], false])
	return L

func key_w(p: Array, z: float) -> float:
	return font.get_string_size(p[0], HORIZONTAL_ALIGNMENT_LEFT, -1, int(jr(12 * z * (.72 if p[1] else 1.0) * S))).x / S + (6.0 * z if p[1] else 0.0)

func keys_w(s: String, z: float) -> float:
	return key_parts(s).reduce(func(a, p): return a + key_w(p, z), 0.0)

func keyline(s: String, x: float, y: float, c = "#fff", z := 1.0, al := "left", kc = "#9d95b8") -> void:
	var ww := keys_w(s, z)
	x -= ww / 2 if al == "center" else ww if al == "right" else 0.0
	var done := ""
	var spot := []
	for p in key_parts(s):
		var wd := key_w(p, z)
		if p[1]:
			var col: Color = Gfx.C(KC.get(p[0], kc) if kc is String and kc == "act" else kc)
			var h := 13.5 * z
			var t := y - 11.4 * z
			box(x, t, wd, h, "#0b0a14")
			box(x + .75, t + .75, wd - 1.5, h - 1.5, col)
			box(x + .75, t + .75, wd - 1.5, .75, col.lightened(.45)) # 건반처럼 위는 밝게 아래는 어둡게
			box(x + .75, t + h - 2.25, wd - 1.5, 1.5, col.darkened(.38))
			text(p[0], x + wd / 2 + .2, y - 1.25 * z, "#14101f", z * .72, "center", null)
		else:
			text(p[0], x, y, c, z, "left")
		spot.append([done.length(), p[0], x, wd, p[1]])
		done += p[0]
		x += wd
	if text_log != null and X.alpha > .3:
		keys_log = keys_log.slice(-60) + [[done, y, z, spot]]

func sheet(_t: float) -> void: # 수렵피리식 악보: 첫 음을 치면 이어질 수 있는 악구만 남는다
	var P = g.phrase
	var x0 := 322.0
	var ww := 154.0
	if P == null:
		sheet_starts(x0, ww)
		return
	var n: int = P.c.size() if P != null else g.songs.size()
	var rh: float = (15.0 if n > 7 else 19.0) if P != null else 10.6 if n > 14 else 12.6 if n > 10 else 15.0 if n > 7 else 19.0
	var fs := .7 if rh < 12 else .78 if rh < 14 else .86
	var kb := 4.4 if rh < 12 else 5.0 if rh < 14 else 5.5
	# 남는 줄들이 이번 프레임에 놓일 자리(아래에서 옮기는 것과 같은 셈). 옅어지는 줄과 이름이 겹쳐 보이지 않게(TODO 279)
	var ys: Array = []
	for id in g.songs:
		if P.c.has(id):
			var q: Dictionary = rowA.get(id, {})
			var gy := 8.0 + ys.size() * rh
			ys.append(gy if not q.has("y") or q.get("a", 1.0) * .7 + .3 < .35 else q.y + (gy - q.y) * .5)
	var y := 8.0
	for id in g.songs:
		var s: Dictionary = Core.SONGS[id]
		var on: bool = P == null or P.c.has(id)
		if not rowA.has(id):
			rowA[id] = {}
		var r: Dictionary = rowA[id]
		var tg := 1.0 if on else 0.0
		r.a = 1.0 if not r.has("a") else r.a + (tg - r.a) * (.3 if on else .55)
		if on:
			r.y = y if (not r.has("y") or r.a < .35) else r.y + (y - r.y) * .5
			y += rh
		var wn: float = vt - r.win if r.has("win") else 9.0
		if not on and wn > .4 and ys.any(func(v): return absf(v - r.get("y", -99.0)) < rh - 1): # 옅어지던 줄은 남는 줄과 닿으면 바로 지운다
			r.a = 0.0
		if r.a < .03 and wn > .4:
			continue
		if not r.has("y"):
			continue
		X.alpha = maxf(r.a, 1.0 if wn < .4 else 0.0)
		var yy: float = r.y
		var hot: bool = P != null and on
		box(x0, yy, ww, rh - 1.5, "rgba(255,225,140,.95)" if wn < .35 else "rgba(48,30,66,.92)" if hot else "rgba(12,10,24,.78)")
		var ek = "*" if s.has("rare") else s.keys[0] if Core.ELEM.has(s.keys[0]) else null
		var wk: bool = ek != null and g.alive().any(func(f): return ek == "*" or f.weak == ek)
		box(x0, yy, 2.5, rh - 1.5, KC[ek] if ek != null else "#8b8398")
		if wk and P == null and wn > .35:
			box(x0 + 2.5, yy, ww - 2.5, rh - 1.5, "rgba(255,235,170,.11)")
		text(s.name, x0 + 6, yy + rh / 2 + 3.4, "#2a1608" if wn < .35 else KC[ek] if wk else "#d9d2e6", fs * .86 if s.name.length() > 3 else fs, "left", null)
		if g.up.has(id):
			text("+%d" % g.up[id], x0 + 38, yy + 6, "#ffd75e", .6, "left", null)
		if rh > 14:
			for i in range(4):
				box(x0 + 46, yy + 3 + i * (rh - 8) / 3, ww - 50, .5, "rgba(244,236,216,.2)")
		for i in range(1, s.keys.length()): # 연속 반박 묶음선(3+2·3+3 덩어리가 한눈에 보이게)
			if int(s.slots[i]) - int(s.slots[i - 1]) == 1:
				var bx1: float = x0 + 54 + s.slots[i - 1] * 15
				var bdone: bool = P != null and on and i <= P.n
				box(bx1, yy + rh / 2 - 1.5, 15, 1.5, "rgba(255,246,216,.75)" if bdone else "rgba(255,226,122,.55)")
		for i in range(s.keys.length()):
			var k: String = s.keys[i]
			var kx: float = x0 + 54 + s.slots[i] * 15
			var ky: float = yy + rh / 2 - .8 + ((2.5 - KI.find(k)) * .9 if rh > 14 else 0.0)
			var done: bool = P != null and on and i < P.n
			var nxt: bool = P != null and on and i == P.n
			var kbi: float = kb * (.86 if int(s.slots[i]) % 2 == 1 else 1.0) # 엇박(반박)은 정박보다 살짝 작게
			var a := X.alpha
			if done:
				box(kx - kbi, ky - kbi, kbi * 2, kbi * 2, "#fff6d8")
				text(k, kx, ky + kbi * .66, "#3a2440", kbi * .146, "center", null)
			else:
				if nxt:
					frame(kx - kbi - 1.2, ky - kbi - 1.2, kbi * 2 + 2.4, kbi * 2 + 2.4, "#fff6d8", .9)
				box(kx - kbi, ky - kbi, kbi * 2, kbi * 2, KC[k] if nxt else "rgba(8,6,16,.9)")
				if not nxt and rh > 12:
					frame(kx - kbi, ky - kbi, kbi * 2, kbi * 2, KC[k], .8)
				text(k, kx, ky + kbi * .66, "#14101f" if nxt else KC[k], kbi * .146, "center", null)
			X.alpha = a
		X.alpha = 1

## 악구를 치기 전: 시작 키(W A S D J K)만 한 줄씩. 키를 누르면 그 키로 시작하는 악구만 펼쳐진다.
func sheet_starts(x0: float, ww: float) -> void:
	var rh := 19.0
	var kb := 5.5
	var y := 8.0
	var EN := {"W": "바람", "A": "얼음", "S": "불", "D": "번개", "J": "약공", "K": "강공"} # 상수 NM(이름 붓글씨 자리)과 이름이 겹쳐 바꿈(TODO 253)
	for id in g.songs:
		if rowA.has(id):
			var r: Dictionary = rowA[id]
			r.a = 0.0
			r.erase("y")
	for k in ["W", "A", "S", "D", "J", "K"]:
		var ids: Array = g.songs.filter(func(id): return Core.SONGS[id].keys[0] == k)
		if ids.is_empty() or (y > 100 and banner != null and vt - banner.t < banner.T): # 여섯째 줄은 스테이지 제목 띠에 걸리므로 띠가 사라진 뒤에(sprites_auto/띠자리)
			continue
		var wk: bool = Core.ELEM.has(k) and g.alive().any(func(f): return f.weak == k)
		box(x0, y, ww, rh - 1.5, "rgba(12,10,24,.78)")
		box(x0, y, 2.5, rh - 1.5, KC[k])
		if wk:
			box(x0 + 2.5, y, ww - 2.5, rh - 1.5, "rgba(255,235,170,.11)")
		var kx: float = x0 + 14
		var ky: float = y + rh / 2 - .8
		box(kx - kb, ky - kb, kb * 2, kb * 2, KC[k])
		text(k, kx, ky + kb * .66, "#14101f", kb * .146, "center", null)
		X.image(I["ic_elem"], ["W", "A", "S", "D", "J", "K"].find(k) * 16, 0, 16, 16, x0 * S + 24.5 * S, roundf((y + 2.7) / .75) * .75 * S, 12 * S, 12 * S) # 속성 그림(sprites_auto/표와막대)
		text(EN[k], x0 + 40, y + rh / 2 + 3.4, KC[k] if wk else "#d9d2e6", .86, "left", null)
		text("악구 %d개" % ids.size(), x0 + ww - 6, y + rh / 2 + 3, "#a49cb6", .66, "right", null) # 바탕과 대비 4.5:1 넘게(예전 #8b8398은 3.8~4.4:1, TODO 248)
		y += rh

func lane(t: float, dy := 0.0, only := false) -> void: # dy·only: 도감에서 윗줄만 다른 높이에
	var Ly := LY + dy
	var b := bt()
	var e8 := b / 2
	var ph := fposmod(t / b, 1.0)
	var pl := pow(1 - ph, 2.5)
	box(0, Ly - 14, W, 28, "rgba(7,5,16,.86)")
	box(0, Ly - 14, W, .7, "rgba(255,235,190,.35)")
	box(0, Ly + 13.5, W, .7, "rgba(255,235,190,.35)")
	for q in range(-2, 3): # 옅은 오선
		box(0, Ly + q * 4.5 - .3, W, .75, "rgba(255,235,190,.07)")
	var xs := func(q: float) -> float: return LX + (q - t) / b * PB
	var i0 := int(floor((t - b * 2) / b))
	var i := i0
	while i < t / b + 7:
		var x: float = xs.call(i * b)
		var B := posmod(i, 4) == 0
		if x > LX - 10: # 판정 고리에서 사라진다. 왼쪽 판정 글자 위로 지나가지 않게(sprites_auto/반쪽)
			box(x - .5, Ly - (13 if B else 5), 1.4 if B else 1.0, 26 if B else 10, "rgba(255,235,190,.55)" if B else "rgba(255,235,190,.28)")
		var xh: float = xs.call((i + .5) * b)
		if xh > LX - 10 and xh < W: # 반박(8분음표) 눈금
			box(xh - .35, Ly - 2.5, .7, 5, "rgba(255,235,190,.16)")
		i += 1
	if not only:
		lane_parry(t, xs)
	var P = g.phrase
	var put := {}
	var tie_map := {}
	var add := func(id: String, t0: float, n: int, a: float) -> void:
		var s: Dictionary = Core.SONGS[id]
		for j in range(n, s.keys.length()):
			var q: float = t0 + s.slots[j] * e8
			var kk := "%.3f%s" % [q, s.keys[j]]
			var off_b: bool = int(s.slots[j]) % 2 == 1
			if not put.has(kk):
				put[kk] = {"q": q, "k": s.keys[j], "a": a * (1.0 if j == n else .62), "nx": j == n, "end": j == s.keys.length() - 1, "off": off_b}
			else:
				put[kk].end = put[kk].end or j == s.keys.length() - 1
				put[kk].a = maxf(put[kk].a, a * (1.0 if j == n else .62))
			if j > n and int(s.slots[j]) - int(s.slots[j - 1]) == 1:
				var q0: float = t0 + s.slots[j - 1] * e8
				var tk := "%.3f_%.3f" % [q0, q]
				var ta := a * (.72 if j - 1 == n else .45)
				if not tie_map.has(tk) or ta > tie_map[tk].a:
					tie_map[tk] = {"q0": q0, "q1": q, "a": ta}
	if P != null:
		for id in P.c:
			add.call(id, P.t0, P.n, 1.0)
	elif (guide or g.st.songs < 3) and g.sug != null and g.alive().size():
		add.call(g.sug.id, g.sug.t0, 0, .8)
	for ti in tie_map.values(): # 연속 반박 묶음선
		var tx0: float = maxf(LX - 10.0, xs.call(ti.q0))
		var tx1: float = minf(W, xs.call(ti.q1))
		if tx1 > tx0:
			X.alpha = ti.a
			box(tx0, Ly - 1.0, tx1 - tx0, 2.0, "#ffe27a")
	X.alpha = 1
	var by := {}
	for o in put.values():
		var kq := "%.3f" % o.q
		if not by.has(kq):
			by[kq] = []
		by[kq].append(o)
	for a in by.values():
		a.sort_custom(func(p, q): return KI.find(q.k) < KI.find(p.k))
		for j in range(a.size()):
			var o: Dictionary = a[j]
			var x: float = xs.call(o.q)
			if x < LX - 30 or x > W:
				continue
			if P != null and o.nx and o.end and x > LX - 6 and Juice.on("last"): # 이 음으로 악구가 끝난다: 박에 맞춰 숨 쉬는 금빛 테
				last_n += 1
				var er := (4.5 if a.size() > 2 else 7.0) + 2.0 + roundf(pl * 2) * .75
				frame(x - er, Ly + (j - (a.size() - 1) / 2.0) * (9 if a.size() > 2 else 13) - er, er * 2, er * 2, "#ffe27a", 1.0)
			keycap(o.k, x, Ly + (j - (a.size() - 1) / 2.0) * (9 if a.size() > 2 else 13), (.68 if a.size() > 2 else .95 if a.size() > 1 else 1.0) * (1.04 if o.nx else .92) * (.88 if o.off else 1.0), o.a * (.4 if x < LX - 6 else 1.0), 1 if (P != null or o.nx) else 0)
	var rr := 9.5 + pl * 3
	X.begin_path()
	X.arc(LX * S, Ly * S, rr * S, 0, 7)
	X.fill(Color(1, 240 / 255.0, 200 / 255.0, pl * .35))
	X.image(I["lane_ring"], (2 if pl > .6 else 1 if pl > .2 else 0) * 40, 0, 40, 40, (LX - 15) * S, (Ly - 15) * S, 30 * S, 30 * S) # 판정 고리(sprites_auto/악보줄)
	for q in pops: # 방금 친 글쇠가 고리에서 튀어 오른다. 잘 맞을수록 크게, 엇나가면 빛을 잃고 떨어진다
		var k: float = (vt - q.t) / (b / 3)
		if k >= 1 or k < 0:
			continue
		if q.g == "off":
			keycap(q.k, LX + q.x, Ly + 8 * k, .9, .6 * (1 - k), 0)
			continue
		var z: float = {"perfect": 1.6, "great": 1.35, "good": 1.1}[q.g]
		keycap(q.k, LX, Ly - {"perfect": 6.0, "great": 4.0, "good": 1.0}[q.g] * ez(k * 2), 1 + (z - 1) * (1.0 if k < .34 else .6 if k < .67 else .3), 1 - k * k)
	for h in hits:
		var a: float = 1 - (vt - h.t) / 2
		if a > 0:
			X.alpha = a * .8
			box(LX + h.dt / b * PB - .5, Ly + 9, 1, 4, "#ffe27a" if h.g == "perfect" else "#8a8498" if h.g == "off" else "#9fe8ff")
			X.alpha = 1
	if judge != null and vt - judge.t < .5:
		var k: float = (vt - judge.t) / .5
		var m: Array = {"perfect": ["PERFECT", "#ffe27a"], "great": ["GREAT", "#9fe8ff"], "good": ["GOOD", "#b8f5b0"], "off": ["엇나감", "#9a94a8"], "late": ["놓침", "#9a94a8"], "wrong": ["악구 끊김", "#9a94a8"]}[judge.g]
		X.alpha = 1 - k * k
		var ji: int = ["perfect", "great", "good"].find(judge.g)
		if ji < 0:
			text(m[0], LX - 47, Ly + 5 - ez(k * 2) * 2, m[1], 1.0, "center")
		else: # 판정 글자 그림(sprites_auto/작은표시 나). 쿠노이치 발을 가리지 않게 악보 줄 왼쪽에. 점 하나(.75)씩 떠오른다
			var jy := Ly - 6 - roundf(ez(k * 2) * 2.25 / .75) * .75
			X.image(I["judge"], 0, ji * 20, 92, 20, (LX - 81.75) * S, jy * S, 69 * S, 15 * S)
			if text_log != null and X.alpha > .3:
				text_log.append([m[0], Rect2((LX - 47 - [32, 24, 19][ji]) * S, jy * S, [64, 48, 38][ji] * S, 15 * S), 1.0])
		if ["great", "good", "off"].has(judge.g):
			text("빠름" if judge.dt < 0 else "느림", LX - 104, Ly + 4.5, "#7cc4ff" if judge.dt < 0 else "#ffa860", .86, "left") # 색으로도 가른다(sprites_auto/글자자리)
		X.alpha = 1


## 아래 줄: 쳐내기 전용
func lane_parry(t: float, xs: Callable) -> void:
	var b := bt()
	var pl := pow(1 - fposmod(t / b, 1.0), 2.5)
	var i0 := int(floor((t - b * 2) / b))
	var i := 0
	var D := DY
	var pk := vt - parT
	var ok := pk < .25
	box(0, D - 11, W, 22, "rgba(30,6,14,.86)")
	box(0, D + 10.4, W, .7, "rgba(255,120,130,.4)")
	i = i0
	while i < t / b + 7:
		var x: float = xs.call(i * b)
		var B := posmod(i, 4) == 0
		if x > LX - 14:
			box(x - .5, D - (10 if B else 4), 1.4 if B else 1.0, 20 if B else 8, "rgba(255,150,160,.4)" if B else "rgba(255,150,160,.2)")
		i += 1
	text("쳐내기", 8, D + 4, "#ff9aa6", .86, "left", null)
	text("SPACE", 44, D + 4, "#c96a78", .8, "left", null)
	for s in g.strikes:
		var x: float = xs.call(s.T)
		if x < -16 or x > W + 16:
			continue
		if s.done == "cancel":
			if not s.has("cx"): # 때가 적히지 않은 것(보스가 자세를 바꿀 때)은 회색 네모가 사라지지 않고 줄 끝까지 흘러갔다
				s.cx = vt
			var k: float = vt - s.cx
			if k < .3 and x > LX + 14: # 취소된 공격: 그 무기 그림이 잿빛으로 떠오르며 사라진다. 지나간 것은 왼쪽 글자를 덮으므로 그리지 않는다(sprites_auto/글자자리)
				X.alpha = 1 - k / .3
				X.image(I["ic_atk"], ["spear", "ronin", "goblin", "eye", "skull", "shroom", "king", "sorcerer"].find(s.foe.k) * 13, 0, 13, 13, x * S - 9.75, (D - roundf(k * 20 / .75) * .75) * S - 9.75, 19.5, 19.5, Gfx.C("#a29cb0"))
				X.alpha = 1
			continue
		if s.done != null:
			continue
		var near := cl(1 - (s.T - t) / (b * 1.5))
		var r := 8.5 + near * 3
		box(x - g.wg() / b * PB, D - 10, g.wg() / b * PB * 2, 20, "rgba(255,50,74,.22)")
		box(x - r - 1, D - 6.5, r * 2 + 2, 13, "#0b0a14")
		box(x - r, D - 5.5, r * 2, 11, "#fff" if near > .85 else "#ff4058")
		# 누구의 공격인지: 그 적의 무기(sprites_auto/화면표시). 박자를 재는 가운데 눈금은 위아래 끝에 남긴다
		X.image(I["ic_atk"], ["spear", "ronin", "goblin", "eye", "skull", "shroom", "king", "sorcerer"].find(s.foe.k) * 13, 0, 13, 13, x * S - 9.75, D * S - 9.75, 19.5, 19.5, Gfx.C("#ff4058") if near > .85 else Color.WHITE)
		box(x - .5, D - 9, 1, 2.5, "#fff")
		box(x - .5, D + 6.5, 1, 2.5, "#fff")
	box(LX - 15, D - 9, 30, 18, Color(1, 1, 1, .85) if ok else Gfx.rgba(255, 90, 110, .12 + pl * .22))
	X.image(I["lane_ring"], 120, 8, 40, 24, (LX - 15) * S, (D - 9) * S, 30 * S, 18 * S)

## 숫자 그림(sprites_auto/작은표시). r: 0 작음, 1 보통, 2 큼. y 는 글자 아랫선. 테두리를 모두 깐 뒤 글자를 얹는다
func digits(s: String, x: float, y: float, c, r: int, mid: bool, z := 1.0) -> void:
	var dh: float = ([10, 15, 20][r] + 3) * .75 * z
	var adv: float = [9, 11, 14][r] * .75 * z
	var x0 := x - 2.25 * z - (adv * s.length() / 2 if mid else 0.0)
	for q in [3, 0]:
		for i in range(s.length()):
			var d := s.unicode_at(i) - 48
			if d >= 0 and d <= 9:
				X.image(I["digits"], d * 24, (r + q) * 26, 24, 26, jr((x0 + i * adv) * S), jr((y - dh) * S), 18 * z * S, 19.5 * z * S, Gfx.C("#0b0a14") if q else Gfx.C(c))
	if text_log != null and X.alpha > .3:
		text_log.append([s, Rect2((x0 + 1.5 * z) * S, (y - dh + 1.5 * z) * S, (adv * s.length() + 3) * S, (dh - z) * S), z])

func ux(x: float) -> float:
	return (x - VX) * 1.5

## 줄어드는 도트 고리(sprites_auto/도트고리). 반지름마다 찍어 둔 그림 가운데 가장 가까운 것을 쓴다. 점 하나가 .75단위
const RINGS := {13: [216, 428], 14: [185, 428], 15: [152, 428], 16: [117, 428], 17: [80, 428], 18: [41, 428], 19: [0, 428], 20: [960, 353], 21: [915, 353], 22: [868, 353], 23: [819, 353], 24: [768, 353], 25: [715, 353], 26: [660, 353], 27: [603, 353], 28: [544, 353], 29: [483, 353], 30: [420, 353], 31: [355, 353], 32: [288, 353], 33: [219, 353], 34: [148, 353], 35: [75, 353], 36: [0, 353], 37: [880, 256], 38: [801, 256], 39: [720, 256], 40: [637, 256], 41: [552, 256], 42: [465, 256], 43: [376, 256], 44: [285, 256], 45: [192, 256], 46: [97, 256], 47: [0, 256], 48: [864, 141], 49: [763, 141], 50: [660, 141], 51: [555, 141], 52: [448, 141], 53: [339, 141], 54: [228, 141], 55: [115, 141], 56: [0, 141], 57: [905, 0], 58: [786, 0], 59: [665, 0], 61: [540, 0], 63: [411, 0], 65: [278, 0], 67: [141, 0], 69: [0, 0]}
func ring(x: float, y: float, r: float, c: Color) -> void:
	var n := clampi(roundi(r / .75), 13, 69)
	if n > 59:
		n = n | 1
	var at: Array = RINGS[n]
	var d := n * 2 + 3
	X.image(I["ring"], at[0], at[1], d, d, roundf((x - d * .375) / .75) * .75 * S, roundf((y - d * .375) / .75) * .75 * S, d * .75 * S, d * .75 * S, c)

func uy(y: float) -> float:
	return (y - VY) * 1.5

## 체력 막대 뒤에 남는 '방금 깎인 만큼'(0~1). 맞고 0.3초 뒤부터 따라 줄어든다
func hp_lag(f: Dictionary) -> float:
	if not Juice.on("lag"):
		return cl(f.hp / f.max)
	return maxf(cl(f.get("lag", f.hp / f.max)), cl(f.hp / f.max))

## 적 머리 위 체력 막대(보스는 위쪽 큰 막대). 도감 '손맛'에서도 쓴다
func foe_bars(t: float) -> void:
	for f in g.alive():
		if paused or f.d.has("boss") or t < f.arrive or not f.has("px"): # 쉼표 제목 뒤로 비치지 않게(sprites_auto/줄사이)
			continue
		var x := ux(f.px)
		var y := uy(f.py - MAN[f.k].top - 3) - 4
		var cb := cut_band(x)
		if y - 17 < cb.y and y + 5 > cb.x: # 컷인 띠에 걸리는 동안은 숨긴다(sprites_auto/컷인자리)
			continue
		# 적 체력 막대 도트(sprites_auto/표와막대): 방패를 든 적은 왼쪽 끝이 방패
		var ex := roundf((x - 13.5) / .75) * .75
		var ey := roundf((y - .9) / .75) * .75
		var en := maxi(1, roundi((27 if f.guard else 32) * cl(f.hp / f.max)))
		var lag := roundi((27 if f.guard else 32) * hp_lag(f))
		X.image(I["ic_ebar"], 0, 7 if f.guard else 0, 36, 7, ex * S, ey * S, 27 * S, 5.25 * S)
		if lag > en: # 방금 깎인 만큼(TODO 257)
			X.rect_px((ex + (5.25 if f.guard else 1.5) + en * .75) * S, (ey + 1.5) * S, (lag - en) * .75 * S, 2.25 * S, Gfx.C("#fff3cf"))
		X.image(I["ic_ebar"], 0, 17 if f.guard else 14, en, 3, (ex + (5.25 if f.guard else 1.5)) * S, (ey + 1.5) * S, en * .75 * S, 2.25 * S)
		if g.u == null and (g.stage == 0 or keyAll) and f.get("ly", 0.0) > -6:
			keycap(f.weak, x, y - 10, 1.1) # 바람에 떠오른 적은 뺀다: 떠오른 약점 키가 첫 판 안내 글자·악보 위로 올라가 겹쳤다

## 큰 숫자가 막 떴을 때의 크기
func num_pop(n: Dictionary) -> float:
	var age: float = (now_ms - n.get("born", -1e9)) / 1000.0
	return 1.0 if age > .1 or paused or not Juice.on("stamp") else 1.25 if age > .05 else 1.5

## 피해 숫자. 도감 '손맛'에서도 쓴다
func dmg_nums() -> void:
	for n in ([] if paused else nums): # 쉼표 동안 멈춘 피해 숫자도 쉼표 제목과 겹쳐 그리지 않는다(TODO 244)
		var nb := cut_band(ux(n.x))
		var nby := uy(n.y) - ez(n.t * 2) * 14
		if nby > nb.x and nby - (24.0 if n.wk else 12.0 if n.big else 9.0) < nb.y: # 컷인 띠가 앞을 지나가는 동안은 숨긴다(sprites_auto/글쇠글자)
			continue
		X.alpha = cl(2 - n.t * 3)
		# 큰 피해·약점·합쳐진 필살기 숫자는 크게 찍혔다 제 크기로(도트가 뭉개지지 않게 1/4 단위로만, TODO 257)
		var pop := num_pop(n)
		digits(str(n.s), ux(n.x), uy(n.y) - ez(n.t * 2) * 14, n.c, 2 if n.wk else 1 if n.big else 0, true, pop)
		if n.wk:
			text("약점", ux(n.x), uy(n.y) - ez(n.t * 2) * 14 - 15 * pop, n.c, .8, "center")
		X.alpha = 1

## 깜박이는 표시가 켜진 순간인가. 박마다 앞 반 박은 켜지고 뒤 반 박은 꺼진다(손맛 pulse). 예전에는 저마다 다른 빠르기(old)로 깜박여 곡과 따로 놀았다
func lit(old: float) -> bool:
	if not Juice.on("pulse") or snd.cur == null:
		return sin(vt * old) > 0
	return fposmod(st() / bt(), 1.0) < .5

## 내 체력 막대. 맞으면 덜컥 흔들리고, 깎인 만큼 밝게 남았다가 줄어든다(손맛 mybar)
func my_bar(x: float, y: float) -> void:
	var k: float = g.hp / g.maxhp
	var a: float = (now_ms - hurt_ms) / 1000.0
	var on := Juice.on("mybar") and not paused
	if on and a < .2 and shakeOn:
		y += (1 if int(a * 30) % 2 else -1) * (1.5 if a < .1 else .75)
	box(x, y, 112, 9, "#0b0a14")
	if on and my_lag > k:
		box(x + 1, y + 1, 110 * my_lag, 7, "#fff3cf")
	box(x + 1, y + 1, 110 * k, 7, ("#ff324a" if lit(10) else "#a01c30") if k < .3 else "#e8485a")
	var ha: float = (now_ms - heal_ms) / 600.0
	var hl: bool = ha < 1 and k > heal_from and Juice.on("heal") and not paused
	if hl: # 되찾은 만큼 초록빛으로 차오른다
		var hk := heal_from + (k - heal_from) * ez(ha * 2)
		box(x + 1 + 110 * heal_from, y + 1, 110 * (k - heal_from), 7, "#0b0a14")
		box(x + 1 + 110 * heal_from, y + 1, 110 * (hk - heal_from), 7, Gfx.C("#eafff0").lerp(Gfx.C("#5fd67a"), cl(ha * 2)).lerp(Gfx.C("#e8485a"), cl(ha * 2.5 - 1.5)))
	box(x + 1, y + 1, 110 * k, 2, "rgba(255,255,255,.35)")
	text(str(int(ceil(g.hp))), x + 116, y + 9, "#9dffb0" if hl else "#fff", .86)

## 필살 게이지. 막 찬 순간에는 막대가 하얗게 부푼다(손맛 ready). 돌려주는 값: 가득 차서 켜진 순간이면 1
func ult_bar(x: float, y: float) -> float:
	var full: bool = g.ult >= 100
	var p := 1.0 if full and lit(9) else 0.0
	var a: float = (now_ms - ult_ms) / 1000.0
	var pop := 0.0 if not full or a > .3 or not Juice.on("ready") else 2.0 if a < .08 else 1.0 if a < .18 else .5
	box(x - pop, y - pop, 112 + pop * 2, 8 + pop * 2, "#0b0a14")
	box(x + 1 - pop, y + 1 - pop, 110 * g.ult / 100 + pop * 2, 6 + pop * 2, ("#fff" if p > .5 or pop > 0 else "#ffe27a") if full else "#b8872e")
	text("L 필살!" if full else "필살", x + 116 + pop, y + (9.5 if full else 9.0), ("#fff" if p > .5 or pop > 0 else "#ffe27a") if full else "#b8872e", 1.0 if full else .86) # 글은 키우지 않는다: 위의 흥 이름, 오른쪽의 보스 이름과 겹친다
	return p

## 연속 숫자: 칠 때마다 한 번 튀어 오르고, 고비(10, 25, 50, 그 뒤로 50마다)를 넘으면 한 박 동안 금빛으로 크게(손맛 combo)
func combo_hot() -> bool:
	return Juice.on("combo") and (now_ms - combo_ms) / 1000.0 < bt()

func combo_num(x: float, y: float) -> void:
	if g.combo <= 4:
		var sk: float = (now_ms - snap_ms) / 550.0
		if sk < 1 and Juice.on("snap") and not paused: # 방금 끊긴 연속: 잿빛으로 떨어지며 사라진다
			X.alpha = 1 - sk * sk
			digits(str(snap_n), x, y + 14 * sk * sk, "#8a8498", 2, false)
			X.alpha = 1
		return
	var pp := cl(1 - (vt - judge.t) * 6) if judge != null else 0.0
	var hot := combo_hot()
	var a: float = (now_ms - combo_ms) / 1000.0
	var z := 1.0 if not hot else 1.5 if a < .06 else 1.25
	digits(str(g.combo), x, y if pp <= .5 or hot else y - 2, "#ffe27a" if hot else "#fff", 2, false, z)
	text("연속", x + 2 + str(g.combo).length() * 11 * z, y, "#ffe27a" if hot else "#cfc8dc", .8)

## 보스의 자세가 한 번만 더 완벽하게 쳐내면 무너질 만큼 찼나(손맛 edge). 규칙(core.gd)에서 완벽한 쳐내기는 여왕 17, 음양사 14를 채운다
func edge(bs: Dictionary, t: float) -> bool:
	return Juice.on("edge") and g.break_until <= t and g.posture + (17 if bs.k == "king" else 14) >= 100

## 보스 막대(위쪽). dx·dy: 도감 '손맛'에서 다른 자리에
func boss_bar(bs: Dictionary, t: float, dx := 0.0, dy := 0.0) -> void:
	var y := 40.0 + dy
	# 원본보다 8px 오른쪽: 외곽선이 원본 두께가 되면서(39번) 왼쪽 '무아지경'과 보스 이름이 맞닿았다
	var bx := 8.0 + dx
	box(158 + bx, y - 32, 152, 9, "#0b0a14")
	box(159 + bx, y - 31, 150 * hp_lag(bs), 7, "#fff3cf") # 방금 깎인 만큼 잠깐 남았다가 줄어든다(TODO 257)
	box(159 + bx, y - 31, 150 * cl(bs.hp / bs.max), 7, "#5a9bff" if bs.k == "king" else "#b866ff")
	box(159 + bx, y - 31, 150 * cl(bs.hp / bs.max), 2, "rgba(255,255,255,.35)")
	box(158 + bx, y - 22, 152, 4, "#0b0a14")
	var pj: bool = (now_ms - par_ms) / 1000.0 < .16 and Juice.on("rally") # 쳐낸 순간 자세 막대가 하얗게 튄다
	var ed := edge(bs, t) and fposmod(st() / bt(), 1.0) < .5 # 무너지기 직전: 박마다 앞 반 박은 하얗게
	if ed:
		edge_n += 1
	box(159 + bx, y - (22.0 if pj or ed else 21.4), 150 * (cl((g.break_until - t) / g.bar / 2) if g.break_until > t else g.posture / 100), 3.6 if pj or ed else 2.6, "#fff" if pj or ed else "#ffd75e")
	# 보스 막대 테두리: 여왕은 금과 부러진 왕관, 음양사는 보랏빛과 삼켜진 달. 막대의 자리와 길이는 그대로
	X.image(I["ic_boss"], 0, 0 if bs.k == "king" else 32, 212, 32, (155 + bx) * S, (y - 39.5) * S, 159 * S, 24 * S)
	text(bs.d.name, 166 + bx, y - 7, "#f4ecd8", .86)
	var q := cl(1 - (vt - bs.get("sh", -9.0)) * 2)
	text("약점", 270 + bx, y - 7, KC[bs.weak], .86, "right")
	keycap(bs.weak, 281 + bx, y - 11, .9 + q * .8)
	text(Core.ELEM[bs.weak], 290 + bx, y - 7, KC[bs.weak], .86)

func hud(t: float) -> void:
	my_bar(8, 8)
	var L: int = g.level()
	var nm: String = ["", "흥", "가락", "신명", "무아지경"][L]
	var gc: String = ["#5c6f96", "#6fb7ff", "#7dea8c", "#ffb347", "#ffe27a"][L]
	box(8, 21, 112, 6, "#0b0a14") # 가운데 줄은 위아래 줄과 4단위씩(sprites_auto/줄사이)
	box(9, 22, 110 * g.groove / 100, 4, gc)
	for q in [18, 40, 65, 90]:
		box(9 + q * 1.1, 21, 1, 6, "#0b0a14")
	if nm != "":
		text(nm, 124, 28, gc, .86 if L < 4 else .76) # 네 글자는 보스 막대 테에 닿아 조금 작게(sprites_auto/글자자리)
	var p := ult_bar(8, 31)
	# 막대마다 무엇인지 알려 주는 표시(sprites_auto/화면표시): 체력 하트 · 흥 음표(단계 색) · 필살 달
	X.image(I["ic_hud"], 0, 0, 10, 10, .5 * S, 8.75 * S, 7.5 * S, 7.5 * S)
	X.image(I["ic_hud"], 10, 0, 10, 10, .5 * S, 20.25 * S, 7.5 * S, 7.5 * S, Gfx.C(gc) if nm != "" else Color.WHITE)
	X.image(I["ic_hud"], 20, 0, 10, 10, .5 * S, 31.25 * S, 7.5 * S, 7.5 * S, Color(1.3, 1.3, 1.3) if p > .5 else Color.WHITE)
	if cut_band(30) == Vector2.ZERO: # 컷인이 지나가는 동안은 숨긴다(sprites_auto/컷인자리)
		combo_num(8, 62)
	var bs = null
	for f in g.foes:
		if f.d.has("boss") and f.hp > 0:
			bs = f
			break
	foe_bars(t)
	if bs != null:
		boss_bar(bs, t)
	for s in g.strikes:
		if s.done != null or s.foe.hp <= 0 or s.T - t > bt() * 1.5 or not s.foe.has("px"):
			continue
		var q := cl((s.T - t) / (bt() * 1.5))
		var x := ux(s.foe.px)
		var y := uy(s.foe.py - MAN[s.foe.k].top * .55)
		ring(x, y, 10 + q * 34, Gfx.rgba(255, 60, 80, 1 - q * .6))
	dmg_nums()
	# 쉼표 동안에는 멈춘 연출 글자(마음대로 쳐라·필살기 이름·악구 이름·스테이지 띠·안내 글)를 그리지 않는다 — 쉼표 제목과 겹쳤다(TODO 244)
	if g.u != null and g.u.kind == null and not paused:
		var q := cl((g.u.end - t) / (g.u.end - g.u.t0))
		var by := 8.0 if bs != null else 0.0 # 보스 이름·약점 줄 아래로
		if not ink_name("마음대로 쳐라", 240, 53.5 + by, "#ffe27a"):
			text("마음대로 쳐라", 240, 46 + by, "#ffe27a", 1.7, "center")
		box(160, 54 + by, 160, 4, "#0b0a14")
		box(161, 55 + by, 158 * q, 2, "#ffe27a")
		var ks: Array = g.u.keys.slice(-16)
		for i in range(ks.size()):
			keycap(ks[i].k, 240 + (i - (ks.size() - 1) / 2.0) * 15, 72 + by, 1)
	if ultN != null and g.u != null and g.u.kind != null and not paused:
		var q: float = vt - ultN.t
		var z := 2.6 + maxf(0, 1 - q * 7) * 1.6
		var by := 10.0 if bs != null else 0.0
		var nz := snappedf(minf(z / 2.6, 1.25), .25)
		if not ink_name(ultN.s, 240, 64 + by + (nz - 1) * 17, ultN.c, "center", "#f4ecd8" if ultN.dark else "#0b0a14", nz):
			text(ultN.s, 240, 58 + by, ultN.c, z, "center", "#f4ecd8" if ultN.dark else "#0b0a14")
		if not ultN.dark: # 밝은 달 위에서도 읽히게 글 뒤를 어둡게(sprites_auto/띠자리)
			var hw: float = font.get_string_size(("새 필살기!  " if ultN.nw else "") + ultN.how + "   %d / 11" % ultN.n, HORIZONTAL_ALIGNMENT_LEFT, -1, int(jr(12 * .95 * S))).x / S + 12
			box(240 - hw / 2, 65.25 + by, hw, 14.25, "rgba(6,4,14,.62)")
		text(("새 필살기!  " if ultN.nw else "") + ultN.how + "   %d / 11" % ultN.n, 240, 76 + by, "#15101c" if ultN.dark else "#ffe27a" if ultN.nw else "#d9d2e6", .95, "center", "#f4ecd8" if ultN.dark else "#0b0a14")
	if fmsg != null and g.u == null and vt - fmsg.t < .9 and not (cut != null and fmsg.get("big")) and not qte.get("go", false) and not paused:
		var q: float = (vt - fmsg.t) / .9
		X.alpha = cl(3 - q * 3)
		var big = fmsg.get("big")
		var z := 2 + maxf(0, 1 - q * 8) * .8 if big else 1.15
		if not ink_name(fmsg.s, 118, 101.5 if big else say_y(), fmsg.c, "center", "#0b0a14", snappedf(minf(z / 2, 1.25), .25) if big else 1.0, 2.0 if big else 1.15):
			text(fmsg.s, 118, 96 if big else 112, fmsg.c, z, "center") # 알림 글도 쿠노이치 머리 위에(sprites_auto/글자자리)
		if big and fmsg.get("fl"):
			text("완벽한 악구", 118, 110, "#ffe27a", .9, "center") # 쿠노이치 머리 위(sprites_auto/이름붓글씨 나)
		X.alpha = 1
	if banner != null and vt - banner.t < banner.T and not paused:
		var q: float = (vt - banner.t) / banner.T
		X.alpha = cl(minf(q * 6, (1 - q) * 5))
		box(0, 112, W, 38, "rgba(6,4,14,.78)")
		if not ink_name(banner.a, 240, 146, "#f4ecd8"):
			text(banner.a, 240, 137, "#f4ecd8", 1.7, "center")
		text(banner.b, 240, 122 - 14, "#ffd75e", .86, "center")
		# 스테이지 문장(sprites_auto/문장): 이름 양옆, 띠 안에
		var ew: float = font.get_string_size(banner.a, HORIZONTAL_ALIGNMENT_LEFT, -1, int(jr(12 * 1.7 * S))).x / S / 2 + 12
		for ex in [240 - ew - 32, 240 + ew]:
			X.image(I["emblem"], g.stage * 32, 0, 32, 32, (jr(ex) + (8 if ex < 240 else 0)) * S, 117 * S, 24 * S, 24 * S)
		X.alpha = 1
	match hint_pick(t):
		"ult": # 필살기가 처음 가득 찼을 때
			keyline("L 단추를 누르고, 그다음엔 아무 단추나 마음대로" if touch else "[L] 누르고, 그다음엔 아무 키나 마음대로", 164, 76, "#ffe27a", .95, "center")
		"mash":
			box(52, 84, 230, 36, "rgba(6,4,14,.85)")
			text("연타하면 비틀거려요", 167, 100, "#ffe27a", 1.1, "center")
			text("손을 떼고, 북소리에 맞춰 하나씩", 167, 114, "#f4ecd8", .95, "center")
		"whiff":
			box(52, 84, 230, 36, "rgba(6,4,14,.85)")
			text("마구 누르면 막지 못해요", 167, 100, "#ff9aa6", 1.1, "center")
			text("붉은 표시가 칸에 올 때 한 번만", 167, 114, "#f4ecd8", .95, "center")
		"basic":
			var msg := "흘러오는 글자가 동그라미에 겹칠 때 누르세요" if (g.st.songs == 0 and g.phrase == null) else "이어지는 글자를 박자에 맞춰!" if g.phrase != null else "좋아요! 오른쪽 위 시작 키를 누르면 이어질 악구가 나와요"
			text(msg, 160, 76, "#fff3cf", .9, "center")
		"color":
			text("적의 색이 약점! 악보에서 같은 색을 골라 치세요", 164, 76, "#ffe9a8", .9, "center")
		"guard":
			keyline("방패는 강공 K나 악구 마무리로 깨요" if touch else "방패는 강공 [K]나 악구 마무리로 깨요", 160, 76, "#c9d2e8", .9, "center")
		"posture":
			text("쳐내면 금빛 막대가 차고, 가득 차면 보스가 무너져요", 164, 76, "#ffd75e", .9, "center")
		"parry":
			text("아래 줄 붉은 표시가 칸에 들어오면 " + ("쳐내기 단추" if touch else "스페이스바"), 160, 76, "#ff9aa6", .9, "center")

## 화면 위 안내 글 하나를 고른다(연타 경고 > 쳐내기 > 첫 스테이지 기본 > 약점 색). 봇이 기록할 수 있게 따로 둔다
## 쳐내기 안내는 공격이 곧 올 때(3박 안)만, 쳐내기를 아직 두 번 해 본 적 없을 때만 앞에 나온다(TODO 242 —
## 예전에는 기본·약점 색 안내 뒤에 있어서, 처음 하는 사람이 첫 스테이지에서 맞는 동안 한 번도 못 보고 지나갔다)
func hint_pick(t: float) -> String:
	if g == null or g.u != null or paused:
		return ""
	if vt - mashT < 2:
		return "mash"
	if cut == null and vt - seen.get("wh", -9.0) < 2.5:
		return "whiff" # 쳐내기를 마구 누르면 굳어서 하나도 못 막는다(TODO 281)
	if fmsg != null and fmsg.get("big") and vt - fmsg.t < .9:
		return "" # 악구 이름이 크게 뜬 동안은 안내 글을 비운다(sprites_auto/띠자리)
	if cut == null and g.st.parry < 2 and g.st.hurt < 6 and not sget("parried", false):
		var lead: float = bt() * 3
		if g.strikes.any(func(s): return s.done == null and s.foe.hp > 0 and s.T - t < lead and s.T - t > -bt() * .25):
			return "parry"
	if cut == null and g.ult >= 100 and sget("ult", {}).is_empty() and g.alive().size():
		return "ult" # 필살기가 처음 가득 찼을 때(sprites_auto/글쇠글자)
	if cut == null and seen.get("gn", 0) >= 3 and vt - seen.get("gt", -9.0) < 2.5 and not sget("guarded", false):
		return "guard" # 방패를 약공·속성 음으로만 세 번 넘게 칠 때(TODO 264)
	if cut == null and g.break_until < t and not sget("broke", false):
		for s in g.strikes: # 보스의 공격이 3박 안에 올 때, 한 판에 네 번까지. 자세를 한 번 무너뜨려 봤으면 안 나온다(TODO 263)
			if s.done == null and s.foe.hp > 0 and s.foe.d.has("boss") and s.T - t < bt() * 3 and s.T - t > -bt() * .25:
				if seen.get("pT", -1.0) != s.T and seen.get("pN", 0) < 4:
					seen.pT = s.T
					seen.pN = seen.get("pN", 0) + 1
				if seen.get("pT", -1.0) == s.T:
					return "posture"
				break
	if g.stage == 0 and g.st.songs < 3 and g.alive().size() and cut == null:
		return "basic"
	if g.stage < 2 and g.st.songs < 9 and g.alive().size() and cut == null and not (fmsg != null and fmsg.get("big") and vt - fmsg.t < .9):
		return "color"
	return ""

## 거합 QTE: 화면을 어둡게 하고 키 넷을 늘어놓는다. 지금 칠 키에는 박자에 맞춰 줄어드는 고리
func qte_ui(t: float) -> void:
	if qte.is_empty() or not qte.get("go", false):
		return
	var a := cl((vt - qte.t0) / .25)
	box(0, 0, W, H, "rgba(6,4,14,%.2f)" % (.45 * a))
	qte_ring(t, 240, 86) # 지금 칠 키의 줄어드는 고리는 글자·키보다 먼저(밑에) 그린다 — 큰 고리가 제목 글자를 가리지 않게
	if not ink_name("거합", 240, 49, "#f4ecd8"):
		text("거합", 240, 44, "#f4ecd8", 2.0, "center")
	text("박자에 맞춰 차례로", 240, 60, "#d9d2e6", .9, "center")
	qte_keys(240, 86)
	if mode != "book" and not sget("iaied", false):
		text("고리가 글쇠에 닿을 때 차례로 눌러 마무리!", 240, 244, "#ffe27a", .9, "center")

func qte_ring(t: float, cx: float, y: float) -> void:
	if qte.i < QTE_N:
		var b := bt()
		var d: float = (qte.b0 + qte.i) * b - (t - cal)
		ring(cx - (QTE_N - 1) * 17 + qte.i * 34, y, 13 + maxf(0, d) / b * 16, Gfx.C("#fff3cf"))

## 발도의 글쇠 넷. 도감 '손맛'에서도 그린다
func qte_keys(cx: float, y: float) -> void:
	for i in range(QTE_N):
		var x := cx - (QTE_N - 1) * 17 + i * 34
		var k: String = qte.keys[i]
		if i < qte.i:
			keycap(k, x, y, 1.7, .35)
			text({"perfect": "완벽", "great": "좋음", "good": "보통"}[qte.res[i]], x, y + 24, "#ffe27a", .75, "center")
		elif i == qte.i:
			keycap(k, x, y, 1.9)
		else:
			keycap(k, x, y, 1.7, .7)

## 알림 글의 아래 자리. 컷인 띠가 지나가면 그 아랫줄 밑, 높은 보스 띠에서는 윗줄 위(sprites_auto/글쇠글자)
func say_y() -> float:
	var b := cut_band(118)
	return 116.0 if b == Vector2.ZERO else 67.5 if cut.get("boss") else clampf(b.y + 25.7, 116, 150)

## 컷인 띠의 위·아래 가장자리(화면 단위, 그 x 에서). 띠가 없으면 빈 벡터(sprites_auto/컷인자리)
func cut_band(x: float) -> Vector2:
	if cut == null:
		return Vector2.ZERO
	var k: float = (vt - cut.t) / cut.T
	var h: float = cut_yh().y * ez(k * 7) * ez((1 - k) * 6)
	if k < 0 or k > 1 or h < 2:
		return Vector2.ZERO
	var y := cut_yh().x - x / W * 16.8
	return Vector2(y - h / 2 + 14, y + h / 2 + 2.8)

## 컷인 띠의 가운데 높이와 폭. 필살기를 켤 때의 것은 위쪽 "마음대로 쳐라"와 시간 막대, 글쇠에 걸리지 않게 낮고 좁다(sprites_auto/띠자리)
func cut_yh() -> Vector2:
	if cut.get("boss"):
		return Vector2(110, 96)
	if cut.get("low"):
		return Vector2(110 if g != null and g.foes.any(func(f): return f.d.has("boss") and f.hp > 0) else 102, 56)
	return Vector2(82, 74)

func cutin() -> void:
	if cut == null:
		return
	var k: float = (vt - cut.t) / cut.T
	if k > 1:
		cut = null
		return
	var o := ez(k * 7) * ez((1 - k) * 6)
	var h: float = cut_yh().y * o
	var y: float = cut_yh().x
	if h < 2:
		return
	var sl := 14.0
	var poly := PackedVector2Array([Vector2(0, (y - h / 2 + sl) * S), Vector2(W * S, (y - h / 2 - sl * .2) * S), Vector2(W * S, (y + h / 2 - sl) * S), Vector2(0, (y + h / 2 + sl * .2) * S)])
	var im: Texture2D = I[cut.im]
	X.image_clip(im, poly, Rect2((-20 + k * 26) * S, (y - (69 if cut.get("low") else 55)) * S, W * 1.06 * S, 110 * 1.06 * S), Rect2(0, 0, im.get_width(), im.get_height()))
	X.begin_path()
	X.move_to(0, (y - h / 2 + sl) * S)
	X.line_to(W * S, (y - h / 2 - sl * .2) * S)
	X.move_to(0, (y + h / 2 + sl * .2) * S)
	X.line_to(W * S, (y + h / 2 - sl) * S)
	X.stroke(cut.c, 2.5 * S)
	X.alpha = o
	if not ink_name(cut.name + ("*" if cut.get("boss") else ""), 18, y + (24 if cut.get("boss") else 21), "#fff", "left", "#0b0a14", 4.0 / 3): # 컷인 그림과 같은 점 크기
		text(cut.name, 24 if cut.get("boss") else 22, y + 12, "#fff", 2.2 if cut.get("boss") else 2.0, "left")
	X.alpha = 1

static func wrapw(s: String, n: int) -> Array:
	var r: Array = []
	var l := ""
	for q in s.split(" "):
		if (l + q).length() > n:
			r.append(l.strip_edges())
			l = ""
		l += q + " "
	r.append(l.strip_edges())
	return r

const FOE_NAME := {"spear": "창잡이", "ronin": "무사", "goblin": "도깨비", "eye": "도깨비불 무녀", "skull": "도깨비가면의 무사", "shroom": "구미호", "king": "망국의 여왕", "sorcerer": "달을 삼킨 자"}

func upgrade() -> void:
	var ra := ez((vt - upAt) * 2.5) # 쉼터 풍경(sprites_auto/쉼터): 스테이지 사이마다 다른 곳. 서서히 나타난다
	X.alpha = ra
	X.image(I["rest"], 0, clampi(g.stage, 0, 4) * 360, 640, 360, 0, 0, W * S, H * S)
	X.alpha = 1
	box(0, 0, W, H, Color(.024, .016, .055, .72 - .3 * ra))
	if not ink_name("비결을 고르세요", 120, 33.5, "#f4ecd8", "center", "#0b0a14", 1.0, 1.3):
		text("비결을 고르세요", 120, 30, "#f4ecd8", 1.3, "center")
	if learned.size():
		text("새로 익힌 악구", 254, 17, "#6fe3ff", .9)
		for i in range(learned.size()):
			var s: Dictionary = Core.SONGS[learned[i]]
			var y := 28.0 + i * 16
			var e = s.keys[0] if Core.ELEM.has(s.keys[0]) else null
			box(252, y - 8, 216, 15, "rgba(20,28,44,.9)")
			box(252, y - 8, 2.5, 15, KC[e] if e != null else "#8b8398")
			text(s.name, 260, y + 3.5, KC[e] if e != null else "#f4ecd8", .95)
			for j in range(1, s.keys.length()):
				if int(s.slots[j]) - int(s.slots[j - 1]) == 1:
					box(330 + s.slots[j - 1] * 15, y - 1.25, 15, 1.5, "rgba(255,226,122,.6)")
			for j in range(s.keys.length()):
				keycap(s.keys[j], 330 + s.slots[j] * 15, y - .5, .74 if int(s.slots[j]) % 2 == 1 else .85)
			text("★".repeat(s.tier), 464, y + 3, "#ffd75e", .7, "right")
	text(("클리어 회복 +%d   체력 %d / %d" % [g.healed, ceil(g.hp), g.maxhp]) if g.healed > 0 else ("체력 %d / %d" % [ceil(g.hp), g.maxhp]), 120, 46, "#9dffb0", .9, "center")
	cards(66.0, offers.size())
	if picks > 1:
		text("시험을 넘었다! 한 번 더", 120, 58, "#ffd75e", .9, "center")
	upgrade_next()

## 강화 카드. y0: 윗변, n: 몇 장까지(도감 '손맛'에서는 두 장만)
func cards(y0: float, n: int) -> void:
	var p := pow(1 - fposmod(st() / bt(), 1.0), 3) if snd.cur != null else 0.0
	var pk := (vt - pickT) / (bt() * .5) if pickT >= 0 else -1.0 # 고른 뒤 0~1
	for i in range(mini(n, offers.size())):
		var o: Dictionary = offers[i]
		var x := 24.0 + i * 146
		var a := ez((vt - dealAt - i * bt() / 4) * 7) if Juice.on("deal") else ez((vt - upAt - i * .08) * 4)
		var y := y0 + (1 - a) * 40
		var on := i == sel
		if pk >= 0 and not on: # 고르지 않은 카드는 물러난다
			a *= 1 - ez(pk * 1.3)
			y += 14 * ez(pk)
		var s: Dictionary = Core.BOONS[o.id] if o.k == "boon" else Core.SONGS[o.id]
		var c := "#6fe3ff" if o.k == "song" else "#ffd75e" if o.k == "up" else "#ff8fa3"
		X.alpha = a
		var lift := (3 + p * 2) if on else 0.0
		if pk >= 0 and on: # 고른 카드는 꾹 눌렸다가 떠오른다
			lift = -2.0 if pk < .22 else 8.0 * ez((pk - .22) * 2)
			if pk < .22:
				c = "#ffffff"
		box(x, y - lift, 140, 152, "#241936" if on else "#130f20")
		const CARD_ART := ["leech", "metro", "riposte", "encore", "cresc", "offbeat", "downbeat", "variety", "refrain", "reson", "light", "heavy", "finale", "vigor", "ilseom", "crescent", "frost", "ember", "spark", "triple", "whirl", "gale", "icicle", "breath", "wall", "firework", "inferno", "chain", "draw", "twin", "glacier", "phoenix", "thunder", "storm", "petals", "typhoon", "snow", "dragon", "raiju", "requiem"] # 카드 그림(sprites_auto/카드그림)
		var ca: int = CARD_ART.find(o.id)
		if ca >= 0:
			X.image(I["card_art"], (ca % 4) * 184, int(ca / 4.0) * 68, 184, 68, (x + 1) * S, (y - lift + 100) * S, 138 * S, 51 * S)
		frame(x, y - lift, 140, 152, c if on else "#3c3350", 1.6 if on else 1.0)
		var lab: String = {"song": "새 악구", "up": "악구 강화", "boon": "비결"}[o.k]
		if o.k != "boon" and not s.has("rare") and Core.ELEM.has(s.keys[0]):
			lab += " · " + Core.ELEM[s.keys[0]]
		text(lab, x + 10, y + 18, c, .86)
		# 카드 아이콘(sprites_auto/카드아이콘): 비결은 BOON_ORDER 순서, 악구는 연출 계열(fx) 순서
		var ix := (x + 112) * S # 점 하나가 화면 2픽셀(1280 창)·3픽셀(전체 화면)로 고르게 나오는 크기와 자리
		var iy := snappedf((y - lift + 6.5) * S, 1.5)
		if o.k == "boon":
			X.image(I["ic_boon"], Core.BOON_ORDER.find(o.id) * 24, 0, 24, 24, ix, iy, 18 * S, 18 * S)
		else:
			X.image(I["ic_song"], ["dash", "moon", "ice", "fire", "bolt", "wind", "heal", "ward", "petal"].find(s.fx) * 24, 0, 24, 24, ix, iy, 18 * S, 18 * S)
		text(s.name + ((" +%d" % (g.up.get(o.id, 0) + 1)) if o.k == "up" else ""), x + 10, y + 40, "#fff", 1.45)
		if o.k != "boon":
			for q in range(4):
				box(x + 10, y + 56 + q * 6, 120, .6, "rgba(244,236,216,.25)")
			for j in range(1, s.keys.length()):
				if int(s.slots[j]) - int(s.slots[j - 1]) == 1:
					box(x + 20 + s.slots[j - 1] * 16, y + 64.25, 16, 1.5, "rgba(255,226,122,.55)")
			for j in range(s.keys.length()):
				keycap(s.keys[j], x + 20 + s.slots[j] * 16, y + 65 + (2.5 - KI.find(s.keys[j])) * 1.6, .84 if int(s.slots[j]) % 2 == 1 else .95)
		var lines := wrapw("마무리 위력 +60%. 회복과 불씨도 늘어난다" if o.k == "up" else s.desc, 13)
		for j in range(lines.size()):
			text(lines[j], x + 10, y + (68 if o.k == "boon" else 98) + j * 15, "#d9d2e6", .92)
		X.alpha = a
		text(str(i + 1), x + 126, y + 144, "#7f7698", .9, "center")
		X.alpha = 1

## 강화 화면 아래: 다음 스테이지, 달의 시험
func upgrade_next() -> void:
	var nx: Dictionary = Core.STAGES[g.stage + 1]
	var bsN: bool = Core.FOE[nx.waves[0][0]].has("boss")
	if not bsN:
		box(380, 243, 92, 19, "#3a1626" if g.dare else "#130f20")
		frame(380, 243, 92, 19, "#ff5b6b" if g.dare else "#3c3350")
		X.image(I["ic_dare"], 14 if g.dare else 0, 0, 14, 14, 385 * S, 247.25 * S, 10.5 * S, 10.5 * S)
		keyline("W 달의 시험" if touch else "[W] 달의 시험", 433, 256, "#ff8fa3" if g.dare else "#9b93ad", .9, "center")
		if not g.dare: # 켜기 전에도 무엇인지 알 수 있게 칸 위에 한 줄(TODO 245). 켜면 가운데 줄에 자세히 나온다
			text("적이 세지고 강화 2번", 426, 239, "#b8b0c8", .72, "center")
	if g.dare:
		text("적이 더 강하고 자주 공격합니다. 깨면 강화 두 번", 240, 232, "#ff8fa3", .86, "center")
	var ty: Array = []
	for wv in nx.waves:
		for f in wv:
			if not ty.has(f):
				ty.append(f)
	text("다음  " + nx.name, 24, 256, "#f4ecd8", .95)
	if Core.FOE[ty[0]].has("boss"):
		X.image(I["ic_face"], (6 if ty[0] == "king" else 7) * 18, 0, 18, 18, 132 * S, 245 * S, 13.5 * S, 13.5 * S)
		text("보스. 약점이 계속 바뀝니다", 150, 256, "#ff8fa3", .9)
		var em = I.get("emblem") # 스테이지 문장을 넣었으면 그 보스의 문장도
		if em != null:
			X.image(em, (2 if ty[0] == "king" else 5) * 32, 0, 32, 32, 420 * S, 240 * S, 24 * S, 24 * S)
	else:
		var names := FOE_NAME
		# 이름 길이가 제각각이라(도깨비가면의 무사 등) 실제 글자 폭으로 이어 놓는다. 한 줄에 안 들어가면 두 줄, 그래도 넘치면 글자를 조금 줄인다
		var xmax := 386.0 if not Core.FOE[Core.STAGES[g.stage + 1].waves[0][0]].has("boss") else 470.0
		for sz in [.9, .8, .72]:
			var rows: Array = [[]]
			var x := 132.0
			for f in ty:
				var wd: float = font.get_string_size(names[f], HORIZONTAL_ALIGNMENT_LEFT, -1, int(jr(12 * sz * S))).x / S + 36
				if x + wd > xmax and rows[-1].size():
					rows.append([])
					x = 132.0
				rows[-1].append([f, x, wd])
				x += wd + 6
			if rows.size() <= 2 or sz == .72:
				for ri in range(rows.size()):
					var yy: float = 256.0 if rows.size() == 1 else (249.0 + ri * 14)
					for it in rows[ri]:
						X.image(I["ic_face"], ["spear", "ronin", "goblin", "eye", "skull", "shroom", "king", "sorcerer"].find(it[0]) * 18, 0, 18, 18, jr(it[1]) * S, (yy - 11) * S, 13.5 * S, 13.5 * S)
						text(names[it[0]], it[1] + 16, yy, "#b8b0c8", sz)
						keycap(Core.FOE[it[0]].weak, it[1] + it[2] - 8, yy - 4, .85 * sz / .9)
				break
	if not g.dare:
		keyline("카드를 두 번 누르면 결정" if touch else "[A] [D] 이동    [J] 결정    또는 [1] [2] [3]", 240, 232, "#b8b0c8", .92, "center")

## 쓰러졌을 때 할 말 후보(TODO 252·275): 그 판의 기록에 맞는 것만, 급한 것부터 [이름, 글]
func tip_list() -> Array:
	var s: Dictionary = g.st
	var n: int = s.perfect + s.great + s.good + s.off
	var key := "쳐내기를" if touch else "SPACE를"
	var L: Array = []
	if s.parry == 0 and s.hurt > 0:
		L.append(["parry0", "붉은 표시가 칸에 들어올 때 %s 누르면 막아요" % key])
	if n >= 12 and s.off > n * .3:
		L.append(["off", "자꾸 엇나가면 처음 화면에서 C 박자 맞추기를 해 보세요"])
	if s.get("whiff", 0) >= 5 and s.get("whiff", 0) > s.parry:
		L.append(["whiff", "빈 곳에서 %s 누르면 잠깐 막지 못해요" % key])
	if s.get("ults", 0) == 0 and g.ult >= 100:
		L.append(["ult", "필살 게이지가 다 차면 L을 누르고 마음대로 쳐 보세요"])
	if s.songs >= 4 and s.get("weak", 0) < s.songs * .4:
		L.append(["weak", "적의 색과 같은 속성으로 치면 피해가 1.6배예요"])
	if g.foes.any(func(f): return f.d.has("boss") and f.hp > 0) and s.get("broke", 0) == 0:
		L.append(["boss", "보스 공격을 쳐내면 금빛 막대가 차고, 가득 차면 무너져요"])
	if s.parry > 0 and s.hurt >= 4 and s.parry < s.hurt * 2:
		L.append(["half", "공격 %d번 가운데 %d번 막았어요. 더 막을수록 오래 달려요" % [s.parry + s.hurt, s.parry]])
	if not easy:
		L.append(["easy", "처음 화면에서 E로 난이도를 쉬움으로 바꿀 수 있어요"])
	L.append(["book", "처음 화면 B 도감의 '읽는 법'에 화면 보는 법이 있어요"])
	return L

var deadTip := "" # 이번에 쓰러진 화면의 도움말

## 바로 앞 판에서 본 것은 건너뛰고 고른다(TODO 275 — 여러 번 쓰러지는 사람이 늘 같은 말만 보던 것)
func pick_tip() -> void:
	var L := tip_list()
	var last: String = sget("deadtip", "")
	for q in L:
		if q[0] != last:
			deadTip = q[1]
			sset("deadtip", q[0])
			return

# ---------- 결과 정산(손맛 tally): 줄마다 1/4박씩 세고, 점수가 오르고, 등급이 찍힌다. 도중에 다시 달리기를 눌러도 된다
var tally_b0 := -INF # 정산이 시작되는 곡 시각
var tally_at := -INF # 어느 결과 화면의 것인지(endAt)
var tally_n := 0     # 소리를 낸 줄 수

## 정산이 시작된 뒤 흐른 박. 꺼 두었으면 다 끝난 것으로
func tally_q() -> float:
	return (st() - tally_b0) / bt() if Juice.on("tally") else 99.0

func tally_val(from: float, dur: float, v: int) -> int:
	return int(v * cl((tally_q() - from) / dur))

func tally_step() -> void:
	if tally_at != endAt:
		tally_at = endAt
		tally_b0 = ceil((st() + .5) / bt()) * bt()
		tally_n = 0
	var q := tally_q()
	if q > 90 or q < 0:
		return
	var n := 7 if q >= 2 else mini(6, int(q * 4) + 1)
	if n > tally_n:
		tally_n = n
		if n < 7:
			snd.tick(n - 1)
		elif mode != "dead": # 쓰러졌을 때는 조용히
			snd.stamp()

func tally_rows(rows: Array, x0: float, x1: float, y0: float) -> void:
	var q := tally_q()
	for i in range(rows.size()):
		text(rows[i][0], x0, y0 + i * 15, "#b8b0c8", .95)
		if q >= i * .25:
			text(tally_val(i * .25, .25, rows[i][1]), x1, y0 + i * 15, "#fff", .95, "right")

## 등급: 달이 찬 만큼(S 보름달 → C 초승달) 위에 붓글씨. 정산이 끝나는 박에 쿵 찍힌다
func rank_medal(rk: String, cx: float, cy: float, big: bool) -> void:
	var q := tally_q()
	if q < 2:
		return
	var a := (q - 2) * bt()
	var z := 1.0 if a > .12 or not big or q > 90 else 1.25 if a > .06 else 1.5
	X.image(I["res_rank"], ["S", "A", "B", "C"].find(rk) * 64, 0, 64, 64, (cx - 24 * z) * S, (cy - 24 * z) * S, 48 * z * S, 48 * z * S)

func result(win: bool) -> void:
	var a := cl((vt - endAt - .4) * 2)
	if win: # 엔딩의 까만 끝에서 바로 이어지게. 싸우던 곳과 삼켜진 달이 다시 비치지 않는다(sprites_auto/글쇠글자)
		box(0, 0, W, H, "#000")
	box(0, 0, W, H, Color(6 / 255.0, 4 / 255.0, 14 / 255.0, a * .8))
	X.alpha = a
	# 결과 장면(sprites_auto/결과화면): 배경 → 달 쪽 테 → 쿠노이치(이김: 뒷모습, 짐: 칼을 짚고 주저앉음) → 앞쪽 풀
	X.image(I["res_win" if win else "res_dead"], 0, 0, 640, 360, 0, 0, W * S, H * S)
	for q in range(2):
		X.save()
		X.translate((58 if win else 66) * S + (0.0 if q else 1.5), (270 if win else 264) * S - (0.0 if q else 1.5))
		X.scale(3, 3)
		spr(X, "hero", "turn" if win else "death", 0 if win else 2, 0, 0, false, {} if q else tinted("hero", "#96e2ec" if win else "#5c5c8c"))
		X.restore()
	X.use(null)
	X.alpha = a
	X.image(I["res_front"], 0, 0 if win else 54, 266, 54, 0, 229.5 * S, 199.5 * S, 40.5 * S)
	var s: Dictionary = g.st
	var n: int = s.perfect + s.great + s.good + s.off
	if n == 0:
		n = 1
	var ac: float = (s.perfect + s.great * .8 + s.good * .5) / n
	var rk := "S" if ac > .93 else "A" if ac > .85 else "B" if ac > .72 else "C"
	if win and newDeep:
		text("더 깊은 밤이 열렸다 (깊이 %d)" % deepMax, 240, 88, "#c9b6ff", .95, "center")
	if not ink_name("달이 돌아왔다" if win else "가락이 끊겼다", 240, 60, "#ffe27a" if win else "#ff6b7c"):
		text("달이 돌아왔다" if win else "가락이 끊겼다", 240, 54, "#ffe27a" if win else "#ff6b7c", 2.1, "center")
	text("%d / 6  %s" % [g.stage + 1, Core.STAGES[g.stage].name], 240, 74, "#d9d2e6", 1, "center")
	rank_medal(rk, 92, 135, win)
	text("정확도 %.1f%%" % (ac * 100), 92, 178, "#f4ecd8", .95, "center")
	var rows := [["PERFECT", s.perfect], ["GREAT", s.great], ["GOOD", s.good], ["엇나감", s.off], ["쳐내기", s.parry], ["최고 연속", s.best]]
	tally_rows(rows, 166, 270, 102)
	var top = null
	for id in s.use:
		if top == null or s.use[id] > s.use[top]:
			top = id
	text("즐겨 친 악구", 300, 102, "#b8b0c8", .95)
	text("%s %d번" % [Core.SONGS[top].name, s.use[top]] if top != null else "-", 300, 118, "#fff", 1.05)
	text("익힌 비결", 300, 140, "#b8b0c8", .95)
	var bn: Array = []
	for b in g.boons:
		bn.append(Core.BOONS[b].name.replace(" ", ""))
	var wl := wrapw(" ".join(bn) if bn.size() else "없음", 14)
	for i in range(mini(4, wl.size())):
		text(wl[i], 300, 156 + i * 14, "#fff", .92)
	var sline := "점수 " + num(tally_val(1.5, .5, g.score))
	if moonEarn > 0 and tally_q() >= 2:
		sline += "   +%d 달빛" % moonEarn
	if newRec and tally_q() >= 2:
		sline += "   새 기록"
	text(sline, 240, 214, "#ffe27a", 1.3, "center")
	if not win:
		keyline(deadTip.replace("SPACE를", "[SPACE]를").replace("C 박자", "[C] 박자").replace("L을", "[L]을").replace("E로", "[E]로").replace("B 도감", "[B] 도감"), 248, 230, "#9fe8ff", .85, "center")
	if vt - endAt > 1.1:
		keyline("눌러서 다시 달리기" if touch else "[J] 다시 달리기    [T] 수련    [Q] 처음 화면", 240, 242 if win else 248, "#d9d2e6", .95, "center")
	X.alpha = 1

## 수련 화면(12/30): 쓰러진 뒤에도 남는 영구 강화
func draw_train() -> void:
	box(0, 0, W, H, "rgba(6,4,14,.84)")
	text("수련", 240, 34, "#f4ecd8", 1.8, "center")
	text("쓰러진 뒤에도 남는 강화", 240, 52, "#b8b0c8", .88, "center")
	text("달빛 %d" % moon, 424, 42, "#c9b6ff", 1.1, "right")
	for i in range(Core.TRAIN.size()):
		var tr: Dictionary = Core.TRAIN[i]
		var lv: int = clampi(int(train.get(tr.id, 0)), 0, 5)
		var y := 68.0 + i * 29.0
		var on := i == trainSel
		box(54, y, 372, 24, "rgba(32,26,56,.92)" if on else "rgba(16,13,30,.78)")
		if on:
			frame(54, y, 372, 24, "#ffe27a", 1.2)
		text(tr.name, 66, y + 16, "#ffe27a" if on else "#f4ecd8", 1.0)
		text(tr.desc, 114, y + 16, "#d9d2e6" if on else "#9b93ad", .88)
		for p in range(5):
			box(282 + p * 12, y + 8, 8, 8, "#ffe27a" if p < lv else "#332a48")
		if lv >= 5:
			text("최대", 416, y + 16, "#9dffb0", .9, "right")
		else:
			var cost: int = Core.TRAIN_COST[lv]
			text("달빛 %d" % cost, 416, y + 16, "#c9b6ff" if moon >= cost else "#7a728c", .9, "right")
	if vt - trainMsgT < 1.8 and trainMsg != "":
		text(trainMsg, 240, 228, "#ffcf8a", .9, "center")
	keyline("[W] [S] 고르기   [J] 올리기   [R] 되돌리기   [ESC] 처음 화면", 240, 250, "#d9d2e6", .88, "center")
