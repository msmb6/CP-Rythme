# testbot.gd 머리 설명(## 줄)에 모든 모드·인자가 적혀 있는지 확인한다
# 모드: A.has("이름") / 인자: begins_with("이름=")
import re, os, sys
p = os.path.join(os.path.dirname(__file__), 'testbot.gd')
s = open(p, encoding='utf-8').read()
head = '\n'.join(l for l in s.splitlines() if l.startswith('##'))
words = set(re.findall(r'[a-z0-9]+', head))
modes = set(re.findall(r'A\.has\("([a-z0-9]+)"\)', s)) | set(re.findall(r'begins_with\(\w* *\+? *"?([a-z0-9]+)="\)', s)) | set(re.findall(r'begins_with\("([a-z0-9]+)="\)', s))
miss = sorted(m for m in modes if m not in words)
print('모드·인자 %d개, 설명 없는 것 %s %s' % (len(modes), miss, 'MODESOK' if not miss else 'MODESBAD'))
sys.exit(1 if miss else 0)
