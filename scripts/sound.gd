## 소리. 원본은 Web Audio로 실시간 합성했지만, Godot 판은 같은 코드로 미리 합성해 둔 음원(audio/)을 튼다.
## 곡은 층(stem) 4개를 동시에 틀고 몰입도에 따라 볼륨만 바꾼다. 효과음 파일은 앞에 LEAD초 무음이 있어
## 재생 시작 위치를 당겨 박자 위에 정확히 떨어뜨린다.
class_name Sound
extends Node

const LEAD := 0.12
# 측정(tests/sync_analyze.py)으로 찾은 고정 오차: 효과음이 곡보다 약 2.8ms(128샘플) 일찍 들렸다. 그만큼 늦춘다
const SFX_OFFSET := 0.0028
# mist(안개 고개)·shrine(구름 위 신사)은 12/26에 더한 곡. 그 스테이지가 쓰던 곡과 템포가 같다
const BPM := {"road": 112.0, "king": 126.0, "fire": 124.0, "moon": 140.0, "mist": 112.0, "shrine": 124.0}
# 곡마다 마디별 화음 이름 (원본 SONG.ch)
const CH := {
	"road": ["A", "A", "F", "G", "A", "C", "F", "Em"],
	"king": ["D", "D", "B", "A", "D", "F", "B", "A"],
	"fire": ["A", "F", "C", "G", "A", "F", "D", "E"],
	"moon": ["A", "A", "F", "E", "A", "C", "D", "E"],
	"mist": ["Em", "F", "Em", "D", "Em", "C", "F", "E"],
	"shrine": ["F", "G", "Em", "A", "F", "G", "C", "E"],
}

var ready_ok := false
var stems := {}            # name -> [AudioStream x4]
var players: Array[AudioStreamPlayer] = []
var gains := [1.0, 0.0, 0.0, 0.0]
var gain_t := [1.0, 0.0, 0.0, 0.0]
var ducks := [1.0, 1.0, 1.0, 1.0]
var duck_t := [1.0, 1.0, 1.0, 1.0]
var duck_tau := [.12, .12, .12, .12]
var cur = null             # {name, len, lv}
var so := false
var mus := .78
var mus_t := .78
var mus_tau := .08
var dipv := 0.0 # 묵직한 한 방에 곡이 잠깐 비켜서는 크기(0~1, TODO 257)
var lp := 20000.0
var lp_t := 20000.0
var lp_tau := .12
var lp_sweep := -1.0       # 맞았을 때 700 → 20000 지수 상승
var bend := -1.0 # 쓰러졌을 때 곡이 늘어지는 중이면 0부터 흐른 시간(TODO 291)
const BEND_T := .95
var pool: Array[AudioStreamPlayer] = []
var steals := 0
var pi := 0
var cache := {}
var sched: Array = []
var us := -1
var op_player: AudioStreamPlayer
var op_fade := -1.0
# 곡 시계
var loops := 0
var play_frames := 0
var prev_pos := 0.0
var est := 0.0
var est_ok := false
var frame_us := 0
var paused := false
# 소리 장치가 없을 때(Dummy) 곡 위치가 들쭉날쭉하게 나가므로 곡 시계를 벽시계로 잰다
var wall := false
var wall_t0 := 0
var wall_pause_us := 0
var wall_pause_at := 0
var b_music := 0
var b_sfx := 0
var b_op := 0
var lpf: AudioEffectLowPassFilter
# 웹판(TODO 297·303): Godot는 웹에서 소리를 브라우저에 맡긴다(Sample). 그래서 버스 효과가 듣지 않고, 처음 트는 음원은 그 자리에서 푸느라
# 네 층이 어긋나 시작하고, 알려 주는 재생 위치도 실제보다 0.2~0.7초 늦었다. 필터·시작 시각·시계를 브라우저 것으로 쓴다(export_presets.cfg 의 cpLp·cpAt·cpNow)
var web = null # 웹판의 window. 다른 판에서는 null
var web_lp := 0.0
var web_t0 := 0.0 # 곡이 시작된 브라우저 소리 시계(초)
var web_hold := 0.0 # 쉼표를 건 곡 시각
var web_lat := .04 # 귀에 늦게 들리는 시간. 1초마다 다시 읽는다
var web_lat_n := 0
var web_raw := false # 시험용: 예전처럼 키가 전해진 때를 누른 때로
var web_op := 0.0 # 오프닝·엔딩이 시작된 소리 시계
var web_q: Array = [] # 미리 풀어 둘 음원
var web_idle := false # 연주 중이 아닐 때만 조금씩 푼다(main이 알려 줌)
var web_wait := 0
# 사용자 음량(처음 화면·쉼표의 M·F, 0~1). 곡 버스는 몰입도 연출(mus)에 곱하고, 효과음 버스는 기본 2.5배에 곱한다. 오프닝·엔딩 곡(Op)은 곡 음량을 따른다
var user_mus := 1.0
var user_sfx := 1.0

