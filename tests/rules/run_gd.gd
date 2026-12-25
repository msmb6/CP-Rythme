## 규칙 대조 시험 (Godot 쪽): run_js.js가 남긴 입력을 core.gd에 그대로 넣고 이벤트 기록을 남긴다.
## 사용: godot --headless --path . --script res://tests/rules/run_gd.gd -- 입력폴더 출력폴더
extends SceneTree

const BPM := {"road": 112.0, "king": 126.0, "fire": 124.0, "moon": 140.0, "mist": 112.0, "shrine": 124.0} # mist·shrine: 2·5스테이지 새 곡(원본의 road·fire와 템포 같음)
const DT := 1.0 / 120.0

var seed_s := 0

func lcg() -> float:
	seed_s = (seed_s * 1664525 + 1013904223) & 0xFFFFFFFF
	return seed_s / 4294967296.0

func fx4(x: float) -> String:
	return "%.4f" % x

func sv(v):
	if v == null:
		return null
	if v is bool:
		return 1 if v else 0
	if v is int or v is float:
		return v
	if v is String or v is StringName:
		return str(v)
	if v is Array:
		var a: Array = []
		for x in v:
			var y = sv(x)
			a.append(fx4(y) if (y is int or y is float) else str(y))
		return ",".join(a)
	if v is Dictionary:
		if v.has("k") and v.has("id") and v.has("d"):
			return "f%d" % v.id
		if v.has("T") and v.has("slot"):
			return "s" + fx4(v.T) + "_" + str(v.slot)
		if v.has("at") and v.has("tg"):
			return "q" + fx4(v.at) + "_" + str(v.i)
	return "?"

func ser(e: Dictionary, step: int) -> Dictionary:
	var o := {"step": step, "type": e.type}
	for k in e:
		if k != "type":
			o[k] = sv(e[k])
	return o

func snap(g, step: int) -> Dictionary:
	var b: Array = g.boons.keys()
	b.sort()
	return {"step": step, "snap": 1, "hp": g.hp, "maxhp": g.maxhp, "score": g.score, "groove": g.groove, "ult": g.ult, "combo": g.combo, "shield": g.shield, "stage": g.stage, "songs": ",".join(g.songs), "boons": ",".join(b), "bias": g.bias, "posture": g.posture}

func apply(g, a: Dictionary) -> void:
	match a.kind:
		"press": g.press(a.key, a.t)
		"guard": g.guard_key(a.t)
		"ult": g.go_ult(a.t)
		"setult": g.ult = 100.0
		"boon": g.choose({"k": "boon", "id": a.id})
		"start": g.start_stage(int(a.i), a.t)
		"next":
			g.learn()
			var picks := 2 if g.dare else 1
			g.dare = false
			var offers: Array = g.offers()
			for k in range(picks):
				g.choose(offers[int(a.idx[k]) % offers.size()])
				if k + 1 < picks:
					offers = g.offers()
			g.dare = bool(a.dare)
			g.start_stage(int(a.i), a.t)

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var inp: String = args[0]
	var outd: String = args[1]
	DirAccess.make_dir_recursive_absolute(outd)
	for f in DirAccess.get_files_at(inp):
		if not f.ends_with(".json"):
			continue
		var r: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(inp + "/" + f))
		var name: String = r.name
		var sd := {"full_normal": 11, "full_easy": 22, "deep2_dare": 33, "sloppy": 44, "all_boons": 55, "ults_all": 66, "boss_king": 77, "boss_moon": 88, "freestyle": 99, "mix_easy_deep9_dare": 101, "mix_deep5_dare_sloppy": 102}
		seed_s = int(sd[name])
		var easy := name == "full_easy" or name == "mix_easy_deep9_dare"
		var depth: int = {"deep2_dare": 2, "mix_easy_deep9_dare": 9, "mix_deep5_dare_sloppy": 5}.get(name, 0)
		var g = Core.Game.new({"rng": lcg, "bpmOf": func(m): return BPM[m], "easy": easy, "depth": depth})
		var lg: Array = []
		var by_step := {}
		for a in r.inputs:
			var s := int(a.step)
			if not by_step.has(s):
				by_step[s] = []
			by_step[s].append(a)
		var steps := int(r.steps)
		var t := 0.0
		var step := 0
		var act := func(a, st: int):
			apply(g, a)
			for e in g.drain():
				lg.append(ser(e, st))
		for a in by_step.get(0, []):
			if a.ph == "init":
				act.call(a, step)
		var ended: String = r.ended
		while step < steps or (step == steps and ended != "max"):
			var acts: Array = by_step.get(step, [])
			for a in acts:
				if a.ph == "pre":
					act.call(a, step)
			g.tick(t)
			for e in g.drain():
				lg.append(ser(e, step))
			if g.state == "dead":
				break
			var jumped := false
			if g.state == "clear":
				lg.append(snap(g, step))
			if step == steps:
				break
			for a in acts:
				if a.ph == "post":
					act.call(a, step)
					if a.kind == "next":
						t = float(a.t)
						jumped = true
			if not jumped:
				t += DT
			step += 1
		lg.append(snap(g, step))
		var fo := FileAccess.open(outd + "/" + f, FileAccess.WRITE)
		fo.store_string(JSON.stringify({"name": name, "steps": step, "log": lg}))
		fo.close()
		print(name, " events ", lg.size())
	quit()
