## 달 베는 가락 — Godot 판. 원본 달베는가락_쿠노이치_v4.html 의 화면·흐름을 그대로 옮겼다.
## 세계는 320x180 좌표를 640x360 SubViewport에, 글자와 악보는 480x270 좌표를 960x540 화면(S=2)에 그린다.
extends "res://scripts/ui.gd"

## 흐름(새 판·스테이지·이벤트 처리)·입력·세계·배우·매 프레임은 여기, 화면 바탕과 UI는 ui.gd

var ready_ms := 0.0

func _ready() -> void:
	var t0 := Time.get_ticks_usec()
	_setup()
	ready_ms = (Time.get_ticks_usec() - t0) / 1000.0

func _setup() -> void:
	get_tree().auto_accept_quit = false # 창을 닫으면 quit_clean()으로 끝낸다
	# 시험용 고정 시계(bot fixed)는 저장 파일과 상관없이 늘 같은 화면이어야 한다: 읽지도 쓰지도 않는다
	var ua := OS.get_cmdline_user_args()
	nosave = ua.has("bot") and ua.has("fixed")
	if nosave:
		pass
	elif cfg.load("user://save.cfg") != OK:
		cfg = ConfigFile.new() # 깨진 저장 파일은 무시하고 새로 시작 (파일은 다음 저장 때 덮어쓴다)
	get_window().min_size = Vector2i(480, 270) # 이보다 작으면 글자를 읽을 수 없다
	_web_hooks()
	easy = sget("easy", false)
	deepMax = clampi(sget("deep", 0), 0, 9)
	depth = clampi(sget("depth", 0), 0, deepMax)
	shakeOn = sget("shake", true)
	cal = clampf(sget("cal", 0.0), -.5, .5)
	if OS.has_feature("web") and not nosave and not sget("calweb", false): # 웹판의 판정 시계를 바로잡은 뒤(TODO 303) 처음 한 번: 예전에 맞춘 값에는 그 어긋남이 들어 있어 비운다
		sset("calweb", true)
		if cal != 0:
			cal = 0
			sset("cal", 0.0)
	guide = sget("guide", true)
	keyAll = sget("keyall", false)
	moon = maxi(0, int(sget("moon", 0)))
	var tr_saved = sget("train", {})
	train = tr_saved.duplicate() if tr_saved is Dictionary else {}
	Juice.off = {} # 도감 '손맛' 칸에서 꺼 둔 것
	for id in sget("juice", []):
		Juice.off[id] = true
	mvol = clampf(sget("mvol", 1.0), 0.0, 1.0)
	svol = clampf(sget("svol", 1.0), 0.0, 1.0)
	if sget("full", false) and not OS.get_cmdline_user_args().has("bot"):
		set_full.call_deferred(true)
	for f in DirAccess.get_files_at("res://art"):
		if f.ends_with(".png") and not F12.T.has(f.get_basename()): # 적은 새 그림만 부른다(sprites_auto/적_12원칙)
			I[f.get_basename()] = load("res://art/" + f)
	if I.is_empty():
		for f in ResourceLoader.list_directory("res://art"):
			if f.ends_with(".png") and not F12.T.has(f.get_basename()):
				I[f.get_basename()] = load("res://art/" + f)
	for n in F12.T:
		I[n] = I["foe12_" + n]
	font = load("res://font/Galmuri.ttf")
	if font is FontFile: # 12/30 결정: 글자를 도트처럼 또렷하게
		font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		font.hinting = TextServer.HINTING_NONE
	# Galmuri는 게임에서 쓰는 글자만 담긴 작은 파일이다. 없는 글자는 시스템 글꼴로 그린다
	var sysf := SystemFont.new()
	sysf.font_names = PackedStringArray(["Malgun Gothic", "Apple SD Gothic Neo", "Noto Sans CJK KR", "NanumGothic", "Noto Sans KR", "Noto Serif CJK KR", "sans-serif"])
	font.fallbacks = [sysf]
	TINT = _mat("res://shaders/tint.gdshader")
	FLASH = _mat("res://shaders/tint.gdshader")
	FLASH.set_shader_parameter("body", true)
	DYE = _mat("res://shaders/dye.gdshader")
	SAT = _mat("res://shaders/sat.gdshader")
	DISSOLVE = _mat("res://shaders/dissolve.gdshader")
	IMPACT = _mat("res://shaders/impact.gdshader")
	SHARP = _mat("res://shaders/sharp.gdshader")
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
	snd.set_volumes(mvol, svol)
	# 내보낸 게임에는 tests/가 없다: 'bot' 인자가 붙어도 그냥 게임으로 실행
	bot = OS.get_cmdline_user_args().has("bot") and ResourceLoader.exists("res://tests/testbot.gd")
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

## 창이 딱 맞는 배수가 아니면(브라우저 창이 거의 그렇다) 점이 두 칸·세 칸으로 들쭉날쭉해진다. 그때만 점 크기를 고르게 키운다(sprites_auto/점고르게)
func even_px() -> ShaderMaterial:
	var ws := get_window().size
	var k := minf(ws.x / (W * S), ws.y / (H * S)) * 1.5 # 그림의 점 하나가 화면에서 차지하는 칸 수
	return SHARP if absf(k - roundf(k)) > .002 else null

# ---------- 흐름
func new_run() -> void:
	moonEarn = 0
	g = Core.Game.new({"bpmOf": func(m): return Sound.BPM[m], "easy": easy, "depth": depth, "train": {} if nosave else train})
	reset_run()
	start_stage(0)

func earn_moon(win: bool) -> void:
	if nosave or bot:
		moonEarn = 0
		return
	moonEarn = maxi(5, int(g.score / 400) + g.stage * 15 + (60 if win else 0))
	moon += moonEarn
	sset("moon", moon)

func open_train() -> void:
	mode = "train"
	trainSel = 0
	trainMsg = ""
	snd.play("road")
	snd.level(2)
	snd.muffle(true)

func train_buy(i: int) -> void:
	var tr: Dictionary = Core.TRAIN[i]
	var lv: int = clampi(int(train.get(tr.id, 0)), 0, 5)
	if lv >= 5:
		snd.ui(0)
		return
	var cost: int = Core.TRAIN_COST[lv]
	if moon < cost:
		trainMsg = "달빛이 모자라요"
		trainMsgT = vt
		snd.ui(0)
		return
	moon -= cost
	train[tr.id] = lv + 1
	sset("moon", moon)
	sset("train", train)
	trainMsg = ""
	snd.ui(2)

func train_reset() -> void:
	var back := 0
	for tr in Core.TRAIN:
		var lv: int = clampi(int(train.get(tr.id, 0)), 0, 5)
		for k in range(lv):
			back += Core.TRAIN_COST[k]
	if back <= 0:
		snd.ui(0)
		return
	moon += back
	train = {}
	sset("moon", moon)
	sset("train", train)
	trainMsg = "수련을 되돌렸어요"
	trainMsgT = vt
	snd.ui(1)

## 화면에 떠 있는 연출을 모두 지운다(도감에서 다른 것을 고를 때도 쓴다)
func wipe_fx() -> void:
	parts = []
	slices = []
	stands = []
	lean = 0.0
	enter_t = INF
	gust_t = -9.0
	falls = []
	slashes = []
	ghosts = []
	trails = []
	nums = []
	cut = null
	ink = null
	split = -9
	impact = 0.0
	freeze = 0.0
	dim = 0.0

## 새 판을 시작할 때 비우는 것(판 g 는 부르는 쪽에서 만든다)
func reset_run() -> void:
	wipe_fx()
	qte = {}
	fin = {}
	rowA = {}
	foeX = {}
	flawN = 0
	seen = {}
	hits = []
	pops = []
	my_lag = 1.0
	my_r = 1.0
	hurt_ms = -1e9
	combo_ms = -1e9
	heal_ms = -1e9
	snap_ms = -1e9
	combo_was = 0
	pickT = -1.0
	ult_ms = -1e9
	ult_was = 0.0
	count_to = 0.0
	lvl = 0
	ultN = null
	snd.ult_out()
	hero = {"x": HX - 40, "an": "run", "t": -9.0, "alt": 0, "fx": null, "y": 0.0, "el": null}

func start_stage(i: int) -> void:
	font_flush = true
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
	if Juice.on("enter") and Core.FOE[Core.STAGES[i].waves[0][0]].has("boss"): # 보스가 들어설 때까지 곡이 낮게 깔린다
		snd.hush(.4, true)
	foeX = {}
	banner = null
	if Core.STAGES[i].waves.size() >= 2:
		banner = {"a": Core.STAGES[i].name, "b": "%d / 6" % (i + 1), "t": vt, "T": 2.2}

func say(s: String, c := "#fff") -> void:
	fmsg = {"s": s, "c": c, "t": vt}

## 피해 숫자 하나가 차지하는 폭과 높이(세계 단위). 약점 숫자는 위에 '약점' 글이 붙는다
func num_box(n: Dictionary) -> Vector2:
	var r: int = 2 if n.wk else 1 if n.big else 0
	return Vector2(maxf([4.5, 5.5, 7.0][r] * str(n.s).length() + 5, 15.0 if n.wk else 0.0), [6.5, 9.0, 17.0][r])

## 피해 숫자 자리(sprites_auto/글자자리): 아직 떠 있는 숫자, 첫 스테이지의 약점 글쇠와 겹치지 않는 가장 가까운 빈자리로 옮긴다
const NUM_AT := [[0, 0], [0, -9], [13, 0], [-13, 0], [13, -9], [-13, -9], [0, 9], [13, 9], [-13, 9], [0, -18], [26, 0], [-26, 0], [13, -18], [-13, -18], [26, -9], [-26, -9], [26, 9], [-26, 9], [39, 0], [-39, 0], [39, -9], [-39, -9],
	# 적 넷이 붙어 한꺼번에 맞으면 위에는 빈자리가 없다. 적의 몸 쪽(아래)과 조금 더 먼 자리까지 찾는다(그림 56번)
	[0, 18], [13, 18], [-13, 18], [26, -18], [-26, -18], [26, 18], [-26, 18], [39, 9], [-39, 9], [0, -27], [13, -27], [-13, -27], [39, -18], [-39, -18], [39, 18], [-39, 18], [26, -27], [-26, -27],
	[0, 27], [13, 27], [-13, 27], [52, 0], [-52, 0], [26, 27], [-26, 27], [52, -9], [-52, -9], [39, 27], [-39, 27], [0, 36], [13, 36], [-13, 36], [26, 36], [-26, 36]]
var dmg_made := 0 # 시험용: 난 피해 숫자의 합 / 화면에 띄운 숫자의 합(합쳐 띄워도 같아야 한다)
var dmg_shown := 0
func place_num(n: Dictionary) -> void:
	var b := num_box(n)
	var ult: bool = g.u != null and g.u.kind != null
	# 다 떠오른 뒤의 윗변이 위쪽 글(필살기 설명 줄, 안내 글, 오른쪽 위 악보)에 닿지 않게
	var top := VY + ((92.0 if g.foes.any(func(f): return f.d.has("boss")) else 82.0) if ult else 76.0) / 1.5 + 14 / 1.5 + b.y
	var rows := ["W", "A", "S", "D", "J", "K"].filter(func(k): return g.songs.any(func(id): return Core.SONGS[id].keys[0] == k)).size()
	var top_r := top if ult else VY + (9.0 + 19 * rows) / 1.5 + 14 / 1.5 + b.y # 악보가 여섯 줄이면 그 아래에서(sprites_auto/띠자리)
	if cut != null and (vt - cut.t) / cut.T < .85: # 컷인 그림을 덮지 않게 띠 아래에서(sprites_auto/컷인자리)
		var lo := VY + (cut_yh().x + cut_yh().y / 2 + 6 - ux(n.x) / W * 16.8 + 14) / 1.5 + b.y # 띠마다 제 아랫줄 밑에서(sprites_auto/글쇠글자)
		top = maxf(top, lo)
		top_r = maxf(top_r, lo)
	n.y = maxf(n.y, top_r if n.x + b.x / 2 > 246 else top)
	var keys: Array = g.alive().filter(func(f): return f.has("px")) if (g.stage == 0 or keyAll) and g.u == null else [] # keyAll: 246
	for o in NUM_AT:
		var x: float = n.x + o[0]
		var y: float = n.y + o[1]
		if y < (top_r if x + b.x / 2 > 246 else top):
			continue
		if nums.any(func(p):
			if p.t > .5 or is_same(p, n): # 저 자신은 빼고(sprites_auto/컷인자리)
				return false
			var q := num_box(p)
			var d: float = y - p.y # 늦게 뜬 숫자는 잠깐 더 아래에서 따라 올라온다
			return absf(x - p.x) < (b.x + q.x) / 2 and d < b.y and d + ez(p.t * 2) * 14 / 1.5 > -q.y):
			continue
		if keys.any(func(f):
			var k: float = f.py - MAN[f.k].top
			return absf(x - f.px) < (b.x + 11) / 2 and y - b.y - 14 / 1.5 < k - 7 and y > k - 18):
			continue
		n.x = x
		n.y = y
		return

## 맞은 세기(1 가벼움 · 2 강공·쳐내기 · 3 악구·필살기의 마지막)에 따라 적의 떨림·눌림·밀림, 화면 밀림, 곡 비킴을 정한다(TODO 257).
## 쿠노이치의 베는 자세·재생 시간이 늘어나지 않게 멈칫(freeze)은 더하지 않는다. 하나씩 켜고 끄는 목록은 scripts/juice.gd
const FOE_G := {"perfect": 1.6, "great": 1.0, "good": .5, "off": .25} # 판정만큼 세게: 맞은 적의 반응
const CAM_G := {"perfect": 1.0, "great": .7, "good": .4, "off": 0.0} # 화면은 예전보다 커지지 않게(늘 큰 것은 금방 무뎌진다)
var enter_t := INF  # 보스가 들어서는 때(곡 시각). 그때까지 곡이 낮게 깔린다(손맛 enter)
var lean := 0.0     # 악구를 쌓는 동안 화면이 적 쪽으로 다가간 크기(손맛 lean)
var gust_t := -9.0  # 큰 한 방이 난 때, 세기: 등불이 흔들린다(손맛 lamp)
var gust_p := 0.0
var stands: Array = [] # 베였지만 아직 갈라지지 않은 마지막 적. 칼을 넣는 순간 갈라진다(손맛 click)
const HIT_G := {"perfect": 1.0, "great": .85, "good": .7} # 맞은 소리의 크기
var note_g := "great" # 방금 친 음의 판정
var par_n := 0        # 잇달아 쳐낸 수(0부터)
var par_t := -9.0
var blow_k := 0.0     # 악구 마무리가 몇 번째 베기인지(0 처음 ~ 1 마지막)
func hit_juice(e: Dictionary) -> void:
	var f: Dictionary = e.f
	if e.src == "burn" or e.src == "debug":
		f.push = 0.0
		return
	var p := 1.0
	var cam := 1.0
	if e.src == "parry" or (e.src == "slash" and heavy_key):
		p = 2.0
	elif (e.src == "fin" or e.src == "ult") and e.big:
		p = 3.0
	elif e.src == "fin":
		p = 1.0 + blow_k if Juice.on("grow") else 1.5
	var top := p >= 3.0
	if e.weak and p < 3.0:
		p += .5
	if e.src == "slash" and Juice.on("grade"):
		cam = CAM_G[note_g] * p
		p = minf(2.8, p * FOE_G[note_g]) # 마지막 한 방(3)보다는 작게
		cam /= p
	if f.guard: # 방패로 막으면 거의 밀리지 않는다
		p = minf(p, 1.0) * .5
	if not f.has("lag") or (now_ms - f.get("jt", -1e9)) / 1000.0 > .3:
		f.lag = maxf(float(f.get("lag", 0.0)), cl((f.hp + e.d) / f.max))
	f.jt = now_ms
	f.jw = p
	f.push = 4.0 + p * 4.0 if Juice.on("push") else 7.0
	if Juice.on("kick"):
		kick = maxf(kick, p * cam * 1.3)
		if p >= 2.0:
			kzoom = maxf(kzoom, .006 * p * cam)
	if top and Juice.on("dip"):
		snd.dip() # 마지막 한 방이 들리게 곡이 잠깐 비켜선다

