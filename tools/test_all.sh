#!/bin/sh
# 시험 묶음. 프로젝트 폴더에서: sh tools/test_all.sh [godot 실행 파일]
# 화면이 필요한 시험은 xvfb-run 이 있으면 그걸로, 없으면 그냥 창을 띄워 돌린다.
# 저장 파일(user://save.cfg)을 건드리는 시험은 시작 전에 저장 파일을 복사해 두고 끝나면 되돌린다.
# 느린 컴퓨터(또는 다른 일과 함께 돌릴 때): CP_TIMEOUT=900 sh tools/test_all.sh <godot>  → 시험 하나의 제한 시간(초, 기본 300)
# 빠른 모드: sh tools/test_all.sh <godot> --quick  → 규칙·회귀 그림·연출·흐름·시계·보스 발도 한 판 (약 13분)
G=${1:-godot}
PY=python3; "$PY" -c "" > /dev/null 2>&1 || PY=python # Windows의 파이썬은 이름이 python 하나뿐이다
export PYTHONUTF8=1 # 한국어 Windows에서 글자를 cp949로 읽고 쓰지 않게
Q=0; [ "$2" = "--quick" ] && Q=1
P=$(cd "$(dirname "$0")/.." && pwd)
T=${TMPDIR:-/tmp}/cp_test_all
rm -rf "$T"; mkdir -p "$T"
cd "$P" || exit 1
X=""; command -v xvfb-run >/dev/null && X="xvfb-run -a -s '-screen 0 1280x720x24'"
AUD=Dummy; command -v pactl >/dev/null && pactl info >/dev/null 2>&1 && AUD=PulseAudio
fail=0
ok() { echo "PASS  $1"; }
ng() { echo "FAIL  $1"; fail=$((fail+1)); }
bot() { # bot 이름 옵션... → 로그 파일
  name=$1; shift
  eval "timeout ${CP_TIMEOUT:-300} $X \"$G\" --path . --rendering-driver opengl3 --audio-driver $AUD -- bot $* > \"$T/$name.log\" 2>&1"
  if grep -q "SCRIPT ERROR" "$T/$name.log"; then return 1; fi
  return 0
}
SAVE=""
for d in "$HOME/.local/share/godot/app_userdata/달 베는 가락" "$APPDATA/Godot/app_userdata/달 베는 가락"; do [ -f "$d/save.cfg" ] && SAVE="$d/save.cfg"; done
[ -n "$SAVE" ] && cp "$SAVE" "$T/save_backup.cfg"

