# CHANGELOG_auto — 자동 작업 기록

- 시작 전 백업: `D:\Cluade\CP-Rythme\backup_시작전_20261223_2229\` (v4 HTML + Godot zip). 수정 금지
- 작업용 저장소: 이 폴더의 git, 브랜치 `auto-work`. 기준 커밋 `44e944a` (main)
- 전체를 시작 전으로 되돌리기: `git checkout auto-work && git reset --hard 44e944a` 또는 백업 zip을 그대로 쓰기
- 한 항목만 되돌리기: 그 항목의 커밋을 `git revert <커밋>`

| 번호 | TODO | 바꾼 내용 | 바꾼 파일 | 커밋 | 되돌리는 법 |
|---|---|---|---|---|---|
| 1 | 1·2·3·7·8·28·29 | 원본 JS 규칙(`CORE.Game`)과 `core.gd`를 같은 난수·같은 입력으로 돌려 비교하는 시험 추가. 9개 시나리오(전체 판, 쉬움, 깊이2+달의 시험, 엉성한 연주, 비결 10개, 필살기 11종, 두 보스, 자유 연주) 이벤트 11,000여 개 일치, readUlt 1000가지 일치. 맞추려고 `core.gd`에 난수 주입과 JS와 같은 안정 정렬을 넣었다. 비결이 모두 바닥났을 때 원본은 빈 카드가 나오는데(화면이 멈춤) 그때만 '질긴 삿갓'을 준다 | `scripts/core.gd`, `tests/rules/*` | 49d722c | `git revert 49d722c` |
| 2 | 4·5·6·17 | 시험용 자동 연주를 main.gd에서 떼어 `tests/testbot.gd`로 옮김(main.gd는 bot 인자가 있을 때만 붙인다). 악구 26개 마무리(`fx`)·필살기 11종(`ultfx`)을 차례로 강제하는 시험을 추가해 모두 오류 0으로 화면 확인. 시트 프레임 검사(`tests/sprites/check_frames.py`) 386칸 문제 0 | `scripts/main.gd`, `tests/testbot.gd`, `tests/sprites/check_frames.py`, README.md | e93e672 | `git revert e93e672` |
| 3 | 9 | 효과음 박자 측정 시험(`bot sync` + `tests/sync_analyze.py`): 곡 층과 효과음 버스를 함께 녹음해 원본 층 파일과 상호상관으로 맞춘 뒤 오차를 잰다. 효과음 지연을 '지금'이 아니라 '다음에 섞일 소리 덩어리의 시작 위치' 기준으로 계산하게 바꿔 오차를 평균 -8.4ms·최대 13.4ms에서 평균 -4.8ms·최대 5.3ms로 줄였다(PulseAudio 측정). Dummy 오디오 장치에서는 측정이 의미 없다 | `scripts/sound.gd`, `tests/testbot.gd`, `tests/sync_analyze.py` | f063d64 | `git revert f063d64` |
| 4 | 10·11·12·13 | 시험 추가: 곡 층 16개 루프 이음매·길이 비(`tests/loop_check.py`, 튐 0, 1:1:2:2. fire만 긴 층이 1샘플 짧아 31초에 1샘플 밀림), 곡 전환 20회 곡 시계 점프 0(`bot clock`), 쉼표 전후 판정 오차 4.7→4.8ms(`bot pause`), 포커스 잃으면 쉼표(`bot focus`). 끝낼 때 Gfx 풀의 캔버스 항목을 해제해 RID 누수 경고 제거 | `scripts/gfx.gd`, `scripts/main.gd`, `tests/testbot.gd`, `tests/loop_check.py` | 56c8c56 | `git revert 56c8c56` |
| 5 | 14·16 | 박자 맞추기(C) 시험: 박보다 40ms 늦은 입력 16개 → 보정값 +40.0ms(`bot calib`, 끝나면 보정값을 0으로 되돌림). 모든 GDScript 경고를 오류로 올린 사본에서 검사해 정리하고 project.godot의 경고 끄기 설정을 지웠다(삼항의 형 불일치, Node.name 가림, 같은 이름 지역 변수 재선언, CanvasItem.hide 가림 등). 규칙 대조·연출 시험 다시 통과 | `project.godot`, `scripts/core.gd`, `scripts/main.gd`, `scripts/sound.gd`, `tests/*` | f739457 | `git revert f739457` |
| 6 | 20·21·24·25·32 | 글꼴 검사(`tests/font_check.py`: 게임 문자열 404자 모두 Galmuri에 있음). 효과음 파일 3개를 뺀 사본으로 실행해 오류 한 줄씩만 남고 진행 확인(코드 변경 없음). 저장 유지 시험(`bot save1` → `bot save2`: 쉬움·추천 음표·흔들림이 다시 켜도 유지). 가상 터치 시험(`bot touch`: 시작, J/K 단추 연주, 쳐내기 단추, 강화 카드). **F11 전체 화면 전환 추가**(설정 `full` 저장, README 조작 줄에 적음) | `scripts/main.gd`, `tests/testbot.gd`, `tests/font_check.py`, README.md | b9f2aab | `git revert b9f2aab` |
| 7 | 26·27 | 흐름 시험(`bot flow`): J 시작, ESC 쉼표, 쉼표에서 R/Q, O 오프닝 다시 보기와 넘기기, 죽은 뒤 결과 화면에서 Q/J — 12가지 모두 맞는 화면으로 간다. 엔딩 → 결과 화면은 앞선 엔딩 시험(`bot glass stage=5`)에서 확인 | `tests/testbot.gd` | 63a6f65 | `git revert 63a6f65` |
| 8 | 23·31 | 창 크기 시험(`bot resize`: 640×360, 1920×1080, 800×1000, 1280×540에서 화면의 'E' 자리를 누르면 정확히 (50,226)으로 들어가 바뀜). 입력 좌표를 `make_input_local`로 바꿔 캔버스 변환이 생겨도 맞게(지금은 결과가 같음). 쓰이지 않는 2D MSAA 설정 제거(호환 렌더러에서 경고만 냄). **내보내기 설정 `export_presets.cfg` 추가**(Windows Desktop, Web; tests·tools·문서 제외). pck 내보내기로 읽히고 실행되는 것 확인. README에 내보내기·시험 방법 | `scripts/main.gd`, `export_presets.cfg`, `.gitignore`, README.md, `tests/testbot.gd` | d87ff91 | `git revert d87ff91` |
| 9 | 15·22 | 30분 연속 자동 연주(`bot soak ult quit=1800`, PulseAudio): 여러 판을 돌며 엔딩까지, 스크립트 오류 0, 불러오기 뒤 메모리 263.5→268.0MB, 효과음 예약 큐 최대 0. 성능 측정 표본 함수(`perf`)도 넣음 | `tests/testbot.gd` | 01aca8f | `git revert 01aca8f` |
| 10 | 18·19 | main.gd에 프레임 준비 시간(`prep_us`) 측정을 넣고 `bot perf`로 재었다: 보스전 평균 1.84ms·최대 6.23ms, 필살기 평균 1.75ms·최대 6.38ms, 캔버스 항목 최대 12, 그리기 호출 최대 176. 기준(8ms) 안이라 최적화는 하지 않았고, 19번(항목 수 절반)은 이미 적어 하지 않음으로 남김 | `scripts/main.gd`, `tests/testbot.gd`, TODO.md | 69e05dd | `git revert 69e05dd` |
