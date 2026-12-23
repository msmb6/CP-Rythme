# 다시 만들기 도구 (Godot는 이 폴더를 무시합니다)
- `render.js`: 원본 HTML의 합성 코드(`sound_src.js`, `opening_src.js`)를 그대로 돌려 `audio/`의 곡과 효과음을 만든다.
  `npm i node-web-audio-api` 후 `node render.js music` / `node render.js sfx`. ffmpeg가 있어야 한다.
- `make_trail_colors.py`: `art/hero_t.png`의 흰 궤적을 속성 색으로 칠한 `hero_t_*.png`를 만든다. 원본 heroImg()와 같은 계산. 이 폴더 안에서 실행.