func handle() -> void:
	for e in g.drain():
		match e.type:
			"note":
				snd.note(e.key, e.e, e.g)
				if e.g != "off":
					if not Juice.on("thud"): # 예전: 맞았든 헛쳤든 강공이든 늘 같은 '탁'
						snd.hit("J", e.e)
					elif e.hit != null:
						snd.hit("S" if e.hit.guard and Juice.on("clang") else e.key if e.key == "K" else "J", e.e, HIT_G[e.g])
				judge = {"g": e.g, "dt": e.dt, "t": vt, "k": e.key}
				hits.append({"dt": e.dt, "t": vt, "g": e.g})
				if hits.size() > 12:
					hits.pop_front()
				if Juice.on("pop"):
					pops.append({"k": e.key, "g": e.g, "t": vt, "x": clampf(e.dt / bt() * PB, -12, 12)})
					if pops.size() > 4:
						pops.pop_front()
				if e.g != "off" and (g.combo == 10 or g.combo == 25 or (g.combo > 0 and g.combo % 50 == 0)):
					combo_ms = now_ms
				hero.t = vt
				hero.an = "atk2" if hero.alt % 2 else "atk1"
				hero.alt += 1
				hero.fx = null
				var ec = KC[e.el] if e.el != null else KC.K if e.key == "K" else "#ffd9df"
				var col = ec
				var hv: bool = e.key == "K"
				heavy_key = hv
				note_g = e.g
				var calm := Juice.on("calm") # 보통 칠 때는 조각을 줄여 마지막 한 방이 돋보이게
				hero.an = "atk1" if hv else "atk2"
				hero.el = e.el
				if Core.ELEM.has(e.key):
					puff(hero.x + 14, GY - 26, 6 if calm else 12, [ec, "#fff"], 70, -60, .5)
				if e.g != "off":
					snd.elem(e.el, e.e, 1.0 if Core.ELEM.has(e.key) else .5)
				if e.g != "off":
					trails.append({"x": hero.x, "an": hero.an, "t": .32 if hv else .2, "T": .32 if hv else .2, "el": hero.el})
					hero.x += 10 if e.hit != null else 18
					speed = 2.2
					if e.hit != null:
						trauma = maxf(trauma, .36 if hv else .15)
						freeze = maxf(freeze, (.03 if e.g == "perfect" else .016) + (.025 if hv else 0.0))
					var fx: float = foeX.get(e.hit.id, 200.0) if e.hit != null else hero.x + 70
					var np := 8 if e.g == "perfect" else 4
					if calm: # 헛치면 튀지 않는다: 맞았는지 빗나갔는지 눈으로 갈리게
						np = 0 if e.hit == null else 5 if e.g == "perfect" else 3 if e.g == "great" else 2
					puff(fx - 6, GY - 26, np, [col, "#fff"], 90, 160, .35)
				else:
					hero.an = "hit"
			"finish":
				var s: Dictionary = Core.SONGS[e.id]
				snd.finish(e.e, e.pw, e.flawless)
				dim = 1
				var f: Array = g.here(e.t)
				var xs: Array = f.map(func(q): return foeX.get(q.id, 200.0))
				hero.fx = {"k": "ink" if s.has("rare") else s.fx, "e": e.e, "x0": hero.x, "xa": xs.min() if xs.size() else 190.0, "xb": xs.max() if xs.size() else 230.0, "n": s.hits.size(), "id": e.id}
				if s.fx == "bolt":
					for q in f:
						if not q.d.has("boss"):
							q.lv = -90.0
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
				blow_k = float(e.q.i) / maxi(1, e.q.n - 1)
				freeze = maxf(freeze, .06 if L else .03)
				trauma = maxf(trauma, .5 if L else .2 + .15 * blow_k if Juice.on("grow") else .3) # 점점 세게
				flash = .35 if L else .15
				if L:
					gust_t = vt
					gust_p = 1.0
				var f0 = e.tg[0] if e.tg.size() else null
				var x: float = foeX.get(f0.id, 210.0) if f0 != null else 220.0
				fx_blow(e.fx, x, e.q.i, L, e.tg, e.q.el)
			"dmg":
				var x: float = foeX.get(e.f.id, 210.0) + rnd(-8, 8)
				var big: bool = e.src == "fin"
				var c = KC[e.el] if e.weak else "#ffe27a" if e.src == "parry" else "#ff9b4a" if e.src == "burn" else "#fff" if big else "#cfd3e6"
				var ny: float = GY - MAN[e.f.k].top - 6 - (26 if e.f.d.has("air") else 0) + rnd(-5, 5)
				var v: int = maxi(1, int(jr(e.d)))
				dmg_made += v
				dmg_shown += v
				hit_juice(e)
				if e.src != "burn" and e.src != "debug":
					cloth_puff(x, GY - MAN[e.f.k].top * .55 + e.f.get("ly", 0.0), e.f.k, 3 if big else 1 if Juice.on("calm") else 2)
				if e.src == "slash" and e.f.guard:
					seen.gn = seen.get("gn", 0) + 1
					seen.gt = vt
				# 필살기 동안 같은 적에게 잇달아 들어가는 비슷한 크기의 피해는 아직 떠 있는 숫자 하나에 더한다(TODO 247 —
				# 천화난무에서 '38'이 열 개 넘게 흩어져 읽을 수 없었다). 마지막 큰 한 방(1.6배 넘게 큰 것)은 따로 띄운다
				var into = null
				if e.src == "ult":
					for n in nums:
						if n.get("uf", -1) == e.f.id and n.t < .33 and n.c == c and v < n.get("last", 0) * 1.6:
							into = n
				if into != null:
					into.s += v
					into.last = v
					into.born = now_ms
					into.hold = .25 # 잇달아 맞는 동안은 흐려지지 않고 그 자리에 머문다(0.25초 동안 나이를 먹지 않음)
				else:
					nums.append({"x": x, "y": ny, "s": v, "t": 0.0, "c": c, "big": big or e.weak, "wk": e.weak and big, "uf": e.f.id if e.src == "ult" else -1, "last": v, "born": now_ms if big or e.weak or e.src == "ult" else -1e9})
					place_num(nums.back()) # 겹치지 않는 자리로(sprites_auto/글자자리)
				if e.weak and big and vt - seen.get("wk", 0.0) > .3:
					seen.wk = vt
					snd.weak(e.t)
					puff(x, GY - 30, 14, [KC[e.el], "#fff"], 150, 120, .5)
				if nums.size() > 24:
					nums.pop_front()
			"ult":
				snd.ult_in()
				cut = {"im": "cut%d" % (1 + randi() % 4), "t": vt, "T": bt() * .8, "c": "#ffe27a", "name": "필살", "low": 1}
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
				if mode == "book": # 도감에서 본 것은 '필살기 n/11'에 세지 않는다
					continue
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
					gust_t = vt
					gust_p = 1.4
					impact = .07
					flash = .5
					split = vt if e.kind == "issen" else -9.0
			"ultend":
				snd.ult_out()
				dim = 0
			"whiff":
				g.st.whiff = g.st.get("whiff", 0) + 1 # 쓰러진 화면 도움말에 쓴다(TODO 275)
				var wl: Array = seen.get("wl", []).filter(func(x): return vt - x < 3.0)
				wl.append(vt)
				seen.wl = wl
				hero.an = "atk2"
				hero.t = vt - .09
				if wl.size() >= 3: # 쳐내기를 마구 누르는 중: 같은 자리에 안내 글(TODO 281)
					seen.wh = vt
					fmsg = null
				else:
					say("헛손질", "#8a8498")
			"parry":
				parT = vt
				if g.st.parry >= 2 and not sget("parried", false):
					sset("parried", true) # 쳐내기를 두 번 해냈으면 다음 판부터 쳐내기 안내를 띄우지 않는다
				par_n = par_n + 1 if vt - par_t < bt() * 2.5 else 0 # 두 박 반 안에 이어서 쳐냈나
				par_t = vt
				par_ms = now_ms
				snd.parry(e.e, par_n if Juice.on("rally") else 0)
				say("완벽한 쳐내기!" if e.p else "쳐내기!", "#fff" if e.p else "#ffe27a")
				judge = {"g": "perfect" if e.p else "great", "dt": e.dt, "t": vt}
				hero.an = "atk2"
				hero.t = vt
				hero.fx = null
				if e.p:
					trails.append({"x": hero.x, "par": 1, "t": .2, "T": .2})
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
				if mode != "book":
					sset("guarded", true) # 방패 안내는 한 번 깨 보면 그만(TODO 264)
				puff(foeX.get(e.f.id, 200.0) - 10, GY - 26, 14, ["#c9d2e8", "#8b93ad"], 140, 260, .6)
				if Juice.on("clang") and (mode != "book" or book.tab == book.JT):
					snd.crack()
				say("방패 파괴", "#c9d2e8")
			"shift":
				snd.ui(2)
				e.foe.sh = vt
			"cancel":
				e.s.cx = vt
			"hurt":
				snd.hurt()
				hurtT = vt
				hurt_ms = now_ms
				my_lag = maxf(my_lag, my_r)
				par_t = -9.0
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
				sset("broke", true) # 자세 안내는 한 번 무너뜨려 보면 그만(TODO 263)
				g.st.broke = g.st.get("broke", 0) + 1
				impact = .08
				say("자세 붕괴! 몰아쳐라", "#ffd75e")
				snd.finish(e.t, 2, true)
				flash = .6
				trauma = .7
				cut = {"im": "cut2", "t": vt, "T": bt() * 2, "c": "#ffd75e", "name": "기회!"}
			"wave":
				if e.boss != null:
					cut = {"im": "p_" + e.boss, "t": vt, "T": bt() * 3.4, "c": "#6fb7ff" if e.boss == "king" else "#c77dff", "name": Core.FOE[e.boss].name, "boss": 1}
					if Juice.on("enter"):
						enter_t = g.foes[-1].arrive
					else:
						trauma = .5
			"clear":
				if g.healed:
					puff(hero.x, GY - 20, 26, ["#9dffb0", "#eafff0"], 50, -70, 1)
				mode = "cleared"
				endAt = vt
				for s in stands: # 칼이 다 들어가는 때: 악구의 안무가 끝나고 거두는 장과 넣는 장(1/3박씩)을 지난 뒤, 반 박 눈금에서
					var need: float = e.t + bt() * .5
					if hero.fx != null:
						need = maxf(need, hero.fx.e + bt() * (1.0 if hero.fx.k == "dash" else 3.0 if hero.fx.k == "ink" else fx_back(hero.fx) + 2.0 / 3))
					var T: float = ceil(need / (bt() * .5) - .01) * bt() * .5
					s.T = T if s.T == INF else maxf(s.T, T)
				if qte.is_empty():
					snd.muffle(true)
					if stands.is_empty():
						say("베었다", "#ffd75e")
				sset("far", maxi(sget("far", 0), g.stage + 1))
			"dead":
				mode = "dead"
				endAt = vt
				# 완주하지 못해도 가장 멀리 간 곳과 그때 점수를 남긴다(TODO 262)
				var far := far_best()
				newRec = false
				if g.stage + 1 > far[0] or (g.stage + 1 == far[0] and g.score > far[1]):
					newRec = far[0] > 0
					sset("far", [g.stage + 1, g.score])
				pick_tip()
				earn_moon(false)
				if Juice.on("tape"):
					snd.tape()
				else:
					snd.muffle(true)
				hero.an = "death"
				hero.t = vt

## 바람 악구(초승달·쌍월·질풍·돌개바람·천풍) 타격: 적 발밑에서 회오리가 솟아 적을 띄운다.
## 곡마다 띄우는 힘(v), 회오리 크기(sc)·길이(T), 공중에 붙잡는 시간(hold)이 다르다.
func gust_blow(x: float, i: int, L: bool, tg: Array, c) -> void:
	var id: String = hero.fx.get("id", "crescent") if hero.fx != null else "crescent"
	var v := 230.0
	var sc := 1.0
	var T := .55
	var hold := 0.0
	match id:
		"crescent":
			v = 240.0 if i == 0 else 200.0
		"twin":
			v = 200.0 if i == 0 else 330.0
			sc = 1.0 if i == 0 else 1.5
			T = .55 if i == 0 else .75
		"gale":
			v = 200.0 + i * 35
			sc = .9 + i * .15
		"whirl":
			sc = 1.7
			T = bt() * 1.3 if i == 0 else .5
			hold = bt() * 1.1 if i == 0 else 0.0
			v = 0.0 if i < 2 else 170.0
		"typhoon":
			v = [230.0, 250.0, 270.0, 360.0][mini(i, 3)]
			sc = 2.2 if L else 1.1 + i * .2
			T = .9 if L else .55
	var gr: int = 3 if id == "typhoon" and L else 1 if id == "twin" and i > 0 else {"whirl": 2, "typhoon": 2, "requiem": 4}.get(id, 0) # 회오리 모양(sprites_auto/악구연출)
	var arr: Array = tg if tg.size() else []
	for f in arr:
		var fx: float = foeX.get(f.id, x)
		slashes.append({"gust": 1, "x": fx, "t": 0.0, "T": T, "c": c, "sc": sc, "gr": gr})
		puff(fx, GY - 2, int(10 * sc), ["#7dea8c", "#d8ffe0"], 70 * sc, -220, .5)
		if f.d.has("boss"):
			continue
		if hold > 0:
			f.hold = vt + hold
		if v > 0:
			f.hold = 0.0
			# 공중에서 또 맞으면 다시 띄우되, 꼭대기가 화면 안(땅에서 85px)을 넘지 않게
			var ly: float = f.get("ly", 0.0)
			f.lv = -minf(v, sqrt(maxf(0.0, 85.0 + ly) * 1240.0))
	if arr.is_empty():
		slashes.append({"gust": 1, "x": x, "t": 0.0, "T": T, "c": c, "sc": sc, "gr": gr})

func fx_blow(k: String, x: float, i: int, L: bool, tg: Array, el) -> void:
	var y := GY - 28
	var c = KC[el] if el != null else "#ffb0c8" if k == "petal" else "#fff"
	if k == "ice":
		for f in tg:
			var fx: float = foeX.get(f.id, x)
			for j in range(7):
				slashes.append({"shard": 1, "x": fx - 18 + j * 6, "h": 12 + ((j * 7) % 5) * 6, "t": -j * .012, "T": .5, "c": "#74d8ff" if j % 2 else "#dff6ff"})
			f.ice = vt
	var bst := -1 # 화룡·뇌룡·불새 그림은 넣지 않음. 넣으려면 바꾸기 스크립트 뒤에 용새
	if bst >= 0: # 초승달과 벼락 대신 화룡·뇌룡·불새가 덮친다
		slashes = slashes.filter(func(q): return not q.has("beast"))
		slashes.append({"beast": bst, "p": i, "x": x, "t": 0.0, "T": bt() * 1.1, "c": c})
	if k == "dash":
		slashes.append({"line": 1, "x": x - 120, "x2": x + 130, "y": y + 2, "t": 0.0, "T": .34, "c": c})
		for j in range(4):
			ghosts.append({"x": hero.x + j * (x + 50 - hero.x) / 4, "an": "run", "f": j * 2, "t": .14 + j * .05, "c": "#ff5b6b"})
		if seen.get("draw", -1.0) == vt:
			impact = .06
	elif k == "moon" or k == "wind":
		gust_blow(x, i, L, tg, c if el != null else "#7dea8c")
	elif k == "bolt" and (bst < 0 or L):
		var arr: Array = tg if tg.size() else [null]
		for f in arr:
			slashes.append({"bolt": 1, "x": foeX.get(f.id, x) if f != null else x, "t": 0.0, "T": .28, "c": c, "seed": randf() * 99})
	elif k == "petal":
		cres(x + rnd(-10, 10), y + rnd(-12, 8), 26 + i * 5, rnd(-3, 3), rnd(-3, 3) + 2.4, 9, c, .22)
		puff(x, y, 10, ["#ffb0c8", "#ff7aa2", "#fff"], 90, 40, .9)
	elif bst < 0: # 불은 불꽃으로, 얼음은 연꽃·창·기둥으로(sprites_auto/악구연출)
		var sid: String = hero.fx.get("id", "") if hero.fx != null else ""
		for f in tg:
			var tx: float = foeX.get(f.id, x)
			if k == "fire":
				slashes.append({"flame": 1 if sid == "inferno" else 0, "x": tx, "t": 0.0, "T": .55, "c": c})
			else:
				slashes.append({"frost": {"frost": 0, "icicle": 4, "glacier": 1, "snow": 2}.get(sid, 3), "x": tx, "t": 0.0, "T": .5, "c": c})
	if k == "fire":
		for f in tg:
			puff(foeX.get(f.id, x), y, 14, ["#ff9b4a", "#ffd75e", "#ff4d2e"], 70, -80, .7)
	puff(x, y, 22 if L else 5 if Juice.on("calm") else 10, [c, "#fff"], 170 if L else 110, 180, .5) # 마지막 전까지는 절반만

