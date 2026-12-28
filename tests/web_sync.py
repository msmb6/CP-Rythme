# 웹판 박자 재기(TODO 303): tests/web_sync.js 의 녹음에서 효과음이 떨어진 곡 시각과, 게임이 아는 곡 시각(시계)의 오차를 구한다
# 사용: python3 tests/web_sync.py 녹음폴더 프로젝트폴더
import json, sys, subprocess
import numpy as np
d, proj = sys.argv[1], sys.argv[2]
I = json.load(open(d + '/clk.json')); sr = I['rate']; a = np.fromfile(d + '/two.f32', dtype='<f4').reshape(-1, 2); mu, sf = a[:, 0], a[:, 1]
raw = subprocess.run(['ffmpeg', '-loglevel', 'error', '-i', proj + '/audio/music/road_0.ogg', '-f', 'f32le', '-ac', '1', '-ar', str(sr), '-'], capture_output=True).stdout
ref = np.frombuffer(raw, dtype='<f4'); L = len(ref); big = np.concatenate([ref, ref])
def find(at): # 녹음의 at 샘플부터 3초가 곡의 어디인지
    seg = mu[at:at + 3 * sr]; n = 1 << int(np.ceil(np.log2(len(big) + len(seg))))
    c = np.fft.irfft(np.fft.rfft(big, n) * np.conj(np.fft.rfft(seg, n)), n)[:L]; k = int(np.argmax(c)); return k, c[k] / (np.linalg.norm(seg) * np.linalg.norm(big[k:k + len(seg)]) + 1e-9)
T = np.array(I['t'][:len(a) // 8192]); at = lambda t: np.interp(t, T, np.arange(len(T)) * 8192.0) # 소리 시계 → 녹음 샘플
plan = json.load(open(d + '/plan.json')); P = plan['list']; Ls = L / sr
c0 = np.array(I['clk']); s0 = int(at(c0[len(c0) // 2, 0])) # 재는 동안의 한가운데
off, q = find(s0); print('곡 자리 찾음: 닮음 %.3f' % q)
song = lambda i: ((off + (i - s0)) % L) / sr # 녹음 샘플 → 실제로 울린 곡 시각
wrap = lambda x: (x + Ls / 2) % Ls - Ls / 2
env = np.abs(sf); ons = []; i = int(at(c0[0, 0]))
while i < len(env):
    if env[i] > .05: ons.append(i); i += int(sr * plan['bar'] * .6)
    else: i += 1
E = []
for k, o in enumerate(ons[:len(P)]): E.append(wrap(song(o) - P[k]['at']) * 1000)
print('효과음이 떨어진 자리 − 박:', ' '.join('%+.1f' % e for e in E), 'ms  평균 %+.1f · 최대 %.1f' % (np.mean(E), np.max(np.abs(E))))
real = np.array([song(at(t)) for t in c0[:, 0]]) # 그 순간 브라우저가 내보내고 있던 곡 시각
M = []
for j, nm in ((1, 'now_song(소리 낼 때 기준)'), (2, 'mix_pos(효과음 시작 계산)'), (3, 'time(판정)')):
    e = wrap(c0[5:-5, j] - real[5:-5]) * 1000; M.append(np.median(e))
    print('%-22s − 실제: 가운데 %+.1f ms, 흔들림(표준편차) %.1f, 범위 %+.1f ~ %+.1f' % (nm, M[-1], e.std(), e.min(), e.max()))
lat = (I['base'] + I['outl']) * 1000 + 6
at_err = max(abs(e) for e, x in zip(E, P) if x['kind'] == 'at') # 미리 예약한 소리. 'near'는 느린 컴퓨터에서 프레임이 박을 지나쳐 부르면 늦을 수 있다
K = [] # 키(TODO 304): 게임이 그 키를 눌렀다고 아는 때 − 정말 누른 때(브라우저 시계, ms)
for v in I.get('keys', []):
    d0 = np.array(I['down']); K.append(v - d0[np.argmin(np.abs(d0 - v))])
if K: print('누른 키 %d번: 게임이 아는 때 − 정말 누른 때 평균 %+.1f ms, 흔들림(표준편차) %.1f, 범위 %+.1f ~ %+.1f' % (len(K), np.mean(K), np.std(K), min(K), max(K)))
ok = len(E) >= 9 and at_err < 5 and abs(M[1]) < 5 and abs(M[2] + lat) < 8 and len(K) > 20 and abs(np.mean(K)) < 3
print('WEBSYNC 예약한 소리 최대 %.1f ms, 곡 시계 %+.1f ms, 판정 시계 %+.1f ms(들리는 때는 %+.1f), 누른 키 %+.1f ms %s' % (at_err, M[1], M[2], -lat, np.mean(K) if K else 999, 'WEBSYNCOK' if ok else 'WEBSYNCBAD'))
sys.exit(0 if ok else 1)
