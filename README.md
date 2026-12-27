# 달 베는 가락 — Godot 판

> **이어받는 사람은 먼저** `HANDOFF.md`(지금 상태·폴더·실행·시험·배포) → `DECISIONS.md`(정해진 방향·금지) → `TODO.md`(남은 일) 순서로 읽으세요. 다른 AI에게는 `START_PROMPT.md`를 그대로 붙여 넣으면 됩니다.

**웹에서 바로 하기: https://msmb6.github.io/CP-Rythme/** (`main`에 올리면 GitHub Actions가 1분쯤 뒤 자동으로 다시 올림)

> **빠른 시작**
> 1. Godot 4.8 → 가져오기 → 이 폴더의 `project.godot` → F5
> 2. W 바람 · A 얼음 · S 불 · D 번개 · J 약공 · K 강공 · L 필살 · SPACE 쳐내기 · ESC 쉼표 · F11 전체 화면
> 3. 시험: Windows `tools\test_all.bat "Godot 실행 파일"` / Linux·mac `sh tools/test_all.sh godot [--quick]`

`달베는가락_쿠노이치_v4.html`을 Godot 4.8로 옮긴 프로젝트입니다. 규칙, 화면 배치, 연출, 타이밍은 원본과 같습니다.

## 여는 법
1. Godot 4.8 이상을 실행합니다. 표준판이면 되고, .NET판은 필요 없습니다.
2. 프로젝트 관리자에서 **가져오기**를 누르고 이 폴더의 `project.godot`를 고릅니다.
3. F5로 실행합니다. 처음 열 때만 Godot가 그림과 소리를 가져오느라(import) 잠깐 걸립니다.
   그 뒤로는 실행해서 첫 화면까지 1초 안쪽, 키를 눌러 곡·효과음을 불러오는 데 0.1~0.4초입니다(시험 환경 측정).

## 조작 (원본과 같음)
W 바람 · A 얼음 · S 불 · D 번개 · J 약공 · K 강공 · L 필살 · SPACE 쳐내기 · ESC 쉼표 · F11 전체 화면(Godot 판에만 있음, 설정 저장)

음량(Godot 판에만 있음, 12/26): 처음 화면과 쉼표 화면에서 M 곡, F 효과음 — 누를 때마다 100 → 75 → 50 → 25 → 0(소리 끔) → 100%. 저장된다. 터치 화면에서는 처음 화면의 음량 줄(왼쪽 곡, 오른쪽 효과음)을 누른다. 오프닝·엔딩 곡은 곡 음량을 따른다. 오프닝 곡은 원본보다 4dB 크게 튼다(원본은 다른 곡보다 4dB쯤 작게 들렸다, 넘치는 봉우리는 -1dBFS 한계기로 잡음).

보스 마무리(Godot 판에만 있음): 보스 체력을 다 깎으면 화면에 키 4개(W·A·S·D·J 가운데 무작위)가 나온다. 터치 화면에서는 아래의 W·A·S·D·J 단추로 누른다. 두 박 뒤부터 한 박에 하나씩 차례로 박자에 맞춰 누르면 발도로 마무리하고 보너스, 틀리거나 놓치면 그냥 쓰러진다(K는 쓰지 않음). 이때도 ESC로 쉼표

