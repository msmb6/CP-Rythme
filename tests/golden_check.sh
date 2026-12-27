#!/bin/sh
# 화면 회귀 시험: 고정 시계·고정 난수로 같은 장면을 찍어 tests/golden 의 기준 그림과 픽셀 비교한다(Godot만으로 비교).
#   1스테이지+필살기(g*), 1스테이지를 깬 자세(g_clear), 마지막 보스(b*), 죽은 뒤 결과 화면(d_dead), 오프닝(o_open*), 강화 화면(g_up), 처음 화면·컷인·발도(e_qte·e_ink·e_back)·엔딩(e_*)·이긴 결과 화면(e_win), 발도 실패(f_fail)
# 사용: sh tests/golden_check.sh <godot>        기준을 새로 찍으려면: sh tests/golden_check.sh <godot> update
#   update는 한 실행이라도 실패·시간 초과면, 또는 장수가 줄면 아무것도 바꾸지 않는다(일부러 줄일 때 update force)
G=${1:-godot}; P=$(cd "$(dirname "$0")/.." && pwd); T=${TMPDIR:-/tmp}/cp_golden_$$
mkdir -p "$T"; cd "$P" || exit 1
X=""; command -v xvfb-run >/dev/null && X="xvfb-run -a -s '-screen 0 1280x720x24'"
run() { eval "timeout ${CP_TIMEOUT:-300} $X \"$G\" --path . --resolution 1280x720 --rendering-driver opengl3 --audio-driver Dummy -- bot fixed golden shots=\"$T\" $*" > "$T/run_$1.log" 2>&1; echo $? > "$T/rc_$1"; }
run gp=g ult &
run gp=b stage=5 &
wait
run gp=d die easy stage=1 & # 쉬움: 2스테이지 새 곡(mist)은 곡 처음에서 시작해 예전보다 일찍 쓰러지므로, 받는 피해를 반으로 해 1300프레임까지 찍히게
run gp=o goldop &
wait
run gp=e goldend glass stage=5 &
run gp=f goldfail qtefail glass stage=2 &
wait
if [ "$2" = update ]; then
  # 안전장치: 한 실행이라도 시간 초과·실패·스크립트 오류면, 또는 찍힌 장수가 기준보다 적으면 아무것도 바꾸지 않는다
  for r in "$T"/rc_*; do [ "$(cat "$r")" = 0 ] || { echo "실패: $(basename "$r") 종료 코드 $(cat "$r") — 기준 그림을 바꾸지 않음 ($T)"; exit 1; }; done
  if grep -l "SCRIPT ERROR" "$T"/run_*.log >/dev/null 2>&1; then echo "실패: 스크립트 오류 — 기준 그림을 바꾸지 않음 ($T)"; exit 1; fi
  new=$(ls "$T"/*.png | wc -l); old=$(ls tests/golden/*.png | wc -l)
  if [ "$new" -lt "$old" ] && [ "$3" != force ]; then echo "실패: 새로 찍은 그림 $new장 < 지금 기준 $old장 — 바꾸지 않음(일부러 줄였으면 update force)"; exit 1; fi
  cp "$T"/*.png tests/golden/; echo "기준 그림 ${new}장을 새로 저장했다"; exit 0
fi
"$G" --headless --path . --script res://tests/golden_cmp.gd -- "$P/tests/golden" "$T" 2>&1 | grep -E "^(같음|다름|없음|GOLDEN)"
"$G" --headless --path . --script res://tests/golden_cmp.gd -- "$P/tests/golden" "$T" > /dev/null 2>&1
