# 효과음 박자 측정. 곡 층 0의 녹음을 원본 층 파일과 상호상관으로 맞춰 녹음 위치 → 곡 시간을 정확히 구하고,
# 효과음 녹음에서 각 효과음이 시작한 곡 시간과 계획한 박(at)을 비교한다.
# 사용: python3 sync_analyze.py 녹음폴더 프로젝트폴더
import json, sys, wave, subprocess
import numpy as np
d, proj = sys.argv[1], sys.argv[2]
def rd(p):
    w = wave.open(p); sr = w.getframerate(); n = w.getnframes(); ch = w.getnchannels()
    x = np.frombuffer(w.readframes(n), dtype=np.int16).astype(np.float32) / 32768
    return x.reshape(-1, ch).mean(1), sr
mu, sr = rd(d + '/sync_music.wav'); sf, _ = rd(d + '/sync_sfx.wav')
raw = subprocess.run(['ffmpeg', '-loglevel', 'error', '-i', proj + '/audio/music/road_0.ogg', '-f', 's16le', '-ac', '1', '-ar', str(sr), '-'], capture_output=True).stdout
ref = np.frombuffer(raw, dtype=np.int16).astype(np.float32) / 32768
L = len(ref)
# 녹음 앞 3초를 원본 층(두 번 이어 붙인 것)에서 찾는다
seg = mu[sr:sr * 4]; big = np.concatenate([ref, ref])
n = 1 << int(np.ceil(np.log2(len(big) + len(seg))))
c = np.fft.irfft(np.fft.rfft(big, n) * np.conj(np.fft.rfft(seg, n)), n)[:len(big) - len(seg)]
off = int(np.argmax(c))  # 녹음 샘플 sr ↔ 원본 샘플 off
plan = json.load(open(d + '/sync_plan.json')); P = plan['list']
def song_of(i):  # 녹음 샘플 → 곡 시간 (한 바퀴 안에서)
    return ((off + (i - sr)) % L) / sr
env = np.abs(sf); ons = []; i = 0
while i < len(env):
    if env[i] > .05:  # 0.005로 하면 Vorbis 프리에코(소리 직전 몇 ms의 옅은 번짐)를 잡는다
        ons.append(i); i += int(sr * plan['bar'] * .6)
    else:
        i += 1
Ls = L / sr; errs = []
for k, o in enumerate(ons[:len(P)]):
    s = song_of(o); want = P[k]['at'] % Ls
    e = ((s - want + Ls / 2) % Ls - Ls / 2) * 1000 - 120.0 * 0  # 효과음 파일의 소리 시작 = 무음(LEAD) 뒤
    errs.append(e)
    print('%2d %-4s 미리 %2.0fms  오차 %+6.1f ms' % (k, P[k]['kind'], P[k]['early'] * 1000, e))
print('상관 최고점 위치', off, ' 평균 %+.1f ms  최대 |오차| %.1f ms' % (np.mean(errs), max(abs(e) for e in errs)))
