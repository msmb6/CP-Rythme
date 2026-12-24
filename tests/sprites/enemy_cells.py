# 적 시트 검사: 칸 크기 대비 실제 그림 영역(여백), 체력바(MAN top)가 대기 그림 머리(기준점 좌우 10px) 위에 있는지
# 사용: python tests/sprites/enemy_cells.py   (ui.gd의 MAN 표와 art/*.png를 읽는다)
import re, os, sys
from PIL import Image
import numpy as np
root = os.path.join(os.path.dirname(__file__), '..', '..')
src = open(os.path.join(root, 'scripts', 'ui.gd'), encoding='utf-8').read()
man = src[src.find('const MAN := {'):]; man = man[:man.find('\n}\n')]
bad = 0
print('%-9s %9s %9s %7s %6s %6s %s' % ('적', '칸(시트)', '그림 영역', '쓰는 비율', 'top', '머리', '체력바'))
for m in re.finditer(r'"(\w+)": \{"w": ([\d.]+), "h": ([\d.]+), "ax": ([\d.]+), "ay": ([\d.]+), "top": ([\d.]+), "an": \{(.*?)\}, "sw": (\d+), "sh": (\d+)\}', man):
    k = m.group(1)
    if k == 'hero':
        continue
    w, h, ax, ay, top = (float(m.group(i)) for i in range(2, 7))
    sw, sh = int(m.group(8)), int(m.group(9))
    an = dict((a, (int(r), int(c))) for a, r, c in re.findall(r'"(\w+)": \[(\d+), (\d+)\]', m.group(7)))
    a = np.array(Image.open(os.path.join(root, 'art', k + '.png')).convert('RGBA'))[..., 3] > 0
    # 모든 칸을 겹친 그림 영역
    ys, xs = [], []
    for name, (row, cnt) in an.items():
        for f in range(cnt):
            c = a[row * sh:(row + 1) * sh, f * sw:(f + 1) * sw]
            yy, xx = np.nonzero(c)
            if len(yy):
                ys += [yy.min(), yy.max()]; xs += [xx.min(), xx.max()]
    bw, bh = max(xs) - min(xs) + 1, max(ys) - min(ys) + 1
    # 대기 0번 칸의 가장 위 그림 줄(시트 픽셀 → 게임 픽셀: sw/w 배)
    sc = sw / w
    r0, _ = an['idle']
    # 몸통 근처(기준점 좌우 10px)만 본다: 창끝처럼 머리 위로 솟은 무기는 빼고
    idle = a[r0 * sh:(r0 + 1) * sh, int((ax - 10) * sc):int((ax + 10) * sc)]
    head = (ay - np.nonzero(idle)[0].min() / sc)  # 발 기준 위로 몇 픽셀
    ok = top >= head - 2  # 체력바(top+3 위)가 머리 위 또는 거의 맞닿음
    bad += 0 if ok else 1
    print('%-9s %4dx%-4d %4dx%-4d %6.0f%% %6.0f %6.0f %s' % (k, sw, sh, bw, bh, 100 * bw * bh / (sw * sh), top, head, 'OK' if ok else '머리와 겹침'))
print('ENEMYCELLS', 'OK' if bad == 0 else 'BAD %d' % bad)
sys.exit(1 if bad else 0)