## 구조
| 파일 | 내용 | 원본에서 해당하는 부분 |
|---|---|---|
| `scripts/core.gd` | 규칙: 악구, 판정, 적, 스테이지, 강화, 필살기 판정 | `CORE` |
| `scripts/sound.gd` | 곡 층 4개, 효과음, 곡 시계 | `Sound` |
| `scripts/main.gd` | 흐름, 이벤트 처리, 입력, 세계, 배우, 매 프레임 (ui.gd를 이어받음) | 마지막 큰 덩어리 |
| `scripts/ui.gd` | 상태 변수, 저장, 그리기 도구, 악보, 판정 줄, HUD, 컷인, 강화/결과 화면 | 마지막 큰 덩어리 |
| `scripts/ultfx.gd` | 필살기 연출 | `ULTFX` |
| `scripts/opening.gd` | 오프닝과 엔딩 그림 | `OPENING.draw` |
| `scripts/gfx.gd` | 캔버스 2D 그리기를 흉내 내는 층. 원본 그리기 코드를 거의 그대로 옮기기 위해 만들었습니다 | (없음) |
| `shaders/` | 한 색 칠하기(tint), 약점 색 물들이기(dye), 잿빛(sat), 반전 섬광(impact) | 캔버스 합성 모드 |
| `art/` | 원본 그림. `hero.png`, `hero_b.png`, `hero_t.png`는 쿠노이치 v7 게임용 시트(합친 것, 몸, 궤적)입니다 | `ART` |
| `art/hero_t_W/A/S/D/K/J.png` | 궤적의 흰 부분을 속성 색으로 미리 칠한 시트. 원본 `heroImg()`와 같은 계산입니다 | `heroImg()` |
| `audio/music/` | 곡 6개 × 층 4개, 오프닝과 엔딩. 스테이지마다 다른 곡: 1 road, 2 mist(Godot 판에서 더함), 3 king, 4 fire, 5 shrine(Godot 판에서 더함), 6 moon | `Sound.render`, `OPENING.music` |
| `audio/sfx/` | 효과음 479개 | `Sound.note` 등 |

## 디버그 모드
` 키(숫자 1 왼쪽)로 켜고 끕니다. **켤 수 있을 때만** 동작합니다: Godot 편집기에서 실행했을 때(디버그 빌드), 내보낸 실행 파일 뒤에 `-- debug`를 붙였을 때(예: `DalBeneunGarak.exe -- debug`), 웹판 주소 뒤에 `?debug`를 붙였을 때. 그 밖에는 ` 키가 아무 일도 하지 않습니다.
- 화면 왼쪽에 FPS·한 프레임 준비 시간·메모리, 곡 이름·BPM·몇 마디 몇 박·지금 화음·몰입 층, 마지막 판정이 몇 ms 빠르고 느렸는지, 스테이지·웨이브·적 체력, 체력·필살 게이지가 나옵니다.
- 단축키(디버그가 켜졌을 때만): `1`~`6` 그 스테이지로(처음 화면에서도), `N` 지금 웨이브의 적을 모두 쓰러뜨림, `B` 보스 체력을 1로(다음 한 번에 발도 QTE), `I` 무적(체력을 박자마다 가득 채움), `U` 필살 게이지 가득.
- 규칙(`scripts/core.gd`)은 건드리지 않습니다. 단축키는 게임에 이미 있는 함수(스테이지 시작, 피해)를 부르거나 값을 채울 뿐입니다. 코드는 `scripts/debug.gd`.

## 소리에 대해
원본은 Web Audio로 곡과 효과음을 실시간으로 합성합니다. Godot에는 그런 합성기가 없어서, **원본 합성 코드를 그대로 돌려 미리 녹음**했습니다(node-web-audio-api 사용).
- 곡: 층마다 루프 파일 하나씩. 몰입도에 따라 층의 볼륨만 바꾸는 방식은 원본과 같습니다.
- 2스테이지(안개 고개)·5스테이지(구름 위 신사) 곡은 Godot 판에서 더했습니다(12/26). 원본은 이 두 스테이지가 1·4스테이지 곡을 같이 썼습니다. 같은 합성기로 같은 4층 구조로 만들었고, 템포는 그 스테이지가 쓰던 곡과 같아서(112·124 BPM) 박자·규칙·난이도는 그대로입니다. 화음은 효과음을 녹음한 8가지 안에서만 써서 효과음을 다시 녹음하지 않았습니다. 다시 만들기: `cd tools && node render.js music mist shrine`(이 두 곡만 녹음하고 다른 파일은 그대로 둡니다). 곡마다 다른 소리(세모파 화음·피리 같은 선율·축제 북 등)는 `tools/sound_src.js`의 `opt`에 있고, `opt`가 없는 원래 네 곡은 고치기 전과 샘플 하나까지 똑같이 녹음됩니다.
- 효과음: 화음(8가지) × 키 × 판정마다 따로 녹음했습니다. 누른 음이 그 순간의 화음을 따라가는 것도 원본과 같습니다.
- 파일마다 앞에 0.12초의 무음이 있습니다. 재생을 그만큼 당겨 시작해서, 조금 일찍 눌러도 소리가 박자 위에 정확히 떨어집니다(원본의 최대 70ms 미루기).
- 노이즈가 들어간 소리는 녹음할 때 한 번만 무작위로 정해집니다. 그래서 같은 효과음은 매번 똑같이 들립니다. 원본은 칠 때마다 조금씩 달랐습니다.

