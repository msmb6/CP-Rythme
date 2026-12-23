## 달 베는 가락 — Godot 판. 원본 달베는가락_쿠노이치_v4.html 의 화면·흐름을 그대로 옮겼다.
## 세계는 320x180 좌표를 640x360 SubViewport에, 글자와 악보는 480x270 좌표를 960x540 화면(S=2)에 그린다.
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
	"hero": {"w": 153, "h": 102, "ax": 44, "ay": 100, "top": 55, "an": {"idle": [0, 8], "run": [1, 8], "atk1": [2, 6], "atk2": [3, 6], "jump": [4, 2], "hit": [5, 4], "death": [6, 6]}, "sw": 306, "sh": 204},
	"goblin": {"w": 88, "h": 46, "ax": 43, "ay": 46, "top": 36, "an": {"idle": [0, 4], "run": [1, 8], "atk": [2, 8], "hit": [3, 4], "death": [4, 4]}},
	"eye": {"w": 56, "h": 41, "ax": 27, "ay": 32, "top": 31, "an": {"idle": [0, 8], "run": [1, 8], "atk": [2, 8], "hit": [3, 4], "death": [4, 4]}},
	"skull": {"w": 98, "h": 59, "ax": 32, "ay": 57, "top": 51, "an": {"idle": [0, 4], "run": [1, 4], "atk": [2, 8], "hit": [3, 4], "death": [4, 4], "guard": [5, 4]}},
	"shroom": {"w": 71, "h": 45, "ax": 31, "ay": 45, "top": 37, "an": {"idle": [0, 4], "run": [1, 8], "atk": [2, 8], "hit": [3, 4], "death": [4, 4]}},
	"spear": {"w": 88, "h": 66, "ax": 39, "ay": 66, "top": 42, "an": {"idle": [0, 8], "run": [1, 8], "atk": [2, 5], "hit": [3, 3], "death": [4, 8]}},
	"ronin": {"w": 132, "h": 78, "ax": 81, "ay": 77, "top": 45, "an": {"idle": [0, 10], "run": [1, 8], "atk": [2, 7], "atk2": [3, 7], "hit": [4, 3], "death": [5, 7]}},
	"king": {"w": 143, "h": 68, "ax": 63, "ay": 68, "top": 54, "an": {"idle": [0, 8], "run": [1, 8], "atk": [2, 4], "atk2": [3, 4], "hit": [4, 4], "death": [5, 6]}},
	"sorcerer": {"w": 169, "h": 154, "ax": 62, "ay": 141, "top": 95, "an": {"idle": [0, 8], "run": [1, 8], "atk": [2, 8], "atk2": [3, 8], "hit": [4, 3], "death": [5, 7]}},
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
var DYE: ShaderMaterial
var SAT: ShaderMaterial
var IMPACT: ShaderMaterial
var font: Font
var cfg := ConfigFile.new()

var mode := "load"
var prog := 0.0
var g = null
var vt := 0.0
var freeze := 0.0
var trauma := 0.0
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
var fmsg = null
var hits: Array = []
var learned: Array = []
var cal := 0.0
var picks := 1
var guide := true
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
	var num := [TYPE_INT, TYPE_FLOAT]
	if typeof(v) != typeof(d):
		if typeof(d) in num and typeof(v) in num:
			return type_convert(v, typeof(d))
		return d
	return v

func sset(k: String, v) -> void:
	cfg.set_value("cp", k, v)
	cfg.save("user://save.cfg")

var ready_ms := 0.0

func _ready() -> void:
	var t0 := Time.get_ticks_usec()
	_setup()
	ready_ms = (Time.get_ticks_usec() - t0) / 1000.0

func _setup() -> void:
	get_tree().auto_accept_quit = false # 창을 닫으면 quit_clean()으로 끝낸다
	if cfg.load("user://save.cfg") != OK:
		cfg = ConfigFile.new() # 깨진 저장 파일은 무시하고 새로 시작 (파일은 다음 저장 때 덮어쓴다)
	get_window().min_size = Vector2i(480, 270) # 이보다 작으면 글자를 읽을 수 없다
	easy = sget("easy", false)
	deepMax = clampi(sget("deep", 0), 0, 9)
	depth = clampi(sget("depth", 0), 0, deepMax)
	shakeOn = sget("shake", true)
	cal = clampf(sget("cal", 0.0), -.2, .2)
	guide = sget("guide", true)
	if sget("full", false) and not OS.get_cmdline_user_args().has("bot"):
		set_full.call_deferred(true)
	for f in DirAccess.get_files_at("res://art"):
		if f.ends_with(".png"):
			I[f.get_basename()] = load("res://art/" + f)
	if I.is_empty():
		for f in ResourceLoader.list_directory("res://art"):
			if f.ends_with(".png"):
				I[f.get_basename()] = load("res://art/" + f)
	font = load("res://font/Galmuri.ttf")
	# Galmuri는 게임에서 쓰는 글자만 담긴 작은 파일이다. 없는 글자는 시스템 글꼴로 그린다
	var sysf := SystemFont.new()
	sysf.font_names = PackedStringArray(["Malgun Gothic", "Apple SD Gothic Neo", "Noto Sans CJK KR", "NanumGothic", "Noto Sans KR", "Noto Serif CJK KR", "sans-serif"])
	font.fallbacks = [sysf]
	TINT = _mat("res://shaders/tint.gdshader")
	DYE = _mat("res://shaders/dye.gdshader")
	SAT = _mat("res://shaders/sat.gdshader")
	IMPACT = _mat("res://shaders/impact.gdshader")
	wvp = SubViewport.new()
	wvp.size = Vector2i(640, 360)
	wvp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	wvp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(wvp)
	wnode = Node2D.new()
	wvp.add_child(wnode)
	w = Gfx.new(wnode.get_canvas_item(), font)
	X = Gfx.new(get_canvas_item(), font)
	snd = Sound.new()
	add_child(snd)
	bot = OS.get_cmdline_user_args().has("bot")
	if OS.get_cmdline_user_args().has("fixed"):
		seed(12345) # 화면 회귀 시험: 난수도 고정
	if bot: # 시험용 자동 연주 (tests/testbot.gd)
		var tb: Node = load("res://tests/testbot.gd").new()
		tb.m = self
		add_child(tb)

func _exit_tree() -> void:
	X.free_all()
	w.free_all()

