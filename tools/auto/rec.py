# 자동 작업 기록 도구 — 할 일 하나를 끝낼 때마다 한 번 부른다 (Windows·리눅스 둘 다, git 이 PATH 에 있어야 함)
#   python tools/auto/rec.py <TODO번호> <CHANGELOG번호> "<커밋 제목>" "<TODO 결과>" "<CHANGELOG 바꾼 내용>" "<바꾼 파일>"
#     1) TODO.md 의 "<번호>. [ ]" 를 [x] 로 바꾸고 결과 줄을 붙인 뒤, 그 항목을 TODO_완료.md 끝으로 옮긴다
#     2) 모든 변경을 "<번호>: <제목>" 으로 커밋
#     3) CHANGELOG_auto.md 에 한 줄(번호 | TODO | 바꾼 내용 | 파일 | 커밋 | 되돌릴 커밋 번호 — 하는 법은 표 위 안내)을 더하고 "기록 <번호>" 로 커밋
#   python tools/auto/rec.py --skip <TODO번호> "<되돌린 이유>"
#     같은 문제로 세 번 실패해 작업 전으로 되돌린 항목: [~] 로 바꾸고 이유를 적어 TODO_완료.md 로 옮긴 뒤 커밋
#   주의: "바꾼 내용" 칸 안에 ' | ' 를 넣지 말 것(표 칸이 하나 늘어남)
#   저장소 위치: 이 파일에서 두 단계 위(tools/auto/ → 저장소). 다른 곳이면 환경 변수 CP_REPO
import os, subprocess, sys
R = os.environ.get('CP_REPO') or os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
def git(*a):
    return subprocess.run(['git', '-C', R, *a], capture_output=True, text=True, encoding='utf-8')
def rd(p):
    return open(os.path.join(R, p), encoding='utf-8').read()
def wr(p, s):
    open(os.path.join(R, p), 'w', encoding='utf-8', newline='\n').write(s)
def take(no, mark, note):
    L = rd('TODO.md').split('\n')
    i = next((k for k, l in enumerate(L) if l.startswith(no + '. [ ]')), None)
    if i is None:
        sys.exit('TODO.md 에서 "%s. [ ]" 를 찾지 못함' % no)
    L[i] = L[i].replace(no + '. [ ]', no + '. ' + mark, 1)
    j = i + 1
    while j < len(L) and L[j].startswith('   '):
        j += 1
    block = L[i:j] + ['   — ' + note]
    del L[i:j]
    wr('TODO.md', '\n'.join(L))
    d = rd('TODO_완료.md').rstrip('\n') + '\n' + '\n'.join(block) + '\n'
    wr('TODO_완료.md', d)
def commit(msg):
    git('add', '-A')
    r = git('commit', '-q', '-m', msg)
    if r.returncode != 0:
        sys.exit('커밋 실패: ' + r.stdout + r.stderr)
    return git('rev-parse', '--short', 'HEAD').stdout.strip()
if sys.argv[1:2] == ['--skip']:
    no, why = sys.argv[2:4]
    take(no, '[~]', '되돌림: ' + why)
    print('되돌린 항목 기록', no, commit('%s: 되돌림 — %s' % (no, why[:60])))
    sys.exit()
no, cl, title, result, change, files = sys.argv[1:7]
if ' | ' in change:
    sys.exit('바꾼 내용 칸에 " | " 가 들어 있음 — 표가 깨지니 빼고 다시')
take(no, '[x]', '결과: ' + result)
h = commit('%s: %s' % (no, title))
c = rd('CHANGELOG_auto.md').rstrip('\n')
c += '\n| %s | %s | %s | %s | %s | `%s` |\n' % (cl, no, change, files, h, h)
wr('CHANGELOG_auto.md', c)
print('기록함', no, cl, h, commit('기록 ' + cl))
