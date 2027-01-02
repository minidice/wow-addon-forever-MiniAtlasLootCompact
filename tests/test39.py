# 던전 탭 가운데 칸 맨 위 "전체" 줄: 모든 보스 전리품을 보스 순서대로 한 목록으로, 공용 도안은 맨 아래에 한 번.
# 처음 여는 줄, 머리글 클릭 = 그 보스, 필터로 거르기, 즐겨찾기 등록 자리, 공격대 보충 드랍, 다른 탭에는 없음
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local D, L, F, out = ns.Data, ns.L, ns.Filter, {}
  local mf = MiniAtlasLootCompactFrame
  local function listOf(rowHeight) -- 전리품 칸 목록 (목록 보기 16, 아이콘 보기 34)
    for _, f in ipairs(__frames) do if f.__parent == mf.c3 and rawget(f, "rowHeight") == rowHeight then return f end end
  end
  local function bossList() for _, f in ipairs(__frames) do if f.__parent == mf.c2 and rawget(f, "rowHeight") then return f end end end
  ns.FilterAll(true)
  ns.SelectTab("dungeons")
  ns.SetItemView("list")

  -- 모든 던전: 전체 목록에 보스마다의 전리품이 다 있고, 순서가 가운데 칸과 같고, 공용 도안은 맨 아래 한 번
  local bad, multi = {}, 0
  for _, d in ipairs(D:BuildContentList()) do
    if not d.header then
      local rows = D:BuildBossList(d.key)
      local all = D:AllRow(rows)
      local names = {}
      for _, b in ipairs(rows) do if not b.header then names[#names + 1] = b end end
      if (#names > 1) ~= (all ~= nil) then bad[#bad + 1] = d.kr.." row" end
      if all then
        multi = multi + 1
        local list = D:BuildAllList(d.key, rows, function(b) return b.kr end)
        local have, order, commonAt, commonHeads, n = {}, {}, nil, 0, #list
        for i, e in ipairs(list) do
          if e.top then
            order[#order + 1] = e.go.boss
            if e.text == L.RECIPES_TITLE or e.en == "Dungeon Recipes" then commonAt, commonHeads = #order, commonHeads + 1 end
          elseif e.itemID then have[order[#order]..":"..e.itemID] = true end
          if e.lead or e.common then bad[#bad + 1] = d.kr.." lead/common left" end
        end
        for _, b in ipairs(names) do
          local x = D:ExtraEntry(d.key, b.index)
          for _, e in ipairs(D:BuildItemList(d.key, b.index, b.npcID) or {}) do
            if e.itemID and not e.common and not (x and x.perBoss) and not have[b.index..":"..e.itemID] then bad[#bad + 1] = d.kr.." "..b.kr.." "..e.itemID end
          end
        end
        -- 공용 목록 뒤에 다른 줄이 없다, 나머지는 가운데 칸 순서
        local pos = {}
        for i, b in ipairs(names) do pos[b.index] = i end
        local prev = 0
        for i, index in ipairs(order) do
          local x = D:ExtraEntry(d.key, index)
          local common = x and x.perBoss and x.below
          if common and i ~= #order then bad[#bad + 1] = d.kr.." common not last" end
          if not common then
            if pos[index] < prev then bad[#bad + 1] = d.kr.." order" end
            prev = pos[index]
          end
        end
      end
    end
  end
  out.bad, out.multi = table.concat(bad, ", "), multi

  -- 죽음의 폐광: 처음 열면 전체, 가운데 칸 첫 줄, 제목, 머리글 글자
  local KEY = "TheDeadminesForever"
  ns.SelectDungeon("RagefireForever")
  ns.SelectDungeon(KEY)
  local bl, il = bossList(), listOf(16)
  out.first = bl.data[1].kr
  out.saved = MiniAtlasLootCompactDB.lastBoss
  out.title = mf.crumb.__text
  out.selected = bl.rows[1].sel.__shown
  local heads, recipes = {}, 0
  for _, e in ipairs(il.data) do
    if e.top then heads[#heads + 1] = e.text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") end
  end
  out.head1, out.head2, out.headLast = heads[1], heads[2], heads[#heads]
  out.nheads = #heads
  out.noLoot = il.data[1].top == true -- "전리품" 머리글 없이 보스 이름부터

  -- 아이콘 보기: 보스마다 머리글 줄 + 빈칸 없는 칸
  local gaps, gheads = 0, 0
  for _, g in ipairs(listOf(34).data) do
    if g.top then gheads = gheads + 1 end
    if g.right and not g.left then gaps = gaps + 1 end
  end
  out.gaps, out.gheads = gaps, gheads

  -- 머리글을 누르면 그 보스만, 전체 줄을 누르면 다시 전체
  local headRow
  for _, row in ipairs(il.rows) do if row.data and row.data.top and row.data.text:find("스니드의 벌목기", 1, true) then headRow = row break end end
  out.headFound = headRow ~= nil
  headRow.__scripts.OnClick(headRow, "LeftButton")
  out.goTitle = mf.crumb.__text
  bl.rows[1].__scripts.OnClick(bl.rows[1])
  out.backTitle = mf.crumb.__text

  -- 즐겨찾기 등록 자리: 머리글의 보스
  local row
  for _, r in ipairs(il.rows) do if r.data and r.data.itemID then row = r break end end
  local p = ns.ItemPlace(row)
  out.place = p and (p.tab..":"..p.key..":"..tostring(p.boss))

  -- 필터: 맞는 아이템이 없는 보스는 머리글도 빠진다 (시험: 다섯에 하나만 머리)
  GetItemInfoInstant = function(id) return id, "T", "S", id % 5 == 0 and "INVTYPE_HEAD" or "INVTYPE_FEET", 134400, 4, 4 end
  ns.FilterAll(false)
  ns.FilterSet("head", true)
  local left, empty, prevTop = 0, 0, false
  for _, e in ipairs(il.data) do
    if e.top then left = left + 1 if prevTop then empty = empty + 1 end prevTop = true
    elseif e.itemID then prevTop = false end
  end
  out.filteredHeads, out.emptyHeads = left, empty
  GetItemInfoInstant = nil
  ns.FilterAll(true)

  -- 공격대 보충 드랍: 보스 아래에 있고, 따로 줄에는 보스 아래에 못 붙인 것만
  local seen, dup = {}, 0
  for _, d in ipairs({ "MountHyjal", "OnyxiasLair" }) do
    local rows = D:BuildBossList(d)
    for _, e in ipairs(D:BuildAllList(d, rows, function(b) return b.kr end)) do
      if e.note == L.TEMP_GUESS or e.tail then
        if seen[e.itemID] then dup = dup + 1 end
        seen[e.itemID or 0] = e.itemID and true or nil
      end
    end
  end
  out.dup = dup

  -- 보고 있던 보스는 그대로 다시 열린다, 다른 탭에는 전체 줄이 없다
  ns.SelectDungeon(KEY, 3)
  ns.SelectTab("collections")
  ns.SelectDungeon("DungeonSets")
  out.otherTab = bossList().data[1].index
  ns.SelectTab("dungeons")
  out.restored = mf.crumb.__text
  -- 아이템 검색에는 "전체" 묶음이 없다
  local inSearch = 0
  for _, g in ipairs(D:GetSearchIndex().groups) do if g.boss == D.ALL then inSearch = inSearch + 1 end end
  out.inSearch = inSearch
  return out end''')(ns)

check(r['bad'] == '' and r['multi'] > 30, 'every dungeon: All holds each boss in order, shared recipes once at the bottom (%s dungeons) %s' % (r['multi'], r['bad'][:300]))
check(r['first'] == '전체' and r['selected'], 'the first row of the middle column is All and is selected (%s)' % r['first'])
check(r['saved'] == 'all' and '전체' in r['title'], 'a dungeon opens on All, saved for next time (%s)' % r['title'])
check(r['noLoot'] and r['head1'].startswith('1. 라크조르  Lv.') and '희귀' in r['head2'], 'boss headers: number, name, level, rare (%s | %s)' % (r['head1'], r['head2']))
check(r['headLast'] == '던전 공용 도안', 'the shared recipes are last (%s)' % r['headLast'])
check(r['gheads'] == r['nheads'] and r['gaps'] == 0, 'icon view: same headers, no gaps (%s, %s)' % (r['gheads'], r['gaps']))
check(r['headFound'] and '스니드의 벌목기' in r['goTitle'] and '전체' in r['backTitle'], 'clicking a boss header opens that boss, the All row goes back (%s)' % r['goTitle'])
check(r['place'] == 'dungeons:TheDeadminesForever:1', 'favorites get the real boss, not All (%s)' % r['place'])
check(0 < r['filteredHeads'] < r['nheads'] and r['emptyHeads'] == 0, 'filter: bosses without a match lose their header (%s of %s)' % (r['filteredHeads'], r['nheads']))
check(r['dup'] == 0, 'raid extra drops are not listed twice (%s)' % r['dup'])
check(r['otherTab'] != 'all', 'other tabs have no All row')
check('스니드' in r['restored'], 'coming back to the tab keeps the boss I was looking at (%s)' % r['restored'])
check(r['inSearch'] == 0, 'item search is unchanged')

print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
