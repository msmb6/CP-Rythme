#!/bin/sh
# 스프라이트 꾸러미 하나를 넣고 가져오기·스크립트 검사까지 (리눅스 작업 공간용). 사용: SP=<sprites_auto 사본> sh tools/auto/sprite_install.sh <꾸러미/스크립트.py> [뒤에 붙일 말]
# P(게임 저장소)·G(Godot) 경로는 아래 줄을 고쳐 쓴다
# 사용: sh inst.sh <패키지/스크립트> [뒤에 붙일 말...]  — 넣고, 가져오고, 스크립트 검사
P=/home/claude/godot_port/proj; G=/opt/godot/Godot_v4.8-stable_linux.x86_64
S=${SP:-/home/claude/sp_in4}/$1; shift   # SP = 스프라이트 꾸러미를 받아 둔 폴더(sprites_auto 사본)
cd /tmp && python3 -I "$S" "$P" "$@" || { echo "INSTFAIL"; exit 1; }
cd "$P" && "$G" --headless --path . --import > /tmp/imp.log 2>&1
grep -iE "error|failed" /tmp/imp.log | grep -v "^$" | head -5
bad=0
for s in scripts/*.gd tests/testbot.gd; do
  r=$("$G" --headless --path . --check-only --script "res://$s" 2>&1 | grep -A2 "SCRIPT ERROR\|Parse Error" | head -6)
  [ -n "$r" ] && { echo "$s: $r"; bad=1; }
done
git status --short | grep -v "\.bak_" | head -20
[ $bad = 0 ] && echo CHECKOK || echo CHECKBAD
