extends RefCounted
## 쿠노이치 사이 장(sprites_auto/쿠노이치_12원칙). 그림은 art/hero12.png 한 장, 표는 아래 F 와 AT.
## 장수를 늘리지 않는다. 예전 핵심 자세 사이에 한두 장만 넣고, 그림은 초가 아니라 박에 맞춰 넘긴다(한 박 기준 1/3박, 1/2박) — 사용자 12/28 01:24
## 게임 쪽에서 뺀 것: 달리기 시작·멈춤에 뿌리던 흙먼지 두 줄(m.puff) — 사용자 규칙 "이펙트는 더 얹지 마"(DECISIONS). 꾸러미를 다시 넣으면 되살아나니 다시 뺄 것
## main.gd 가 정한 동작 이름(an)과 장(fr)을 받아, 그 동작이 시작된 박부터 흐른 박 수로 장을 고른다. 판정·소리·궤적은 예전 그대로다.
## F 한 장 = [그림 x, y, 너비, 높이, 발밑 기준 x, y, 그림자 가운데, 그림자 반너비] (점 단위. 게임 자리로는 반).  AT = 장이 바뀌는 때(박)
static var tex: Texture2D
static var cur: Array = []                                       # 지금 그릴 장. 비어 있으면 예전 시트를 쓴다
static var last: Array = []                                      # 방금 그린 장(먹 화면에서 주인공만 제 색으로 다시 그릴 때)
static var S := {}                                               # 흐름을 잇는 상태

static func reset() -> void:
	S = {"k": "move", "mv": "idle", "b0": 0.0, "an": "", "fr": 9.0, "ht": -99.0, "kt": -99.0, "kb": 0.0, "bt": -99.0, "rel": false}

## 박 자리(1/6박 눈금)에 맞춘 시작
static func _snap(bt: float) -> float:
	return roundf(bt * 6) / 6

## 벤 자세를 보일 때인가: 1/3박 자리까지. 음표를 늦게 쳐도 적어도 1/4박은 보인다
static func cutting(m, t: float, b: float) -> bool:
	return since(m, t, b) < 1.0 / 3 or m.vt - m.hero.t < b * .25

## 마지막으로 친 뒤 흐른 박 수. 음표를 조금 이르거나 늦게 쳐도 그림은 박에 맞춰 넘어간다
static func since(m, t: float, b: float) -> float:
	if S.is_empty():
		reset()
	if m.hero.t != S.kt:
		S.kt = m.hero.t
		S.kb = _snap((t - (m.vt - m.hero.t)) / b)
	var e: float = t / b - S.kb
	return e if e >= 0 else 0.0 if e > -.5 else 99.0

static func _loop(k: String, bt: float, per: float) -> Array:   # per 박에 한 바퀴
	var a: Array = F[k]
	return a[clampi(int(fposmod(bt / per, 1.0) * a.size() + .001), 0, a.size() - 1)]

static func _at(k: String, e: float, lim := 99) -> Array:        # 시작한 뒤 e 박
	var i := 0
	while i < mini(AT[k].size() - 1, lim) and e >= AT[k][i + 1] - .004:
		i += 1
	return F[k][i]

