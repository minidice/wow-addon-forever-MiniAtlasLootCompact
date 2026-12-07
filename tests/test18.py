# 아탈학카르 신전 "직업퀘스트 보상" 줄 (Extra_ClassQuests.lua): 직업마다 머리글로 나눈 50레벨 직업 퀘스트 보상
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

# 원본이 붙이는 "퀘스트 보상" 줄도 진짜 파일로 (원본 toc 순서: data-forever-quests.lua, QuestRewards.lua)
MOD = 'AtlasLootContinued_DungeonsAndRaids'
priv = lua.table()
for f in ('data-forever-quests.lua', 'QuestRewards.lua'):
    run(os.path.join(U, MOD, f), MOD, priv)

r = lua.eval('''function(ns)
  local D, L, out = ns.Data, ns.L, {}
  local function vis(f)
    if not f.__shown then return false end
    local p = rawget(f, "__parent")
    while p do if rawget(p, "__hidden") then return false end p = rawget(p, "__parent") end
    return true
  end
  LOCALIZED_CLASS_NAMES_MALE = { WARRIOR = "전사", PALADIN = "성기사", HUNTER = "사냥꾼", ROGUE = "도적", PRIEST = "사제",
    SHAMAN = "주술사", MAGE = "마법사", WARLOCK = "흑마법사", DRUID = "드루이드" }
  RAID_CLASS_COLORS = { MAGE = { colorStr = "ff3fc7eb" } }
  UnitClass = function() return "마법사", "MAGE" end
  C_QuestLog = { GetTitleForQuestID = function(id) if id == 8425 then return "게임이 준 이름" end end }
  ns.SelectTab("dungeons")
  local temple, rowsElsewhere = nil, 0
  local function classRow(key)
    local rows = D:BuildBossList(key)
    for i, b in ipairs(rows) do if b.added and b.en == "Class Quest Rewards" then return b, i, rows end end
    return nil, nil, rows
  end
  for _, d in ipairs(D:BuildContentList()) do
    if not d.header then
      if d.mapID == 1477 then temple = d
      elseif classRow(d.key) then rowsElsewhere = rowsElsewhere + 1 end
    end
  end
  out.elsewhere = rowsElsewhere
  local b, at, rows = classRow(temple.key)
  out.name, out.noNum = b and b.kr, b and b.num == nil
  out.prev, out.next = rows[at - 1] and rows[at - 1].kr, rows[at + 1] and rows[at + 1].kr
  local headerAbove = false
  for i = 1, at - 1 do if rows[i].header and rows[i].text == L.EXTRA then headerAbove = true end end
  out.below = headerAbove

  local function read()
    local row = classRow(temple.key)
    if not row then return nil end
    local heads, groups, n = {}, {}, 0
    for _, e in ipairs(D:BuildItemList(temple.key, row.index)) do
      if e.header then heads[#heads + 1] = e.text groups[#groups + 1] = {}
      else n = n + 1 table.insert(groups[#groups], e.itemID) end
    end
    local g = {}
    for i, x in ipairs(groups) do g[i] = table.concat(x, ",") end
    return table.concat(heads, "\\n"), table.concat(g, "\\n"), n
  end
  out.heads, out.groups, out.n = read()
  local list = D:BuildItemList(temple.key, b.index)
  -- 목록 보기: 직업 사이마다 빈 줄 하나 (첫 직업 앞에는 없음)
  local ex, sp = D.ExpandSets(list, {}), 0
  for i, e in ipairs(ex) do if e.spacer then sp = sp + 1 end end
  out.spacers, out.firstSpacer = sp, ex[1].spacer or false
  -- 아이콘 보기: 머리글은 한 줄, 아이템은 두 칸씩, 다른 직업과 한 줄에 섞이지 않는다
  local grid, gh, pairsN, mixed, cls = D.BuildItemGrid(list, {}), 0, 0, false, {}
  local cur
  for _, e in ipairs(list) do if e.header then cur = e else cls[e] = cur end end
  for _, g in ipairs(grid) do
    if g.header then gh = gh + 1
    else
      pairsN = pairsN + 1
      if g.left and g.right and cls[g.left] ~= cls[g.right] then mixed = true end
    end
  end
  out.gridHeads, out.gridRows, out.mixed = gh, pairsN, mixed
  -- 화면: 줄을 누르면 머리글과 아이템이 보인다
  for _, view in ipairs({ "list", "icon" }) do
    MiniAtlasLootCompactDB.itemView = view
    ns.SelectDungeon(temple.key, b.index)
    local head = false
    for _, f in ipairs(__frames) do
      if vis(f) and f.head and f.head.__shown ~= false and (f.head.__text or ""):find("마법사", 1, true) then head = true end
    end
    out["shown_"..view] = head
  end
  -- 검색: 한 번만, "아탈학카르 신전 › 직업퀘스트 보상"
  out.searchN = 0
  for _, g in ipairs(D:GetSearchIndex().groups) do
    for _, e in ipairs(g.entries) do if e.itemID == 20035 then out.searchN = out.searchN + 1 out.searchHead = g.text end end
  end
  -- 진영이 달라도 전부
  local oldF = UnitFactionGroup
  UnitFactionGroup = function() return "Horde" end
  local _, _, hn = read()
  out.hordeN = hn
  UnitFactionGroup = oldF
  -- 직업을 모르면 전사부터
  UnitClass = nil
  out.noClass = (read()):match("^[^\\n]+")
  -- 원본이 한 직업의 보상을 넣으면 그 직업만 빠지고, 다 넣으면 줄이 없다
  local c = D:GetContent(temple.key)
  local oneKey = #c.items + 1
  c.items[oneKey] = { name = "Quest Rewards", ExtraList = true, [1] = { { 1, "INV_Misc_Note_01", nil, "x" }, { 2, 22274 } } }
  local h1, _, n1 = read()
  out.partHasDruid, out.partN = h1:find("드루이드", 1, true) ~= nil, n1
  c.items[oneKey] = { name = "Quest Rewards", ExtraList = true, [1] = { { 1, 22274 }, { 2, 20035 }, { 3, 20521 }, { 4, 20504 },
    { 5, 20083 }, { 6, 19984 }, { 7, 19990 }, { 8, 20369 }, { 9, 20536 } } }
  out.allGone = read() == nil
  c.items[oneKey] = nil
  return out end''')(ns)