## 쿠노이치 스프라이트 규칙 (v7)
- 공격은 4번(85ms) → 5번(115ms)만 재생합니다.
- 궤적(투명도 0.8) → 몸 → 약공만 궤적 한 번 더(0.45) 순서로 그립니다. 값은 `scripts/ui.gd` 맨 위의 `TRAIL_BACK`, `TRAIL_OVER`입니다.
- 베기 자세, 재생 시간, 궤적 투명도는 원본에서 바꾸지 않았습니다.

## 그림 바꾸기 (스프라이트 꾸러미 넣기)
스프라이트 대화가 만든 꾸러미는 그림만 복사하지 말고 꾸러미 안의 설치 스크립트로 넣습니다. 적 그림은 칸 크기·기준점이 바뀌어 `scripts/ui.gd`의 `MAN` 표도 함께 바뀌어야 하기 때문입니다.
1. 먼저 지금 폴더를 백업합니다(git이면 커밋).
2. `python <꾸러미>/to_godot.py <이 폴더>` — 적 8장 + MAN 표 8줄. `python <꾸러미>/hero_to_godot.py <이 폴더>` — 주인공 그림(타이틀·오프닝·엔딩·컷인)·아이콘 여러 꾸러미는 `python sprites_auto/한번에_넣기/넣기.py <이 폴더> 2 3 5 …`처럼 번호로 골라 넣을 수 있습니다.
3. 원래 파일은 `*.bak_*`(`*.bak_enemy`, `*.bak_hero`, `*.bak_props3` …)로 남습니다(내보낸 게임에는 들어가지 않음, git은 무시). 꾸러미 스크립트 뒤에 `되돌리기`를 붙이면 넣은 부분만 되돌아가고, 그 뒤에 같은 파일에 넣은 다른 것은 남습니다.
4. Godot로 한 번 열어 가져오기 → `python tests/sprites/check_frames.py`(모든 칸에 그림), `python tests/sprites/enemy_cells.py`(체력바 높이·여백)
5. 화면이 바뀌었으니 회귀 그림을 새로 찍습니다: `sh tests/golden_check.sh <godot> update`
6. 웹 링크 미리보기 그림 `web/og.jpg`도 새 처음 화면으로 바꿉니다

지금 들어 있는 꾸러미(12/26): 적 v16 '꺾이는 몸'과 방패 코드, 쿠노이치 맞는 자세 v1·거합 v16 중간 장·달리는 줄·납도 마무리, 무대 소품 comfy판(소품_v3), 필살기 배경 12장, 강화 카드 아이콘, 결과 화면과 달 모양 등급, 스테이지 문장, 화면 표시(막대 아이콘·적 무기·다음 적 얼굴·보스 막대 테두리), 강화 화면 쉼터 바탕, 배경 불, 앱 아이콘 '베인 달'. 넣지 않은 것: 화룡·뇌룡·불새(악구연출_v1).

글자를 바꿨는데 게임 글꼴에 없는 글자가 있으면(`python tests/font_check.py`가 알려 줌) `python tools/add_glyphs.py --auto` — 같은 Galmuri11 Bold 판에서 그 글자만 더 넣고 기존 글자 모양·폭이 그대로인지 확인한 뒤 덮어씁니다(원본 글꼴 받는 법은 스크립트가 알려 줌).

