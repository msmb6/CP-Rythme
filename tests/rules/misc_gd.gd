## 작은 대조 시험: 점수 쉼표(num), 결과 화면 '즐겨 친 악구' 동률
extends SceneTree
func _init() -> void:
	var U = load("res://scripts/ui.gd")
	var out := []
	for n in [0, 7, 999, 1000, 1234567, -1234, -999, 1000000]:
		out.append(U.num(n))
	print("NUM ", "|".join(out))
	# 동률: use 에 같은 횟수가 여러 개일 때 원본은 정렬 후 첫 번째(먼저 들어간 것)를 고른다
	var use := {"crescent": 3, "ilseom": 5, "frost": 5, "ember": 1}
	var top = null
	for id in use:
		if top == null or use[id] > use[top]:
			top = id
	print("TOP ", top)
	quit()
