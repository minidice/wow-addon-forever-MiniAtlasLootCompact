# 던전 탭 "던전 공용 도안" 줄 (Extra_Recipes.lua + Extra_RecipeData.lua, Data.AddRows)
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local D, L, out = ns.Data, ns.L, {}
  local function vis(f)
    if not f.__shown then return false end
    local p = rawget(f, "__parent")
    while p do if rawget(p, "__hidden") then return false end p = rawget(p, "__parent") end
    return true
  end
  ns.SelectTab("dungeons")
  local list = D:BuildContentList()
  local function find(mapID)
    local all = {}
    for _, d in ipairs(list) do if not d.header and d.mapID == mapID then all[#all + 1] = d end end
    return all
  end
  local function recipeRow(key)
    local rows = D:BuildBossList(key)
    for i, b in ipairs(rows) do
      if b.added and b.en == "Dungeon Recipes" then return b, rows, i end
    end
    return nil, rows
  end

  -- 1) 검은바위 나락: 가운데 칸 "기타 목록" 아래 맨 끝, 번호 없음
  local brd = find(1584)[1]
  out.brd = brd and brd.kr
  local b, rows, at = recipeRow(brd.key)
  out.rowName = b and b.kr
  out.rowLast = b and at == #rows
  out.rowNoNum = b and b.num == nil
  local headerBefore = false
  for i = 1, (at or 1) - 1 do if rows[i].header and rows[i].text == L.EXTRA then headerBefore = true end end
  out.underExtra = headerBefore

  -- 2) 오른쪽 칸: 전문기술 머리글 + 도안, 도안 줄 아래 숙련도. 데이터 줄 수와 같다
  local items = D:BuildItemList(brd.key, b.index)
  local n, heads, firstHead, note = 0, {}, nil, nil
  for _, e in ipairs(items) do
    if e.header then
      heads[#heads + 1] = e.text
      firstHead = firstHead or e
    else
      n = n + 1
      note = note or e.note
    end
  end
  out.n, out.want = n, #ns.RECIPE_ZONES[1584]
  out.heads = table.concat(heads, ",")
  out.headIcon = firstHead and firstHead.icon
  out.note = note
  -- 아이콘 보기: 보스 아래 덧붙임처럼 전문기술 머리글은 한 줄씩, 도안은 두 칸씩 (머리글이 칸 안에 들어가지 않는다)
  local rowGrid = D.BuildItemGrid(items, {})
  local gh, cellHead, pairsN = {}, false, 0
  for _, g in ipairs(rowGrid) do
    if g.header then gh[#gh + 1] = g.text
    else
      if (g.left and g.left.header) or (g.right and g.right.header) then cellHead = true end
      if g.left and g.right and not g.pieces then pairsN = pairsN + 1 end
    end
  end
  out.rowGridHeads = table.concat(gh, ",")
  out.cellHead, out.rowPairs = cellHead, pairsN

  -- 죽음의 폐광: 원본이 스니드·쿠키 표에만 올린 공용 묶음 도안(Plans: Veteran's Gloves)도 던전 공용 도안에, 줄 아래 "<보스> 드랍 기록"
  local dm = find(1581)[1]
  local dmRow = recipeRow(dm.key)
  out.dmVeteran = nil
  for _, e in ipairs(D:BuildItemList(dm.key, dmRow.index) or {}) do
    if e.itemID == 251360 then out.dmVeteran = e.note end
  end
  -- 보스를 누르면: 그 보스 전리품에 이미 있는 도안은 덧붙임에서 빼고, 다른 보스에는 덧붙임으로
  local function tailHas(bossName, itemID)
    for _, bb in ipairs(D:BuildBossList(dm.key)) do
      if bb.en == bossName then
        local inOwn, inTail = false, false
        for _, e in ipairs(D:BuildItemList(dm.key, bb.index, bb.npcID) or {}) do
          if e.itemID == itemID then if e.tail then inTail = true else inOwn = true end end
        end
        return inOwn, inTail
      end
    end
  end
  out.sneedOwn, out.sneedTail = tailHas("Sneed", 251360)
  out.smiteOwn, out.smiteTail = tailHas("Mr. Smite", 251360)
  -- 스니드 화면: 원본 전리품(머리글 아래) 순서와 빈 머리글이 없는지
  for _, bb in ipairs(D:BuildBossList(dm.key)) do
    if bb.en == "Sneed" then
      local s, prevHead = {}, nil
      out.sneedEmptyHead = nil
      for _, e in ipairs(D:BuildItemList(dm.key, bb.index, bb.npcID) or {}) do
        if e.header then
          if prevHead and not prevHead.lead and not prevHead.section then out.sneedEmptyHead = prevHead.text end
          prevHead = e
        else prevHead = nil end
        s[#s + 1] = e.header and ("[" .. tostring(e.text) .. "]") or tostring(e.itemID)
      end
      out.sneedList = table.concat(s, " ")
    end
  end

  -- 3) 붉은십자군 수도원 4곳은 같은 줄(같은 표)을 같이 쓴다
  local sm = find(796)
  out.smN = #sm
  local same, first = true, nil
  for _, d in ipairs(sm) do
    local rb = recipeRow(d.key)
    local x = rb and D:ExtraEntry(d.key, rb.index)
    if not x then same = false end
    first = first or x
    if x ~= first then same = false end
  end
  out.smSame = same

  -- 4) 특정 몹만 떨구는 도안: 줄 아래 "숙련도 265  ·  <몹> 처치"
  local smRow = recipeRow(sm[1].key)
  for _, e in ipairs(D:BuildItemList(sm[1].key, smRow.index)) do
    if e.itemID == 255730 then out.npcNote = e.note end
  end

  -- 5) 데이터가 없는 던전에는 줄이 없다 (스트라솔름)
  local strat = find(2017)[1]
  out.stratHas = strat and recipeRow(strat.key) ~= nil

  -- 6) 아이템 이름 검색: 수도원 4곳 공용 도안은 한 번, 머리글 "붉은십자군 수도원 › 던전 공용 도안"
  local idx = D:GetSearchIndex()
  out.searchN, out.searchHead = 0, nil
  for _, g in ipairs(idx.groups) do
    for _, e in ipairs(g.entries) do
      if e.itemID == 255730 then out.searchN = out.searchN + 1 out.searchHead = g.text end
    end
  end

  -- 7) 화면: 그 줄을 누르면 아이템 줄 아래에 숙련도
  ns.SelectDungeon(brd.key, b.index)
  out.noteShown = false
  for _, f in ipairs(__frames) do
    if f.data and f.data.itemID and f.data.note and vis(f) and f.sub and (f.sub.__text or ""):find("숙련도", 1, true) then out.noteShown = true end
  end

  -- 9) 보스를 누르면: 맨 위 "전리품", 원본 전리품, 그 아래 "던전 공용 도안" + 같은 도안 목록
  local boss1 = rows[1]
  local bi = D:BuildItemList(brd.key, boss1.index, boss1.npcID)
  out.leadText = bi[1] and bi[1].header and bi[1].lead and bi[1].text
  local secAt, tailN, origN, origAfter = nil, 0, 0, false
  for i, e in ipairs(bi) do
    if e.section then secAt = i end
    if e.tail and not e.header then tailN = tailN + 1 end
    if not e.tail and not e.lead then
      origN = origN + 1
      if secAt then origAfter = true end
    end
  end
  out.secText = secAt and bi[secAt].text
  out.tailN, out.origN, out.origAfter = tailN, origN, origAfter
  -- 아이콘 보기: 맨 위 머리글 줄, 원본 배치 뒤에 "던전 공용 도안" 머리글 한 줄, 전문기술 머리글 줄, 도안은 두 칸씩
  local grid = D.BuildItemGrid(bi, {})
  out.gridFirst = grid[1] and grid[1].header and grid[1].text
  local gSec, gHeads, gPairs = nil, 0, 0
  for i, g in ipairs(grid) do
    if g.header and g.section then gSec = i end
    if gSec and i > gSec then
      if g.header then gHeads = gHeads + 1 elseif g.left and g.right and not g.pieces then gPairs = gPairs + 1 end
    end
  end
  out.gSecLast = gSec ~= nil and gSec > 2
  -- 목록 보기: "던전 공용 도안" 머리글 바로 앞에만 빈 줄 하나
  local ex = D.ExpandSets(bi, {})
  local spacers, spacerOk = 0, false
  for i, e in ipairs(ex) do
    if e.spacer then
      spacers = spacers + 1
      spacerOk = ex[i + 1] and ex[i + 1].section and e.text == "" or false
    end
  end
  out.spacers, out.spacerOk = spacers, spacerOk
  out.gHeads, out.gPairs = gHeads, gPairs
  -- 보스가 아닌 덧붙인 목록(ExtraList: 일반몹 등)에는 안 붙는다
  out.extraTail = nil
  for _, rb in ipairs(rows) do
    local raw = D:GetContent(brd.key).items[rb.index]
    if type(raw) == "table" and raw.ExtraList then
      out.extraTail = false
      for _, e in ipairs(D:BuildItemList(brd.key, rb.index, rb.npcID) or {}) do if e.tail or e.lead then out.extraTail = true end end
      break
    end
  end
  -- 데이터가 없는 던전의 보스는 그대로 (머리글 없음)
  local sRows = D:BuildBossList(strat.key)
  local si = D:BuildItemList(strat.key, sRows[1].index, sRows[1].npcID) or {}
  out.stratLead = si[1] and si[1].lead or false

  -- 8) 지우기 쉬운지: 등록을 빼면 그 줄만 사라진다
  local saved = D.ROWS.AtlasLootContinued_DungeonsAndRaids
  D.ROWS.AtlasLootContinued_DungeonsAndRaids = nil
  local gone = recipeRow(brd.key) == nil
  local nb = #D:BuildBossList(brd.key)
  D.ROWS.AtlasLootContinued_DungeonsAndRaids = saved
  out.removedOk = gone and nb < #rows
  return out end''')(ns)

check(r['brd'] == '검은바위 나락', 'Blackrock Depths found (%s)' % r['brd'])
check(r['rowName'] == '던전 공용 도안' and r['rowLast'] and r['rowNoNum'] and r['underExtra'],
      'row "던전 공용 도안" at the bottom, under "기타 목록", no number (%s)' % r['rowName'])
check(r['n'] == r['want'] and r['n'] > 0, 'right column lists every recipe of the dungeon (%s / %s)' % (r['n'], r['want']))
check(r['heads'] == '대장기술,가죽세공,재봉술' and r['headIcon'] == 'Trade_BlackSmithing',
      'profession headers in order, with icon (%s, %s)' % (r['heads'], r['headIcon']))
check(r['note'] == '숙련도 250', 'recipe line shows its skill (%s)' % r['note'])
check(r['rowGridHeads'] == '대장기술,가죽세공,재봉술' and not r['cellHead'] and r['rowPairs'] >= 8,
      'icon view of the row: profession headers as full rows, recipes two per row (%s, %s pairs)' % (r['rowGridHeads'], r['rowPairs']))
check(r['dmVeteran'] is not None and '드랍 기록' in r['dmVeteran'] and r['dmVeteran'].startswith('숙련도 80'),
      'boss-listed band recipe joins the dungeon row with its recorded bosses (%s)' % r['dmVeteran'])
check((not r['sneedOwn']) and r['sneedTail'], 'Sneed: the shared recipe leaves its loot and shows under the dungeon recipes (%s, %s)' % (r['sneedOwn'], r['sneedTail']))
check(r['sneedEmptyHead'] is None, 'Sneed: no empty header left behind (%s): %s' % (r['sneedEmptyHead'], r['sneedList']))
check((not r['smiteOwn']) and r['smiteTail'], 'Mr. Smite: the recipe shows in the dungeon recipe section (%s, %s)' % (r['smiteOwn'], r['smiteTail']))
check(r['smN'] == 4 and r['smSame'], 'Scarlet Monastery wings share one row (%s wings)' % r['smN'])
check(r['npcNote'] is not None and r['npcNote'].startswith('숙련도 265') and '처치' in r['npcNote'],
      'mob-only recipe names the mob (%s)' % r['npcNote'])
check(r['stratHas'] is False, 'no row for a dungeon without data (Stratholme)')
check(r['searchN'] == 1 and r['searchHead'] == '붉은십자군 수도원  ›  던전 공용 도안',
      'item search: shared row once, under the dungeon name (%s x%s)' % (r['searchHead'], r['searchN']))
check(r['noteShown'], 'the skill shows under the item on screen')
check(r['leadText'] == '전리품', 'boss loot starts with a "전리품" header (%s)' % r['leadText'])
check(r['secText'] == '던전 공용 도안' and r['tailN'] == r['want'] and r['origN'] > 0 and not r['origAfter'],
      'boss loot, then "던전 공용 도안" with every dungeon recipe (%s, %s recipes, %s loot)' % (r['secText'], r['tailN'], r['origN']))
check(r['gridFirst'] == '전리품' and r['gSecLast'] and r['gHeads'] == 3 and r['gPairs'] >= 8,
      'icon view: header on top, recipe section after the loot, profession headers, two per row (%s, %s heads, %s pairs)' % (r['gridFirst'], r['gHeads'], r['gPairs']))
check(r['spacers'] == 1 and r['spacerOk'], 'list view: one blank row right before "던전 공용 도안" (%s)' % r['spacers'])
check(r['extraTail'] is False, 'trash/extra lists do not get the recipe section (%s)' % r['extraTail'])
check(r['stratLead'] is False, 'bosses of a dungeon without data are unchanged')
check(r['removedOk'], 'without the registration only the row disappears')

# 9) 보스 레벨 구간: 묶음 도안은 떨구는 보스 레벨로 숙련도 단계가 정해진다 (와우헤드 Forever "Dropped by" 로 확인).
#    ~20 = 80/75, 21~25 = 95/100, 26~34 = 125, 35~45 = 200/190, 46~ = 250/235. 걸치면 둘 다, 그 단계가 없으면 가까운 아래 단계
lv = lua.eval('''function(ns)
  local D, out = ns.Data, {}
  local function skills(key, b)
    local s, seen, inTail, n = {}, {}, false, 0
    for _, e in ipairs(D:BuildItemList(key, b.index, nil, D:DefaultDifficulty(key, b.index)) or {}) do
      if e.section then inTail = true end
      if inTail and e.itemID then
        n = n + 1
        local k = tonumber((e.note or ""):match("(%d+)"))
        if k and not seen[k] then seen[k] = true s[#s + 1] = k end
      end
    end
    table.sort(s)
    return table.concat(s, "/"), n
  end
  local want = { ["BlackfathomDeepsForever"] = { "Ghamoo-ra", "Gelihast" }, ["ShadowfangKeepForever"] = { "Archmage Arugal", "Fel Steed / Shadow Charger", "Rethilgore" },
    ["WailingCavernsForever"] = { "Lord Cobrahn", "Mutanus the Devourer" }, ["Zul'FarrakForever"] = { "Dustwraith", "Sandfury Executioner", "Theka the Martyr" },
    ["BlackrockDepthsForever"] = { "Dark Coffer", "Lord Roccor" }, ["LowerBlackrockSpireForever"] = { "Highlord Omokk" } }
  for _, d in ipairs(D:BuildDungeonList()) do
    local names = not d.header and want[d.key]
    if names then
      for _, b in ipairs(D:BuildBossList(d.key)) do
        for _, nm in ipairs(names) do
          if not b.header and b.en == nm then local s, n = skills(d.key, b) out[nm] = s out[nm.."#"] = n end
        end
      end
    end
  end
  return out end''')(ns)
check(lv['Ghamoo-ra'] == '95/100', 'BFD Ghamoo-ra (25): 95/100 recipes only, no 125 (%s)' % lv['Ghamoo-ra'])
check(lv['Gelihast'] == '125', 'BFD Gelihast (26): 125 recipes only (%s)' % lv['Gelihast'])
check(lv['Archmage Arugal'] == '95/100', 'SFK Arugal (26): no 125 in the dungeon, so the next lower tier 95/100 (%s)' % lv['Archmage Arugal'])
check(lv['Fel Steed / Shadow Charger'] == '75/80/95/100', 'SFK Fel Steed (19-21): both tiers (%s)' % lv['Fel Steed / Shadow Charger'])
check(lv['Rethilgore'] == '75/80', 'SFK Rethilgore (20): 80/75 only (%s)' % lv['Rethilgore'])
check(lv['Lord Cobrahn'] == '75/80' and lv['Mutanus the Devourer'] == '95/100',
      'Wailing Caverns: level 20 boss 80/75, level 22 boss 95/100 (%s, %s)' % (lv['Lord Cobrahn'], lv['Mutanus the Devourer']))
check(lv['Dustwraith'] == '190/200' and lv['Sandfury Executioner'] == '235/250',
      "Zul'Farrak: level 45 boss 200/190, level 46 boss 250/235 (%s, %s)" % (lv['Dustwraith'], lv['Sandfury Executioner']))
check(lv['Theka the Martyr'] in (None, '190/200/235/250'), "Zul'Farrak Theka (45-46): both tiers (%s)" % lv['Theka the Martyr'])
check(lv['Dark Coffer#'] == r['want'] and lv['Lord Roccor#'] == r['want'],
      'BRD: boss without a level keeps every recipe, level 51 boss gets the whole 250/235 list (%s, %s / %s)' % (lv['Dark Coffer#'], lv['Lord Roccor#'], r['want']))
check(lv['Highlord Omokk#'] == 0, 'LBRS: mob-only recipes do not show under a boss (%s)' % lv['Highlord Omokk#'])

# 10) 단계 채우기: 같은 단계 보스는 그 단계 묶음을 다 떨군다 (와우헤드 Forever 보스 페이지). 원본이 다른 던전에 올린 같은 단계 도안으로 채운다.
#     도안을 하나도 안 떨구는 보스(Sneed's Shredder, Arugal's Voidwalker)는 덧붙임 없음
fl = lua.eval('''function(ns)
  local D, out = ns.Data, {}
  local function tailIDs(key, b)
    local ids, inTail = {}, false
    for _, e in ipairs(D:BuildItemList(key, b.index, nil, D:DefaultDifficulty(key, b.index)) or {}) do
      if e.section then inTail = true end
      if inTail and e.itemID then ids[e.itemID] = true end
    end
    return ids
  end
  local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
  for _, d in ipairs(D:BuildDungeonList()) do
    if not d.header and (d.key == "WailingCavernsForever" or d.key == "TheDeadminesForever" or d.key == "ShadowfangKeepForever" or d.key == "BlackfathomDeepsForever") then
      for _, b in ipairs(D:BuildBossList(d.key)) do
        if not b.header then
          local ids = tailIDs(d.key, b)
          out[b.en] = count(ids)
          if b.en == "Mutanus the Devourer" then out.mutLegs = ids[253938] and ids[253948] and true or false end
          if b.en == "Lord Cobrahn" then out.cobGown = ids[253902] and ids[253912] and true or false end
          if b.en == "Gelihast" then out.gelCirclet = ids[253976] and ids[253986] and true or false end
        end
      end
      if d.key == "WailingCavernsForever" then
        for _, row in ipairs(D:BuildBossList(d.key)) do
          if row.added and row.kr == ns.L.DUNGEON_RECIPES then
            local n, f = 0, 0
            for _, e in ipairs(D:BuildItemList(d.key, row.index, nil, D:DefaultDifficulty(d.key, row.index)) or {}) do
              if e.itemID then n = n + 1 if e.itemID == 253940 then f = f + 1 end end
            end
            out.wcRow, out.wcRowLegs = n, f
          end
        end
      end
    end
  end
  out.tip = ns.RecipeSharedPlaces(253940)
  return out end''')(ns)
check(fl['mutLegs'] and fl['Mutanus the Devourer'] == 26,
      'Wailing Caverns Mutanus (22): tailoring 100 leggings filled in, 26 tier-2 recipes (%s, %s)' % (fl['mutLegs'], fl['Mutanus the Devourer']))
check(fl['cobGown'] and fl['Lord Cobrahn'] == 28, 'Wailing Caverns Cobrahn (20): tailoring 75 gowns filled in, 28 tier-1 recipes (%s, %s)' % (fl['cobGown'], fl['Lord Cobrahn']))
check(fl['gelCirclet'] and fl['Gelihast'] == 28, 'BFD Gelihast (26): every tailoring 125 circlet, 28 tier-3 recipes (%s, %s)' % (fl['gelCirclet'], fl['Gelihast']))
check(fl['wcRowLegs'] == 1 and fl['wcRow'] == 54, 'Wailing Caverns row lists the filled recipes once (%s recipes)' % fl['wcRow'])
check(fl["Sneed's Shredder"] == 0 and fl["Arugal's Voidwalker"] == 0,
      "no recipes under bosses that drop none (Shredder %s, Voidwalker %s)" % (fl["Sneed's Shredder"], fl["Arugal's Voidwalker"]))
check(fl['Sneed'] == 28, 'Sneed keeps the full tier-1 list with his moved recipe (%s)' % fl['Sneed'])
check(fl['tip'] is not None and '통곡의 동굴' in fl['tip'], 'tooltip "보스 공용" places include the filled dungeon (%s)' % fl['tip'])

# 11) 원본이 도안 대신 만들어지는 아이템을 보스 표에 올린 것 (가죽 투구 여섯 개, 예: 검은심연 Gelihast 의 Brawler's Leather Helm 252512):
#     공용 드랍이라 전리품에서 빼고 아래 "던전 공용 도안" 에 그 도안(Pattern: Brawler's Leather Helm 252814)을 둔다.
#     harness 에 원본 Recipe / Profession 표가 없어서 진짜 값을 여기서 읽어 흉내 낸다
import re
ADD = os.environ.get('ADDONS_DIR', 'D:/Game/BattleNet/World of Warcraft/_forever_/Interface/AddOns').replace('\\', '/')
recipe = {int(i): int(sp) for i, sp in re.findall(r'^\s*\[(\d+)\]\s*=\s*\{\s*\d+,\s*\d+,\s*(\d+)\s*\}', open(ADD + '/AtlasLootContinued/Data/Recipe.lua', encoding='utf-8').read(), re.M)}
created = {int(s): int(i) for s, i in re.findall(r'^\s*\[(\d+)\]\s*=\s*\{\s*(\d+),', open(ADD + '/AtlasLootContinued/Data/Profession.lua', encoding='utf-8').read(), re.M)}
rmap = lua.table_from({i: recipe[i] for i in range(252814, 252820) if i in recipe})
cmap = lua.table_from({recipe[i]: created[recipe[i]] for i in range(252814, 252820) if i in recipe and recipe[i] in created})
hm = lua.eval('''function(ns, rmap, cmap)
  local D, out = ns.Data, {}
  local oldR, oldP = AtlasLoot.Data.Recipe, AtlasLoot.Data.Profession.GetCreatedItemID
  AtlasLoot.Data.Recipe = { GetRecipeData = function(id) local s = rmap[id] if s then return { 3, 125, s } end end }
  AtlasLoot.Data.Profession.GetCreatedItemID = function(s) return cmap[s] or oldP(s) end
  for _, d in ipairs(D:BuildDungeonList()) do
    if not d.header and d.key == "BlackfathomDeepsForever" then
      for _, b in ipairs(D:BuildBossList(d.key)) do
        if not b.header and b.en == "Gelihast" then
          local inTail = false
          for _, e in ipairs(D:BuildItemList(d.key, b.index, nil, D:DefaultDifficulty(d.key, b.index)) or {}) do
            if e.section then inTail = true end
            if e.itemID == 252512 then out.helmLoot = not inTail end
            if e.itemID == 252814 and inTail then out.patternTail = true end
            if e.itemID == 6906 and not inTail then out.ownLoot = true end
          end
        end
      end
    end
  end
  AtlasLoot.Data.Recipe, AtlasLoot.Data.Profession.GetCreatedItemID = oldR, oldP
  out.made = cmap[rmap[252814]]
  return out end''')(ns, rmap, cmap)
check(hm['made'] == 252512, 'Pattern: Brawler\'s Leather Helm makes item 252512 (%s)' % hm['made'])
check(not hm['helmLoot'] and hm['patternTail'] and hm['ownLoot'],
      'Gelihast: the boss-listed crafted helm leaves the loot, its pattern shows under the dungeon recipes, own loot stays (%s, %s, %s)' % (hm['helmLoot'], hm['patternTail'], hm['ownLoot']))
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