보스 마무리 발도 QTE: 보스 체력을 다 깎으면 쓰러지지 않고 비틀거린 채 서 있고(필살기 중이면 필살기가 끝난 뒤), 주인공은 눈을 감고 집중합니다. 두 박 뒤부터 한 박에 하나씩 키 4개(W·A·S·D·J 무작위)를 박자에 맞춰 누릅니다. 판정은 연주와 같고 틀린 키나 놓침은 실패. 발도 중에도 ESC·창 포커스 잃음에 쉼표가 걸립니다.
- 성공(스프라이트 대화의 거합 v11 + 먹 검격 + 뒷모습 v15, 12/25): 눈을 뜨며 낮춤 → 발도·납도 → 찰칵 → 정적 → 돌아서는 중간 자세 → 한지에 먹 한 획이 한 번에(`art/iai_cut.png`) → 화면 전체가 수묵화(`shaders/ink.gdshader`, 주인공만 색)로 바뀌고 획을 따라 위아래가 어긋났다 닫힘 → 그동안 이미 돌아선 뒷모습(주인공 시트 11번째 줄 `turn`) → '월하일섬' 카드 → 여운 → 수묵 화면 그대로 보스가 천천히 쓰러져 흩어짐(한 장 `FIN_FALL_F` 0.32초) → 색이 돌아오며 보너스(완벽 1500·좋음 1000·보통 600). 이펙트는 더 얹지 않는다(사용자 방향)
- 실패: 예전처럼 '단죄' 카드와 함께 그 자리에서 쓰러짐(보너스 없음)
- 값: 키·개수·카드 이름은 `scripts/ui.gd`의 `QTE_` 상수와 `FIN_NAME`, 연출 시각은 `scripts/main.gd`의 `FIN_CUT`·`FIN_CUT_LEN`·`fin_step`·`space_cut`(스프라이트 대화의 바꾸기 스크립트가 이 부분을 직접 고치므로 손으로 고칠 때 함께 알릴 것)
- 확인: `bot fixed fallcheck glass stage=2`(여왕 성공)·`stage=5`(음양사) / `qtefail`·`qtemiss`(실패) / `qtepause`(발도 중 쉼표) / `qtequit late`(발도 도중 처음 화면으로) / `qtetouch`(휴대폰처럼 화면의 터치 단추로). 영상: `sh tools/boss_preview.sh <godot> 음양사 성공 보스.mp4`

보스가 죽을 때(여왕 `king`, 음양사 `sorcerer`): 일반 적처럼 반으로 갈라지지 않고 시트의 `death` 줄을 재생합니다. 한 장 `FALL_F`초(지금 0.13), 끝에서 세 장 앞부터 `shaders/dissolve.gdshader`로 한 점씩 흩어지고 마지막 장 뒤 `FALL_END`초(지금 0.45)에 다 사라집니다. 두 값은 `scripts/ui.gd`, 그리는 곳은 `scripts/main.gd`의 `falls`. 그래서 death 줄의 마지막 두세 장은 다 보이지 않습니다. death 장 수가 바뀌어도 MAN 표의 `an.death`만 맞으면 됩니다. 확인: `bot fixed fallcheck glass stage=2`(여왕)·`stage=5`(음양사) → FALLOK

## 시험용 자동 연주
명령줄에 `-- bot shots=폴더`를 붙이면 자동으로 연주하면서 1.7초마다 화면을 저장합니다. 옵션은 `tests/testbot.gd` 맨 위에 있습니다(`fx` 악구 26개 연출, `ultfx` 필살기 11종, `stage=n`, `glass`, `die`, `quit=초`).

    godot --path . -- bot shots=/tmp/shots

## 내보내기 (배포용 파일 만들기)
`export_presets.cfg`에 **Windows Desktop**과 **Web** 설정이 들어 있습니다. 시험 파일(`tests/`, `tools/`)과 작업 문서는 빠지고, 출처·라이선스(`CREDITS.md`, `font/OFL.txt`, `licenses/`)는 들어갑니다. 내보낸 묶음 안 파일 목록은 `python3 tests/pck_list.py <index.pck 또는 .exe>`로 볼 수 있습니다(`--check`를 붙이면 위 조건을 검사).
1. Godot 메뉴 **편집기 → 내보내기 템플릿 관리**에서 4.8 템플릿을 받습니다(처음 한 번).
2. **프로젝트 → 내보내기**에서 Windows Desktop을 고르고 **프로젝트 내보내기**를 누릅니다. 결과는 `build/windows/`에 생깁니다.
- Web 판은 `build/web/index.html`로 나옵니다. 웹 서버에서 열어야 하고, 파일을 더블클릭해서는 열리지 않습니다.

