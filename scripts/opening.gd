## 오프닝: 그림 여덟 장을 천천히 흘려 보낸다. 자막 없음. 곡의 마디에 맞춰 장면이 바뀐다. (원본 OPENING.draw)
class_name Opening
extends RefCounted

const BPM := 84.0
const B := 60.0 / BPM
const BAR := B * 4
# s,e: 마디. x: 카메라 가로 이동(0 왼쪽 끝 ~ 1 오른쪽 끝). z: 확대. wv: 일렁임 [위, 아래, 세기]. p: 입자
const SH := [
	{"im": "op1", "s": 0, "e": 2, "x": [0, 1], "y": [0, .1], "z": [1.1, 1.1], "wv": [.62, 1, 1.2], "p": "petal", "in": 1.4},
	{"im": "op2", "s": 2, "e": 3.5, "x": [.5, .5], "y": [1, .15], "z": [1.22, 1.12], "wv": [0, .55, 1.6], "p": "ember2"},
	{"im": "op3", "s": 3.5, "e": 5, "x": [.35, .65], "y": [.1, .5], "z": [1.06, 1.26], "wv": [.6, 1, 1], "p": "ash", "shake": 1},
	{"im": "op4", "s": 5, "e": 6.5, "x": [.15, .75], "y": [.5, .4], "z": [1.05, 1.12], "wv": [0, 0, 0], "p": "dust", "dark": 1},
	{"im": "op5", "s": 6.5, "e": 8, "x": [1, 0], "y": [.5, .5], "z": [1, 1], "wv": [0, .5, 1.4], "p": "ember", "march": 1},
	{"im": "op6", "s": 8, "e": 9.5, "x": [.5, .5], "y": [.35, .6], "z": [1.3, 1.08], "wv": [0, 0, 0], "p": "ash", "dark": 1},
	{"im": "op7", "s": 9.5, "e": 11, "x": [.2, .8], "y": [.5, .5], "z": [1.04, 1.2], "wv": [0, 0, 0], "p": "ember", "dark": 1},
	{"im": "op8", "s": 11, "e": 13, "x": [.5, .5], "y": [.9, .35], "z": [1.34, 1.02], "wv": [0, .6, 1.5], "p": "ember2"},
]
const ED := [
	{"im": "ed1", "s": 0, "e": 2.5, "x": [.5, .5], "y": [1, 0], "z": [1.3, 1.06], "wv": [.7, 1, 1.2], "p": "petal", "in": .5},
	{"im": "ed2", "s": 2.5, "e": 5.5, "x": [1, .1], "y": [.5, .5], "z": [1.04, 1.04], "wv": [0, 0, 0], "p": "petal"},
	{"im": "ed3", "s": 5.5, "e": 8.5, "x": [.5, .6], "y": [.6, .4], "z": [1.3, 1.02], "wv": [.55, 1, .8], "p": "petal", "out": 1.1},
]
const END := 13.25
const SLASH := 13 # 13마디에 일섬, 그리고 제목

static func cl(x: float, a := 0.0, b := 1.0) -> float:
	return maxf(a, minf(b, x))

static func sm(x: float) -> float:
	x = cl(x)
	return x * x * (3 - 2 * x)

static func R(n: float) -> float:
	var x := sin(n * 91.7 + 1.3) * 43758.5
	return x - floor(x)

static func ez(x: float) -> float:
	return 1 - pow(1 - cl(x), 3)

static func shot(X: Gfx, I: Dictionary, S: Dictionary, k: float, t: float) -> void:
	var im: Texture2D = I.get(S.im)
	if im == null:
		return
	var z: float = S.z[0] + (S.z[1] - S.z[0]) * k
	var h := 270.0 * z
	var w := im.get_width() * h / im.get_height()
	var sx: float = S.x[0] + (S.x[1] - S.x[0]) * k
	var sy: float = S.y[0] + (S.y[1] - S.y[0]) * k
	var ox := -(w - 480) * sx
	var oy := -(h - 270) * sy
	if S.has("march"):
		oy += absf(sin(t / B * 3.1416)) * -1.6
	if S.has("shake"):
		ox += sin(t * 41) * 1.6 * (1 - k)
	var iw := float(im.get_width())
	var ih := float(im.get_height())
	X.use(X.sharp) # 천천히 밀고 키우는 동안 점이 두 칸·세 칸으로 들끓지 않게(sprites_auto/오프닝점)
	X.image(im, 0, 0, iw, ih, ox, oy, w, h)
	var a: float = S.wv[0]
	var b: float = S.wv[1]
	var m: float = S.wv[2]
	if m:
		var y := int(floor(a * 270))
		while y < b * 270:
			var f := sin((y / 270.0 - a) / (b - a if b - a != 0 else 1.0) * 3.14)
			var d := Core.jround(sin(y * .11 + t * 3.2) * m * f + sin(y * .31 - t * 5) * m * .5 * f)
			if d:
				# 원본은 그린 그림의 한 줄(2px)을 옆으로 밀어 다시 찍는다
				var src_y := (y - oy) / h * ih
				X.image(im, 0, src_y, iw, 2.0 / h * ih, ox + d, y, w, 2)
			y += 2
	X.use(null)

