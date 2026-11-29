# 배포용 압축 파일 만들기 (CurseForge 업로드용)
#   python tools/make_release.py  ->  Releases/MiniAtlasLootCompact-<버전>.zip
# 압축 안 맨 위에 MiniAtlasLootCompact/ 폴더 하나 (풀면 바로 AddOns 에 넣을 수 있게). 경로 구분자는 / (zip 표준)
import os, re, sys, zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ADDON = 'MiniAtlasLootCompact'
SRC = os.path.join(ROOT, ADDON)
SKIP_DIRS = {'__pycache__', '.git'}
SKIP_EXT = {'.pyc', '.bak', '.zip'}

toc = open(os.path.join(SRC, ADDON + '.toc'), encoding='utf-8-sig').read()
m = re.search(r'^## Version:\s*(\S+)', toc, re.M)
if not m:
    sys.exit('toc 에 ## Version 이 없습니다')
version = m.group(1)

# toc 에 적힌 lua 파일이 다 있는지 먼저 확인
listed = [l.strip() for l in toc.splitlines() if l.strip() and not l.startswith('#')]
missing = [f for f in listed if not os.path.isfile(os.path.join(SRC, f))]
if missing:
    sys.exit('toc 에 있는데 파일이 없음: %s' % ', '.join(missing))

out_dir = os.path.join(ROOT, 'Releases')
os.makedirs(out_dir, exist_ok=True)
out = os.path.join(out_dir, '%s-%s.zip' % (ADDON, version))
files = []
for dirpath, dirnames, filenames in os.walk(SRC):
    dirnames[:] = sorted(d for d in dirnames if d not in SKIP_DIRS and not d.startswith('.'))
    for f in sorted(filenames):
        if f.startswith('.') or os.path.splitext(f)[1].lower() in SKIP_EXT:
            continue
        full = os.path.join(dirpath, f)
        files.append((full, ADDON + '/' + os.path.relpath(full, SRC).replace(os.sep, '/')))

with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for full, arc in files:
        z.write(full, arc)

print(out)
for _, arc in files:
    print('  ' + arc)
