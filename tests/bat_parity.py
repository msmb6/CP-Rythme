# tools/test_all.sh(리눅스·맥)과 tools/test_all.bat(Windows)이 같은 Godot 시험을 돌리는지 대조한다
# 시험을 비교하는 기준: bot 뒤에 붙는 옵션(이름·shots=·quit= 은 빼고, $i·%%i 같은 반복 변수는 N으로)
# 화면 회귀 그림 판은 sh 쪽은 tests/golden_check.sh 의 run 줄, bat 쪽은 'bot fixed golden' 줄
# python·node·실제 오디오 장치가 있어야 하는 시험은 bat에서 뺀다(아래 SH_ONLY)
import os, re, sys
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
sh = open(os.path.join(root, 'tools', 'test_all.sh'), encoding='utf-8').read()
bat = open(os.path.join(root, 'tools', 'test_all.bat'), encoding='utf-8').read()
gold = open(os.path.join(root, 'tests', 'golden_check.sh'), encoding='utf-8').read()

def sig(tokens):
    out = []
    for t in tokens:
        t = t.strip('"')
        if t.startswith('shots=') or t.startswith('quit=') or not t:
            continue
        t = re.sub(r'\$i|%%i|\$\{i\}', 'N', t)
        out.append(t)
    return ' '.join(sorted(out))

def sh_tests():
    r = set()
    for m in re.finditer(r'(?:^|[;(&|]\s*|do\s+[^;]*;\s*)bot\s+(\S+)\s+([^&|;)\n]*)', sh, re.M):
        name, rest = m.group(1), m.group(2)
        r.add(sig(rest.split()))
    for m in re.finditer(r'^run\s+(gp=[^&\n]*)', gold, re.M):
        r.add(sig(('fixed golden ' + m.group(1)).split()))
    return r

def bat_tests():
    r = set()
    for m in re.finditer(r'call :run\s+(\S+)\s+([^\n]*)', bat):
        r.add(sig(m.group(2).split()))
    for m in re.finditer(r'-- bot (fixed golden [^>\n]*)>', bat):
        r.add(sig(m.group(1).split()))
    return r

SH_ONLY = {'sync'}  # 효과음 박자 분석은 python 이 필요(bat은 녹음만 한다 — 아래 bat 에도 sync 가 있으면 같다고 본다)
a, b = sh_tests(), bat_tests()
only_sh = sorted(x for x in a - b if x not in SH_ONLY)
only_bat = sorted(b - a)
print('sh 시험 %d개, bat 시험 %d개' % (len(a), len(b)))
for x in only_sh:
    print('  bat에 없음:', x)
for x in only_bat:
    print('  sh에 없음:', x)
ok = not only_sh and not only_bat
print('BATPARITYOK' if ok else 'BATPARITYBAD')
sys.exit(0 if ok else 1)
