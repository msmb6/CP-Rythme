"""창을 띄우지 않고 3~4분에 끝나는 시험 묶음. 게임을 고칠 때마다 이것부터 돌린다. (Windows·리눅스·mac)

  python tools/fast_test.py                        Godot를 알아서 찾아 모두 돌린다
  python tools/fast_test.py <godot 실행 파일>       자리를 알려 줄 때
  python tools/fast_test.py <godot> 보스 도감        이름에 그 말이 든 것만

- 고정 시계로 화면 없이 빨리 돌린다: 창도 소리도 나오지 않고, 사용자의 저장 파일도 건드리지 않는다
- 줄마다 PASS / FAIL / SKIP, 끝에 "실패 0"이면 정상(끝낼 때의 코드도 실패 수). 실패한 것의 기록은 마지막 줄의 폴더에 있다
- 화면이 어떻게 보이는지는 모른다. 그림이나 자리를 바꿨으면 게임을 켜서 눈으로 보고, 픽셀까지 견주려면 tests/golden_check.sh
- 파이썬 말고 필요한 것은 없다. node가 있으면 규칙 대조를, Pillow·NumPy·fontTools가 있으면 그림·글꼴 검사를 더 한다(없으면 SKIP)
"""
import glob, os, re, shutil, subprocess, sys, tempfile, time

P = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FALL = 'fixed fallcheck glass quit=280 '
# 이름, 봇에게 주는 말(tests/testbot.gd 맨 위에 설명), 나와야 하는 글과 줄 수
T = [
    ('악구 26개 연출', 'fixed fx', [(r'REPORT fx \w+ ok', 26)]),
    ('필살기 11종', 'fixed ultfx', [('ULTOK', 11)]),
    ('화면 흐름', 'fixed flow quit=90', [('FLOWFAIL=0', 1)]),
    ('곡 시계', 'fixed clock', [('bad=0', 1)]),
    ('곡 네 층이 함께 시작', 'fixed layers', [('LAYEROK', 1)]),
    ('스테이지마다 다른 곡 (2스테이지)', 'fixed songs stage=1 quit=400', [('SONGSOK', 1)]),
    ('스테이지마다 다른 곡 (5스테이지)', 'fixed songs stage=4 quit=400', [('SONGSOK', 1)]),
    ('곡·효과음 음량', 'fixed volume quit=400', [('VOLOK', 1)]),
    ('디버그 모드', 'fixed debugcheck quit=400', [('DEBUGOK', 1)]),
    ('키 입력', 'fixed keys quit=400', [('KEYSOK', 1)]),
    ('쉼표', 'fixed pause quit=400', [('REPORT pause', 1)]),
    ('악구 직후 쉼표', 'fixed pausephrase pausev quit=400', [('PAUSEVOK', 1)]),
    ('보스 쓰러짐 (여왕, 발도 성공)', FALL + 'stage=2', [('FALLOK', 1), ('발도 성공', 1)]),
    ('보스 쓰러짐 (음양사, 발도 성공)', FALL + 'stage=5', [('FALLOK', 1), ('발도 성공', 1)]),
    ('보스 발도 실패하면 그냥 쓰러짐', FALL + 'stage=2 qtefail', [('FALLOK', 1), ('발도 실패', 1)]),
    ('보스 발도 중 쉼표', FALL + 'stage=2 qtepause', [('QTEPAUSEOK', 1)]),
    ('보스 발도 도중 처음 화면으로', 'fixed qtequit late glass stage=2 quit=280', [('QTEQUITOK', 1)]),
    ('엔딩에서 결과, 새 판까지', 'fixed winflow glass stage=5 quit=280', [('WINFLOWOK', 1)]),
    ('컷인 그림 8장', 'fixed cutshot', [('CUTOK', 1)]),
    ('도감 모든 칸, 글자 겹침', 'fixed book textbox quit=290', [('BOOKOK', 1), ('TEXTOK', 1)]),
    ('손맛 (없을 때와 있을 때가 정말 다른지)', 'fixed juice textbox quit=280', [('JUICEOK', 1), ('TEXTOK', 1)]),
    ('쉼표에서 돌아올 때 세 박을 셈', 'fixed countin glass stage=0 quit=200', [('COUNTOK', 1)]),
    ('쓰러지면 곡이 늘어지다 멎음', 'fixed tapecheck stage=0 quit=100', [('TAPEOK', 1)]),
    ('쉼터가 베여 다음 스테이지가 열림', 'fixed glass gateshot stage=0 quit=100', [('GATEOK', 1)]),
    ('마지막 적이 납도에 갈라짐 (1스테이지)', 'fixed glass stage=0 clearshot=9 quit=280', [('CLEAROK', 1)]),
    ('마지막 적이 납도에 갈라짐 (5스테이지)', 'fixed glass stage=4 clearshot=9 quit=280', [('CLEAROK', 1)]),
    ('글자 겹침 (1스테이지)', 'fixed textbox stage=0 quit=70', [('TEXTOK', 1)]),
    ('글자 겹침 (마지막 보스)', 'fixed textbox stage=5 quit=60', [('TEXTOK', 1)]),
    ('안내 글', 'fixed hints textbox quit=400', [('HINTSOK', 1), ('TEXTOK', 1)]),
    ('처음 화면 설명 글', 'fixed gtip textbox quit=400', [('GTIPOK', 1), ('TEXTOK', 1)]),
    ('쓰러진 화면 도움말', 'fixed deadtip textbox quit=400', [('DEADTIPOK', 1), ('TEXTOK', 1)]),
    ('처음 하는 사람 흉내 두 판', 'fixed novice=2 easy textbox nseed=5 stage=2', [('NOVICE 2', 1), ('TEXTOK', 1)]),
    ('달의 시험', 'fixed dare quit=400', [('DAREOK', 1)]),
    ('수련 영구 강화', 'fixed traincheck textbox quit=60', [('TRAINOK', 1), ('TEXTOK', 1)]),
    ('적 체력 공식', 'fixed deep quit=400', [('DEEPOK', 1)]),
    ('아무 키나 마구 누르기 (2스테이지)', 'fixed monkey=1 stage=1 quit=150', [('MONKEYOK', 1)]),
    ('넘어가는 때마다 마구 누르기 (3스테이지 보스부터)', 'fixed glass monkey=4 mkturn stage=2 quit=200', [('MONKEYOK', 1)]),
    ('넘어가는 때마다 마구 누르기 (마지막 보스)', 'fixed glass monkey=5 mkturn stage=5 quit=150', [('MONKEYOK', 1)]),
    ('터치', 'fixed touch touchpause quit=400', [('TOUCHOK', 1), ('TPAUSEOK', 1)]),
] + [('스테이지 %d 자동 연주' % (i + 1), 'fixed glass stage=%d quit=60' % i, []) for i in range(6)]


