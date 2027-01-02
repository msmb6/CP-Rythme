## 규칙 전용. 화면·소리와 분리되어 있다. 시간 단위는 곡 시작부터의 초. (원본 CORE 그대로)
class_name Core
extends RefCounted

const KEYS := ["S", "A", "D", "J", "K", "W"] # 낮은 음 → 높은 음
# W 바람 · A 얼음 · S 불 · D 번개는 칼에 속성을 입힌다. J 약공, K 강공.
const ELEM := {"W": "바람", "A": "얼음", "S": "불", "D": "번개"}
# slots: 8분음표 칸. hits: 마무리 타격 [8분음표 뒤, 피해, 대상]
const SONGS := {
	# 1단: 모두 정박 세 음. 2단: 정박 네 음이거나 조금 다른 손. 3단: 엇박·빠른 음. 4단: 여섯 음짜리 큰 기술
	"ilseom": {"name": "일섬", "keys": "JJK", "slots": [0, 2, 4], "hits": [[0, 40, "front"]], "fx": "dash", "tier": 1, "desc": "무속성. 앞의 적을 지나치며 벤다"},
	"crescent": {"name": "초승달", "keys": "WJK", "slots": [0, 2, 4], "hits": [[0, 17, "all"], [2, 10, "all"]], "fx": "moon", "tier": 1, "desc": "전체를 띄워 올린다"},
	"frost": {"name": "서리꽃", "keys": "AKK", "slots": [0, 2, 4], "hits": [[0, 32, "front"]], "fx": "ice", "tier": 1, "chill": 1, "desc": "앞의 적을 얼려 예고된 공격을 끊는다"},
	"ember": {"name": "불씨", "keys": "SKJ", "slots": [0, 2, 4], "hits": [[0, 15, "all"]], "fx": "fire", "tier": 1, "burn": 5, "desc": "전체에 불을 붙인다. 5박 동안 박자마다 피해"},
	"spark": {"name": "뇌격", "keys": "DJJ", "slots": [0, 2, 4], "hits": [[0, 28, "front"], [1, 9, "all"]], "fx": "bolt", "tier": 1, "desc": "벼락이 앞의 적에 떨어져 옆으로 번진다"},
	# 2단
	"triple": {"name": "삼연섬", "keys": "JJJK", "slots": [0, 2, 4, 6], "hits": [[0, 38, "front"], [1, 48, "front"]], "fx": "dash", "tier": 2, "desc": "무속성. 두 번 지나치며 벤다"},
	"whirl": {"name": "돌개바람", "keys": "WJJK", "slots": [0, 2, 4, 6], "hits": [[0, 20, "all"], [1, 20, "all"], [2, 20, "all"]], "fx": "wind", "tier": 2, "desc": "회오리로 전체를 세 번 벤다"},
	"gale": {"name": "질풍", "keys": "WWK", "slots": [0, 2, 4], "hits": [[0, 18, "all"], [1, 14, "all"], [2, 14, "all"]], "fx": "wind", "tier": 2, "desc": "좌우로 세 번 꿰뚫는 전체 베기"},
	"icicle": {"name": "고드름", "keys": "AKJK", "slots": [0, 2, 4, 6], "hits": [[0, 44, "front"], [2, 44, "front"]], "fx": "ice", "tier": 2, "chill": 1, "desc": "얼음 기둥 두 개. 예고된 공격을 끊는다"},
	"breath": {"name": "맑은 샘", "keys": "AAK", "slots": [0, 2, 4], "hits": [[0, 22, "front"]], "fx": "heal", "tier": 2, "heal": 7, "desc": "체력 7 회복"},
	"wall": {"name": "얼음벽", "keys": "AKA", "slots": [0, 2, 4], "hits": [[0, 22, "front"]], "fx": "ward", "tier": 2, "shield": 1, "desc": "다음 공격 한 번을 막아낸다"},
	"firework": {"name": "불꽃놀이", "keys": "SKSK", "slots": [0, 2, 4, 6], "hits": [[0, 20, "all"], [2, 30, "all"]], "fx": "fire", "tier": 2, "burn": 4, "desc": "터지는 불꽃. 4박 동안 불탄다"},
	"inferno": {"name": "업화", "keys": "SKK", "slots": [0, 2, 4], "hits": [[0, 38, "front"], [2, 38, "front"]], "fx": "fire", "tier": 2, "burn": 3, "desc": "강공 두 번으로 한 적을 불사른다"},
	"chain": {"name": "연쇄뇌격", "keys": "DJKK", "slots": [0, 2, 4, 6], "hits": [[0, 36, "front"], [1, 18, "all"], [2, 18, "all"]], "fx": "bolt", "tier": 2, "desc": "벼락이 적 사이를 튄다"},
	"draw": {"name": "발도", "keys": "KK", "slots": [0, 4], "hits": [[0, 125, "front"]], "fx": "dash", "tier": 2, "desc": "무속성. 한 박을 참았다가 단칼에"},
	# 3단
	"twin": {"name": "쌍월", "keys": "WJWK", "slots": [0, 3, 4, 6], "hits": [[0, 40, "all"], [1, 40, "all"]], "fx": "moon", "tier": 3, "desc": "엇박의 두 달. 강한 전체 베기"},
	"glacier": {"name": "빙주", "keys": "AKJA", "slots": [0, 3, 4, 6], "hits": [[0, 70, "front"], [2, 70, "front"]], "fx": "ice", "tier": 3, "chill": 1, "desc": "엇박 얼음 기둥. 예고된 공격을 끊는다"},
	"phoenix": {"name": "불새", "keys": "SKSJK", "slots": [0, 1, 2, 4, 5], "hits": [[0, 34, "all"], [1, 34, "all"]], "fx": "fire", "tier": 3, "heal": 4, "burn": 4, "desc": "몰아치는 불길. 체력 4 회복"},
	"thunder": {"name": "낙뢰", "keys": "DKK", "slots": [0, 3, 4], "hits": [[0, 44, "front"], [2, 22, "all"]], "fx": "bolt", "tier": 3, "stun": 1, "desc": "엇박 벼락. 예고된 공격을 모두 끊는다"},
	"storm": {"name": "뇌우", "keys": "DJDJK", "slots": [0, 1, 2, 4, 5], "hits": [[0, 26, "all"], [1, 26, "all"], [2, 30, "all"]], "fx": "bolt", "tier": 3, "desc": "번개와 약공을 번갈아 몰아친다"},
	"petals": {"name": "난무", "keys": "JKJJK", "slots": [0, 1, 2, 4, 5], "hits": [[0, 36, "front"], [1, 36, "front"], [2, 36, "front"], [3, 60, "front"]], "fx": "petal", "tier": 3, "desc": "무속성. 사라진 채 쏟아내는 연속 베기"},
	# 4단
	"typhoon": {"name": "천풍", "keys": "WJJWJK", "slots": [0, 1, 2, 4, 5, 6], "hits": [[0, 40, "all"], [1, 34, "all"], [2, 34, "all"], [3, 50, "all"]], "fx": "wind", "tier": 4, "desc": "하늘을 가르는 네 겹 바람"},
	"snow": {"name": "설경", "keys": "AKJJAK", "slots": [0, 1, 2, 4, 5, 6], "hits": [[0, 70, "all"], [2, 90, "all"]], "fx": "ice", "tier": 4, "stun": 1, "desc": "온 세상을 얼려 모든 공격을 끊는다"},
	"dragon": {"name": "화룡", "keys": "SKSJJK", "slots": [0, 1, 2, 4, 5, 6], "hits": [[0, 44, "all"], [1, 44, "all"], [2, 60, "all"]], "fx": "fire", "tier": 4, "burn": 6, "desc": "불의 용이 쓸고 간다. 6박 동안 불탄다"},
	"raiju": {"name": "뇌룡", "keys": "DJDKJK", "slots": [0, 1, 2, 4, 5, 6], "hits": [[0, 100, "front"], [1, 40, "all"], [2, 40, "all"], [3, 50, "all"]], "fx": "bolt", "tier": 4, "desc": "벼락의 용을 부른다"},
	"requiem": {"name": "진혼곡", "keys": "ASDWJK", "slots": [0, 1, 2, 4, 5, 6], "hits": [[0, 44, "all"], [1, 24, "all"], [2, 24, "all"], [3, 24, "all"], [4, 64, "all"]], "fx": "moon", "tier": 4, "rare": 1, "desc": "모든 속성을 담은 궁극. 언제나 약점"},
}
const SONG_ORDER := ["ilseom", "crescent", "frost", "ember", "spark", "triple", "whirl", "gale", "icicle", "breath", "wall", "firework", "inferno", "chain", "draw", "twin", "glacier", "phoenix", "thunder", "storm", "petals", "typhoon", "snow", "dragon", "raiju", "requiem"]
const START := ["ilseom", "crescent", "frost", "ember", "spark"]
const BOONS := {
	"leech": {"name": "피리 부는 칼", "desc": "PERFECT 세 번마다 체력 1 회복"},
	"metro": {"name": "메트로놈", "desc": "PERFECT 판정 +20ms, PERFECT 베기 피해 +50%"},
	"riposte": {"name": "되받아치기", "desc": "쳐내기 반격 피해 3배"},
	"encore": {"name": "앙코르", "desc": "마무리가 한 마디 뒤 40% 위력으로 다시 울린다"},
	"cresc": {"name": "크레셴도", "desc": "악구를 끊김 없이 이을수록 +12% (최대 +96%)"},
	"offbeat": {"name": "엇박의 달인", "desc": "엇박 음의 베기 피해 3배"},
	"downbeat": {"name": "첫 박의 무게", "desc": "마디 첫 박에 시작한 악구의 마무리 +50%"},
	"variety": {"name": "변주", "desc": "직전과 다른 악구를 쓰면 마무리 +35%"},
	"refrain": {"name": "후렴", "desc": "같은 악구를 되풀이할 때마다 +35% (최대 +140%)"},
	"reson": {"name": "속성 공명", "desc": "약점 피해가 1.6배에서 2.2배로"},
	"light": {"name": "약공 수련", "desc": "J 피해 2배. J가 이어질수록 몰입이 더 찬다"},
	"heavy": {"name": "강공 수련", "desc": "K 피해 2배, K로 끝낸 마무리 +25%"},
	"finale": {"name": "클라이맥스", "desc": "필살기 위력 +50%"},
	"vigor": {"name": "질긴 삿갓", "desc": "최대 체력 +25"},
}
const BOON_ORDER := ["leech", "metro", "riposte", "encore", "cresc", "offbeat", "downbeat", "variety", "refrain", "reson", "light", "heavy", "finale", "vigor"]
const TRAIN := [
	{"id": "hp", "name": "체력", "desc": "최대 체력 +10"},
	{"id": "atk", "name": "위력", "desc": "모든 공격 피해 +5%"},
	{"id": "ult", "name": "필살", "desc": "필살 게이지 +10%"},
	{"id": "win", "name": "판정", "desc": "PERFECT 여유 +4ms"},
	{"id": "heal", "name": "회복", "desc": "스테이지 회복 +4%"},
]
const TRAIN_COST := [20, 40, 70, 110, 160]
const FOE := {
	"goblin": {"hp": 105, "weak": "A", "dmg": 12},
	"eye": {"hp": 80, "weak": "W", "dmg": 11, "air": 1},
	"skull": {"hp": 150, "weak": "D", "dmg": 15, "guard": 1},
	"shroom": {"hp": 250, "weak": "S", "dmg": 18},
	"spear": {"hp": 120, "weak": "S", "dmg": 15, "pat": [[3, 6], [0, 3, 6]]}, # 엇박 찌르기
	"ronin": {"hp": 300, "weak": "W", "dmg": 16, "pat": [[0, 2, 4], [2, 3, 4]]}, # 세 번 연달아 벤다
	"king": {"hp": 5800, "dmg": 12, "weak": "D", "boss": 1, "cyc": "DA", "name": "망국의 여왕"},
	"sorcerer": {"hp": 20000, "dmg": 12, "weak": "W", "boss": 1, "cyc": "WSAD", "name": "달을 삼킨 자"},
}
# pat: 한 마디(8칸) 안에서 적이 치는 자리
# music: 원본은 안개 고개가 road, 구름 위 신사가 fire를 같이 썼다. 12/26 사용자 요청으로 새 곡 mist·shrine(템포가 같아 박자·규칙은 그대로)
const STAGES := [
	{"name": "달빛 대숲", "bg": 0, "music": "road", "waves": [["goblin"], ["goblin", "goblin"], ["eye", "goblin"], ["goblin", "goblin", "eye"], ["skull", "goblin"]], "pats": [[0], [0, 4], [4]], "every": 2, "pow": 1.15},
	{"name": "안개 고개", "bg": 3, "music": "mist", "waves": [["skull", "goblin"], ["eye", "eye", "goblin"], ["skull", "skull"], ["shroom", "eye"], ["goblin", "skull", "eye"]], "pats": [[4], [0, 4], [0, 2]], "every": 2, "pow": 1.7},
	{"name": "망국의 여왕", "bg": 4, "music": "king", "waves": [["king"]], "pats": [[0, 4], [0, 2, 4], [4, 6], [0, 2, 4, 6], [0, 4, 6]], "every": 2},
	{"name": "불타는 성하", "bg": 1, "music": "fire", "waves": [["goblin", "skull"], ["spear", "goblin"], ["eye", "spear", "eye"], ["skull", "shroom"], ["spear", "spear", "goblin"]], "pats": [[0, 4], [2, 4], [4, 6], [0, 3, 4]], "every": 2, "pow": 3.2},
	{"name": "구름 위 신사", "bg": 2, "music": "shrine", "waves": [["skull", "spear"], ["ronin"], ["eye", "eye", "eye", "eye"], ["shroom", "spear", "skull"], ["ronin", "eye", "goblin"]], "pats": [[0, 2, 4], [0, 3, 4], [4, 5, 6], [2, 6]], "every": 2, "pow": 3.9},
	{"name": "달을 삼킨 자", "bg": 5, "music": "moon", "waves": [["sorcerer"]], "pats": [[0, 2, 4], [0, 3, 4], [0, 2, 4, 6], [0, 3, 6], [0, 2, 3, 4], [4, 5, 6], [0, 1, 2, 4]], "every": 2},
]
# 필살기: 자유 입력의 특징을 읽어 연출을 고른다. hits: [박, 비율]
const ULT := {
	"void": {"name": "무념", "how": "아무것도 누르지 않기", "el": null, "hits": [[2, .5]], "dur": 3.5},
	"issen": {"name": "달 가르기", "how": "단 한 번 누르기", "el": null, "hits": [[1.5, 1.15]], "dur": 3.2},
	"cross": {"name": "십자월", "how": "두 번에서 네 번 누르기", "el": null, "hits": [[.5, .3], [1, .3], [2, .45]], "dur": 3.2},
	"season": {"name": "사계", "how": "여섯 키를 모두 섞기", "el": "*", "hits": [[0, .16], [.5, .16], [1, .16], [1.5, .16], [2.5, .2]], "dur": 3.5},
	"W": {"name": "태풍의 눈", "how": "바람 위주로", "el": "W", "hits": [[0, .12], [.5, .12], [1, .12], [1.5, .12], [2, .12], [2.5, .4]], "dur": 3.4},
	"A": {"name": "만년설", "how": "얼음 위주로", "el": "A", "hits": [[.5, .3], [2, .7]], "dur": 3.4},
	"S": {"name": "홍염", "how": "불 위주로", "el": "S", "hits": [[0, .2], [.5, .2], [1, .2], [2, .4]], "dur": 3.4},
	"D": {"name": "뇌신", "how": "번개 위주로", "el": "D", "hits": [[0, .15], [.5, .15], [.75, .15], [1.5, .15], [2, .4]], "dur": 3.4},
	"crush": {"name": "산 무너뜨리기", "how": "강공(K) 위주로", "el": null, "hits": [[2, 1.1]], "dur": 3.6},
	"band": {"name": "달맞이 합주", "how": "박자에 딱딱 맞춰", "el": null, "hits": [[0, .13], [.5, .13], [1, .13], [1.5, .13], [2, .13], [2.5, .5]], "dur": 3.6},
	"flurry": {"name": "천화난무", "how": "마구 갈기기", "el": null, "hits": [[0, .075], [.25, .075], [.5, .075], [.75, .075], [1, .075], [1.25, .075], [1.5, .075], [1.75, .075], [2.5, .5]], "dur": 3.5},
}
const WIN := {"perfect": .045, "great": .085, "good": .13}
const GM := {"perfect": 1.5, "great": 1.2, "good": 1.0, "off": .4}
const GG := {"perfect": 2.0, "great": 1.5, "good": .6, "off": -5.0}
const EPS := 1e-6

