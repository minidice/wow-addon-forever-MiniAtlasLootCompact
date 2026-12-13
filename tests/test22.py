# 수집품 > 던전 세트 아래 던전 드랍 세트 줄 세 개: 성장 던전 세트, 스칼로맨스 세트, 60 던전 세트
# (Data.EXTRA, 원본에 없는 Forever 신규 던전 세트는 Data.OWN_SETS)
import os, re, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

# 진짜 원본 세트 데이터 (ItemSet.lua 의 CLASSIC 표). 원본에 없는 번호는 nil (진짜 GetSetItems 처럼)
src = open(os.path.join(U, 'AtlasLootContinued', 'Data', 'ItemSet.lua'), encoding='utf-8').read()
CLASSIC = [161, 162, 163, 122, 121, 123, 124, 81, 520, 1, 65, 41]
real = {}
for sid in CLASSIC:
    m = re.search(r'\[%d\] = \{ \{ ([\d, ]+) \}' % sid, src)
    real[sid] = [int(x) for x in m.group(1).split(',')]
OWN = [2133, 2134, 2135, 2136]
check(all(not re.search(r'\[%d\] = \{ \{' % sid, src) for sid in OWN), 'the 4 Forever dungeon sets are not in AtlasLoot ItemSet.lua (else ours step aside)')
t = lua.table()
for sid, ids in real.items(): t[sid] = lua.table(*ids)
lua.globals().__REALSETS = t
lua.execute('''local old = AtlasLoot.Data.ItemSet.GetSetItems
AtlasLoot.Data.ItemSet.GetSetItems = function(id)
  if id >= 2133 and id <= 2136 then return nil end
  return __REALSETS[id] or old(id)
end
GetItemSetInfo = function(id) if id == 2135 then return "크롤도크 전투장비" end end''')

r = lua.eval('''function(ns)
  local D, L, out = ns.Data, ns.L, {}
  ns.SelectTab("collections")
  local rows = {}
  for _, b in ipairs(D:BuildBossList("DungeonSets")) do
    if b.added then rows[#rows + 1] = b.kr end
    if b.en == "Leveling Dungeon Sets" then out.lev = b.index end
    if b.en == "Scholomance Sets" then out.scholo = b.index end
    if b.en == "Level 60 Dungeon Sets" then out.d60 = b.index end
  end
  out.rows = table.concat(rows, ",")
  local function sets(index)
    local t = {}
    for _, e in ipairs(D:BuildItemList("DungeonSets", index)) do
      t[#t + 1] = { id = e.setID, name = e.name, count = e.count, desc = e.desc, index = e.index }
    end
    return t
  end
  out.levSets, out.schSets, out.d60Sets = sets(out.lev), sets(out.scholo), sets(out.d60)
  out.krolPieces = table.concat(D.SetItems(2135), ",")
  -- 화면: 고르고, 크롤도크 세트를 펼치면 부위 5개
  for _, view in ipairs({ "list", "icon" }) do
    MiniAtlasLootCompactDB.itemView = view
    ns.SelectDungeon("DungeonSets", out.scholo)
    ns.SelectDungeon("DungeonSets", out.d60)
    ns.SelectDungeon("DungeonSets", out.lev)
  end
  local items = D:BuildItemList("DungeonSets", out.lev)
  local key
  for _, e in ipairs(items) do if e.setID == 2135 then key = e.setKey end end
  local n = 0
  for _, e in ipairs(D.ExpandSets(items, { [key] = true })) do if e.piece and e.ofSet == key then n = n + 1 end end
  out.krolOpen = n
  -- 아이템 이름 검색: Forever 세트 부위가 성장 던전 세트 줄에서 찾힌다
  out.searchHead = ""
  for _, g in ipairs(D:GetSearchIndex().groups) do
    for _, e in ipairs(g.entries) do
      if e.setID == 2134 then out.searchHead = g.text end
    end
  end
  return out end''')(ns)

print('rows:', r['rows'])
check(r['rows'].endswith('성장 던전 세트,스칼로맨스 세트,60 던전 세트') and r['rows'].startswith('던전 세트 2 (Forever)'),
      'three new rows after "던전 세트 2 (Forever)" (%s)' % r['rows'])
def lst(k): return [r[k][i] for i in sorted(r[k].keys())]
lev = lst('levSets')
print('leveling:', [(s['id'], s['name']) for s in lev])
check([s['id'] for s in lev] == [161, 162, 2133, 2134, 163, 2135, 2136], 'leveling row: 7 sets in level order (%s)' % [s['id'] for s in lev])
check('(죽음의 폐광)' in lev[0]['name'] and '(크롤도크 보루)' in lev[5]['name'] and '(알카즈 감옥)' in lev[6]['name'],
      'each set name ends with its dungeon (%s / %s)' % (lev[0]['name'], lev[5]['name']))
check(lev[5]['name'] == '|cff0070dd크롤도크 전투 장비 (크롤도크 보루)|r', 'Forever set on a Korean client: our Korean name, rare colour (%s)' % lev[5]['name'])
check([s['name'].split(' (')[0][10:] for s in lev[2:4] + lev[6:7]] == ['부패치유사의 의복', '보랏빛 마술사의 예복', '데피아즈단 집행자의 의복'],
      'Korean names of the other three Forever sets (%s)' % [s['name'] for s in lev[2:4] + lev[6:7]])
check(lev[5]['desc'] == '판금 | 레벨 45~46' and lev[3]['desc'] == '천 | 레벨 32~35', 'Forever set line under the name: armor and level (%s)' % lev[5]['desc'])
check([s['count'] for s in lev] == [5, 5, 5, 5, 6, 5, 5], 'piece counts, Scarlet Crusade 6 (%s)' % [s['count'] for s in lev])
check(r['krolPieces'] == '275006,287014,275005,287013,287012', "Krol'dok pieces (%s)" % r['krolPieces'])
check(r['krolOpen'] == 5, "opening Krol'dok shows its 5 pieces under it (%s)" % r['krolOpen'])
sch = lst('schSets')
check([s['id'] for s in sch] == [122, 121, 123, 124] and all('(' not in s['name'] for s in sch),
      'Scholomance row: cloth, leather, mail, plate, no dungeon suffix (%s)' % [s['id'] for s in sch])
d60 = lst('d60Sets')
check([s['id'] for s in d60] == [81, 520, 1, 65, 41] and [s['index'] for s in d60] == [1, 2, 3, 16, 17],
      'level 60 row: armor sets left, weapon sets right (%s)' % [(s['id'], s['index']) for s in d60])
check('(60 던전 여러 곳)' in d60[1]['name'] and '(검은바위 첨탑 상층)' in d60[4]['name'], 'level 60 row dungeon names (%s)' % d60[1]['name'])
check('성장 던전 세트' in r['searchHead'], 'item search finds a Forever set under its row (%s)' % r['searchHead'])
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