## 웹판
- 주소: https://msmb6.github.io/CP-Rythme/ (GitHub 저장소 msmb6/CP-Rythme)
- `main` 브랜치에 올리면 `.github/workflows/deploy-web.yml`이 Godot 4.8과 웹 템플릿을 받아 웹으로 내보내고 GitHub Pages에 올린다(1분 남짓). 배포 전에 가져오기 로그의 스크립트 오류, 15초 자동 연주 중 오류, 보스전 마무리(발도 성공·실패 두 판, 화면 없이) 시험, 내보내기 오류를 보고 하나라도 걸리면 배포하지 않는다
- 링크 미리보기(메신저·SNS)는 내보내기 설정 `html/head_include`의 og 태그와 `web/og.jpg`(처음 화면 그림)를 쓴다. 처음 화면이 바뀌면 `web/og.jpg`도 바꾼다
- 웹에서는 탭을 숨기거나 다른 창을 누르면 쉼표가 된다. 저장은 브라우저 저장소(IndexedDB)에 남는다
- 로컬에서 웹판 시험: 웹으로 내보낸 폴더를 `python3 -m http.server 8765`로 띄운 뒤 `node tests/web_check.js vis` / `node tests/web_perf.js 3` (playwright와 Chrome 필요)
- 웹판 봇 시험: `PW=<playwright 모듈> CHROME=<chrome> sh tests/web_bot.sh <godot>` — 시험 봇을 넣어 웹으로 내보낸 뒤 Chrome에서 여왕 발도 성공·실패 판과, 주소에 `?debug`가 있을 때만 디버그 모드를 켤 수 있는지 확인(WEBBOTOK). 전체 시험(`test_all.sh`)은 PW·CHROME가 있으면 이것도 돈다

## 시험
- 한 번에: `sh tools/test_all.sh <godot 실행 파일>` (전체 약 45분, 2코어 기준) — 아래를 모두 돌리고 PASS/FAIL을 찍습니다. Windows는 `tools\test_all.bat "Godot 실행 파일"`(python·node가 필요한 시험은 빠짐)
- 빠른 시험: `sh tools/test_all.sh <godot> --quick` (약 11분) — 규칙 대조, 글꼴, 시트 칸·적 체력바 높이, 시험 모드 설명, 곡 층 루프, 악구 26가지·필살기 11가지 연출, 화면 흐름, 곡 시계, 화면 회귀 그림(발도 장면 포함), 보스 발도 한 판
- 전체 모드에서 더 도는 것: 처음 화면 N/E/C, 터치 단추·터치 연주와 쉼표에서 눌러 계속, 달의 시험, 엔딩 → 결과 → 새 판(`winflow`), 쉼표 전후 판정, 연주 중 창 크기(`liveresize`), 글자 겹침(`textbox`), 스테이지 1~5 끝 강화 화면 글자 겹침(`toup`, 다섯 판 합쳐 약 10분), 보스 쓰러짐·발도(`fallcheck`, 여왕·음양사, 발도 실패, 발도 중 쉼표 `qtepause`, 발도 도중 처음 화면 `qtequit late`, 터치 단추로 발도 `qtetouch`), 컷인 8장(`cutshot`), 포커스 잃으면 쉼표, 박자 맞추기, 저장 유지, 효과음 박자(실제 오디오 장치), 자동 연주 2분, 웹·Windows 내보내기와 묶음 내용(`tests/pck_list.py --check`)
- 규칙 대조만: `sh tests/rules/run_all.sh <godot>` — 원본 HTML의 규칙 코드(`tests/rules/core_src.js`)와 `core.gd`를 같은 난수·같은 입력으로 돌려 이벤트를 비교합니다(11개 시나리오, node·python3 필요).
- 화면 회귀: `sh tests/golden_check.sh <godot>` — 고정 시계로 찍은 43장(발도 QTE·먹 화면·뒷모습·발도 실패, 1스테이지를 깬 뒤 칼을 넣는 자세 `g_clear`, 엔딩 뒤 이긴 결과 화면 `e_win` 포함)을 `tests/golden/`의 기준과 픽셀 비교(비교는 Godot만으로). 화면을 일부러 바꿨으면 `update`로 기준을 새로 찍습니다(실행 하나라도 실패하면 아무것도 바꾸지 않음).
- 따로 돌리는 것: 깊이·쉬움으로 끝까지(`bot deep depth=9 fixed`, `bot deep easy fixed`), 긴 연주(`bot soak ult quit=600`), 성능(`bot perf stage=5 ult`), 시작 시간(`bot startup`), 웹판(README '웹판' 절)
- 화면을 바꾸는 작업 뒤에는 회귀 그림과 글자 겹침(`bot fixed textbox stage=0`)을 돌려 봅니다.
- 시험 모드 전체 목록은 `tests/testbot.gd` 맨 위에 있습니다(`tests/bot_modes_check.py`가 빠진 설명을 찾음).

