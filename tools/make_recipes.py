# 던전 탭 "던전 공용 도안" 줄의 데이터 만들기
#   python tools/make_recipes.py  ->  MiniAtlasLootCompact/Extra_RecipeData.lua
#
# 원본 AtlasLoot Continued 의 AtlasLootContinued_Data/source-forever-recipes.lua 에는 "어느 전리품 페이지에도 없는
# Forever 도안이 어디서 나오는지"가 있다 (zones = 나오는 던전, drops = 나오는 몹과 그 지역). 원본은 이것을 툴팁에만 쓰고,
# 원본 Sources.lua 의 지역 변수에 넣어 두어 다른 애드온이 게임 안에서 읽을 수 없다 (원본이 우리보다 먼저 불러온다).
# 그래서 같은 사실(도안 번호, 던전 지역 번호, 몹 영어 이름)을 여기서 옮겨 적는다. 원본 GPL v2, 우리도 GPL v2.
# 전문기술 번호와 숙련도는 원본 AtlasLootContinued/Data/Recipe.lua 에서.
# 던전 지역 번호는 원본 던전 데이터(DungeonsAndRaids 의 data.lua, data-forever.lua)의 MapID 와 맞는 것만 남긴다.
#
# 그리고 원본 던전 페이지(data-forever.lua) 보스 표에 올라간 Forever 도안 가운데 "공용 묶음"으로 보이는 것도 넣는다.
#   원본은 와우헤드에 그 도안을 떨군 기록이 있는 보스 한두 명에게만 붙인다 (예: 죽음의 폐광 스니드·쿠키의 Plans: Veteran's Gloves).
#   같은 부위 묶음이 던전 여러 보스에 흩어져 있어 실제로는 던전 공용 드랍으로 보인다 (NeedRoll 도 던전 보스 전체에 붙인다).
#   규칙: 아이템 번호 200000 이상(클래식 것 제외), 전문기술 대장기술·가죽세공·재봉술, 이름이 Blueprint 가 아님(캠핑 도면은 보스 고유),
#         일반몹(ExtraList) 표에만 있는 것 제외. 줄 끝에 원본이 붙인 보스 { NPC 번호, 영어 이름 } 를 적는다 (화면에 "기록" 으로 보여 줌).
#
# 원본 위치는 환경변수 ADDONS_DIR (기본: 게임 AddOns 폴더). AtlasLoot 업데이트 때 다시 돌린다.
import os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ADDONS = os.environ.get('ADDONS_DIR', r'D:\Game\BattleNet\World of Warcraft\_forever_\Interface\AddOns')
OUT = os.path.join(ROOT, 'MiniAtlasLootCompact', 'Extra_RecipeData.lua')
BAND_PROF = (2, 3, 8)   # 대장기술, 가죽세공, 재봉술

def read(*parts):
    return open(os.path.join(ADDONS, *parts), encoding='utf-8').read()

toc = read('AtlasLootContinued', 'AtlasLootContinued_Camelot.toc')
version = re.search(r'^## Version:\s*(\S+)', toc, re.M).group(1)

# 던전 지역 번호 (원본 던전 데이터의 MapID)
maps = set()
for name in ('data.lua', 'data-forever.lua'):
    maps |= {int(x) for x in re.findall(r'\bMapID\s*=\s*(\d+)', read('AtlasLootContinued_DungeonsAndRaids', name))}
if len(maps) < 15:
    sys.exit('던전 MapID 가 너무 적음 (%d)' % len(maps))

# 도안 -> (전문기술 번호, 숙련도), 영어 이름(주석). 원본 Recipe.lua: [도안] = { 전문기술, 숙련도, 제작 주문 }, -- 이름
recipe, recipeName = {}, {}
for i, p, sk, rest in re.findall(r'^\s*\[(\d+)\]\s*=\s*\{\s*(\d+),\s*(\d+),\s*\d+\s*\},?(.*)$',
                                 read('AtlasLootContinued', 'Data', 'Recipe.lua'), re.M):
    recipe[int(i)] = (int(p), int(sk))
    n = re.search(r'--\s*(.*\S)', rest)
    recipeName[int(i)] = n.group(1) if n else ''

src = read('AtlasLootContinued_Data', 'source-forever-recipes.lua')
lines = [l for l in src.splitlines() if l.startswith('[')]
if len(lines) < 100:
    sys.exit('도안 줄이 너무 적음 (%d)' % len(lines))

