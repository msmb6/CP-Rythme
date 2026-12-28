# 다시 만들기 도구 (Godot는 이 폴더를 무시합니다)
- `fast_test.py`: 창도 소리도 없이 2분 안쪽에 끝나는 시험 묶음(42가지). `python tools/fast_test.py [godot 콘솔판] [이름의 일부…]`. 게임을 고칠 때마다 이것부터 돌린다.
- `test_all.sh` · `test_all.bat`: 창을 띄우는 전체 시험(40분 넘게). `auto/rec.py`: Claude의 자동 작업이 쓰던 기록 도구.
- `render.js`: 원본 HTML의 합성 코드(`sound_src.js`, `opening_src.js`)를 그대로 돌려 `audio/`의 곡과 효과음을 만든다.
  `npm i node-web-audio-api` 후 `node render.js music` / `node render.js sfx`. ffmpeg가 있어야 한다.
  다른 곳에 만들려면 `CP_OUT=폴더 node render.js sfx` (폴더 안에 sfx/, music/ 이 있어야 한다). 같은 난수 씨앗이라 몇 번을 돌려도 소리가 똑같이 나온다.
- `make_trail_colors.py`: (궤적 시트는 공격 두 줄(원래 시트의 2·3줄, 높이 408)만 남겨 두었다. 원래 크기 시트를 넣어도 같은 계산이 된다)
   `art/hero_t.png`의 흰 궤적을 속성 색으로 칠한 `hero_t_*.png`를 만든다. 원본 heroImg()와 같은 계산. 이 폴더 안에서 실행.
