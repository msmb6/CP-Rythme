#!/bin/sh
# 화면 회귀 시험: 고정 시계·고정 난수로 같은 장면을 찍어 tests/golden 의 기준 그림과 픽셀 비교한다(Godot만으로 비교).
#   1스테이지+필살기(g*), 마지막 보스(b*), 죽은 뒤 결과 화면(d_dead), 오프닝(o_open*), 강화 화면(g_up), 처음 화면·컷인·엔딩(e_*)
# 사용: sh tests/golden_check.sh <godot>        기준을 새로 찍으려면: sh tests/golden_check.sh <godot> update
G=${1:-godot}; P=$(cd "$(dirname "$0")/.." && pwd); T=${TMPDIR:-/tmp}/cp_golden_$$
mkdir -p "$T"; cd "$P" || exit 1
X=""; command -v xvfb-run >/dev/null && X="xvfb-run -a -s '-screen 0 1280x720x24'"
run() { eval "timeout 300 $X \"$G\" --path . --resolution 1280x720 --rendering-driver opengl3 --audio-driver Dummy -- bot fixed golden shots=\"$T\" $*" > "$T/run_$1.log" 2>&1; }
run gp=g ult &
run gp=b stage=5 &
wait
run gp=d die stage=1 &
run gp=o goldop &
wait
run gp=e goldend glass stage=5
if [ "$2" = update ]; then cp "$T"/*.png tests/golden/; echo "기준 그림 $(ls "$T"/*.png | wc -l)장을 새로 저장했다"; exit 0; fi
"$G" --headless --path . --script res://tests/golden_cmp.gd -- "$P/tests/golden" "$T" 2>&1 | grep -E "^(같음|다름|없음|GOLDEN)"
"$G" --headless --path . --script res://tests/golden_cmp.gd -- "$P/tests/golden" "$T" > /dev/null 2>&1
