# 규칙 대조 시험: JS 기록과 Godot 기록을 이벤트 단위로 비교한다
import json, sys, os
a, b = sys.argv[1], sys.argv[2]
def same(x, y):
    if x in (None, 0, False) and y in (None, 0, False): return True
    if isinstance(x, (int, float)) and isinstance(y, (int, float)):
        return abs(x - y) <= 1e-6 * max(1, abs(x), abs(y))
    if isinstance(x, str) and isinstance(y, str):
        if x == y: return True
        xs, ys = x.split(','), y.split(',')
        if len(xs) != len(ys): return False
        for p, q in zip(xs, ys):
            try:
                if abs(float(p) - float(q)) > 2e-4: return False
            except ValueError:
                if p != q: return False
        return True
    return x == y
ok_all = True
for f in sorted(os.listdir(a)):
    if not f.endswith('.json'): continue
    A = json.load(open(os.path.join(a, f)))['log']; B = json.load(open(os.path.join(b, f)))['log']
    bad = None
    for i in range(max(len(A), len(B))):
        x = A[i] if i < len(A) else None; y = B[i] if i < len(B) else None
        if x is None or y is None: bad = (i, x, y); break
        keys = set(x) | set(y)
        diff = [k for k in keys if not same(x.get(k), y.get(k))]
        if diff: bad = (i, x, y, diff); break
    if bad:
        ok_all = False
        print('FAIL', f, 'at', bad[0], 'of', len(A), len(B))
        print('  JS:', json.dumps(bad[1], ensure_ascii=False)[:400])
        print('  GD:', json.dumps(bad[2], ensure_ascii=False)[:400])
        if len(bad) > 3: print('  diff keys:', bad[3])
    else:
        print('PASS', f, len(A), 'events')
print('ALL PASS' if ok_all else 'SOME FAIL')
sys.exit(0 if ok_all else 1)
