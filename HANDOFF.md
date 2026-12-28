# 코드 쪽 자세한 인계 기록 — 달 베는 가락 (CP-Rythme) Godot 판

> **지금 기준은 한 칸 위 `D:\Cluade\Jemini\` 맨 위의 `HANDOFF.md`·`TODO.md`·`DECISIONS.md`다.** 이 글은 게임 코드를 맡았던 Claude 대화가 남긴 자세한 기록이라, 필요한 것을 찾아 읽기만 한다. 두 글이 다르면 맨 위 폴더의 것이 맞다.
> 그 폴더 없이 GitHub의 이 저장소만 받았다면 이 글이 기준이다. 읽는 순서: `GEMINI.md` → 이 글 → `DECISIONS.md` → `TODO.md`. 필요할 때 `CHANGELOG_auto.md`(번호마다 바꾼 것), `TODO_완료.md`, `README.md`

- 마지막으로 고친 때: 2026-12-28 오전 (한국 시간). 브랜치 `auto-work`
- 만든 쪽: Claude(12/8~12/28). 게임 코드를 맡은 대화와 그림(스프라이트)을 맡은 대화가 따로 있었다(11절). 이어받는 쪽: 제미나이(Google Antigravity)

## 0. 이 저장소만 받아서 이어받을 때 (10분)
1. Godot 4.8(표준판) → 가져오기 → `project.godot` → F5. 처음 열 때만 그림·소리 가져오기에 1~2분
2. 시험을 한 번 돌린다(6절). **Windows에서 돌려 본 적은 아직 없다(미확인)** — 실패가 나오면 게임이 아니라 시험 묶음의 Windows 문제일 수 있으니 로그부터 본다
3. `TODO.md`의 '남은 일' 맨 위부터. '확인 필요'는 하지 않고 사용자에게 물어본다. 사용자는 한국어로 답하길 원한다

## 1. 게임 소개
- 이름: **달 베는 가락** (저장소 이름 CP-Rythme). 도트풍 횡스크롤 리듬 액션 로그라이크. 한 줄 요약: "내가 누르는 키가 곧 이 곡의 멜로디가 되고, 그 멜로디가 적을 벤다"
- 주인공: 쿠노이치(검은 높은 포니테일·복면·붉은 눈·흰 사라시·붉은 띠·검은 하카마·카타나). 적 8종은 모두 성인 여성 캐릭터(도깨비, 도깨비불 무녀, 도깨비가면의 무사, 구미호, 삿갓 창잡이, 은발 낭인, 보스 망국의 여왕·음양사)
- 조작: W 바람 · A 얼음 · S 불 · D 번개(칼에 속성) · J 약공 · K 강공(방패 파괴) · L 필살 · SPACE 쳐내기 · ESC 쉼표 · F11 전체 화면. 처음 화면·쉼표에서 M 곡 음량, F 효과음 음량, C 박자 맞추기, V 흔들림·번쩍임 끄기, X 약점 글쇠 늘 보이기(처음 화면만, 12/27 TODO 246), 쉼표에서 V 흔들림·번쩍임과 ← → 박자 5ms씩(TODO 249·250), E 난이도, B 도감(적·컷인·필살기·악구를 골라 봄, TODO 255)
- 규칙: 적의 몸 색 = 약점(1.6배). 악구 26종(첫 키로 속성을 고르면 그 속성 악구만 남는 오른쪽 위 악보 — 몬스터헌터 수렵피리 방식), 판정 ±130ms(벗어나도 콤보는 이어지고 위력만 약해짐), 쳐내기(악보선 아래 전용 줄), 필살기 11종(자유 입력의 특징에 따라 연출이 다름), 6스테이지(보스 2). 스테이지를 깨면 체력 회복 + 비결 3택, 달의 시험·밤의 깊이. **Godot판에 없는 것**: 콤보로 쓰는 기세 기술(Q·E·R)·질주 단계·수련(영구 강화) — 12/9~10의 JS판에 있었지만, 사용자가 12/23에 고른 초기 판(`달베는가락.html`)을 기준으로 옮겨서 빠짐. 수련은 사용자가 원한다고 한 적이 있어 TODO '확인 필요' 16. 보스는 체력을 다 깎으면 박자에 맞춰 키 4개를 누르는 '발도 QTE'(성공하면 거합 발도로 마무리, 실패하면 그냥 쓰러짐). 오프닝 38초·엔딩 25초(자막 없음)
- 내력: 12/8~12/23 HTML/JS 한 파일로 만듦(`달베는가락_쿠노이치_v4.html`이 마지막 기준) → 12/23부터 Godot 4.8로 옮김(규칙·화면·연출·타이밍 그대로, `tests/rules`가 원본 JS 규칙과 같은지 대조) → 12/24 GitHub·웹판 → 12/25~27 자동 작업으로 발도 QTE, 새 곡, 디버그 모드, 그림 교체 등

## 2. 지금 상태 (12/28 저녁)
- 게임은 처음부터 끝까지 된다: 오프닝 → 처음 화면 → 6스테이지(보스 2) → 엔딩 → 결과, 도감, 디버그 모드, 웹·Windows 내보내기
- **어디까지 했는지는 `TODO.md`의 [ ]와 `CHANGELOG_auto.md` 맨 아래 번호가 기준**
- 12/27 밤~12/28 아침에 더한 큰 것: 노래 6곡 새 방식(256), 타격감(257), 도감(255), 처음 하는 유저 점검 세 번(242~252, 259~268, 272~283), **쿠노이치·적의 사이 장과 천천히 칼을 넣는 보스 마무리(269~271)**, 곡의 네 층을 한꺼번에 틀기(274)
- 12/28 저녁에 더한 것: 그림 34·35가·38·39·41(285), **타격감(286부터, 12/29에도 이어 감)** — 넣은 것은 모두 도감 '손맛' 칸에 있고 하나씩 켜고 끈다. 목록은 `scripts/juice.gd`, 차례마다 무엇을 왜 넣었는지는 `docs/게임쥬스.md`
- 들어 있는 그림: 적 v16(꺾이는 몸, 약점 색 4번, 보스 그림 2번) + 방패 코드, 주인공 점 정리판, 거합 v11 + 먹 검격(뒷모습 v15는 12/28부터 쓰지 않음), 쿠노이치 사이 장(`art/hero12.png`)·적 사이 장(`art/foe12_*.png` — 옛 적 시트 여덟 장은 부르지 않고 되돌릴 때를 위해 남겨 둠), 무대 소품 v3, 필살기 배경 v3, 악구 연출 v2, 카드 그림, 제목 로고 가, 악보 줄, 이름 붓글씨 나, 엔딩 그림 가, 표와 막대, 고침 2~11. 번호와 꾸러미의 짝은 `CHANGELOG_auto.md` 127~210
- 소리: 스테이지마다 다른 곡 6개 × 층 4개(12/27 밤에 새 방식으로 다시 만듦 — 템포·화음·가락은 그대로, `docs/음악_참고분석.md`), 오프닝·엔딩, 효과음 499개(12/28 저녁에 맞은 소리·방패·쳐내기 높이·결과 정산 스무 개를 더하고 음표 144개에서 '탁'을 떼어 냄)
- 웹판 https://msmb6.github.io/CP-Rythme/ 은 `main`과 같다. 12/28 16:41 "깃허브에 물어보지말고 계속올려"부터 작업 하나가 끝나고 시험이 통과할 때마다 바로 올린다(7절). 디버그는 주소 뒤 `?debug`
- 시험: 마지막 전체 시험 결과는 이 문서 맨 아래

## 3. 폴더와 파일
### `D:\Cluade\Jemini\` (인계 폴더 — 여기서 이어서 작업)
맨 위 `HANDOFF.md` 3절의 표가 기준이다. 요약: `game\`(이 저장소를 푼 것), `sprites\`(그림 후보·넣는 스크립트·그림 쪽 문서와 원본 묶음), `comfyui\`(워크플로와 모델 목록), `restore\`(넘겨받은 그대로의 게임과 git 기록), 사용자용 안내 `하는방법.html` → `달베는가락_하는방법.html`. 같은 폴더의 `문서만\`, `사용방법.html`, `첫_메시지.txt`, `1_…bat`, `2_…bat`, `desert-in-dessert\`는 다른 게임의 것

### `D:\Cluade\CP-Rythme\` (지난 자료 — 찾아볼 때만. 고치거나 지우지 않음)
| 이름 | 내용 |
|---|---|
| `HANDOFF.md` `DECISIONS.md` `TODO.md` `TODO_완료.md` `CHANGELOG_auto.md` `START_PROMPT.md` | 12/28 아침까지 쓰던 문서. 앞으로는 `D:\Cluade\Jemini\` 맨 위의 것을 고친다 |
| `인계_달베는가락_20261229\` | Jemini 폴더를 만들기 전에 모으던 인계 폴더. `game\`은 일부만 들어 있어 **쓰지 않는다**(`인계_판.txt`에 적음) |
| `인계_달베는가락_20261229\클라우드_사본\` | 클라우드 작업 공간에만 있던 파일(12/27 14:50, zip·bundle 조각 28개 448MB): 원본 HTML/JS판의 git 기록(bundle 6조각, 브랜치 kunoichi·master·cyberpunk)·작업 폴더(src·tools·assets·work)·시험 화면, Godot로 옮길 때 쓴 원본 그림, 처음 소리 녹음 작업 폴더, 실험 그림·영상, 공부용으로 받은 남의 저장소, 보여 주려고 만든 출력물. 무엇이 어디서 왔는지·옮기지 않은 것과 이유·되살리는 법은 `목록.md` |
| `sprites_auto\` | 스프라이트 대화의 결과물과 **그쪽 인계 문서**(`sprites_auto\HANDOFF.md` 등, `인계_원본\`). 꾸러미 폴더마다 `README.md`와 넣는 스크립트, `한번에_넣기\넣기.py`(번호로 넣기·되돌리기), 그쪽 `TODO.md`·`CHANGELOG_auto.md`(스프라이트 대화의 것 — 이 문서들과 다름) |
| `backup_*` | 백업. **고치거나 덮어쓰지 않는다**. 아래 표 |
| `달베는가락_godot_v2~v18_*.zip`, `*_TODO.md`, `*_CHANGELOG_auto.md`, `*_기록*.bundle`, `풀기_순서.txt`, `달베는가락_godot.zip` | 지난 전달본(기록). 기준이 아님 |
| `katana_zero\` | 사용자가 넣어 둔 참고 음악. 분석만 했다 — **게임·git·웹판에 넣지 않는다**(남의 곡) |
| `새곡_미리듣기\`, `고르기\`, `*.mp4`, `발도_모션_요청.txt` | 사용자에게 보여 준 미리듣기·고르기 그림·영상, 스프라이트 대화에 보낸 요청 |
| `달베는가락.html` | JS 시절 초기판(사용자가 '가장 이상적'이라 한 판 — 손맛 기준) |
| `달베는가락_쿠노이치_v4.html` | **Godot판이 옮긴 원본**(규칙·화면·타이밍의 기준). v2·v3·그냥·복사본은 이전판 |
| `game*.html`, `game_kunoichi*.html`, `build_hero*.py`, `kunoichi_hero_v*.png`, `s8101_native.png`, `source.zip`, `DESIGN.md`, `README.md`, `CREDITS.md` | JS 시절 파일(12/8~12/23). `README.md`·`CREDITS.md`·`DESIGN.md`는 JS판의 것 |
| `kunoichi_sprite\` | 주인공 스프라이트 기준(README.md·kunoichi.json, v7 규칙) |
| `Martial Hero.zip`, `Warrior-V1.3.zip` | itch.io 에셋(원본 hero 동작의 출처, CREDITS 참고) |

백업(모두 수정 금지)
| 폴더 | 무엇 |
|---|---|
| `backup_인계전_20261227_1334\` | **게임 대화가 인계 직전에 만든 것**: auto-work 8500ba6(기록 146, 218번까지). 코드그림 zip + 소리 zip + git 기록 네 조각 + `되살리는_법.txt` + `확인_결과.txt`(풀어서 실행 확인함, PC 사본 해시 같음) |
| `backup_인계전_20261227_1333\` | 스프라이트 대화가 만든 것: 게임 02b7a6d(기록 145) + 게임 기록 + 스프라이트 작업 기록(sprites-auto 78522aa) |
| `backup_품질전_20261226_0436\` | 품질 올리기(새 곡·디버그·그림 교체) 전 |
| `backup_시작전_20261225_2030\` | 2차 자동 작업 전(기록 74, 7bc4bc9) |
| `backup_v14전_20261224_1641\`, `backup_그림교체전_20261224_1145\`, `backup_시작전_20261224_0955\`, `backup_시작전_20261223_2229\` | 그 전 단계들(1차 자동 작업 전 = 2229) |

### 게임 저장소 (`D:\Cluade\Jemini\game\` = git `auto-work`)
| 경로 | 내용 |
|---|---|
| `project.godot`, `main.tscn` | Godot 4.8 프로젝트(GL Compatibility, 화면 960×540 기준·창 1280×720) |
| `scripts/core.gd` | 규칙(악구·판정·적·스테이지·강화·필살기 판정). 원본 JS `CORE`와 같게 유지 — 바꾸면 `tests/rules` 대조가 깨진다 |
| `scripts/main.gd` | 흐름·세계·입력·발도 QTE(qte/fin/space_cut). `ui.gd`를 이어받음. 스프라이트 바꾸기 스크립트가 직접 고치는 파일 |
| `scripts/ui.gd` | MAN 표(시트 칸), 저장, 그리기 도구, 악보, HUD, 컷인, 강화·결과·QTE 화면 |
| `scripts/hero12.gd` · `foe12.gd` | 쿠노이치·적의 사이 장(12/28 사용자가 스프라이트 대화에서 시킨 것). main.gd가 정한 동작 이름을 받아 **박에 맞는 장**을 고르기만 한다. 그림 `art/hero12.png`·`art/foe12_*.png`, 다시 만들기는 `sprites_auto\쿠노이치_12원칙_v1\rebuild`·`적_12원칙_v1\rebuild` |
| `scripts/book.gd` | 도감(처음 화면 B): 적·컷인·필살기·악구·읽는 법·손맛 |
| `scripts/juice.gd` | **손맛 목록**(12/28): 타격감을 위해 넣은 것 모두의 이름·설명·배운 것. 넣은 자리마다 `Juice.on("이름표")`로 켜고 끈다. 도감 손맛 칸이 이 목록을 그대로 보여 준다. 배운 것·출처·값·넣지 않은 것은 `docs/게임쥬스.md` |
| `scripts/sound.gd` · `ultfx.gd` · `opening.gd` · `gfx.gd` · `debug.gd` | 소리·곡 시계·음량 / 필살기 연출 / 오프닝·엔딩 / 캔버스 2D 흉내 층 / 디버그 모드 |
| `art/` | 그림(시트·배경·컷인·효과). `*.bak_*`는 스프라이트 스크립트가 남긴 이전 그림(git에는 안 올림) |
| `audio/music`, `audio/sfx` | 미리 녹음한 곡(층 4개씩)과 효과음 |
| `shaders/` · `font/` · `licenses/` · `web/` | 셰이더 / Galmuri 글꼴(OFL) / Godot 라이선스 / 웹 미리보기 그림 |
| `tests/` | 시험 봇(`testbot.gd`, 모드 설명은 README), 회귀 그림 44장(`golden/`), 규칙 대조(`rules/`), 시트 검사(`sprites/`), 웹 시험(js) |
| `tools/` | `fast_test.py`(창 없는 빠른 시험, 2분), `test_all.sh`·`test_all.bat`(창을 띄우는 시험 묶음), `render.js`(소리 다시 만들기, `package.json`), `add_glyphs.py`(글꼴에 글자 더하기), `boss_preview.sh`(보스 마무리 영상), `make_trail_colors.py`, `auto/rec.py`(할 일 기록), `auto/sprite_install.sh` |
| `.github/workflows/deploy-web.yml` | main에 push하면 웹 내보내기 → GitHub Pages(그 전에 보스 마무리 시험) |
| `export_presets.cfg` | 내보내기 설정: "Windows Desktop"(build/windows/DalBeneunGarak.exe), "Web"(build/web/index.html) |
| `GEMINI.md` `HANDOFF.md` `DECISIONS.md` `TODO.md` `TODO_완료.md` `CHANGELOG_auto.md` `START_PROMPT.md` `README.md` `CREDITS.md` | 문서(코드 쪽 자세한 기록. 기준은 한 칸 위 폴더의 것) |
| `docs/` | 점검 근거 그림, 도감 그림, 음악 분석, 지난 자동 작업 기록(`지난기록_자동작업.md`) |

### GitHub (사용자 계정 msmb6)
- `msmb6/CP-Rythme`: `main`(웹판에 올라간 것) · `auto-work`(작업 브랜치, 최신). Pages: https://msmb6.github.io/CP-Rythme/

## 4. 기준이 되는 최신 파일
- **게임**: 이 폴더(`D:\Cluade\Jemini\game`) = 인계할 때의 git `auto-work` 맨 끝. git으로 이어 가면 그다음부터는 git이 기준
- 원본 규칙·화면의 기준: `D:\Cluade\CP-Rythme\달베는가락_쿠노이치_v4.html`(Godot판의 `tests/rules/core_src.js`가 그 규칙 코드). 손맛의 기준: `달베는가락.html`(사용자가 '가장 이상적'이라 한 초기 판)
- 주인공 그림 규칙: `D:\Cluade\CP-Rythme\kunoichi_sprite\README.md`(v7) + 12/28의 사이 장(`scripts/hero12.gd` 머리말, `DECISIONS.md`)
- 그림의 최신 꾸러미: `D:\Cluade\CP-Rythme\sprites_auto\`(무엇이 게임에 들었는지는 2절과 `DECISIONS.md`)

## 5. 실행
- Godot **4.8 stable 표준판**(.NET판 아님). 받는 곳: https://godotengine.org/download/archive/4.8-stable/ (또는 github.com/godotengine/godot/releases 의 4.8-stable)
- 프로젝트 관리자 → 가져오기 → `project.godot` → F5. 명령으로는 `godot --path <폴더>`
- 디버그 모드: ` 키(숫자 1 왼쪽). 편집기에서 실행했을 때, 내보낸 실행 파일 뒤 `-- debug`, 웹 주소 뒤 `?debug`에서만 켜진다. 1~6 스테이지, N 웨이브 넘김, B 보스 체력 1(곧 발도 QTE), I 무적, U 필살 게이지
- 자동 연주(시험 봇): `godot --path . -- bot [모드…]` — 모드 목록은 README '시험용 자동 연주'와 `tests/bot_modes_check.py`
- 저장 파일: Godot 사용자 폴더의 `save.cfg`(README '저장 파일')
- git으로 잇기: 한 칸 위 `HANDOFF.md` 8절. 저장소만 새로 받으려면 `git clone -b auto-work https://github.com/msmb6/CP-Rythme.git`(처음 push할 때 사용자의 GitHub 로그인 창이 뜬다. 커밋은 로그인 없이 할 수 있다)