func set_volumes(m: float, s: float) -> void:
	user_mus = clampf(m, 0.0, 1.0)
	user_sfx = clampf(s, 0.0, 1.0)
	AudioServer.set_bus_volume_db(1, linear_to_db(maxf(1e-5, mus * user_mus)))
	AudioServer.set_bus_volume_db(2, linear_to_db(maxf(1e-5, 2.5 * user_sfx)))
	AudioServer.set_bus_volume_db(3, linear_to_db(maxf(1e-5, user_mus)))
	AudioServer.set_bus_mute(1, user_mus <= 0.0)
	AudioServer.set_bus_mute(2, user_sfx <= 0.0)
	AudioServer.set_bus_mute(3, user_mus <= 0.0)

# 시험용 고정 시계(명령줄 fixed): 곡 시간이 프레임마다 정확히 1/60초씩 간다. 화면 회귀 시험을 위해
var fixed := false

func _ready() -> void:
	fixed = OS.get_cmdline_user_args().has("fixed")
	wall = AudioServer.get_driver_name() == "Dummy" and not OS.get_cmdline_user_args().has("nowall")
	_buses()
	for i in range(4):
		var p := AudioStreamPlayer.new()
		p.bus = "Music"
		add_child(p)
		players.append(p)
	for i in range(48): # 32개면 필살기를 마구 칠 때 울리던 음이 끊겼다(75초에 6~10번, TODO 308)
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		pool.append(p)
	op_player = AudioStreamPlayer.new()
	op_player.bus = "Op"
	add_child(op_player)

## 끝낼 때 재생 중인 소리를 멈추고 붙든 음원을 놓는다 (끝낼 때 누수 경고가 남지 않게)
func _exit_tree() -> void:
	stop_all()

var closed := false # 끝내는 중: 더는 소리를 내지 않는다(끝내기 직전 두 프레임 사이에 효과음이 다시 읽혀 누수 경고가 나던 것)

func stop_all() -> void:
	closed = true
	var all: Array = players.duplicate()
	all.append_array(pool)
	all.append(op_player)
	for p in all:
		p.stop()
		p.stream = null
	cache.clear()
	stems.clear()
	sched.clear()

func _buses() -> void:
	AudioServer.bus_count = 4
	AudioServer.set_bus_name(1, "Music")
	AudioServer.set_bus_name(2, "SFX")
	AudioServer.set_bus_name(3, "Op")
	for i in [1, 2, 3]:
		AudioServer.set_bus_send(i, "Master")
	var comp := AudioEffectCompressor.new()
	comp.threshold = -10
	comp.ratio = 4
	comp.attack_us = 3000
	comp.release_ms = 120
	AudioServer.add_bus_effect(0, comp)
	AudioServer.set_bus_volume_db(0, linear_to_db(.8))
	lpf = AudioEffectLowPassFilter.new()
	lpf.cutoff_hz = 20000
	AudioServer.add_bus_effect(1, lpf)
	AudioServer.set_bus_volume_db(1, linear_to_db(.78))
	AudioServer.set_bus_volume_db(2, linear_to_db(2.5)) # 효과음 파일은 0.4배로 저장했다
	var lim := AudioEffectHardLimiter.new() # 오프닝을 올린 만큼 생기는 짧은 봉우리를 -1dBFS에서 잡는다
	lim.ceiling_db = -1.0
	AudioServer.add_bus_effect(3, lim)
	b_music = 1
	if OS.has_feature("web"):
		web = JavaScriptBridge.get_interface("window")
		if web != null and JavaScriptBridge.eval("typeof window.cpLp") != "function":
			web = null