func kill(e: Dictionary) -> void:
	var f: Dictionary = e.f
	var m: Dictionary = MAN[f.k]
	var x: float = foeX.get(f.id, 210.0)
	var y: float = GY - (26 if f.d.has("air") else 0) + f.get("ly", 0.0) # 띄워 올린 채 베면 그 높이에서 갈라져 떨어진다
	if Juice.on("flinch"): # 옆의 적이 움찔: 1/3박 동안 무릎을 굽힌 채 떨다가 앞으로 나온다
		for o in g.alive():
			o.landT = vt
			o.stay = vt + bt() / 3
			o.jt = now_ms
			o.jw = .8
	if last_foe(f):
		stands.append({"k": f.k, "weak": f.weak, "x": x, "ly": f.get("ly", 0.0), "lv": f.get("lv", 0.0), "air": 26 if f.d.has("air") else 0, "t0": e.t, "T": INF if g.u != null or g.queue.size() else e.t + bt()})
		slashes.append({"line": 1, "x": x - 60, "x2": x + 60, "y": y - m.top * .5, "t": 0.0, "T": .2, "c": "#fff", "tilt": rnd(-18, 18)})
		freeze = maxf(freeze, .06)
		return
	if mode != "book": # 도감은 되풀이해 보여 주므로 소리는 내지 않는다
		snd.kill()
	trauma = maxf(trauma, .5)
	freeze = maxf(freeze, .06)
	if f.d.has("boss") and m.an.has("death") and MAN.hero.an.has("iai_ready"):
		# 보스는 곧바로 쓰러지지 않고 비틀거린 채 서 있다 → 발도 QTE(필살기 중이면 필살기가 끝난 뒤)
		qte = {"k": f.k, "x": x, "y": y, "go": false}
		slashes.append({"line": 1, "x": x - 60, "x2": x + 60, "y": y - m.top * .5, "t": 0.0, "T": .2, "c": "#fff", "tilt": rnd(-18, 18)})
		puff(x, y - m.top * .5, 24, ["#b3203a", "#ff5b6b", "#5a0f22"], 110, 260, .7)
		freeze = .14
		impact = .06
		return
	if f.d.has("boss") and m.an.has("death"):
		# 보스는 갈라지지 않고 새로 그린 쓰러짐을 재생하며, 바닥에 눕기 전부터 먼지처럼 흩어진다(사용자 요청 12/24)
		falls.append({"k": f.k, "x": x, "y": y, "t": 0.0, "dust": 0.0})
	else:
		slice(f.k, f.weak, x, y)
	slashes.append({"line": 1, "x": x - 60, "x2": x + 60, "y": y - m.top * .5, "t": 0.0, "T": .2, "c": "#fff", "tilt": rnd(-18, 18)})
	puff(x, y - m.top * .5, 60 if f.d.has("boss") else 18, ["#b3203a", "#ff5b6b", "#5a0f22"], 130, 320, .8)
	if f.d.has("boss"):
		flash = .4
		impact = .09
		freeze = .14
		cut = {"im": "cut1", "t": vt, "T": bt() * 3, "c": "#ff5b6b", "name": "단죄"}

## 반으로 갈라져 떨어진다
func slice(k: String, weak: String, x: float, y: float) -> void:
	var m: Dictionary = MAN[k]
	slices.append({"k": k, "weak": weak, "x": x - (m.w - m.ax), "y": y - m.ay, "cx": m.w - m.ax, "cy": m.ay - m.top * .5, "t": 0.0, "kk": rnd(-.5, .5), "boss": Core.FOE[k].has("boss")})
	if slices[-1].kk == 0:
		slices[-1].kk = .2

## 스테이지의 마지막 적인가(보스는 따로 발도로 끝난다)
func last_foe(f: Dictionary) -> bool:
	if not Juice.on("click") or f.d.has("boss") or not g.alive().is_empty():
		return false
	return book.tab == book.JT if mode == "book" else g.wave >= Core.STAGES[g.stage].waves.size() - 1

## 마지막 적: 베인 줄도 모르고 서 있다가, 칼이 다 들어가는 박에 찰칵 소리와 함께 갈라진다
func stands_step(dt: float, t: float) -> void:
	for s in stands:
		if s.ly < 0 or s.lv < 0: # 떠 있었으면 그동안 땅에 내려선다
			s.lv += 620 * dt
			s.ly = minf(0.0, s.ly + s.lv * dt)
	for s in stands.filter(func(q): return t >= q.T - .004 or mode == "up"):
		var y: float = GY - s.air + s.ly
		var top: float = MAN[s.k].top * .5
		slice(s.k, s.weak, s.x, y)
		slashes.append({"line": 1, "x": s.x - 60, "x2": s.x + 60, "y": y - top, "t": 0.0, "T": .2, "c": "#fff", "tilt": rnd(-18, 18)})
		puff(s.x, y - top, 18, ["#b3203a", "#ff5b6b", "#5a0f22"], 130, 320, .8)
		trauma = maxf(trauma, .45)
		H12.S.k = "move" # 이 순간 칼이 다 들어간 자세가 된다
		H12.S.mv = "idle"
		snd.sheathe()
		if mode != "book":
			snd.kill()
			say("베었다", "#ffd75e")
	stands = stands.filter(func(q): return t < q.T - .004 and mode != "up")

## 발도 QTE
func qte_begin(t: float) -> void:
	var b := bt()
	qte.go = true
	qte.t0 = vt
	qte.b0 = int(ceil(t / b)) + QTE_LEAD
	qte.keys = []
	for i in range(QTE_N):
		qte.keys.append(QTE_KEYS[int(rnd(0, QTE_KEYS.length() - .001))])
	qte.i = 0
	qte.res = []
	cut = null # 마지막 악구의 이름 카드가 키 줄을 가리지 않게
	if Juice.on("hush"): # 치는 동안 곡이 한 걸음씩 물러난다
		snd.hush(.75)
	hero.an = "iai_ready"
	hero.t = vt

func qte_press(k: String, t: float) -> void:
	var target: float = (qte.b0 + qte.i) * bt()
	var d := t - target
	if d < -.3: # 너무 이른 입력(앞 키를 친 여운, 벤 순간 연타)은 무시
		return
	var gr: String = g.grade(d, 1.0)
	if k != qte.keys[qte.i] or gr == "off":
		qte_fail()
		return
	snd.note(k, t, gr)
	snd.hit("J", t) # 음표에서 떼어 낸 '탁'(TODO 287). 발도에서는 예전처럼 늘 함께 난다
	qte.res.append(gr)
	qte.i += 1
	if Juice.on("hush"):
		snd.hush(.75 - .1 * qte.i)
	puff(hero.x + 10, GY - 30, 6, ["#fff3cf", KC[k]], 60, -30, .4)
	if qte.i >= QTE_N:
		if mode != "book":
			sset("iaied", true)
		var bonus := 0
		for r in qte.res:
			bonus += {"perfect": 1500, "great": 1000, "good": 600}[r]
		g.score += bonus
		FIN_CUT = bt() * 5 # 넷째 박에 찰칵, 다섯째 박에 참격
		fin = {"k": qte.k, "x": qte.x, "y": qte.y, "t": clampf(d, -.12, .12), "bonus": bonus, "click": false, "cut": false, "fell": false}
		qte = {}
		hero.an = "iai"
		hero.t = vt

func qte_fail() -> void:
	# 놓치면 예전처럼 그 자리에서 쓰러진다(보너스 없음)
	falls.append({"k": qte.k, "x": qte.x, "y": qte.y, "t": 0.0, "dust": 0.0})
	flash = .4
	impact = .09
	cut = {"im": "cut1", "t": vt, "T": bt() * 3, "c": "#ff5b6b", "name": "단죄"}
	if Juice.on("hush"):
		snd.hush(1)
	snd.kill()
	qte = {}
	hero.an = "idle"
	hero.t = vt - 9
	_qte_done()

## QTE가 끝나면(성공·실패) 미뤄 둔 판 끝 처리를 이어 간다
func _qte_done() -> void:
	if mode == "cleared":
		snd.muffle(true)
		endAt = vt

var FIN_CUT := 1.74 # 발도가 시작될 때 다섯 박으로 정한다(sprites_auto/쿠노이치_12원칙). 예전 값: 베는 순간(발도·납도 0.48 + 정적 1.10 + 돌아서는 중간 자세 0.16)
const FIN_CUT_LEN := .90 # 공간 베기 길이

func fin_step(dt: float) -> void:
	fin.t += dt
	var ft: float = fin.t
	if ft >= bt() * 4 and not fin.click: # 칼이 다 들어가는 박(예전 .39초)
		fin.click = true
		snd.parry(st()) # 찰칵 — 납도
		if Juice.on("hush"): # 베기 전 한 박은 아무 소리도 없다
			snd.hush(0)
	if ft >= FIN_CUT and not fin.cut:
		fin.cut = true
		trauma = .75 # 베는 순간 화면 전체가 하얘진다(space_cut)
		if Juice.on("hush"): # 곡이 그 박에 한꺼번에 돌아온다
			snd.hush(1)
		if Juice.on("close"):
			lean = 0.0
		snd.kill()
		snd.weak(st())
	if ft >= FIN_CUT + FIN_CUT_LEN and not fin.get("card", false): # 이름 카드는 틈이 닫힌 뒤(하양과 검격을 가리지 않게)
		fin.card = true
		cut = {"im": "cut1", "t": vt, "T": bt() * 3, "c": "#fff3cf", "name": FIN_NAME}
	if ft >= FIN_CUT + bt() * 4 and not fin.fell: # 참격 네 박 뒤에 쓰러지기 시작(예전 1.80초)
		fin.fell = true
		falls.append({"k": fin.k, "x": fin.x, "y": fin.y, "t": 0.0, "dust": 0.0, "F": bt() * 4 / (MAN[fin.k].an.death[1] - 1), "E": FIN_FALL_END}) # 반 박에 한 장씩 천천히
	if fin.fell and falls.is_empty(): # 적이 사라진 뒤 수묵 화면이 풀린다
		if not fin.has("out"):
			say("+%s" % num(fin.bonus), "#ffe27a")
		fin.out = fin.get("out", 0.0) + dt
	if fin.get("out", 0.0) >= INK_OUT:
		fin = {}
		if mode == "cleared":
			snd.muffle(true)
			endAt = vt - .9

# ---------- 입력
func set_full(on: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)

## 처음 화면에서 설정이 무엇인지 한 줄로 2.5초 보여 준다(TODO 251·265)
func tip(s: String, on: bool) -> void:
	tipT = vt
	tipS = s
	tipC = "#9dffb0" if on else "#d9d2e6"

var last_key := "" # 시험용: 마지막으로 들어온 키
var last_ts := 0 # 시험용: 그 키를 누른 때
var count_keys: Array = [] # 박을 세는 동안, 이어지기 바로 앞에 친 키 [키, 친 때]

func key(k: String, ts: int) -> void:
	last_key = k
	last_ts = ts
	if dbg.key(self, k): # 디버그 모드(` 키) — 켤 수 있을 때만 키를 가져간다
		return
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
			if Juice.on("start"):
				open_ms = now_ms
				open_rest = -1
				snd.draw_blade()
		elif k == "E":
			easy = not easy
			sset("easy", easy)
			snd.ui(1)
			tip("쉬움: 적 체력 75%, 맞는 피해 절반, 넉넉한 박자" if easy else "보통: 적의 체력과 피해가 그대로예요", easy)
		elif k == "N" and deepMax:
			depth = (depth + 1) % (deepMax + 1)
			sset("depth", depth)
			snd.ui(1)
			tip("깊이 %d: 적 체력 +%d%%, 맞는 피해 +%d%%" % [depth, depth * 15, depth * 10] if depth else "깊이 0: 더해지는 것 없이 달려요", depth > 0)
		elif k == "C":
			mode = "calib"
			calib = []
			snd.play("road")
			snd.level(1)
		elif k == "G":
			guide = not guide
			sset("guide", guide)
			snd.ui(1)
			tip("추천 음표: 칠 만한 악구를 악보에 흐리게 보여 줘요", guide)
		elif k == "V":
			shakeOn = not shakeOn
			sset("shake", shakeOn)
		elif k == "X":
			keyAll = not keyAll
			sset("keyall", keyAll)
			snd.ui(1)
		elif k == "M" or k == "F":
			vol_step(k)
		elif k == "B":
			book.open(self)
			snd.ui(1)
		elif k == "T":
			open_train()
			snd.ui(1)
		elif k == "Q" and OS.get_name() != "Web" and not bot:
			quit_clean()
		return
	if mode == "train":
		if k == "Escape" or k == "Q" or k == "T":
			to_title()
			snd.ui(0)
		elif k == "W" or k == "ArrowUp":
			trainSel = posmod(trainSel - 1, Core.TRAIN.size())
			snd.ui(0)
		elif k == "S" or k == "ArrowDown":
			trainSel = posmod(trainSel + 1, Core.TRAIN.size())
			snd.ui(0)
		elif k == "J" or k == "K" or k == "Enter" or k == " ":
			train_buy(trainSel)
		elif k == "R":
			train_reset()
		return
	if mode == "book": # 도감(scripts/book.gd)
		book.key(self, k)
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
		if mode == "play" or paused or iai_busy():
			pause(not paused)
		return
	if paused:
		if k == "M" or k == "F":
			vol_step(k)
		elif k == "V": # 게임 중에도 흔들림·번쩍임을 끌 수 있게(처음 화면과 같은 저장값, TODO 249)
			shakeOn = not shakeOn
			sset("shake", shakeOn)
			snd.ui(1)
		elif k == "ArrowLeft" or k == "ArrowRight": # 게임 중 박자 보정을 5ms씩(처음 화면 C 박자 맞추기와 같은 저장값, TODO 250)
			cal = clampf(snappedf(cal + (-.005 if k == "ArrowLeft" else .005), .001), -.5, .5)
			sset("cal", cal)
			snd.ui(0)
		elif k == "R":
			pause(false, true)
			new_run()
		elif k == "Q":
			pause(false, true)
			to_title()
		return
	if count_to > 0: # 쉼표에서 돌아와 박을 세는 동안(ESC로 다시 쉴 수만 있다). 이어지기 바로 앞에 친 키는 이어진 뒤에, 친 때 그대로 판정한다(TODO 307)
		if mode == "play" and count_to - now_ms < 150 and k.length() == 1 and " WASDJKL".contains(k):
			count_keys.append([k, ts])
		return
	if (mode == "play" or mode == "cleared") and (qte.get("go", false) or not fin.is_empty()):
		if qte.get("go", false) and k.length() == 1 and "WASDJK".contains(k):
			qte_press(k, snd.time(ts) - cal)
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
	if mode == "up" and pickT >= 0: # 고른 카드를 보여 주는 반 박 동안은 받지 않는다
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
		elif k == "T":
			open_train()
			snd.ui(1)
		elif k == "R" or k == "Enter" or k == "J" or k == " ":
			new_run()

func end_cal() -> void:
	var a: Array = calib.slice(3)
	a.sort()
	if a.size() >= 6:
		cal = cl(a[a.size() >> 1], -.5, .5)
		sset("cal", cal)
	to_title()

func to_title() -> void:
	font_flush = true
	qte = {} # 발도 도중 쉼표에서 Q로 나와도 연출·소리가 처음 화면에서 이어지지 않게
	fin = {}
	falls = []
	mode = "title"
	snd.play("road")
	snd.level(2)
	snd.muffle(true)
	endAt = vt

## now: 세지 않고 바로
func pause(p: bool, now := false) -> void:
	paused = p
	count_to = 0.0
	if not p and not now and Juice.on("count") and fin.is_empty() and snd.cur != null and (mode == "play" or qte.get("go", false)):
		count_in() # 소리와 규칙은 다 셀 때까지 멈춘 채
		return
	snd.pause(p)

## 쉼표에서 돌아올 때 세 박을 센 뒤 이어 간다(손맛 count). 셋째 박 다음에 곡의 다음 박이 오도록 맞춘다
func count_in() -> void:
	var b := bt()
	count_ms = now_ms + 150
	count_to = count_ms + (3 * b - (ceil(st() / b) * b - st())) * 1000
	count_n = 0
	count_keys = []

## 세는 중이면 참. 다 세면 소리를 이어 튼다
func count_step() -> bool:
	if count_to <= 0:
		return false
	if now_ms >= count_to:
		count_to = 0.0
		if mode != "book":
			snd.pause(false)
			for x in count_keys:
				key(x[0], x[1])
			count_keys = []
		return false
	var n := int((now_ms - count_ms) / (bt() * 1000)) + 1 if now_ms >= count_ms else 0
	if n > count_n and n <= 3:
		count_n = n
		snd.tick(0)
	return true