byZone = {}      # 지역 -> [(도안, 몹 이름 또는 None, [(보스 NPC, 보스 이름)] 또는 None)]
missing = []
for l in lines:
    m = re.match(r'\[(\d+)\] = \{(.*)\}, --', l)
    if not m:
        sys.exit('모르는 줄 모양: ' + l[:120])
    item, body = int(m.group(1)), m.group(2)
    places = []
    z = re.search(r'\bzones = \{([^}]*)\}', body)
    if z:
        places += [(int(x), None) for x in z.group(1).split(',')]
    d = re.search(r'\bdrops = \{((?:\s*\{\d+, "[^"]*"\},?)+)\s*\}', body)
    if 'drops =' in body and not d:
        sys.exit('drops 를 못 읽음: ' + l[:120])
    if d:
        places += [(int(zone), npc) for zone, npc in re.findall(r'\{(\d+), "([^"]*)"\}', d.group(1))]
    places = [(zone, npc) for zone, npc in places if zone in maps]
    if not places:
        continue
    if item not in recipe:
        missing.append(item)
        continue
    for zone, npc in places:
        lst = byZone.setdefault(zone, [])
        if not any(r[0] == item for r in lst):
            lst.append((item, npc, None))

# 원본 던전 페이지 보스 표의 공용 묶음 도안
dr = read('AtlasLootContinued_DungeonsAndRaids', 'data-forever.lua')
blocks = re.split(r'\ndata\["', dr)
if len(blocks) < 20:
    sys.exit('던전 페이지가 너무 적음 (%d)' % len(blocks))
seen = {}        # (지역, 도안) -> {보스 NPC: 이름}
for b in blocks[1:]:
    m = re.search(r'\bMapID\s*=\s*(\d+)', b)
    if not m or int(m.group(1)) not in maps:
        continue
    zone = int(m.group(1))
    for boss in re.split(r'\n\t\t\{', b)[1:]:
        if re.search(r'\bExtraList\s*=\s*true', boss):
            continue
        nm = re.search(r'name = AL\["([^"]+)"\]', boss)
        npc = re.search(r'\bnpcID\s*=\s*\{?\s*(\d+)', boss)
        if not nm or not npc:
            continue
        for i in re.findall(r'\{\s*\d+,\s*(\d+)\s*[,}]', boss):
            i = int(i)
            if i < 200000 or i not in recipe or recipe[i][0] not in BAND_PROF or recipeName[i].startswith('Blueprint'):
                continue
            seen.setdefault((zone, i), {})[int(npc.group(1))] = nm.group(1)
band = 0
for (zone, item), bosses in sorted(seen.items()):
    lst = byZone.setdefault(zone, [])
    if any(r[0] == item for r in lst):
        continue
    lst.append((item, None, sorted(bosses.items())))
    band += 1
if band < 30:
    sys.exit('보스 표에서 찾은 공용 묶음 도안이 너무 적음 (%d): 원본 파일 모양이 바뀌었는지 확인' % band)

def lua_str(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'

out = []
w = out.append
w('-- 던전 탭 "던전 공용 도안" 줄의 데이터. 자동 생성 파일: tools/make_recipes.py 로 다시 만든다. 손으로 고치지 말 것.')
w('-- 출처: AtlasLoot Continued %s 의 AtlasLootContinued_Data/source-forever-recipes.lua (어느 전리품 페이지에도 없는 Forever 도안이' % version)
w('-- 나오는 던전·몹, 원본은 툴팁에만 씀) + Data/Recipe.lua (전문기술 번호, 숙련도). 원본 던전 데이터의 MapID 와 맞는 지역만.')
w('-- 그리고 원본 던전 페이지 보스 표에 한두 보스로만 올라간 Forever 공용 묶음 도안 (대장기술·가죽세공·재봉술, Blueprint 제외, 일반몹 표 제외).')
w('--   [던전 지역 번호] = { { 도안, 전문기술 번호, 숙련도, 몹 영어 이름(그 몹만 떨굴 때) 또는 nil, 원본이 붙인 보스 { { NPC, 영어 이름 }, ... } }, ... }')
w('local _, ns = ...')
w('')
w('ns.RECIPE_ZONES = {')
total = 0
for zone in sorted(byZone):
    rows = sorted(byZone[zone], key=lambda r: (recipe[r[0]][0], recipe[r[0]][1], r[0]))
    w('\t[%d] = {' % zone)
    for item, npc, bosses in rows:
        p, sk = recipe[item]
        extra = ''
        if bosses:
            extra = ', nil, { %s }' % ', '.join('{ %d, %s }' % (n, lua_str(name)) for n, name in bosses)
        elif npc:
            extra = ', ' + lua_str(npc)
        w('\t\t{ %d, %d, %d%s },' % (item, p, sk, extra))
        total += 1
    w('\t},')
w('}')
open(OUT, 'w', encoding='utf-8', newline='\n').write('\n'.join(out) + '\n')
print('%s: 던전 %d곳, 줄 %d (보스 표에서 가져온 공용 묶음 %d) (AtlasLoot %s)' % (OUT, len(byZone), total, band, version))
if missing:
    print('Recipe.lua 에 없어서 뺀 도안:', missing)