## 웹판: 음원을 브라우저가 바로 틀 수 있게 풀어 둔다(처음 틀 때 풀면 그만큼 늦게 시작한다)
func _unpack(st: AudioStream) -> void:
	if st != null and not AudioServer.is_stream_registered_as_sample(st):
		AudioServer.register_stream_as_sample(st)

## 웹판: 곧 쓸 곡을 쉬는 화면에서 미리 풀어 둔다
func prep(nm: String) -> void:
	if web == null or not stems.has(nm):
		return
	for i in range(3, -1, -1):
		web_q.push_front(stems[nm][i])

## 웹판: 키를 누른 바로 그때. 화면을 그리느라 바쁘면 게임에는 늦게 전해진다(TODO 307)
func key_ts(pk: int, ts: int) -> int:
	if web == null or web_raw:
		return ts
	var c := "Space" if pk == KEY_SPACE else "Key" + char(pk) if pk >= KEY_A and pk <= KEY_Z else ""
	var age: float = float(web.cpAge(c)) if c != "" else -1.0
	return ts - int(age * 1000) if age >= 0 and age < 200 else ts

func _web_song() -> float:
	return web_hold if paused else float(web.cpNow()) - web_t0

## 곡 층 읽기 (원본의 합성 대신). progress(0~1)를 알려준다
var init_ms := 0.0

func init(progress: Callable) -> void:
	var t0 := Time.get_ticks_usec()
	var names := ["road", "king", "fire", "moon", "mist", "shrine"]
	var k := 0
	for n in names:
		var a: Array = []
		for s in range(4):
			var st: AudioStream = load("res://audio/music/%s_%d.ogg" % [n, s])
			st.loop = true
			a.append(st)
			k += 1
			progress.call(k / (4.0 * names.size()))
		stems[n] = a
	# 효과음도 미리 모두 읽는다. 처음 쓰는 순간 디스크에서 읽으면 그 프레임이 늦어진다
	var names_s := {}
	for f in ResourceLoader.list_directory("res://audio/sfx"):
		if f.ends_with(".ogg"):
			names_s[f.get_basename()] = true
	for nm in names_s:
		sfx_stream(nm)
	if web != null:
		for st in stems.road:
			_unpack(st)
		_unpack(load("res://audio/music/opening.ogg"))
		for nm in names_s:
			if not nm.begins_with("ult"): # 필살기 것(160개)은 처음 쓸 때 푼다
				web_q.append(cache[nm])
		web_q.append(load("res://audio/music/ending.ogg"))
	ready_ok = true
	init_ms = (Time.get_ticks_usec() - t0) / 1000.0

func sfx_stream(nm: String) -> AudioStream:
	if not cache.has(nm):
		cache[nm] = load("res://audio/sfx/%s.ogg" % nm)
	return cache[nm]

# ---------- 시계
func lat() -> float:
	if fixed:
		return 0.0
	if web != null: # 엔진 값에는 웹에서 거치지 않는 섞기 버퍼(46ms쯤)가 들어 있어 판정이 그만큼 어긋났다
		return web_lat
	return minf(.25, AudioServer.get_output_latency())

func _wall_song() -> float:
	var now := Time.get_ticks_usec()
	var pz := wall_pause_us + ((now - wall_pause_at) if paused else 0)
	return (now - wall_t0 - pz) / 1e6

func _raw_song() -> float:
	if cur == null:
		return 0.0
	if wall:
		return _wall_song()
	if web != null:
		return _web_song()
	var p := players[0].get_playback_position()
	play_frames += 1
	if play_frames < 15 and p > 1.0:
		p = 0.0 # 곡을 막 바꾼 직후에는 이전 곡의 위치가 남아 있을 수 있다
	if p < prev_pos - cur.len * .5:
		loops += 1
	prev_pos = p
	return loops * cur.len + p + AudioServer.get_time_since_last_mix()

## 귀에 들리는 곡 시간. 오디오 시계는 계단식이라 프레임 시계로 매끈하게 잇는다
func time(at_us := -1) -> float:
	if cur == null:
		return 0.0
	var extra := 0.0
	if at_us >= 0 and not paused and not fixed:
		extra = (at_us - frame_us) / 1e6
	return est + extra - lat()

