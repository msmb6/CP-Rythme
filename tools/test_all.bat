@echo off
rem 달 베는 가락 Godot 판 - Windows용 시험 묶음 (Godot만 있으면 되는 시험)
rem 사용: tools\test_all.bat "C:\경로\Godot_v4.8-stable_win64.exe"
rem 규칙 대조(원본 JS 비교)는 node와 python이 있어야 해서 여기서는 빼고, sh tools/test_all.sh 에서 돌린다.
chcp 65001 >nul
setlocal
set "G=%~1"
if "%G%"=="" set "G=godot"
cd /d "%~dp0.."
set "T=%TEMP%\cp_test_%RANDOM%%RANDOM%"
mkdir "%T%"
set FAIL=0
if exist "%APPDATA%\Godot\app_userdata\달 베는 가락\save.cfg" copy /y "%APPDATA%\Godot\app_userdata\달 베는 가락\save.cfg" "%T%\save_backup.cfg" >nul
echo 가져오기...
"%G%" --headless --path . --import >nul 2>&1

mkdir "%T%\fx"
call :run fx fx "shots=%T%\fx"
call :count "%T%\fx.log" "REPORT fx" 26 "악구 26개 연출"

mkdir "%T%\ultfx"
call :run ultfx ultfx fixed "shots=%T%\ultfx"
call :count "%T%\ultfx.log" "ULTOK" 11 "필살기 11종"

