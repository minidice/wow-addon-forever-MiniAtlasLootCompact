# 오닉시아의 둥지 "기타 목록" 아래 "퀘스트 보상" 줄 (Extra_RaidQuests.lua): 오닉시아의 머리 퀘스트와 보상 셋, 쿠엘세라 벼리기
# 혈투의 전장 도서 목록의 책 (Data.BOOK_TOKENS): 포로르의 용 사냥 개론을 누르면 쿠엘세라
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

KEY = 'OnyxiasLair'
r = lua.eval('''function(ns, key)
  local D, L, out = ns.Data, ns.L, {}
  local function list(rows)
    local part = {}
    for _, e in ipairs(rows) do
      part[#part + 1] = e.header and ("#"..e.text) or (tostring(e.itemID)..(e.note and ("="..e.note) or ""))
    end
    return table.concat(part, ",")
  end
  ns.SelectTab("dungeons")
  local i, under, n = nil, false, 0
  for _, b in ipairs(D:BuildBossList(key)) do
    if b.header and b.text == L.EXTRA then under = true end
    if b.en == "Quest Rewards" then i = b.index n = n + 1 out.under = under out.name = b.kr end
  end
  out.count = n
  out.items = i and list(D:BuildItemList(key, i)) or ""
  for _, view in ipairs({ "list", "icon" }) do
    MiniAtlasLootCompactDB.itemView = view
    if i then ns.SelectDungeon(key, i) end
  end
  -- 검색: 용사냥꾼의 인장
  local heads = {}
  for _, g in ipairs(D:GetSearchIndex().groups) do
    for _, e in ipairs(g.entries) do if e.itemID == 18403 then heads[#heads + 1] = g.text end end
  end
  out.search = #heads..":"..table.concat(heads, " / ")
  -- 검색: 쿠엘세라 (오닉시아 퀘스트 보상, 혈투의 전장 도서 책 아래)
  local qs = {}
  for _, g in ipairs(D:GetSearchIndex().groups) do
    for _, e in ipairs(g.entries) do
      if e.itemID == 18348 then qs[#qs + 1] = g.text..(e.ofToken and ("<"..e.ofToken..":"..tostring(e.note)) or "") end
    end
  end
  table.sort(qs)
  out.qsearch = #qs..":"..table.concat(qs, " / ")
  -- 혈투의 전장 도서 목록: 책을 누르면 아래에 얻는 아이템 (목록·아이콘 보기 모두)
  local function vis(f)
    if not f.__shown then return false end
    local p = rawget(f, "__parent")
    while p do if rawget(p, "__hidden") then return false end p = rawget(p, "__parent") end
    return true
  end
  local function shown()
    local t = {}
    for _, f in ipairs(__frames) do
      local d = f.data
      if d and d.piece and type(d.ofSet) == "string" and d.ofSet:find("^tok") and vis(f) then t[#t + 1] = d.itemID.."="..tostring(d.note) end
    end
    table.sort(t)
    return table.concat(t, ",")
  end
  IsShiftKeyDown = function() return false end
  IsControlKeyDown = function() return false end
  local bk, bi = "DireMaulNorthForever", nil
  for _, b in ipairs(D:BuildBossList(bk)) do if b.en == "Books" then bi = b.index end end
  out.bookKey = bk..":"..tostring(bi)
  for _, view in ipairs({ "list", "icon" }) do
    ns.SetItemView(view)
    ns.SelectDungeon(bk, bi)
    out[view.."closed"] = shown()
    ns.ToggleSet(D.TokenKey(18401))
    out[view.."open"] = shown()
    ns.ToggleSet(D.TokenKey(18362))
    out[view.."open2"] = shown()
    ns.ToggleSet(D.TokenKey(18401)) ns.ToggleSet(D.TokenKey(18362))
  end
  out.isToken = tostring(D.IsToken(18401))..tostring(D.IsToken(279031))..tostring(D.IsToken(18348))
    ..tostring(D.IsToken({ itemID = 18401, noToken = true }))
  -- 호드, 진영 모름, 원본에 보상이 들어온 경우 (줄 함수만 직접)
  local function rows(content, faction)
    local save = UnitFactionGroup
    UnitFactionGroup = function() return faction end
    local got
    for _, fn in ipairs(D.ROWS["AtlasLootContinued_DungeonsAndRaids"]) do
      for _, x in ipairs(fn(content, key) or {}) do if x.en == "Quest Rewards" then got = list(x.items) end end
    end
    UnitFactionGroup = save
    return got or "none"
  end
  local plain = { items = { { name = "Onyxia", [1] = { { 1, 18423 } } } } }
  out.horde = rows(plain, "Horde")
  out.nofaction = rows(plain, nil)
  out.gone = rows({ items = { { name = "Quest Rewards", [1] = { { 1, 18406 }, { 2, 18348 } } } } }, "Alliance")
  out.headgone = rows({ items = { { name = "Quest Rewards", [1] = { { 1, 18406 } } } } }, "Alliance")
  out.qsgone = rows({ items = { { name = "Quest Rewards", [1] = { { 16, 18348 } } } } }, "Alliance")
  out.other = "none"
  for _, fn in ipairs(D.ROWS["AtlasLootContinued_DungeonsAndRaids"]) do
    for _, x in ipairs(fn(plain, "MoltenCore") or {}) do if x.en == "Quest Rewards" then out.other = "row" end end
  end
  return out end''')(ns, KEY)

