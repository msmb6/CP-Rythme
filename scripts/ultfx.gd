## 필살기 화면. 세계(320x180, 월드 좌표 그대로)에 그린다. (원본 ULTFX)
class_name UltFX
extends RefCounted

const COL := {"W": "#7dea8c", "A": "#74d8ff", "S": "#ff8a3d", "D": "#ffe04d", "J": "#f1e9f5", "K": "#ff4f7b"}
const SKY := {"void": ["#e9e4da", "#cfc8bb"], "issen": ["#08060c", "#08060c"], "cross": ["#140a22", "#2a1238"], "season": ["#1a1030", "#3a1c48"], "W": ["#06201a", "#0e4434"], "A": ["#06142c", "#12385c"], "S": ["#240806", "#6a1c0a"], "D": ["#0c0a20", "#2a2658"], "crush": ["#16060a", "#3c0c18"], "band": ["#100c28", "#2c2060"], "flurry": ["#1c0614", "#4a0c2c"]}

static func cl(x: float, a := 0.0, b := 1.0) -> float:
	return maxf(a, minf(b, x))

static func ez(x: float) -> float:
	return 1 - pow(1 - cl(x), 3)

static func R(n: float) -> float:
	var x := sin(n * 127.1 + 3.7) * 43758.5453
	return x - floor(x)

# 배경: 필살기마다 다른 풍경(sprites_auto/필살기배경). 풍경 → 달 → 달 앞의 산·나무·불
static var MOON: Texture2D = load("res://art/ult_moon.png")
static var SCENE: Texture2D = load("res://art/ult_scene.png")
static var FIELD: Texture2D = load("res://art/ult_field.png")
static var ICE: Texture2D = load("res://art/ult_ice.png")
static var FIRE: Texture2D = load("res://art/ult_fire.png")
static var ROCK: Texture2D = load("res://art/ult_rock.png")
static var CRACK: Texture2D = load("res://art/ult_crack.png")
static var LAMP: Texture2D = load("res://art/ult_lamp.png")
const ICE_H := [143, 120, 107, 90, 88, 71, 65] # 얼음 가시 일곱 가지의 키(점)
const ICE_W := 54
const FIRE_W := 36
const SCENES := ["field", "void", "issen", "cross", "season", "W", "A", "S", "D", "crush", "band", "flurry"]

static func ice(h: float) -> int: # 바라는 키(단위)에 가장 가까운 얼음 가시
	var v := 0
	for i in range(1, ICE_H.size()):
		if absf(ICE_H[i] / 2.0 - h * .76) < absf(ICE_H[v] / 2.0 - h * .76):
			v = i
	return v

static func back(w: Gfx, u: Dictionary, t: float, b: float, _VX: float, VY: float, GY: float, st := -1) -> void:
	var k = u.kind
	var sc := SCENE
	var row := maxi(0, SCENES.find(k)) if k != null else 0
	if k == null and st >= 0 and st < 6: # 입력하는 동안은 스테이지마다 다른 풍경(sprites_auto/입력배경)
		sc = FIELD
		row = st
	w.save()
	w.set_transform(2, 0, 0, 2, 0, 0)
	w.alpha = 1
	w.image(sc, 0, row * 180, 320, 180, 0, 0, 320, 180)
	var q: float = (t - u.fin) / b if k != null else (t - u.t0) / (u.end - u.t0)
	var mr: float = (30 + q * 18 if k == "void" else 46.0) if k != null else 26 + q * 18
	var mc := "#fff" if k == "void" else "#ffb347" if k == "S" else "#fff7b0" if k == "D" else "#ff8a9c" if k == "crush" else "#f4ecd8"
	var mi := clampi(int(roundf((mr - 26) / 2)), 0, 11) # 도트 달: 반지름 26~48 을 크기별로 미리 그려 둠
	w.alpha = .75 + .25 * sin(t / b * 6.28)
	w.image(MOON, mi * 136, 136, 136, 136, 108, -2, 136, 136, Color(mc))
	w.alpha = .25 if k == "issen" else 1.0
	w.image(MOON, mi * 136, 0, 136, 136, 108, -2, 136, 136, Color(mc) if k != null and k != "issen" else Color.WHITE)
	w.alpha = 1
	w.image(sc, 320, row * 180, 320, 180, 0, 0, 320, 180)
	w.alpha = .8 # 발밑: 풍경의 땅과 물이 어렴풋이 비친다
	w.fill_rect(0, GY - VY, 320, 180, "#8b8474" if k == "void" else "#05030a")
	w.alpha = 1
	var lc = COL[k] if (k != null and COL.has(k)) else "#fff" if k == "void" else "#b3203a"
	w.fill_rect(0, GY - VY, 320, 1, lc)
	w.restore()