## m: main 노드, an·fr: 예전 코드가 고른 동작과 장, ult: 필살기 안무 중인가
static func pick(m, an: String, fr: float, t: float, b: float, vt: float, ult: bool) -> void:
	var bt := t / b
	if S.is_empty() or bt < S.bt - .01 or bt > S.bt + 4:
		reset()
	S.bt = bt
	cur = []
	if not m.fin.is_empty(): # 보스 발도: 반 박마다 칼이 한 칸씩 들어가고, 넷째 박에 찰칵, 다섯째 박에 참격
		S.k = "move"
		S.mv = "idle"
		cur = _at("fin", m.fin.t / b)
		return
	if m.qte.get("go", false):
		S.k = "move"
		S.mv = "idle"
		cur = F.iain[0] if (vt - m.qte.t0) / b < 1.0 / 3 else _loop("iaiw", bt, 4)
		return
	if an == "death":
		if S.k != "death":
			S.k = "death"
			S.b0 = _snap(bt)
		cur = _at("death", bt - S.b0)
		return
	if an == "jump" or an == "turn" or an.begins_with("iai"):
		S.k = "old"
		return
	if an.begins_with("atk"):
		S.rel = true
		if fr < 4 or not F.has(an): # 칼을 치켜든 채 떠 있는 안무, 악구가 시작되기 전의 빈 이름(atk0)은 예전 그림
			S.k = "old"
			S.an = "atk1" if F.has(an) else ""
			return
		var key: float = -1.0 if ult or m.hero.fx != null else m.hero.t
		if S.k != "atk" or S.an != an or (fr < 5 and S.fr >= 5) or key != S.ht:
			S.k = "atk"
			S.b0 = _snap(bt)
		S.an = an
		S.fr = fr
		S.ht = key
		cur = F[an][0 if fr < 5 else 1] # 치는 동안은 벤 자세 두 장. 궤적과 같은 때에 바뀐다
		return
	S.fr = 9.0
	if an == "hit":
		if S.k != "hit" or m.hero.t != S.ht:
			S.k = "hit"
			S.b0 = _snap(bt)
			S.ht = m.hero.t
		cur = _at("hit", bt - S.b0)
		return
	if S.rel: # 벤 자세가 막 풀렸다. 악구 끝에서 오래 버틴 뒤에도 칼을 거두는 장과 넣는 장을 1/3박씩 거쳐 걷는다
		S.rel = false
		if not ult and (S.k == "old" and F.has(S.an) or S.k == "atk" and bt - S.b0 > .5):
			S.k = "atk"
			S.b0 = _snap(bt) - 1.0 / 3
	if (S.k == "hit" or S.k == "atk" and not (ult and an == "idle")) and (bt - S.b0 < 1.1 or bt - S.b0 < 1.25 and fposmod(bt, .25) > .14 or S.k == "atk" and an == "sheathe" and m.hero.fx != null): # 다음 박까지 사이 장 두 장. 다음 음표를 조금 늦게 쳐도 걷는 장이 한순간 스치지 않게 0.1박 더(걷는 장이 곧 바뀔 때면 그때까지) 기다린다
		cur = _at("hit" if S.k == "hit" else S.an, bt - S.b0)
		return
	if an == "sheathe" and (ult or m.hero.has("ub") and m.hero.ub[3] == "sheathe" and m.mode == "cleared" and m.endAt - m.hero.ub[2] < .3): # 필살기가 칼을 넣은 자세로 끝났을 때
		S.k = "old"
		return
	var to: String = "dash" if an == "dash" else "idle" if an == "idle" or an == "sheathe" else "walk"
	if S.k != "move":
		S.k = "move"
		S.mv = to
	if to != S.mv: # 출발과 멈춤에도 사이 장 두 장(1/3박 눈금에서 바뀐다)
		if to == "dash" and S.mv != "go":
			S.mv = "go"
			S.b0 = roundf(bt * 3) / 3 # 가까운 1/3박 자리에서 시작한 것으로 쳐 첫 장이 너무 짧지 않게
		elif to != "dash" and (S.mv == "dash" or S.mv == "go"):
			S.mv = "brake"
			S.b0 = roundf(bt * 3) / 3 # 가까운 1/3박 자리에서 시작한 것으로 쳐 첫 장이 너무 짧지 않게
		elif S.mv != "go" and S.mv != "brake":
			S.mv = to
	if S.mv == "go" or S.mv == "brake":
		if bt - S.b0 < 2.0 / 3 - .004:
			cur = _at(S.mv, bt - S.b0)
			return
		S.mv = to
	cur = _loop("walk", bt, 2) if S.mv == "walk" else _loop("dash", bt, 1) if S.mv == "dash" else _loop("idle", bt, 2)

static func done() -> void:
	last = cur
	cur = []

## ui.gd 의 spr 이 부른다. 자리는 점 하나(반 칸)까지 맞춘다
static func spr(ctx, img: Array, x: float, y: float, flip: bool, o: Dictionary) -> void:
	if tex == null:
		tex = load("res://art/hero12.png")
	ctx.use(o.get("mat"))
	ctx.save()
	ctx.translate(roundf(x * 2) / 2, roundf(y * 2) / 2)
	if flip:
		ctx.scale(-1, 1)
	if o.has("a"):
		ctx.alpha = o.a
	ctx.image(tex, img[0], img[1], img[2], img[3], img[4] * .5, img[5] * .5, img[2] * .5, img[3] * .5, o.get("col", Color.WHITE))
	ctx.restore()

