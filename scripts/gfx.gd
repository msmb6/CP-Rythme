## 캔버스 2D 흉내: 원본 HTML 게임의 그리기 코드를 거의 그대로 옮기기 위한 즉시 그리기 층.
## RenderingServer 캔버스 항목을 풀로 두고, 재질(셰이더)이 바뀔 때마다 다음 항목으로 넘어가며 순서대로 그린다.
class_name Gfx
extends RefCounted

const TAU2 := TAU

var parent: RID
var pool: Array[RID] = []
var pool_mat: Array = []
var idx := -1
var item: RID
var cur_mat = null
var sharp = null       # 천천히 밀고 키우는 그림(오프닝·엔딩)에 쓰는 재질. 점이 들끓지 않게
var base = null        # 재질을 고르지 않았을 때 쓰는 것(점 크기를 고르게: main.gd 의 even_px)
var item_xf := Transform2D.IDENTITY
var xf := Transform2D.IDENTITY
var stack: Array = []
var alpha := 1.0
var path: Array = []   # 하위 경로 목록 (변환이 적용된 점)
var font: Font
var white: RID

static var _col_cache := {}

func _init(p: RID, f: Font = null) -> void:
	parent = p
	font = f

## CSS 색 문자열 → Color
static func C(s) -> Color:
	if s is Color:
		return s
	if _col_cache.has(s):
		return _col_cache[s]
	var c := Color.WHITE
	var t: String = s
	if t.begins_with("#"):
		var h := t.substr(1)
		if h.length() == 3:
			h = h[0] + h[0] + h[1] + h[1] + h[2] + h[2]
		c = Color.html(h)
	elif t.begins_with("rgba(") or t.begins_with("rgb("):
		var a := t.substr(t.find("(") + 1, t.find(")") - t.find("(") - 1).split(",")
		c = Color(float(a[0]) / 255.0, float(a[1]) / 255.0, float(a[2]) / 255.0, float(a[3]) if a.size() > 3 else 1.0)
	_col_cache[s] = c
	return c

static func rgba(r: float, g: float, b: float, a: float) -> Color:
	return Color(r / 255.0, g / 255.0, b / 255.0, clampf(a, 0.0, 1.0))

## 풀의 캔버스 항목을 모두 돌려준다 (끝낼 때)
func free_all() -> void:
	for r in pool:
		RenderingServer.free_rid(r)
	pool.clear()
	pool_mat.clear()

func begin() -> void:
	for i in range(pool.size()):
		RenderingServer.canvas_item_clear(pool[i])
	idx = -1
	cur_mat = 0  # 강제로 새 항목
	xf = Transform2D.IDENTITY
	stack.clear()
	alpha = 1.0
	path.clear()
	_next(null)

func _next(mat) -> void:
	idx += 1
	if idx >= pool.size():
		var r := RenderingServer.canvas_item_create()
		RenderingServer.canvas_item_set_parent(r, parent)
		RenderingServer.canvas_item_set_draw_index(r, idx)
		RenderingServer.canvas_item_set_default_texture_filter(r, RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_NEAREST)
		pool.append(r)
		pool_mat.append(null)
	item = pool[idx]
	var real = mat if mat else base
	if pool_mat[idx] != real:
		RenderingServer.canvas_item_set_material(item, real.get_rid() if real else RID())
		pool_mat[idx] = real
	RenderingServer.canvas_item_set_copy_to_backbuffer(item, false, Rect2())
	cur_mat = mat
	item_xf = Transform2D.IDENTITY

func use(mat) -> void:
	if mat != cur_mat:
		_next(mat)

## 화면 읽기 셰이더용: 이 항목을 그리기 직전에 화면을 복사한다
func backbuffer_item(mat, rect: Rect2) -> void:
	_next(mat)
	RenderingServer.canvas_item_set_copy_to_backbuffer(item, true, rect)

func _sync_xf() -> void:
	if item_xf != xf:
		RenderingServer.canvas_item_add_set_transform(item, xf)
		item_xf = xf

func _ident() -> void:
	if item_xf != Transform2D.IDENTITY:
		RenderingServer.canvas_item_add_set_transform(item, Transform2D.IDENTITY)
		item_xf = Transform2D.IDENTITY

# ---------- 상태
func save() -> void:
	stack.append([xf, alpha])

func restore() -> void:
	if stack.size():
		var s = stack.pop_back()
		xf = s[0]
		alpha = s[1]

func set_transform(a: float, b: float, c: float, d: float, e: float, f: float) -> void:
	xf = Transform2D(Vector2(a, b), Vector2(c, d), Vector2(e, f))

