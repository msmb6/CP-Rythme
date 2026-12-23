# 곡 층 루프 이음매 검사: 길이 비, 끝→처음 이음매의 튐
import subprocess, json, numpy as np, os, sys
root = os.path.join(os.path.dirname(__file__), '..')
meta = {"road": 756000, "king": 672000, "fire": 682839, "moon": 604800}
def dec(p):
    raw = subprocess.run(['ffmpeg', '-loglevel', 'error', '-i', p, '-f', 's16le', '-ac', '2', '-ar', '44100', '-'], capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.int16).astype(np.float32).reshape(-1, 2) / 32768
bad = 0
for song in ["road", "king", "fire", "moon"]:
    lens = []
    for s in range(4):
        x = dec(os.path.join(root, 'audio', 'music', f'{song}_{s}.ogg')); lens.append(len(x))
        # 이음매: 끝 샘플과 첫 샘플의 차이를, 곡 안의 이웃 샘플 차이 분포와 비교
        d = np.abs(np.diff(x, axis=0)).max(1); seam = np.abs(x[0] - x[-1]).max()
        p999 = np.percentile(d, 99.9)
        ok = seam <= max(p999, 1e-3) * 1.5
        bad += not ok
        print(f'{song}_{s}: {len(x)} 샘플, 이음매 {seam:.4f}, 곡 안 99.9% {p999:.4f} {"OK" if ok else "튐!"}')
    r = [l / lens[0] for l in lens]
    want0 = meta[song]
    ratio_ok = lens[0] == lens[1] and lens[2] == lens[3] == 2 * lens[0] or abs(lens[2] - 2 * lens[0]) <= 1
    print(f'  길이 {lens} 비 {[round(v, 6) for v in r]} 기대 {want0} {"OK" if ratio_ok and lens[0] == want0 else "다름"}')
    bad += not (ratio_ok and abs(lens[0] - want0) <= 1)
print('문제', bad)
