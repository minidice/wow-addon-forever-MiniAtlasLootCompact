# 원본이 여러 칸에 같이 붙인 공용 목록
#  - 여러 던전이 같이 쓰는 목록(던전 10곳의 "열쇠"): 각 던전에서 빼고, 목록 맨 아래 "기타 목록 > 열쇠" 한 줄로
#  - 한 던전의 여러 칸만 같이 쓰는 목록(혈투의 전장 동·서·북의 "도서"): 그 던전에 그대로, 아이템 검색에서만 한 번 ("N곳 공용")
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local D, L, out = ns.Data, ns.L, {}
  -- 부모까지 다 보이는 프레임만 (harness 는 부모를 숨겨도 자식 __shown 이 남는다)
  local function vis(f)
    if not f.__shown then return false end
    local p = rawget(f, "__parent")
    while p do if rawget(p, "__hidden") then return false end p = rawget(p, "__parent") end
    return true
  end
  ns.SelectTab("dungeons")
  local list = D:BuildContentList()

  -- 원본에서 열쇠 목록을 같이 쓰는 던전 수 (원본 칸 그대로 센다)
  local keysTable, owners = nil, 0
  for _, d in ipairs(list) do
    if not d.header and not d.shared then
      for i, t in ipairs(D:GetContent(d.key).items) do
        if type(t) == "table" and t.name == "Keys" then keysTable = keysTable or t if t == keysTable then owners = owners + 1 end end
      end
    end
  end
  out.owners = owners

  -- 1) 맨 아래: "기타 목록" 머리글 다음 "열쇠" 한 줄
  local last, beforeLast = list[#list], list[#list - 1]
  out.lastKr, out.lastShared = last.kr, last.shared
  out.otherHeader = beforeLast.header and beforeLast.text
  local bosses = D:BuildBossList(last.key)
  out.bossN, out.bossKr = #bosses, bosses[1] and bosses[1].kr
  local items = D:BuildItemList(last.key, bosses[1].index)
  out.items = items and #items or -1
  out.has7146 = false
  for _, e in ipairs(items or {}) do if e.itemID == 7146 then out.has7146 = true end end

  -- 2) 던전 가운데 칸에는 열쇠가 없다 (죽음의 폐광 포함)
  out.keysLeft = nil
  for _, d in ipairs(list) do
    if not d.header and not d.shared then
      for _, b in ipairs(D:BuildBossList(d.key)) do
        if not b.header and D:GetContent(d.key).items[b.index] == keysTable then out.keysLeft = d.kr end
      end
    end
  end

  -- 3) 화면: 맨 아래 줄을 누르면 열쇠 목록이 열린다
  ns.SelectDungeon(last.key, bosses[1].index)
  out.shownItems = 0
  for _, f in ipairs(__frames) do if f.data and f.data.itemID == 7146 and vis(f) then out.shownItems = out.shownItems + 1 end end

  out.crumb = MiniAtlasLootCompactFrame.crumb.__text

  -- 3-1) 예전 버전에 저장된 "죽음의 폐광의 열쇠" 번호로 열면 첫 보스가 열린다 (빈 칸이 아니라)
  local oldIndex
  for i, t in ipairs(D:GetContent("TheDeadminesForever").items) do if t == keysTable then oldIndex = i end end
  ns.SelectDungeon("TheDeadminesForever", oldIndex)
  local firstBoss
  for _, b in ipairs(D:BuildBossList("TheDeadminesForever")) do if not b.header then firstBoss = b.kr break end end
  out.oldCrumb, out.firstBoss = MiniAtlasLootCompactFrame.crumb.__text, firstBoss

  -- 3-2) 왼쪽 검색 "열쇠": 맨 아래 열쇠 줄 하나, 그 아래 "└ 열쇠" 보스 줄은 없다
  local sb = MiniAtlasLootCompactFrame.searchBox
  sb.__text = "열쇠" sb.__scripts.OnTextChanged(sb)
  out.leftSub, out.leftHit = 0, 0
  for _, f in ipairs(__frames) do
    if f.data and vis(f) then
      if f.data.sub then out.leftSub = out.leftSub + 1 end
      if f.data.shared then out.leftHit = out.leftHit + 1 end
    end
  end
  sb.__text = "" sb.__scripts.OnTextChanged(sb)

  -- 4) 아이템 검색: 열쇠는 "열쇠" 머리글 하나
  local idx = D:GetSearchIndex()
  local keyGroups = {}
  for _, g in ipairs(idx.groups) do
    for _, e in ipairs(g.entries) do if e.itemID == 7146 and D:GetContent(g.key).items[g.boss] == keysTable then keyGroups[#keyGroups + 1] = g.text end end
  end
  out.keyGroups = table.concat(keyGroups, " | ")

  -- 5) 혈투의 전장 도서: 세 칸 그대로, 검색에서는 "N곳 공용" 하나
  local books, bookOwners = nil, 0
  for _, d in ipairs(list) do
    if not d.header and not d.shared then
      local c = D:GetContent(d.key)
      for _, b in ipairs(D:BuildBossList(d.key)) do
        local t = not b.header and c.items[b.index]
        if t and t.name == "Books" then books = books or t if t == books then bookOwners = bookOwners + 1 end end
      end
    end
  end
  out.bookOwners = bookOwners
  local bookGroups = {}
  for _, g in ipairs(idx.groups) do
    if books and D:GetContent(g.key).items[g.boss] == books then bookGroups[#bookGroups + 1] = g.text end
  end
  out.bookGroups = table.concat(bookGroups, " | ")
  out.bookN = #bookGroups
  return out end''')(ns)

check(r['owners'] >= 2, 'AtlasLoot shares one key list between dungeons (%d)' % r['owners'])
check(r['otherHeader'] == '기타 목록' and r['lastShared'] and r['lastKr'] == '열쇠', 'bottom of the list: "기타 목록" > "열쇠" (%s > %s)' % (r['otherHeader'], r['lastKr']))
check(r['bossN'] == 1 and r['bossKr'] == '열쇠', 'its middle column is one "열쇠" row (%d, %s)' % (r['bossN'], r['bossKr']))
check(r['items'] > 10 and r['has7146'], 'it lists the keys (%d items)' % r['items'])
check(r['keysLeft'] is None, 'no dungeon keeps the key list (%s)' % r['keysLeft'])
check(r['shownItems'] >= 1, 'clicking it shows the keys on screen')
check(r['crumb'] is not None and '›' not in r['crumb'] and '열쇠' in r['crumb'], 'title line is just "열쇠", not "열쇠 › 열쇠" (%s)' % r['crumb'])
check(r['oldCrumb'] is not None and r['firstBoss'] in r['oldCrumb'], 'an old saved key index opens the first boss instead of an empty column (%s)' % r['oldCrumb'])
check(r['leftHit'] == 1 and r['leftSub'] == 0, 'left search "열쇠": the bottom row only, no "└ 열쇠" sub row (%d, %d)' % (r['leftHit'], r['leftSub']))
check(r['keyGroups'] == '열쇠', 'item search: keys under one "열쇠" header (%s)' % r['keyGroups'])
check(r['bookOwners'] == 3, 'Dire Maul books stay in the 3 Dire Maul wings (%d)' % r['bookOwners'])
check(r['bookN'] == 1 and r['bookGroups'] == '도서  ·  3곳 공용', 'item search: books once, "3곳 공용" (%s)' % r['bookGroups'])
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
