#!/bin/sh
# 규칙 대조 시험 전체. 사용: sh tests/rules/run_all.sh [godot 실행 파일]
PY=python3; "$PY" -c "" > /dev/null 2>&1 || PY=python # Windows의 파이썬은 이름이 python 하나뿐이다
G=${1:-godot}; D=$(dirname "$0"); T=${TMPDIR:-/tmp}/cp_rules
rm -rf "$T"; mkdir -p "$T/js" "$T/gd"
node "$D/run_js.js" "$T/js" > /dev/null || exit 1
timeout 300 "$G" --headless --path "$D/../.." --script res://tests/rules/run_gd.gd -- "$T/js" "$T/gd" > /dev/null 2>&1
"$PY" "$D/compare.py" "$T/js" "$T/gd" || exit 1
node "$D/ult_js.js" "$T/ult.json" > /dev/null
"$G" --headless --path "$D/../.." --script res://tests/rules/ult_gd.gd -- "$T/ult.json" 2>&1 | grep "readUlt"