## 다음에 섞일 소리 덩어리가 시작하는 곡 위치. 지금 play()한 효과음은 여기서부터 들린다
func mix_pos() -> float:
	if cur == null:
		return 0.0
	if fixed:
		return est
	if wall:
		return _wall_song()
	if web != null:
		return _web_song()
	var p := players[0].get_playback_position()
	if play_frames < 15 and p > 1.0:
		p = 0.0
	var l := loops
	if p < prev_pos - cur.len * .5:
		l += 1
	return l * cur.len + p

## 소리 낼 때 기준이 되는 지금 (지연 없는 곡 시간)
func now_song() -> float:
	if cur == null:
		return 0.0
	return est + (0.0 if paused or fixed else (Time.get_ticks_usec() - frame_us) / 1e6)

func _process(delta: float) -> void:
	var now := Time.get_ticks_usec()
	var dt := (now - frame_us) / 1e6 if frame_us > 0 else delta
	frame_us = now
	if web != null:
		web_lat_n -= 1
		if web_lat_n <= 0:
			web_lat_n = 60
			web_lat = clampf(float(web.cpLat()), 0.0, .25) + .006 # 브라우저의 압축기가 6ms 미리 본다
	if web_idle and web_q.size():
		web_wait -= 1
		if web_wait <= 0:
			var st: AudioStream = web_q.pop_front()
			var had := AudioServer.is_stream_registered_as_sample(st)
			_unpack(st)
			web_wait = 0 if had else 1 if st.get_length() < 5 else 12 # 곡 한 층은 한 프레임을 다 쓴다
	if fixed:
		op_frames += 1
		if cur != null and not paused:
			est += 1.0 / 60.0
	elif cur != null and not paused:
		var raw := _raw_song()
		if bend >= 0 or not est_ok or absf(raw - (est + dt)) > .06: # 늘어지는 동안은 곡을 그대로 따라간다
			est = raw
			est_ok = true
		else:
			est += dt
			est += (raw - est) * .08
	if paused:
		return
	var f := func(c: float, t: float, tau: float) -> float: return t + (c - t) * exp(-delta / maxf(tau, .001))
	for i in range(4):
		gains[i] = f.call(gains[i], gain_t[i], .08)
		ducks[i] = f.call(ducks[i], duck_t[i], duck_tau[i])
		# 음량이 그대로면 쓰지 않는다. 쓸 때마다 엔진이 버스 표를 새로 만든다(TODO 274)
		var db := linear_to_db(maxf(1e-5, gains[i] * ducks[i]))
		if absf(db - players[i].volume_db) > .01:
			players[i].volume_db = db
	if bend >= 0:
		bend += delta
		var k := minf(1.0, bend / BEND_T)
		_pitch(1.0 - .72 * k * k)
		web_t0 += delta * .72 * k * k # 늘어지는 만큼 곡 시각도 늦게 간다
		mus = .78 * (1.0 - k * k * k)
		if k >= 1: # 다 멎은 뒤 먹먹한 반주가 천천히 돌아온다
			bend = -1.0
			_pitch(1.0)
			set_mus(.78, .9)
	mus = f.call(mus, mus_t, mus_tau)
	dipv *= exp(-delta / .12)
	AudioServer.set_bus_volume_db(1, linear_to_db(maxf(1e-5, mus * user_mus * (1.0 - dipv))))
	if lp_sweep >= 0:
		lp_sweep += delta
		lp = 700.0 * pow(20000.0 / 700.0, minf(1.0, lp_sweep / .45))
		if lp_sweep >= .45:
			lp_sweep = -1
	else:
		lp = f.call(lp, lp_t, lp_tau)
	lpf.cutoff_hz = clampf(lp, 20, 20500)
	if web != null and absf(lp - web_lp) > web_lp * .01: # 웹판은 버스 효과를 쓰지 못해 브라우저의 필터를 움직인다(export_presets.cfg 의 cpLp)
		web_lp = lp
		web.cpLp(lp)
	if op_fade >= 0:
		op_fade += delta
		op_player.volume_db = op_gain + linear_to_db(maxf(1e-5, exp(-op_fade / .08)))
		if op_fade > .6:
			op_player.stop()
			op_fade = -1
	# 예약된 효과음
	if sched.size():
		var ns := mix_pos()
		var keep: Array = []
		for e in sched:
			if e.at - ns <= LEAD:
				_fire_at(e.name, e.at, e.vol, e.pit)
			else:
				keep.append(e)
		sched = keep