## 6. 시험
- **빨리: `python tools/fast_test.py [godot 콘솔판]`** — 창도 소리도 없이 3~4분에 51가지. 파이썬만 있으면 되고(node·Pillow·NumPy·fontTools가 있으면 규칙 대조와 그림·글꼴 검사도), 사용자의 저장 파일을 건드리지 않는다. 고칠 때마다 이것부터(12/28 만듦)
- 아래의 창을 띄우는 묶음은 픽셀 비교, 실제 소리 장치, 내보내기까지 본다. `test_all.bat`은 창을 마흔 번 넘게 열었다 닫고 소리도 나며 40분 넘게 걸리니(리눅스에서 잰 시간) 사용자가 PC를 쓰지 않을 때 돌린다. 도중에 끊으면 시험 값이 저장 파일에 남을 수 있다 → `%TEMP%\cp_test_*\save_backup.cfg`를 저장 파일 자리로 되돌린다
- 회귀 그림(`tests/golden/`)은 리눅스의 소프트웨어 GPU로 찍었다. 다른 그래픽 카드에서는 고치지 않았는데도 '다름'이 나올 수 있다(미확인). 그러면 고치기 전에 그 PC에서 새로 찍어 기준으로 삼는다
- 전체: `sh tools/test_all.sh <godot>`(약 46분) / 빠른 모드 `--quick`(약 13분: 규칙 대조·회귀 그림·악구 26·필살기 11·흐름·시계·스테이지 곡·디버그·음량·오프닝 음량·보스 발도). Windows `tools\test_all.bat "<godot exe>"`(Godot만으로 되는 시험, 규칙 대조는 node·python이 있어야 해서 sh 쪽에서). 결과 줄이 `PASS`/`FAIL`, 마지막에 실패 수
- 회귀 그림: `sh tests/golden_check.sh <godot>` — 44장(새로 찍기는 뒤에 `update`. 8분쯤 걸리고 창이 여섯 번 뜬다. `sh`는 Git Bash의 것). 느린 컴퓨터에서 장이 '없음'으로 나오면 `CP_TIMEOUT=900 sh tests/golden_check.sh <godot>`(한 묶음 제한 시간 초, 기본 300). 그림을 일부러 바꾸면 '다름'으로 나온 장을 눈으로 확인한 뒤 결과 폴더(`/tmp/cp_golden_*` 중 최신)의 그림을 `tests/golden/`에 복사해 새 기준으로
- 그림(스프라이트)을 넣은 뒤에는 꼭: 가져오기 오류 0, 해당 화면 시험(악구 `fx` — `quit`을 붙이지 않아야 26개를 다 돈다, 필살기 `ultfx fixed`, 보스 `fixed fallcheck glass stage=2`, 강화 화면 `fixed golden toup textbox glass stage=N`), 회귀 그림 새로
- 웹: 내보낸 웹판을 로컬 서버로 띄워 `tests/web_check.js`, `tests/web_perf.js`, 웹판 보스 발도 `PW=<playwright 폴더> CHROME=<chrome> sh tests/web_bot.sh <godot>`
  - 12/28 04:3x에 잰 값(소프트웨어 GPU, 이 값과 견줄 것): 내려받기 pck 32.5MB(gzip 29.9MB)·wasm 9.6MB(gzip), 로딩 화면 사라짐 3.0초, 프레임 평균 37ms·상위 5% 50ms, wasm 메모리 115MB에서 3분 동안 늘지 않음. 묶음 안: 효과음 13.9MB(479개, 겹치는 파일 없음·모두 쓰임)·노래 10.9MB·그림 5.5MB