print('items  =', r['items'])
print('horde  =', r['horde'])
print('search =', r['search'])
check(r['count'] == 1 and r['name'] == '퀘스트 보상' and r['under'], 'Onyxia\'s Lair: one "퀘스트 보상" row under "기타 목록" (%s)' % r['name'])
QS = '#쿠엘세라 벼리기  ·  혈투의 전장 라이드로스에게 전하기,18401=퀘스트 시작,#보상,18348'
check(r['items'] == '#얼라이언스의 승리  ·  스톰윈드 볼바르에게 전하기,18423=퀘스트 시작,#보상 (하나 선택),18406,18403,18404,' + QS,
      'Alliance: head quest, the three rewards, then Quel\'Serrar')
check(r['horde'] == '#호드의 승리  ·  오그리마 스랄에게 전하기,18422=퀘스트 시작,#보상 (하나 선택),18406,18403,18404,' + QS,
      'Horde: its own head quest and head, Quel\'Serrar for both factions')
check(r['nofaction'].count('#') == 5 and '18423' in r['nofaction'] and '18422' in r['nofaction'] and r['nofaction'].count('18403') == 1
      and r['nofaction'].count('18348') == 1, 'faction unknown: both head quests, rewards once, Quel\'Serrar once')
check(r['search'] == '1:오닉시아의 둥지  ›  퀘스트 보상', 'search: Dragonslayer\'s Signet once, under the row (%s)' % r['search'])
check(r['gone'] == 'none', 'no row once AtlasLoot lists a reward of each group')
check(r['headgone'] == QS, 'only Quel\'Serrar left once AtlasLoot lists a head reward (%s)' % r['headgone'])
check(r['qsgone'].endswith('18406,18403,18404') and '18348' not in r['qsgone'], 'only the head quest left once AtlasLoot lists Quel\'Serrar')
print('qsearch=', r['qsearch'])
print('book   =', r['bookKey'], '|', r['listopen'], '|', r['listopen2'], '|', r['iconopen2'])
check(r['qsearch'] == '2:도서  ·  3곳 공용<18401:오닉시아의 둥지에서 벼리기 / 오닉시아의 둥지  ›  퀘스트 보상',
      'search: Quel\'Serrar under the Onyxia quest row and under the Dire Maul book (%s)' % r['qsearch'])
for v in ('list', 'icon'):
    check(r[v+'closed'] == '' and r[v+'open'] == '18348=오닉시아의 둥지에서 벼리기' and r[v+'open2'] == '18348=오닉시아의 둥지에서 벼리기,18469=사제',
          '%s view: Dire Maul books, Foror\'s Compendium opens Quel\'Serrar, a class book its class item' % v)
check(r['isToken'] == 'truetruefalsefalse', 'IsToken: books and tier tokens, not the sword, not the quest-start book')
check(r['other'] == 'none', 'no row for other raids')

en = lua.eval('''function(path)
  local save = GetLocale
  GetLocale = function() return "enUS" end
  local t = {}
  assert(loadfile(path))("MiniAtlasLootCompact", t)
  GetLocale = save
  return t.L end''')(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'MiniAtlasLootCompact', 'Labels.lua').replace('\\', '/'))
check(en['RAID_QUESTS'] == 'Quest Rewards' and en['RAID_QUEST_TO']['THRALL'] == 'to Thrall, Orgrimmar'
      and en['RAID_QUEST_CHOICE'] == 'Rewards (choose one)' and en['RAID_QUEST_TO']['LYDROS'] == 'to Lydros, Dire Maul'
      and en['BOOK_QUELSERRAR'] == "forged in Onyxia's Lair" and en['HELP_BOOK'].find('book') > 0, 'English labels')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