## song 위치(곡 시간)에서 소리가 시작되게 튼다. target이 null이면 바로.
## 오디오 스레드를 잠그고 위치를 읽어야, 읽은 뒤 섞기가 한 번 지나가 한 덩어리(약 12ms) 늦는 일이 없다
## 매번 다른 소리(손맛 vary, TODO 308 + 12/30 확장): 음이 없는 소리는 높이를 ±5~6% 다섯 가지로, 음이 있는 효과음은 음정이 깨지지 않는 범위(±0.45%)의 높이와 음량(±5%)을 다섯 가지로 돌려 잇달아 똑같이 들리지 않게 한다
const VARY := {"note_click": .05, "elem_W": .05, "elem_S": .05, "elem_D": .06, "kill": .05}
const VARY_PITCHED := ["note_", "elem_A", "parry", "blow_", "finish_", "ultkey_", "weak_"]
const VARY_K := [0.0, 1.0, -.7, .5, -1.0]
const VARY_V := [1.0, 1.04, .96, 1.02, .95]
var vary_i := {}

var slog = null # 시험용: 배열이면 튼 소리의 이름과 크기, 높이를 적는다
func _fire_at(nm: String, target, vol := 1.0, pit := 1.0) -> void:
	if closed:
		return
	if Juice.on("vary"):
		if VARY.has(nm):
			vary_i[nm] = vary_i.get(nm, -1) + 1
			pit *= 1.0 + VARY[nm] * VARY_K[vary_i[nm] % 5]
		else:
			for pfx in VARY_PITCHED:
				if nm.begins_with(pfx):
					vary_i[pfx] = vary_i.get(pfx, -1) + 1
					var vi: int = vary_i[pfx] % 5
					pit *= 1.0 + .0045 * VARY_K[vi]
					vol *= VARY_V[vi]
					break
	if slog != null:
		slog.append("%s %.2f%s" % [nm, vol, "" if is_equal_approx(pit, 1.0) else " x%.3f" % pit])
	var st := sfx_stream(nm)
	if st == null:
		return
	# 쉬고 있는 재생기를 고른다. 모두 울리고 있을 때만 차례대로 하나를 끊는다
	var p := pool[pi]
	for k in range(pool.size()):
		var q := pool[(pi + k) % pool.size()]
		if not q.playing:
			p = q
			pi = (pi + k) % pool.size()
			break
	pi = (pi + 1) % pool.size()
	if p.playing:
		steals += 1
	AudioServer.lock() # 막 끝난 재생기를 다시 쓸 때 섞는 쪽이 그것을 치우는 중일 수 있어 음원·음량을 바꾸는 것부터 잠근다(TODO 274)
	p.stream = st
	p.volume_db = linear_to_db(maxf(1e-5, vol))
	p.pitch_scale = pit
	var d: float = 0.0 if target == null else float(target) - mix_pos()
	if web != null: # 앞의 무음을 건너뛰고, 울릴 시각을 그대로 브라우저에 맡긴다(늦었으면 바로)
		var pre := clampf(d, 0.0, .01)
		if pre > 0:
			web.cpWhen(web_t0 + float(target) - pre)
		p.play(LEAD - pre)
		web.cpWhen(0)
	else:
		p.play(LEAD - clampf(d + SFX_OFFSET, 0.0, LEAD))
	AudioServer.unlock()

## song 시각(곡 시간)에 울린다. 이미 지났으면 바로
func _at(nm: String, song: float, vol := 1.0, pit := 1.0) -> void:
	if song - mix_pos() > LEAD:
		sched.append({"name": nm, "at": song, "vol": vol, "pit": pit})
	else:
		_fire_at(nm, song, vol, pit)

func _now(nm: String, vol := 1.0) -> void:
	_fire_at(nm, null, vol)

## 조금 일찍 누르면 박자 위에 떨어지게 최대 70ms 미룬다
func _near(nm: String, song: float, vol := 1.0, pit := 1.0) -> void:
	var ns := now_song()
	_fire_at(nm, ns + clampf(song - ns, 0.0, .07), vol, pit)

