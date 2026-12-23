## 그림 비교 (Godot만으로): 기준 폴더와 새 폴더의 같은 이름 PNG를 픽셀 비교한다
## 사용: godot --headless --path . --script res://tests/golden_cmp.gd -- 기준폴더 새폴더
extends SceneTree
func _init() -> void:
	var a: String = OS.get_cmdline_user_args()[0]
	var b: String = OS.get_cmdline_user_args()[1]
	var bad := 0
	var n := 0
	for f in DirAccess.get_files_at(a):
		if not f.ends_with(".png"):
			continue
		n += 1
		var p := b.path_join(f)
		if not FileAccess.file_exists(p):
			print("없음 ", f)
			bad += 1
			continue
		var x := Image.load_from_file(a.path_join(f))
		var y := Image.load_from_file(p)
		x.convert(Image.FORMAT_RGB8)
		y.convert(Image.FORMAT_RGB8)
		if x.get_size() != y.get_size():
			print("다름 ", f, " 크기 ", x.get_size(), " / ", y.get_size())
			bad += 1
			continue
		var dx := x.get_data()
		var dy := y.get_data()
		if dx == dy:
			print("같음 ", f)
		else:
			var diff := 0
			for i in range(0, dx.size(), 3):
				if dx[i] != dy[i] or dx[i + 1] != dy[i + 1] or dx[i + 2] != dy[i + 2]:
					diff += 1
			print("다름 ", f, " ", diff, "픽셀")
			bad += 1
	print("GOLDEN ", "PASS" if bad == 0 and n > 0 else "FAIL %d" % bad, " (", n, "장)")
	quit(1 if bad else 0)
