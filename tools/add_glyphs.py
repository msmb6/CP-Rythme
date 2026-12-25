# 게임 글꼴(font/Galmuri.ttf, Galmuri11 Bold 일부)에 글자를 더 넣는다. 기존 글자 모양·폭은 그대로.
#   python tools/add_glyphs.py 녀호           ← 넣을 글자
#   python tools/add_glyphs.py --auto         ← 게임 문자열에서 없는 글자를 찾아 넣기(tests/font_check.py와 같은 방법)
# 원본 글꼴: 같은 판 Galmuri 2.40.3의 Galmuri11-Bold.ttf. 없으면 받는 법을 알려 준다
#   (npm pack galmuri@2.40.3 → 풀어서 package/dist/Galmuri11-Bold.ttf 를 tools/ 에 두거나 --src 로 지정)
# 넣은 뒤: Godot로 한 번 열어 가져오기, python tests/font_check.py
import os, re, sys
from fontTools.ttLib import TTFont
from fontTools import subset
from fontTools.pens.recordingPen import RecordingPen

root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
dst = os.path.join(root, 'font', 'Galmuri.ttf')
args = sys.argv[1:]
src = None
if '--src' in args:
    i = args.index('--src'); src = args[i + 1]; del args[i:i + 2]
for c in [src, os.path.join(root, 'tools', 'Galmuri11-Bold.ttf'), '/tmp/gal/package/dist/Galmuri11-Bold.ttf']:
    if c and os.path.exists(c):
        src = c; break
else:
    print('원본 글꼴 Galmuri11-Bold.ttf(Galmuri 2.40.3)이 없습니다. npm pack galmuri@2.40.3 으로 받아 풀고, package/dist/Galmuri11-Bold.ttf 를 tools/ 에 두거나 --src 경로로 주세요')
    sys.exit(2)

cur = TTFont(dst)
have = set(cur.getBestCmap())

def strip_comment(line):
    # 따옴표 밖의 # 뒤(줄 끝 주석)를 지운다. 문자열 속 # (색 "#d9d2e6")은 그대로
    q = None
    i = 0
    while i < len(line):
        c = line[i]
        if q:
            if c == '\\':
                i += 2
                continue
            if c == q:
                q = None
        elif c in '"\'':
            q = c
        elif c == '#':
            return line[:i]
        i += 1
    return line

def game_chars():
    chars = set()
    for f in sorted('scripts/' + n for n in os.listdir(os.path.join(root, 'scripts')) if n.endswith('.gd')):  # 모든 스크립트(디버그 모드 debug.gd 등 새 파일도)
        s = open(os.path.join(root, f), encoding='utf-8').read()
        s = '\n'.join(strip_comment(l) for l in s.split('\n'))
        for t in re.findall(r'"((?:[^"\\]|\\.)*)"', s):
            if t.startswith('res://') or t.startswith('#') or t.startswith('rgba'):
                continue
            chars |= set(t)
    return chars

want = set(''.join(args)) if args and args != ['--auto'] else game_chars()
new = sorted(c for c in want if ord(c) >= 32 and ord(c) not in have)
if not new:
    print('더 넣을 글자 없음 (지금 %d자)' % len(have)); sys.exit(0)
full = TTFont(src)
fcmap = full.getBestCmap()
lack = [c for c in new if ord(c) not in fcmap]
if lack:
    print('원본 글꼴에도 없는 글자:', ''.join(lack), '— 다른 말로 바꿔야 합니다')
    new = [c for c in new if c not in lack]
    if not new:
        sys.exit(1)

opt = subset.Options()
opt.layout_features = ['*']; opt.name_IDs = ['*']; opt.notdef_outline = True; opt.glyph_names = True
sub = subset.Subsetter(opt)
sub.populate(unicodes=sorted(have | {ord(c) for c in new}))
sub.subset(full)

# 기존 글자의 모양·폭이 그대로인지 확인한 뒤에만 덮어쓴다
def shape(font, u):
    gs = font.getGlyphSet(); n = font.getBestCmap()[u]
    p = RecordingPen(); gs[n].draw(p)
    return p.value, font['hmtx'][n][0]
diff = [chr(u) for u in sorted(have) if shape(cur, u) != shape(full, u)]
if diff:
    print('기존 글자 모양이 달라져 멈춤(원본 판이 다른 듯):', ''.join(diff[:20])); sys.exit(1)
full.save(dst)
print('넣음:', ''.join(new), '→ %d자, 기존 %d자 모양·폭 그대로' % (len(have) + len(new), len(have)))
