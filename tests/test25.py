# 오닉시아의 둥지 "기타 목록" 아래 "퀘스트 보상" 줄 (Extra_RaidQuests.lua): 오닉시아의 머리 퀘스트와 보상 셋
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
  out.gone = rows({ items = { { name = "Quest Rewards", [1] = { { 1, 18406 } } } } }, "Alliance")
  out.other = "none"
  for _, fn in ipairs(D.ROWS["AtlasLootContinued_DungeonsAndRaids"]) do
    for _, x in ipairs(fn(plain, "MoltenCore") or {}) do if x.en == "Quest Rewards" then out.other = "row" end end
  end
  return out end''')(ns, KEY)

print('items  =', r['items'])
print('horde  =', r['horde'])
print('search =', r['search'])
check(r['count'] == 1 and r['name'] == '퀘스트 보상' and r['under'], 'Onyxia\'s Lair: one "퀘스트 보상" row under "기타 목록" (%s)' % r['name'])
check(r['items'] == '#얼라이언스의 승리  ·  스톰윈드 볼바르에게 전하기,18423=퀘스트 시작,#보상 (하나 선택),18406,18403,18404',
      'Alliance: head quest, then the three rewards')
check(r['horde'] == '#호드의 승리  ·  오그리마 스랄에게 전하기,18422=퀘스트 시작,#보상 (하나 선택),18406,18403,18404',
      'Horde: its own head quest and head')
check(r['nofaction'].count('#') == 3 and '18423' in r['nofaction'] and '18422' in r['nofaction'] and r['nofaction'].count('18403') == 1,
      'faction unknown: both quests, rewards once')
check(r['search'] == '1:오닉시아의 둥지  ›  퀘스트 보상', 'search: Dragonslayer\'s Signet once, under the row (%s)' % r['search'])
check(r['gone'] == 'none', 'no row once AtlasLoot lists a reward')
check(r['other'] == 'none', 'no row for other raids')

en = lua.eval('''function(path)
  local save = GetLocale
  GetLocale = function() return "enUS" end
  local t = {}
  assert(loadfile(path))("MiniAtlasLootCompact", t)
  GetLocale = save
  return t.L end''')(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'MiniAtlasLootCompact', 'Labels.lua').replace('\\', '/'))
check(en['RAID_QUESTS'] == 'Quest Rewards' and en['RAID_QUEST_TO']['THRALL'] == 'to Thrall, Orgrimmar'
      and en['RAID_QUEST_CHOICE'] == 'Rewards (choose one)', 'English labels')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
