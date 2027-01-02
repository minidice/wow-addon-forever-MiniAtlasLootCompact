
# 열쇠와, 원본이 여러 칸에 같이 붙인 공용 목록
#  1. 지금 원본 (13046 부터): 여러 던전 공용 목록은 없다. 열쇠는 그 던전의 "기타" 에, 전부는 수집품 > "열쇠" 에
#     한 던전의 여러 칸만 같이 쓰는 목록(혈투의 전장 동·서·북의 "도서"): 그 던전에 그대로, 아이템 검색에서만 한 번 ("N곳 공용")
#  2. 여러 던전이 같이 쓰는 목록이 다시 생기면 (예전 원본처럼 열쇠 목록 하나를 던전 10곳에 붙여 넣고 확인):
#     각 던전에서 빼고, 목록 맨 아래 "기타 목록 > 열쇠" 한 줄로
import os, sys
SRC = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0]

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

# --- 1. 지금 원본 ---
exec(SRC)
n = lua.eval('''function(ns)
  local D, L, out = ns.Data, ns.L, {}
  ns.SelectTab("dungeons")
  local list = D:BuildContentList()
  -- 여러 던전 공용 줄도, "Keys" 목록도 없다
  for _, d in ipairs(list) do
    if d.shared or (d.header and d.text == L.EXTRA) then out.shared = d.kr or d.text end
  end
  -- "기타" 줄 안의 "열쇠" 머리글 바로 아래가 그 던전 열쇠
  local keys = {}
  for _, d in ipairs(list) do
    if not d.header then
      for _, b in ipairs(D:BuildBossList(d.key)) do
        if not b.header and b.en == "Keys" then out.keysRow = d.kr end
        if not b.header and b.en == "Misc" then
          if b.kr ~= "기타" then out.miscName = b.kr end
          local items = D:BuildItemList(d.key, b.index, b.npcID) or {}
          for i, e in ipairs(items) do
            if e.header and e.text:sub(1, #"열쇠") == "열쇠" then keys[#keys + 1] = d.key..":"..tostring(items[i + 1] and items[i + 1].itemID) end
          end
        end
      end
    end
  end
  out.keys = table.concat(keys, " ")

  -- 아이템 검색: The Scarlet Key(7146)는 수도원 네 곳에서
  local idx, found = D:GetSearchIndex(), 0
  for _, g in ipairs(idx.groups) do for _, e in ipairs(g.entries) do if e.itemID == 7146 then found = found + 1 end end end
  out.searchKey = found

  -- 혈투의 전장 도서: 세 칸 그대로, 검색에서는 "N곳 공용" 하나
  local books, bookOwners = nil, 0
  for _, d in ipairs(list) do
    if not d.header then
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

  -- 수집품 > 열쇠: 던전 "기타" 의 열쇠가 다 있다
  ns.SelectTab("collections")
  local have = {}
  for _, d in ipairs(D:BuildContentList()) do
    if not d.header and d.en == "Keys" then
      out.pageKr = d.kr
      for _, b in ipairs(D:BuildBossList(d.key)) do if not b.header then
        for _, e in ipairs(D:BuildItemList(d.key, b.index, b.npcID) or {}) do if e.itemID then have[e.itemID] = true end end
      end end
    end
  end
  for _, k in ipairs(keys) do
    local id = tonumber(k:match(":(%d+)$"))
    if not id or not have[id] then out.notOnPage = k end
  end
  return out end''')(ns)
got = dict(k.rsplit(':', 1) for k in n['keys'].split())
check(n['shared'] is None and n['keysRow'] is None, 'AtlasLoot has no list shared between dungeons now, so no "기타 목록" group (%s, %s)' % (n['shared'], n['keysRow']))
check(len(got) >= 10 and n['miscName'] is None and sorted(got.values()).count('7146') == 4, 'each dungeon has its own key under "기타" (%d dungeons, %s)' % (len(got), n['keys']))
check(n['searchKey'] == 4, 'item search finds The Scarlet Key in the 4 Scarlet Monastery wings (%d)' % n['searchKey'])
check(n['pageKr'] == '열쇠' and n['notOnPage'] is None, 'Collections > 열쇠 has every dungeon key (%s, missing %s)' % (n['pageKr'], n['notOnPage']))
check(n['bookOwners'] == 3, 'Dire Maul books stay in the 3 Dire Maul wings (%d)' % n['bookOwners'])
check(n['bookN'] == 1 and n['bookGroups'] == '도서  ·  3곳 공용', 'item search: books once, "3곳 공용" (%s)' % n['bookGroups'])

# --- 2. 여러 던전이 같이 쓰는 목록 ---
exec(SRC)
lua.eval('''function(ns)
  local D = ns.Data
  ns.SelectTab("dungeons")
  -- 예전 원본처럼 같은 Lua 테이블 하나를 던전 10곳(같은 MapID 의 칸 포함) 맨 뒤에
  local diff
  for _, t in ipairs(D:GetContent("TheDeadminesForever").items) do if t.ExtraList then for k in pairs(t) do if type(k) == "number" then diff = k end end end end
  local KEYS = { name = "Keys", ExtraList = true, [diff] = {} }
  for i, id in ipairs({ 16309, 12344, 17191, 7146, 12382, 6893, 11000, 11140, 18249, 13704, 11197, 18266 }) do KEYS[diff][i] = { i, id } end
  local n = 0
  for _, d in ipairs(D:BuildContentList()) do
    if not d.header and (n < 7 or d.key:find("^DireMaul")) then
      table.insert(D:GetContent(d.key).items, KEYS)
      n = n + 1
    end
  end
  ns.SelectTab("crafting") ns.SelectTab("dungeons")
end''')(ns)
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
  out.oldCrumb = MiniAtlasLootCompactFrame.crumb.__text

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

  return out end''')(ns)

check(r['owners'] >= 8, 'test data: one key list shared by many dungeon rows (%d)' % r['owners'])
check(r['otherHeader'] == '기타 목록' and r['lastShared'] and r['lastKr'] == '열쇠', 'bottom of the list: "기타 목록" > "열쇠" (%s > %s)' % (r['otherHeader'], r['lastKr']))
check(r['bossN'] == 1 and r['bossKr'] == '열쇠', 'its middle column is one "열쇠" row (%d, %s)' % (r['bossN'], r['bossKr']))
check(r['items'] > 10 and r['has7146'], 'it lists the keys (%d items)' % r['items'])
check(r['keysLeft'] is None, 'no dungeon keeps the key list (%s)' % r['keysLeft'])
check(r['shownItems'] >= 1, 'clicking it shows the keys on screen')
check(r['crumb'] is not None and '›' not in r['crumb'] and '열쇠' in r['crumb'], 'title line is just "열쇠", not "열쇠 › 열쇠" (%s)' % r['crumb'])
check(r['oldCrumb'] is not None and '전체' in r['oldCrumb'], 'an old saved key index opens the first row (All) instead of an empty column (%s)' % r['oldCrumb'])
check(r['leftHit'] == 1 and r['leftSub'] == 0, 'left search "열쇠": the bottom row only, no "└ 열쇠" sub row (%d, %d)' % (r['leftHit'], r['leftSub']))
check(r['keyGroups'] == '열쇠', 'item search: keys under one "열쇠" header (%s)' % r['keyGroups'])
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
