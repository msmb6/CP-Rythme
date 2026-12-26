# 오프닝 음량 확인: 게임이 녹음한 오프닝(op_rec.wav, bot opvol)이 원본 파일보다 약 4dB 크고(→ 1스테이지 기본 층과 비슷), 봉우리가 -1dBFS를 넘지 않는지
# 사용: python3 tests/opvol_check.py <op_rec.wav가 있는 폴더> [프로젝트 폴더]
import subprocess, sys, os
d = sys.argv[1]; root = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(__file__), '..')
def meas(args):
    o = subprocess.run(['ffmpeg', '-nostats'] + args + ['-af', 'ebur128=peak=true:framelog=quiet', '-f', 'null', '-'], capture_output=True, text=True).stderr
    L = [l.strip() for l in o.splitlines()]
    I = float([l for l in L if l.startswith('I:')][-1].split()[1])
    P = float([l for l in L if l.startswith('Peak:')][-1].split()[1])
    return I, P
# 녹음은 오프닝이 막 시작된 순간부터 — 앞 10초끼리 견준다(녹음 시작이 몇 프레임 늦을 수 있어 0.2초 건너뜀)
ri, rp = meas(['-ss', '0.2', '-t', '10', '-i', os.path.join(d, 'op_rec.wav')])
oi, op = meas(['-t', '10', '-i', os.path.join(root, 'audio', 'music', 'opening.ogg')])
gain = ri - oi
ok = 3.0 <= gain <= 5.0 and rp <= -0.8
print('오프닝 앞 10초: 원본 %.1f LUFS(봉우리 %.1fdBFS) → 게임 %.1f LUFS(봉우리 %.1fdBFS), %+.1fdB %s' % (oi, op, ri, rp, gain, 'OPVOLOK' if ok else 'OPVOLBAD'))
sys.exit(0 if ok else 1)