# ---------- 곡
func play(nm: String) -> void:
	if closed or not stems.has(nm):
		return # 끝내는 중(stop_all 뒤)에는 곡을 다시 틀지 않는다 — 오프닝 중에 창을 닫으면 다음 프레임에 처음 화면으로 넘어가며 여기서 오류가 났다
	# 네 층을 잠그고 한꺼번에 튼다: 트는 사이에 소리 섞기가 끼어들면 층끼리 한 덩어리(약 12ms) 이상 어긋난 채 스테이지 내내 간다
	# (12/28에 재어 보니 1000번 가운데 11번, 잠그면 0번 — TODO 274)
	if bend >= 0: # 늘어지던 중에 다시 시작
		bend = -1.0
		mus = .78
	set_mus(.78, .08) # 필살기나 발도 도중(곡이 작아져 있는 때) 처음 화면으로 나와도 다음 곡은 제 크기로
	_pitch(1.0)
	if web != null:
		for st in stems[nm]:
			_unpack(st)
	AudioServer.lock()
	for i in range(4):
		var p := players[i]
		p.stop()
		p.stream = stems[nm][i]
		gains[i] = 1.0 if i == 0 else 0.0
		gain_t[i] = gains[i]
		p.volume_db = linear_to_db(maxf(1e-5, gains[i] * ducks[i]))
	if web != null: # 네 층을 0.06초 뒤 같은 순간에 켠다. 그 순간이 곡의 0초
		web_t0 = float(web.cpAt(.06))
	for p in players:
		p.play()
	if web != null:
		web.cpAt(0)
	AudioServer.unlock()
	cur = {"name": nm, "len": stems[nm][0].get_length(), "lv": -1}
	loops = 0
	wall_t0 = Time.get_ticks_usec()
	wall_pause_us = 0
	play_frames = 0
	prev_pos = 0
	est = 0
	est_ok = false

func level(l: int) -> void:
	if cur == null or cur.lv == l:
		return
	cur.lv = l
	# 맨 위 층(4번째, 가락을 받는 신스 선율)은 예전에 1.0/.55였는데, 다 쌓이면 바탕과 거의 같은 크기라
	# 사용자 12/27 "뒤에 추가된 부분이 과함" → .6/.33. 곡을 새 방식(neon)으로 다시 만든 뒤로는 여섯 곡 모두 이 층이 +0.3~0.5LU만 더해 곡마다 따로 줄이지 않는다
	var top: float = .6 if l >= 4 else .33 if l >= 3 else 0.0
	var v := [1.0, 1.0 if l >= 1 else 0.0, 1.0 if l >= 2 else 0.0, top]
	for i in range(4):
		gain_t[i] = v[i]

## 악구를 치는 동안 반주가 물러나고, 쉬는 박에 대답한다
func solo(on: bool) -> void:
	if so == on or cur == null:
		return
	so = on
	duck_t[2] = .35 if on else 1.25
	duck_t[3] = .6 if on else 1.0
	duck_tau[2] = .03 if on else .12
	duck_tau[3] = .03 if on else .12

func muffle(on: bool) -> void:
	lp_sweep = -1
	lp_t = 520.0 if on else 20000.0
	lp_tau = .12

## 보스 발도 앞의 고요(손맛 hush, TODO 295): 곡이 v배 크기로 물러나며 먹먹해진다. 0 아주 멎음, 1 그 자리에서 제 크기로
## now: 서서히가 아니라 바로(곡이 막 시작될 때)
func hush(v: float, now := false) -> void:
	lp_sweep = -1
	set_mus(.78 * v, .015 if v >= 1 else .03 if v <= 0 else .1)
	lp_t = 20000.0 if v >= 1 else 500.0 + 4000.0 * v * v
	lp_tau = .02 if v >= 1 else .1
	if now:
		mus = mus_t
		lp = lp_t

func _pitch(v: float) -> void:
	for p in players:
		p.pitch_scale = v

## 쓰러졌을 때: 테이프가 풀리듯 곡이 낮고 느려지다 멎는다
func tape() -> void:
	bend = 0.0
	set_mus(0.0, .5)
	lp_sweep = -1
	lp_t = 520.0
	lp_tau = .5

func dip() -> void:
	dipv = .45

func set_mus(v: float, tau: float) -> void:
	mus_t = v
	mus_tau = tau

