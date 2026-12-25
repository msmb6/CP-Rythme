# 내보낸 묶음(.pck, 또는 pck를 품은 .exe) 안의 파일 목록을 읽는다 (Godot 4 PCK 형식 2~4, 4.8은 4)
# 사용: python3 tests/pck_list.py <index.pck|게임.exe>          → 파일 목록
#       python3 tests/pck_list.py <파일> --check                  → 출처·라이선스가 들어 있고 시험·작업 문서·.bak가 없는지 (PCKOK / PCKBAD)
import struct, sys

MAGIC = 0x43504447  # "GDPC"


def read_pck(path):
    f = open(path, 'rb')
    data = f.read()
    start = 0
    if struct.unpack_from('<I', data, 0)[0] != MAGIC:
        # 실행 파일 끝에 붙은 묶음: … [묶음][묶음 크기 u64]["GDPC"]
        if struct.unpack_from('<I', data, len(data) - 4)[0] != MAGIC:
            sys.exit('묶음(GDPC)을 찾지 못함: ' + path)
        size = struct.unpack_from('<Q', data, len(data) - 12)[0]
        start = len(data) - 12 - size
        if struct.unpack_from('<I', data, start)[0] != MAGIC:
            sys.exit('실행 파일 안 묶음 머리가 맞지 않음: ' + path)
    ver, major, minor, patch, flags = struct.unpack_from('<5I', data, start + 4)
    if ver not in (2, 3, 4):
        sys.exit('모르는 묶음 형식 %d' % ver)
    if flags & 1:
        sys.exit('목록이 암호화되어 읽을 수 없음')
    file_base = struct.unpack_from('<Q', data, start + 24)[0]
    if ver >= 3:  # 3·4: 목록이 묶음 끝에 있고 머리에 그 위치가 있다
        dir_off = struct.unpack_from('<Q', data, start + 32)[0] + start
    else:
        dir_off = start + 32 + 16 * 4
    n = struct.unpack_from('<I', data, dir_off)[0]
    p = dir_off + 4
    files = []
    for _ in range(n):
        ln = struct.unpack_from('<I', data, p)[0]
        p += 4
        name = data[p:p + ln].rstrip(b'\0').decode('utf-8')
        p += ln
        off, size = struct.unpack_from('<QQ', data, p)
        p += 16 + 16 + 4  # 위치·크기, md5, 표시
        files.append((name, size))
    if p > len(data):
        sys.exit('목록이 파일 끝을 넘음 — 형식이 다름')
    return (major, minor, patch), files


def main():
    path = sys.argv[1]
    ver, files = read_pck(path)
    names = [n[6:] if n.startswith('res://') else n for n, _ in files]
    if '--check' not in sys.argv:
        for (n, s), short in zip(files, names):
            print('%10d  %s' % (s, short))
        print('파일 %d개 (Godot %d.%d.%d)' % ((len(files),) + ver))
        return
    need = ['CREDITS.md', 'font/OFL.txt', 'licenses/godot_engine.txt']
    bad_pre = ['tests/', 'tools/', '.github/']
    bad_eq = ['TODO.md', 'CHANGELOG_auto.md', 'README.md']
    miss = [x for x in need if x not in names]
    bad = [x for x in names if '.bak' in x or x in bad_eq or any(x.startswith(b) for b in bad_pre)]
    print('파일 %d개 (Godot %d.%d.%d), 빠진 것 %s, 들어가면 안 되는 것 %s %s' % ((len(files),) + ver + (miss, bad[:10], 'PCKOK' if not miss and not bad else 'PCKBAD')))
    sys.exit(0 if not miss and not bad else 1)


main()
