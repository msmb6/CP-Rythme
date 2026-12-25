# 발도 검격 시트(art/iai_cut.png) 검사: MAN 표에 없어서 check_frames.py 가 보지 않는다
# - 칸 640×360 이 가로로 몇 칸인지(가로 길이가 640의 배수, 높이 360)
# - scripts/main.gd 의 space_cut 이 쓰는 칸(RIFT_IMG)이 시트 안에 있고, 비어 있지 않은지
# - 주인공 시트의 turn 줄(돌아선 뒷모습)이 hero.png·hero_b.png 에서 비어 있지 않은지
import os, re, sys
from PIL import Image
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
CW, CH = 640, 360
bad = []
im = Image.open(os.path.join(root, 'art', 'iai_cut.png')).convert('RGBA')
w, h = im.size
if h != CH or w % CW:
    bad.append('iai_cut.png 크기 %dx%d — 칸 %dx%d의 배수가 아님' % (w, h, CW, CH))
n = w // CW
src = open(os.path.join(root, 'scripts', 'main.gd'), encoding='utf-8').read()
m = re.search(r'RIFT_IMG\s*:=\s*\[([^\]]*)\]', src)
used = [int(x) for x in m.group(1).split(',')] if m else []
if not used:
    bad.append('main.gd 에서 RIFT_IMG 를 찾지 못함')
a = im.getchannel('A')
for c in used:
    if c >= n:
        bad.append('쓰는 칸 %d 이 시트(%d칸) 밖' % (c, n))
        continue
    px = sum(a.crop((c * CW, 0, (c + 1) * CW, CH)).histogram()[1:])
    if px < 200:
        bad.append('쓰는 칸 %d 이 거의 비어 있음(%d픽셀)' % (c, px))
mm = re.search(r'"turn"\s*:\s*\[(\d+),\s*(\d+)\]', open(os.path.join(root, 'scripts', 'ui.gd'), encoding='utf-8').read())
if not mm:
    bad.append('MAN hero 에 turn 줄이 없음')
else:
    row, cnt = int(mm.group(1)), int(mm.group(2))
    for f in ('hero.png', 'hero_b.png'):
        sh = Image.open(os.path.join(root, 'art', f)).convert('RGBA')
        sw, shh = 306, 204
        for k in range(cnt):
            box = (k * sw, row * shh, (k + 1) * sw, (row + 1) * shh)
            if box[3] > sh.size[1]:
                bad.append('%s turn %d번째 칸이 시트 밖' % (f, k))
                continue
            px = sum(sh.crop(box).getchannel('A').histogram()[1:])
            if px < 300:
                bad.append('%s turn %d번째 칸이 거의 비어 있음(%d픽셀)' % (f, k, px))
print('검격 시트 %d칸(%dx%d), 쓰는 칸 %s, 문제 %d %s' % (n, w, h, used, len(bad), 'IAICUTOK' if not bad else ''))
for b in bad:
    print('  ', b)
sys.exit(1 if bad else 0)