- GDScript 경고 0: `sh tests/warn_check.sh <godot>`

## 7. 빌드·배포
- 내보내기 템플릿 4.8.stable이 있어야 한다(Godot 편집기 → 편집기 → 내보내기 템플릿 관리)
- Windows: `godot --headless --path . --export-release "Windows Desktop" build/windows/DalBeneunGarak.exe` → exe 하나에 pck가 들어감. 묶음 안 목록 `python3 tests/pck_list.py <exe> --check`
- 웹판의 소리: Godot는 웹에서 버스 효과(필터·압축기)를 쓰지 못한다(Sample 방식). 그래서 `export_presets.cfg` 의 `html/head_include` 맨 앞에 넣은 스크립트가 같은 값의 브라우저 필터와 압축기를 끼운다(TODO 297). `sound.gd` 의 `_buses` 값을 바꾸면 거기도 같이 바꾸고, `node tests/web_audio.js <주소>` 로 잰다. 재생 방식을 Stream으로 바꾸면 효과는 듣지만 웹에서 늦고 끊길 수 있어 쓰지 않았다
- 웹판의 박자(TODO 303): 엔진이 알려 주는 재생 위치를 쓰지 않고 브라우저의 소리 시계로 곡 시각을 잰다. 곡의 네 층은 같은 순간에 켜고, 친 소리는 울릴 시각을 브라우저에 맡긴다(`sound.gd` 의 `web…`, `export_presets.cfg` 의 `cpNow`·`cpAt`·`cpWhen`·`cpLat`). 키를 누른 때도 브라우저가 적어 둔 것을 쓴다(`cpAge`, TODO 307): 화면을 그리느라 바쁘면 게임에는 키가 늦게 전해져서, 느린 브라우저에서는 평균 12ms, 많으면 36ms 늦게 친 것으로 쳤다. 재는 법은 `tests/web_sync.js`·`web_sync.py`. 고치기 전에는 새 곡이 처음 나올 때마다 게임이 아는 박이 귀에 들리는 곡보다 0.2~0.7초 늦고 층끼리도 어긋났다. `sh tests/web_bot.sh <godot>` 의 `WEBSYNC` 줄이 잰다(예약한 소리 오차, 곡 시계, 판정 시계)
- 웹: `godot --headless --path . --export-release "Web" build/web/index.html`
- **웹판 배포 = main 브랜치에 push**(GitHub Actions `deploy-web.yml`이 가져오기 → 보스 발도 성공·실패 시험 → 웹 내보내기 → Pages). **작업 하나가 끝나고 빠른 시험이 실패 0이면 묻지 않고 올린다**(12/28 16:41 "깃허브에 물어보지말고 계속올려"). 하는 법: `git checkout main && git merge auto-work && git push origin main`, 2~3분 뒤 https://msmb6.github.io/CP-Rythme/ 에서 확인(안 바뀌면 https://github.com/msmb6/CP-Rythme/actions). 올린 뒤 무엇이 바뀌었는지 사용자에게 알린다

