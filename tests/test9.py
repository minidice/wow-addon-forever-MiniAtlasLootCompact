# 수집품 > 던전 세트 > "던전 세트 2 (Forever)": 원본에 없는 줄, Forever 티어 0.5 세트를 역할별로 보여 준다
import os, re, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

# 진짜 원본 세트 데이터 (ItemSet.lua 의 CLASSIC 표, 역할 묶음은 0 으로 나뉨)
src = open(os.path.join(U, 'AtlasLootContinued', 'Data', 'ItemSet.lua'), encoding='utf-8').read()
SETS = [1778, 1673, 1669, 1676, 1675, 1679, 1671, 1681, 1667]
real = {}
for sid in SETS:
    m = re.search(r'\[%d\] = \{ \{ ([\d, ]+) \}' % sid, src)
    real[sid] = [int(x) for x in m.group(1).split(',')]
t = lua.table()
for sid, ids in real.items(): t[sid] = lua.table(*ids)
lua.globals().__REALSETS = t
lua.execute('''local old = AtlasLoot.Data.ItemSet.GetSetItems
AtlasLoot.Data.ItemSet.GetSetItems = function(id) return __REALSETS[id] or old(id) end''')

# Forever 에 실제로 있는 부위 묶음 (ForeverDungeonJournal 의 Forever 티어 0.5 목록). 없으면 이 비교는 건너뛴다
fdj_path = os.path.join(U, 'ForeverDungeonJournal', 'Systems', 'TierSets.lua')
forever = None
if os.path.exists(fdj_path):
    fdj = open(fdj_path, encoding='utf-8').read()
    body = fdj[fdj.index('local SETS2'):fdj.index('local SETS2_NAME')]
    forever = []
    for line in body.splitlines():
        m = re.search(r'\{ (?:role = "\w+", )?([\d, ]+) \}', line)
        if m: forever.append(frozenset(int(x) for x in m.group(1).split(',')))

r = lua.eval('''function(ns)
  local D, L, out = ns.Data, ns.L, {}
  local mf = _G.MiniAtlasLootCompactFrame
  local function vis(f)
    if not f.__shown then return false end
    local p = rawget(f, "__parent")
    while p do if rawget(p, "__hidden") then return false end p = rawget(p, "__parent") end
    return true
  end
  local function shown(pred) local t = {} for _, f in ipairs(__frames) do if f.data and pred(f.data) and vis(f) then t[#t + 1] = f end end return t end

  ns.SelectTab("collections")
  local c = D:GetContent("DungeonSets")
  out.orig = c and #c.items or 0
  local bosses = D:BuildBossList("DungeonSets")
  -- "던전 세트 2 (Forever)" 줄 (그 뒤에 던전 드랍 세트 줄들이 더 붙는다, test22)
  local last
  for _, b in ipairs(bosses) do if b.en == "Dungeon Set 2 (Forever)" then last = b end end
  out.lastName, out.lastIndex = last and last.kr, last and last.index
  out.lastAdded = last and last.added

  -- 다른 칸·다른 탭에는 붙지 않는다
  out.elsewhere = 0
  for _, b in ipairs(D:BuildBossList("ZGSetsForever")) do if b.added then out.elsewhere = out.elsewhere + 1 end end

  -- 오른쪽 칸: 세트 줄 18개, 줄마다 부위 8개
  local items = D:BuildItemList("DungeonSets", last.index)
  out.rows, out.bad, out.parts = #items, nil, {}
  local seenIdx = {}
  for _, e in ipairs(items) do
    if not e.setID or e.count ~= 8 then out.bad = tostring(e.name).." count="..tostring(e.count) end
    if seenIdx[e.index] then out.bad = "same slot "..e.index end
    seenIdx[e.index] = true
    local p = {}
    for _, id in ipairs(D.SetItems(e.setID, e.part)) do p[#p + 1] = id end
    out.parts[#out.parts + 1] = p
    if e.setID == 1673 and e.part == 2 then out.palHealName = e.name out.palHealKey = e.setKey end
  end
  out.allPal = #D.SetItems(1673)
  out.zero = false
  for _, id in ipairs(D.SetItems(1679)) do if id == 0 then out.zero = true end end

  -- 화면: 그 줄을 고르고 성기사 치유 세트를 펼치면 그 8부위만 (성령의 철권 226982 포함)
  ns.SelectDungeon("DungeonSets", last.index)
  out.setRowsShown = #shown(function(d) return d.setID ~= nil end)
  ns.ToggleSet(out.palHealKey)
  out.pieceShown = #shown(function(d) return d.piece and d.ofSet == out.palHealKey end)
  -- 펼친 부위 줄 (아이콘 보기 그대로. 화면 밖으로 나간 줄은 스크롤로 본다)
  local open = { [out.palHealKey] = true }
  out.pieceN, out.hasFists, out.otherSet = 0, false, false
  for _, row in ipairs(D.BuildItemGrid(items, open)) do
    for _, e in ipairs({ row.left or false, row.right or false }) do
      if e and e.piece then
        out.pieceN = out.pieceN + 1
        if e.itemID == 226982 then out.hasFists = true end
        if e.ofSet ~= out.palHealKey then out.otherSet = true end
      end
    end
  end
  out.gridRows = #D.BuildItemGrid(items, {})
  ns.ToggleSet(out.palHealKey)
  out.closed = #shown(function(d) return d.piece end)

  -- 아이템 이름 검색: 부위 이름으로 찾으면 이 줄로 간다
  ns.ItemSearch("item226982")
  out.searchHead = nil
  for _, f in ipairs(shown(function(d) return d.header and d.go end)) do
    if f.data.go.key == "DungeonSets" and f.data.go.boss == last.index then out.searchHead = f.data.text end
  end
  ns.CancelItemSearch()
  return out end''')(ns)