func translate(x: float, y: float) -> void:
	xf = xf * Transform2D(0.0, Vector2(x, y))

func scale(sx: float, sy: float) -> void:
	xf = xf * Transform2D(Vector2(sx, 0), Vector2(0, sy), Vector2.ZERO)

func rotate(a: float) -> void:
	xf = xf * Transform2D(a, Vector2.ZERO)

func _col(c) -> Color:
	var k: Color = C(c)
	k.a *= alpha
	return k

# ---------- 사각형
func fill_rect(x: float, y: float, w: float, h: float, c) -> void:
	if w == 0 or h == 0:
		return
	var k := _col(c)
	if k.a <= 0.001:
		return
	_sync_xf()
	RenderingServer.canvas_item_add_rect(item, Rect2(x, y, w, h).abs(), k)

## 변환 없이 화면 좌표 사각형 (UI용)
func rect_px(x: float, y: float, w: float, h: float, c: Color) -> void:
	if w <= 0 or h <= 0 or c.a <= 0.001:
		return
	_ident()
	RenderingServer.canvas_item_add_rect(item, Rect2(x, y, w, h), c)

# ---------- 경로
func begin_path() -> void:
	path.clear()

func _cur() -> Array:
	if path.is_empty():
		path.append([])
	return path[path.size() - 1]

func move_to(x: float, y: float) -> void:
	path.append([xf * Vector2(x, y)])

func line_to(x: float, y: float) -> void:
	_cur().append(xf * Vector2(x, y))

func close_path() -> void:
	var c := _cur()
	if c.size():
		path.append([c[0]])

func _arc_pts(cx: float, cy: float, rx: float, ry: float, rot: float, a0: float, a1: float, ccw: bool) -> void:
	var sweep: float
	if not ccw and a1 - a0 >= TAU:
		sweep = TAU
	elif ccw and a0 - a1 >= TAU:
		sweep = -TAU
	elif not ccw:
		sweep = fposmod(a1 - a0, TAU)
	else:
		sweep = -fposmod(a0 - a1, TAU)
	var sc := xf.get_scale().abs()
	var rr := maxf(rx * sc.x, ry * sc.y)
	var n := clampi(int(ceil(absf(sweep) * maxf(rr, 1.0) / 2.5)), 6, 96)
	var c := _cur()
	var rt := Transform2D(rot, Vector2(cx, cy))
	for i in range(n + 1):
		var a := a0 + sweep * float(i) / float(n)
		c.append(xf * (rt * Vector2(cos(a) * rx, sin(a) * ry)))

func arc(cx: float, cy: float, r: float, a0: float, a1: float, ccw := false) -> void:
	_arc_pts(cx, cy, maxf(r, 0.0), maxf(r, 0.0), 0.0, a0, a1, ccw)

func ellipse(cx: float, cy: float, rx: float, ry: float, rot: float, a0: float, a1: float, ccw := false) -> void:
	_arc_pts(cx, cy, maxf(rx, 0.0), maxf(ry, 0.0), rot, a0, a1, ccw)

func quad_to(cpx: float, cpy: float, x: float, y: float) -> void:
	var c := _cur()
	if c.is_empty():
		c.append(xf * Vector2(cpx, cpy))
	var p0: Vector2 = xf.affine_inverse() * c[c.size() - 1]
	for i in range(1, 9):
		var t := float(i) / 8.0
		var q := p0 * (1 - t) * (1 - t) + Vector2(cpx, cpy) * 2 * (1 - t) * t + Vector2(x, y) * t * t
		c.append(xf * q)

func fill(c) -> void:
	var k := _col(c)
	if k.a <= 0.001:
		return
	_ident()
	for sp in path:
		if sp.size() >= 3:
			poly_abs(PackedVector2Array(sp), k)

func poly_abs(pts: PackedVector2Array, k: Color) -> void:
	_ident()
	var tri := Geometry2D.triangulate_polygon(pts)
	if tri.size():
		RenderingServer.canvas_item_add_triangle_array(item, tri, pts, PackedColorArray([k]))
	else:
		# 꼬인 다각형: 무게중심 부채꼴로 대충 채운다
		var cen := Vector2.ZERO
		for p in pts:
			cen += p
		cen /= pts.size()
		var idxs := PackedInt32Array()
		var pp := PackedVector2Array([cen])
		pp.append_array(pts)
		for i in range(pts.size()):
			idxs.append_array([0, 1 + i, 1 + (i + 1) % pts.size()])
		RenderingServer.canvas_item_add_triangle_array(item, idxs, pp, PackedColorArray([k]))