const AT := {"atk1": [0, 0.1667, 0.3333, 0.6667], "atk2": [0, 0.1667, 0.3333, 0.6667], "hit": [0, 0.3333, 0.6667], "go": [0, 0.3333], "brake": [0, 0.3333], "iain": [0], "fin": [0, 0.3333, 0.5, 1, 1.5, 2, 2.5, 3, 3.5, 4, 4.167, 5, 5.333, 5.667, 6.5, 8.5, 9], "death": [0, 0.3333, 0.6667, 1.333, 1.667, 2, 2.333]}
const F := {
	"idle": [[271,0,77,108,-43,-108,0,27], [666,0,77,106,-43,-106,0,27], [745,0,77,106,-42,-106,0,27], [824,0,77,106,-42,-106,0,27], [903,0,76,106,-42,-106,0,27], [350,0,77,108,-43,-108,0,27], [429,0,77,108,-43,-108,0,27], [192,0,77,109,-43,-109,0,27]],
	"walk": [[981,0,81,106,-43,-106,4,34], [1638,0,77,103,-43,-103,-6,32], [1143,0,77,105,-42,-105,-2,16], [587,0,77,107,-42,-107,0,12], [1222,0,76,105,-43,-104,2,24], [1717,0,77,103,-43,-103,-4,28], [1300,0,77,105,-42,-105,-1,15], [508,0,77,108,-42,-108,2,22]],
	"dash": [[1242,132,94,97,-55,-97,28,10], [1679,132,77,95,-47,-95,6,10], [1796,0,78,103,-46,-102,-12,24], [992,132,82,98,-51,-97,21,6], [1758,132,77,95,-47,-95,3,14], [1076,132,78,98,-46,-101,-10,33]],
	"go": [[755,132,75,99,-45,-99,-8,32], [673,132,80,100,-40,-99,-12,20]],
	"brake": [[0,237,95,94,-48,-94,4,42], [1379,0,80,104,-45,-104,0,34]],
	"hit": [[1461,0,97,104,-48,-105,0,48], [97,237,82,94,-51,-94,-10,40], [80,132,77,102,-45,-102,-7,36]],
	"atk1": [[0,0,91,130,-27,-130,13,40], [93,0,97,127,-29,-127,13,40], [1876,0,155,103,-26,-102,14,18], [352,132,83,101,-33,-100,14,18]],
	"atk2": [[863,237,94,86,-27,-86,14,41], [959,237,96,85,-27,-85,14,41], [437,132,74,101,-24,-101,13,25], [159,132,81,102,-32,-101,18,12]],
	"iain": [[1560,0,76,104,-43,-104,1,28]],
	"iaiw": [[513,132,78,101,-39,-101,2,30], [832,132,78,99,-39,-99,2,30], [912,132,78,99,-39,-99,2,30], [593,132,78,101,-39,-101,2,30]],
	"fin": [[1057,237,79,85,-41,-85,0,38], [1406,237,229,84,-80,-84,2,40], [1138,237,189,85,-37,-85,8,44], [676,237,185,87,-37,-87,8,44], [455,237,139,91,-36,-91,8,44], [181,237,104,93,-38,-93,7,43], [1837,132,98,95,-39,-95,6,41], [1420,132,92,96,-39,-96,6,40], [1156,132,84,98,-37,-98,6,38], [1937,132,80,95,-35,-95,6,38], [1514,132,80,96,-35,-96,6,38], [1338,132,80,97,-35,-97,6,38], [287,237,82,93,-37,-93,6,38], [371,237,82,93,-37,-93,6,38], [1596,132,81,96,-36,-96,6,38], [0,132,78,103,-40,-103,2,34], [1064,0,77,106,-43,-106,0,28]],
	"death": [[242,132,108,102,-42,-101,16,49], [596,237,78,90,-29,-89,12,36], [1329,237,75,85,-26,-84,12,36], [1637,237,80,80,-24,-79,12,36], [1719,237,106,59,-24,-58,12,36], [1827,237,114,54,-24,-53,32,56], [0,333,115,54,-24,-53,33,57]]
}