check(r['lastAdded'] and r['lastName'] == '던전 세트 2 (Forever)', 'Dungeon Sets gets a "던전 세트 2 (Forever)" row (%s)' % r['lastName'])
check(r['lastIndex'] == r['orig'] + 1, 'the added row comes after the original rows (index %s, original %s)' % (r['lastIndex'], r['orig']))
check(r['elsewhere'] == 0, 'no added row on other pages')
check(r['rows'] == 18 and r['bad'] is None, '18 set rows (one per class role), 8 pieces each (%s rows, %s)' % (r['rows'], r['bad']))
check(r['palHealName'] is not None and '(치유)' in r['palHealName'], 'paladin healer row is named with its role (%s)' % r['palHealName'])
check(r['allPal'] == 24 and not r['zero'], 'whole set = all role groups, 0 separators dropped (paladin %d)' % r['allPal'])
check(r['setRowsShown'] == 18, 'all 18 set rows are on screen (%d)' % r['setRowsShown'])
check(r['gridRows'] == 9, 'icon view packs the 18 rows into 9 lines (%d)' % r['gridRows'])
check(r['pieceN'] == 8 and r['hasFists'] and not r['otherSet'] and r['pieceShown'] > 0,
      'opening paladin healer adds its 8 pieces incl. 226982 under it (%d, %d on screen)' % (r['pieceN'], r['pieceShown']))
check(r['closed'] == 0, 'clicking again closes it')
check(r['searchHead'] is not None and '던전 세트 2 (Forever)' in r['searchHead'], 'item search finds a piece under the added row (%s)' % r['searchHead'])
if forever is not None:
    got = [frozenset(p.values()) for p in r['parts'].values()]
    check(sorted(map(sorted, got)) == sorted(map(sorted, forever)),
          'role groups are exactly the Forever T0.5 sets of ForeverDungeonJournal (%d vs %d)' % (len(got), len(forever)))
else:
    print('skip ForeverDungeonJournal not installed')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