static func parts(X: Gfx, S: Dictionary, t: float, _k: float) -> void:
	var n := 26 if S.p == "dust" else 46
	var base := X.alpha
	for i in range(n):
		var r := R(i)
		var s := R(i * 3 + 1)
		var v := R(i * 7 + 2)
		var x: float
		var y: float
		var col: String
		var sz := 1 + int(floor(v * 2))
		if S.p == "petal":
			x = fposmod(r * 560 + t * (22 + s * 26), 560) - 40
			y = fposmod(s * 300 + t * (12 + v * 16) + sin(t * 1.7 + i) * 10, 300) - 15
			col = "#ffc2d4" if i % 3 else "#ff9ab8"
			sz = 2
		elif S.p == "ash":
			x = fposmod(r * 520 - t * (8 + s * 12) + 520 * 9, 520) - 20
			y = fposmod(s * 300 + t * (14 + v * 20), 300) - 15
			col = "#b9b2c4" if i % 4 else "#7d7488"
		elif S.p == "dust":
			x = fposmod(r * 500 + sin(t * .5 + i) * 14, 500)
			y = fposmod(s * 270 - t * 4 * v + 2700, 270)
			col = "#8fb4e8"
			sz = 1
		else:
			x = fposmod(r * 540 + sin(t * 1.3 + i * 2) * 16 - t * (30.0 if S.p == "ember" else 10.0) * s + 5400, 540) - 30
			y = fposmod(s * 300 - t * (26 + v * 44) + 3000, 300) - 15
			if S.p == "ember2":
				col = "#c77dff" if i % 3 else "#ff9bf0"
			else:
				col = "#ff8a3d" if i % 3 else "#ffd75e"
		X.alpha = base * (.35 + .65 * absf(sin(t * 2 + i))) * (.5 if S.p == "dust" else .9)
		X.fill_rect(Core.jround(x), Core.jround(y), sz, sz, col)
	X.alpha = base

## X: 화면(960x540)용 Gfx. 반환: 끝났으면 true
static func draw(X: Gfx, I: Dictionary, t: float, ending: bool) -> bool:
	var b := t / BAR
	X.save()
	X.set_transform(2, 0, 0, 2, 0, 0)
	X.alpha = 1
	X.fill_rect(0, 0, 480, 270, "#000")
	for S in (ED if ending else SH):
		var d: float = b - S.s
		var L: float = S.e - S.s
		if d < 0 or d > L + .16:
			continue
		var k := cl(d / (L + .16))
		var fin := sm(d / S.get("in", .3))
		var out := sm((L + .16 - d) / S.get("out", .3))
		X.alpha = minf(fin, out)
		X.fill_rect(0, 0, 480, 270, "#000")
		shot(X, I, S, k, t)
		parts(X, S, t, k)
		if S.has("dark"):
			var m := cl(k * 1.5 - .15)
			X.grad_rect(0, 0, 480, 270, [[0, Color(0, 0, 0, .95 - m * .75)], [cl(m * .8, .02, .98), Color(0, 0, 0, .55 - m * .5)], [1, Color(0, 0, 0, .95 - m * .6)]], false)
	X.alpha = 1
	# 달이 깨지는 순간과 마지막 일섬의 섬광
	var f1 := 9.0 if ending else b - 3.5
	if f1 >= 0 and f1 < .22:
		X.fill_rect(0, 0, 480, 270, Color(240 / 255.0, 225 / 255.0, 1, (1 - f1 / .22) * .8))
	var f2 := -9.0 if ending else b - SLASH
	if f2 >= -.12:
		if f2 < 0:
			X.fill_rect(0, 0, 480, 270, Color(0, 0, 0, sm((f2 + .12) / .1)))
		else:
			X.fill_rect(0, 0, 480, 270, "#000")
			var w := ez(f2 / .04) * 500 if f2 < .1 else 500.0
			var h := 1.5 if f2 < .1 else 1.5 + (f2 - .1) * 900
			X.save()
			X.translate(240, 135)
			X.rotate(-.12)
			X.fill_rect(-w, -h / 2, w * 2, h, "#fff")
			X.restore()
	X.fill_rect(0, 0, 480, 26, "#000")
	X.fill_rect(0, 244, 480, 26, "#000")
	X.restore()
	return b >= (8.8 if ending else END)