## 8. 필요한 프로그램과 버전 (Claude의 리눅스 작업 공간에서 실제로 쓴 것)
| 프로그램 | 버전 | 쓰는 곳 |
|---|---|---|
| Godot | 4.8 stable official (6b1d9928d), 내보내기 템플릿 4.8.stable | 게임, 시험, 내보내기 |
| Python | 3.13 + Pillow 13.0, numpy 2.5, scipy 1.18 | 시험 도구, 스프라이트 넣는 스크립트(`python -I`로 실행), 글꼴 도구 |
| Node.js | 22 + node-web-audio-api ^2.3(`tools/package.json`) | 소리 다시 만들기(`tools/render.js`), 규칙 대조(`tests/rules`) |
| playwright + Google Chrome | (작업 공간 것: /opt/npm-tools/node_modules/playwright, /usr/bin/google-chrome) | 웹판 시험 |
| ffmpeg | 6.1 | 소리 만들기, 영상, 오프닝 음량 시험 |
| git | 2.43 | 기록 |
| xvfb-run | — | 리눅스에서 화면 없이 시험 |
Windows에서 같은 버전으로 돌려 본 적은 없다(미확인). 버전이 달라도 Godot만 4.8이면 게임은 열릴 것으로 본다(미확인)

## 9. 알려진 버그·한계
- 발도 QTE: 화면 제목 '발도'가 악구 '발도(K K)'와 같은 이름이고 QTE 키에 K가 없어 K를 누르면 실패한다(확인 필요 2)
- 효과음은 매번 똑같이 들린다(미리 녹음해서. 원본은 칠 때마다 조금씩 달랐음 — 확인 필요 8)
- 박자 보정 한계 ±0.2초 — 블루투스 이어폰 지연이 더 크면 못 맞춘다(확인 필요 9)
- 성능: 보스·필살기 장면의 한 프레임 준비 시간 최댓값이 6~13ms로 튄다(평균 1.3~1.9ms, 측정마다 다름). 큰 그림을 미리 그려 두는 방법은 효과가 없어 되돌림. 웹판은 GPU 없는 시험 환경(swiftshader)에서 프레임 평균 58~59ms — 실제 PC 브라우저에서는 측정하지 않음(미확인)
- 엔진 소리 스레드: 화면 없이 아주 빨리 돌리는 시험(`--headless --fixed-fps 60`, 처음 하는 사람 봇)에서 100판쯤에 한 번 signal 11로 죽은 적이 있다(12/28 05시, 한 번). 보통 빠르기로 돌린 시험에서는 본 적이 없다. 다시 쓰는 재생기를 바꾸는 부분을 `AudioServer.lock()`으로 감쌌지만(TODO 274) 그 뒤 다시 나는지는 충분히 재지 않음(미확인)
- 메모리: 같은 장면에서 115~151MB 사이를 오르내린다(30분 연주에서 늘지는 않음)
- 모바일(휴대폰·세로 화면): 터치 단추는 있지만 화면 배치 등은 하지 않음(사용자가 말할 때까지)
- 스프라이트 바꾸기 스크립트는 main.gd·ui.gd·ultfx.gd의 특정 글을 찾아 고친다. 그 근처 코드를 고치면 '자리를 못 찾음'으로 아무것도 안 바꾸고 멈춘다 — 그때는 스프라이트 대화가 스크립트를 다시 내거나 손으로 맞춘다
- Windows 실제 기기에서 내보낸 exe를 돌려 본 기록은 없다(미확인). 클라우드에서 내보내기와 묶음 내용 검사는 통과

