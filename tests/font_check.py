# 게임 안 모든 문자열의 글자가 Galmuri 글꼴에 있는지 확인한다
import re, os, sys
from fontTools.ttLib import TTFont
root = os.path.join(os.path.dirname(__file__), '..')
cmap = TTFont(os.path.join(root, 'font', 'Galmuri.ttf')).getBestCmap()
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
chars = set()
for f in sorted('scripts/' + n for n in os.listdir(os.path.join(root, 'scripts')) if n.endswith('.gd')):  # 모든 스크립트(디버그 모드 debug.gd 등 새 파일도)
    src = open(os.path.join(root, f), encoding='utf-8').read()
    src = '\n'.join(strip_comment(l) for l in src.split('\n'))
    for s in re.findall(r'"((?:[^"\\]|\\.)*)"', src):
        if s.startswith('res://') or s.startswith('#') or s.startswith('rgba'): continue
        chars |= set(s)
chars |= set('0123456789,.%+-/ ')
miss = sorted(c for c in chars if ord(c) >= 32 and ord(c) not in cmap)
print('글자', len(chars), '없는 글자', len(miss), ''.join(miss))
if miss:
    print('넣으려면: python tools/add_glyphs.py --auto  (같은 Galmuri11 Bold 판에서 그 글자만 더 넣음)')
sys.exit(1 if miss else 0)