func stroke(c, width: float) -> void:
	var k := _col(c)
	if k.a <= 0.001:
		return
	_ident()
	var sc := xf.get_scale().abs()
	var wpx := maxf(0.5, width * (sc.x + sc.y) * 0.5)
	for sp in path:
		if sp.size() >= 2:
			RenderingServer.canvas_item_add_polyline(item, PackedVector2Array(sp), PackedColorArray([k]), wpx, true)

## 그라데이션 사각형 (세로 vert=true / 가로). stops: [[위치, Color], ...]
func grad_rect(x: float, y: float, w: float, h: float, stops: Array, vert: bool) -> void:
	_sync_xf()
	for i in range(stops.size() - 1):
		var p0: float = stops[i][0]
		var p1: float = stops[i + 1][0]
		var c0: Color = C(stops[i][1])
		var c1: Color = C(stops[i + 1][1])
		c0.a *= alpha
		c1.a *= alpha
		var pts: PackedVector2Array
		var cols: PackedColorArray
		if vert:
			pts = PackedVector2Array([Vector2(x, y + h * p0), Vector2(x + w, y + h * p0), Vector2(x + w, y + h * p1), Vector2(x, y + h * p1)])
			cols = PackedColorArray([c0, c0, c1, c1])
		else:
			pts = PackedVector2Array([Vector2(x + w * p0, y), Vector2(x + w * p1, y), Vector2(x + w * p1, y + h), Vector2(x + w * p0, y + h)])
			cols = PackedColorArray([c0, c1, c1, c0])
		RenderingServer.canvas_item_add_polygon(item, pts, cols)

# ---------- 그림
func image(tex: Texture2D, sx: float, sy: float, sw: float, sh: float, dx: float, dy: float, dw: float, dh: float, mod := Color.WHITE) -> void:
	if tex == null:
		return
	var k := mod
	k.a *= alpha
	if k.a <= 0.001:
		return
	_sync_xf()
	RenderingServer.canvas_item_add_texture_rect_region(item, Rect2(dx, dy, dw, dh), tex.get_rid(), Rect2(sx, sy, sw, sh), k, false, true)

## 다각형 모양으로 오린 그림. poly: 현재 변환 좌표계의 점들, img_rect: 그림이 놓이는 자리, src: 원본 영역
func image_clip(tex: Texture2D, poly: PackedVector2Array, img_rect: Rect2, src: Rect2, mod := Color.WHITE, flip_x := false) -> void:
	if tex == null:
		return
	var k := mod
	k.a *= alpha
	if k.a <= 0.001:
		return
	var r := PackedVector2Array([img_rect.position, Vector2(img_rect.end.x, img_rect.position.y), img_rect.end, Vector2(img_rect.position.x, img_rect.end.y)])
	var parts := Geometry2D.intersect_polygons(poly, r)
	var ts := Vector2(tex.get_width(), tex.get_height())
	_sync_xf()
	for p in parts:
		var uv := PackedVector2Array()
		for q in p:
			var f := (q - img_rect.position) / img_rect.size
			if flip_x:
				f.x = 1.0 - f.x
			uv.append((src.position + f * src.size) / ts)
		var tri := Geometry2D.triangulate_polygon(p)
		if tri.size():
			RenderingServer.canvas_item_add_triangle_array(item, tri, p, PackedColorArray([k]), uv, PackedInt32Array(), PackedFloat32Array(), tex.get_rid())

# ---------- 글자 (화면 좌표, 원본의 text())
func text_px(s: String, x: float, y: float, size: int, col: Color, align: int, outline: Color, ow: float) -> void:
	if font == null or s == "":
		return
	_ident()
	var wdt := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var px := x
	if align == 1:
		px = x - wdt / 2.0
	elif align == 2:
		px = x - wdt
	px = round(px)
	var pos := Vector2(px, round(y))
	if ow > 0 and outline.a > 0:
		var oc := outline
		oc.a *= alpha
		# 원본 canvas strokeText(lineWidth=ow)는 글자 밖으로 ow/2만큼 나온다.
		# Godot의 외곽선 크기 n은 밖으로 n/4만큼이라(재어 봄: 24px 글자에 4 → 한쪽 1px, 8 → 2px) 2배로 넘긴다
		font.draw_string_outline(item, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, int(round(ow * 2)), oc)
	var fc := col
	fc.a *= alpha
	font.draw_string(item, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, fc)
