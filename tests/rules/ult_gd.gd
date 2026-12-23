## readUlt 대조 (Godot 쪽)
extends SceneTree
func _init() -> void:
	var a: Array = JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]))
	var bad := 0
	for o in a:
		var r := Core.read_ult(o.keys, o.e8, o.origin)
		if r != o.res:
			bad += 1
			if bad < 5:
				print("DIFF ", o.res, " vs ", r, " n=", o.keys.size())
	print("readUlt ", a.size(), " cases, diff ", bad)
	quit()