## 강화 카드 놓기(손맛 deal): 곡의 4분의 1박마다 한 장씩, 한 장에 한 음씩 높아진다
func deal() -> void:
	var q := bt() / 4
	dealAt = vt + ceil(st() / q) * q - st()
	deal_n = 0

func deal_step() -> void:
	if offers != null and Juice.on("deal") and deal_n < offers.size() and vt >= dealAt + deal_n * bt() / 4:
		snd.tick(deal_n)
		deal_n += 1

func choose(i: int) -> void:
	if offers == null or i >= offers.size() or pickT >= 0:
		return
	if Juice.on("pick"): # 고른 카드가 눌렸다 떠오르고 나머지는 물러난 뒤에(반 박) 넘어간다
		sel = i
		pickT = vt
		snd.ui(3)
		return
	snd.ui(3)
	choose_now(i)

func choose_now(i: int) -> void:
	pickT = -1.0
	g.choose(offers[i])
	picks -= 1
	if picks > 0:
		offers = g.offers()
		sel = 1
		upAt = vt
		deal()
		return
	offers = null
	if Juice.on("gate"): # 쉼터 그림이 베여 갈라지며 다음 스테이지가 열린다
		open_ms = now_ms
		open_rest = g.stage
		snd.draw_blade()
	start_stage(g.stage + 1)

## 음량 한 단계 내리기(100 → 75 → 50 → 25 → 0 → 100%). M 곡, F 효과음. 저장하고 바로 반영, 효과음은 바뀐 크기로 한 번 들려준다
func vol_step(k: String) -> void:
	var v: float = mvol if k == "M" else svol
	var i := 0
	for j in range(VOLS.size()):
		if absf(VOLS[j] - v) < absf(VOLS[i] - v):
			i = j
	v = VOLS[(i + 1) % VOLS.size()]
	if k == "M":
		mvol = v
		sset("mvol", v)
	else:
		svol = v
		sset("svol", v)
	snd.set_volumes(mvol, svol)
	snd.ui(1)

func text_w(s: String, sz: float) -> float:
	if s.contains("["): # 글쇠 그림이 섞인 줄(sprites_auto/글쇠안내)
		return keys_w(s, sz)
	return font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(jr(12 * sz * S))).x / S

## 이어 붙인 글(segs) 가운데 x 가 닿은 것의 번호. 없으면 -1. cx 는 가운데 맞춤의 중심
func seg_at(segs: Array, x: float, cx: float, sz: float) -> int:
	var at := cx - text_w("".join(segs), sz) / 2
	for i in range(segs.size()):
		var ww := text_w(segs[i], sz)
		if x >= at - 3 and x < at + ww - 3:
			return i
		at += ww
	return -1

## 처음 화면 왼쪽 줄에서 누른 글의 키(없으면 빈 글 → 판을 시작)
func title_click(x: float, y: float) -> String:
	if x < 26 or x > 280:
		return ""
	if y > 121 and y <= 136 and deepMax:
		return "N"
	if y > 153 and y <= 169:
		var ow := text_w("[O] 오프닝 다시 보기   ", .9) if opBuf else 0.0
		if x < 30 + ow:
			return "O"
		var bw := ow + text_w("[B] 도감   ", .9)
		if x < 30 + bw:
			return "B"
		return "T" if x < 30 + bw + text_w("[T] 수련", .9) + 4 else ""
	if y > 169 and y <= 185:
		var x1 := 30 + text_w("[ESC] 쉼표 ", .9)
		var x2 := 34 + text_w("[ESC] 쉼표   [F11] 전체 화면", .9)
		if x > x1 and x < x2:
			return "F11"
		if OS.get_name() != "Web" and x >= x2 and x < 34 + text_w("[ESC] 쉼표   [F11] 전체 화면   [Q] 끝내기", .9):
			return "Q"
	if y > 202 and y <= 217 and x < 34 + text_w("[X] 약점 글쇠 늘 보이기 끔", .9):
		return "X"
	return ""

## 쉼표 화면에서 누른 글의 키. 빈 곳은 계속(TODO 260)
func pause_click(x: float, y: float) -> String:
	var k := pause_hit(x, y)
	return k if k != "" else "Escape"

func pause_hit(x: float, y: float) -> String:
	if y > 137 and y <= 153:
		return ["Escape", "R", "Q", ""][seg_at(["[ESC] 계속    ", "[R] 처음부터    ", "[Q] 처음 화면   "], x, 240, 1)]
	if y > 157 and y <= 173 and absf(x - 240) < 90:
		return "M" if x < 235 else "F"
	if y > 175 and y <= 191:
		return ["V", "ArrowLeft", "ArrowRight", "ArrowRight", ""][seg_at(["[V] 흔들림·번쩍임 %s   " % ("켬" if shakeOn else "끔"), " [←]", " [→]", " 박자 %s%dms" % ["+" if cal >= 0 else "", int(jr(cal * 1000))]], x, 240, .92)]
	return ""

func vol_ui(x: float, y: float, al: String) -> void:
	var s := ("M 곡 %d%%    F 효과음 %d%%" if touch else "[M] 곡 %d%%   [F] 효과음 %d%%") % [int(roundf(mvol * 100)), int(roundf(svol * 100))]
	keyline(s, x, y, "#b8b0c8", .9, al)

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
		KEY_QUOTELEFT: return "Backquote" # 디버그 모드 켜고 끄기(숫자 1 왼쪽)
	return ""

func _input(ev: InputEvent) -> void:
	var ts := Time.get_ticks_usec()
	if ev is InputEventKey:
		if not ev.pressed or ev.echo:
			return
		if ev.ctrl_pressed or ev.meta_pressed or ev.alt_pressed:
			return
		ts = snd.key_ts(ev.physical_keycode, ts)
		var k := _keyname(ev)
		get_viewport().set_input_as_handled()
		boot()
		if mode != "load" and k != "":
			key(k, ts)
	elif ev is InputEventMouseMotion:
		mpos = make_input_local(ev).position / S
		mmove = Time.get_ticks_msec() / 1000.0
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
		key("Escape" if touch else pause_click(x, y), ts)
		return
	if mode == "title" and not touch and y < 218: # 왼쪽 줄들은 글을 누르면 그 키와 같다(TODO 259)
		var tk := title_click(x, y)
		if tk != "":
			key(tk, ts)
			return
	if mode == "title":
		if y > 218 and y < 234:
			key("E" if x < 96 else "G" if x < 208 else "C" if x < 336 else "V", ts)
			return
		if y > 186 and y < 202 and x < 190: # 음량 줄: 왼쪽 곡, 오른쪽 효과음
			key("M" if x < (86 if touch else 99) else "F", ts)
			return
		key("Enter", ts)
		return
	if mode == "calib":
		key("J", ts)
		return
	if mode == "train":
		for i in range(Core.TRAIN.size()):
			var ry := 68.0 + i * 29.0
			if x >= 54 and x <= 426 and y >= ry and y <= ry + 24:
				trainSel = i
				train_buy(i)
				return
		if y > 238:
			var seg := seg_at(["[W] [S] 고르기   ", "[J] 올리기   ", "[R] 되돌리기   ", "[ESC] 처음 화면"], x, 240, .88)
			if seg == 2:
				train_reset()
			elif seg == 3:
				to_title()
				snd.ui(0)
		return
	if mode == "book":
		book.click(self, x, y)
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
	# 보스 발도 QTE: 보스 판은 벤 순간 "cleared"가 되므로 그때도 터치 단추를 키로 바꾼다(QTE에 나오는 W·A·S·D·J 단추만)
	var qgo: bool = qte.get("go", false) and (mode == "play" or mode == "cleared")
	if (mode == "play" or qgo) and touch:
		for b in TB:
			if qgo and not QTE_KEYS.contains(b[0]):
				continue
			var hit: bool = (absf(x - b[1]) < 50 and absf(y - b[2]) < 15) if b[0] == " " else Vector2(x - b[1], y - b[2]).length() < 19
			if hit:
				key(b[0], ts)
				return
		return
	if mode == "dead" or mode == "win":
		var rc := "" if touch else result_click(x, y)
		key(rc if rc == "Q" or rc == "T" else "R", ts)

## 결과 화면에서 누른 글의 키. 'Q 처음 화면'과 'T 수련'만 다르고 나머지는 다시 달리기(TODO 276)
func result_click(x: float, y: float) -> String:
	var ty := 242.0 if mode == "win" else 248.0
	if y < ty - 11 or y > ty + 5 or vt < endAt + 1.1:
		return ""
	return ["J", "T", "Q", ""][seg_at(["[J] 다시 달리기    ", "[T] 수련    ", "[Q] 처음 화면"], x, 240, .95)]

# ---------- 마우스 화살표(TODO 277): 누를 수 있는 글 위에서는 손 모양, 연주 중 2초 동안 가만두면 숨긴다
var mpos := Vector2(-9, -9)   # 마지막 마우스 자리(480×270)
var mmove := -9.0             # 마지막으로 움직인 때(초)
var mhand := false
var mhide := false
var mwas := ""                # 마지막으로 살핀 화면과 자리

func hot(x: float, y: float) -> bool:
	if paused:
		return pause_hit(x, y) != ""
	match mode:
		"title":
			return title_click(x, y) != "" or (y > 218 and y < 234) or (y > 186 and y < 202 and x > 26 and x < 190)
		"book":
			return book.hot(x, y)
		"train":
			return (x >= 54 and x <= 426 and y >= 68 and y <= 68 + Core.TRAIN.size() * 29) or y > 238
		"up":
			return (x > 380 and y > 242) or (y > 62 and y < 214 and range(3).any(func(i): return x > 24 + i * 146 and x < 164 + i * 146))
		"dead", "win":
			return result_click(x, y) != ""
	return false

func cursor_step() -> void:
	if touch:
		return
	var h: bool = not paused and (mode == "play" or mode == "cleared" or mode == "open") and Time.get_ticks_msec() / 1000.0 - mmove > 2.0
	if h != mhide:
		mhide = h
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if h else Input.MOUSE_MODE_VISIBLE
	var here := "%s%s%s%s" % [mode, paused, mpos, vt > endAt + 1.1]
	if here == mwas:
		return
	mwas = here
	var on := hot(mpos.x, mpos.y)
	if on != mhand:
		mhand = on
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if on else Input.CURSOR_ARROW)

## 깨끗하게 끝내기: 소리를 먼저 멈추고 오디오 스레드가 정리할 두 프레임을 기다린 뒤 끝낸다
func quit_clean() -> void:
	snd.stop_all()
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_clean.call_deferred()
	# 웹에서는 APPLICATION_FOCUS_OUT이 오지 않고 캔버스의 blur가 WM_WINDOW_FOCUS_OUT으로 온다
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		focus_lost()

func focus_lost() -> void:
	if (mode == "play" or iai_busy()) and not paused and not bot:
		pause(true)

## 보스 발도(QTE·연출) 중인가. 보스 판은 보스 하나라 벤 순간 "cleared"가 되지만, 이때도 쉼표가 걸려야 한다
func iai_busy() -> bool:
	return (mode == "play" or mode == "cleared") and (not qte.is_empty() or not fin.is_empty())

## 웹: 탭을 숨기면(다른 탭, 창 최소화) 브라우저가 그리기를 멈추는데 소리는 계속 나서 박자가 어긋난다. 숨겨지면 쉼표
var _vis_cb = null
func _web_hooks() -> void:
	if not OS.has_feature("web"):
		return
	_vis_cb = JavaScriptBridge.create_callback(func(_a):
		var is_hidden = JavaScriptBridge.eval("document.hidden", true)
		if is_hidden:
			focus_lost())
	var doc = JavaScriptBridge.get_interface("document")
	doc.addEventListener("visibilitychange", _vis_cb)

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
var INK_MOON: Texture2D = load("res://art/ink_moon.png") # 진혼곡의 달(sprites_auto/고침_v11)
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
		if [1, 2, 4, 5].has(bi): # 배경 속 불과 극광(sprites_auto/배경불): 바뀌는 점만 담은 덧그림을 박에 맞춰 뚝뚝
			var bga: Texture2D = I["bga%d" % bi]
			w.image(bga, 0, posmod(int(floorf(t / b * (.5 if bi == 2 else 2.0))), 4) * 216, 384, 216, -jr(32 - 32 * cos(scroll * .0011)), -26, 384, 216)
	if not ult_on and g != null and g.dare and mode != "up" and [1, 2, 3].has(bi): # 달의 시험을 켠 판은 하늘에 붉은 달(sprites_auto/붉은달)
		w.image(I["dare_moon"], (bi - 1) * 64, 0, 64, 64, [161, 162, 175][bi - 1] - jr(32 - 32 * cos(scroll * .0011)), [18, 22, 15][bi - 1] - 26, 64, 64)
	w.set_transform(2, 0, 0, 2, -VX * 2, -VY * 2)
	var pal: Array = [["#0c2a3a", "#071722", "#04101a"], ["#3a1220", "#22091a", "#12060f"], ["#2a1a52", "#170f38", "#0c0822"], ["#1b3f42", "#0d2226", "#071517"], ["#14262c", "#0a1418", "#050b0e"], ["#22123f", "#120926", "#080414"]][bi]
	# 가까운 층(소품 도트 — sprites_auto/소품): 뒤 소품은 스테이지마다 5가지, 등롱은 박자에 맞춰 밝아진다
	if not ult_on:
		var pt: Texture2D = I["prop%d" % bi]
		var pw := pt.get_width() / 5.0
		var pn := 3 if bi == 1 else 1 # 불타는 성하만 지붕 불 세 장(반 박마다 한 장)
		var pth := pt.get_height() / float(pn)
		var pf := posmod(int(floorf(t / b * 2)), pn)
		for i in range(9):
			var x := roundf(fposmod(i * 74.0 - scroll * .35, 666.0) - 60)
			w.image(pt, ((i * 37) % 5) * pw, pf * pth, pw, pth, x + 3 - pw / 2, GY - pth, pw, pth)
	var lk := 2 if bi == 4 else (1 if bi % 3 == 2 else 0) # 등롱 종류: 처마 등롱, 보랏빛 석등, 성의 화로
	var gk := (3 if lk == 1 else 0) + (2 if beat > .55 else (1 if beat > .2 else 0))
	var lt: Texture2D = I["lantern"]
	var lw := lt.get_width() / 3.0
	var lh := float(lt.get_height())
	var sw := lamp_sway()
	for i in range(5):
		var x := roundf((fposmod(i * 140 - scroll * .7, 700) - 60) * 2) / 2
		w.alpha = minf(1, .5 + beat * .5 + lv * .04) * (1 - absi(sw) * .12) * (1.0 if fin.is_empty() or fin.t < FIN_CUT else floorf(fin.get("out", 0.0) / INK_OUT * 3.0) / 3.0) # 먹 화면에서는 빛무리가 검은 얼룩이 되므로 뺀다(sprites_auto/고침)
		w.image(I["glow"], gk * 44, 0, 44, 44, x - 21, GY - [55, 58, 60][lk], 44, 44)
		w.alpha = 1
		if sw == 0 or lk == 1:
			w.image(lt, lk * lw, 0, lw, lh, x + 1 - lw / 4, GY - lh / 2, lw / 2, lh / 2)
		elif lk == 0: # 처마에 매단 등(왼쪽 26칸, 38~57줄)만 흔들린다
			var ax := x + 1 - lw / 4
			var ay := GY - lh / 2
			w.image(lt, 0, 0, lw, 38, ax, ay, lw / 2, 19)
			w.image(lt, 26, 38, lw - 26, 19, ax + 13, ay + 19, (lw - 26) / 2, 9.5)
			w.image(lt, 0, 57, lw, lh - 57, ax, ay + 28.5, lw / 2, (lh - 57) / 2)
			w.image(lt, 0, 38, 26, 19, ax + sw * .5, ay + 19, 13, 9.5)
		else: # 화로: 불꽃의 윗부분일수록 크게 눕는다(0~53줄)
			var ax := x + 1 - lw / 4
			var ay := GY - lh / 2
			for q in range(6):
				w.image(lt, lk * lw, q * 9, lw, 9, ax + roundf(sw * (6 - q) / 4.0) * .5, ay + q * 4.5, lw / 2, 4.5)
			w.image(lt, lk * lw, 54, lw, lh - 54, ax, ay + 27, lw / 2, (lh - 54) / 2)
	w.fill_rect(0, GY, W, H - GY, pal[1])
	w.fill_rect(0, GY, W, 2, ["#2f6a6a", "#8a3b2c", "#6a55b8", "#4b8580", "#a85a2c", "#b04dff"][bi])
	var gnd: bool = fin.is_empty() or fin.t < FIN_CUT or fin.has("out") # 먹 화면에서는 종이의 여백을 그대로 둔다
	for i in range(3 if gnd else 0): # 앞쪽 땅(sprites_auto/앞쪽땅): 240점 폭의 그림을 이어 붙여 걷는 만큼 흐른다
		w.image(I["ground"], 0, bi * 40 + 2, 240, 38, roundf(i * 240 - fposmod(scroll, 240.0) - 60), GY + 2, 240, 38)
	for i in range(40):
		var x := fposmod(i * 29 - scroll, 1160) - 60
		var c = pal[0] if i % 3 else pal[2]
		if not gnd:
			w.fill_rect(x, GY + 3 + (i * 7) % 9, 12 + (i % 4) * 5, 1, c)
	for i in range(5): # 땅 위의 풀·돌
		w.image(I["fringe"], 0, bi * 10, 120, 10, roundf((fposmod(i * 120 - scroll, 600) - 90) * 2) / 2, GY - 10, 120, 10)
	if tone > .02 and not ult_on:
		w.save()
		w.set_transform(2, 0, 0, 2, 0, 0)
		w.backbuffer_item(SAT, Rect2(0, 0, 640, 360))
		w.fill_rect(0, 0, 320, 180, Color(1, 1, 1, tone))
		w.use(null)
		w.restore()
	if ult_on and mode != "up":
		UltFX.back(w, g.u, t, b, VX, VY, GY, g.stage)
	elif ink != null:
		var u: float = (t - ink.e) / b
		if u > 2.6:
			ink = null
		else:
			w.save()
			w.set_transform(2, 0, 0, 2, 0, 0)
			w.fill_rect(0, 0, 320, 180, "#0a070f")
			var ir := clampi(roundi(u * 8), 0, 21) # 바다 무늬 도트 달, 반지름 20~62(sprites_auto/고침_v11)
			w.image(INK_MOON, ir % 11 * 136, 136 if ir > 10 else 0, 136, 136, 102, 6, 136, 136)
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