func _mat(p: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(p)
	return m

static func cl(x: float, a := 0.0, b := 1.0) -> float:
	return maxf(a, minf(b, x))

static func ez(x: float) -> float:
	return 1 - pow(1 - cl(x), 3)

static func rnd(a: float, b: float) -> float:
	return a + randf() * (b - a)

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
func spr(ctx: Gfx, c: String, an: String, f: float, x: float, y: float, flip: bool, o := {}) -> void:
	var m: Dictionary = MAN[c]
	var a: Array = m.an.get(an, m.an.idle)
	var n: int = a[1]
	var fi := clampi(int(floor(f)), 0, n - 1)
	ctx.use(o.get("mat"))
	ctx.save()
	ctx.translate(jr(x), jr(y))
	if flip:
		ctx.scale(-1, 1)
	if o.has("sy") and o.sy:
		ctx.scale(2 - o.sy, o.sy)
	if o.has("a"):
		ctx.alpha = o.a
	var sw: float = m.get("sw", m.w)
	var sh: float = m.get("sh", m.h)
	ctx.image(o.get("img", I[c]), fi * sw, (a[0] - o.get("row0", 0)) * sh, sw, sh, -m.ax, -m.ay, m.w, m.h, o.get("col", Color.WHITE))
	ctx.restore()

func tinted(c: String, col, a = null, sy = null) -> Dictionary:
	var o := {"img": I[c], "mat": TINT, "col": Gfx.C(col)}
	if a != null:
		o.a = a
	if sy != null:
		o.sy = sy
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

func puff(x: float, y: float, n: int, c, v := 60.0, gr := 120.0, life := .5, sz := 2.0) -> void:
	for i in range(n):
		if parts.size() >= 500:
			break
		var a := randf() * 6.28
		var s := v * (.3 + randf())
		parts.append({"x": x, "y": y, "vx": cos(a) * s, "vy": sin(a) * s - 20, "g": gr, "t": life * (.5 + randf()), "T": life, "c": c[i % c.size()] if c is Array else c, "s": sz * (.6 + randf() * .8)})

func cres(x: float, y: float, r: float, a0: float, a1: float, th: float, c, life := .18) -> void:
	slashes.append({"x": x, "y": y, "r": r, "a0": a0, "a1": a1, "th": th, "c": c, "t": 0.0, "T": life})

# ---------- 흐름
func new_run() -> void:
	g = Core.Game.new({"bpmOf": func(m): return Sound.BPM[m], "easy": easy, "depth": depth})
	parts = []
	slices = []
	slashes = []
	ghosts = []
	nums = []
	cut = null
	rowA = {}
	foeX = {}
	flawN = 0
	seen = {}
	hits = []
	lvl = 0
	ink = null
	split = -9
	ultN = null
	snd.ult_out()
	hero = {"x": HX - 40, "an": "run", "t": -9.0, "alt": 0, "fx": null, "y": 0.0, "el": null}
	start_stage(0)

func start_stage(i: int) -> void:
	var m: String = Core.STAGES[i].music
	mode = "play"
	snd.muffle(false)
	var t: float
	if snd.cur == null or snd.cur.name != m or i == 0:
		snd.play(m)
		t = 0
	else:
		var b := bt() * 4
		t = ceil((st() + .1) / b) * b
	g.start_stage(i, t)
	snd.level(g.level())
	foeX = {}
	banner = null
	if Core.STAGES[i].waves.size() >= 2:
		banner = {"a": Core.STAGES[i].name, "b": "%d / 6" % (i + 1), "t": vt, "T": 2.2}

func say(s: String, c := "#fff") -> void:
	fmsg = {"s": s, "c": c, "t": vt}

func handle() -> void:
	for e in g.drain():
		match e.type:
			"note":
				snd.note(e.key, e.e, e.g)
				judge = {"g": e.g, "dt": e.dt, "t": vt, "k": e.key}
				hits.append({"dt": e.dt, "t": vt, "g": e.g})
				if hits.size() > 12:
					hits.pop_front()
				hero.t = vt
				hero.an = "atk2" if hero.alt % 2 else "atk1"
				hero.alt += 1
				hero.fx = null
				var ec = KC[e.el] if e.el != null else KC.K if e.key == "K" else "#ffd9df"
				var col = ec
				var hv: bool = e.key == "K"
				hero.an = "atk1" if hv else "atk2"
				hero.el = e.el
				if Core.ELEM.has(e.key):
					puff(hero.x + 14, GY - 26, 12, [ec, "#fff"], 70, -60, .5)
				if e.g != "off":
					snd.elem(e.el, e.e, 1.0 if Core.ELEM.has(e.key) else .5)
				if e.g != "off":
					ghosts.append({"x": hero.x, "an": hero.an, "f": 4, "t": .32 if hv else .2, "c": ec})
					hero.x += 10 if e.hit != null else 18
					speed = 2.2
					if e.hit != null:
						trauma = maxf(trauma, .36 if hv else .15)
						freeze = maxf(freeze, (.03 if e.g == "perfect" else .016) + (.025 if hv else 0.0))
					var fx: float = foeX.get(e.hit.id, 200.0) if e.hit != null else hero.x + 70
					puff(fx - 6, GY - 26, 8 if e.g == "perfect" else 4, [col, "#fff"], 90, 160, .35)
				else:
					hero.an = "hit"
			"finish":
				var s: Dictionary = Core.SONGS[e.id]
				snd.finish(e.e, e.pw, e.flawless)
				dim = 1
				var f: Array = g.here(e.t)
				var xs: Array = f.map(func(q): return foeX.get(q.id, 200.0))
				hero.fx = {"k": "ink" if s.has("rare") else s.fx, "e": e.e, "x0": hero.x, "xa": xs.min() if xs.size() else 190.0, "xb": xs.max() if xs.size() else 230.0, "n": s.hits.size()}
				if s.fx == "moon" or s.fx == "bolt":
					for q in f:
						if not q.d.has("boss"):
							q.lv = -190.0 if s.fx == "moon" else -90.0
				if s.has("rare"):
					ink = {"e": e.e, "n": 5}
				if e.id == "draw" and e.flawless:
					seen.draw = vt
				rowA[e.id] = {"win": vt}
				trauma = maxf(trauma, .35)
				fmsg = {"s": s.name, "c": KC[e.el] if e.el != null else "#ffd9df", "t": vt, "big": 1, "fl": e.flawless, "ch": e.chain}
				if e.flawless:
					flawN += 1
				if not seen.has("cut") or (e.flawless and flawN % 3 == 0) or s.has("rare"):
					seen.cut = 1
					cut = {"im": ("cut_" + e.el) if (e.el != null and Core.ELEM.has(e.el)) else "cut%d" % (1 + g.st.songs % 4), "t": vt, "T": bt() * 1.5, "c": KC[e.el] if e.el != null else "#ff5b6b", "name": s.name}
				if s.fx == "heal" or s.has("heal"):
					puff(hero.x, GY - 20, 18, ["#9dffb0", "#eafff0"], 40, -60, .8)
			"blow":
				snd.blow(e.q.at, e.q.i, e.q.n)
				var L: bool = e.q.i == e.q.n - 1
				freeze = maxf(freeze, .06 if L else .03)
				trauma = maxf(trauma, .5 if L else .3)
				flash = .35 if L else .15
				var f0 = e.tg[0] if e.tg.size() else null
				var x: float = foeX.get(f0.id, 210.0) if f0 != null else 220.0
				fx_blow(e.fx, x, e.q.i, L, e.tg, e.q.el)
			"dmg":
				var x: float = foeX.get(e.f.id, 210.0) + rnd(-8, 8)
				var big: bool = e.src == "fin"
				var c = KC[e.el] if e.weak else "#ffe27a" if e.src == "parry" else "#ff9b4a" if e.src == "burn" else "#fff" if big else "#cfd3e6"
				nums.append({"x": x, "y": GY - MAN[e.f.k].top - 6 - (26 if e.f.d.has("air") else 0) + rnd(-5, 5), "s": maxi(1, int(jr(e.d))), "t": 0.0, "c": c, "big": big or e.weak, "wk": e.weak and big})
				if e.weak and big and vt - seen.get("wk", 0.0) > .3:
					seen.wk = vt
					snd.weak(e.t)
					puff(x, GY - 30, 14, [KC[e.el], "#fff"], 150, 120, .5)
				if nums.size() > 24:
					nums.pop_front()
			"ult":
				snd.ult_in()
				cut = {"im": "cut%d" % (1 + randi() % 4), "t": vt, "T": bt() * .8, "c": "#ffe27a", "name": "필살"}
				trauma = .5
				flash = .4
				slashes = []
				hero.fx = null
				ink = null
			"ultkey":
				snd.ult_key(e.key, snd.time(), e.n)
				trauma = minf(.55, maxf(trauma, .12) + .05)
				hero.el = null
				if Core.ELEM.has(e.key) or e.key == "K":
					hero.el = e.key
				hero.an = "atk1" if e.key == "K" else "atk2"
				hero.t = vt
				puff(200 + rnd(-60, 60), GY - 34 + rnd(-24, 24), 5, [KC[e.key], "#fff"], 110, 60, .5)
			"ultfin":
				var U: Dictionary = Core.ULT[e.kind]
				var k: Dictionary = sget("ult", {})
				var nw: bool = not k.has(e.kind)
				k[e.kind] = k.get(e.kind, 0) + 1
				sset("ult", k)
				ultN = {"s": U.name, "how": U.how, "t": vt, "nw": nw, "c": KC.get(e.kind, "#15101c" if e.kind == "void" else "#fff"), "n": k.size(), "dark": e.kind == "void"}
			"ulthit":
				snd.ult_hit(e.e, e.last, e.kind)
				trauma = 1.0 if e.last else .45
				freeze = .12 if e.last else .025
				if e.last:
					impact = .07
					flash = .5
					split = vt if e.kind == "issen" else -9.0
			"ultend":
				snd.ult_out()
				dim = 0
			"whiff":
				hero.an = "atk2"
				hero.t = vt - .09
				say("헛손질", "#8a8498")
			"parry":
				parT = vt
				snd.parry(e.e)
				say("완벽한 쳐내기!" if e.p else "쳐내기!", "#fff" if e.p else "#ffe27a")
				judge = {"g": "perfect" if e.p else "great", "dt": e.dt, "t": vt}
				hero.an = "atk2"
				hero.t = vt
				hero.fx = null
				if e.p:
					cres(hero.x + 20, GY - 28, 26, -1.6, 1.6, 8, "#fff", .2)
				flash = .4 if e.p else .2
				freeze = maxf(freeze, .05)
				trauma = maxf(trauma, .3)
				puff(hero.x + 34, GY - 30, 16, ["#fff", "#ffe27a", "#ffb347"], 150, 200, .4)
			"dull":
				dulls.append(vt)
				dulls = dulls.filter(func(q): return vt - q < 1.5)
				hero.an = "hit"
				hero.t = vt
				if dulls.size() > 4:
					mashT = vt
			"ward":
				snd.parry(e.s.T)
				say("반향벽!", "#7dea8c")
				puff(hero.x + 24, GY - 26, 16, ["#7dea8c", "#fff"], 110, 80, .5)
			"cue":
				snd.cue(e.at, e.s.slot)
				e.s.foe.cueT = vt
			"rage":
				say("격노! 쉬지 않고 몰아친다", "#ff5b6b")
				e.foe.sh = vt
				trauma = .7
				snd.hurt()
			"guard":
				puff(foeX.get(e.f.id, 200.0) - 10, GY - 26, 14, ["#c9d2e8", "#8b93ad"], 140, 260, .6)
				say("방패 파괴", "#c9d2e8")
			"shift":
				snd.ui(2)
				e.foe.sh = vt
			"cancel":
				e.s.cx = vt
			"hurt":
				snd.hurt()
				hurtT = vt
				trauma = .8
				hero.an = "hit"
				hero.t = vt
				hero.x -= 22
				puff(hero.x, GY - 24, 14, ["#ff4058", "#ff8a8a"], 110, 220, .5)
			"break":
				if e.why == "wrong" or e.why == "late":
					judge = {"g": "late" if e.why == "late" else "wrong", "t": vt, "dt": 0.0}
			"kill":
				kill(e)
			"posture":
				impact = .08
				say("자세 붕괴! 몰아쳐라", "#ffd75e")
				snd.finish(e.t, 2, true)
				flash = .6
				trauma = .7
				cut = {"im": "cut2", "t": vt, "T": bt() * 2, "c": "#ffd75e", "name": "기회!"}
			"wave":
				if e.boss != null:
					cut = {"im": "p_" + e.boss, "t": vt, "T": bt() * 3.4, "c": "#6fb7ff" if e.boss == "king" else "#c77dff", "name": Core.FOE[e.boss].name, "boss": 1}
					trauma = .5
			"clear":
				if g.healed:
					puff(hero.x, GY - 20, 26, ["#9dffb0", "#eafff0"], 50, -70, 1)
				mode = "cleared"
				endAt = vt
				snd.muffle(true)
				say("베었다", "#ffd75e")
				sset("far", maxi(sget("far", 0), g.stage + 1))
			"dead":
				mode = "dead"
				endAt = vt
				snd.muffle(true)
				hero.an = "death"
				hero.t = vt

func fx_blow(k: String, x: float, i: int, L: bool, tg: Array, el) -> void:
	var y := GY - 28
	var c = KC[el] if el != null else "#ffb0c8" if k == "petal" else "#fff"
	if k == "ice":
		for f in tg:
			var fx: float = foeX.get(f.id, x)
			for j in range(7):
				slashes.append({"shard": 1, "x": fx - 18 + j * 6, "h": 12 + ((j * 7) % 5) * 6, "t": -j * .012, "T": .5, "c": "#74d8ff" if j % 2 else "#dff6ff"})
			f.ice = vt
	if k == "dash":
		slashes.append({"line": 1, "x": x - 120, "x2": x + 130, "y": y + 2, "t": 0.0, "T": .34, "c": c})
		for j in range(4):
			ghosts.append({"x": hero.x + j * (x + 50 - hero.x) / 4, "an": "run", "f": j * 2, "t": .14 + j * .05, "c": "#ff5b6b"})
		if seen.get("draw", -1.0) == vt:
			impact = .06
	elif k == "moon":
		cres(x - 10, y - 8, 38 + i * 7, .9 if i % 2 else -2.9, -2.9 if i % 2 else .9, 15, c, .3)
	elif k == "wind":
		for j in range(3):
			slashes.append({"line": 1, "x": x - 100 + j * 20, "x2": x + 110 + j * 25, "y": y - 18 + j * 17 + i * 3, "t": -j * .03, "T": .22, "c": c})
		for j in range(4):
			ghosts.append({"x": x - 60 + j * 36, "an": "run", "f": j * 2, "t": .1 + j * .04, "c": "#ffd75e", "flip": i % 2 == 1})
	elif k == "bolt":
		var arr: Array = tg if tg.size() else [null]
		for f in arr:
			slashes.append({"bolt": 1, "x": foeX.get(f.id, x) if f != null else x, "t": 0.0, "T": .28, "c": c, "seed": randf() * 99})
	elif k == "petal":
		cres(x + rnd(-10, 10), y + rnd(-12, 8), 26 + i * 5, rnd(-3, 3), rnd(-3, 3) + 2.4, 9, c, .22)
		puff(x, y, 10, ["#ffb0c8", "#ff7aa2", "#fff"], 90, 40, .9)
	else:
		cres(x - 6, y, 40, -2, 1.6, 14, c, .25)
	if k == "fire":
		for f in tg:
			puff(foeX.get(f.id, x), y, 14, ["#ff9b4a", "#ffd75e", "#ff4d2e"], 70, -80, .7)
	puff(x, y, 22 if L else 10, [c, "#fff"], 170 if L else 110, 180, .5)

func kill(e: Dictionary) -> void:
	var f: Dictionary = e.f
	var m: Dictionary = MAN[f.k]
	var x: float = foeX.get(f.id, 210.0)
	var y := GY - (26 if f.d.has("air") else 0)
	snd.kill()
	trauma = maxf(trauma, .5)
	freeze = maxf(freeze, .06)
	slices.append({"k": f.k, "weak": f.weak, "x": x - (m.w - m.ax), "y": y - m.ay, "cx": m.w - m.ax, "cy": m.ay - m.top * .5, "t": 0.0, "kk": rnd(-.5, .5) if true else .2, "boss": f.d.has("boss")})
	if slices[-1].kk == 0:
		slices[-1].kk = .2
	slashes.append({"line": 1, "x": x - 60, "x2": x + 60, "y": y - m.top * .5, "t": 0.0, "T": .2, "c": "#fff", "tilt": rnd(-18, 18)})
	puff(x, y - m.top * .5, 60 if f.d.has("boss") else 18, ["#b3203a", "#ff5b6b", "#5a0f22"], 130, 320, .8)
	if f.d.has("boss"):
		flash = .4
		impact = .09
		freeze = .14
		cut = {"im": "cut1", "t": vt, "T": bt() * 3, "c": "#ff5b6b", "name": "단죄"}

# ---------- 입력
func set_full(on: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)

var last_key := "" # 시험용: 마지막으로 들어온 키

func key(k: String, ts: int) -> void:
	last_key = k
	if k == "F11": # 전체 화면 (어느 화면에서나)
		var on := DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN
		set_full(on)
		sset("full", on)
		return
	if mode == "open":
		if snd.one_time() > .6:
			end_op()
		return
	if mode == "title" and k == "O" and opBuf:
		start_op()
		return
	if mode == "title":
		if k == "Enter" or k == " " or "WASDJK".contains(k):
			new_run()
		elif k == "E":
			easy = not easy
			sset("easy", easy)
			snd.ui(1)
		elif k == "N" and deepMax:
			depth = (depth + 1) % (deepMax + 1)
			sset("depth", depth)
			snd.ui(1)
		elif k == "C":
			mode = "calib"
			calib = []
			snd.play("road")
			snd.level(1)
		elif k == "G":
			guide = not guide
			sset("guide", guide)
			snd.ui(1)
		elif k == "V":
			shakeOn = not shakeOn
			sset("shake", shakeOn)
		return
	if mode == "calib":
		if k == "Escape" or k == "Enter":
			end_cal()
			return
		var t := snd.time(ts)
		var b := bt()
		var d := t - jr(t / b) * b
		calib.append(d)
		snd.ui(0)
		if calib.size() >= 16:
			end_cal()
		return
	if k == "Escape" or k == "P":
		if mode == "play" or paused:
			pause(not paused)
		return
	if paused:
		if k == "R":
			pause(false)
			new_run()
		elif k == "Q":
			pause(false)
			to_title()
		return
	if mode == "play" and k == " ":
		g.guard_key(snd.time(ts) - cal)
		handle()
		return
	if mode == "play" and k == "L":
		if not g.go_ult(snd.time(ts) - cal) and g.ult < 100:
			say("필살 게이지 %d%%" % int(floor(g.ult)), "#8a8498")
		handle()
		return
	if mode == "play" and k.length() == 1 and "WASDJK".contains(k):
		g.press(k, snd.time(ts) - cal)
		handle()
		return
	if mode == "up" and vt > upAt + .35:
		if k == "1" or k == "2" or k == "3":
			choose(int(k) - 1)
		elif k == "A" or k == "ArrowLeft":
			sel = (sel + 2) % 3
			snd.ui(0)
		elif k == "D" or k == "ArrowRight":
			sel = (sel + 1) % 3
			snd.ui(0)
		elif (k == "W" or k == "S") and not Core.FOE[Core.STAGES[g.stage + 1].waves[0][0]].has("boss"):
			g.dare = not g.dare
			snd.ui(2)
		elif k == "J" or k == "K" or k == "Enter" or k == " ":
			choose(sel)
		return
	if (mode == "dead" or mode == "win") and vt > endAt + 1.1:
		if k == "Q" or k == "Escape":
			to_title()
		elif k == "R" or k == "Enter" or k == "J" or k == " ":
			new_run()

func end_cal() -> void:
	var a: Array = calib.slice(3)
	a.sort()
	if a.size() >= 6:
		cal = cl(a[a.size() >> 1], -.2, .2)
		sset("cal", cal)
	to_title()

func to_title() -> void:
	mode = "title"
	snd.play("road")
	snd.level(2)
	snd.muffle(true)
	endAt = vt

func pause(p: bool) -> void:
	paused = p
	snd.pause(p)

func choose(i: int) -> void:
	if offers == null or i >= offers.size():
		return
	g.choose(offers[i])
	snd.ui(3)
	picks -= 1
	if picks > 0:
		offers = g.offers()
		sel = 1
		upAt = vt
		return
	offers = null
	start_stage(g.stage + 1)

func _keyname(e: InputEventKey) -> String:
	var c := e.physical_keycode
	if c >= KEY_A and c <= KEY_Z:
		return char(c)
	if c >= KEY_0 and c <= KEY_9:
		return char(c)
	match c:
		KEY_SPACE: return " "
		KEY_ESCAPE: return "Escape"
		KEY_ENTER, KEY_KP_ENTER: return "Enter"
		KEY_LEFT: return "ArrowLeft"
		KEY_RIGHT: return "ArrowRight"
		KEY_UP: return "ArrowUp"
		KEY_DOWN: return "ArrowDown"
		KEY_F11: return "F11"
	return ""

func _input(ev: InputEvent) -> void:
	var ts := Time.get_ticks_usec()
	if ev is InputEventKey:
		if not ev.pressed or ev.echo:
			return
		if ev.ctrl_pressed or ev.meta_pressed or ev.alt_pressed:
			return
		var k := _keyname(ev)
		get_viewport().set_input_as_handled()
		boot()
		if mode != "load" and k != "":
			key(k, ts)
	elif (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and ev.pressed):
		if ev is InputEventScreenTouch:
			touch = true
		elif ev is InputEventMouseButton and touch:
			return # 터치가 마우스로도 들어오는 경우
		boot()
		# canvas_items 늘이기에서는 입력 좌표가 창 픽셀이다. 캔버스 변환을 거꾸로 적용해 960x540 좌표로 바꾼다
		pointer(make_input_local(ev).position / S, ts)

func pointer(p: Vector2, ts: int) -> void:
	var x := p.x
	var y := p.y
	if mode == "load":
		return
	if mode == "open":
		key("Enter", ts)
		return
	if paused:
		pause(false)
		return
	if mode == "title":
		if y > 218 and y < 234:
			key("E" if x < 96 else "G" if x < 208 else "C" if x < 336 else "V", ts)
			return
		key("Enter", ts)
		return
	if mode == "calib":
		key("J", ts)
		return
	if mode == "up":
		if x > 390 and y > 242:
			key("W", ts)
			return
		for i in range(3):
			if x > 24 + i * 146 and x < 164 + i * 146 and y > 62 and y < 214:
				if sel == i or not touch:
					choose(i)
				else:
					sel = i
					snd.ui(0)
		return
	if mode == "play" and touch:
		for b in TB:
			var hit: bool = (absf(x - b[1]) < 50 and absf(y - b[2]) < 15) if b[0] == " " else Vector2(x - b[1], y - b[2]).length() < 19
			if hit:
				key(b[0], ts)
				return
		return
	if mode == "dead" or mode == "win":
		key("R", ts)

## 깨끗하게 끝내기: 소리를 먼저 멈추고 오디오 스레드가 정리할 두 프레임을 기다린 뒤 끝낸다
func quit_clean() -> void:
	snd.stop_all()
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_clean()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if mode == "play" and not paused and not bot:
			pause(true)

func boot() -> void:
	if booting or mode != "load":
		return
	booting = true
	snd.init(func(p): prog = p)
	opBuf = true
	start_op()

func start_op() -> void:
	film = 0
	if snd.cur != null:
		snd.set_mus(0, .05)
	snd.one("opening")
	mode = "open"

func start_ed() -> void:
	if mode != "win":
		return
	snd.set_mus(0, .3)
	snd.one("ending")
	film = 1
	mode = "open"

func end_op() -> void:
	if film:
		film = 0
		snd.one_stop()
		snd.set_mus(.78, .3)
		mode = "win"
		endAt = vt
		return
	snd.one_stop()
	if snd.cur != null:
		snd.set_mus(.78, .1)
	if snd.ready_ok:
		to_title()
		flash = 1
	else:
		mode = "load"

# ---------- 화면: 세계
func world(_dt: float, t: float) -> void:
	var bi: int = Core.STAGES[g.stage].bg if g != null else 0
	var b := bt() if snd.cur != null else .5
	var ph := fposmod(t / b, 1.0) if snd.cur != null else 0.0
	var beat := pow(1 - ph, 3)
	var lv: int = g.level() if g != null else 0
	var ult_on: bool = g != null and g.u != null
	w.set_transform(2, 0, 0, 2, 0, 0)
	w.alpha = 1
	if not ult_on:
		var bg: Texture2D = I["bg%d" % bi]
		w.image(bg, 0, 0, bg.get_width(), bg.get_height(), -jr(32 - 32 * cos(scroll * .0011)), -26, bg.get_width(), bg.get_height())
	w.set_transform(2, 0, 0, 2, -VX * 2, -VY * 2)
	var pal: Array = [["#0c2a3a", "#071722", "#04101a"], ["#3a1220", "#22091a", "#12060f"], ["#2a1a52", "#170f38", "#0c0822"], ["#1b3f42", "#0d2226", "#071517"], ["#14262c", "#0a1418", "#050b0e"], ["#22123f", "#120926", "#080414"]][bi]
	var kd: int = [0, 1, 2, 0, 3, 3][bi]
	# 가까운 층: 기둥·등롱은 박자에 맞춰 밝아진다
	if not ult_on:
		for i in range(9):
			var sp := 74.0
			var x := fposmod(i * sp - scroll * .35, 9 * sp) - 60
			var h := 34.0 + ((i * 37) % 5) * 9
			if kd == 3:
				w.fill_rect(x - 5, GY - h - 18, 13, h + 18, pal[0])
				w.fill_rect(x - 8, GY - h - 20, 19, 4, pal[0])
				w.fill_rect(x - 8, GY - 4, 19, 4, pal[0])
			elif bi == 3:
				for q in range(4):
					w.begin_path()
					w.move_to(x - 16 + q * 3, GY - q * 15)
					w.line_to(x + 3, GY - 26 - q * 15)
					w.line_to(x + 22 - q * 3, GY - q * 15)
					w.fill(pal[0])
			elif kd == 0:
				w.fill_rect(x, GY - h - 50, 4, h + 50, pal[0])
				w.fill_rect(x + 9, GY - h - 24, 3, h + 24, pal[0])
			elif kd == 1:
				w.fill_rect(x - 14, GY - h + 12, 34, h, pal[0])
				w.begin_path()
				w.move_to(x - 22, GY - h + 13)
				w.line_to(x + 3, GY - h - 4)
				w.line_to(x + 28, GY - h + 13)
				w.fill(pal[0])
			else:
				w.begin_path()
				w.ellipse(x, GY + 6, 46, 16 + (i % 3) * 8, 0, 0, 7)
				w.fill(pal[0])
	for i in range(5):
		var x := fposmod(i * 140 - scroll * .7, 700) - 60
		w.fill_rect(x - 1, GY - 44, 3, 46, pal[1])
		w.fill_rect(x - 8, GY - 46, 17, 3, pal[1])
		w.begin_path()
		w.arc(x + 1, GY - 35, 12 + beat * 5, 0, 7)
		w.fill(Gfx.rgba(255, 170 if bi % 3 == 2 else 190, 255 if bi % 3 == 2 else 110, .1 + beat * .22 + lv * .02))
		w.fill_rect(x - 3, GY - 41, 8, 10, "#f0c8ff" if bi % 3 == 2 else "#ffd98a")
		w.fill_rect(x - 3, GY - 42, 8, 2, "#b5432e")
		w.fill_rect(x - 3, GY - 32, 8, 2, "#b5432e")
	w.fill_rect(0, GY, W, H - GY, pal[1])
	w.fill_rect(0, GY, W, 2, ["#2f6a6a", "#8a3b2c", "#6a55b8", "#4b8580", "#a85a2c", "#b04dff"][bi])
	for i in range(40):
		var x := fposmod(i * 29 - scroll, 1160) - 60
		var c = pal[0] if i % 3 else pal[2]
		w.fill_rect(x, GY + 3 + (i * 7) % 9, 12 + (i % 4) * 5, 1, c)
		if bi == 0 and i % 2:
			w.fill_rect(x, GY - 4, 1, 4, c)
	if tone > .02 and not ult_on:
		w.save()
		w.set_transform(2, 0, 0, 2, 0, 0)
		w.backbuffer_item(SAT, Rect2(0, 0, 640, 360))
		w.fill_rect(0, 0, 320, 180, Color(1, 1, 1, tone))
		w.use(null)
		w.restore()
	if ult_on and mode != "up":
		UltFX.back(w, g.u, t, b, VX, VY, GY)
	elif ink != null:
		var u: float = (t - ink.e) / b
		if u > 2.6:
			ink = null
		else:
			w.save()
			w.set_transform(2, 0, 0, 2, 0, 0)
			w.fill_rect(0, 0, 320, 180, "#0a070f")
			w.begin_path()
			w.arc(170, 74, 20 + u * 16, 0, 7)
			w.fill("#f4ecd8")
			w.fill_rect(0, 145, 320, 1, "#b3203a")
			w.restore()
	elif dim > 0:
		w.fill_rect(0, 0, W, H, Color(6 / 255.0, 3 / 255.0, 16 / 255.0, dim * .55))
	if lv >= 3:
		var lc := Color(1, 220 / 255.0, 140 / 255.0, .1 + .12 * beat)
		for i in range(12):
			var y := fmod(i * 53 + floor(vt * 20) * 31, 190.0)
			var x := fmod(i * 97 - vt * 900, 600.0)
			w.begin_path()
			w.move_to(fposmod(x + 600, 600) - 60, y)
			w.line_to(fposmod(x + 600, 600) + lv * 18, y)
			w.stroke(lc, 1)

# ---------- 화면: 배우들
func actors(dt: float, t: float) -> void:
	var b := bt()
	if g != null:
		var al: Array = g.foes.filter(func(f): return f.hp > 0)
		var cx := 184.0
		for i in range(al.size()):
			var f: Dictionary = al[i]
			var boss: bool = f.d.has("boss")
			var tx := (232.0 if f.k == "sorcerer" else 206.0) if boss else cx
			cx += 34 if f.k == "eye" else 42
			var x = foeX.get(f.id)
			var k := cl((t - f.born) / (f.arrive - f.born))
			if k < 1:
				x = tx + (1 - ez(k)) * 320
			else:
				x = tx if x == null else x + (tx - x) * minf(1, dt * 9)
			if g.u != null and g.u.kind == "W" and t < g.u.fin + b * 2.5:
				f.ly = f.get("ly", 0.0) + (-46 - f.get("ly", 0.0)) * dt * 4
				f.lv = 0.0
			elif f.get("lv", 0.0) or f.get("ly", 0.0) < 0:
				f.ly = f.get("ly", 0.0) + f.get("lv", 0.0) * dt
				f.lv = f.get("lv", 0.0) + 620 * dt
				if f.ly >= 0:
					f.ly = 0.0
					f.lv = 0.0
			var since: float = vt - f.get("hx", -9.0)
			if f.hitT != f.get("_h", null):
				f._h = f.hitT
				f.hx = vt
				x += 3 if boss else 7
			foeX[f.id] = x
			var nx = null
			for s in g.strikes:
				if s.done == null and is_same(s.foe, f) and s.T - t < b * 1.2:
					nx = s
					break
			if nx == null:
				for s in g.strikes:
					if is_same(s.foe, f) and (s.done == "hit" or s.done == "parry") and t - s.T < .25:
						nx = s
						break
			var man: Dictionary = MAN[f.k]
			var ni: int = man.an.idle[1]
			var fan := "idle"
			var ffr := fposmod(fmod(t / b * (ni / 2.0), ni) + 99, ni)
			var dx := 0.0
			var A := "atk2" if f.get("alt", false) else "atk"
			var an2 := A if man.an.has(A) else "atk"
			var n: int = man.an[an2][1]
			var hf: float = {"spear": 3, "ronin": 2 if an2 == "atk2" else 4, "goblin": 6, "eye": 6, "skull": 6, "shroom": 6, "king": 2, "sorcerer": 4}[f.k]
			if g.break_until > t and boss:
				fan = "hit"
				ffr = 1
			elif nx != null:
				var d: float = nx.T - t
				fan = an2
				if d > 0:
					var p := 1 - d / (b * 1.2)
					ffr = p * hf * .98
					dx = p * 8 if p < .8 else 8 - (p - .8) / .2 * 34
				else:
					ffr = hf + minf(n - hf - 1, -d * 14)
					dx = -26 * maxf(0, 1 + d * 4)
				if d < -.2:
					f.alt = randf() < .5
			elif k < 1:
				fan = "run"
				ffr = fmod(t / b * 4, man.an.run[1])
			elif since < .14:
				fan = "hit"
				ffr = since * 14
			elif f.guard:
				fan = "guard"
			var y: float = GY + f.get("ly", 0.0) - ((26 + sin(t / b * 3.14) * 4) if f.d.has("air") else 0.0) + (-absf(sin(t / b * 3.14)) * 10 if (k < 1 and f.k == "shroom") else 0.0)
			var sy := 1 - pow(1 - fposmod(t / b, 1.0), 3) * .05
			w.use(null)
			w.begin_path()
			w.ellipse(x + dx, GY + 2, 24 if f.k == "sorcerer" else 13, 3, 0, 0, 7)
			w.fill(Color(0, 0, 0, .35))
			for q in range(2):
				spr(w, f.k, fan, ffr, x + dx + (1 if q else -1), y, true, tinted(f.k, KC[f.weak], .7 if boss else .4, sy))
			spr(w, f.k, fan, ffr, x + dx, y, true, dyed(f.k, f.weak, sy))
			if f.has("sh") and vt - f.sh < .35:
				spr(w, f.k, fan, ffr, x + dx, y, true, tinted(f.k, KC[f.weak], 1 - (vt - f.sh) / .35, sy))
			if since < .07:
				spr(w, f.k, fan, ffr, x + dx, y, true, tinted(f.k, "#fff", .85, sy))
			if f.has("ice") and vt - f.ice < .6:
				spr(w, f.k, fan, ffr, x + dx, y, true, tinted(f.k, "#74d8ff", .6 * (1 - (vt - f.ice) / .6), sy))
			if f.burn > 0 and randf() < .4:
				puff(x + rnd(-8, 8), y - rnd(5, 30), 1, ["#ff9b4a", "#ffd75e"], 20, -90, .5)
			f.px = x + dx
			f.py = y
	for q in ghosts:
		spr(w, "hero", q.an, q.f, q.x, GY + q.get("y", hero.y), q.get("flip", false), tinted("hero", q.c, cl(q.t * 2.4, 0, .6)))
	w.use(null)
	var an := "run"
	var fr := fposmod(t / b * 4, 8)
	var a: float = vt - hero.t
	if mode == "dead" or (mode == "play" and g != null and g.state == "dead"):
		an = "death"
		fr = minf(5, a * 8)
	elif hero.an == "hit" and a < .26:
		an = "hit"
		fr = a * 14
	elif a < .2 and hero.an.begins_with("atk"):
		an = hero.an
		fr = 4 if a < .085 else 5
	elif mode == "up" or (mode == "cleared" and vt - endAt > .8):
		an = "idle"
	var hx: float = hero.x
	var hy: float = GY + hero.y
	var fl := false
	var hid := false
	var F = hero.fx
	var U = null
	if g != null and g.u != null:
		var xs: Array = []
		for f in g.foes:
			if f.hp > 0 or vt - f.get("hx", 0.0) < 2:
				xs.append(foeX.get(f.id, 200.0))
		var xa: float = xs.min() if xs.size() else 180.0
		var xb: float = xs.max() if xs.size() else 230.0
		if g.u.kind != null:
			U = UltFX.finale(w, g.u, t, b, GY, xa, xb, puff)
		else:
			UltFX.scribble(w, g.u, t, vt, GY, (xa + xb) / 2)
			if g.u.keys.size() and vt - hero.t < .2:
				var n: int = g.u.keys.size()
				hx = (xa - 40 if n % 2 else xb + 40) + ((n * 37) % 30)
				hy = GY - ((n * 53) % 40)
				fl = n % 2 == 0
				an = hero.an
				fr = 4 if vt - hero.t < .08 else 5
			else:
				hx = xa - 56
				an = "idle"
				fr = fmod(t / b * 4, 8)
		if U != null:
			hx = U.x
			hy = U.y
			an = U.an
			fr = U.f
			fl = U.get("flip", false)
			hid = U.get("hide", false)
	if F != null and mode != "dead" and U == null:
		var u: float = (t - F.e) / b # 안무: u는 마무리 뒤로 흐른 박 수
		var back: float = 1.0 if F.k == "dash" else 1.15 if F.k == "moon" else 3.1 if F.k == "ink" else .5 + F.n * .5
		if u > back + .35:
			hero.fx = null
		elif u > back:
			var k := ez((u - back) / .35)
			hx = F.get("lx", hx) + (hero.x - F.get("lx", hx)) * k
			hy = F.get("ly2", hy) + (GY - F.get("ly2", hy)) * k
			fl = false
			an = "run"
		else:
			if F.k == "dash":
				hx = F.xb + 46
				an = "atk1" if u < .18 else "idle"
				fr = 5.0 if u < .18 else fmod(t / b * 4, 8)
			elif F.k == "moon":
				var k := cl(u / 1.1)
				hx = F.x0 + (F.xa - 20 - F.x0) * ez(k * 2)
				hy = GY - sin(k * 3.14) * 54
				an = "atk2" if u < .25 else "atk1" if u > .85 else "jump"
				fr = (1 if k > .5 else 0) if an == "jump" else 4 + (1 if fmod(u, .25) > .12 else 0)
			elif F.k == "wind":
				var i := int(floor(u * 2 + 1e-3))
				var k := ez(fmod(u * 2, 1) * 2.6)
				var a0: float = F.xa - 44
				var b0: float = F.xb + 48
				fl = i % 2 == 1
				hx = b0 + (a0 - b0) * k if fl else (a0 if i else F.x0) + (b0 - (a0 if i else F.x0)) * k
				an = "run" if k < .8 else "atk1"
				fr = k * 8 if k < .8 else 5.0
			elif F.k == "petal":
				hid = u < F.n * .5 - .1
				hx = F.xb + 40
				an = "atk2"
				fr = 5
			elif F.k == "bolt":
				hx = F.x0
				hy = GY - 18 * sin(cl(u) * 3.14)
				an = "atk2"
				fr = 2
			elif F.k == "fire":
				hx = F.xa - 34
				an = "atk1"
				fr = 4 if u < .2 else 5
			elif F.k == "ink":
				var i := int(floor(u * 2 + 1e-3))
				var k := ez(fmod(u * 2, 1) * 3)
				var P: Array = [F.x0, F.xb + 50, F.xa - 50, F.xb + 60, F.xa - 40, F.xb + 54, F.xb + 54, F.xb + 54]
				hx = P[mini(i, 6)] + (P[mini(i + 1, 7)] - P[mini(i, 6)]) * k
				hy = GY - ((44 * (1 - k) + 8) if (i % 2 and i < 5) else (44 * k if i < 4 else 0.0))
				fl = i % 2 == 1
				an = ("atk" + str(1 + i % 2)) if i < 5 else "idle"
				fr = 4 if k < .5 else 5
			var pxv: float = F.get("px", hx)
			if absf(hx - pxv) > 9:
				ghosts.append({"x": (hx + pxv) / 2, "y": hy - GY, "an": an, "f": fr, "t": .16, "c": "#ff5b6b", "flip": fl})
			F.px = hx
			F.lx = hx
			F.ly2 = hy
	w.begin_path()
	w.ellipse(hx, GY + 2, 14, 3, 0, 0, 7)
	w.fill(Color(0, 0, 0, .4))
	if g != null and g.shield:
		w.alpha = .6 + .3 * sin(vt * 6)
		w.begin_path()
		w.arc(hx + 2, hy - 24, 30, 0, 7)
		w.stroke("#9dffb0", 1)
		w.alpha = 1
	if not hid:
		if g != null and g.level() >= 4:
			spr(w, "hero", an, fr, hx, hy - 1, fl, tinted("hero", "#ffcf5e", .8, 1.05))
		if g != null and g.phrase != null and g.phrase.el != null:
			for q in [-1, 1]:
				spr(w, "hero", an, fr, hx + q, hy, fl, tinted("hero", KC[g.phrase.el], .7))
		if an.begins_with("atk"):
			var el = hero.el
			if g != null and g.u != null and g.u.kind != null:
				el = g.u.kind if g.u.kind.length() == 1 else null
			var T := hero_img(el)
			# 궤적 시트는 공격 두 줄(2·3줄)만 남겨 메모리를 줄였다 → row0 = 2
			spr(w, "hero", an, fr, hx, hy, fl, {"img": T, "a": TRAIL_BACK, "row0": 2})
			spr(w, "hero", an, fr, hx, hy, fl, {"img": I.hero_b})
			if an == "atk2":
				spr(w, "hero", an, fr, hx, hy, fl, {"img": T, "a": TRAIL_OVER, "row0": 2})
		else:
			spr(w, "hero", an, fr, hx, hy, fl, {"img": I.hero})
		if vt - hurtT < .1:
			spr(w, "hero", an, fr, hx, hy, fl, tinted("hero", "#ff4058", .8))
	# 베인 적: 반으로 갈라져 떨어진다
	for s in slices:
		var m: Dictionary = MAN[s.k]
		var k: float = s.t
		var ha: Array = m.an.hit
		w.use(DYE)
		for h in range(2):
			w.save()
			w.alpha = cl(2.2 - k * 2.4)
			w.translate(s.x + (-1 if h else 1) * k * 34 + k * 20, s.y + (k * k * 40 if h else -sin(minf(1, k * 1.6) * 2.6) * 16 + k * k * 70))
			w.translate(s.cx, s.cy)
			w.rotate((-1 if h else 1) * k * .7 * (.4 if s.boss else 1.0))
			var y0: float = s.kk * 80
			var poly := PackedVector2Array([Vector2(-120, -y0), Vector2(120, y0), Vector2(120, 200), Vector2(-120, 200)]) if h else PackedVector2Array([Vector2(-120, -y0), Vector2(120, y0), Vector2(120, -200), Vector2(-120, -200)])
			w.image_clip(I[s.k], poly, Rect2(-s.cx, -s.cy, m.w, m.h), Rect2(0, ha[0] * m.h, m.w, m.h), Gfx.C(KC[s.weak]), true)
			w.restore()
		w.use(null)
	for s in slashes:
		if s.t < 0:
			continue
		var k: float = s.t / s.T
		var r := 1 - k
		w.alpha = cl(r * 1.5)
		if s.has("shard"):
			var hh: float = s.h * ez(k * 5) * (1 - (k - .6) * 2 if k > .6 else 1.0)
			w.begin_path()
			w.move_to(s.x - 3, GY + 1)
			w.line_to(s.x + 1, GY - hh)
			w.line_to(s.x + 4, GY + 1)
			w.fill(s.c)
		elif s.has("line"):
			var hh := maxf(.6, 7 * r * r)
			var aa := ez(k * 2.5)
			var x1: float = s.x + (s.x2 - s.x) * maxf(0, k * 1.2 - .3)
			var x2: float = s.x + (s.x2 - s.x) * aa
			var tl: float = s.get("tilt", 0.0)
			w.begin_path()
			w.move_to(x1, s.y - tl)
			w.line_to((x1 + x2) / 2, s.y - hh)
			w.line_to(x2, s.y + tl)
			w.line_to((x1 + x2) / 2, s.y + hh)
			w.fill(s.c)
		elif s.has("bolt"):
			w.begin_path()
			var y := 0.0
			var x: float = s.x
			w.move_to(x, 0)
			var i := 0
			while y < GY:
				y += 18
				x = s.x + sin(s.seed + i * 7.3) * 11
				w.line_to(x, y)
				i += 1
			w.stroke(s.c, 1 + r * 4)
			w.fill_rect(s.x - 18 * r, GY - 2, 36 * r, 3, s.c)
		else:
			var a1: float = s.a0 + (s.a1 - s.a0) * ez(k * 3)
			w.begin_path()
			w.arc(s.x, s.y, s.r, s.a0, a1, s.a1 < s.a0)
			w.arc(s.x - s.th * .35, s.y, maxf(1, s.r - s.th * r), a1, s.a0, s.a1 > s.a0)
			w.fill(s.c)
		w.alpha = 1
	for p in parts:
		w.alpha = cl(p.t / p.T * 2)
		w.fill_rect(jr(p.x), jr(p.y), ceil(p.s), ceil(p.s), p.c)
	w.alpha = 1

# ---------- 화면: 글자와 악보
func keycap(k: String, x: float, y: float, s := 1.0, a := 1.0, fil := 1) -> void:
	var ga := X.alpha
	X.alpha = a
	var r := 6.5 * s
	box(x - r, y - r, r * 2, r * 2, "#0b0a14")
	if fil:
		box(x - r + 1, y - r + 1, r * 2 - 2, r * 2 - 2, KC[k])
	else:
		frame(x - r + 1, y - r + 1, r * 2 - 2, r * 2 - 2, KC[k])
	text(k, x + .2, y + 4.2 * s, "#14101f" if fil else KC[k], s * .92, "center", null)
	X.alpha = 1
	if ga != 1:
		pass

func sheet(_t: float) -> void: # 수렵피리식 악보: 첫 음을 치면 이어질 수 있는 악구만 남는다
	var P = g.phrase
	var x0 := 322.0
	var ww := 154.0
	var n: int = P.c.size() if P != null else g.songs.size()
	var rh: float = (15.0 if n > 7 else 19.0) if P != null else 10.6 if n > 14 else 12.6 if n > 10 else 15.0 if n > 7 else 19.0
	var fs := .7 if rh < 12 else .78 if rh < 14 else .86
	var kb := 4.4 if rh < 12 else 5.0 if rh < 14 else 5.5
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
		for i in range(s.keys.length()):
			var k: String = s.keys[i]
			var kx: float = x0 + 54 + s.slots[i] * 15
			var ky: float = yy + rh / 2 - .8 + ((2.5 - KI.find(k)) * .9 if rh > 14 else 0.0)
			var done: bool = P != null and on and i < P.n
			var nxt: bool = P != null and on and i == P.n
			var a := X.alpha
			if done:
				box(kx - kb, ky - kb, kb * 2, kb * 2, "#fff6d8")
				text(k, kx, ky + kb * .66, "#3a2440", kb * .146, "center", null)
			else:
				box(kx - kb, ky - kb, kb * 2, kb * 2, KC[k] if nxt else "rgba(8,6,16,.9)")
				if not nxt and rh > 12:
					frame(kx - kb, ky - kb, kb * 2, kb * 2, KC[k], .8)
				text(k, kx, ky + kb * .66, "#14101f" if nxt else KC[k], kb * .146, "center", null)
			X.alpha = a
		X.alpha = 1

func lane(t: float) -> void:
	var b := bt()
	var e8 := b / 2
	var ph := fposmod(t / b, 1.0)
	var pl := pow(1 - ph, 2.5)
	box(0, LY - 14, W, 28, "rgba(7,5,16,.86)")
	box(0, LY - 14, W, .7, "rgba(255,235,190,.35)")
	box(0, LY + 13.5, W, .7, "rgba(255,235,190,.35)")
	var xs := func(q: float) -> float: return LX + (q - t) / b * PB
	var i0 := int(floor((t - b * 2) / b))
	var i := i0
	while i < t / b + 7:
		var x: float = xs.call(i * b)
		var B := posmod(i, 4) == 0
		box(x - .5, LY - (13 if B else 5), 1.4 if B else 1.0, 26 if B else 10, "rgba(255,235,190,.55)" if B else "rgba(255,235,190,.28)")
		i += 1
	# 아래 줄: 쳐내기 전용
	var D := DY
	var pk := vt - parT
	var ok := pk < .25
	box(0, D - 11, W, 22, "rgba(30,6,14,.86)")
	box(0, D + 10.4, W, .7, "rgba(255,120,130,.4)")
	i = i0
	while i < t / b + 7:
		var x: float = xs.call(i * b)
		var B := posmod(i, 4) == 0
		box(x - .5, D - (10 if B else 4), 1.4 if B else 1.0, 20 if B else 8, "rgba(255,150,160,.4)" if B else "rgba(255,150,160,.2)")
		i += 1
	text("쳐내기", 8, D + 4, "#ff9aa6", .86, "left", null)
	text("SPACE", 44, D + 4, "#c96a78", .8, "left", null)
	for s in g.strikes:
		var x: float = xs.call(s.T)
		if x < -16 or x > W + 16:
			continue
		if s.done == "cancel":
			var k: float = vt - s.get("cx", vt)
			if k < .3:
				X.alpha = 1 - k / .3
				box(x - 8, D - 5 - k * 20, 16, 9, "#7a7488")
				X.alpha = 1
			continue
		if s.done != null:
			continue
		var near := cl(1 - (s.T - t) / (b * 1.5))
		var r := 8.5 + near * 3
		box(x - g.wg() / b * PB, D - 10, g.wg() / b * PB * 2, 20, "rgba(255,50,74,.22)")
		box(x - r - 1, D - 6.5, r * 2 + 2, 13, "#0b0a14")
		box(x - r, D - 5.5, r * 2, 11, "#fff" if near > .85 else "#ff4058")
		box(x - 1, D - 3.5, 2, 7, "#ff4058" if near > .85 else "#fff")
	box(LX - 15, D - 9, 30, 18, Color(1, 1, 1, .85) if ok else Gfx.rgba(255, 90, 110, .12 + pl * .22))
	frame(LX - 15, D - 9, 30, 18, "#ffd0d6", 1.5)
	var P = g.phrase
	var put := {}
	var add := func(id: String, t0: float, n: int, a: float) -> void:
		var s: Dictionary = Core.SONGS[id]
		for j in range(n, s.keys.length()):
			var q: float = t0 + s.slots[j] * e8
			var kk := "%.3f%s" % [q, s.keys[j]]
			if not put.has(kk):
				put[kk] = {"q": q, "k": s.keys[j], "a": a * (1.0 if j == n else .62), "nx": j == n}
			else:
				put[kk].a = maxf(put[kk].a, a * (1.0 if j == n else .62))
	if P != null:
		for id in P.c:
			add.call(id, P.t0, P.n, 1.0)
	elif (guide or g.st.songs < 3) and g.sug != null and g.alive().size():
		add.call(g.sug.id, g.sug.t0, 0, .8)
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
			keycap(o.k, x, LY + (j - (a.size() - 1) / 2.0) * (9 if a.size() > 2 else 13), (.68 if a.size() > 2 else .95 if a.size() > 1 else 1.0) * (1.04 if o.nx else .92), o.a * (.4 if x < LX - 6 else 1.0), 1 if (P != null or o.nx) else 0)
	var rr := 9.5 + pl * 3
	X.begin_path()
	X.arc(LX * S, LY * S, rr * S, 0, 7)
	X.fill(Color(1, 240 / 255.0, 200 / 255.0, pl * .35))
	X.stroke("#fff3cf", 1.6 * S)
	for h in hits:
		var a: float = 1 - (vt - h.t) / 2
		if a > 0:
			X.alpha = a * .8
			box(LX + h.dt / b * PB - .5, LY + 9, 1, 4, "#ffe27a" if h.g == "perfect" else "#8a8498" if h.g == "off" else "#9fe8ff")
			X.alpha = 1
	if judge != null and vt - judge.t < .5:
		var k: float = (vt - judge.t) / .5
		var m: Array = {"perfect": ["PERFECT", "#ffe27a"], "great": ["GREAT", "#9fe8ff"], "good": ["GOOD", "#b8f5b0"], "off": ["엇나감", "#9a94a8"], "late": ["놓침", "#9a94a8"], "wrong": ["악구 끊김", "#9a94a8"]}[judge.g]
		X.alpha = 1 - k * k
		text(m[0], LX, LY - 18 - ez(k * 2) * 5, m[1], 1.15 if judge.g == "perfect" else 1.0, "center")
		if ["great", "good", "off"].has(judge.g):
			text("빠름" if judge.dt < 0 else "느림", LX + 36, LY - 20, "#cfc8dc", .7, "left")
		X.alpha = 1

func ux(x: float) -> float:
	return (x - VX) * 1.5

func uy(y: float) -> float:
	return (y - VY) * 1.5

func hud(t: float) -> void:
	var k: float = g.hp / g.maxhp
	box(8, 8, 112, 9, "#0b0a14")
	box(9, 9, 110 * k, 7, ("#ff324a" if sin(vt * 10) > 0 else "#a01c30") if k < .3 else "#e8485a")
	box(9, 9, 110 * k, 2, "rgba(255,255,255,.35)")
	text(str(int(ceil(g.hp))), 124, 17, "#fff", .86)
	var L: int = g.level()
	var nm: String = ["", "흥", "가락", "신명", "무아지경"][L]
	var gc: String = ["#5c6f96", "#6fb7ff", "#7dea8c", "#ffb347", "#ffe27a"][L]
	box(8, 20, 112, 6, "#0b0a14")
	box(9, 21, 110 * g.groove / 100, 4, gc)
	for q in [18, 40, 65, 90]:
		box(9 + q * 1.1, 20, 1, 6, "#0b0a14")
	if nm != "":
		text(nm, 124, 27, gc, .86)
	var full: bool = g.ult >= 100
	var p := .5 + .5 * sin(vt * 9) if full else 0.0
	box(8, 31, 112, 8, "#0b0a14")
	box(9, 32, 110 * g.ult / 100, 6, ("#fff" if p > .5 else "#ffe27a") if full else "#b8872e")
	text("L 필살!" if full else "필살", 124, 40, ("#fff" if p > .5 else "#ffe27a") if full else "#b8872e", 1.0 if full else .86)
	if g.combo > 4:
		var pp := cl(1 - (vt - judge.t) * 6) if judge != null else 0.0
		text(g.combo, 8, 62 + pp, "#fff", 1.4 + pp * .25)
		text("연속", 10 + str(g.combo).length() * 11, 62, "#cfc8dc", .8)
	var bs = null
	for f in g.foes:
		if f.d.has("boss") and f.hp > 0:
			bs = f
			break
	for f in g.alive():
		if f.d.has("boss") or t < f.arrive or not f.has("px"):
			continue
		var x := ux(f.px)
		var y := uy(f.py - MAN[f.k].top - 3) - 4
		box(x - 13, y, 26, 3.4, "#0b0a14")
		box(x - 12, y + .7, 24 * cl(f.hp / f.max), 2, "#c9d2e8" if f.guard else "#ff6b6b")
		if g.u == null and g.stage == 0:
			keycap(f.weak, x, y - 10, 1.1)
	if bs != null:
		var y := 40.0
		box(158, y - 32, 152, 9, "#0b0a14")
		box(159, y - 31, 150 * cl(bs.hp / bs.max), 7, "#5a9bff" if bs.k == "king" else "#b866ff")
		box(159, y - 31, 150 * cl(bs.hp / bs.max), 2, "rgba(255,255,255,.35)")
		box(158, y - 22, 152, 4, "#0b0a14")
		box(159, y - 21.4, 150 * (cl((g.break_until - t) / g.bar / 2) if g.break_until > t else g.posture / 100), 2.6, "#ffd75e")
		text(bs.d.name, 166, y - 7, "#f4ecd8", .86)
		var q := cl(1 - (vt - bs.get("sh", -9.0)) * 2)
		text("약점", 270, y - 7, KC[bs.weak], .86, "right")
		keycap(bs.weak, 281, y - 11, .9 + q * .8)
		text(Core.ELEM[bs.weak], 290, y - 7, KC[bs.weak], .86)
	for s in g.strikes:
		if s.done != null or s.foe.hp <= 0 or s.T - t > bt() * 1.5 or not s.foe.has("px"):
			continue
		var q := cl((s.T - t) / (bt() * 1.5))
		var x := ux(s.foe.px)
		var y := uy(s.foe.py - MAN[s.foe.k].top * .55)
		X.begin_path()
		X.arc(x * S, y * S, (10 + q * 34) * S, 0, 7)
		X.stroke(Gfx.rgba(255, 60, 80, 1 - q * .6), 2 * S)
	for n in nums:
		X.alpha = cl(2 - n.t * 3)
		text(n.s, ux(n.x), uy(n.y) - ez(n.t * 2) * 14, n.c, 1.7 if n.wk else 1.2 if n.big else .8, "center")
		if n.wk:
			text("약점", ux(n.x), uy(n.y) - ez(n.t * 2) * 14 - 15, n.c, .8, "center")
		X.alpha = 1
	if g.u != null and g.u.kind == null:
		var q := cl((g.u.end - t) / (g.u.end - g.u.t0))
		text("마음대로 쳐라", 240, 46, "#ffe27a", 1.7, "center")
		box(160, 54, 160, 4, "#0b0a14")
		box(161, 55, 158 * q, 2, "#ffe27a")
		var ks: Array = g.u.keys.slice(-16)
		for i in range(ks.size()):
			keycap(ks[i].k, 240 + (i - (ks.size() - 1) / 2.0) * 15, 72, 1)
	if ultN != null and g.u != null and g.u.kind != null:
		var q: float = vt - ultN.t
		var z := 2.6 + maxf(0, 1 - q * 7) * 1.6
		text(ultN.s, 240, 58, ultN.c, z, "center", "#f4ecd8" if ultN.dark else "#0b0a14")
		text(("새 필살기!  " if ultN.nw else "") + ultN.how + "   %d / 11" % ultN.n, 240, 76, "#15101c" if ultN.dark else "#ffe27a" if ultN.nw else "#d9d2e6", .95, "center", "#f4ecd8" if ultN.dark else "#0b0a14")
	if fmsg != null and g.u == null and vt - fmsg.t < .9 and not (cut != null and fmsg.get("big")):
		var q: float = (vt - fmsg.t) / .9
		X.alpha = cl(3 - q * 3)
		var big = fmsg.get("big")
		var z := 2 + maxf(0, 1 - q * 8) * .8 if big else 1.15
		text(fmsg.s, 196, 96 if big else 112, fmsg.c, z, "center")
		if big and fmsg.get("fl"):
			text("완벽한 악구", 196, 110, "#ffe27a", .9, "center")
		X.alpha = 1
	if banner != null and vt - banner.t < banner.T:
		var q: float = (vt - banner.t) / banner.T
		X.alpha = cl(minf(q * 6, (1 - q) * 5))
		box(0, 112, W, 38, "rgba(6,4,14,.78)")
		text(banner.a, 240, 137, "#f4ecd8", 1.7, "center")
		text(banner.b, 240, 122 - 14, "#ffd75e", .86, "center")
		X.alpha = 1
	if g.ult >= 100 and g.u == null and sget("ult", {}).is_empty() and g.alive().size() and cut == null:
		text("L 을 누르고, 그다음엔 아무 키나 마음대로", 164, 90, "#ffe27a", 1, "center")
	if g.u != null:
		pass
	elif vt - mashT < 2:
		box(52, 84, 230, 36, "rgba(6,4,14,.85)")
		text("연타하면 비틀거려요", 167, 100, "#ffe27a", 1.1, "center")
		text("손을 떼고, 북소리에 맞춰 하나씩", 167, 114, "#f4ecd8", .95, "center")
	elif g.stage == 0 and g.st.songs < 3 and g.alive().size() and cut == null:
		var msg := "흘러오는 글자가 동그라미에 겹칠 때 누르세요" if (g.st.songs == 0 and g.phrase == null) else "이어지는 글자를 박자에 맞춰!" if g.phrase != null else "좋아요! 오른쪽 위 악보는 무엇이든 골라 칠 수 있어요"
		text(msg, 160, 76, "#fff3cf", .9, "center")
	elif g.stage < 2 and g.st.songs < 9 and g.alive().size() and cut == null and not (fmsg != null and fmsg.get("big") and vt - fmsg.t < .9):
		text("적의 색이 약점! 악보에서 같은 색을 골라 치세요", 164, 76, "#ffe9a8", .9, "center")
	elif g.st.parry + g.st.hurt < 3 and g.strikes.any(func(s): return s.done == null) and cut == null:
		text("아래 줄 붉은 표시가 칸에 들어오면 스페이스바", 160, 76, "#ff9aa6", .9, "center")

func cutin() -> void:
	if cut == null:
		return
	var k: float = (vt - cut.t) / cut.T
	if k > 1:
		cut = null
		return
	var o := ez(k * 7) * ez((1 - k) * 6)
	var h: float = (96.0 if cut.get("boss") else 74.0) * o
	var y := 110.0 if cut.get("boss") else 82.0
	if h < 2:
		return
	var sl := 14.0
	var poly := PackedVector2Array([Vector2(0, (y - h / 2 + sl) * S), Vector2(W * S, (y - h / 2 - sl * .2) * S), Vector2(W * S, (y + h / 2 - sl) * S), Vector2(0, (y + h / 2 + sl * .2) * S)])
	var im: Texture2D = I[cut.im]
	X.image_clip(im, poly, Rect2((-20 + k * 26) * S, (y - 55) * S, W * 1.06 * S, 110 * 1.06 * S), Rect2(0, 0, im.get_width(), im.get_height()))
	X.begin_path()
	X.move_to(0, (y - h / 2 + sl) * S)
	X.line_to(W * S, (y - h / 2 - sl * .2) * S)
	X.move_to(0, (y + h / 2 + sl * .2) * S)
	X.line_to(W * S, (y + h / 2 - sl) * S)
	X.stroke(cut.c, 2.5 * S)
	X.alpha = o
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

func upgrade() -> void:
	box(0, 0, W, H, "rgba(6,4,14,.72)")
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
			for j in range(s.keys.length()):
				keycap(s.keys[j], 330 + s.slots[j] * 15, y - .5, .85)
			text("★".repeat(s.tier), 464, y + 3, "#ffd75e", .7, "right")
	text(("클리어 회복 +%d   체력 %d / %d" % [g.healed, ceil(g.hp), g.maxhp]) if g.healed > 0 else ("체력 %d / %d" % [ceil(g.hp), g.maxhp]), 120, 46, "#9dffb0", .9, "center")
	var p := pow(1 - fposmod(st() / bt(), 1.0), 3) if snd.cur != null else 0.0
	for i in range(offers.size()):
		var o: Dictionary = offers[i]
		var x := 24.0 + i * 146
		var a := ez((vt - upAt - i * .08) * 4)
		var y := 66 + (1 - a) * 40
		var on := i == sel
		var s: Dictionary = Core.BOONS[o.id] if o.k == "boon" else Core.SONGS[o.id]
		var c := "#6fe3ff" if o.k == "song" else "#ffd75e" if o.k == "up" else "#ff8fa3"
		X.alpha = a
		var lift := (3 + p * 2) if on else 0.0
		box(x, y - lift, 140, 152, "#241936" if on else "#130f20")
		frame(x, y - lift, 140, 152, c if on else "#3c3350", 1.6 if on else 1.0)
		var lab: String = {"song": "새 악구", "up": "악구 강화", "boon": "비결"}[o.k]
		if o.k != "boon" and not s.has("rare") and Core.ELEM.has(s.keys[0]):
			lab += " · " + Core.ELEM[s.keys[0]]
		text(lab, x + 10, y + 18, c, .86)
		text(s.name + ((" +%d" % (g.up.get(o.id, 0) + 1)) if o.k == "up" else ""), x + 10, y + 40, "#fff", 1.45)
		if o.k != "boon":
			for q in range(4):
				box(x + 10, y + 56 + q * 6, 120, .6, "rgba(244,236,216,.25)")
			for j in range(s.keys.length()):
				keycap(s.keys[j], x + 20 + s.slots[j] * 16, y + 65 + (2.5 - KI.find(s.keys[j])) * 1.6, .95)
		var lines := wrapw("마무리 위력 +60%. 회복과 불씨도 늘어난다" if o.k == "up" else s.desc, 13)
		for j in range(lines.size()):
			text(lines[j], x + 10, y + (68 if o.k == "boon" else 98) + j * 15, "#d9d2e6", .92)
		X.alpha = a
		text(str(i + 1), x + 126, y + 144, "#7f7698", .9, "center")
		X.alpha = 1
	if picks > 1:
		text("시험을 넘었다! 한 번 더", 120, 58, "#ffd75e", .9, "center")
	var nx: Dictionary = Core.STAGES[g.stage + 1]
	var bsN: bool = Core.FOE[nx.waves[0][0]].has("boss")
	if not bsN:
		box(392, 243, 80, 19, "#3a1626" if g.dare else "#130f20")
		frame(392, 243, 80, 19, "#ff5b6b" if g.dare else "#3c3350")
		text("W 달의 시험", 432, 256, "#ff8fa3" if g.dare else "#9b93ad", .9, "center")
	if g.dare:
		text("적이 더 강하고 자주 공격합니다. 깨면 강화 두 번", 240, 232, "#ff8fa3", .86, "center")
	var ty: Array = []
	for wv in nx.waves:
		for f in wv:
			if not ty.has(f):
				ty.append(f)
	text("다음  " + nx.name, 24, 256, "#f4ecd8", .95)
	if Core.FOE[ty[0]].has("boss"):
		text("보스. 약점이 계속 바뀝니다", 150, 256, "#ff8fa3", .9)
	else:
		var names := {"spear": "창잡이", "ronin": "무사", "goblin": "도깨비", "eye": "눈알귀", "skull": "해골병", "shroom": "버섯귀"}
		for i in range(ty.size()):
			var step := 51 if ty.size() > 4 else 64
			text(names[ty[i]], 132 + i * step, 256, "#b8b0c8", .9)
			keycap(Core.FOE[ty[i]].weak, (170 if ty.size() > 4 else 174) + i * step, 252, .85)
	if not g.dare:
		text("카드를 두 번 누르면 결정" if touch else "A · D 이동    J 결정    또는 1 2 3", 240, 232, "#b8b0c8", .92, "center")

func result(win: bool) -> void:
	var a := cl((vt - endAt - .4) * 2)
	box(0, 0, W, H, Color(6 / 255.0, 4 / 255.0, 14 / 255.0, a * .8))
	X.alpha = a
	var s: Dictionary = g.st
	var n: int = s.perfect + s.great + s.good + s.off
	if n == 0:
		n = 1
	var ac: float = (s.perfect + s.great * .8 + s.good * .5) / n
	var rk := "S" if ac > .93 else "A" if ac > .85 else "B" if ac > .72 else "C"
	if win and newDeep:
		text("더 깊은 밤이 열렸다 (깊이 %d)" % deepMax, 240, 88, "#c9b6ff", .95, "center")
	text("달이 돌아왔다" if win else "가락이 끊겼다", 240, 54, "#ffe27a" if win else "#ff6b7c", 2.1, "center")
	text("%d / 6  %s" % [g.stage + 1, Core.STAGES[g.stage].name], 240, 74, "#d9d2e6", 1, "center")
	text(rk, 92, 158, "#ffe27a", 5, "center")
	text("정확도 %.1f%%" % (ac * 100), 92, 178, "#f4ecd8", .95, "center")
	var rows := [["PERFECT", s.perfect], ["GREAT", s.great], ["GOOD", s.good], ["엇나감", s.off], ["쳐내기", s.parry], ["최고 연속", s.best]]
	for i in range(rows.size()):
		text(rows[i][0], 166, 102 + i * 15, "#b8b0c8", .95)
		text(rows[i][1], 270, 102 + i * 15, "#fff", .95, "right")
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
	text("점수 " + num(g.score), 240, 214, "#ffe27a", 1.3, "center")
	if vt - endAt > 1.1:
		text("눌러서 다시 달리기" if touch else "J 다시 달리기    Q 처음 화면", 240, 242, "#d9d2e6", .95, "center")
	X.alpha = 1

# ---------- 매 프레임
var prep_us := 0 # 이 프레임에서 규칙·그리기 준비에 든 시간 (성능 측정용)

func _process(delta: float) -> void:
	var t_start := Time.get_ticks_usec()
	_frame(delta)
	prep_us = Time.get_ticks_usec() - t_start

func _frame(delta: float) -> void:
	if snd.fixed:
		delta = 1.0 / 60.0
	now_ms += delta * 1000
	var dt := minf(.05, delta)
	if paused:
		dt = 0
	if freeze > 0 and not paused:
		freeze -= dt
		dt *= .08
	vt += dt
	var t := st() if snd.cur != null else 0.0
	if g != null and mode == "play" and not paused:
		g.tick(t - cal)
		handle()
		snd.level(g.level())
		snd.solo(g.phrase != null)
		if g.level() > lvl:
			say(["", "흥이 오른다", "가락을 탄다", "신명이 난다", "무아지경"][g.level()], "#ffd75e")
			snd.swell(t)
			puff(hero.x, GY - 20, 24, ["#ffe27a", "#fff"], 120, -40, .7)
		lvl = g.level()
	if mode == "cleared" and vt > endAt + 1.5:
		if g.stage >= 5:
			mode = "win"
			endAt = vt
			newDeep = 0
			if depth >= deepMax and deepMax < 9:
				newDeep = 1
				deepMax = depth + 1
				sset("deep", deepMax)
				depth = deepMax
				sset("depth", depth)
			if g.score > sget("best", 0):
				sset("best", g.score)
			start_ed()
		else:
			mode = "up"
			learned = g.learn()
			picks = 2 if g.dare else 1
			g.dare = false
			offers = g.offers()
			sel = 1
			upAt = vt
	var fight: bool = g != null and mode == "play" and g.here(t).size() > 0
	speed += ((0.0 if (mode == "up" or mode == "dead" or mode == "win") else .4 if fight else 1.6) - speed) * minf(1, dt * 5)
	scroll += speed * 95 * dt
	trauma = maxf(0, trauma - dt * 2.2)
	flash = maxf(0, flash - dt * 4)
	dim = maxf(.7 if (g != null and g.queue.size()) else 0.0, dim - dt * 1.6)
	if not hero.is_empty():
		hero.x += (HX + (14 if fight else 0) - hero.x) * minf(1, dt * 7)
		hero.y += (0 - hero.y) * minf(1, dt * 9)
	var np: Array = []
	for p in parts:
		p.t -= dt
		if p.t > 0:
			p.vy += p.g * dt
			p.x += p.vx * dt - speed * 20 * dt
			p.y += p.vy * dt
			np.append(p)
	parts = np
	slashes = slashes.filter(func(s): s.t += dt; return s.t < s.T)
	ghosts = ghosts.filter(func(q): q.t -= dt; return q.t > 0)
	slices = slices.filter(func(s): s.t += dt; return s.t < .95)
	nums = nums.filter(func(n): n.t += dt; return n.t < .7)
	X.begin()
	w.begin()
	_draw_frame(dt, t)

var warmed := 0

## 셰이더 미리 데우기: 불러오는 동안 네 셰이더를 눈에 안 띄게 한 번씩 그려 처음 쓰는 순간 끊기지 않게 한다
func _warm() -> void:
	warmed += 1
	var hero: Texture2D = I.hero
	for mat in [TINT, DYE]:
		w.use(mat)
		w.image(hero, 0, 0, 8, 8, 0, 0, 1, 1, Color(1, 1, 1, .004))
	w.save()
	w.backbuffer_item(SAT, Rect2(0, 0, 2, 2))
	w.fill_rect(0, 0, 1, 1, Color(1, 1, 1, .004))
	w.backbuffer_item(IMPACT, Rect2(0, 0, 2, 2))
	w.fill_rect(0, 0, 1, 1, Color(1, 1, 1, .004))
	w.use(null)
	w.restore()
	X.image(wvp.get_texture(), 0, 0, 1, 1, 0, 0, 1, 1, Color(1, 1, 1, .004))

func _draw_frame(dt: float, t: float) -> void:
	X.alpha = 1
	if warmed < 3:
		_warm()
	if mode == "open":
		var ot := snd.one_time()
		if Opening.draw(X, I, maxf(0, ot), film == 1):
			end_op()
		elif ot < 3:
			text("아무 키나 누르면 넘어갑니다", 470, 262, Gfx.rgba(200, 190, 210, cl(3 - ot) * .7), .8, "right", null)
		return
	if mode == "load" or mode == "title" or mode == "calib":
		var b := pow(1 - fposmod(t / bt(), 1.0), 3) if snd.cur != null else 0.0
		var ti: Texture2D = I.title
		X.image(ti, 0, 0, ti.get_width(), ti.get_height(), 0, 0, W * S, H * S)
		if mode == "calib":
			box(0, 0, W, H, "rgba(6,4,14,.75)")
			text("박자 맞추기", 240, 84, "#f4ecd8", 1.8, "center")
			text("북소리에 맞춰 아무 키나 16번 누르세요", 240, 108, "#d9d2e6", 1, "center")
			for i in range(16):
				box(152 + i * 11, 124, 8, 8, "#ffe27a" if i < calib.size() else "#332a48")
			X.begin_path()
			X.arc(240 * S, 170 * S, (14 + b * 8) * S, 0, 7)
			X.stroke("#fff3cf", 2 * S)
			text("눈을 감고 귀로만 맞추면 더 정확해요", 240, 214, "#b8b0c8", .9, "center")
			return
		box(0, H - 78, W, 78, "rgba(4,6,14,.62)")
		text("달 베는 가락", 30, 74, "#f4ecd8", 3.1)
		text("박자로 달리고, 악보로 벤다", 32, 96, "#ffcf8a", 1.05)
		if mode == "title" and flash > 0:
			X.rect_px(0, 0, W * S, H * S, Color(1, 1, 1, flash))
		if mode == "load":
			if booting:
				box(140, 222, 200, 6, "#0b0a14")
				box(141, 223, 198 * prog, 4, "#ffe27a")
				text("악기를 조율하는 중", 240, 214, "#f4ecd8", 1, "center")
			else:
				text("아무 키나 누르거나 화면을 누르세요", 240, 226, Gfx.rgba(255, 243, 207, .65 + .35 * sin(now_ms / 300)), 1.1, "center")
		else:
			if opBuf:
				text("O 오프닝 다시 보기", 30, 164, "#b8b0c8", .9)
			text("화면을 눌러 시작" if touch else "J 를 눌러 시작", 240, 212, "#fff3cf", 1.2 + b * .08, "center")
			var opts := [["E " + ("쉬움" if easy else "보통"), 58, easy], ["G 추천 음표 " + ("켬" if guide else "끔"), 148, false], ["C 박자 맞추기 %s%dms" % ["+" if cal >= 0 else "", int(jr(cal * 1000))], 272, false], ["V 흔들림·번쩍임 " + ("켬" if shakeOn else "끔"), 406, false]]
			for o in opts:
				text(o[0], o[1], 230, "#9dffb0" if o[2] else "#d9d2e6", .92, "center")
			var ks := [["W", "바람"], ["A", "얼음"], ["S", "불"], ["D", "번개"], ["J", "약공"], ["K", "강공"], ["L", "필살"]]
			for i in range(ks.size()):
				keycap(ks[i][0], 40 + i * 49, 249, .95)
				text(ks[i][1], 50 + i * 49, 253, KC[ks[i][0]], .88)
			text("SPACE 쳐내기", 386, 253, "#ff9aa6", .88)
			var uk: Dictionary = sget("ult", {})
			if uk.size():
				text("필살기 %d / 11" % uk.size(), 30, 148, "#ffe27a", .95)
			var bsv: int = sget("best", 0)
			if bsv:
				text("최고 " + num(bsv), 30, 116, "#ffe27a", .9)
			if deepMax:
				text("N 밤의 깊이 %d / %d" % [depth, deepMax], 30, 132, "#c9b6ff", .95)
		return
	world(dt, t)
	actors(dt, t)
	var q := trauma * trauma if shakeOn else 0.0
	var sx := q * 9 * sin(now_ms * .071)
	var sy := q * 7 * sin(now_ms * .093 + 1)
	var z: float = 1 + (.006 if g.level() >= 3 else .003) * pow(1 - fposmod(t / bt(), 1.0), 3) + (.02 if dim > .6 else 0.0)
	tone += ((([.6, .38, .18, 0, 0][g.level()]) if mode == "play" else .3) - tone) * minf(1, dt * 2.5) # 몰입할수록 색이 돌아온다
	X.rect_px(0, 0, W * S, H * S, Gfx.C("#04030a"))
	if impact > 0:
		impact -= maxf(dt, .012)
		if shakeOn:
			w.save()
			w.set_transform(1, 0, 0, 1, 0, 0)
			w.backbuffer_item(IMPACT, Rect2(0, 0, 640, 360))
			w.fill_rect(0, 0, 640, 360, "#fff")
			w.use(null)
			w.restore()
	var wt := wvp.get_texture()
	X.image(wt, 0, 0, 640, 360, jr((sx - (z - 1) * W * .35) * S), jr((sy - (z - 1) * H * .7) * S), jr(W * S * z), jr(H * S * z))
	if vt - split < .75:
		var k := sin(cl((vt - split) / .75) * 3.14) * 9 * S
		var m := H * S * .6
		var hh := H * S
		for qq in range(2):
			var poly := PackedVector2Array([Vector2(0, m + 12 * S), Vector2(W * S, m - 26 * S), Vector2(W * S, hh), Vector2(0, hh)]) if qq else PackedVector2Array([Vector2(0, m + 12 * S), Vector2(W * S, m - 26 * S), Vector2(W * S, 0), Vector2(0, 0)])
			X.image_clip(wt, poly, Rect2(k if qq else -k, k * .5 if qq else -k * .5, W * S, H * S), Rect2(0, 0, 640, 360))
		X.begin_path()
		X.move_to(0, m + 12 * S)
		X.line_to(W * S, m - 26 * S)
		X.stroke("#fff", k * .7 + 1)
	if flash > 0:
		X.rect_px(0, 0, W * S, H * S, Color(1, 250 / 255.0, 235 / 255.0, flash * .5))
	if vt - hurtT < .35:
		X.rect_px(0, 0, W * S, H * S, Color(200 / 255.0, 10 / 255.0, 40 / 255.0, .35 - (vt - hurtT)))
	if mode == "play" or mode == "cleared":
		cutin()
		hud(t)
		if mode == "play" and g.u == null:
			lane(t - cal)
			sheet(t)
		if touch and mode == "play":
			for tb in TB:
				X.alpha = .75
				if tb[0] == " ":
					box(tb[1] - 48, tb[2] - 14, 96, 28, "#ff5a66")
					text("쳐내기", tb[1], tb[2] + 5, "#fff", 1.2, "center", null)
				elif tb[0] == "L" and g.ult < 100:
					pass
				else:
					keycap(tb[0], tb[1], tb[2], 2.1, .75)
				X.alpha = 1
	if mode == "up":
		upgrade()
	if mode == "dead":
		result(false)
	if mode == "win":
		result(true)
	if paused:
		box(0, 0, W, H, "rgba(6,4,14,.7)")
		text("잠깐 쉼표", 240, 120, "#f4ecd8", 2, "center")
		text("ESC 계속    R 처음부터    Q 처음 화면", 240, 148, "#d9d2e6", 1, "center")
