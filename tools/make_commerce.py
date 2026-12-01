# 평판 탭에 붙이는 "아제로스 상업 관리국 / 듀로타 보급 물류" 페이지 데이터 만들기
#   python tools/make_commerce.py  ->  MiniAtlasLootCompact/Extra_Commerce.lua
#
# 원본 AtlasLoot Continued 에는 Forever 용 이 평판 페이지가 없다 (SoD 페이지 data-sod.lua 는 Forever 에서 안 불러오고 내용도 다름).
# Backorder: Azeroth Commerce Rep Tracker (Legend, GPL-3.0) 애드온이 게임에서 확인한 사실 가운데
# 아이템 번호, 상인의 호의 가격, 요구 숙련도, 도안이 만드는 아이템 번호만 읽어 우리 구조로 다시 쓴다.
# 이름·설명·코드는 가져오지 않는다 (이름은 게임이 준다).
# Backorder 위치는 환경변수 ADDONS_DIR (기본: 게임 AddOns 폴더) 아래 Backorder/.
import os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ADDONS = os.environ.get('ADDONS_DIR', r'D:\Game\BattleNet\World of Warcraft\_forever_\Interface\AddOns')
SRC = os.path.join(ADDONS, 'Backorder')
OUT = os.path.join(ROOT, 'MiniAtlasLootCompact', 'Extra_Commerce.lua')

def read(name):
    return open(os.path.join(SRC, name), encoding='utf-8').read()

toc = read('Backorder.toc')
version = re.search(r'^## Version:\s*(\S+)', toc, re.M).group(1)
data = read('Data.lua')
core = read('Core.lua')

# 도안: ns.RECIPES = { Alchemy = { { item, "name", skill, favor, made, level }, ... }, ... }
body = data[data.index('ns.RECIPES = {'):]
body = body[:body.index('\n}\n')]
recipes = []
for prof, block in re.findall(r'\n    (\w+) = \{(.*?)\n    \},', body, re.S):
    rows = []
    for m in re.finditer(r'\{ (\d+), "(?:[^"\\]|\\.)*", (\d+), (\d+), (nil|\d+), (?:nil|\d+) \}', block):
        item, skill, favor, made = m.group(1), m.group(2), m.group(3), m.group(4)
        rows.append((int(item), int(skill), int(favor), None if made == 'nil' else int(made)))
    lines = len(re.findall(r'^\s+\{ \d+', block, re.M))
    if not rows or len(rows) != lines:
        sys.exit('도안 줄을 다 못 읽음: %s (%d 줄 중 %d)' % (prof, lines, len(rows)))
    recipes.append((prof, rows))
if len(recipes) < 5:
    sys.exit('도안 직업이 너무 적음 (%d)' % len(recipes))

# 진영별: 평판 번호, 영어 이름, 휘장, 장난감, 광고 허가증
sides = {}
for side in ('Alliance', 'Horde'):
    blk = core[core.index('    %s = {' % side):]
    blk = blk[:blk.index('\n    },')]
    def num(k):
        return int(re.search(r'\b%s = (\d+)' % k, blk).group(1))
    sides[side] = {
        'faction': num('faction'),
        'tabard': num('tabard'), 'toy': num('toy'), 'license': num('license'),
    }
mount, pet = map(int, re.search(r'ns\.MOUNT, ns\.PET = (\d+), (\d+)', core).groups())
favor = {int(k): int(v) for k, v in re.findall(r'\[(\d+)\] = (\d+)', re.search(r'ns\.REWARD_FAVOR = \{([^}]*)\}', core).group(1))}

# 평판 이름은 Backorder 에서 읽지 않고 여기 적는다 (게임의 공식 이름).
# 영어: 영어 클라이언트에서 게임이 이름을 안 줄 때와 페이지 영어 이름. 한글: 한국어 클라이언트에서 게임이 안 줄 때만, 확인된 것만
EN_NAME = {'Alliance': 'Azeroth Commerce Authority', 'Horde': 'Durotar Supply and Logistics'}
KO_NAME = {'Alliance': '아제로스 상업 관리국'}

def f(item):
    return str(favor[item]) if item in favor else 'nil'