## 악구 마무리의 안무가 제자리로 돌아가기 시작하는 박
func fx_back(F: Dictionary) -> float:
	return 1.0 if F.k == "dash" else 1.15 if F.k == "moon" else 3.1 if F.k == "ink" else .5 + F.n * .5

## 큰 한 방 뒤 등불이 흔들린 폭(점). 1/6박마다 한 번씩만 움직이고 1.3박쯤에 멎는다
func lamp_sway() -> int:
	var a := floorf((vt - gust_t) / bt() * 6) / 6
	if a >= 1.34 or a < 0 or not Juice.on("lamp") or not shakeOn:
		return 0
	return roundi(4 * gust_p * (1 - a / 1.4) * cos(a * TAU * 1.5))

# ---------- 화면: 배우들
func actors(dt: float, t: float) -> void:
	var b := bt()
	for s in slashes: # 화룡·뇌룡·불새는 캐릭터 뒤로 지나간다(sprites_auto/악구연출). 타격마다 자리를 옮기고 사이를 잇는 장은 없다
		if s.has("beast"):
			var bf: int = 2 if s.t / s.T > .62 else int(s.p) % 2 # 두 자세를 번갈아, 끝에는 흩어짐
			var bp: Vector2 = [[Vector2(-52, -42), Vector2(4, -46), Vector2(44, -42), Vector2(60, -42)], [Vector2(-50, -78), Vector2(-4, -50), Vector2(32, -58), Vector2(62, -48)], [Vector2(-20, -44), Vector2(2, -66), Vector2(8, -76), Vector2(8, -76)]][s.beast][mini(s.p, 3)]
			w.use(null)
			w.alpha = 1
			w.image(I["fx_beast"], bf * 160, int(s.beast) * 100, 160, 100, roundf(s.x + bp.x) - 80, roundf(GY + bp.y) - 50, 160, 100)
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
				f.arrT = vt # 달려와 멈추는 때(sprites_auto/적_12원칙)
			else:
				x = tx if x == null else x if vt < f.get("stay", -9.0) else x + (tx - x) * minf(1, dt * 9)
			if g.u != null and g.u.kind == "W" and t < g.u.fin + b * 2.5:
				f.ly = f.get("ly", 0.0) + (-46 - f.get("ly", 0.0)) * dt * 4
				f.lv = 0.0
			elif vt < f.get("hold", 0.0):
				f.ly = f.get("ly", 0.0) + (-50 + sin(vt * 9) * 4 - f.get("ly", 0.0)) * minf(1, dt * 6)
				f.lv = 0.0
			elif f.get("lv", 0.0) or f.get("ly", 0.0) < 0:
				f.ly = f.get("ly", 0.0) + f.get("lv", 0.0) * dt
				f.lv = f.get("lv", 0.0) + 620 * dt
				if f.ly >= 0:
					if f.lv > 150:
						f.landT = vt # 땅에 닿은 때(sprites_auto/적_12원칙)
					f.ly = 0.0
					f.lv = 0.0
			var since: float = vt - f.get("hx", -9.0)
			if not f.has("_h"): # 막 나타난 적은 맞은 것이 아니다
				f._h = f.hitT
			if f.hitT != f._h:
				f._h = f.hitT
				f.hx = vt
				var pd := float(f.get("push", 7.0)) * (.4 if boss else 1.0) # 세게 맞을수록 멀리 밀린다(TODO 257)
				if Juice.on("hold"): # 1/6박은 제자리에서 버티며 떨고, 그다음에 밀려난다
					f.pd = pd
					f.pt = vt + b / 6
				else:
					x += pd
			if f.get("pd", 0.0) > .05 and vt >= f.pt: # 남은 거리를 서너 장에 걸쳐 빠르게(끝으로 갈수록 느리게)
				var mv: float = f.pd * (1 - exp(-dt / .03))
				x += mv
				f.pd -= mv
			foeX[f.id] = x
			var nx = null
			for s in g.strikes:
				if s.done == null and is_same(s.foe, f) and s.T - t < b * 1.2:
					nx = s
					break
			if nx == null:
				for s in g.strikes:
					if is_same(s.foe, f) and (s.done == "hit" or s.done == "parry") and t - s.T < b: # 친 뒤 한 박 동안 자세를 되돌린다
						nx = s
						break
			var pv = null # 연달아 칠 때 방금 친 공격의 휘두르는 장을 잠깐 보이고 다음 준비로 넘어간다. 두 가지 공격이 있으면 번갈아(sprites_auto/고침)
			var held := false
			for s in g.strikes:
				if is_same(s.foe, f) and (s.done == "hit" or s.done == "parry") and t - s.T < .3:
					pv = s
			if pv != null and nx != null and nx.done == null:
				held = t - pv.T < minf(.25, (nx.T - pv.T) * (1.0 / 3 if nx.T - pv.T < b * .8 else .5)) # 반 박 사이로 연달아 칠 때는 침·치켜듦·던짐을 1/6박씩
				if held:
					nx = pv
				elif f.get("pvT", -1.0) != pv.T:
					f.pvT = pv.T
					f.alt = not f.get("alt", false)
			var man: Dictionary = MAN[f.k]
			var ni: int = man.an.idle[1]
			var fan := "idle"
			var ffr := fposmod(fmod(t / b * (ni / 2.0), ni) + 99, ni)
			var dx := 0.0
			if nx == null and f.has("alt2"): # 다음 공격의 자세는 지금 공격이 다 끝난 뒤에 바꾼다(sprites_auto/고침)
				f.alt = f.alt2
				f.erase("alt2")
			var A := "atk2" if f.get("alt", false) else "atk"
			var an2 := A if man.an.has(A) else "atk"
			if man.an.has("atkb") and not f.guard: # 방패가 부서진 뒤
				an2 = "atkb"
			var hf: float = {"spear": 3, "ronin": 2 if an2 == "atk2" else 4, "goblin": 6, "eye": 6, "skull": 6, "shroom": 6, "king": 2, "sorcerer": 4}[f.k]
			if g.break_until > t and boss:
				fan = "stun"
				ffr = t / b / 4
			elif nx != null and not (nx.done != null and t - nx.T > b / 6 - .004 and since < t - nx.T + .06): # 치고 나서 맞았으면(쳐내기에 되맞은 것도) 1/6박 뒤부터 맞은 동작으로
				var d: float = nx.T - t
				fan = an2
				if d > 0:
					var p := 1 - d / (b * 1.2)
					ffr = p * hf * .98
					dx = p * 8 if p < .8 else 8 - (p - .8) / .2 * 34
				else:
					ffr = hf - d * 14
					dx = -26 * maxf(0, 1 + d * 4)
				if d < -.2 and not held:
					f.alt2 = randf() < .5
			elif k < 1:
				fan = "grun" if f.guard else "run" # 방패를 든 적은 방패를 앞세우고 달려온다
				ffr = fmod(t / b * 4, man.an.run[1])
			elif f.get("ly", 0.0) < -8 and not f.guard: # 바람에 떠오를 때는 젖혀진 장, 떨어질 때는 배를 접은 장(예전에는 선 자세로 떠 있었다)
				fan = "hit"
				ffr = 0.0 if f.get("lv", 0.0) <= 0 else b * 14 * .4
			elif vt - f.get("landT", -9.0) < b / 3 and f.get("hx", -9.0) < f.landT and not f.guard: # 땅에 닿으면 1/3박 동안 무릎을 굽힌다
				fan = "stop"
				ffr = 0.0
			elif vt - f.get("arrT", -9.0) < (b * .65 if boss else b * .45) and since >= b: # 적마다 고유한 첫 등장 자세(12/30)
				fan = "intro"
				ffr = 0.0
			elif since < b and not (f.guard and man.an.has("guard")): # 막고 있으면 방패를 든 채
				fan = "hit"
				ffr = since * 14
			elif f.guard:
				fan = "guard"
			dx = minf(dx, f.get("dx0", 0.0) + dt * 420) # 물러설 때 한 장에 훌쩍 건너뛰지 않게(sprites_auto/고침)
			f.dx0 = dx # 떨림(아래)은 여기 넣지 않는다
			var y: float = GY + f.get("ly", 0.0) - ((26 + sin(t / b * 3.14) * 4) if f.d.has("air") else 0.0) + (-absf(sin(t / b * 3.14)) * 10 if (k < 1 and f.k == "shroom") else 0.0)
			var sy := 1 - pow(1 - fposmod(t / b, 1.0), 3) * .05
			if fan == "intro":
				var idur := b * .65 if boss else b * .45
				var ip := cl((vt - f.get("arrT", -9.0)) / idur)
				if f.k == "eye":
					y -= (1.0 - ip) * 14.0
				elif f.k == "sorcerer":
					y -= (1.0 - ip) * 10.0
				elif f.k == "shroom" or f.k == "goblin":
					sy -= (1.0 - ip) * .07
			var ja: float = (now_ms - f.get("jt", -1e9)) / 1000.0 # 맞은 뒤 지난 진짜 시간(멈칫하는 동안에도 떨린다)
			if ja < b / 3 and not paused: # 1/3박 동안 서서히 잦아든다
				var jk: float = float(f.jw) * (1 - ja * 3 / b)
				if shakeOn and Juice.on("shake"):
					var jd := roundf(jk * (.6 if boss else 1.0) * 2) / 2 * (1 if int(ja * 60) % 4 < 2 else -1) # 점 하나(반 칸)까지
					if Juice.on("air") and (f.d.has("air") or f.get("ly", 0.0) < -4): # 디딘 땅이 없으면 위아래로
						y += jd
					else:
						dx += jd
				if Juice.on("squash"):
					sy -= .035 * jk # 맞은 순간 윗몸이 눌렸다 펴진다
					f.sq = jk # 시험용
			w.use(null)
			w.begin_path()
			# 발밑 그림자: 적 v15는 때릴 때 두 발을 크게 벌려, 그때는 그림자를 넓힌다(여왕 치마는 서 있을 때도 넓다) — 스프라이트 대화 v15 README의 한 줄
			w.ellipse(x + dx, GY + 2, {"king": 24, "sorcerer": 24}.get(f.k, 13) + (9 if fan.begins_with("atk") and ffr >= hf - 1 and ffr < hf + 4 else 0), 3, 0, 0, 7)
			w.fill(Color(0, 0, 0, .35))
			for q in range(2):
				spr(w, f.k, fan, ffr, x + dx + (1 if q else -1), y, true, tinted(f.k, KC[f.weak], .7 if boss else .4, sy))
			spr(w, f.k, fan, ffr, x + dx, y, true, dyed(f.k, f.weak, sy))
			if f.k == "king" and f.hp < f.max * .7 and fan != "death": # 체력이 줄면 갑옷에 금이 가는 여왕(12/30)
				_draw_king_cracks(roundf((x + dx) * 2) / 2, roundf(y * 2) / 2, sy, 2 if f.hp <= f.max * .35 else 1)
			if f.has("sh") and vt - f.sh < .35:
				spr(w, f.k, fan, ffr, x + dx, y, true, flashed(f.k, KC[f.weak], 1 - (vt - f.sh) / .35, sy))
			if since < .07:
				spr(w, f.k, fan, ffr, x + dx, y, true, flashed(f.k, "#fff", .85, sy))
			if f.has("ice") and vt - f.ice < .6:
				spr(w, f.k, fan, ffr, x + dx, y, true, flashed(f.k, "#74d8ff", .6 * (1 - (vt - f.ice) / .6), sy))
			if f.burn > 0: # 붙은 불: 불티 대신 발치에서 작은 불 두 개가 탄다
				w.use(null)
				for q in range(2):
					w.image(I["fx_fire"], (int(t / b * 6 + q * 2 + int(f.id)) % 4) * 40, 312, 40, 56, roundf((x + dx + (-9 if q else 8)) * 2) / 2 - 10, y - 27 + q * 2, 20, 28)
			f.px = x + dx
			f.py = y
	for q in ghosts:
		spr(w, "hero", q.an, q.f, q.x, GY + q.get("y", hero.y), q.get("flip", false), {"img": I.hero_b if q.has("body") else I.hero, "mat": TINT, "col": Gfx.C(q.c), "a": cl(q.t * 2.4, 0, .6)})
	w.use(null)
	var an := "run"
	var fr := fposmod(t / b * 4, 8)
	if speed > .9 and MAN.hero.an.has("dash"): # 다음 적에게 달려가는 동안(sprites_auto/쿠노이치_달리기)
		an = "dash"
		fr = fposmod(t / b * 6, 6)
	var a: float = vt - hero.t
	if mode == "dead" or (mode == "play" and g != null and g.state == "dead") or (mode == "book" and hero.an == "death"):
		an = "death"
		fr = minf(5, a * 8)
	elif hero.an == "hit" and a < .26:
		an = "hit"
		fr = a * 14
	elif hero.an.begins_with("atk") and H12.cutting(self, t, b): # 벤 자세는 1/3박까지, 궤적은 1/6박에 가는 것으로(예전 .2초와 .085초. sprites_auto/쿠노이치_12원칙)
		an = hero.an
		fr = 4 if a < b / 6 else 5
	elif mode == "cleared" and vt - endAt < 1.05 and MAN.hero.an.has("sheathe") and not Core.FOE[Core.STAGES[g.stage].waves[0][0]].has("boss"): # 마지막 적을 베고 칼을 넣는다(sprites_auto/쿠노이치_납도마무리)
		var us: bool = hero.has("ub") and hero.ub[3] == "sheathe" and endAt - hero.ub[2] < .3 # 필살기가 이미 칼을 넣었으면 넣은 채 선다(sprites_auto/고침)
		an = "idle" if vt - endAt < .4 and not us else "sheathe"
		fr = 2.0 if us else 0.0 if vt - endAt < .5 else 1.0 if vt - endAt < .62 else 2.0
	elif mode == "up" or mode == "book" or (mode == "cleared" and vt - endAt > .8):
		an = "idle"
	# 발도: 준비(0.10 · 0.08 · 멈춤) → 발도(0.06 · 0.14) → 납도(0.30 · 찰칵 0.08 · 멈춤) — 장 사이 보간 없음
	if qte.get("go", false):
		var qa: float = vt - qte.t0
		an = "iai_ready"
		fr = 0.0 if qa < .10 else 1.0 # 눈을 감고 집중한 채 기다린다
	elif not fin.is_empty():
		var ft: float = fin.t
		if ft < .20: # 눈을 뜨며 낮춤
			an = "iai_ready"
			fr = 2.0
		elif ft < .31: # 뽑음 0.05, 이미 넣는 중 0.06
			an = "iai"
			fr = 0.0 if ft < .25 else 1.0
		elif ft < FIN_CUT: # 납도 0.08, 찰칵 0.09, 정적 1.10, 돌아서는 중간 자세 0.16
			an = "sheathe"
			fr = 0.0 if ft < .39 else 1.0 if ft < .48 else 2.0 if ft < 1.58 else 3.0
		else: # 화면이 하얀 동안 뒷모습으로 바뀌고 끝까지 그대로
			an = "turn"
			fr = 0.0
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
			hero.ub = [hx, hy, vt, an] # 필살기가 끝난 자리(sprites_auto/고침)
	if U == null and hero.has("ub") and (g == null or g.u == null) and (mode == "play" or mode == "cleared" or mode == "book") and qte.is_empty() and fin.is_empty() and hero.t <= hero.ub[2]:
		var ur: float = (vt - hero.ub[2]) / (.35 * b) # 필살기가 끝나면 악구처럼 .35박에 제자리로(sprites_auto/고침)
		if ur < 1 and absf(hero.ub[0] - hx) > 12:
			hx = hero.ub[0] + (hx - hero.ub[0]) * ez(ur)
			hy = hero.ub[1] + (hy - hero.ub[1]) * ez(ur)
			if an != "dash":
				an = "run"
				fr = fposmod(t / b * 4, 8)
	if F != null and mode != "dead" and U == null:
		var u: float = (t - F.e) / b # 안무: u는 마무리 뒤로 흐른 박 수
		var back := fx_back(F)
		if u > back + .35:
			hero.fx = null
		elif u > back:
			var k := ez((u - back) / .35)
			hx = F.get("lx", hx) + (hero.x - F.get("lx", hx)) * k
			hy = F.get("ly2", hy) + (GY - F.get("ly2", hy)) * k
			fl = false
			if mode != "cleared" or absf(F.get("lx", hx) - hero.x) > 12: # 제자리에서 끝난 악구로 스테이지를 깨면 칼 넣는 자세를 달리기로 끊지 않는다(sprites_auto/고침)
				an = "run"
		else:
			if F.k == "dash":
				hx = F.xb + 46
				an = "atk1" if u < .18 else "sheathe" # 지나치며 벤 뒤 칼을 넣는다(sprites_auto/쿠노이치_베고납도)
				fr = 5.0 if u < .18 else 0.0 if u < .42 else 1.0 if u < .62 else 2.0
			elif F.k == "moon" or F.k == "wind":
				# 본체는 제자리에서 칼만 휘두르고, 바람빛 잔상이 땅을 스치며 적을 지나 벤다.
				# 타격마다 적 발밑 회오리가 적을 띄운다(gust_blow). 곡마다 잔상 길이 다르다.
				hx = F.x0
				var Lx: float = F.xa - 50
				var Rx: float = F.xb + 44
				var Mx: float = (F.xa + F.xb) / 2
				# [시작 u, 걸리는 u, 출발 x, 도착 x, 뒤집기]
				var plan: Array = []
				match F.get("id", "crescent"):
					"crescent": plan = [[0, .35, Lx, Rx, false], [.85, .35, Rx, Lx, true]]
					"twin": plan = [[0, .3, Lx, Rx, false], [0, .3, Rx, Lx, true], [.5, .25, Mx - 30, Mx + 30, false]]
					"gale": plan = [[0, .22, Lx, Rx, false], [.5, .22, Lx, Rx, false], [1, .22, Lx, Rx, false]]
					"whirl": plan = [[0, .3, Lx, Mx - 6, false], [.5, .2, Mx - 6, Mx + 10, false], [1, .3, Mx + 10, Rx + 20, false]]
					"typhoon": plan = [[0, .3, Lx - 30, Rx - 20, false], [0, .3, Lx, Rx, false], [.03, .3, Lx + 30, Rx + 20, false], [.5, .2, Lx, Rx, false], [1, .2, Rx, Lx, true], [1.45, .35, Lx - 40, Rx + 40, false]]
				var sw := false
				for P in plan:
					var k: float = (u - P[0]) / P[1]
					if k >= 0 and k <= 1:
						sw = true
						var ex: float = P[2] + (P[3] - P[2]) * ez(k)
						var gk := "g%d" % plan.find(P) # 바람 분신은 서른 걸음마다 하나씩, 몸만(궤적까지 겹치면 초록 얼룩이 된다)
						if absf(ex - F.get(gk, -999.0)) > 30:
							F[gk] = ex
							ghosts.append({"x": ex, "y": 0.0, "an": "atk1", "f": 5.0, "t": .24, "c": "#7dea8c", "flip": P[4], "body": 1})
						var ck := "c%d" % plan.find(P)
						if not F.has(ck):
							F[ck] = 1
							slashes.append({"line": 1, "x": P[2], "x2": P[3], "y": GY - 6, "t": 0.0, "T": .3, "c": "#7dea8c", "th": 1.5})
				an = "atk2" if u < .2 else "atk1" if sw and u > .4 else "idle" # .3 이면 첫 바람이 끝나는 한두 장만 베는 자세가 튀었다(sprites_auto/고침)
				fr = 4.0 + (1 if fmod(u, .25) > .12 else 0) if an != "idle" else fmod(t / b * 4, 8)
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
				an = ("atk" + str(1 + i % 2)) if i < 5 else "sheathe"
				fr = (4 if k < .5 else 5) if i < 5 else (0 if u < 2.7 else 1 if u < 2.9 else 2)
			var pxv: float = F.get("px", hx)
			if absf(hx - pxv) > 9:
				ghosts.append({"x": (hx + pxv) / 2, "y": hy - GY, "an": an, "f": fr, "t": .16, "c": "#ff5b6b", "flip": fl, "body": 1})
			F.px = hx
			F.lx = hx
			F.ly2 = hy
	for q in trails: # 칠 때 남는 궤적(sprites_auto/쿠노이치_잔상): 몸은 겹치지 않고 가는 궤적만 세 단계로 옅어진다
		q.t -= dt
		if not q.has("par") and q.t > 0:
			spr(w, "hero", q.an, 5, q.x, GY, false, {"img": hero_img(q.el), "a": .55 if q.t > q.T * .66 else .32 if q.t > q.T * .33 else .16, "row0": 2})
	trails = trails.filter(func(q): return q.t > 0)
	H12.pick(self, an, fr, t, b, vt, U != null or (g != null and g.u != null)) # 시간에 맞는 새 그림을 고른다(sprites_auto/쿠노이치_12원칙)
	w.begin_path()
	w.ellipse(hx + (0.0 if H12.cur.is_empty() else H12.cur[6] * (-.5 if fl else .5)), GY + 2, 14.0 if H12.cur.is_empty() else maxf(12, H12.cur[7] * .5 + 1), 3, 0, 0, 7)
	w.fill(Color(0, 0, 0, .4))
	if g != null and g.shield:
		w.alpha = (.9 if lit(6) else .6) if Juice.on("pulse") else .6 + .3 * sin(vt * 6) # 다른 깜박임과 함께 박마다 밝아진다
		w.begin_path()
		w.arc(hx + 2, hy - 24, 30, 0, 7)
		w.stroke("#9dffb0", 1)
		w.alpha = 1
	if not hid:
		if g != null and fin.is_empty(): # 테두리 빛(sprites_auto/쿠노이치_달빛테): 달 쪽 가장자리에만 점 하나. 어두운 곳에서 머리와 치마가 묻히지 않게. 발도 장면(먹 화면)에서는 끈다
			if U == null:
				hero_rim([[-.5 if fl else .5, -.5]], an, fr, hx, hy, fl, ["#8fd0c8", "#b8d0c4", "#a8c4ff", "#ffb27a", "#b4b0ff", "#d09cff"][clampi(g.stage, 0, 5)], .75)
			var ph: bool = g.phrase != null and g.phrase.el != null
			if g.level() >= 4: # 조율 4: 늘려 깔던 금빛을 고른 점 하나로. 악구 색이 함께 있으면 그 바깥 한 점
				hero_rim([[-1, 0], [1, 0], [0, -1], [-.5, -.5], [.5, -.5]] if ph else [[-.5, 0], [.5, 0], [0, -.5]], an, fr, hx, hy, fl, "#ffcf5e", .9)
			if ph:
				hero_rim([[-.5, 0], [.5, 0], [0, -.5]], an, fr, hx, hy, fl, KC[g.phrase.el], .9)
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
	H12.done()
	for q in trails: # 완벽한 쳐내기: 가는 칼빛과 칼이 부딪힌 자리의 별 세 장
		if q.has("par"):
			w.alpha = 1
			w.image(I["fx_parry"], (0 if q.t > q.T * .7 else 1 if q.t > q.T * .35 else 2) * 96, 0, 96, 132, jr(q.x) + 13, GY - 61, 48, 66)
	# 보스 쓰러짐: 한 장 FALL_F초씩, 끝에서 세 장 앞부터 흩어지기 시작해 마지막 장 뒤 FALL_END초에 다 사라진다
	for fa in falls:
		var m: Dictionary = MAN[fa.k]
		var n: int = m.an.death[1]
		var FF: float = fa.get("F", FALL_F)
		var dfr: float = minf(n - 1, fa.t / FF)
		var d0: float = (n - 3) * FF
		var keep: float = 1.0 - cl((fa.t - d0) / (3 * FF + fa.get("E", FALL_END)))
		w.use(null)
		w.begin_path()
		w.ellipse(fa.x, GY + 2, 24 * keep, 3 * keep, 0, 0, 7)
		w.fill(Color(0, 0, 0, .35 * keep))
		var gc: Color = Gfx.C("#ffe9a0" if fa.k == "king" else "#d6b8ff")
		gc.a = keep
		spr(w, fa.k, "death", dfr, fa.x, fa.y, true, {"mat": DISSOLVE, "col": gc})
		w.use(null)
	# 발도 QTE·연출 동안 보스는 벤 자리에서 비틀거린 채(hit 0) 서 있다
	var stand: Dictionary = qte if not qte.is_empty() else fin if (not fin.is_empty() and not fin.fell) else {}
	if not stand.is_empty():
		w.use(null)
		w.begin_path()
		w.ellipse(stand.x, GY + 2, 24, 3, 0, 0, 7)
		w.fill(Color(0, 0, 0, .35))
		var cutt: bool = not fin.is_empty() and fin.t >= FIN_CUT # 베인 줄도 모르고 서 있다가 천천히 쓰러진다
		spr(w, stand.k, "death" if cutt else "stun", 0.0 if cutt else t / b / 4, stand.x, stand.y, true, {"mat": DISSOLVE, "col": Color(1, 1, 1, 1)})
		w.use(null)
	for s in stands: # 베였지만 아직 서 있는 마지막 적. 갈라지기 1/3박 전부터 조금 떤다
		var sy2: float = GY - s.air + s.ly
		var sx2: float = s.x + ((.5 if int(now_ms / 33) % 2 else -.5) if s.T - t < b / 3 and shakeOn else 0.0)
		w.use(null)
		w.begin_path()
		w.ellipse(s.x, GY + 2, 13, 3, 0, 0, 7)
		w.fill(Color(0, 0, 0, .35))
		for q in range(2):
			spr(w, s.k, "hit", 0, sx2 + (1 if q else -1), sy2, true, tinted(s.k, KC[s.weak], .4))
		spr(w, s.k, "hit", 0, sx2, sy2, true, dyed(s.k, s.weak))
		w.use(null)
	# 베인 적: 반으로 갈라져 떨어진다
	for s in slices:
		var m: Dictionary = MAN[s.k]
		var k: float = s.t
		w.use(DYE)
		for h in range(2):
			w.save()
			w.alpha = cl(2.2 - k * 2.4)
			if h: # 아래쪽 반: 발을 땅에 둔 채(떠 있었으면 땅까지 떨어져) 뒤로 넘어간다(sprites_auto/반쪽)
				w.translate(s.x - k * 14 + s.cx, minf(s.y + k * k * 70, GY - m.ay) + m.ay)
				w.rotate(-k * .9 * (.4 if s.boss else 1.0))
				w.translate(0, s.cy - m.ay)
			else: # 위쪽 반: 튀어 올랐다가 땅에 떨어져 멈춘다
				w.translate(s.x + k * 54 + s.cx, minf(s.y + s.cy - sin(minf(1, k * 1.6) * 2.6) * 16 + k * k * 70, GY - 9))
				w.rotate(k * .7 * (.4 if s.boss else 1.0))
			var y0: float = s.kk * 80
			var poly := PackedVector2Array([Vector2(-120, -y0), Vector2(120, y0), Vector2(120, 200), Vector2(-120, 200)]) if h else PackedVector2Array([Vector2(-120, -y0), Vector2(120, y0), Vector2(120, -200), Vector2(-120, -200)])
			var q12: Array = F12.T[s.k].hit[0] # 새 적 시트의 '젖혀짐' 장(점 단위, 게임 자리로는 반)
			w.image_clip(I[s.k], poly, Rect2(-(q12[4] + q12[2]) * .5, (m.top + q12[5]) * .5, q12[2] * .5, q12[3] * .5), Rect2(q12[0], q12[1], q12[2], q12[3]), Gfx.C(KC[s.weak]), true)
			w.restore()
		w.use(null)
	for s in slashes:
		if s.t < 0 or s.has("beast"):
			continue
		var k: float = s.t / s.T
		var r := 1 - k
		w.alpha = cl(r * 1.5)
		if s.has("shard"):
			var hh: float = s.h * ez(k * 5) * (1 - (k - .6) * 2 if k > .6 else 1.0)
			var ih := roundf(hh * 2) # 도트 얼음 가시: 끝부터 솟는다. 점 하나가 0.5단위
			w.image(I["fx_ice"], clampi(int(s.h / 6) - 2, 0, 4) * 20, 0, 20, ih, roundf(s.x * 2) / 2 - 4.5, GY + 1 - ih / 2, 10, ih / 2, Color.WHITE if s.c == "#dff6ff" else Color(.8, .88, 1))
		elif s.has("gust"):
			# 도트 회오리: 좌우로 뒤집히며 돌다가 점으로 흩어진다. 점 하나가 0.5단위
			var gf: int = 3 if k > .86 else 2 if k > .68 else int(s.t * 14) % 2
			w.alpha = .9
			w.image(I["fx_wind"], gf * 152, int(s.get("gr", 0)) * 232, 152, 232, roundf(s.x * 2) / 2 - 38, GY - 115, 76, 116)
			w.alpha = 1
		elif s.has("flame"): # 도트 불꽃 세 장을 돌리다가 흩어진다
			var ff: int = 4 if k > .88 else 3 if k > .72 else int(s.t * 11) % 3
			w.alpha = .95
			w.image(I["fx_fire"], ff * 140, int(s.flame) * 156, 140, 156, roundf(s.x * 2) / 2 - 35, GY - 77, 70, 78)
			w.alpha = 1
		elif s.has("frost"): # 도트 얼음: 땅에서 솟아 서 있다가 꺼진다. 얼음 창은 위에서 떨어져 박힌다
			var fq: int = s.frost
			var fu := (1.0 if fq == 4 else ez(minf(1, k * 6))) * (1.0 if k < .74 else 1 - (k - .74) / .26)
			var ft: float = [94, 144, 124, 98, 218][fq]
			var fh := roundf(ft * fu)
			var fw := (.45 if k < .06 else .75 if k < .13 else 1.0) if fq == 0 else 1.0 # 연꽃은 세 박자로 벌어진다
			var fy := (-110.0 if k < .07 else -46.0 if k < .14 else 0.0) if fq == 4 else 0.0
			w.alpha = .95
			w.image(I["fx_frost"], fq * 144, 224 - ft, 144, fh, roundf(s.x * 2) / 2 - 36 * fw, GY + 1 - fh / 2 + fy, 72 * fw, fh / 2)
			w.alpha = 1
		elif s.has("line"):
			var hh := maxf(.6, s.get("th", 7.0) * r * r)
			var aa := ez(k * 2.5)
			var x1: float = s.x + (s.x2 - s.x) * maxf(0, k * 1.2 - .3)
			var x2: float = s.x + (s.x2 - s.x) * aa
			hh = minf(hh, absf(x2 - x1) * .03 + .6) # 막 긋기 시작한 순간 마름모로 보이지 않게
			var tl: float = s.get("tilt", 0.0)
			w.begin_path()
			w.move_to(x1, s.y - tl)
			w.line_to((x1 + x2) / 2, s.y - hh)
			w.line_to(x2, s.y + tl)
			w.line_to((x1 + x2) / 2, s.y + hh)
			w.fill(s.c)
		elif s.has("bolt"):
			w.alpha = 1 # 가지 치는 도트 벼락: 내리침 → 가늘어짐 → 끊어짐
			w.image(I["fx_bolt"], ((int(s.seed) % 4) * 3 + (0 if k < .36 else 1 if k < .7 else 2)) * 144, 0, 144, 418, roundf(s.x * 2) / 2 - 36, GY + 3 - 209, 72, 209)
		else:
			# 난무: 필살기와 같은 초승 참격이 돌며 지나간다(sprites_auto/고침_v11)
			UltFX.moon(w, s.x, s.y, s.r, (s.a0 + s.a1) / 2 + (1 - ez(k * 3)) * (.9 if s.a1 < s.a0 else -.9), s.th * r, s.c)
		w.alpha = 1
	for p in parts:
		w.alpha = cl(p.t / p.T * 2)
		if p.get("cloth", false):
			var px := roundf(p.x * 2) / 2
			var py := roundf(p.y * 2) / 2
			var cw: float = p.get("cw", 2.0)
			var ch: float = p.get("ch", 1.0)
			var flip_c := sin(vt * 12.0 + float(p.get("ph", 0.0))) < 0.0
			w.fill_rect(px - 1, py - 1, ch if flip_c else cw, cw if flip_c else ch, p.c)
		else:
			w.image(I["fx_chip"], int(absf(p.vx) * 7) % 4 * 8, clampi(roundi(p.s * 2) - 2, 0, 4) * 8, 8, 8, roundf(p.x * 2) / 2 - 2, roundf(p.y * 2) / 2 - 2, 4, 4, Gfx.C(p.c)) # 조각 그림(sprites_auto/튀는조각). 점 하나가 0.5단위
	w.alpha = 1