"$G" --headless --path . --import > /dev/null 2>&1
sh tests/rules/run_all.sh "$G" > "$T/rules.log" 2>&1 && grep -q "ALL PASS" "$T/rules.log" && grep -q "diff 0" "$T/rules.log" && ok "규칙 대조 (원본 JS와 같음)" || ng "규칙 대조 — $T/rules.log"
"$PY" tests/font_check.py > "$T/font.log" 2>&1 && ok "글꼴 글자" || ng "글꼴 글자 — $T/font.log"
"$PY" tests/sprites/check_frames.py > "$T/frames.log" 2>&1 && ok "시트 프레임" || ng "시트 프레임 — $T/frames.log"
"$PY" tests/sprites/iai_cut_check.py > "$T/iaicut.log" 2>&1 && ok "발도 검격 시트·뒷모습 칸" || ng "발도 검격 시트 — $T/iaicut.log"
"$PY" tests/sprites/enemy_cells.py > "$T/cells.log" 2>&1 && ok "적 시트 체력바 높이" || ng "적 시트 — $T/cells.log"
"$PY" tests/bot_modes_check.py > "$T/modes.log" 2>&1 && ok "시험 모드 설명" || ng "시험 모드 설명 — $T/modes.log"
"$PY" tests/bat_parity.py > "$T/parity.log" 2>&1 && ok "sh·bat 시험 목록이 같음" || ng "sh·bat 시험 목록 — $T/parity.log"
"$PY" tests/loop_check.py > "$T/loop.log" 2>&1 && ok "곡 층 루프" || ng "곡 층 루프 — $T/loop.log"
mkdir -p "$T/fx" "$T/ultfx"
# 가장 오래 걸리는 두 연출 시험은 함께 돌린다
( bot fx fx shots="$T/fx"; echo $? > "$T/fx.rc" ) &
( bot ultfx ultfx fixed shots="$T/ultfx"; echo $? > "$T/ultfx.rc" ) &
wait
[ "$(cat "$T/fx.rc")" = 0 ] && [ "$(grep -c 'REPORT fx' "$T/fx.log")" = 26 ] && ok "악구 26개 연출" || ng "악구 연출 — $T/fx.log"
[ "$(cat "$T/ultfx.rc")" = 0 ] && [ "$(grep -c 'ULTOK' "$T/ultfx.log")" = 11 ] && ok "필살기 11종" || ng "필살기 — $T/ultfx.log"
bot flow flow quit=90 && grep -q "FLOWFAIL=0" "$T/flow.log" && ok "화면 흐름" || ng "화면 흐름 — $T/flow.log"
bot clock clock && grep -q "bad=0" "$T/clock.log" && ok "곡 시계" || ng "곡 시계 — $T/clock.log"
bot layers layers && grep -q "LAYEROK" "$T/layers.log" && ok "곡 네 층이 함께 시작" || ng "곡 네 층이 함께 시작 — $T/layers.log"
bot songs2 songs stage=1 quit=40 && grep -q "SONGSOK" "$T/songs2.log" && ok "스테이지마다 다른 곡 (2스테이지 안개 고개)" || ng "스테이지 곡 — $T/songs2.log"
bot songs5 songs stage=4 quit=40 && grep -q "SONGSOK" "$T/songs5.log" && ok "스테이지마다 다른 곡 (5스테이지 구름 위 신사)" || ng "스테이지 곡 — $T/songs5.log"
bot debug fixed debugcheck quit=120 && grep -q "DEBUGOK" "$T/debug.log" && ok "디버그 모드(\` 키, 12가지)" || ng "디버그 모드 — $T/debug.log"
bot volume fixed volume quit=60 && grep -q "VOLOK" "$T/volume.log" && ok "곡·효과음 음량(M·F)" || ng "음량 — $T/volume.log"
mkdir -p "$T/opvol"
bot opvol opvol quit=40 shots="$T/opvol" && grep -q "OPREC" "$T/opvol.log" && { if command -v ffmpeg > /dev/null; then "$PY" tests/opvol_check.py "$T/opvol" > "$T/opvol_check.log" 2>&1 && ok "오프닝 음량 ($(grep -o '[+-][0-9.]*dB OPVOLOK' "$T/opvol_check.log"))" || ng "오프닝 음량 — $T/opvol_check.log"; else ok "오프닝 녹음 (ffmpeg가 없어 크기는 안 잼)"; fi; } || ng "오프닝 녹음 — $T/opvol.log"
sh tests/golden_check.sh "$G" > "$T/golden.log" 2>&1 && ok "화면 회귀 그림" || ng "화면 회귀 그림 — $T/golden.log"
bot qfall fixed fallcheck glass stage=2 quit=280 && grep -q "FALLOK" "$T/qfall.log" && grep -q "발도 성공" "$T/qfall.log" && ok "보스 발도 성공 (여왕)" || ng "보스 발도 — $T/qfall.log"
if [ $Q = 1 ]; then [ -n "$SAVE" ] && cp "$T/save_backup.cfg" "$SAVE"; echo "빠른 모드 실패 $fail  (기록: $T)"; exit $fail; fi
bot title2 title2 quit=40 && grep -q "title2 FLOWFAIL=0" "$T/title2.log" && ok "처음 화면 N/E/C" || ng "처음 화면 — $T/title2.log"
bot book fixed book textbox quit=290 && grep -q "BOOKOK" "$T/book.log" && grep -q "TEXTOK" "$T/book.log" && ok "도감 (모든 칸)" || ng "도감 — $T/book.log"
bot deadtip fixed deadtip textbox quit=60 && grep -q "DEADTIPOK" "$T/deadtip.log" && grep -q "TEXTOK" "$T/deadtip.log" && ok "쓰러진 화면 도움말" || ng "쓰러진 화면 도움말 — $T/deadtip.log"
# 화면 없이 빨리(1분 안쪽). 그리기는 하지 않아도 글자 자리는 적으므로 겹침을 볼 수 있다
timeout ${CP_TIMEOUT:-300} "$G" --headless --path . --fixed-fps 60 --audio-driver Dummy -- bot fixed novice=2 easy textbox nseed=5 stage=2 > "$T/novice.log" 2>&1
grep -q "NOVICE 2판" "$T/novice.log" && grep -q "TEXTOK" "$T/novice.log" && ! grep -q "SCRIPT ERROR" "$T/novice.log" && ok "처음 하는 사람 흉내(글자 겹침)" || ng "처음 하는 사람 흉내 — $T/novice.log"
bot mouse fixed mouse quit=60 && grep -q "MOUSEOK" "$T/mouse.log" && ok "처음 화면·쉼표 마우스" || ng "마우스 — $T/mouse.log"
bot hints fixed hints textbox quit=200 && grep -q "HINTSOK" "$T/hints.log" && grep -q "TEXTOK" "$T/hints.log" && ok "방패·보스 자세 안내" || ng "안내 — $T/hints.log"
bot gtip fixed gtip textbox quit=30 && grep -q "GTIPOK" "$T/gtip.log" && grep -q "TEXTOK" "$T/gtip.log" && ok "처음 화면 G·E·N 설명" || ng "설정 설명 — $T/gtip.log"
bot tbuttons tbuttons quit=40 && grep -q "TBOK" "$T/tbuttons.log" && ok "터치 단추 8개" || ng "터치 단추 — $T/tbuttons.log"
bot dare dare quit=110 && grep -q "DAREOK" "$T/dare.log" && ok "달의 시험" || ng "달의 시험 — $T/dare.log"
bot winflow winflow glass stage=5 fixed quit=280 && grep -q "WINFLOWOK" "$T/winflow.log" && ok "엔딩 → 결과 → 새 판" || ng "엔딩 흐름 — $T/winflow.log"
bot pause pause quit=120 && grep -q "REPORT pause" "$T/pause.log" && ok "쉼표 $(grep -o 'before.*' "$T/pause.log")" || ng "쉼표 — $T/pause.log"
bot liveresize pause liveresize quit=150 && grep -q "LIVEOK" "$T/liveresize.log" && ok "연주 중 창 크기" || ng "연주 중 창 크기 — $T/liveresize.log"
bot textbox1 fixed textbox stage=0 quit=70 && bot textbox2 fixed textbox stage=5 quit=60 && grep -q "TEXTOK" "$T/textbox1.log" && grep -q "TEXTOK" "$T/textbox2.log" && ok "글자 겹침 없음" || ng "글자 겹침 — $T/textbox1.log $T/textbox2.log"
mkdir -p "$T/cut"; bot cutshot fixed cutshot shots="$T/cut" && grep -q "CUTOK" "$T/cutshot.log" && ok "컷인 그림 8장" || ng "컷인 — $T/cutshot.log"
for i in 0 1 2 3 4; do mkdir -p "$T/up$i"; bot up$i fixed golden toup textbox glass stage=$i "shots=$T/up$i" && grep -q "TEXTOK" "$T/up$i.log" && [ -s "$T/up$i/g_up.png" ] || { ng "강화 화면 글자 겹침 (스테이지 $((i+1))) — $T/up$i.log"; continue; }; ok "강화 화면 글자 겹침 없음 (스테이지 $((i+1)))"; done
bot fall2 fixed fallcheck glass stage=2 quit=280 && bot fall5 fixed fallcheck glass stage=5 quit=280 && grep -q "FALLOK" "$T/fall2.log" && grep -q "FALLOK" "$T/fall5.log" && ok "보스 쓰러짐 (여왕·음양사)" || ng "보스 쓰러짐 — $T/fall2.log $T/fall5.log"
bot fallx fixed fallcheck qtefail glass stage=2 quit=280 && grep -q "FALLOK" "$T/fallx.log" && ok "발도 QTE 실패하면 그냥 쓰러짐" || ng "발도 QTE 실패 — $T/fallx.log"
bot fallp fixed fallcheck qtepause glass stage=2 quit=280 && grep -q "QTEPAUSEOK" "$T/fallp.log" && grep -q "FALLOK" "$T/fallp.log" && ok "발도 중 쉼표(ESC·포커스 잃음)" || ng "발도 중 쉼표 — $T/fallp.log"
bot fallt fixed fallcheck qtetouch glass stage=2 quit=280 && grep -q "FALLOK" "$T/fallt.log" && grep -q "발도 성공" "$T/fallt.log" && ok "발도 QTE를 터치 단추로(휴대폰)" || ng "발도 QTE 터치 — $T/fallt.log"
bot qquit fixed qtequit late glass stage=2 quit=280 && grep -q "QTEQUITOK" "$T/qquit.log" && ok "발도 도중 처음 화면으로(Q)" || ng "발도 도중 Q — $T/qquit.log"
sh tests/warn_check.sh "$G" > "$T/warn.log" 2>&1 && ok "GDScript 경고 0 (경고를 오류로 올린 사본)" || ng "GDScript 경고 — $T/warn.log"
bot keys keys quit=50 && grep -q "KEYSOK" "$T/keys.log" && ok "키 입력(한글 입력기 등)" || ng "키 입력 — $T/keys.log"
bot focus focus quit=60 && grep -q "paused=true" "$T/focus.log" && ok "포커스 잃으면 쉼표" || ng "포커스 — $T/focus.log"
bot calib calib quit=60 && grep -q "cal=+4[0-5]\|cal=+3[5-9]" "$T/calib.log" && ok "박자 맞추기 $(grep -o 'cal=[^ ]*' "$T/calib.log")" || ng "박자 맞추기 — $T/calib.log"
bot touch touch touchpause quit=200 && grep -q "TOUCHOK" "$T/touch.log" && grep -q "TPAUSEOK" "$T/touch.log" && ok "터치" || ng "터치 — $T/touch.log"
bot save1 save1 quit=40 && bot save2 save2 quit=40 && grep -q "game easy=true guide=false shake=false keyall=true" "$T/save2.log" && ok "저장 유지" || ng "저장 — $T/save2.log"
if [ "$AUD" = PulseAudio ]; then
  mkdir -p "$T/sync"; bot sync sync shots="$T/sync" quit=90 && "$PY" tests/sync_analyze.py "$T/sync" . > "$T/sync.txt" 2>&1 && tail -1 "$T/sync.txt" | awk '{gsub("ms","",$NF); exit !($NF+0 <= 12)}' && ok "효과음 박자 $(tail -1 "$T/sync.txt" | sed "s/.*평균/평균/")" || ng "효과음 박자 — $T/sync.txt"