out = []
w = out.append
w('-- 원본 AtlasLoot Continued 에 없는 평판 페이지: 아제로스 상업 관리국 (얼라이언스) / 듀로타 보급 물류 (호드).')
w('-- 평판 탭 "기타 진영" 맨 끝에 내 진영 것 하나. 가운데 칸: 보상, 직업별 상인의 호의 도안. 아이템 줄 아래에 호의 가격 · 숙련도.')
w('--')
w('-- 지울 때 (원본 AtlasLoot 이 이 평판을 넣으면): 이 파일, MiniAtlasLootCompact.toc 의 "Extra_Commerce.lua" 한 줄과 X-Credits 의 Backorder 부분,')
w('-- tests/test12.py, tools/make_commerce.py, README.md·Docs/DESCRIPTION.md 의 상업 관리국 줄을 지운다.')
w('-- 다른 코드는 그대로 둬도 된다 (Data.AddPage 는 등록이 없으면 아무것도 안 하고, 테스트는 이 파일이 없으면 건너뛴다).')
w('--')
w('-- 자동 생성 파일: tools/make_commerce.py 로 다시 만든다. 손으로 고치지 말 것.')
w('-- 데이터: Backorder: Azeroth Commerce Rep Tracker %s (Legend) 가 게임에서 확인한 사실 중' % version)
w('-- 평판 번호, 아이템 번호(보상·도안·만드는 아이템), 상인의 호의 가격, 요구 숙련도만 옮겼다. 아이템 이름은 게임이 준다.')
w('local _, ns = ...')
w('')
w('-- 진영별: 평판 번호, 영어 이름, 한글 이름(게임이 이름을 안 줄 때만, 확인된 것만), 휘장, 장난감, 광고 허가증')
w('local SIDES = {')
for side in ('Alliance', 'Horde'):
    s = sides[side]
    ko = KO_NAME.get(side)
    w('\t%s = { faction = %d, en = "%s", ko = %s, tabard = %d, toy = %d, license = %d },'
      % (side, s['faction'], EN_NAME[side], ('"%s"' % ko) if ko else 'nil', s['tabard'], s['toy'], s['license']))
w('}')
w('-- 보상: { 아이템, 호의 가격 } (진영 것은 아래에서 내 진영으로)')
w('local MOUNT, PET = { %d, %s }, { %d, %s }' % (mount, f(mount), pet, f(pet)))
w('local FAVOR = { %s }' % ', '.join('[%d] = %d' % (k, v) for k, v in sorted(favor.items())))
w('-- 상인의 호의 도안: 직업(영어) -> { { 도안 아이템, 요구 숙련도, 호의 가격, 만드는 아이템|nil }, ... }')
w('local RECIPES = {')
for prof, rows in recipes:
    w('\t{ "%s", {' % prof)
    for item, skill, fv, made in rows:
        w('\t\t{ %d, %d, %d, %s },' % (item, skill, fv, 'nil' if made is None else made))
    w('\t} },')
w('}')
w('''
local L, T = ns.L, ns.T

-- 아이템 줄들 (오른쪽 칸 index 는 Data.AddPage 가 30칸씩 나눠 붙인다)
local function rewardItems(side)
	local list = {}
	local function add(item, fv) list[#list + 1] = { itemID = item, note = fv and string.format(L.FAVOR, fv) or nil } end
	add(MOUNT[1], MOUNT[2])
	add(PET[1], PET[2])
	add(side.tabard, FAVOR[side.tabard])
	add(side.license, FAVOR[side.license])
	add(side.toy, FAVOR[side.toy])
	return list
end

local function recipeItems(rows)
	local list = {}
	for _, r in ipairs(rows) do
		list[#list + 1] = { itemID = r[1], made = r[4], note = string.format(L.FAVOR_SKILL, r[3], r[2]) }
	end
	return list
end

local function mySide()
	local f = UnitFactionGroup and UnitFactionGroup("player")
	return SIDES[f == "Horde" and "Horde" or "Alliance"]
end

ns.Data.AddPage("AtlasLootContinued_Factions", {
	key = "__page:Commerce",
	group = "Secondary factions", -- 원본 "기타 진영" 묶음 끝에 (없으면 맨 아래 새 묶음)
	isNew = true,
	-- 진영을 알기 전(접속 직후 등)에 만든 목록은 저장하지 않는다
	ready = function()
		local f = UnitFactionGroup and UnitFactionGroup("player")
		return f == "Alliance" or f == "Horde"
	end,
	en = function() return mySide().en end,
	-- 게임이 주는 평판 이름 (한국어 클라이언트면 한글)
	name = function()
		local side = mySide()
		local n = ns.FactionName and ns.FactionName(side.faction)
		return n or (ns.KO and side.ko) or side.en
	end,
	rows = function()
		local side = mySide()
		local rows = { { en = "Rewards", kr = T("Rewards"), items = rewardItems(side) } }
		for _, p in ipairs(RECIPES) do
			rows[#rows + 1] = { en = p[1], kr = T(p[1]), items = recipeItems(p[2]) }
		end
		return rows
	end,
})''')
open(OUT, 'w', encoding='utf-8', newline='\n').write('\n'.join(out) + '\n')
print('%s: 보상 5, 도안 %s' % (OUT, ', '.join('%s %d' % (p, len(r)) for p, r in recipes)))
