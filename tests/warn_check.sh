#!/bin/sh
# GDScript 경고 검사: 기본이 '경고'인 항목(38가지)을 모두 '오류'로 올린 사본에서 게임·시험 스크립트를 검사한다
# 사용: sh tests/warn_check.sh <godot>     — 경고가 하나라도 있으면 그 줄을 찍고 실패(WARNOK / WARNBAD)
G=${1:-godot}; P=$(cd "$(dirname "$0")/.." && pwd); T=${TMPDIR:-/tmp}/cp_warn_$$
mkdir -p "$T"
cat > "$T/list.gd" <<'E'
extends SceneTree
func _init():
	var names: Array = []
	for p in ProjectSettings.get_property_list():
		var n: String = p.name
		if n.begins_with("debug/gdscript/warnings/") and p.type == TYPE_INT and int(ProjectSettings.property_get_revert(n)) == 1:
			names.append(n.substr(6))
	print("WARN1 ", " ".join(names))
	quit()
E
names=$("$G" --headless --script "$T/list.gd" 2>/dev/null | grep "^WARN1" | sed 's/^WARN1 //')
[ -n "$names" ] || { echo "경고 목록을 얻지 못함 WARNBAD"; exit 1; }
mkdir -p "$T/p" && (cd "$P" && git archive HEAD 2>/dev/null | tar -x -C "$T/p") || cp -r "$P/." "$T/p"
cp "$P"/scripts/*.gd "$T/p/scripts/"; cp "$P"/tests/*.gd "$T/p/tests/" # 커밋하지 않은 고침도 본다
cd "$T/p" || exit 1
n=0; add=""
for w in $names; do add="$add$w=2
"; n=$((n+1)); done
if grep -q '^\[debug\]' project.godot; then
  awk -v a="$add" '{print} /^\[debug\]/{printf "\n%s", a}' project.godot > project.tmp && mv project.tmp project.godot
else
  printf '\n[debug]\n\n%s' "$add" >> project.godot
fi
"$G" --headless --path . --import > /dev/null 2>&1
bad=0
for s in scripts/*.gd tests/testbot.gd tests/golden_cmp.gd; do
  r=$("$G" --headless --path . --check-only --script "res://$s" 2>&1 | grep -A1 "SCRIPT ERROR" | head -4)
  if [ -n "$r" ]; then echo "$s:"; echo "$r"; bad=$((bad+1)); fi
done
echo "경고 $n가지를 오류로 올려 검사, 문제 있는 파일 $bad $([ $bad = 0 ] && echo WARNOK || echo WARNBAD)"
[ $bad = 0 ]
