#!/bin/sh
# 웹판 봇 시험: 시험 봇(tests/testbot.gd)을 넣은 웹 내보내기를 Chrome(WebGL2)에서 돌려 보스 발도를 확인한다
# 사용: sh tests/web_bot.sh <godot>                 → 여왕 발도 성공 판·실패 판, 주소 ?debug 있을 때·없을 때 디버그 모드, 실제로 나가는 소리와 박자 (WEBBOTOK / WEBBOTBAD)
#       sh tests/web_bot.sh <godot> perf fallcheck glass stage=2   → 그 옵션으로 한 판(성능 보기 등)
# 필요: node, playwright(PW=모듈 경로), Chrome(CHROME=실행 파일), Godot 웹 내보내기 템플릿
G=${1:-godot}; shift
PY=python3; "$PY" -c "" > /dev/null 2>&1 || PY=python # Windows의 파이썬은 이름이 python 하나뿐이다
P=$(cd "$(dirname "$0")/.." && pwd); T=${TMPDIR:-/tmp}/cp_webbot_$$
mkdir -p "$T/p" "$T/web" "$T/srv"
if [ -d "$P/.git" ]; then
  (cd "$P" && git archive HEAD | tar -x -C "$T/p") || exit 1
else # zip을 푼 폴더처럼 git이 없으면 그대로 복사한다
  (cd "$P" && tar --exclude=./.godot -cf - . | tar -x -C "$T/p") || exit 1
fi
cp -r "$P/audio" "$T/p/" 2>/dev/null
cp "$P"/scripts/*.gd "$T/p/scripts/"; cp "$P"/tests/*.gd "$T/p/tests/" # 커밋하지 않은 고침도 넣는다
cd "$T/p" || exit 1
sed -i 's#exclude_filter="tests/\*, #exclude_filter="#' export_presets.cfg # 시험 봇을 묶음에 넣는다
"$G" --headless --path . --import > "$T/import.log" 2>&1
"$G" --headless --path . --export-release "Web" "$T/web/index.html" > "$T/export.log" 2>&1
[ -f "$T/web/index.pck" ] || { echo "웹 내보내기 실패 — $T/export.log WEBBOTBAD"; exit 1; }
PORT=$((8700 + $$ % 200))
"$PY" -m http.server $PORT --bind 127.0.0.1 --directory "$T/srv" > /dev/null 2>&1 &
SRV=$!
sleep 1
run() { # run 이름 기다릴초 bot옵션...
  n=$1; w=$2; shift 2
  mkdir -p "$T/srv/$n"; cp -r "$T/web/." "$T/srv/$n/"
  "$PY" - "$T/srv/$n/index.html" "$@" <<'E'
import json, sys
p = sys.argv[1]; s = open(p, encoding='utf-8').read()
s = s.replace('"args":[]', '"args":' + json.dumps(['--', 'bot'] + sys.argv[2:]), 1)
open(p, 'w', encoding='utf-8').write(s)
E
  node "$P/tests/web_bot.js" "http://127.0.0.1:$PORT/$n/index.html${Q:-}" "$w" ${U:+"$U"} > "$T/$n.log" 2>&1
  cat "$T/$n.log"
}
fail=0
if [ $# -gt 0 ]; then
  run custom 600 "$@"
  grep -q "WEBDONE true.*오류 0" "$T/custom.log" || fail=1
else
  run ok 400 fixed fallcheck glass stage=2 quit=280
  grep -q "FALLOK" "$T/ok.log" && grep -q "발도 성공" "$T/ok.log" && grep -q "오류 0" "$T/ok.log" || fail=1
  run fail 400 fixed fallcheck qtefail glass stage=2 quit=280
  grep -q "FALLOK" "$T/fail.log" && grep -q "발도 실패" "$T/fail.log" && grep -q "오류 0" "$T/fail.log" || fail=1
  # 디버그 모드: 주소에 ?debug가 있을 때만 켤 수 있다(내보낸 웹판은 디버그 빌드가 아니다)
  Q="?debug" U="DEBUGALLOW" run dbg 120 fixed debugallow quit=30
  grep -q "DEBUGALLOW1" "$T/dbg.log" && grep -q "오류 0" "$T/dbg.log" || fail=1
  U="DEBUGALLOW" run nodbg 120 fixed debugallow quit=30
  grep -q "DEBUGALLOW0" "$T/nodbg.log" && grep -q "오류 0" "$T/nodbg.log" || fail=1
  # 실제로 나가는 소리: 처음 화면이 먹먹한지, 넘치지 않는지(TODO 297)
  mkdir -p "$T/srv/audio"; cp -r "$T/web/." "$T/srv/audio/"
  node "$P/tests/web_audio.js" "http://127.0.0.1:$PORT/audio/index.html" > "$T/audio.log" 2>&1; cat "$T/audio.log"
  grep -q "WEBAUDIOOK" "$T/audio.log" || fail=1
  # 친 소리가 곡의 박에 떨어지는지, 게임이 아는 곡 시각이 실제와 맞는지(TODO 303). ffmpeg와 NumPy가 있을 때만
  if command -v ffmpeg > /dev/null 2>&1 && "$PY" -c "import numpy" > /dev/null 2>&1; then
    mkdir -p "$T/srv/sync"; cp -r "$T/web/." "$T/srv/sync/"; sed -i 's/"args":\[\]/"args":["--","bot","sync"]/' "$T/srv/sync/index.html"
    node "$P/tests/web_sync.js" "http://127.0.0.1:$PORT/sync/index.html" "$T/sync" > "$T/sync.log" 2>&1; "$PY" "$P/tests/web_sync.py" "$T/sync" "$P" >> "$T/sync.log" 2>&1; grep WEBSYNC "$T/sync.log" || tail -3 "$T/sync.log"
    grep -q "WEBSYNCOK" "$T/sync.log" || fail=1
  fi
fi
kill $SRV 2>/dev/null
echo "웹 봇 시험 $([ $fail = 0 ] && echo WEBBOTOK || echo WEBBOTBAD) (기록: $T)"
exit $fail