def find_godot(a):
    """콘솔판(글자 결과를 돌려주는 실행 파일)을 고른다. 보통 것을 받았으면 옆의 콘솔판을 찾는다"""
    if a:
        c = re.sub(r'(?<!_console)\.exe$', '_console.exe', a)
        return c if os.path.exists(c) else a
    L = [os.environ.get('GODOT', '')]
    for d in (os.path.join(P, '..', '..', 'Godot'), os.path.join(P, '..', 'godot'), r'D:\Cluade\Godot'):
        L += sorted(glob.glob(os.path.join(d, '**', 'Godot_v4.8*console.exe'), recursive=True))
    L += [shutil.which('godot') or '']
    return next((x for x in L if x and os.path.exists(x)), None)


def main():
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(errors='replace', line_buffering=True)
    a = sys.argv[1:]
    g = find_godot(a.pop(0) if a and (os.path.exists(a[0]) or shutil.which(a[0])) else None)
    if not g:
        sys.exit('Godot 4.8 콘솔판을 찾지 못했다. 자리를 적어 준다: python tools/fast_test.py "D:\\...\\Godot_v4.8-stable_win64_console.exe"')
    if not os.path.exists(g):
        g = shutil.which(g) or g
    D = tempfile.mkdtemp(prefix='cp_fast_')
    env = {**os.environ, 'PYTHONUTF8': '1'}
    res = {'PASS': 0, 'FAIL': 0, 'SKIP': 0}
    t0 = time.time()
    want = lambda n: not a or any(x in n for x in a)

    def say(r, n, why='', sec=None):
        res[r] += 1
        print('%s  %s%s%s' % (r, n, ' (%.0f초)' % sec if sec and sec > 9 else '', '  <- ' + why if why else ''))

    def run(cmd, log, limit=240):
        """돌리고 (코드, 글). 시간이 넘으면 코드 None"""
        try:
            r = subprocess.run(cmd, cwd=P, env=env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=limit)
            c, o = r.returncode, r.stdout
        except subprocess.TimeoutExpired as e:
            c, o = None, e.stdout or b''
        o = o.decode('utf-8', 'replace')
        with open(os.path.join(D, log + '.log'), 'w', encoding='utf-8') as f:
            f.write(o)
        return c, o

    print('Godot:', g)
    c, o = run([g, '--headless', '--path', P, '--import'], '가져오기', 1200)
    if 'v4.8' not in o:
        print('  주의: Godot 4.8의 글자 결과가 보이지 않는다. 콘솔판(이름에 _console)인지, 4.8인지 확인')
    # 스크립트에 오타가 있으면 게임이 꺼지지 않고 멈춰 있으므로, 먼저 하나씩 읽혀 본다
    for f in sorted(glob.glob(os.path.join(P, 'scripts', '*.gd'))) + [os.path.join(P, 'tests', 'testbot.gd')]:
        r = os.path.relpath(f, P).replace(os.sep, '/')
        o += run([g, '--headless', '--path', P, '--check-only', '--script', 'res://' + r], '읽기_' + os.path.basename(f))[1]
    L = o.splitlines()
    bad = [(x.strip() + '  ' + (L[k + 1].strip() if k + 1 < len(L) else '')) for k, x in enumerate(L) if 'SCRIPT ERROR' in x or 'Error importing' in x]
    say('FAIL' if bad or c != 0 else 'PASS', '가져오기와 코드 읽기', '' if c == 0 else '끝낸 코드 %s' % c)
    if bad:
        print('\n'.join('      ' + x[:200] for x in list(dict.fromkeys(bad))[:8]))
        print('코드 오류부터 고친다. 이대로면 게임이 켜지지 않아 나머지 시험은 돌리지 않았다  (기록: %s)' % D)
        sys.exit(1)

    late = 0
    for i, (n, opt, need) in enumerate(T):
        if not want(n):
            continue
        s = time.time()
        for again in (0, 1):
            c, o = run([g, '--headless', '--path', P, '--audio-driver', 'Dummy', '--fixed-fps', '60', '--', 'bot'] + opt.split(), '%02d_%s' % (i + 1, re.sub(r'[^\w]+', '_', n)))
            if c == 0 or c is None or 'SCRIPT ERROR' in o:
                break  # 엔진이 그냥 꺼진 것(아주 드물게 있음, HANDOFF '알려진 버그')만 한 번 더
        why = ''
        if c is None:
            why = '4분 안에 끝나지 않음'
        elif 'SCRIPT ERROR' in o:
            why = next(x for x in o.splitlines() if 'SCRIPT ERROR' in x).strip()[:120]
        elif c != 0:
            why = '엔진이 꺼짐(코드 %s, 두 번)' % c
        else:
            k = next((m for m, cnt in need if len(re.findall(m, o)) < cnt), None)
            if k:
                why = '"%s"가 %d번 나와야 하는데 %d번' % (k, dict(need)[k], len(re.findall(k, o)))
        say('FAIL' if why else 'PASS', n, why, time.time() - s)
        late = late + 1 if c is None else 0
        if late == 2:
            print('두 번 이어서 끝나지 않아 멈춘다. 기록의 마지막 줄을 본다: ' + D)
            sys.exit(1)

    # 옛 JS 규칙과 같은지 (node가 있을 때)
    if want('규칙 대조'):
        node, R = shutil.which('node'), os.path.join(P, 'tests', 'rules')
        if not node:
            say('SKIP', '규칙 대조', 'node가 없음')
        else:
            js, gd, ult = os.path.join(D, 'js'), os.path.join(D, 'gd'), os.path.join(D, 'ult.json')
            os.makedirs(js), os.makedirs(gd)
            run([node, os.path.join(R, 'run_js.js'), js], '규칙_js')
            run([g, '--headless', '--path', P, '--script', 'res://tests/rules/run_gd.gd', '--', js, gd], '규칙_gd')
            o1 = run([sys.executable, os.path.join(R, 'compare.py'), js, gd], '규칙_대조')[1]
            run([node, os.path.join(R, 'ult_js.js'), ult], '규칙_필살js')
            o2 = run([g, '--headless', '--path', P, '--script', 'res://tests/rules/ult_gd.gd', '--', ult], '규칙_필살gd')[1]
            ok = 'ALL PASS' in o1 and 'diff 0' in o2
            say('PASS' if ok else 'FAIL', '규칙 대조 (옛 JS 규칙과 같음)', '' if ok else '사용자가 허락한 규칙 변경이면 tests/rules/core_src.js도 똑같이 바꾼다')

    for n, f, mods in (('글꼴에 없는 글자', 'tests/font_check.py', 'fontTools'), ('시트 프레임', 'tests/sprites/check_frames.py', 'PIL numpy'),
                       ('적 시트 체력바 높이', 'tests/sprites/enemy_cells.py', 'PIL numpy'), ('발도 검격 시트', 'tests/sprites/iai_cut_check.py', 'PIL'),
                       ('시험 모드 설명', 'tests/bot_modes_check.py', '')):
        if not want(n):
            continue
        miss = [m for m in mods.split() if run([sys.executable, '-c', 'import ' + m], '있는지')[0] != 0]
        if miss:
            say('SKIP', n, '파이썬 꾸러미가 없음: python -m pip install pillow numpy fonttools')
            continue
        c, o = run([sys.executable, os.path.join(P, *f.split('/'))], os.path.basename(f))
        say('PASS' if c == 0 else 'FAIL', n, '' if c == 0 else (o.strip().splitlines() or ['?'])[-1][:120])

    print('실패 %d · 통과 %d · 건너뜀 %d · %.0f초  (기록: %s)' % (res['FAIL'], res['PASS'], res['SKIP'], time.time() - t0, D))
    sys.exit(min(res['FAIL'], 100))


if __name__ == '__main__':
    main()
