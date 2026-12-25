#!/bin/sh
# 보스 마무리(발도 QTE → 연출 → 쓰러짐) 영상을 만든다. 고정 시계라 실행마다 같은 장면이 나온다(소리는 없음)
# 사용: sh tools/boss_preview.sh <godot> [여왕|음양사] [성공|실패] [나올 파일.mp4]
#   예: sh tools/boss_preview.sh godot 음양사 성공 보스_발도.mp4
# 필요한 것: ffmpeg. 화면이 없는 곳에서는 xvfb-run 이 있으면 그걸로 돌린다
G=${1:-godot}; WHO=${2:-여왕}; HOW=${3:-성공}
P=$(cd "$(dirname "$0")/.." && pwd)
OUT=${4:-$P/보스_발도_${WHO}_${HOW}.mp4}
case "$WHO" in 여왕|queen|2) ST=2 ;; 음양사|sorcerer|5) ST=5 ;; *) echo "보스는 여왕 또는 음양사"; exit 2 ;; esac
case "$HOW" in 성공|ok) EX="" ;; 실패|fail) EX="qtefail" ;; *) echo "성공 또는 실패"; exit 2 ;; esac
command -v ffmpeg >/dev/null || { echo "ffmpeg가 없습니다"; exit 2; }
T=${TMPDIR:-/tmp}/cp_boss_$$; mkdir -p "$T"; cd "$P" || exit 1
X=""; command -v xvfb-run >/dev/null && X="xvfb-run -a -s '-screen 0 1280x720x24'"
eval "timeout 600 $X \"$G\" --path . --resolution 1280x720 --audio-driver Dummy -- bot fixed fallcheck fallshot glass stage=$ST $EX quit=280 shots=\"$T\"" > "$T/run.log" 2>&1
grep -E "REPORT .*쓰러짐|SCRIPT ERROR" "$T/run.log"
n=$(ls "$T"/fall*.png 2>/dev/null | wc -l)
[ "$n" -gt 0 ] || { echo "찍힌 장면이 없습니다 — $T/run.log"; exit 1; }
ffmpeg -y -loglevel error -framerate 60 -i "$T/fall%05d.png" -c:v libx264 -preset veryfast -crf 20 -pix_fmt yuv420p "$OUT" && echo "만듦: $OUT ($n장, 60fps)"