heads = r['heads'].split('\n')
groups = [set(map(int, g.split(','))) for g in r['groups'].split('\n')]
WANT = {
    '전사': {20521, 20130, 20517}, '성기사': {20504, 20512, 20505, 20620}, '사냥꾼': {20083, 19991, 19992},
    '도적': {19984, 20255, 19982}, '사제': {19990, 20082, 20006}, '주술사': {20369, 20503, 20556},
    '마법사': {20035, 20037, 20036}, '흑마법사': {20536, 20534, 20530}, '드루이드': {22274, 22272, 22458},
}
names = [h.split('  ·  ')[0].replace('|cff3fc7eb', '').replace('|r', '') for h in heads]
check(r['name'] == '직업퀘스트 보상' and r['noNum'], 'row name, no number (%s)' % r['name'])
check(r['below'] and r['prev'] == '퀘스트 보상' and r['next'] == '던전 공용 도안',
      'under "기타 목록", between the original quest rewards and the shared recipes (%s / %s)' % (r['prev'], r['next']))
check(r['elsewhere'] == 0, 'only in the temple (%s)' % r['elsewhere'])
check(dict(zip(names, groups)) == WANT and len(names) == 9, 'nine classes, each with its own rewards (%s)' % names)
check(r['n'] == 28, '28 rewards (%s)' % r['n'])
check(heads[0] == '|cff3fc7eb마법사|r  ·  몰파즈 처치  ·  몰파즈', 'my class first, class color, quest and boss in Korean (%s)' % heads[0])
check(heads[1] == '전사  ·  게임이 준 이름  ·  발코니 6 트롤', "the game's quest name comes first (%s)" % heads[1])
check(r['spacers'] == 8 and not r['firstSpacer'], 'list view: a gap between classes (%s)' % r['spacers'])
check(r['gridHeads'] == 9 and r['gridRows'] == 18 and not r['mixed'], 'icon view: a header per class, classes never share a row (%s, %s)' % (r['gridHeads'], r['gridRows']))
check(r['shown_list'] and r['shown_icon'], 'shown on screen in both views (%s, %s)' % (r['shown_list'], r['shown_icon']))
check(r['searchN'] == 1 and '아탈학카르 신전' in r['searchHead'] and '직업퀘스트 보상' in r['searchHead'], 'item search finds it once (%s: %s)' % (r['searchN'], r['searchHead']))
check(r['hordeN'] == 28, 'same list for the Horde (%s)' % r['hordeN'])
check(r['noClass'].startswith('전사'), 'unknown class: Warrior first (%s)' % r['noClass'])
check(not r['partHasDruid'] and r['partN'] == 25, 'a class AtlasLoot lists itself is left out (%s)' % r['partN'])
check(r['allGone'], 'no row once AtlasLoot lists every class')

# 설치된 다른 애드온의 목록과 같은지 (없으면 건너뜀)
dqa = os.path.join(U, 'DungeonQuestAtlas', 'Data', 'Quests.lua')
if os.path.exists(dqa):
    import re
    s = open(dqa, encoding='utf-8').read()
    got = []
    for q in (8425, 8418, 8232, 8236, 8257, 8413, 8253, 8422, 9053):
        m = re.search(r'^\s*\[%d\] = .*?rewards = \{ ([\d, ]+) \}' % q, s, re.M)
        got.append({int(x) for x in m.group(1).split(',')} if m else None)
    check(got == list(WANT[n] for n in ('전사', '성기사', '사냥꾼', '도적', '사제', '주술사', '마법사', '흑마법사', '드루이드')),
          'same rewards as DungeonQuestAtlas')

print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