## 10. 다음에 할 일 (자세한 것은 TODO.md)
1. `TODO.md`의 '남은 일' 맨 위부터(처음 것은 Windows에서 게임과 시험을 돌려 보는 일)
2. 12/28 16:41에 답을 받은 것: 웹판은 묻지 않고 계속 올리기, 그림 후보 다섯은 넣기(넣음), 영구 강화(수련)는 보류. 남은 물음은 `TODO.md` '확인 필요'
3. 새 일감이 없으면: 처음 하는 사람의 눈으로 게임을 끝까지 해 보고, 근거(화면·시험 결과)가 있는 개선점을 `TODO.md`에 더한다

## 11. 그림(스프라이트) 쪽
- 그림은 다른 대화가 맡아 `D:\Cluade\CP-Rythme\sprites_auto\`에 번호 꾸러미로 만들었다. 그 인계 문서는 `sprites_auto\HANDOFF.md`·`DECISIONS.md`·`TODO.md`·`START_PROMPT.md`(사본: `D:\Cluade\Jemini\sprites\문서\`). 꾸러미마다 `README.md`와 넣는 스크립트, `한번에_넣기\넣기.py`(번호로 넣기)가 있다
- 1~56번이 모두 게임에 들어 있다(고르지 않은 안 제외, 35는 가). 1~48번은 꾸러미로 넣었고, 34·35가·38·39·41은 12/28 16:41 "올려"로 넣음 — 고르기 그림 `sprites_auto\한번에_넣기\고르기_한장_2.png`. **49~56번은 꾸러미가 없다**: 12/29에 화면에서 잘못 보이던 것을 게임 코드에서 바로 고친 것이라 `CHANGELOG_auto.md` 233~237·240~242번의 커밋이 전부다
- 넣는 법: `python -I <꾸러미 스크립트> <game 폴더>` → `godot --headless --path <game 폴더> --import` → 해당 시험 → 회귀 그림 → 커밋. 스크립트가 "자리를 찾지 못함"이라고 멈추면 그 근처 코드가 바뀐 것이라 손으로 맞춘다
- 되돌리기: 13절의 방법
- 규칙(사용자 12/26): 지금 디자인을 다듬은 것·고친 것은 넣고 알린다. 새 디자인·고르기 후보는 먼저 묻는다
- 44번(쿠노이치 사이 장)을 다시 넣으면 `hero12.gd`의 흙먼지 두 줄(`m.puff`)이 되살아난다 — 다시 뺀다("이펙트는 더 얹지 마")

## 12. 자동 작업은 끝났다
Claude가 스스로 일하던 규칙과 예약(12/27 13:26~12/28 07:04)은 사용자 말로 모두 끝났다. 앞으로는 사용자가 시키는 것만 한다. 그때 규칙과 날마다의 기록은 `docs/지난기록_자동작업.md`(찾아볼 때만)

## 13. 되돌리기
- 항목 하나(`CHANGELOG_auto.md`의 번호): 그 줄의 커밋을 되돌린다. `git revert`는 기록 문서(TODO·CHANGELOG)에서 부딪히니, 문서와 회귀 그림은 두고 코드·그림만 되돌리는 아래 방법을 쓴다. PowerShell에서 `git diff … | git apply …`로 바로 잇지 않는다(그림과 한글이 깨진다)
  ```
  git status                      (깨끗해야 한다. 고친 것이 있으면 먼저 커밋)
  git diff --binary --output=..\back.diff <커밋>~1 <커밋> -- . ":!*.md" ":!tests/golden"
  git apply -R --3way --index ..\back.diff
  ```
  끝나면 `--import` → 시험 → 커밋. `with conflicts`가 나오면 뒤에 고친 것과 같은 줄이라 `<<<<<<<` 자리를 손으로 고친다
  - 12/28에 하나씩 되돌리고 `tools/fast_test.py`까지 돌려 본 결과: 197·198·199·204(205와 한 커밋)·206·208·209·210번은 깨끗이 빠지고 실패 0. 203번은 '곡 네 층이 함께 시작'이, 207번은 '처음 하는 사람 흉내 두 판'이 실패로 바뀐다(되돌린 것을 시험하던 항목이라 맞는 실패). 180·182·184~187·189·200·202번은 손으로 고칠 곳이 있다. 나머지 최근 번호는 문서만 바꾼 것
- 스프라이트 꾸러미 하나: 그 꾸러미 스크립트 뒤에 `되돌리기`(넣은 부분만, `*.bak_*` 필요) 또는 위의 git 방법
- 사용자가 "N번만 되돌려"라고 하면: 지금 상태를 먼저 백업(커밋, 또는 `D:\Cluade\Jemini\backup\날짜_시각\`에 복사)한 뒤 되돌린다. 그림 번호(`넣기.py`의 번호)와 헷갈리지 않게 어느 쪽인지 확인한다
- 단계 통째로: 커밋 번호로 간다(git 태그 이름은 GitHub에 없고 `restore\`의 git 기록에만 있다) — 사이 장 넣기 전 `f9c4bd1`, 스프라이트 후보 넣기 전 `02b7a6d`, 품질 올리기 전 `e1f1e44`, 2차 자동 작업 전 `7bc4bc9`, 인계 직전 `8500ba6`. 통째로 되돌리기는 먼저 사용자에게 묻고, `git reset` 대신 `git switch -c 되돌린판 <커밋>`으로 새 가지에서 보여 준다. 또는 PC의 backup 폴더(3절)

## 마지막 시험 결과
12월 28일 저녁(20:10), 리눅스 작업 공간. 맨 위 두 줄이 지금 판의 것이고 그 아래는 아침 판(`6c3da52`)의 것
- 창 없는 시험 `tools/fast_test.py`: 51가지 모두 통과(12/29 08:49), 4분쯤. 회귀 그림 44장도 같은 판으로 견줌(08:57. 달라진 것은 피해 숫자의 자리를 옮긴 b0400·b1300·b2200 석 장뿐이라 새로 찍음). 그 밖에 아무 키나 마구 누르는 시험을 씨앗 50개로(게임 시간 2시간 40분) 돌려 오류와 어긋남 0
- 웹판(크롬, 진짜 소리. 7차까지 넣은 19:20의 판으로 봄): 여왕 발도 성공·실패와 디버그, 쓰러질 때 곡이 늘어지다 멎고 새 판의 곡 시계가 맞는지, 쉼표 뒤 셋째 셈에서 다음 박까지 0.539초(한 박 0.536초), 쉼터가 베여 열림. 오류 0. 기준 그림 44장은 이 판으로 새로 찍음
- 빠른 시험 `test_all.sh --quick`: 20가지 모두 통과, 실패 0(회귀 그림 43장 포함. 그 뒤 `d2500.png` 한 장을 더해 44장)
- 웹판 시험 `tests/web_bot.sh`(크롬): 여왕 발도 성공·실패, `?debug` 있을 때·없을 때 모두 통과(WEBBOTOK)
- 전체 시험 `test_all.sh`(12/28 07시, `7203542`): 55가지 가운데 통과 52, 건너뜀 1(소리 장치 없음), 실패 2. 실패 둘은 게임 잘못이 아니라 시험의 문제였고 고쳤다(저장 시험이 앞 시험의 설정에 영향받던 것, 웹판 시험이 git 없는 폴더에서 멈추던 것)
- Windows에서는 아무것도 돌려 보지 못했다(미확인)