## 망국의 여왕 체력이 줄면 갑옷 위에 단계적으로 금이 간다(1단: 70% 이하, 2단: 35% 이하)
func _draw_king_cracks(cx: float, cy: float, sy: float, tier: int) -> void:
	w.use(null)
	w.alpha = .92
	var by := cy - 42.0 * sy
	# 1단계: 흉갑 대각선 금
	var segs1 := [[cx - 4.0, by - 2.0, 2.0, .5], [cx - 2.5, by - 1.5, 1.5, .5], [cx - 1.5, by - 1.0, 2.0, .5], [cx + .5, by - .5, 1.5, .5], [cx + 1.5, by + .5, 1.5, .5], [cx + 2.5, by + 1.5, 1.0, 1.0]]
	for s in segs1:
		w.fill_rect(s[0], s[1] + .5, s[2], s[3], "#6b4c1c")
		w.fill_rect(s[0], s[1], s[2], s[3], "#1e1414")
	if tier >= 2:
		# 2단계: 어깨·허리 갑주까지 깊게 갈라진 금 + 미세한 균열 빛
		var segs2 := [[cx + 3.0, by - 6.0, 1.5, .5], [cx + 2.0, by - 5.0, 1.5, 1.0], [cx + 1.0, by - 4.0, 1.5, 1.0], [cx - 3.5, by + 6.0, 2.0, .5], [cx - 2.0, by + 7.0, 2.0, .5], [cx - .5, by + 8.0, 2.5, .5], [cx + 1.5, by + 9.0, 2.0, 1.0], [cx + 3.0, by + 10.5, 1.5, 1.0], [cx - 1.0, by + 1.0, 1.0, 2.5]]
		for s in segs2:
			w.fill_rect(s[0] + .5, s[1], s[2], s[3], "#fff3cf")
			w.fill_rect(s[0], s[1], s[2], s[3], "#180f10")
	w.alpha = 1

