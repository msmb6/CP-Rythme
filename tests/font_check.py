# 게임 안 모든 문자열의 글자가 Galmuri 글꼴에 있는지 확인한다
import re, os, sys
from fontTools.ttLib import TTFont
root = os.path.join(os.path.dirname(__file__), '..')
cmap = TTFont(os.path.join(root, 'font', 'Galmuri.ttf')).getBestCmap()
chars = set()
for f in ['scripts/main.gd', 'scripts/ui.gd', 'scripts/core.gd', 'scripts/opening.gd', 'scripts/ultfx.gd']:
    src = open(os.path.join(root, f), encoding='utf-8').read()
    src = '\n'.join(l for l in src.split('\n') if not l.lstrip().startswith('#') and not l.lstrip().startswith('##'))
    for s in re.findall(r'"((?:[^"\\]|\\.)*)"', src):
        if s.startswith('res://') or s.startswith('#') or s.startswith('rgba'): continue
        chars |= set(s)
chars |= set('0123456789,.%+-/ ')
miss = sorted(c for c in chars if ord(c) >= 32 and ord(c) not in cmap)
print('글자', len(chars), '없는 글자', len(miss), ''.join(miss))
if miss:
    print('넣으려면: python tools/add_glyphs.py --auto  (같은 Galmuri11 Bold 판에서 그 글자만 더 넣음)')
sys.exit(1 if miss else 0)