static func line(w: Gfx, x: float, y: float, a: float, L: float, th: float, c, al := 1.0) -> void:
	w.save()
	w.alpha = al
	w.translate(x, y)
	w.rotate(a)
	for q in tones(c, th): # 짙은 테 → 제 색 → 흰 심(sprites_auto/필살기참격)
		w.begin_path()
		w.move_to(-L * q[0], 0)
		w.line_to(0, -th * q[1])
		w.line_to(L * q[0], 0)
		w.line_to(0, th * q[1])
		w.fill(q[2])
	w.restore()

## 참격 한 줄을 칠할 켜: [길이, 굵기, 색]. 흰 참격과 가는 줄, 먹빛은 한 켜
static func tones(c, th: float) -> Array:
	var k: Color = c if c is Color else Color(c)
	if th < 2.2 or k.s < .1 or k.v < .5:
		return [[1.0, 1.0, k]]
	return [[1.0, 1.0, k.darkened(.35)], [.97, .74, k], [.9, .36, Color.WHITE]]

static func moon(w: Gfx, x: float, y: float, r: float, a: float, th: float, c, al := 1.0) -> void:
	w.save()
	w.alpha = al
	w.translate(x, y)
	w.rotate(a)
	var n := 0.0 # 바깥 날 쪽으로 점 하나씩 들여 가며 겹친다
	for q in tones(c, th):
		w.begin_path()
		w.arc(0, 0, r - n, -1.5, 1.5)
		w.arc(-th * q[1], 0, (r - n) * .98, 1.35, -1.35, true)
		w.fill(q[2])
		n += .8
	w.restore()

# 자유 입력 중: 누를 때마다 키 색의 칼자국이 남는다
static func scribble(w: Gfx, u: Dictionary, t: float, _vt: float, GY: float, cx: float) -> void:
	var i := 0
	for q in u.keys:
		var d: float = t - q.t
		var r := 1 - cl(d / .5)
		var a := R(i + 1) * 3.14
		var x := cx + (R(i * 3 + 2) - .5) * 110
		var y := GY - 34 + (R(i * 5 + 4) - .5) * 54
		if r > 0:
			if q.k == "K":
				moon(w, x, y, 24 + 20 * ez(d * 6), a * 2, 12 * r + 2, COL.K, r)
			else:
				line(w, x, y, a, 30 + 80 * ez(d * 7), 5 * r + .5, COL[q.k], cl(r * 1.6))
		else:
			line(w, x, y, a, 60, .5, COL[q.k], .22)
		i += 1