# ---------- 매 프레임
var trails: Array = [] # 칠 때 남는 궤적과 쳐내기 칼빛(sprites_auto/쿠노이치_잔상)
var prep_us := 0 # 이 프레임에서 규칙·그리기 준비에 든 시간 (성능 측정용)

func _process(delta: float) -> void:
	var t_start := Time.get_ticks_usec()
	_frame(delta)
	prep_us = Time.get_ticks_usec() - t_start

func _frame(delta: float) -> void:
	if snd.fixed:
		delta = 1.0 / 60.0
	cursor_step()
	now_ms += delta * 1000
	snd.web_idle = snd.web != null and mode != "play" and mode != "cleared" and mode != "open" and mode != "load"
	var dt := minf(.05, delta)
	var hold := paused or count_step() # 쉼표이거나 돌아오며 박을 세는 중
	if hold:
		dt = 0
	if freeze > 0 and not hold:
		freeze -= dt
		dt *= .08
	vt += dt
	if not hold: # 밀린 화면은 멈칫하는 동안에도 진짜 시간으로 돌아온다
		kick *= exp(-delta / .07)
		kzoom *= exp(-delta / .1)
		if g != null:
			for f in g.foes:
				var r: float = cl(f.hp / f.max)
				if (now_ms - f.get("jt", -1e9)) / 1000.0 > .3:
					f.lag = maxf(r, float(f.get("lag", r)) - delta * .9)
			var r0 := my_r
			my_r = g.hp / g.maxhp
			if my_r - r0 > .025: # 한 번에 되찾은 체력(악구 회복, 스테이지를 깸)
				heal_from = r0
				heal_ms = now_ms
			if combo_was >= 10 and g.combo == 0: # 길게 잇던 연속이 끊김
				snap_n = combo_was
				snap_ms = now_ms
			combo_was = g.combo
			if (now_ms - hurt_ms) / 1000.0 > .35: # 적과 같이, 잠깐 두었다가 따라 줄어든다
				my_lag = maxf(my_r, my_lag - delta * .9)
	var t := st() if snd.cur != null else 0.0
	if g != null and mode == "book":
		book.step(self, t)
	if g != null and mode == "play" and not hold:
		dbg.before_tick(self)
		g.tick(t - cal)
		handle()
		snd.level(g.level())
		snd.solo(g.phrase != null)
		if g.level() > lvl:
			say(["", "흥이 오른다", "가락을 탄다", "신명이 난다", "무아지경"][g.level()], "#ffd75e")
			snd.swell(t)
			puff(hero.x, GY - 20, 24, ["#ffe27a", "#fff"], 120, -40, .7)
		lvl = g.level()
		if g.ult >= 100 and ult_was < 100 and Juice.on("ready"): # 필살기가 막 찼다
			ult_ms = now_ms
			snd.ready()
		ult_was = g.ult
	if g != null and not hold and (t if mode == "book" else t - cal) >= enter_t: # 보스가 멈춰 서는 박: 발소리와 함께 곡이 열린다
		enter_t = INF
		trauma = maxf(trauma, .5)
		snd.land()
		if g.u == null:
			snd.hush(1)
	if mode == "up":
		deal_step()
	if not qte.is_empty() and not hold and (mode == "play" or mode == "cleared"):
		if not qte.go and (g.u == null):
			qte_begin(t - cal)
		elif qte.go and t - cal > (qte.b0 + qte.i) * bt() + g.wg() + .02:
			qte_fail()
	if not fin.is_empty() and not hold:
		fin_step(dt)
	if mode == "cleared" and vt > endAt + 1.5 and qte.is_empty() and fin.is_empty() and stands.is_empty() and not slices.any(func(s): return s.t < .8): # 갈라지는 것을 다 보고 넘어간다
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
			var b0: int = sget("best", 0)
			newRec = b0 > 0 and g.score > b0
			if g.score > b0:
				sset("best", g.score)
			earn_moon(true)
			start_ed()
		else:
			mode = "up"
			learned = g.learn()
			picks = 2 if g.dare else 1
			g.dare = false
			offers = g.offers()
			sel = 1
			upAt = vt
			deal()
			snd.prep(Core.STAGES[g.stage + 1].music)
	if mode == "up" and pickT >= 0 and vt > pickT + bt() * .5:
		choose_now(sel)
	if mode == "win" or mode == "dead":
		tally_step()
	var fight: bool = g != null and mode == "play" and g.here(t).size() > 0
	var still: bool = mode == "book" or mode == "up" or mode == "dead" or mode == "win" or not qte.is_empty() or not fin.is_empty() # 발도 동안은 멈춰 선다
	speed += ((0.0 if still or mode == "cleared" else .4 if fight else 1.6) - speed) * minf(1, dt * (12 if mode == "cleared" else 5))
	scroll += speed * 95 * dt * (.5357 / bt() if snd.cur != null else 1.0) # 땅도 박에 맞춰 흐른다: 디딘 발이 어느 빠르기에서나 땅에 붙어 있게(112에서 예전과 같음)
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
			if p.get("cloth", false):
				p.vx *= maxf(0.0, 1.0 - dt * 3.2)
				p.vy = minf(68.0, p.vy + p.g * dt)
				p.x += (p.vx + sin(vt * 13.0 + float(p.get("ph", 0.0))) * 22.0) * dt - speed * 20 * dt
				p.y += p.vy * dt
			else:
				p.vy += p.g * dt
				p.x += p.vx * dt - speed * 20 * dt
				p.y += p.vy * dt
			np.append(p)
	parts = np
	slashes = slashes.filter(func(s): s.t += dt; return s.t < s.T)
	ghosts = ghosts.filter(func(q): q.t -= dt; return q.t > 0)
	slices = slices.filter(func(s): s.t += dt; return s.t < .95)
	if stands.size():
		stands_step(dt, t if mode == "book" else t - cal)
	# 화면이 다가가는 크기: 음 하나마다 조금씩, 마무리하는 동안 붙어 있다가 풀린다
	var far := .02 if dim > .6 else 0.0
	if shakeOn and Juice.on("close") and (qte.get("go", false) or (not fin.is_empty() and fin.t < FIN_CUT)): # 발도: 키 하나, 박 하나마다 한 칸씩 조여 들다가 베는 순간 풀린다
		far = .01 * qte.i if fin.is_empty() else .04 + .006 * floorf(fin.t / bt())
		lean += (far - lean) * (1 - exp(-dt / .05))
	elif Juice.on("lean"):
		if shakeOn and far == 0.0 and g != null and (mode == "play" or mode == "book"):
			far = minf(.016, .004 * g.phrase.n) if g.phrase != null else minf(.02, .001 * g.u.keys.size()) if g.u != null and g.u.kind == null else 0.0
		lean += (far - lean) * (1 - exp(-dt / (.05 if far > lean else .13)))
	else:
		lean = far
	for fa in falls:
		# 흩어지는 동안 먼지를 날린다(사라지는 만큼)
		var m: Dictionary = MAN[fa.k]
		var d0: float = (m.an.death[1] - 3) * fa.get("F", FALL_F)
		if fa.t > d0:
			fa.dust += dt * 70
			while fa.dust >= 1:
				fa.dust -= 1
				var cs: Array = ["#ffe9a0", "#f4ecd8", "#c9a94a"] if fa.k == "king" else ["#d6b8ff", "#f4ecd8", "#8a5cc8"]
				puff(fa.x + rnd(-m.w * .35, m.w * .35), fa.y - rnd(4, m.top), 1, cs, 30, -50, rnd(.6, 1.2), 1.0)
	falls = falls.filter(func(fa): fa.t += dt; return fa.t < MAN[fa.k].an.death[1] * fa.get("F", FALL_F) + fa.get("E", FALL_END))
	nums = nums.filter(func(n):
		if n.get("hold", 0.0) > 0: # 합쳐 띄운 필살기 숫자(TODO 247)
			n.hold -= dt
		else:
			n.t += dt
		return n.t < .7)
	if cut != null and not cut.has("np"): # 컷인이 막 시작됨: 같은 때 뜬 숫자도 띠 아래로(sprites_auto/컷인자리)
		cut.np = 1
		for n in nums:
			if n.t < .2:
				place_num(n)
	X.base = even_px()
	X.sharp = SHARP
	X.begin()
	w.begin()
	if font_flush:
		# 판이 바뀔 때 글꼴의 크기별 글자 캐시를 비운다. 글자 크기·외곽선 굵기가 커졌다 작아지는 연출마다
		# 크기별 글자 텍스처가 새로 생겨, 오래 하면 160가지·약 180MB까지 늘었다(12/25 긴 연주). 그리기 전(X·w를 비운 뒤)이라 옛 글꼴을 가리키는 그림이 없다
		font_flush = false
		# clear_cache()만 하면 글꼴이 들고 있는 '모양 잡은 글줄' 캐시가 옛 크기 캐시를 가리켜 외곽선 그리기에서 오류가 난다.
		# 대체 글꼴 목록을 다시 넣으면 그 캐시도 비워진다. (글꼴을 새로 읽어 바꿔 끼우면 시스템 대체 글꼴 쪽에서 오류가 났다)
		var ff := font as FontFile
		if ff != null:
			ff.clear_cache()
			ff.fallbacks = ff.fallbacks.duplicate()
	_draw_frame(dt, t)

var dbg := DebugMode.new() # 디버그 모드 (scripts/debug.gd)
var book := BookMode.new() # 도감 (scripts/book.gd)
var warmed := 0
var cam := Vector3.ZERO # 시험용: 이번 프레임의 화면 밀림과 배율
var font_flush := false # 다음 그리기 전에 글꼴 크기 캐시를 비운다(스테이지 시작·처음 화면)

## 셰이더 미리 데우기: 불러오는 동안 네 셰이더를 눈에 안 띄게 한 번씩 그려 처음 쓰는 순간 끊기지 않게 한다
func _warm() -> void:
	warmed += 1
	var htex: Texture2D = I.hero
	for mat in [TINT, DYE, DISSOLVE]:
		w.use(mat)
		w.image(htex, 0, 0, 8, 8, 0, 0, 1, 1, Color(1, 1, 1, .004))
	w.save()
	w.backbuffer_item(SAT, Rect2(0, 0, 2, 2))
	w.fill_rect(0, 0, 1, 1, Color(1, 1, 1, .004))
	w.backbuffer_item(IMPACT, Rect2(0, 0, 2, 2))
	w.fill_rect(0, 0, 1, 1, Color(1, 1, 1, .004))
	w.use(null)
	w.restore()
	X.image(wvp.get_texture(), 0, 0, 1, 1, 0, 0, 1, 1, Color(1, 1, 1, .004))
	# 발도의 먹 셰이더와 검격 그림도 불러올 때 한 번 써 둔다(처음 쓰는 순간 끊기지 않게, 특히 웹)
	space_cut(wvp.get_texture(), -1.0)
	X.image(I.iai_cut, 0, 0, 8, 8, 0, 0, 1, 1, Color(1, 1, 1, .004))

