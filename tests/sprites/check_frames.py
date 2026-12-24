# 시트의 모든 동작·프레임 칸에 그림이 있는지 확인한다 (ui.gd의 MAN 표를 읽는다. 30번에 main.gd에서 ui.gd로 옮겨졌다)
import re, sys, os
from PIL import Image
import numpy as np
root = os.path.join(os.path.dirname(__file__), '..', '..')
src = open(os.path.join(root, 'scripts', 'ui.gd'), encoding='utf-8').read()
man = src[src.find('const MAN := {'):]
man = man[:man.find('\n}\n') + 3]
bad = 0; n = 0
for m in re.finditer(r'"(\w+)": \{"w": (\d+), "h": (\d+),.*?"an": \{(.*?)\}(?:, "sw": (\d+), "sh": (\d+))?\}', man):
    k, w, h, an, sw, sh = m.group(1), int(m.group(2)), int(m.group(3)), m.group(4), m.group(5), m.group(6)
    sw = int(sw) if sw else w; sh = int(sh) if sh else h
    sheets = ['hero', 'hero_b', 'hero_t'] if k == 'hero' else [k]
    for sheet in sheets:
        a = np.array(Image.open(os.path.join(root, 'art', sheet + '.png')).convert('RGBA'))[..., 3]
        for name, row, cnt in re.findall(r'"(\w+)": \[(\d+), (\d+)\]', an):
            row, cnt = int(row), int(cnt)
            if sheet == 'hero_t':  # 궤적 시트는 공격 두 줄(원래 2·3줄)만 남겼다
                if not name.startswith('atk'): continue
                row -= 2
            for f in range(cnt):
                n += 1
                cell = a[row * sh:(row + 1) * sh, f * sw:(f + 1) * sw]
                if cell.shape != (sh, sw):
                    print('OUT', sheet, name, f); bad += 1
                elif (cell > 0).sum() < 30 and not (sheet == 'hero_t' and not name.startswith('atk')):
                    if sheet == 'hero_t':
                        continue
                    print('EMPTY', sheet, name, f, (cell > 0).sum()); bad += 1
if n == 0:
    print('MAN 표를 읽지 못함'); bad += 1
print('frames checked', n, 'problems', bad)
sys.exit(1 if bad else 0)