## 문제가 생기면
| 증상 | 해 볼 것 |
|---|---|
| 소리가 안 난다 | 소리 장치가 연결돼 있는지 확인하고 게임을 다시 켭니다. 장치가 없으면 소리 없이 진행됩니다(곡 시계는 벽시계로 돌아감) |
| 박자가 늘 조금 빠르거나 느리다 | 처음 화면에서 **C 박자 맞추기**. 북소리에 맞춰 16번 누르면 보정값이 저장됩니다. 블루투스 이어폰은 지연이 커서 꼭 맞추세요 게임 중에는 쉼표(ESC) 화면에서 **← →** 로 5ms씩 고칠 수 있습니다('느림'이 자주 뜨면 →). |
| 화면이 작거나 도트가 고르지 않다 | **F11** 전체 화면. 창이면 1280×720, 1920×1080처럼 640×360의 정수 배가 가장 깨끗합니다 |
| 화면이 흔들리고 번쩍여 불편하다 | 처음 화면이나 쉼표(ESC) 화면에서 **V** 로 흔들림·번쩍임 끄기 |
| 적의 약점 색을 가리기 어렵다 | 처음 화면 **X** 로 약점 글쇠 늘 보이기(모든 스테이지에서 적 머리 위에 W·A·S·D 글쇠) |
| 키를 눌러도 안 먹는다 | 한/영 상태와 상관없이 됩니다. Ctrl·Alt를 누른 채면 무시합니다. 쉼표(ESC) 화면인지 확인하세요 |
| 처음부터 다시 하고 싶다 | 아래 '저장 파일'을 지웁니다 |
| 게임이 이상해졌다 | `sh tools/test_all.sh <godot> --quick` 또는 `tools\test_all.bat` 결과를 함께 알려 주세요 |

## 저장 파일
설정(쉬움, 추천 음표, 흔들림, 박자 맞추기, 약점 글쇠, 전체 화면)과 기록(최고 점수, 필살기 도감, 밤의 깊이)은 한 파일에 저장됩니다.
- Windows: `%APPDATA%\Godot\app_userdata\달 베는 가락\save.cfg`
  (탐색기 주소 창에 `%APPDATA%\Godot\app_userdata` 를 넣으면 바로 갑니다)
- macOS: `~/Library/Application Support/Godot/app_userdata/달 베는 가락/save.cfg`
- Linux: `~/.local/share/godot/app_userdata/달 베는 가락/save.cfg`
- 처음 상태로 돌리려면 게임을 끈 뒤 이 파일을 지우면 됩니다. HTML 판(브라우저)의 기록과는 따로입니다.

## 출처와 라이선스
`CREDITS.md` — 글꼴 Galmuri(SIL OFL 1.1, 전문 `font/OFL.txt`), 엔진 Godot(MIT, 구성 요소 고지 `licenses/godot_engine.txt`), 그림·소리의 출처. 내보낼 때 세 파일이 게임 묶음(pck) 안에 함께 들어가고, 웹판 배포 때는 사이트에도 올라간다(`CREDITS.md`, `OFL.txt`, `godot_engine_license.txt`).

## 원본과 다른 점
- 저장: 브라우저 localStorage 대신 `user://save.cfg`에 저장합니다. 그래서 HTML 판의 기록은 넘어오지 않습니다.
- 창: 1280×720에서 시작합니다(세계 화면이 정확히 2배라 도트가 고르게 보입니다). 창 크기를 바꾸면 비율을 지켜 늘어나고, 480×270보다 작게는 줄지 않습니다. F11로 전체 화면.
- 글자 테두리 두께와 도형 가장자리의 부드럽기는 브라우저와 조금 다를 수 있습니다.