## 화면이 흔들려 가장자리가 드러나면 바로 옆 그림을 뒤집어 잇는다. 예전에는 바탕색 띠가 보였다(sprites_auto/흔들림가장자리)
func edge_fill(wt: Texture2D, r: Rect2) -> void:
	var gx := maxf(r.position.x, W * S - r.end.x)
	var gy := maxf(r.position.y, H * S - r.end.y)
	if gx <= 0 and gy <= 0:
		return
	var k := r.size.x / 640
	X.image(wt, 0, 0, 640, 360, -gx, -gy, W * S + gx * 2, H * S + gy * 2) # 모서리까지 덮는 밑그림
	var n := ceilf(gx / k)
	var m := ceilf(gy / k)
	if r.position.x > 0:
		X.image(wt, 0, 0, n, 360, r.position.x - n * k, r.position.y, -n * k, r.size.y)
	elif gx > 0:
		X.image(wt, 640 - n, 0, n, 360, r.end.x, r.position.y, -n * k, r.size.y)
	if r.position.y > 0:
		X.image(wt, 0, 0, 640, m, r.position.x, r.position.y - m * k, r.size.x, -m * k)
	elif gy > 0:
		X.image(wt, 0, 360 - m, 640, m, r.position.x, r.end.y, r.size.x, -m * k)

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
	if mode == "load" or mode == "title" or mode == "calib" or mode == "train":
		var b := pow(1 - fposmod(t / bt(), 1.0), 3) if snd.cur != null else 0.0
		var ti: Texture2D = I.title
		X.image(ti, 0, 0, ti.get_width(), ti.get_height(), 0, 0, W * S, H * S)
		if mode == "train":
			draw_train()
			return
		if mode == "calib":
			box(0, 0, W, H, "rgba(6,4,14,.75)")
			if not ink_name("박자 맞추기", 240, 90, "#f4ecd8"):
				text("박자 맞추기", 240, 84, "#f4ecd8", 1.8, "center")
			text("북소리에 맞춰 아무 키나 16번 누르세요", 240, 108, "#d9d2e6", 1, "center")
			for i in range(16):
				box(152 + i * 11, 124, 8, 8, "#ffe27a" if i < calib.size() else "#332a48")
			ring(240, 170, 14 + b * 8, Gfx.C("#fff3cf")) # 도트 고리(sprites_auto/도트고리)
			text("눈을 감고 귀로만 맞추면 더 정확해요", 240, 214, "#b8b0c8", .9, "center")
			return
		box(0, H - 78, W, 78, "rgba(4,6,14,.62)")
		for q in range(8): # 어두운 띠의 윗변을 여덟 단으로 풀어, 치마와 풀밭이 칼로 자른 듯 보이지 않게(sprites_auto/큰그림)
			box(0, H - 79.5 - q * 1.5, W, 1.5, Color(4 / 255.0, 6 / 255.0, 14 / 255.0, .62 * (8 - q) / 9.0))
		# 세로로 긴 창(휴대폰 세로, 좁은 브라우저 창)이면 게임이 작게 보인다: 처음 화면에만 한 줄 안내
		var ws := get_window().size
		if ws.y > ws.x:
			text("세로 화면이에요. 가로로 돌리거나 창을 키우면 크게 보여요", 240, 16, "#ffcf8a", .8, "center")
		if I.get("logo") != null: # 붓글씨 제목(sprites_auto/제목로고)
			X.image(I["logo"], 0, 0, 342, 112, 14 * S, 6 * S, 256.5 * S, 84 * S) # 점 하나 .75단위(sprites_auto/큰그림)
		else:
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
			keyline((("O" if touch else "[O]") + " 오프닝 다시 보기   " if opBuf else "") + ("" if touch else "[B] 도감   [T] 수련"), 30, 164, "#b8b0c8", .9)
			if not touch:
				keyline("[ESC] 쉼표   [F11] 전체 화면" + ("" if OS.get_name() == "Web" else "   [Q] 끝내기"), 30, 180, "#b8b0c8", .9) # 오른쪽은 새 타이틀 그림의 주인공 자리
			vol_ui(30, 196, "left")
			if not touch: # 약점을 색만으로 가리기 어려우면 켠다(기본은 첫 스테이지에만 글쇠)
				keyline("[X] 약점 글쇠 늘 보이기 " + ("켬" if keyAll else "끔"), 30, 212, "#9dffb0" if keyAll else "#b8b0c8", .9)
			if vt - tipT < 2.5: # G·E·N을 누른 뒤 2.5초: 시작 글 자리에 무엇인지 한 줄
				X.alpha = cl((2.5 - (vt - tipT)) * 4)
				text(tipS, 302, 210, tipC, .9, "center") # 왼쪽 X 줄과 겹치지 않게 오른쪽으로
				X.alpha = 1
			else:
				if touch or I.get("start") == null:
					text("화면을 눌러 시작" if touch else "J 를 눌러 시작", 240, 212, "#fff3cf", 1.2 + b * .08, "center")
				else: # 붓글씨 "눌러 시작"(sprites_auto/글쇠안내)
					var sw: float = I["start"].get_width()
					var sh: float = I["start"].get_height() / 2.0
					var gx := 246 - (20 + sw * .75) / 2
					var gy := 219.5 - sh * .75
					keycap("J", gx + 8.5, 205, 1.3)
					X.image(I["start"], 0, sh, sw, sh, (gx + 20) * S, gy * S, sw * .75 * S, sh * .75 * S, Gfx.C("#0b0a14"))
					X.image(I["start"], 0, 0, sw, sh, (gx + 20) * S, gy * S, sw * .75 * S, sh * .75 * S, Gfx.C("#fff3cf").lerp(Color.WHITE, b))
			var opts := [["E 난이도 " + ("쉬움" if easy else "보통"), 58, easy], ["G 추천 음표 " + ("켬" if guide else "끔"), 148, false], ["C 박자 맞추기 %s%dms" % ["+" if cal >= 0 else "", int(jr(cal * 1000))], 272, false], ["V 흔들림·번쩍임 " + ("켬" if shakeOn else "끔"), 406, false]]
			for o in opts:
				keyline(o[0] if touch else "[" + o[0].insert(1, "]"), o[1], 230, "#9dffb0" if o[2] else "#d9d2e6", .92, "center")
			var ks := [["W", "바람"], ["A", "얼음"], ["S", "불"], ["D", "번개"], ["J", "약공"], ["K", "강공"], ["L", "필살"]]
			for i in range(ks.size()):
				keyline("[%s] %s" % ks[i], 33.5 + i * 49, 253, KC[ks[i][0]], .88, "left", "act")
			keyline("[SPACE] 쳐내기", 384, 253, "#ff9aa6", .88, "left", "#ff9aa6")
			var uk: Dictionary = sget("ult", {})
			if uk.size():
				text("필살기 %d / 11" % uk.size(), 30, 148, "#ffe27a", .95)
			var bsv: int = sget("best", 0)
			var far := far_best()
			if bsv:
				text("최고 " + num(bsv), 30, 116, "#ffe27a", .9)
			elif far[0] > 0: # 아직 완주하지 못했으면 가장 멀리 간 곳(TODO 262)
				text("최고 %d스테이지  %s점" % [far[0], num(far[1])], 30, 116, "#ffe27a", .9)
			if deepMax:
				keyline(("N" if touch else "[N]") + " 밤의 깊이 %d / %d" % [depth, deepMax], 30, 132, "#c9b6ff", .95)
		return
	world(dt, t)
	actors(dt, t)
	var q := trauma * trauma if shakeOn else 0.0
	var sx := q * 9 * sin(now_ms * .071)
	var sy := q * 7 * sin(now_ms * .093 + 1)
	if shakeOn:
		sx += kick
	var z: float = 1 + (kzoom if shakeOn else 0.0) + (.006 if g.level() >= 3 else .003) * pow(1 - fposmod(t / bt(), 1.0), 3)
	var lx := .6 if Juice.on("lean") else .35 # 적 쪽을 가운데로
	cam = Vector3(sx, sy, z + lean) # 시험용(meter)
	tone += ((([.6, .38, .18, 0, 0][g.level()]) if mode == "play" else 0.0 if mode == "book" else .3) - tone) * minf(1, dt * 2.5) # 몰입할수록 색이 돌아온다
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
	var wr := Rect2(jr((sx - (z - 1) * W * .35 - lean * W * lx) * S), jr((sy - (z - 1 + lean) * H * .7) * S), jr(W * S * (z + lean)), jr(H * S * (z + lean)))
	edge_fill(wt, wr)
	X.image(wt, 0, 0, 640, 360, wr.position.x, wr.position.y, wr.size.x, wr.size.y)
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
	if not fin.is_empty():
		space_cut(wt, fin.t - FIN_CUT)
	if flash > 0:
		X.rect_px(0, 0, W * S, H * S, Color(1, 250 / 255.0, 235 / 255.0, flash * .5))
	if vt - hurtT < .35:
		X.rect_px(0, 0, W * S, H * S, Color(200 / 255.0, 10 / 255.0, 40 / 255.0, .35 - (vt - hurtT)))
	if mode == "play" or mode == "cleared":
		if fin.is_empty() or fin.t < FIN_CUT or fin.t >= FIN_CUT + FIN_CUT_LEN: # 공간 베기 동안은 숨긴다
			if not paused: # 쉼표 동안 멈춘 컷인은 쉼표 제목과 겹치므로 그리지 않는다(TODO 244)
				cutin()
			if fin.is_empty() or fin.t < FIN_CUT or fin.has("out"): # 수묵 화면 동안 체력 표시는 숨긴다
				hud(t)
		qte_ui(t)
		if mode == "play" and g.u == null:
			lane(t - cal)
			sheet(t)
		var qgo: bool = qte.get("go", false)
		if touch and (mode == "play" or qgo):
			for tb in TB:
				if qgo and not QTE_KEYS.contains(tb[0]):
					continue # 발도 QTE 동안은 나오는 키(W·A·S·D·J) 단추만
				X.alpha = .75
				if tb[0] == " ":
					box(tb[1] - 48, tb[2] - 14, 96, 28, "#ff5a66")
					text("쳐내기", tb[1], tb[2] + 5, "#fff", 1.2, "center", null)
				elif tb[0] == "L" and g.ult < 100:
					pass
				else:
					keycap(tb[0], tb[1], tb[2], 2.1)
				X.alpha = 1
	if mode == "book":
		book.draw(self, t)
	if mode == "up":
		upgrade()
	if mode == "dead":
		result(false)
	if mode == "win":
		result(true)
	if paused:
		box(0, 0, W, H, "rgba(6,4,14,.7)")
		if I.get("ic_pause") != null: # 달 위의 4분쉼표(sprites_auto/제목로고)
			X.image(I["ic_pause"], 0, 0, 64, 64, 216 * S, 48 * S, 48 * S, 48 * S)
		if not ink_name("잠깐 쉼표", 240, 129, "#f4ecd8"):
			text("잠깐 쉼표", 240, 120, "#f4ecd8", 2, "center")
		keyline("화면을 누르면 계속" if touch else "[ESC] 계속    [R] 처음부터    [Q] 처음 화면", 240, 148, "#d9d2e6", 1, "center")
		if not touch:
			vol_ui(240, 168, "center")
			keyline("[V] 흔들림·번쩍임 %s    [←] [→] 박자 %s%dms" % ["켬" if shakeOn else "끔", "+" if cal >= 0 else "", int(jr(cal * 1000))], 240, 186, "#d9d2e6", .92, "center")
			text("'느림'이 자주 뜨면 → , '빠름'이 자주 뜨면 ←", 240, 201, "#9b93ad", .8, "center")
	if count_to > 0:
		count_draw(135)
	if (now_ms - open_ms) / 1000.0 < OPEN_T:
		gate_cut((now_ms - open_ms) / 1000.0 / OPEN_T)
	dbg.draw(self, t)

## 그림이 비스듬히 베여 두 쪽으로 미끄러지며 뒤의 스테이지가 열린다(손맛 start·gate). k: 0 막 벤 순간 ~ 1 다 열림
## 처음 화면은 제목과 쿠노이치 사이를 벤다(쿠노이치의 몸을 가르지 않게). 스테이지 사이에는 방금 쉬던 쉼터 그림을 벤다
const OPEN_T := .6
func gate_cut(k: float) -> void:
	var rest: bool = open_rest >= 0
	var ti: Texture2D = I["rest"] if rest else I.title
	var src := Rect2(0, clampi(open_rest, 0, 4) * 360, 640, 360) if rest else Rect2(0, 0, ti.get_width(), ti.get_height())
	var mod := Color(.6, .59, .63) if rest else Color.WHITE # 강화 화면에서 어둡게 깔려 있던 만큼
	var a := (Vector2(300, -20) if rest else Vector2(272, -20)) * S
	var e := (Vector2(180, 290) if rest else Vector2(226, 290)) * S
	var go := maxf(0.0, (k - .16) / .84) # 처음 다섯 장은 베인 선만 보이고 아직 붙어 있다
	var d := Vector2(1, -.22) * (go * go * go * 300 + go * 12) * S
	X.alpha = 1.0 - maxf(0.0, (k - .75) / .25)
	for q in [-1.0, 1.0]: # 왼쪽(제목)은 왼쪽 아래로, 오른쪽(쿠노이치와 달)은 오른쪽 위로
		var o: Vector2 = d * q
		var far: Vector2 = o + Vector2(q * W * S, 0) # 그림 끝까지. 280이던 때는 쉼터 그림의 왼쪽 위와 오른쪽 아래 귀퉁이가 비어 뒤의 체력 하트가 비쳤다(그림 55번)
		X.image_clip(ti, PackedVector2Array([a + o, e + o, e + far, a + far]), Rect2(o, Vector2(W * S, H * S)), src, mod)
	if not rest and I.get("logo") != null:
		X.image(I["logo"], 0, 0, 342, 112, 14 * S - d.x, 6 * S - d.y, 256.5 * S, 84 * S)
	X.alpha = 1
	if k < .5:
		X.begin_path()
		X.move_to(a.x, a.y)
		X.line_to(e.x, e.y)
		X.stroke("#fff", (1 - k * 2) * 5 * S + 1)

## 남은 박 수를 크게. 바뀔 때마다 한 번 커진다
func count_draw(y: float) -> void:
	if count_n < 1:
		return
	var a := fposmod((now_ms - count_ms) / 1000.0, bt())
	text(str(4 - count_n), 240, y, "#fff3cf", 4.0 if a > .1 else 4.6 if a > .05 else 5.2, "center")

## 공간 베기: 한지에 먹 한 획 → 화면 전체가 수묵화 → 적이 쓰러져 사라질 때까지 그대로 → 색이 돌아옴
var INK_MAT: ShaderMaterial
const INK_OUT := .30 # 적이 사라진 뒤 색이 돌아오는 시간(초), 3단계
func space_cut(wt: Texture2D, ra: float) -> void:
	const RIFT_IMG := [3, 4, 6]                                     # iai_cut 의 몇 번째 칸
	const RIFT_D := [.10, .72, .08]                                 # 장마다 시간(초). 합 = FIN_CUT_LEN
	const RIFT_SLIP := [0, 14, 0]                                   # 위아래가 어긋나는 거리(세계 화면 픽셀)
	if INK_MAT == null:
		INK_MAT = _mat("res://shaders/ink.gdshader")
	if ra < 0:                                                      # 셰이더를 미리 준비해 베는 순간 끊기지 않게
		X.use(INK_MAT)
		X.image(wt, 0, 0, 1, 1, 0, 0, 1, 1, Color(1, 1, 1, .01))
		X.use(null)
		return
	var ri := -1
	for i in range(RIFT_D.size()):
		if ra < RIFT_D[i]:
			ri = i
			break
		ra -= RIFT_D[i]
	var u := S * W / 640.0                                          # 세계 화면 1픽셀의 화면 크기
	if ri != 0:                                                     # 첫 장은 한지가 화면을 다 덮는다
		var al: float = 1.0 - floorf(fin.get("out", 0.0) / INK_OUT * 3.0) / 3.0
		var k := Color(1, 1, 1, al)
		var full := Rect2(0, 0, W * S, H * S)
		var dir := Vector2(cos(deg_to_rad(-27)), sin(deg_to_rad(-27)))
		var slip: Vector2 = dir * (float(RIFT_SLIP[ri]) if ri >= 0 and shakeOn else 0.0) * u
		X.use(INK_MAT)
		X.image(wt, 0, 0, 640, 360, 0, 0, W * S, H * S, k)
		if slip != Vector2.ZERO:
			var c := Vector2(360, 210)
			var a: Vector2 = (c - dir * 900) * u
			var e: Vector2 = (c + dir * 900) * u
			var nn := Vector2(-dir.y, dir.x) * 1200 * u
			for q in [-1.0, 1.0]:                                   # 위쪽 반은 왼쪽 아래로, 아래쪽 반은 오른쪽 위로
				X.image_clip(wt, PackedVector2Array([a, e, e + nn * q, a + nn * q]), Rect2(full.position + slip * q, full.size), Rect2(0, 0, 640, 360), k)
		X.use(null)
		if al > 0:                                                  # 주인공만 원래 색으로
			var hp := Vector2(jr(hero.x) - 44 - VX, jr(GY + hero.y) - 100 - VY) * 2 * u - slip
			var q12: Array = H12.last # 지금 그리고 있는 장을 그대로(sprites_auto/쿠노이치_12원칙)
			if q12.is_empty():
				X.image(I.hero, 0, int(MAN.hero.an.turn[0]) * 204, 306, 204, hp.x, hp.y, 306 * u, 204 * u)
			else:
				X.image(H12.tex, q12[0], q12[1], q12[2], q12[3], hp.x + (88 + q12[4]) * u, hp.y + (200 + q12[5]) * u, q12[2] * u, q12[3] * u)
	if ri >= 0:
		X.image(I.iai_cut, RIFT_IMG[ri] * 640, 0, 640, 360, 0, 0, W * S, H * S)

## 몸 그림을 점 하나씩 어긋나게 한 색으로 깔아 가장자리만 보이게 한다. spr 이 자리를 한 칸 단위로 맞추므로 점 하나(.5)는 바깥에서 옮긴다
func hero_rim(ds: Array, an: String, fr: float, hx: float, hy: float, fl: bool, c, a: float) -> void:
	for d in ds:
		w.save()
		w.translate(d[0], d[1])
		spr(w, "hero", an, fr, hx, hy, fl, {"img": I.hero_b, "mat": TINT, "col": Gfx.C(c), "a": a})
		w.restore()