call :run flow flow quit=90
call :has "%T%\flow.log" "FLOWFAIL=0" "화면 흐름"
call :run clock clock
call :has "%T%\clock.log" "bad=0" "곡 시계"
call :run layers layers
call :has "%T%\layers.log" "LAYEROK" "곡 네 층이 함께 시작"
call :run songs2 songs stage=1 quit=40
call :has "%T%\songs2.log" "SONGSOK" "스테이지마다 다른 곡 (2스테이지 안개 고개)"
call :run songs5 songs stage=4 quit=40
call :has "%T%\songs5.log" "SONGSOK" "스테이지마다 다른 곡 (5스테이지 구름 위 신사)"
call :run debug fixed debugcheck quit=120
call :has "%T%\debug.log" "DEBUGOK" "디버그 모드 (` 키, 12가지)"
call :run volume fixed volume quit=60
call :has "%T%\volume.log" "VOLOK" "곡·효과음 음량 (M·F)"
if not exist "%T%\opvol" mkdir "%T%\opvol"
call :run opvol opvol quit=40 "shots=%T%\opvol"
call :has "%T%\opvol.log" "OPREC" "오프닝 녹음 (크기는 sh에서 ffmpeg로 잼)"
call :run pause pause quit=120
call :has "%T%\pause.log" "REPORT pause" "쉼표"
call :run liveresize pause liveresize quit=150
call :has "%T%\liveresize.log" "LIVEOK" "연주 중 창 크기"
call :run textbox1 fixed textbox stage=0 quit=70
call :has "%T%\textbox1.log" "TEXTOK" "글자 겹침 없음 (1스테이지)"
call :run textbox2 fixed textbox stage=5 quit=60
call :has "%T%\textbox2.log" "TEXTOK" "글자 겹침 없음 (보스)"
mkdir "%T%\cut"
for %%i in (0 1 2 3 4) do (
  if not exist "%T%\up%%i" mkdir "%T%\up%%i"
  call :run up%%i fixed golden toup textbox glass stage=%%i "shots=%T%\up%%i"
  call :has "%T%\up%%i.log" "TEXTOK" "강화 화면 글자 겹침 없음 (스테이지 %%i 끝)"
)
call :run fall2 fixed fallcheck glass stage=2 quit=280
call :has "%T%\fall2.log" "FALLOK" "보스 쓰러짐 (여왕)"
call :run fall5 fixed fallcheck glass stage=5 quit=280
call :has "%T%\fall5.log" "FALLOK" "보스 쓰러짐 (음양사)"
call :run fallx fixed fallcheck qtefail glass stage=2 quit=280
call :has "%T%\fallx.log" "FALLOK" "발도 QTE 실패하면 그냥 쓰러짐"
call :run fallp fixed fallcheck qtepause glass stage=2 quit=280
call :has "%T%\fallp.log" "QTEPAUSEOK" "발도 중 쉼표(ESC·포커스 잃음)"
call :run fallt fixed fallcheck qtetouch glass stage=2 quit=280
call :has "%T%\fallt.log" "FALLOK" "발도 QTE를 터치 단추로(휴대폰)"
call :run qquit fixed qtequit late glass stage=2 quit=280
call :has "%T%\qquit.log" "QTEQUITOK" "발도 도중 처음 화면으로(Q)"
call :run cutshot fixed cutshot "shots=%T%\cut"
call :has "%T%\cutshot.log" "CUTOK" "컷인 그림 8장"
call :run focus focus quit=60
call :has "%T%\focus.log" "paused=true" "포커스 잃으면 쉼표"
call :run touch touch touchpause quit=200
call :has "%T%\touch.log" "TOUCHOK" "터치"
call :has "%T%\touch.log" "TPAUSEOK" "터치: 쉼표에서 눌러 계속"
call :run title2 title2 quit=40
call :has "%T%\title2.log" "title2 FLOWFAIL=0" "처음 화면 N/E/C"
call :run book fixed book textbox quit=290
call :has "%T%\book.log" "BOOKOK" "도감 (모든 칸)"
call :has "%T%\book.log" "TEXTOK" "도감 글자 겹침 없음"
call :run hints fixed hints textbox quit=200
call :has "%T%\hints.log" "HINTSOK" "방패·보스 자세 안내"
call :run gtip fixed gtip textbox quit=30
call :has "%T%\gtip.log" "GTIPOK" "처음 화면 G·E·N 설명"
call :run mouse fixed mouse quit=60
call :has "%T%\mouse.log" "MOUSEOK" "처음 화면·쉼표 마우스"
call :run deadtip fixed deadtip textbox quit=60
call :has "%T%\deadtip.log" "DEADTIPOK" "쓰러진 화면 도움말"
rem 화면 없이 빨리(1분 안쪽)
"%G%" --headless --path . --fixed-fps 60 -- bot fixed novice=2 easy textbox nseed=5 stage=2 > "%T%\novice.log" 2>&1
call :has "%T%\novice.log" "NOVICE 2" "처음 하는 사람 흉내"
call :has "%T%\novice.log" "TEXTOK" "처음 하는 사람 화면 글자 겹침"
call :run tbuttons tbuttons quit=40
call :has "%T%\tbuttons.log" "TBOK" "터치 단추 8개"
call :run dare dare quit=110
call :has "%T%\dare.log" "DAREOK" "달의 시험"
call :run winflow winflow glass stage=5 fixed quit=280
call :has "%T%\winflow.log" "WINFLOWOK" "엔딩 → 결과 → 새 판"
call :run keys keys quit=50
call :has "%T%\keys.log" "KEYSOK" "키 입력(한글 입력기 등)"
rem 화면 회귀 그림: 고정 시계로 여섯 가지(1스테이지·마지막 보스·결과·오프닝·처음 화면과 발도와 엔딩·발도 실패)를 찍고 Godot로 기준 그림과 비교
mkdir "%T%\gold"
"%G%" --path . --resolution 1280x720 --audio-driver Dummy -- bot fixed golden "shots=%T%\gold" gp=g ult > "%T%\gold_g.log" 2>&1
"%G%" --path . --resolution 1280x720 --audio-driver Dummy -- bot fixed golden "shots=%T%\gold" gp=b stage=5 > "%T%\gold_b.log" 2>&1
"%G%" --path . --resolution 1280x720 --audio-driver Dummy -- bot fixed golden "shots=%T%\gold" gp=d die easy stage=1 > "%T%\gold_d.log" 2>&1
"%G%" --path . --resolution 1280x720 --audio-driver Dummy -- bot fixed golden "shots=%T%\gold" gp=o goldop > "%T%\gold_o.log" 2>&1
"%G%" --path . --resolution 1280x720 --audio-driver Dummy -- bot fixed golden "shots=%T%\gold" gp=e goldend glass stage=5 > "%T%\gold_e.log" 2>&1
"%G%" --path . --resolution 1280x720 --audio-driver Dummy -- bot fixed golden "shots=%T%\gold" gp=f goldfail qtefail glass stage=2 > "%T%\gold_f.log" 2>&1
"%G%" --headless --path . --script res://tests/golden_cmp.gd -- "%CD%\tests\golden" "%T%\gold" > "%T%\golden.log" 2>&1
call :has "%T%\golden.log" "GOLDEN PASS" "화면 회귀 그림 (그래픽 카드가 달라 픽셀이 조금 다를 수 있음)"
call :run qfall fixed fallcheck glass stage=2 quit=280
call :has "%T%\qfall.log" "FALLOK" "보스 발도 성공 (여왕)"
mkdir "%T%\sync"
call :run sync sync "shots=%T%\sync" quit=90
if exist "%T%\sync\sync_sfx.wav" (echo PASS  효과음 박자 녹음 ^(분석은 python3 tests\sync_analyze.py "%T%\sync" .^)) else (echo FAIL  효과음 박자 녹음 & set /a FAIL+=1)
call :run calib calib quit=60
call :hasr "%T%\calib.log" "cal=+3[5-9] cal=+4[0-5]" "박자 맞추기"
call :run save1 save1 quit=40
call :run save2 save2 quit=40
call :has "%T%\save2.log" "game easy=true guide=false shake=false keyall=true" "저장 유지"
mkdir "%T%\play"
call :run play "shots=%T%\play" quit=120
call :has "%T%\play.log" "" "자동 연주 2분"

