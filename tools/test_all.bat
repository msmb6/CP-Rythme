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
call :run ultfx ultfx "shots=%T%\ultfx"
call :count "%T%\ultfx.log" "ULTOK" 11 "필살기 11종"

call :run flow flow quit=90
call :has "%T%\flow.log" "FLOWFAIL=0" "화면 흐름"
call :run clock clock
call :has "%T%\clock.log" "bad=0" "곡 시계"
call :run pause pause quit=120
call :has "%T%\pause.log" "REPORT pause" "쉼표"
call :run focus focus quit=60
call :has "%T%\focus.log" "paused=true" "포커스 잃으면 쉼표"
call :run touch touch quit=180
call :has "%T%\touch.log" "TOUCHOK" "터치"
mkdir "%T%\sync"
call :run sync sync "shots=%T%\sync" quit=90
if exist "%T%\sync\sync_sfx.wav" (echo PASS  효과음 박자 녹음 ^(분석은 python3 tests\sync_analyze.py "%T%\sync" .^)) else (echo FAIL  효과음 박자 녹음 & set /a FAIL+=1)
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
"%G%" --path . -- bot %1 %2 %3 %4 > "%T%\%N%.log" 2>&1
exit /b 0

:has
rem :has 로그 찾을글자 이름 — 찾을 글자가 있고 SCRIPT ERROR가 없으면 PASS
findstr /c:"SCRIPT ERROR" "%~1" >nul && (echo FAIL  %~3 - %~1 & set /a FAIL+=1 & exit /b 0)
if "%~2"=="" (echo PASS  %~3 & exit /b 0)
findstr /c:"%~2" "%~1" >nul && (echo PASS  %~3) || (echo FAIL  %~3 - %~1 & set /a FAIL+=1)
exit /b 0

:count
rem :count 로그 찾을글자 개수 이름
findstr /c:"SCRIPT ERROR" "%~1" >nul && (echo FAIL  %~4 - %~1 & set /a FAIL+=1 & exit /b 0)
for /f %%c in ('findstr /c:"%~2" "%~1" ^| find /c /v ""') do set C=%%c
if "%C%"=="%~3" (echo PASS  %~4) else (echo FAIL  %~4 ^(%C%/%~3^) - %~1 & set /a FAIL+=1)
exit /b 0