func pause(p: bool) -> void:
	if p and not paused:
		wall_pause_at = Time.get_ticks_usec()
		if web != null:
			web_hold = _web_song()
	elif paused and not p:
		wall_pause_us += Time.get_ticks_usec() - wall_pause_at
		if web != null:
			web_t0 = float(web.cpNow()) - web_hold
	paused = p
	for q in players:
		q.stream_paused = p
	for q in pool:
		q.stream_paused = p
	if not p:
		est_ok = false

func chord(song: float) -> String:
	var b := int(floor(song / (240.0 / BPM[cur.name]) + 1e-4))
	return CH[cur.name][posmod(b, 8)]

# ---------- 효과음 (원본 Sound의 같은 이름 함수)
func note(key: String, song: float, g: String) -> void:
	_now("note_click")
	var ch := chord(song)
	if g == "off":
		_now("note_%s_%s_off" % [key, ch])
		return
	_near("note_%s_%s_%s" % [key, ch, g], song)

## 맞은 소리(TODO 287). kind: J 약공, K 강공(더 낮고 길게), S 방패에 막힘(쇳소리). 음표와 같은 때에 울린다
## 잇달아 쳐도 똑같이 들리지 않게 조금씩 다른 세 벌을 돌려 쓴다
var hit_i := 0
func hit(kind: String, song: float, v := 1.0) -> void:
	hit_i += 1
	_near("hit_%s_%d" % [kind, [0, 1, 2, 1, 0, 2][hit_i % 6]], song, v)

func crack() -> void:
	_now("crack")

## 칼을 넣는 소리(찰칵). 보스를 발도로 벤 뒤와 같은 소리를 작게
func sheathe() -> void:
	_now("parry", .5)

func finish(song: float, _pw: float, flaw: bool) -> void:
	_at("finish_%s_%d" % [chord(song), 1 if flaw else 0], song)

func blow(song: float, i: int, n: int) -> void:
	var lst := 1 if (i == n - 1 and n > 1) else 0
	_at("blow_%s_%d_%d" % [chord(song), mini(i, 4), lst], song)

## 곡 안의 소리(손맛 tune, TODO 308): 쇳소리·예고음·얼음 종소리는 음이 있는데 늘 같은 높이라, 화음에 따라 어울리다 말다 했다.
## 그때의 화음(없으면 음계) 안으로 반음 단위로 옮긴다. 화음 이름은 A=라단조화음 … B=내림나장조화음(tools/sound_src.js)
const TUNE_PARRY := {"A": [0, 0, 0, 2], "F": [0, 0, 1, 2], "G": [-1, 0, 0, 0], "C": [0, 0, 0, 0], "E": [-1, 0, 0, 1], "D": [2, 2, 1, 2], "Em": [-1, 0, 0, 0], "B": [-2, -2, -2, -2]} # 도·레·미·솔에서
const TUNE_CUE := {"A": [2, 0], "F": [2, 0], "G": [0, -1], "C": [0, 0], "E": [1, -1], "D": [2, 2], "Em": [0, -1], "B": [-2, -2]} # 솔(박), 도(엇박)에서. 낮은 것과 높은 것의 차례는 그대로
const CUE_FIX := [392.0 / 383.5, 523.25 / 511.0] # 예고음은 392→370, 520→500으로 미끄러져 가운데가 음에서 40센트쯤 처져 있다
const TUNE_ICE := {"E": -3, "D": 2, "Em": -3, "B": -2} # 솔과 도로 된 종소리에서. 없는 것은 그대로

func _tuned(song: float) -> String: # 옮길 화음. 끈 때는 빈 글
	return chord(song) if cur != null and Juice.on("tune") else ""

## n: 잇달아 몇 번째 쳐내기인지(0부터). 이어 갈수록 한 음씩 높아진다
func parry(song: float, n := 0) -> void:
	n = clampi(n, 0, 3)
	var ch := _tuned(song)
	_near("parry" if n == 0 else "parry_%d" % n, song, 1.0, pow(2.0, TUNE_PARRY[ch][n] / 12.0) if ch != "" else 1.0)

func cue(song: float, slot: int) -> void:
	var ch := _tuned(song)
	_at("cue_%d" % (slot % 2), song, 1.0, CUE_FIX[slot % 2] * pow(2.0, TUNE_CUE[ch][slot % 2] / 12.0) if ch != "" else 1.0)