if exist "%T%\save_backup.cfg" copy /y "%T%\save_backup.cfg" "%APPDATA%\Godot\app_userdata\달 베는 가락\save.cfg" >nul
echo 실패 %FAIL%   (기록: %T%)
exit /b %FAIL%

:run
rem :run 이름 bot옵션...
set "N=%~1"
shift
"%G%" --path . -- bot %1 %2 %3 %4 %5 %6 %7 %8 > "%T%\%N%.log" 2>&1
exit /b 0

:has
rem :has 로그 찾을글자 이름 — 찾을 글자가 있고 SCRIPT ERROR가 없으면 PASS
findstr /c:"SCRIPT ERROR" "%~1" >nul && (echo FAIL  %~3 - %~1 & set /a FAIL+=1 & exit /b 0)
if "%~2"=="" (echo PASS  %~3 & exit /b 0)
findstr /c:"%~2" "%~1" >nul && (echo PASS  %~3) || (echo FAIL  %~3 - %~1 & set /a FAIL+=1)
exit /b 0

:hasr
rem :hasr 로그 "정규식 정규식…" 이름 — 정규식 가운데 하나라도 맞고 SCRIPT ERROR가 없으면 PASS
findstr /c:"SCRIPT ERROR" "%~1" >nul && (echo FAIL  %~3 - %~1 & set /a FAIL+=1 & exit /b 0)
findstr /r "%~2" "%~1" >nul && (echo PASS  %~3) || (echo FAIL  %~3 - %~1 & set /a FAIL+=1)
exit /b 0

:count
rem :count 로그 찾을글자 개수 이름
findstr /c:"SCRIPT ERROR" "%~1" >nul && (echo FAIL  %~4 - %~1 & set /a FAIL+=1 & exit /b 0)
for /f %%c in ('findstr /c:"%~2" "%~1" ^| find /c /v ""') do set C=%%c
if "%C%"=="%~3" (echo PASS  %~4) else (echo FAIL  %~4 ^(%C%/%~3^) - %~1 & set /a FAIL+=1)
exit /b 0