# 마무리. 반환값은 주인공의 자리와 자세
static func finale(w: Gfx, u: Dictionary, t: float, b: float, GY: float, xa: float, xb: float, puff: Callable) -> Dictionary:
	var k: String = u.kind
	var q: float = (t - u.fin) / b
	var cx := (xa + xb) / 2
	var cy := GY - 30
	var h := {"x": xb + 52, "y": GY, "an": "idle", "f": fmod(t / b * 4, 8), "flip": false}
	if k == "void":
		h = {"x": cx - 70, "y": GY, "an": "idle", "f": 0}
		for i in range(4):
			var d := q - i * .5
			if d > 0:
				w.alpha = cl(1.2 - d * .6)
				w.begin_path()
				w.ellipse(h.x, GY, d * 70, d * 12, 0, 0, 7)
				w.stroke("#6d6656", 1)
				w.alpha = 1
		if q > 1.9:
			for i in range(9):
				line(w, xa + (xb - xa + 20) * i / 8.0 - 10, cy, 1.57, 60, 1.6, "#15101c", cl(3.2 - q))
	elif k == "issen":
		h.an = "atk1" if q < .2 else "idle"
		if q < .2:
			h.f = 5
		if q < 1.5:
			line(w, cx, cy + 4, -.12, ez(q * 5) * 230, .7, "#fff")
		else:
			line(w, cx, cy + 4, -.12, 260, 12 * (1 - cl((q - 1.5) / .9)), "#fff", cl(2.6 - q))
	elif k == "cross":
		for i in range(2):
			var d := q - i * .5
			if d >= 0 and d < .7:
				moon(w, cx, cy, 52, 2.3 if i else -.8, 16 * (1 - d), "#f4ecd8", 1 - d)
		if q > 1:
			line(w, cx, cy, .78, 130 * ez((q - 1) * 5), 1.4, "#ff5b6b", cl(3 - q))
			line(w, cx, cy, -.78, 130 * ez((q - 1) * 5), 1.4, "#ff5b6b", cl(3 - q))
		if q > 2:
			line(w, cx, cy, .78, 170, 14 * (1 - cl(q - 2)), "#fff", cl(3 - q))
			line(w, cx, cy, -.78, 170, 14 * (1 - cl(q - 2)), "#fff", cl(3 - q))
		if q < 1:
			h.an = "atk2"
			h.f = 4 if fmod(q, .5) < .25 else 5
	elif k == "flurry":
		for i in range(16):
			var d := q - i * .125
			if d > 0 and d < .35:
				line(w, cx + (R(i + floor(u.fin)) - .5) * (xb - xa + 50), cy + (R(i * 7) - .5) * 46, R(i * 3) * 3.14, 95, 4 * (1 - d * 2.8), "#ffb0c8" if i % 3 else "#fff", 1 - d * 2.5)
		if q < 2.2:
			puff.call(cx + (randf() - .5) * 120, cy - 20, 1, ["#ffb0c8", "#ff7aa2", "#fff"], 60, 60, 1)
		if q > 2.5:
			for i in range(6):
				line(w, cx, cy, i * .52, 160, 9 * (1 - cl(q - 2.5)), "#fff", cl(3.4 - q))
		h.hide = q < 2.1
	elif k == "W":
		for i in range(9):
			var y := GY - i * 13
			var r := (14 + i * 7) * ez(q * 2)
			var a := t * 11 + i * .9
			moon(w, cx + sin(t * 5 + i * .5) * 5, y - 6, r, a, 5 + i * .6, "#7dea8c" if i % 2 else "#d8ffe0", .75 * cl(3.3 - q))
		h = {"x": cx + cos(t * 9) * 50, "y": GY - 40 - sin(q) * 24, "an": "atk2", "f": 4 + (1 if fmod(q * 4, 1) > .5 else 0), "flip": cos(t * 9) > 0}
		if q > 2.5:
			h = {"x": cx - 40, "y": GY, "an": "atk1", "f": 5}
			moon(w, cx, cy, 80, 0, 26 * (1 - cl(q - 2.5)), "#d8ffe0", cl(3.4 - q))
	elif k == "A":
		var n := 26
		var br := cl((q - 2) / .9)
		for i in range(n):
			var x := cx - 150 + i * 12
			var H := (26 + R(i) * 70) * ez((q - absf(i - n / 2.0) * .03) * 2.2)
			w.save()
			w.alpha = 1 - br
			w.translate(x + (R(i * 3) - .5) * 90 * br, -br * br * 40 * R(i))
			var iv := ice(26 + R(i) * 70) # 도트 얼음 가시: 땅에서 솟는다. 점 하나가 0.5단위
			var ih: float = ICE_H[iv] * minf(1, H / (26 + R(i) * 70))
			w.image(ICE, iv * ICE_W, 0, ICE_W, roundf(ih), -ICE_W / 4.0, GY + 1 - roundf(ih) / 2, ICE_W / 2.0, roundf(ih) / 2, Color.WHITE if i % 2 else Color(.72, .8, .92))
			w.restore()
		if q > 2:
			line(w, cx, cy, 0, 220, 9 * (1 - br), "#fff", 1 - br)
		h.x = xa - 60
		h.an = "atk1" if q > 2 and q < 2.3 else "idle"
		if h.an != "idle":
			h.f = 5
	elif k == "S":
		for i in range(8):
			var d := q - i * .2
			if d > 0:
				var x := cx - 130 + i * 36
				var H := 110 * ez(d * 2) * cl(3.2 - q)
				var fv := posmod(int(floorf(t / b * 6)) + i * 3, 4) # 도트 불기둥 네 장을 돌려 가며
				var fh := roundf(minf(H, FIRE.get_height()))
				w.alpha = .92
				w.image(FIRE, fv * FIRE_W, 0, FIRE_W, fh, roundf(x) - FIRE_W / 2.0, GY + 1 - fh, FIRE_W, fh)
				w.alpha = 1
		puff.call(cx + (randf() - .5) * 240, GY - 10, 1, ["#ff8a3d", "#ffe04d"], 30, -160, 1)
		if q > 2:
			moon(w, cx, cy, 90, -.4, 30 * (1 - cl(q - 2)), "#ffe9a0", cl(3 - q))
		h.x = xa - 58
		h.an = "atk2" if q < .3 or (q > 2 and q < 2.3) else "idle"
		if h.an != "idle":
			h.f = 5
	elif k == "D":
		var ss := [0, .5, .75, 1.5, 2]
		for i in range(ss.size()):
			var d: float = q - ss[i]
			if d >= 0 and d < .4:
				for j in range(7 if i == 4 else 3):
					var x0 := xa - 20 + R(i * 9 + j) * (xb - xa + 50)
					w.alpha = 1 - d * 2.2
					var y := 40.0
					var m := 0
					var lx := x0
					var lw := maxf(1, roundf((5.0 if i == 4 else 3.0) * (1 - d * 2.4) + .5))
					while y < GY: # 점으로 찍은 번개: 꺾이는 자리와 굵기는 그대로
						var nx := x0 + (R(m + j * 13 + i * 31) - .5) * 26
						for z in range(8):
							w.fill_rect(roundf(lerpf(lx, nx, z / 8.0) - lw / 2), y + z * 2, lw + absf(nx - lx) / 8, 2, "#fff" if j % 2 else "#ffe04d")
						lx = nx
						y += 16
						m += 1
					w.alpha = 1
		h = {"x": cx - 60, "y": GY - 44 * sin(cl(q / 2.4) * 3.14), "an": "atk2", "f": 2}
	elif k == "crush":
		if q < 1.8:
			h = {"x": xa - 30 + (cx - xa + 10) * ez(q / 1.6), "y": GY - 150 * sin(cl(q / 1.9) * 1.57), "an": "jump", "f": 0}
			moon(w, h.x + 20, h.y - 30, 18 + q * 16, -1.2, 9 + q * 5, "#ff4f7b", .9)
		else:
			var d := q - 2
			h = {"x": cx - 30, "y": GY, "an": "atk1", "f": 5}
			moon(w, cx, GY - 50 + minf(0, d) * 200, 92, 1.57, 34, "#ff4f7b", cl(1.2 - d))
			if d > 0:
				for i in range(12): # 땅에서 솟는 바위(sprites_auto/필살기참격): 가까운 것부터 솟았다가 가라앉는다
					var rv := floori(i / 2.0)
					var rh := roundf([84, 74, 64, 54, 46, 38][rv] * ez((d - i * .02) * 7) * (1 - cl(d * 2 - 1)))
					if rh > 0:
						w.image(ROCK, rv * 48, 0 if i % 2 else 88, 48, rh, roundf(cx + (12 + i * 13) * (1 if i % 2 else -1)) - 12, GY + 1 - rh / 2, 24, rh / 2)
				var cw := roundf(342 * ez(d * 4)) * 2 # 갈라진 땅: 한가운데에서 좌우로 벌어진다
				w.image(CRACK, 342 - cw / 2, 0, cw, 30, roundf(cx) - cw / 4, GY - 4, cw / 2, 15)
	elif k == "band":
		var n: int = u.keys.size()
		for i in range(n):
			var z = u.keys[i]
			var s := float(i) / n * 2.4
			var d := q - s
			var a := float(i) / n * 6.28 + t * 1.6
			var ox := 176 + 34 + cos(a) * 62
			var oy := 61 + 66 + sin(a) * 46
			var p := ez(d * 3)
			var x := ox + (cx - ox) * p if d > 0 else ox
			var y := oy + (cy - oy) * p if d > 0 else oy
			if d < .35:
				w.image(LAMP, 0, 0, 18, 25, roundf(x * 2) / 2 - 4.5, roundf(y * 2) / 2 - 5.5, 9, 12.5, Color(COL[z.k])) # 키의 색을 입은 초롱
		var ss := [0, .5, 1, 1.5, 2, 2.5]
		for i in range(ss.size()):
			var d: float = q - ss[i]
			if d >= 0 and d < .8:
				w.alpha = 1 - d
				w.begin_path()
				w.arc(cx, cy, 12 + d * (210 if i == 5 else 80), 0, 7)
				w.stroke("#fff" if i == 5 else "#ffe27a", 5 * (1 - d) if i == 5 else 2.0)
				w.alpha = 1
		h.x = xa - 56
		h.an = ("atk" + str(1 + int(floor(q * 2)) % 2)) if (fmod(q, .5) < .25 and q < 2.7) else "idle"
		if h.an != "idle":
			h.f = 5
	elif k == "season":
		var cs := ["#ffb0c8", "#7dea8c", "#ff8a3d", "#dff6ff"]
		for i in range(4):
			var c: String = cs[i]
			var d := q - i * .5
			if d >= 0 and d < .8:
				moon(w, cx, cy, 44 + i * 9, i * 1.57 + .4, 18 * (1 - d), c, 1.1 - d * 1.3)
			if d > 0 and d < 1.4:
				puff.call(cx + (randf() - .5) * 200, GY - 100 * randf(), 1, [c, "#fff"], 40, 50, 1.1)
		if q > 2.5:
			var c2 := ["#ffb0c8", "#7dea8c", "#ff8a3d", "#74d8ff"]
			for i in range(4):
				line(w, cx, cy, i * .785 + .2, 190, 10 * (1 - cl(q - 2.5)), c2[i], cl(3.5 - q))
		var i := mini(3, int(floor(q * 2)))
		h = {"x": xa - 50 if i % 2 else xb + 50, "y": GY - (18 if i % 3 else 0), "an": ("atk" + str(1 + i % 2)) if q < 2 else "idle", "f": 5 if q < 2 else 0, "flip": i % 2 == 0 and q < 2}
	var sh: Array = {"void": [1.5, 1.9], "issen": [.5, 1.5], "cross": [1.2, 2.0], "season": [2.0, 2.5], "flurry": [2.1, 2.5], "A": [2.45, 2.7], "S": [2.45, 2.7], "D": [2.45, 2.7], "band": [2.85, 3.1]}.get(k, []) # [칼을 넣기 시작, 찰칵] 박 (sprites_auto/쿠노이치_베고납도). 찰칵이 마지막 참격과 같은 순간
	if k == "void" and q < sh[0]: # 무념: 눈을 감고 서 있다가 뽑자마자 넣는다
		h.an = "iai_ready" if q < 1.3 else "iai"
		h.f = 0 if q >= 1.3 and q < 1.4 else 1
	elif sh.size() and q >= sh[0]:
		h.an = "sheathe"
		h.f = 0 if q < sh[1] else 1 if q < sh[1] + .2 else 2
		h.flip = false
	return h