func elem(el, song: float, v: float) -> void:
	if el == null or not ("WASD".contains(el)):
		return
	var ch := _tuned(song) if el == "A" else ""
	_near("elem_" + el, song, v, pow(2.0, TUNE_ICE.get(ch, 0) / 12.0))

func weak(song: float) -> void:
	_now("weak_" + chord(song))

func ult_in() -> void:
	us = -1
	_now("ultin")
	set_mus(.34, .08)
	lp_sweep = -1
	lp_t = 900
	lp_tau = .1

## 필살기 자유 입력: 아무리 빨리 갈겨도 16분음표 격자와 화음 위에 얹힌다
func ult_key(k: String, song: float, n: int) -> void:
	var ns := now_song()
	_now("ultclick_%d" % clampi(n, 1, 40))
	var s16: float = 60.0 / BPM[cur.name] / 4.0
	var i := int(ceil(ns / s16 - .15))
	if i <= us:
		i = us + 1
	if i * s16 > ns + s16 * 1.6:
		return
	us = i
	var t := maxf(ns, i * s16)
	_fire_at("ultkey_%s_%s_%d" % [k, chord(song), 1 if n > 10 else 0], t)

func ult_hit(song: float, lst: bool, kind: String) -> void:
	if kind == "void":
		_at("ultvoid_" + chord(song), song)
		return
	_at("ulthit_%s_%d" % [chord(song), 1 if lst else 0], song)
	if "WASD".contains(kind) and kind.length() == 1:
		elem(kind, song, 1.6)

func ult_out() -> void:
	set_mus(.78, .04)
	lp_sweep = -1
	lp_t = 20000
	lp_tau = .05

func swell(song: float) -> void:
	_now("swell_" + chord(song))

## 필살기가 막 찼을 때: 짧은 두 음이 올라간다
func ready() -> void:
	_now("tick_3", 1.5)
	if cur != null:
		_at("tick_5", now_song() + 15.0 / BPM[cur.name], 1.5)

## 처음 화면을 벨 때: 묵직한 칼 소리에 쇠 울림을 조금
func draw_blade() -> void:
	_now("hit_K_0")
	_now("parry", .5)

## 결과 정산: 줄마다 한 음씩 높아지는 작은 소리, 등급이 찍히는 소리
func tick(i: int) -> void:
	_now("tick_%d" % clampi(i, 0, 5))

func stamp() -> void:
	_now("stamp")

## 보스가 들어서는 발소리: 도장 찍는 낮은 소리를 조금 크게
func land() -> void:
	_now("stamp", 1.3)

func hurt() -> void:
	_now("hurt")
	lp_sweep = 0

func kill() -> void:
	_now("kill")

func ui(i := 0) -> void:
	if not ready_ok:
		return
	_now("ui_%d" % (i % 4))

# ---------- 오프닝·엔딩 곡
var op_frames := 0 # 고정 시계(fixed)에서 오프닝 시간을 프레임으로 잰다
# 오프닝 곡이 다른 곡보다 작게 들렸다(오프닝 -20.5 LUFS, 1스테이지 기본 층 -16.6, 엔딩 -13.4). 오프닝만 4dB 올린다(→ -16.5).
# 봉우리는 원래 -0.2dBFS라 올리면 넘치는 샘플이 0.009% 생긴다 → Op 버스의 한계기(-1dBFS)가 잡는다
const OP_GAIN_DB := 4.0
var op_gain := 0.0

func one(nm: String) -> void:
	op_frames = 0
	op_on = true
	op_fade = -1
	op_player.stream = load("res://audio/music/%s.ogg" % nm)
	op_gain = OP_GAIN_DB if nm == "opening" else 0.0
	op_player.volume_db = op_gain
	if web != null:
		_unpack(op_player.stream)
		web_op = float(web.cpAt(.03))
	op_player.play()
	if web != null:
		web.cpAt(0)

func one_stop() -> void:
	op_on = false
	op_fade = 0

## 오프닝 곡에서 귀에 들리는 시간
var op_on := false

func one_time() -> float:
	if fixed:
		return op_frames / 60.0 if op_on else 999.0
	if not op_player.playing:
		return 999.0
	if web != null:
		return float(web.cpNow()) - web_op - lat()
	return op_player.get_playback_position() + AudioServer.get_time_since_last_mix() - lat()
