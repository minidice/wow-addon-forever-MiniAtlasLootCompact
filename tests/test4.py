# UI 설계(Docs/UI_DESIGN.md) 항목 확인: 레벨순 정렬, 보스 레벨/희귀 표식, 아이콘 보기 배치, 보기 전환
import os, sys
__file__ = __file__
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local D = ns.Data
  local out = {}
  -- 1) 던전: 묶음 순서(던전 → 공격대), 묶음 안 레벨순, 머리글 개수
  local list = D:BuildDungeonList()
  local heads, sorted, prev, counts = {}, true, nil, {}
  local cur
  for _, d in ipairs(list) do
    if d.header then heads[#heads+1] = d.en; cur = d; counts[d.en] = {d.count, 0}; prev = nil
    else
      counts[cur.en][2] = counts[cur.en][2] + 1
      local k = d.level and (d.level[2]*1000 + d.level[3]) or math.huge
      -- 같은 MapID 묶음(수도원/첨탑/혈투)은 첫 칸 레벨로 자리를 잡고, 나머지 칸은 묶음 안에서만 레벨순
      if d.seriesPos and d.seriesPos > 1 then
        if k < (out._inSeries or 0) then sorted = false; out.unsorted = d.key end
        out._inSeries = k
      else
        if prev and k < prev then sorted = false; out.unsorted = d.key end
        prev = k
        out._inSeries = k
      end
    end
  end
  -- 같은 MapID 던전이 붙어 있는지
  local runs, last = {}, nil
  for i, d in ipairs(list) do
    if not d.header and d.mapID then
      runs[d.mapID] = runs[d.mapID] or { first = i, last = i, n = 0 }
      runs[d.mapID].last = i
      runs[d.mapID].n = runs[d.mapID].n + 1
    end
  end
  local function contiguous(id, n) local r = runs[id] return r and r.n == n and (r.last - r.first + 1) == n end
  out.seriesOk = contiguous(796, 4) and contiguous(1583, 2) and contiguous(2557, 3)
  out.heads = table.concat(heads, ",")
  out.sorted = sorted
  out.countsOk = true
  for _, c in pairs(counts) do if c[1] ~= c[2] then out.countsOk = false end end
  -- 2) 보스: 레벨, 희귀 표식 (그림자송곳니: 희귀 몹 포함)
  local nRare, nLevel, nBoss = 0, 0, 0
  for _, d in ipairs(list) do if not d.header then
    for _, b in ipairs(D:BuildBossList(d.key)) do if not b.header then
      nBoss = nBoss + 1
      if b.special == "rare" then nRare = nRare + 1 end
      if b.level then nLevel = nLevel + 1 end
    end end
  end end
  out.nRare, out.nLevel, out.nBoss = nRare, nLevel, nBoss
  -- 3) 아이콘 보기 배치: 왼쪽 = 1~15, 오른쪽 = 16~30, 101+ 는 2페이지
  local function gridOf(key)
    local bl = D:BuildBossList(key)
    local res = {}
    for _, b in ipairs(bl) do if not b.header then
      local items = D:BuildItemList(key, b.index, b.npcID)
      local g = D.BuildItemGrid(items)
      for _, row in ipairs(g) do
        if row.header then res.pageHeader = (res.pageHeader or 0) + 1 end
        if row.left and row.left.index and (row.left.index % 100) > 15 and (row.left.index % 100) <= 30 then res.badLeft = row.left.index end
        if row.right and row.right.index and (row.right.index % 100) <= 15 then res.badRight = row.right.index end
      end
      -- 모든 아이템이 격자에 한 번씩 (덧붙임 머리글 "전리품"/"던전 공용 도안"/전문기술은 한 줄 머리글로)
      local n = 0
      for _, row in ipairs(g) do
        if row.left then n = n + 1 end
        if row.right then n = n + 1 end
        if row.header and (row.lead or row.tail or row.flat) then n = n + 1 end
      end
      if n ~= #items then res.lost = (res.lost or 0) + (#items - n) end
    end end
    return res
  end
  local all = {}
  for _, d in ipairs(list) do if not d.header then
    local g = gridOf(d.key)
    if g.badLeft then all.badLeft = d.key..":"..g.badLeft end
    if g.badRight then all.badRight = d.key..":"..g.badRight end
    if g.lost then all.lost = d.key..":"..g.lost end
    if d.key == "ShadowfangKeepForever" then all.sfkPages = g.pageHeader or 0 end
  end end
  out.grid = all
  -- 배치 예: 1, 2, 16 → 줄1 = (1, 16), 줄2 = (2, nil). 101 → 2페이지
  local g = D.BuildItemGrid({ {itemID=10,index=1}, {itemID=11,index=2}, {itemID=12,index=16}, {itemID=13,index=101}, {itemID=14,index=31} })
  local s = {}
  for _, row in ipairs(g) do
    if row.header then s[#s+1] = "H" else s[#s+1] = (row.left and row.left.index or "-").."/"..(row.right and row.right.index or "-") end
  end
  out.sample = table.concat(s, " ")
  -- 4) 보기 전환 + 저장
  ns.SelectDungeon("ShadowfangKeepForever")
  ns.SetItemView("list")
  out.viewList = MiniAtlasLootCompactDB.itemView
  ns.SetItemView("icon")
  out.viewIcon = MiniAtlasLootCompactDB.itemView
  ns.SetItemView("weird")
  out.viewBad = MiniAtlasLootCompactDB.itemView
  -- 5) 검색하면 머리글 개수가 찾은 개수로
  local box
  box = _G.MiniAtlasLootCompactFrame.searchBox -- 왼쪽 칸 검색창 (위쪽 아이템 검색창 말고)
  box.__text = "스칼로맨스" box.__scripts.OnTextChanged(box)
  local shownCount
  for _, f in ipairs(__frames) do if f.__shown and f.data and f.data.header and f.data.count then shownCount = f.data.count end end
  out.searchCount = shownCount
  box.__text = "" box.__scripts.OnTextChanged(box)
  -- 7) LevelRange 가 비어 있어도 목록이 만들어진다
  local storage = AtlasLoot.ItemDB:Get("AtlasLootContinued_DungeonsAndRaids")
  local someKey
  for k, c in pairs(storage) do if type(c) == "table" and c.LevelRange then someKey = k break end end
  local saved = storage[someKey].LevelRange
  storage[someKey].LevelRange = {}
  local ok, l2 = pcall(D.BuildDungeonList, D)
  storage[someKey].LevelRange = saved
  out.emptyLR = ok and #l2 or tostring(l2)
  return out end''')(ns)

# 여러 던전 공용 목록이 있으면 맨 아래 "Other" 묶음이 더 생긴다. 원본 13046 부터는 그런 목록이 없다 (test11 이 넣어서 확인)
check(r['heads'] == 'Dungeons,Raids', 'group order dungeons, raids: %s' % r['heads'])
check(r['sorted'], 'dungeons sorted by level (first out of order: %s)' % r['unsorted'])
check(r['seriesOk'], 'same-MapID dungeons are shown together (Scarlet Monastery 4, Blackrock Spire 2, Dire Maul 3)')
check(r['countsOk'], 'header counts match entries')
check(r['nRare'] > 0, 'rare bosses found: %d' % r['nRare'])
check(r['nLevel'] > 0, 'boss levels found: %d of %d' % (r['nLevel'], r['nBoss']))
g = r['grid']
check(g['badLeft'] is None, 'left column only holds slots 1-15 (%s)' % g['badLeft'])
check(g['badRight'] is None, 'right column only holds slots 16-30 (%s)' % g['badRight'])
check(g['lost'] is None, 'every item lands in the grid (%s)' % g['lost'])
check((g['sfkPages'] or 0) >= 2, 'Shadowfang Keep shows page headers: %s' % g['sfkPages'])
check(r['sample'] == 'H 1/16 2/- 31/- H 101/-', 'sample grid layout: %s' % r['sample'])
check(r['viewList'] == 'list' and r['viewIcon'] == 'icon' and r['viewBad'] == 'icon', 'view toggle saved to db')
check(r['searchCount'] == 1, 'search header shows match count: %s' % r['searchCount'])
check(isinstance(r['emptyLR'], int) and r['emptyLR'] > 0, 'empty LevelRange does not break the list: %s' % r['emptyLR'])

# 8) 원본 창 버튼: 이름에 원본이 드러나고, 툴팁에 출처, 누르면 원본 창 (SlashCommands 없으면 GUI:Toggle)
ro = lua.eval('''function(ns)
  local L = ns.L
  local btn
  for _, f in ipairs(__frames) do if f.text and f.text.__text == L.ORIGINAL then btn = f end end
  if not btn then return {found=false} end
  local lines = {}
  local AddLine = rawget(GameTooltip, "AddLine")
  rawset(GameTooltip, "AddLine", function(_, t) lines[#lines+1] = t end)
  btn.__scripts.OnEnter(btn)
  rawset(GameTooltip, "AddLine", AddLine)
  local A = AtlasLoot
  local savedSC, savedGUI = rawget(A, "SlashCommands"), rawget(A, "GUI")
  local ran, toggled
  A.SlashCommands = { Run = function(_, m) ran = m end }
  ns.Toggle(true); local mainFrame = _G.MiniAtlasLootCompactFrame
  btn.__scripts.OnClick(btn)
  local hidden = not mainFrame.__shown
  A.SlashCommands = nil
  A.GUI = { Toggle = function() toggled = true end }
  btn.__scripts.OnClick(btn)
  A.SlashCommands, A.GUI = savedSC, savedGUI
  return {found=true, name=L.ORIGINAL, credit=table.concat(lines, "|"), ran=ran, hidden=hidden, toggled=toggled}
end''')(ns)
check(ro['found'] and 'AtlasLoot' in ro['name'], 'original-window button is labelled with AtlasLoot: %s' % ro['name'])
check(ro['found'] and 'Okrah' in (ro['credit'] or ''), 'original button tooltip credits the authors: %s' % ro['credit'])
check(ro['ran'] == '' and ro['hidden'], 'original button opens AtlasLoot and hides our window')
check(ro['toggled'] is True, 'falls back to AtlasLoot.GUI:Toggle without SlashCommands')

# 6) 실패한 아이템 재요청 금지: Core 를 새로 불러서 C_Item.RequestLoadItemDataByID 호출 수를 센다
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0]
src = src.replace("ns=lua.table()", "lua.execute('''__reqs={}; C_Item={RequestLoadItemDataByID=function(id) __reqs[id]=(__reqs[id] or 0)+1 end}''')\nns=lua.table()")
exec(src)
rr = lua.eval('''function(ns)
  -- 정보 없는(홀수) 아이템이 있는 보스를 골라 연다
  local D = ns.Data
  local key, boss, odd
  for _, d in ipairs(D:BuildDungeonList()) do if not d.header and not key then
    for _, b in ipairs(D:BuildBossList(d.key)) do if not b.header and not key then
      for _, it in ipairs(D:BuildItemList(d.key, b.index, b.npcID) or {}) do
        if it.itemID and it.itemID % 2 == 1 then key, boss, odd = d.key, b.index, it.itemID break end
      end
    end end
  end end
  ns.SelectDungeon(key, boss)
  local ev
  for _, f in ipairs(__frames) do if f.__scripts.OnEvent and f.__scripts.OnUpdate then ev = f end end
  local before = __reqs[odd] or 0
  for i = 1, 5 do
    ev.__scripts.OnEvent(ev, "GET_ITEM_INFO_RECEIVED", odd, false)
    ev.__scripts.OnUpdate(ev, 0.1)
  end
  return before, (__reqs[odd] or 0) end''')(ns)
check(rr[0] >= 1 and rr[1] - rr[0] <= 1, 'failed item is not re-requested in a loop (before=%s after=%s)' % rr)
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
