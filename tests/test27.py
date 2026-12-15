# 수집품 > 미구현 세트 (Extra_Unreleased.lua): 클래식 티어 1·2·2.5·3, 안퀴라즈 폐허, 줄구룹 세트를 "세트" 묶음 맨 끝 한 칸에 모으고
# 원본 줄구룹/안퀴라즈 페이지는 목록에서 뺀다. 티어 세트·던전 세트는 그대로
import os, re, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local D, L, out = ns.Data, ns.L, {}
  local PAGE = "__page:unreleased"
  local storage = AtlasLoot.ItemDB.Storage
  -- 모듈을 부르기 전에 물어봐도 빈 목록이 남지 않는다
  ns.SelectTab("collections")
  local M = storage.AtlasLootContinued_Collections
  local function setGroup()
    local t, on = {}, false
    for _, d in ipairs(D:BuildContentList()) do
      if d.header then on = d.en == "Sets"
      elseif on then t[#t + 1] = d.key end
    end
    return table.concat(t, ",")
  end
  out.order = setGroup()
  local keys = {}
  for _, d in ipairs(D:BuildContentList()) do
    if d.key then keys[d.key] = d end
    if d.header and d.en == "Added pages" then out.ownGroup = true end
  end
  out.name, out.n = keys[PAGE].kr, keys[PAGE].numBosses
  local rows, bad, ids = {}, nil, {}
  for _, b in ipairs(D:BuildBossList(PAGE)) do
    rows[#rows + 1] = b.kr
    local items, seen = D:BuildItemList(PAGE, b.index), {}
    if #items ~= (b.en == "Zul'Gurub Crafted Sets" and 5 or 9) then bad = b.kr.." "..#items end
    for _, e in ipairs(items) do
      if not e.setID or seen[e.index] then bad = b.kr.." slot "..tostring(e.index) end
      seen[e.index] = true
      ids[e.setID] = (ids[e.setID] or 0) + 1
    end
    if #D:GetDifficulties(PAGE, b.index) ~= 0 then bad = "difficulty" end
  end
  out.rows, out.bad = table.concat(rows, ","), bad
  local list = {}
  for id, c in pairs(ids) do list[#list + 1] = id if c > 1 then out.twice = id end end
  out.ids = list
  -- 원본 페이지의 세트가 하나도 안 빠졌는지
  for _, key in ipairs({ "ZGSetsForever", "AQSetsForever" }) do
    for id in pairs(D.SetsOfContent(M[key])) do if not ids[id] then out.lost = id end end
  end
  -- 티어 세트·던전 세트 줄은 그대로
  local function names(key) local t = {} for _, b in ipairs(D:BuildBossList(key)) do t[#t + 1] = b.kr end return table.concat(t, ",") end
  out.tier, out.dungeon = names("TierSets"), names("DungeonSets")
  -- 기타 세트: 줄구룹 제작 세트만 빠지고 나머지는 그대로, 빈 줄 없이 맨 위부터
  local left, want, misc = {}, 0, nil
  for id in pairs(D.SetsOfContent(M.MiscSetsForever)) do want = want + 1 end
  for _, b in ipairs(D:BuildBossList("MiscSetsForever")) do
    local items, first = D:BuildItemList("MiscSetsForever", b.index), 99
    for _, e in ipairs(items) do
      left[#left + 1] = e.setID
      if ids[e.setID] then misc = "still there "..e.setID end
    end
    local g = D.BuildItemGrid(items)
    if b.index <= 4 and not (g[1] and g[1].left) then misc = "empty top row in "..b.kr end
  end
  out.misc, out.miscLeft, out.miscWant = misc, #left, want
  -- 화면: 두 보기 모두 고르고 펼치기
  for _, view in ipairs({ "list", "icon" }) do
    MiniAtlasLootCompactDB.itemView = view
    for i = 1, 7 do ns.SelectDungeon(PAGE, i) end
    ns.SelectDungeon(PAGE, 6)
    ns.ToggleSet(481)
    local n = 0
    for _, f in ipairs(__frames) do if f.__shown and f.data and f.data.ofSet == 481 then n = n + 1 end end
    out["open_"..view] = n
    ns.ToggleSet(481)
  end
  -- 검색: 세트마다 한 번, 새 칸 이름으로
  local hits = {}
  for _, g in ipairs(D:GetSearchIndex().groups) do
    for _, e in ipairs(g.entries) do if e.setID == 481 or e.setID == 212 or e.setID == 442 then hits[#hits + 1] = e.setID..":"..g.text end end
  end
  table.sort(hits)
  out.hits = table.concat(hits, " / ")
  -- 원본 줄구룹 페이지에 모르는 세트가 생기면 원본 페이지가 다시 보인다
  local diff
  for d, v in pairs(M.ZGSetsForever.items[1]) do if type(d) == "number" and type(v) == "table" then diff = v break end end
  diff[#diff + 1] = { 30, 99999 }
  out.back = setGroup()
  diff[#diff] = nil
  -- 원본이 티어 2 를 티어 세트에 올리면(공개) 미구현에서 빠진다
  for _, p in ipairs(D.PAGES.AtlasLootContinued_Collections) do p._rows = nil end
  local t1 = M.TierSets.items[1]
  for d, v in pairs(t1) do if type(d) == "number" and type(v) == "table" then diff = v break end end
  diff[#diff + 1] = { 30, 212 }
  out.released = names(PAGE)
  diff[#diff] = nil
  return out end''')(ns)

check(r['order'] == 'TierSets,DungeonSets,MiscSetsForever,__page:unreleased' and not r['ownGroup'],
      'Sets group: tier, dungeon, misc, unreleased last; ZG/AQ pages gone (%s)' % r['order'])
check(r['name'] == '미구현 세트' and r['n'] == 7, 'page name and row count (%s, %s)' % (r['name'], r['n']))
check(r['rows'] == '티어 1 세트 (화산 심장부),티어 2 세트 (검은날개 둥지),티어 2.5 세트 (안퀴라즈 사원),티어 3 세트 (낙스라마스),안퀴라즈 폐허 세트,줄구룹 세트,줄구룹 제작 세트',
      'rows in order (%s)' % r['rows'])
check(r['bad'] is None, '9 class sets per row (5 crafted), one slot each, no difficulty buttons (%s)' % r['bad'])
check(r['twice'] is None and r['lost'] is None, 'no set twice, none of the original ZG/AQ sets lost (%s, %s)' % (r['twice'], r['lost']))
src = open(os.path.join(U, 'AtlasLootContinued', 'Data', 'ItemSet.lua'), encoding='utf-8').read()
missing = [i for i in r['ids'].values() if not re.search(r'^\t\[%d\] = \{ \{' % i, src, re.M)]
check(len(r['ids']) == 59 and not missing, 'all %d sets are in AtlasLoot ItemSet.lua (missing %s)' % (len(r['ids']), missing))
check(r['tier'] == '티어 1 세트', 'Tier Sets page unchanged (%s)' % r['tier'])
check(r['dungeon'].startswith('던전 세트 1,던전 세트 2,던전 세트 2 (Forever)'), 'Dungeon Sets page unchanged (%s)' % r['dungeon'])
check(r['misc'] is None and r['miscLeft'] == r['miscWant'] - 5, 'Misc Sets loses only the 5 crafted ZG sets, no blank top row (%s, %s of %s)' % (r['misc'], r['miscLeft'], r['miscWant']))
check(r['open_list'] > 0 and r['open_icon'] > 0, 'sets open in both views (%s/%s)' % (r['open_list'], r['open_icon']))
check(r['hits'].count('미구현 세트') == 3 and r['hits'].count(':') == 3, 'search finds each set once, under the new page (%s)' % r['hits'])
check('ZGSetsForever' in r['back'], 'the original page returns when AtlasLoot adds a set we do not have (%s)' % r['back'])
check('티어 2 세트 (검은날개' not in r['released'] and '티어 3 세트' in r['released'], 'a tier AtlasLoot lists as released leaves the page (%s)' % r['released'])
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
