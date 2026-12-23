# CHANGELOG_auto — 자동 작업 기록

- 시작 전 백업: `D:\Cluade\CP-Rythme\backup_시작전_20261223_2229\` (v4 HTML + Godot zip). 수정 금지
- 작업용 저장소: 이 폴더의 git, 브랜치 `auto-work`. 기준 커밋 `44e944a` (main)
- 전체를 시작 전으로 되돌리기: `git checkout auto-work && git reset --hard 44e944a` 또는 백업 zip을 그대로 쓰기
- 한 항목만 되돌리기: 그 항목의 커밋을 `git revert <커밋>`

| 번호 | TODO | 바꾼 내용 | 바꾼 파일 | 커밋 | 되돌리는 법 |
|---|---|---|---|---|---|
| 1 | 1·2·3·7·8·28·29 | 원본 JS 규칙(`CORE.Game`)과 `core.gd`를 같은 난수·같은 입력으로 돌려 비교하는 시험 추가. 9개 시나리오(전체 판, 쉬움, 깊이2+달의 시험, 엉성한 연주, 비결 10개, 필살기 11종, 두 보스, 자유 연주) 이벤트 11,000여 개 일치, readUlt 1000가지 일치. 맞추려고 `core.gd`에 난수 주입과 JS와 같은 안정 정렬을 넣었다. 비결이 모두 바닥났을 때 원본은 빈 카드가 나오는데(화면이 멈춤) 그때만 '질긴 삿갓'을 준다 | `scripts/core.gd`, `tests/rules/*` | 49d722c | `git revert 49d722c` |