static func jround(x: float) -> float:
	return floor(x + 0.5)

## JS Array.prototype.sort 와 같은 안정 정렬. less(a,b)가 참이면 a가 앞
static func ssort(a: Array, less: Callable) -> Array:
	var r := a.duplicate()
	for i in range(1, r.size()):
		var x = r[i]
		var j := i - 1
		while j >= 0 and less.call(x, r[j]):
			r[j + 1] = r[j]
			j -= 1
		r[j + 1] = x
	return r

static func read_ult(keys: Array, e8: float, origin: float) -> String:
	var n := keys.size()
	if n == 0:
		return "void"
	if n == 1:
		return "issen"
	if n <= 4:
		return "cross"
	var c := {}
	for q in keys:
		c[q.k] = c.get(q.k, 0) + 1
	if c.size() >= 6:
		return "season"
	for e in "WASD":
		if c.get(e, 0) >= n * .5:
			return e
	if c.get("K", 0) >= n * .6:
		return "crush"
	var on := 0
	for q in keys:
		var x: float = (q.t - origin) / e8
		if absf(x - jround(x)) * e8 < .055:
			on += 1
	if n <= 14 and on >= n * .75:
		return "band"
	return "flurry"


class Game:
	var bpm_of: Callable
	var rng: Callable
	var easy := false
	var depth := 0
	var train := {}
	var out: Array = []
	var maxhp := 100.0
	var hp := 100.0
	var groove := 0.0
	var shield := 0
	var songs: Array = []
	var up := {}
	var boons := {}
	var stage := -1
	var chain := 0
	var last = null
	var same := 0
	var st := {}
	var ult := 45.0
	var u = null
	var score := 0
	var combo := 0
	var offs := 0
	var bias := 0.0
	var state := "idle"
	var dare := false
	var healed := 0.0
	# 스테이지 상태
	var def: Dictionary
	var beat := .5
	var e8 := .25
	var bar := 2.0
	var origin := 0.0
	var wave := -1
	var foes: Array = []
	var strikes: Array = []
	var queue: Array = []
	var phrase = null
	var stun_until := -9.0
	var g_stun := -9.0
	var last_press := 0.0
	var sug = null
	var next_bar := 0
	var posture := 0.0
	var break_until := -9.0
	var boss_bar := 0
	var t_start := 0.0
	var burn_beat := 0
	var next_wave_at = null

	func _init(o := {}) -> void:
		bpm_of = o.get("bpmOf", func(_m): return 120.0)
		rng = o.get("rng", func(): return randf())
		easy = bool(o.get("easy", false))
		depth = int(o.get("depth", 0))
		train = o.get("train", {})
		maxhp = 100.0 + int(train.get("hp", 0)) * 10.0
		hp = maxhp
		songs = START.duplicate()
		st = {"perfect": 0, "great": 0, "good": 0, "off": 0, "parry": 0, "hurt": 0, "songs": 0, "flawless": 0, "best": 0, "kills": 0, "use": {}}

	func emit(type: String, d := {}) -> void:
		d.type = type
		out.append(d)

	func drain() -> Array:
		var o := out
		out = []
		return o

	func pick(a: Array):
		return a[int(floor(rng.call() * a.size()))]

	# t0: 이 스테이지가 시작되는 마디 첫 박의 시각. 격자는 origin 기준
	func start_stage(i: int, t: float, org := 0.0) -> void:
		stage = i
		def = STAGES[i]
		beat = 60.0 / bpm_of.call(def.music)
		e8 = beat / 2
		bar = beat * 4
		origin = org
		wave = -1
		foes = []
		strikes = []
		queue = []
		phrase = null
		state = "play"
		stun_until = -9
		g_stun = -9
		last_press = t
		u = null
		sug = null
		next_bar = bar_at(t) + 1
		posture = 0
		break_until = -9
		boss_bar = 0
		t_start = t
		burn_beat = beat_at(t)
		next_wave_at = grid_up(t + beat, 4)
		emit("stage", {"i": i, "t": t})

	func beat_at(t: float) -> int:
		return int(floor((t - origin) / beat + EPS))

	func bar_at(t: float) -> int:
		return int(floor((t - origin) / bar + EPS))

	func grid_up(t: float, n8: float) -> float:
		var g := e8 * n8
		return origin + ceil((t - origin) / g - EPS) * g

	func slot_of(t: float) -> int:
		return posmod(int(Core.jround((t - origin) / e8)), 8)

	func level() -> int:
		return 4 if groove >= 90 else 3 if groove >= 65 else 2 if groove >= 40 else 1 if groove >= 18 else 0

	func wg() -> float:
		return .17 if easy else WIN.good

	func mult() -> float:
		return (1 + level() * .12) * (1 + int(train.get("atk", 0)) * .05)

	func alive() -> Array:
		return foes.filter(func(f): return f.hp > 0)

	func here(t: float) -> Array:
		return foes.filter(func(f): return f.hp > 0 and t >= f.arrive - .05)

	func charge(x: float) -> void:
		if u == null:
			ult = minf(100, ult + x * (1 + int(train.get("ult", 0)) * .1))

	func gain(g: float) -> void:
		groove = maxf(0, minf(100, groove + g))

	func spawn(t: float) -> void:
		wave += 1
		boss_bar = 0
		var w: Array = def.waves[wave]
		var arr := grid_up(t + beat * 1.5, 4)
		for j in range(w.size()):
			var k: String = w[j]
			var d: Dictionary = FOE[k]
			var sc: float = (.75 if easy else 1.0) * def.get("pow", 1.0) * (1 + depth * .15) * (1.3 if dare else 1.0)
			var weak = d.weak
			if stage >= 3 and not d.has("boss") and rng.call() < .45:
				weak = pick(["W", "A", "S", "D"])
			foes.append({"k": k, "id": wave * 10 + j, "hp": d.hp * sc, "max": d.hp * sc, "d": d, "born": t,
				"arrive": arr + (0.0 if d.has("boss") else j * e8), "i": j, "weak": weak, "guard": d.has("guard"), "burn": 0, "hitT": -9.0})
		var b0: Dictionary = FOE[w[0]]
		emit("wave", {"t": t, "n": wave, "boss": w[0] if b0.has("boss") else null})

	func _is_boss(f) -> bool:
		return f.d.has("boss")

	func direct(b: int) -> void: # b번째 마디의 공격을 한 마디 앞서 예고
		var B0 = null
		for f in foes:
			if f.hp > 0 and f.d.has("boss"):
				B0 = f
				break
		if B0 != null and b % 4 == 0: # 보스 약점은 네 마디마다 바뀐다
			var c: String = B0.d.cyc
			var n := c[(c.find(B0.weak) + 1) % c.length()]
			B0.weak = n
			emit("shift", {"foe": B0, "w": n})
		var btt := origin + b * bar
		var fs: Array = foes.filter(func(f): return f.hp > 0 and f.arrive <= btt - beat * .9)
		if fs.is_empty():
			return
		boss_bar += 1
		var rage: bool = fs[0].d.has("boss") and fs[0].hp < fs[0].max * .4
		if rage and not fs[0].get("rage", false):
			fs[0].rage = true
			emit("rage", {"foe": fs[0]})
		if u != null:
			return
		var dense: bool = rage or dare or (stage >= 3 and not easy)
		if dense and boss_bar % 3 == 0:
			return
		var every: int = def.every
		if not dense and boss_bar % every != (0 if fs[0].d.has("boss") else 1) % every and every > 1:
			return
		if btt < break_until - .01:
			return
		var pats: Array = def.pats
		var boss: bool = fs[0].d.has("boss")
		if boss:
			var p: float = 1 - fs[0].hp / fs[0].max
			var n := maxi(2, int(ceil(pats.size() * (.4 + p * .75))))
			pats = pats.slice(0, n)
		if stage == 0 and wave == 0:
			return # 첫 적은 때리지 않는다
		var own = null
		for f in fs:
			if f.d.has("pat"):
				own = f
				break
		var from_own: bool = own != null and rng.call() < .65
		var pat: Array = pick(own.d.pat) if from_own else pick(pats)
		var by: Array = [own] if from_own else fs
		for i in range(pat.size()):
			var s: int = pat[i]
			var fo = by[i % by.size()]
			strikes.append({"T": btt + s * e8, "foe": fo, "slot": s, "cued": false, "done": null,
				"dmg": fo.d.dmg * (.5 if easy else 1.0) * (1 + depth * .1)})

	func suggest(t: float) -> void: # 다음에 칠 악구를 제안. 화면의 유령 음표가 된다
		var t0 := grid_up(t + beat * .9, 4)
		var b := bar_at(t0 + EPS)
		var down := origin + b * bar
		if t0 > down + EPS and st.songs < 6:
			t0 = grid_up(t + beat * .9, 8)
		var stk: Array = strikes.filter(func(s): return s.done == null and s.T >= t0 - .01 and s.T < t0 + bar)
		var hr := alive()
		var best = null
		var bs := -1e9
		for id in songs:
			var S: Dictionary = SONGS[id]
			var v: float = rng.call() * 3
			var ts: Array = S.slots.map(func(x): return t0 + x * e8)
			for k in stk:
				if k.T < ts[ts.size() - 1] + e8 * .9 and k.T > ts[0] - e8 * .9:
					v -= 1.5 if (stage >= 3 and not easy) else 14.0 # 후반에는 막으면서 친다
			if id == last:
				v -= -5.0 if boons.has("refrain") else 4.0
			if S.has("heal"):
				v += 7.0 if hp < maxhp * .5 else -5.0
			if S.has("shield"):
				v += -6.0 if shield else 0.0
			if hr.size() > 1 and S.hits[0][2] == "all":
				v += 3
			if hr.size() < 2 and S.hits[0][2] == "front":
				v += 3
			var k0: String = S.keys[0]
			var el = null
			if ELEM.has(k0):
				el = k0
			if el != null or S.has("rare"):
				if hr.size() and (S.has("rare") or hr[0].weak == el):
					v += 8
				if S.hits[0][2] == "all":
					v += 2 * hr.filter(func(f): return f.weak == el).size()
			v += (S.tier - 1) * (.5 if easy else 1.6)
			if st.songs < 2:
				v += 50.0 if id == "ilseom" else 0.0
			if v > bs:
				bs = v
				best = id
		if bs < -6: # 공격과 겹치지 않는 자리가 날 때까지 미룬다
			var k = stk[stk.size() - 1] if stk.size() else null
			sug = {"id": best, "t0": grid_up(k.T + e8 * 1.5, 2) if k != null else t0}
			return
		sug = {"id": best, "t0": t0}

	func tick(t: float) -> void:
		if state != "play":
			return
		if u != null:
			tick_ult(t)
		if alive().is_empty() and not queue.any(func(q): return not q.get("enc", false)):
			if u != null:
				return
			if wave >= def.waves.size() - 1:
				state = "clear"
				healed = Core.jround(minf(maxhp - hp, maxhp * (.3 + int(train.get("heal", 0)) * .04)))
				hp += healed
				strikes = []
				phrase = null
				emit("clear", {"t": t})
				return
			if next_wave_at == null:
				next_wave_at = t + e8
			if t >= next_wave_at:
				next_wave_at = null
				spawn(t)
		while t >= origin + (next_bar - 1) * bar - .02:
			direct(next_bar)
			next_bar += 1
		for s in strikes:
			if s.done != null:
				continue
			if s.foe.hp <= 0:
				s.done = "cancel"
				emit("cancel", {"s": s, "t": t})
				continue
			if not s.cued and t >= s.T - bar - .06:
				s.cued = true
				emit("cue", {"at": s.T - bar, "s": s})
			if t > s.T + wg() + .005:
				if shield > 0:
					shield -= 1
					s.done = "ward"
					emit("ward", {"t": t, "s": s})
					damage(s.foe, 18, t, "parry")
				else:
					s.done = "hit"
					hp -= s.dmg
					gain(-14)
					combo = 0
					st.hurt += 1
					emit("hurt", {"t": t, "s": s})
					if hp <= 0:
						hp = 0
						state = "dead"
						emit("dead", {"t": t})
						return
		strikes = strikes.filter(func(s): return s.done == null or t < s.T + 1)
		for q in queue:
			if not q.get("done", false) and t >= q.at - EPS:
				q.done = true
				strike_all(q, t)
		queue = queue.filter(func(q): return not q.get("done", false))
		var b := beat_at(t)
		if b > burn_beat:
			burn_beat = b
			for f in alive():
				if f.burn > 0:
					f.burn -= 1
					damage(f, 5 * mult(), t, "burn")
			if t - last_press > bar * 1.5:
				gain(-2)
			if groove > 92 and b % 4 == 0:
				gain(-2)
		if phrase != null and u == null:
			var nx := -INF
			for id in phrase.c:
				nx = maxf(nx, phrase.t0 + SONGS[id].slots[phrase.n] * e8)
			if t > nx + wg() + .07:
				brk(t, "late")
		if phrase == null and u == null and (sug == null or t > sug.t0 + wg() + .03):
			suggest(t)
		foes = foes.filter(func(f): return f.hp > 0 or t < f.get("deadT", 0.0) + 1.5)

	func brk(t: float, why: String) -> void:
		phrase = null
		chain = 0
		sug = null
		emit("break", {"t": t, "why": why})

	func grade(dt: float, cap: float) -> String:
		var a := absf(dt)
		var p: float = WIN.perfect + (.02 if boons.has("metro") else 0.0) + (.015 if easy else 0.0) + int(train.get("win", 0)) * .004
		if a <= minf(p, cap):
			return "perfect"
		if a <= minf(WIN.great + (.02 if easy else 0.0), cap):
			return "great"
		if a <= minf(wg(), cap):
			return "good"
		return "off"

	# 필살기: 다음 마디 절반 이상까지 자유 입력, 그 뒤 마무리 연출
	func go_ult(t: float) -> bool:
		if state != "play" or ult < 100 or u != null or alive().is_empty():
			return false
		ult = 0
		phrase = null
		sug = null
		for s in strikes:
			if s.done == null:
				s.done = "void"
		queue = []
		u = {"t0": t, "end": grid_up(t + beat * 3.5, 4), "keys": [], "kind": null}
		emit("ult", {"t": t, "end": u.end})
		return true

	func tick_ult(t: float) -> void:
		var uu: Dictionary = u
		if uu.kind == null and t >= uu.end:
			uu.kind = Core.read_ult(uu.keys, e8, origin)
			var U: Dictionary = ULT[uu.kind]
			uu.fin = uu.end
			uu.stop = uu.end + U.dur * beat
			uu.done = 0
			st.ults = st.get("ults", 0) + 1
			if uu.kind == "void":
				var h := minf(maxhp - hp, maxhp * .35)
				hp += h
				emit("heal", {"t": t, "h": h})
			emit("ultfin", {"t": t, "e": uu.end, "kind": uu.kind, "n": uu.keys.size()})
		if uu.kind != null:
			var U: Dictionary = ULT[uu.kind]
			var pw := (430.0 + stage * 70) * (1 + level() * .06) * (1.5 if boons.has("finale") else 1.0)
			while uu.done < U.hits.size() and t >= uu.fin + U.hits[uu.done][0] * beat:
				var h: Array = U.hits[uu.done]
				uu.done += 1
				var lst: bool = uu.done == U.hits.size()
				var fs := alive()
				emit("ulthit", {"t": t, "e": uu.fin + h[0] * beat, "kind": uu.kind, "i": uu.done - 1, "n": U.hits.size(), "last": lst, "fs": fs})
				for f in fs:
					f.guard = false
					damage(f, pw * h[1], t, "ult", lst, U.el)
			if t >= uu.stop:
				u = null
				last_press = t
				boss_bar = 0
				emit("ultend", {"t": t})

	func guard_key(raw: float) -> void: # 쳐내기. 공격이 없을 때 누르면 잠깐 빈틈
		if state != "play" or u != null:
			return
		var t := raw - bias
		if t < g_stun:
			g_stun = maxf(g_stun, t + .12)
			return
		var cand: Array = strikes.filter(func(s): return s.done == null and absf(s.T - t) <= wg())
		cand = Core.ssort(cand, func(a, b): return absf(a.T - t) < absf(b.T - t))
		if cand.is_empty():
			g_stun = t + .22
			gain(-1)
			emit("whiff", {"t": t})
			return
		var S: Dictionary = cand[0]
		var dt: float = t - S.T
		var p := absf(dt) <= WIN.perfect + (.02 if easy else 0.01)
		S.done = "parry"
		st.parry += 1
		if p:
			st.pparry = st.get("pparry", 0) + 1
		gain(4 if p else 2)
		charge(7 if p else 4)
		combo += 1
		st.best = maxi(st.best, combo)
		score += 250 if p else 150
		last_press = t
		emit("parry", {"t": t, "e": S.T, "s": S, "p": p, "dt": dt})
		damage(S.foe, (30.0 if p else 18.0) * mult() * (3.0 if boons.has("riposte") else 1.0), t, "parry")
		if S.foe.d.has("boss") and t > break_until:
			posture += (12 if S.foe.k == "king" else 9) + (5 if p else 0)
			if posture >= 100:
				posture = 0
				break_until = grid_up(t + .1, 8) + bar * 2
				for s in strikes:
					if s.done == null:
						s.done = "cancel"
				emit("posture", {"t": t})

	func press(key: String, raw: float) -> void:
		if state != "play":
			return
		if u != null:
			if u.kind == null:
				u.keys.append({"k": key, "t": raw - bias})
				emit("ultkey", {"key": key, "t": raw - bias, "n": u.keys.size()})
			return
		var t := raw - bias
		if t < stun_until:
			stun_until = maxf(stun_until, t + .13)
			emit("dull", {"t": t}) # 연타하면 계속 비틀거린다
			return
		var P = phrase
		var e := 0.0
		var keep: Array = []
		if P != null:
			var m: Array = []
			for id in P.c:
				if SONGS[id].keys[P.n] == key:
					m.append({"id": id, "e": P.t0 + SONGS[id].slots[P.n] * e8})
			if m.size():
				m = Core.ssort(m, func(a, b): return absf(a.e - t) < absf(b.e - t))
				e = m[0].e
				for x in m:
					if absf(x.e - e) < EPS:
						keep.append(x.id)
			else:
				brk(t, "wrong")
				P = null
		if P == null:
			e = origin + Core.jround((t - origin) / beat) * beat
			keep = songs.filter(func(id): return SONGS[id].keys[0] == key)
			P = {"t0": e, "c": keep, "n": 0, "g": [], "el": null}
			phrase = P
		var dt := t - e
		var g := grade(dt, e8 * .54)
		last_press = t
		st[g] += 1
		gain(GG[g])
		if g != "off":
			offs = 0
			combo += 1
			st.best = maxi(st.best, combo)
			bias += (clampf(raw - e, -.08, .08) - bias) * .03
		else:
			combo = 0
			offs += 1
			stun_until = t + (minf(.07 + .02 * offs, .14) if P.n > 0 else minf(.16 + .04 * offs, .3))
		P.c = keep
		P.n += 1
		P.g.append(g)
		charge({"perfect": 1.3, "great": .9, "good": .5, "off": 0.0}[g])
		if g == "perfect" and boons.has("leech") and st.perfect % 3 == 0:
			hp = minf(maxhp, hp + 1)
		var off := slot_of(e) % 2 == 1
		var el = key if ELEM.has(key) else P.el
		P.el = el
		var hr := here(t)
		var front = hr[0] if hr.size() else null
		var fin = null
		for id in P.c:
			if SONGS[id].keys.length() == P.n:
				fin = id
				break
		emit("note", {"t": t, "e": e, "dt": dt, "g": g, "key": key, "el": el, "n": P.n, "c": P.c.duplicate(), "fin": fin, "hit": front, "song": P.c[0] if P.c.size() else null})
		if boons.has("light") and key == "J" and g != "off":
			gain(1)
		if front != null:
			if key == "K" and g != "off" and front.guard:
				front.guard = false
				emit("guard", {"t": t, "f": front})
			var dm: float = (9.0 if key == "K" else 5.0 if key == "J" else 4.0) * GM[g] * (1.5 if g == "perfect" and boons.has("metro") else 1.0) * mult() \
				* (3.0 if off and boons.has("offbeat") else 1.0) * (2.0 if (key == "J" and boons.has("light")) or (key == "K" and boons.has("heavy")) else 1.0)
			damage(front, dm, t, "slash", false, el)
		if P.c.is_empty():
			phrase = null
			sug = null
		elif fin != null:
			finish(fin, P, t, e)
		else:
			sug = null

	func finish(id: String, P: Dictionary, t: float, e: float) -> void:
		var S: Dictionary = SONGS[id]
		var npf := 0
		var all_ok := true
		for g in P.g:
			if g == "perfect":
				npf += 1
			if g != "perfect" and g != "great":
				all_ok = false
		var flawless: bool = all_ok and npf * 2 >= P.g.size()
		var sm := 0.0
		for g in P.g:
			sm += GM[g]
		var pw: float = sm / P.g.size() * mult() * (1 + up.get(id, 0) * .6)
		if flawless:
			pw *= 1.3
			st.flawless += 1
		if boons.has("cresc"):
			pw *= 1 + mini(8, chain) * .12
		if boons.has("downbeat") and slot_of(P.t0) == 0:
			pw *= 1.5
		if last == id:
			same += 1
		else:
			same = 0
			if boons.has("variety") and last != null:
				pw *= 1.35
		if boons.has("refrain"):
			pw *= 1 + mini(4, same) * .35
		if boons.has("heavy") and S.keys.ends_with("K"):
			pw *= 1.25
		last = id
		chain += 1
		st.songs += 1
		st.use[id] = st.use.get(id, 0) + 1
		score += int(Core.jround(200 * pw))
		gain(2.5 if flawless else 1.0)
		var el = "*" if S.has("rare") else P.el
		for i in range(S.hits.size()):
			var h: Array = S.hits[i]
			queue.append({"at": e + h[0] * e8, "d": h[1] * pw, "tg": h[2], "id": id, "i": i, "el": el, "n": S.hits.size()})
		if boons.has("encore"):
			for i in range(S.hits.size()):
				var h: Array = S.hits[i]
				queue.append({"at": e + bar + h[0] * e8, "d": h[1] * pw * .4, "tg": h[2], "id": id, "i": i, "el": el, "n": S.hits.size(), "enc": true})
		if S.has("heal"):
			var h: float = S.heal * (1 + up.get(id, 0) * .6)
			hp = minf(maxhp, hp + h)
			emit("heal", {"t": t, "h": h})
		if S.has("shield"):
			shield = mini(2, shield + 1)
		if S.has("burn"):
			for f in alive():
				f.burn = maxi(f.burn, S.burn + up.get(id, 0) * 4)
		if S.has("stun"):
			for s in strikes:
				if s.done == null and s.T > t + .02:
					s.done = "cancel"
					emit("cancel", {"s": s, "t": t})
		if S.has("chill"):
			var hr := here(t)
			if hr.size():
				var f = hr[0]
				for s in strikes:
					if s.done == null and is_same(s.foe, f) and s.T > t + .02 and (not f.d.has("boss") or s.T < t + beat * 1.1):
						s.done = "cancel"
						emit("cancel", {"s": s, "t": t})
		emit("finish", {"t": t, "e": e, "id": id, "el": el, "flawless": flawless, "pw": pw, "chain": chain})
		phrase = null
		sug = null

	func strike_all(q: Dictionary, t: float) -> void:
		var fs := here(t)
		var tg: Array = fs if q.tg == "all" else fs.slice(0, 1)
		var S: Dictionary = SONGS[q.id]
		emit("blow", {"t": t, "q": q, "fx": S.fx, "tg": tg.duplicate()})
		for f in tg:
			f.guard = false
			damage(f, q.d, t, "fin", q.i == q.n - 1, q.el)

	func damage(f: Dictionary, d: float, t: float, src: String, big := false, el = null) -> void:
		if f.hp <= 0:
			return
		var weak: bool = el != null and (el == "*" or el == f.weak)
		if weak:
			d *= 2.2 if boons.has("reson") else 1.6
			st.weak = st.get("weak", 0) + 1
			if src == "fin":
				gain(1)
				charge(1.2)
				if f.d.has("boss") and t > break_until:
					posture = minf(99, posture + 2)
		if f.guard and src == "slash":
			d *= .25
		if f.d.has("boss") and t < break_until:
			d *= 1.8
		f.hp -= d
		f.hitT = t
		score += int(Core.jround(d))
		emit("dmg", {"t": t, "f": f, "d": d, "src": src, "big": big, "weak": weak, "el": el})
		if f.hp <= 0:
			f.deadT = t
			st.kills += 1
			gain(1)
			emit("kill", {"t": t, "f": f, "src": src})

	func _k0(s: String) -> String:
		var k: String = SONGS[s].keys[0]
		return k if ELEM.has(k) else "J"

	# 스테이지를 깰 때마다 파생 악구 둘을 저절로 익힌다
	func learn() -> Array:
		var want: int = [2, 2, 3, 3, 4][mini(4, stage)]
		var r: Array = []
		for q in range(2):
			var pool: Array = SONG_ORDER.filter(func(s): return not songs.has(s) and SONGS[s].tier <= want and not SONGS[s].has("rare"))
			if pool.is_empty():
				break
			var best = null
			var bsc := -INF
			for s in pool:
				var e := _k0(s)
				var n := songs.filter(func(x): return _k0(x) == e).size()
				var sc: float = SONGS[s].tier * 4 - n * 2 + rng.call() * 3
				if sc > bsc:
					bsc = sc
					best = s
			songs.append(best)
			r.append(best)
		sort_songs()
		return r

	func sort_songs() -> void:
		var o := "JKWASD"
		var key := func(x) -> int: return 9 if SONGS[x].has("rare") else o.find(SONGS[x].keys[0])
		songs = Core.ssort(songs, func(a, b):
			var ka: int = key.call(a)
			var kb: int = key.call(b)
			if ka != kb:
				return ka < kb
			return SONGS[a].tier < SONGS[b].tier)

	func offers() -> Array: # 강화 3택: 비결 위주, 가끔 악구 강화나 한 단 높은 악구
		var r: Array = []
		var upn := mini(4, 2 + int(floor((stage + 1) / 2.0)))
		var ns: Array = SONG_ORDER.filter(func(s): return not songs.has(s) and SONGS[s].tier <= upn and (not SONGS[s].has("rare") or stage >= 2))
		var bs: Array = BOON_ORDER.filter(func(b): return b == "vigor" or not boons.has(b))
		var take := func(a: Array):
			if a.is_empty():
				return "vigor" # 원본은 빈 카드가 나와 화면이 멈춘다. 모든 비결을 얻은 극단적인 경우만
			var i := int(floor(rng.call() * a.size()))
			var v = a[i]
			a.remove_at(i)
			return v
		if ns.size() and rng.call() < .7:
			var best = null
			var bsc := -INF
			for s in ns:
				var sc: float = SONGS[s].tier + rng.call() * 1.5
				if sc > bsc:
					bsc = sc
					best = s
			r.append({"k": "song", "id": best})
		else:
			r.append({"k": "boon", "id": take.call(bs)})
		r.append({"k": "boon", "id": take.call(bs)})
		var used: Array = songs.duplicate()
		used = Core.ssort(used, func(a, b): return st.use.get(a, 0) > st.use.get(b, 0))
		used = used.slice(0, 3)
		if rng.call() < .45:
			r.append({"k": "up", "id": pick(used)})
		else:
			r.append({"k": "boon", "id": take.call(bs)})
		return r

	func choose(o: Dictionary) -> void:
		if o.k == "song":
			songs.append(o.id)
			sort_songs()
		elif o.k == "up":
			up[o.id] = up.get(o.id, 0) + 1
		else:
			boons[o.id] = boons.get(o.id, 0) + 1
			if o.id == "vigor":
				maxhp += 25
				hp += 25