else
  echo "SKIP  효과음 박자 (실제 오디오 장치가 없음)"
fi
mkdir -p "$T/play"; bot play shots="$T/play" quit=120 && ok "자동 연주 2분" || ng "자동 연주 — $T/play.log"
# 웹 내보내기(웹 템플릿이 설치돼 있을 때만): 오류 없이 파일이 다 나오는지, 크기
mkdir -p "$T/web"
if timeout 300 "$G" --headless --path . --export-release "Web" "$T/web/index.html" > "$T/web.log" 2>&1 && ! grep -q "ERROR:" "$T/web.log" && [ -s "$T/web/index.wasm" ] && [ -s "$T/web/index.pck" ] && [ -s "$T/web/index.js" ]; then
  ok "웹 내보내기 (pck $(du -m "$T/web/index.pck" | cut -f1)MB, wasm $(du -m "$T/web/index.wasm" | cut -f1)MB)"
elif grep -q "No export template found\|template" "$T/web.log"; then echo "SKIP  웹 내보내기 (웹 내보내기 템플릿이 없음)"; else ng "웹 내보내기 — $T/web.log"; fi
# 내보낸 묶음 안: 출처·라이선스(CREDITS.md·font/OFL.txt·licenses/)가 있고 시험·작업 문서·.bak가 없는지
[ -s "$T/web/index.pck" ] && { "$PY" tests/pck_list.py "$T/web/index.pck" --check > "$T/webpck.log" 2>&1 && ok "웹 묶음 내용 ($(grep -o '파일 [0-9]*개' "$T/webpck.log"), 출처·라이선스 있음)" || ng "웹 묶음 내용 — $T/webpck.log"; }
# Windows 내보내기(템플릿이 있을 때만): exe가 나오고, 그 안에 붙은 묶음도 같은 검사
mkdir -p "$T/win"
if timeout 300 "$G" --headless --path . --export-release "Windows Desktop" "$T/win/DalBeneunGarak.exe" > "$T/win.log" 2>&1 && ! grep -q "ERROR:" "$T/win.log" && [ -s "$T/win/DalBeneunGarak.exe" ]; then
  "$PY" tests/pck_list.py "$T/win/DalBeneunGarak.exe" --check > "$T/winpck.log" 2>&1 && ok "Windows 내보내기 (exe $(du -m "$T/win/DalBeneunGarak.exe" | cut -f1)MB, $(grep -o '파일 [0-9]*개' "$T/winpck.log"), 출처·라이선스 있음)" || ng "Windows 내보내기 묶음 — $T/winpck.log"
elif grep -q "No export template found\|template" "$T/win.log"; then echo "SKIP  Windows 내보내기 (Windows 내보내기 템플릿이 없음)"; else ng "Windows 내보내기 — $T/win.log"; fi
# 웹판에서 보스 발도(시험 봇을 넣은 웹 내보내기 + Chrome): node·playwright(PW)·Chrome(CHROME)이 있을 때만
if [ -s "$T/web/index.pck" ] && command -v node >/dev/null && [ -n "$PW" ] && [ -n "$CHROME" ]; then
  timeout 1500 sh tests/web_bot.sh "$G" > "$T/webbot.log" 2>&1 && grep -q "WEBBOTOK" "$T/webbot.log" && ok "웹판 보스 발도 (Chrome)" || ng "웹판 보스 발도 — $T/webbot.log"
else
  echo "SKIP  웹판 보스 발도 (node·playwright·Chrome이 없음: PW=playwright 경로, CHROME=Chrome 경로를 주면 돈다)"
fi
[ -n "$SAVE" ] && cp "$T/save_backup.cfg" "$SAVE"
echo "실패 $fail  (기록: $T)"
exit $fail
