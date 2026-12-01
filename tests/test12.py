# 평판 탭에 붙인 원본에 없는 페이지: 아제로스 상업 관리국 / 듀로타 보급 물류 (Extra_Commerce.lua, Data.AddPage)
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
  local KEY = "__page:Commerce"
  ns.SelectTab("factions")
  local list = D:BuildContentList()

  -- 1) "기타 진영" 묶음 맨 끝, 신규 표시, 이름은 게임이 주는 평판 이름
  local group, page, after
  for i, d in ipairs(list) do
    if d.header then group = d.en
    elseif d.key == KEY then page = d out.pageGroup = group after = list[i + 1] end
  end
  out.found = page ~= nil
  out.isNew = page and page.isNew
  out.name = page and page.kr
  out.lastInGroup = (after == nil) or after.header == true

  -- 2) 가운데 칸: 보상 + 직업 7개
  local rows = D:BuildBossList(KEY)
  local names = {}
  for _, b in ipairs(rows) do names[#names + 1] = b.kr end
  out.rows = table.concat(names, ",")

  -- 3) 보상: 탈것·애완동물·휘장·허가증·장난감 5개, 줄 아래 호의 가격 (얼라이언스 것)
  local rew = D:BuildItemList(KEY, 1)
  out.rewN = #rew
  out.mountNote = rew[1] and rew[1].itemID == 262766 and rew[1].note
  out.tabard = rew[3] and rew[3].itemID

  -- 4) 대장기술 도안 63개: 30칸씩 다음 페이지 (index 101 부터), 도안 아래 만드는 아이템, 호의 · 숙련도
  local bs
  for _, b in ipairs(rows) do if b.en == "Blacksmithing" then bs = b.index end end
  local items = D:BuildItemList(KEY, bs)
  out.bsN = #items
  out.idx31 = items[31] and items[31].index
  out.idx30 = items[30] and items[30].index
  out.firstNote = items[1] and items[1].note
  out.firstMade = items[1] and items[1].made
  local grid = D.BuildItemGrid(items, {})
  out.pageHeads = 0
  for _, g in ipairs(grid) do if g.header then out.pageHeads = out.pageHeads + 1 end end

  -- 5) 화면: 페이지 → 보상을 열면 아이템 줄 아래에 "호의 6000"
  ns.SelectDungeon(KEY, 1)
  out.noteShown = false
  for _, f in ipairs(__frames) do
    if f.data and f.data.itemID == 262766 and vis(f) and f.sub and (f.sub.__text or ""):find("호의 6000", 1, true) then out.noteShown = true end
  end

  -- 6) 아이템 이름 검색으로 도안을 찾으면 "페이지 › 연금술" 머리글
  local idx = D:GetSearchIndex()
  out.searchHead = nil
  for _, g in ipairs(idx.groups) do
    for _, e in ipairs(g.entries) do if e.itemID == 250376 then out.searchHead = g.text end end
  end

  -- 7) 호드 캐릭터면 호드 휘장
  local oldUFG = UnitFactionGroup
  UnitFactionGroup = function() return "Horde" end
  D.PAGES.AtlasLootContinued_Factions[1]._rows = nil
  out.hordeTabard = D:BuildItemList(KEY, 1)[3].itemID
  UnitFactionGroup = oldUFG
  D.PAGES.AtlasLootContinued_Factions[1]._rows = nil

  -- 8) 지우기 쉬운지: 등록을 빼면 페이지만 사라지고 나머지 목록은 그대로
  local before = 0
  for _, d in ipairs(list) do if not d.header then before = before + 1 end end
  local saved = D.PAGES.AtlasLootContinued_Factions
  D.PAGES.AtlasLootContinued_Factions = nil
  local after2, still = 0, false
  for _, d in ipairs(D:BuildContentList()) do
    if not d.header then after2 = after2 + 1 end
    if d.key == KEY then still = true end
  end
  D.PAGES.AtlasLootContinued_Factions = saved
  out.removedOk = (not still) and after2 == before - 1
  return out end''')(ns)

check(r['found'] and r['pageGroup'] == 'Secondary factions' and r['lastInGroup'], 'page at the end of "Secondary factions" (%s)' % r['pageGroup'])
check(r['isNew'], 'page has the new tag')
check(r['name'] == 'Faction2586', 'page name comes from the game faction name (%s)' % r['name'])
check(r['rows'] == '보상,연금술,대장기술,요리,마법부여,기계공학,가죽세공,재봉술', 'middle column: rewards + 7 professions (%s)' % r['rows'])
check(r['rewN'] == 5 and r['mountNote'] == '호의 6000', 'rewards: 5 items, mount costs 6000 favor (%s, %s)' % (r['rewN'], r['mountNote']))
check(r['tabard'] == 262765 and r['hordeTabard'] == 262764, 'faction items follow the character (%s / %s)' % (r['tabard'], r['hordeTabard']))
check(r['bsN'] == 63 and r['idx30'] == 30 and r['idx31'] == 101 and r['pageHeads'] == 3, 'blacksmithing 63 recipes, 30 per page (%s, %s, %s, %s pages)' % (r['bsN'], r['idx30'], r['idx31'], r['pageHeads']))
check(r['firstNote'] == '호의 30 · 숙련도 45' and r['firstMade'] == 250516, 'recipe line: favor and skill, crafted item below (%s, %s)' % (r['firstNote'], r['firstMade']))
check(r['noteShown'], 'the favor price shows under the item on screen')
check(r['searchHead'] is not None and '연금술' in r['searchHead'], 'item search finds a recipe under the page (%s)' % r['searchHead'])
check(r['removedOk'], 'without the registration only the page disappears')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
