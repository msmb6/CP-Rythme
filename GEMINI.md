# 달 베는 가락 — 게임 코드를 고칠 때 볼 것

> **한 칸 위의 `..\GEMINI.md`(`D:\Cluade\Jemini\GEMINI.md`)가 기준이다.** 말투, 하지 않는 것, 일하는 순서, 기록하는 자리는 모두 거기 있다. `game` 폴더만 열어서 이 글을 읽고 있다면 그 파일부터 읽는다.
> 그 폴더 없이 GitHub의 이 저장소만 받았다면 아래 '꼭 지킬 것'과 이 폴더의 `HANDOFF.md` → `DECISIONS.md` → `TODO.md`를 기준으로 삼는다.

도트풍 횡스크롤 리듬 액션 로그라이크, Godot 4.8(GL Compatibility, GDScript). 한 줄: **내가 누르는 키가 곧 곡의 멜로디가 되고, 그 멜로디가 적을 벤다.** 답은 늘 한국어로, 쉽고 짧게.

## 꼭 지킬 것 (요약. 까닭은 `DECISIONS.md`)
- 쿠노이치의 얼굴·몸·머리·옷, 벤 순간의 자세, 궤적 투명도(`TRAIL_BACK` .8 / `TRAIL_OVER` .45)는 그대로. 사이 장은 1~2장만, 박에 맞춰
- **이펙트를 더 얹지 않는다.** 손맛은 맞은 쪽의 반응(떨림·밀림·숫자)으로
- 규칙(`scripts/core.gd`), 조작 키, 그림체, 스토리, 캐릭터 디자인은 먼저 묻는다
- `main` 브랜치에 push(= 누구나 보는 웹판이 바뀜)는 빠른 시험이 실패 0이면 묻지 않고 한다(12/28 16:41 "깃허브에 물어보지말고 계속올려"). 파일 삭제는 사용자가 그때 시킬 때만
- 반주의 맨 위 층을 더 크거나 복잡하게 하지 않는다(시끄럽다고 하심). `katana_zero`의 곡은 참고만 하고 게임·git·웹판에 넣지 않는다
- 휴대폰·세로 화면은 사용자가 말할 때까지 손대지 않는다. 비밀번호·API 키는 적지 않는다

## 코드에서 자주 걸리는 것
- **적 그림은 `art/foe12_<이름>.png` 여덟 장과 `scripts/foe12.gd`의 표다**(goblin 도깨비, eye 도깨비불 무녀, skull 도깨비가면의 무사, shroom 구미호, spear 창잡이, ronin 은발 낭인(게임 속 이름은 '무사'), king 망국의 여왕, sorcerer 달을 삼킨 자). 강화 화면의 작은 얼굴은 `art/ic_face.png`, 등장 컷은 `p_king.png`·`p_sorcerer.png`. 옛 시트(`goblin`·`eye`·`skull`·`shroom`·`spear`·`ronin`·`king`·`sorcerer.png`)는 게임이 부르지 않는다. 고쳐도 화면이 바뀌지 않는다. 되돌릴 때 쓰려고 남겨 두었고, 내보낸 묶음에서는 빠진다
- 쿠노이치는 `art/hero.png`·`hero_b.png`(궤적 뺀 몸)·`hero_t*.png`(궤적) + 사이 장 `art/hero12.png`. 어느 장을 어느 박에 보일지는 `scripts/hero12.gd`의 `AT`, 적은 `foe12.gd`의 `PRE`·`POST`·`HIT`. 적 그림을 직접 잘라 그리는 코드를 새로 쓰면 `F12.frame()`을 거친다
- 화면(HUD) 좌표는 480×270, 싸움터 좌표는 320×180이고 화면 x = (싸움터 x − 34) × 1.5. 땅 높이 `GY` 206, 주인공 `HX` 96
- 새 글을 화면에 쓰면 도트 글꼴에 없는 글자일 수 있다 → `python tests/font_check.py`, 없으면 `python tools/add_glyphs.py --auto`
- 경고를 오류로 보는 검사가 있다(`tests/warn_check.sh`): 쓰지 않는 변수, 바깥 이름과 같은 변수(`w`, `x` 등), 정수 나눗셈
- 곡의 네 층은 `AudioServer.lock()` 안에서 한꺼번에 튼다(`sound.gd`의 `play()`). 따로 틀면 가끔 어긋난다
- `main.gd`·`ui.gd`는 그림 넣는 스크립트가 특정 글을 찾아 고치는 파일이다. 줄을 크게 옮기면 아직 고르지 않은 그림 후보가 "자리를 못 찾음"으로 멈춘다
- 한국어가 든 파일(`.gd`, `.md`)을 PowerShell의 `Get-Content … | Set-Content …`로 고치지 않는다. Windows PowerShell에서는 한글이 깨진다. 편집 도구나 `encoding='utf-8'`을 적은 파이썬으로 고친다

## 무엇을 고쳤을 때 무엇을 돌리나
**무엇을 고치든 먼저 이것**: `python tools/fast_test.py` — 창도 소리도 없이 3분쯤에 48가지(악구 26·필살기 11·보스 마무리·화면 흐름·글자 겹침·도감·규칙 대조 등)를 본다. 끝에 "실패 0"이면 정상. 코드에 오타가 있으면 몇 초 만에 그 파일과 줄을 알려 주고 멈춘다. Godot 자리를 못 찾으면 뒤에 콘솔판 경로를 적는다

| 고친 것 | 더 할 일 |
|---|---|
| 화면의 자리·색·그림 | 켜서 그 화면을 눈으로 본다. 봇이 치는 것을 보려면 `<godot> --path . --max-fps 60 -- bot fixed stage=2`(`stage=0`이 1스테이지, 0~5). 봇은 다 쳐내므로 적이 치는 모습은 `bot fixed die stage=2`로 본다. 회귀 그림도 새로 찍는다(`sh tests/golden_check.sh <godot> update`) |
| 곡·효과음 | 켜서 듣는다. 다시 만드는 법은 `tools/README.md` |
| 규칙(허락받은 것) | '규칙 대조'가 실패하는 것이 맞다. `tests/rules/core_src.js`도 똑같이 바꿔 다시 같게 맞춘다. 시험을 통과하려고 규칙을 되돌리지 않는다 |
| 그림·소리 파일을 더하거나 바꿈 | `<godot> --headless --path . --import` 먼저 |
| 웹판을 올리기 전 | 할 수 있으면 `sh tests/web_bot.sh <godot>`(node, playwright, 크롬 필요) |
| 손맛(타격감)을 더하거나 고침 | `scripts/juice.gd`의 `LIST` 맨 위에 한 줄 → 넣은 자리에 `Juice.on("이름표")` → `book.gd`의 `PLAY`에 보기 → `testbot.gd`의 `JU_WANT`에 달라져야 하는 값 → `docs/게임쥬스.md`. 과하지 않은지는 `bot fixed meter`(와 `juiceoff`)로 견준다. 이펙트를 더 얹지 않고, 잘했을 때만 커지게 |
| 새 기능 | `tests/testbot.gd`에 시험 모드를 더하고 맨 위 설명에 한 줄, `tools/fast_test.py`의 `T`에 한 줄 |

봇을 따로 돌릴 때는 꼭 `bot fixed …`로 한다. `fixed`를 빼면 봇의 점수와 설정이 사용자의 저장 파일에 남는다. 코드에 오타가 있으면 봇은 스스로 꺼지지 않고 멈춰 있으니, 3분이 지나도 끝나지 않으면 끄고 `--import` 결과의 `SCRIPT ERROR`부터 본다
