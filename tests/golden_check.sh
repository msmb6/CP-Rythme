#!/bin/sh
# 화면 회귀 시험: 고정 시계·고정 난수로 같은 장면을 찍어 tests/golden 의 기준 그림과 픽셀 비교한다.
# 사용: sh tests/golden_check.sh <godot>   (기준을 새로 만들려면: sh tests/golden_check.sh <godot> update)
G=${1:-godot}; P=$(cd "$(dirname "$0")/.." && pwd); T=${TMPDIR:-/tmp}/cp_golden_$$
mkdir -p "$T"; cd "$P" || exit 1
X=""; command -v xvfb-run >/dev/null && X="xvfb-run -a -s '-screen 0 1280x720x24'"
eval "timeout 300 $X \"$G\" --path . --resolution 1280x720 --rendering-driver opengl3 --audio-driver Dummy -- bot fixed golden ult shots=\"$T\"" > "$T/run.log" 2>&1
if [ "$2" = update ]; then cp "$T"/g*.png tests/golden/; echo "기준 그림을 새로 저장했다"; exit 0; fi
python3 - "$T" <<'P'
import sys, glob, os
from PIL import Image, ImageChops
t = sys.argv[1]; bad = 0
for f in sorted(glob.glob('tests/golden/g*.png')):
    g = os.path.join(t, os.path.basename(f))
    if not os.path.exists(g): print('없음', os.path.basename(f)); bad += 1; continue
    a, b = Image.open(f).convert('RGB'), Image.open(g).convert('RGB')
    d = ImageChops.difference(a, b); box = d.getbbox()
    n = sum(1 for p in d.getdata() if p != (0, 0, 0)) if box else 0
    print(('같음 ' if not box else '다름 ') + os.path.basename(f) + ('' if not box else f'  {n}픽셀 {box}'))
    bad += bool(box)
print('GOLDEN', 'PASS' if bad == 0 else f'FAIL {bad}')
sys.exit(1 if bad else 0)
P
