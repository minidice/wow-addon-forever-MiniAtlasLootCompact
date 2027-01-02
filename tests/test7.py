# /alk 검수 : 보스 NPC 이름을 게임(툴팁)에서 받아 우리 번역과 비교, 던전 이름은 파티 찾기 목록과 비교
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local D, C, out = ns.Data, ns.NameCheck, {}
  local said = {}
  local oldPrint = print
  print = function(s) said[#said + 1] = tostring(s) end
  local function heard(pat) for _, s in ipairs(said) do if s:find(pat, 1, true) then return s end end end
  local function pump(n) for _ = 1, n do if C.frame and C.frame.__scripts.OnUpdate then C.frame.__scripts.OnUpdate(C.frame, 0.25) end end end

  -- 화면은 다른 탭을 보고 있어도 검수는 던전 데이터를 읽는다
  ns.SelectTab("crafting")
  local proxy = setmetatable({ tab = D.TAB_BY_KEY.dungeons, MODULE = D.TAB_BY_KEY.dungeons.module }, { __index = D })
  local list = proxy:BuildContentList()

  -- 보스 고르기: 맞는 이름 / 틀린 이름 / 늦게 오는 이름 / 끝내 안 오는 이름 / 여러 NPC 묶음
  local single, group = {}, nil
  local game = {}
  for _, d in ipairs(list) do
    if not d.header and not d.shared then
      for _, b in ipairs(proxy:GetContent(d.key).items) do
        if type(b) == "table" and b.npcID and type(b.name) == "string" then
          local kr = D.BossName(b, ns.Plain(b.name))
          local ids = type(b.npcID) == "table" and b.npcID or { b.npcID }
          -- 기본: 우리 이름 그대로 (맞음). 같은 NPC 가 두 번 나오면 처음 것
          for _, id in ipairs(ids) do if game[id] == nil then game[id] = kr end end
          if type(b.npcID) == "number" then
            single[#single + 1] = { id = b.npcID, kr = kr, dungeon = d.kr }
          elseif not group then
            group = { ids = b.npcID, kr = kr }
          end
        end
      end
    end
  end
  local okB, wrongB, lateB, silentB = single[1], single[2], single[3], single[4]
  local asked = {}
  game[wrongB.id] = "틀린게임이름"
  game[silentB.id] = nil
  if group then for i, id in ipairs(group.ids) do game[id] = (i == 1) and group.kr or (group.kr.."?") end end
  C_TooltipInfo = { GetHyperlink = function(link)
    local id = tonumber(link:match("Creature%-0%-0%-0%-0%-(%d+)%-"))
    asked[id] = (asked[id] or 0) + 1
    if id == lateB.id and asked[id] < 2 then return { lines = {} } end -- 처음엔 아직 모름
    local n = game[id]
    if n then return { lines = { { leftText = n } } } end
  end }
  GetLocale = function() return "koKR" end
  -- 파티 찾기: 첫 던전 이름만 같은 이름으로 있음
  local firstD
  for _, d in ipairs(list) do if not d.header then firstD = d break end end
  GetLFGDungeonInfo = function(id)
    if id == 1 then return firstD.kr, 1, 0, 10, 20 end
    if id == 2 then return "다른 이름 던전", 1, 0, 30, 40 end
  end
  MiniAtlasLootCompactDB.nameCheck = nil

  SlashCmdList.MINIATLASLOOTCOMPACT("검수")
  out.started = heard("이름 검수 시작") ~= nil
  SlashCmdList.MINIATLASLOOTCOMPACT("검수")
  out.busy = heard("이미 진행 중") ~= nil
  pump(200)
  local res = MiniAtlasLootCompactDB.nameCheck
  out.saved = res ~= nil
  out.running = C.running
  out.tabKept = D.tab.key
  if res then
    out.total, out.same = res.bossTotal, res.bossSame
    out.locale = res.locale
    out.diffN, out.noN, out.partN = #res.bossDiff, #res.bossNoAnswer, res.bossPartial
    out.wrongListed = false
    for _, s in ipairs(res.bossDiff) do if s:find("틀린게임이름", 1, true) and s:find(tostring(wrongB.id), 1, true) and s:find(wrongB.kr, 1, true) then out.wrongListed = true end end
    out.silentListed = false
    for _, s in ipairs(res.bossNoAnswer) do if s:find("npc "..silentB.id, 1, true) then out.silentListed = true end end
    out.lateName = res.npcNames[lateB.id]
    out.lateAsked = asked[lateB.id]
    out.silentAsked = asked[silentB.id]
    out.groupOk = group == nil or res.npcNames[group.ids[1]] == group.kr
    out.groupDiffs = 0
    if group then for _, s in ipairs(res.bossDiff) do if s:find(group.kr.."?", 1, true) then out.groupDiffs = out.groupDiffs + 1 end end end
    out.lfgN = #res.lfg
    out.firstInLFG = true
    for _, s in ipairs(res.dungeonNotInLFG) do if s:find(firstD.key.." /", 1, true) == 1 then out.firstInLFG = false end end
    out.notInLFG = #res.dungeonNotInLFG
    out.dungeons = 0
    for _, d in ipairs(list) do if not d.header and not d.shared then out.dungeons = out.dungeons + 1 end end
  end
  out.chatWrong = heard("틀린게임이름") ~= nil
  out.chatDone = heard("같음") ~= nil

  -- 게임 이름 표(NPC_KR)의 번호는 전부 던전 탭 보스(묶음이면 첫 번호)이고, 화면 이름이 그 이름으로 나온다
  local firstIDs, shownKR = {}, {}
  for _, d in ipairs(list) do
    if not d.header then
      local c = proxy:GetContent(d.key)
      for i, b in ipairs(c.items) do
        if type(b) == "table" and b.npcID then
          local id = type(b.npcID) == "table" and b.npcID[1] or b.npcID
          firstIDs[id] = true
        end
      end
      for _, b in ipairs(proxy:BuildBossList(d.key)) do if b.kr then shownKR[b.kr] = true end end
    end
  end
  out.npcUnknown, out.npcNotShown, out.npcN = nil, nil, 0
  for id, name in pairs(ns.NPC_KR) do
    out.npcN = out.npcN + 1
    if not firstIDs[id] then out.npcUnknown = id end
    if not shownKR[name] then out.npcNotShown = name end
  end

  -- 보스 줄이 아니라 "기타" 안의 머리글인 NPC: 원본이 영어 이름을 주든 원본 한글 이름을 주든 게임 이름으로
  out.provisioner = {}
  for _, d in ipairs(list) do
    if not d.header then for _, b in ipairs(proxy:BuildBossList(d.key)) do
      if not b.header and b.en == "Misc" then
        for i, e in ipairs(proxy:BuildItemList(d.key, b.index, b.npcID) or {}) do
          if e.header and e.en == "Shen'dralar Provisioner" then out.provisioner[#out.provisioner + 1] = e.text end
        end
      end
    end end
  end
  out.provisionerKO = ns.T("셴드렐라 배급원") -- 원본 constants.kr.lua 의 이름

  -- 한국어가 아닌 클라이언트면 알려준다
  said = {}
  GetLocale = function() return "enUS" end
  SlashCmdList.MINIATLASLOOTCOMPACT("check")
  out.localeWarn = heard("enUS") ~= nil
  pump(200)
  out.secondDone = C.running == nil
  print = oldPrint
  C_TooltipInfo, GetLFGDungeonInfo, GetLocale = nil, nil, nil
  return out end''')(ns)

check(r['started'] and r['busy'], '/alk 검수 starts, and a second call while running says busy')
check(r['saved'] and r['running'] is None, 'result saved to MiniAtlasLootCompactDB.nameCheck and the run ends')
check(r['tabKept'] == 'crafting', 'the tab on screen is not changed (%s)' % r['tabKept'])
check(r['total'] and r['total'] > 250, 'collects all boss NPCs of the dungeon tab (%s)' % r['total'])
check(r['locale'] == 'koKR', 'records the client language')
check(r['wrongListed'] and r['chatWrong'], 'a different game name is listed (file and chat) with our name and the npc id')
check(r['lateName'] and r['lateAsked'] >= 2, 'a name the server sends late is asked again and found (%s, asked %s)' % (r['lateName'], r['lateAsked']))
check(r['silentListed'] and r['silentAsked'] == 6, 'a name that never comes is listed as no answer after 6 tries (asked %s)' % r['silentAsked'])
check(r['groupOk'] and r['groupDiffs'] == 1, 'grouped NPC boss: a part of our name counts as same (%s diff)' % r['groupDiffs'])
check(r['diffN'] == 1 + r['groupDiffs'] and r['noN'] == 1 and r['same'] == r['total'] - r['diffN'] - r['noN'] - r['partN'], 'counts add up (same %s, part %s, diff %s, none %s)' % (r['same'], r['partN'], r['diffN'], r['noN']))
check(r['lfgN'] == 2 and r['firstInLFG'] and r['notInLFG'] == r['dungeons'] - 1, 'dungeons whose name is not in the party finder list are listed (%s of %s)' % (r['notInLFG'], r['dungeons']))
check(r['chatDone'], 'chat shows the summary')
check(r['localeWarn'] and r['secondDone'], 'non-Korean client gets a warning')
check(r['npcN'] > 50 and r['npcUnknown'] is None and r['npcNotShown'] is None, 'every game-name NPC id is a boss and shows with that name (%s, bad %s / %s)' % (r['npcN'], r['npcUnknown'], r['npcNotShown']))
check(list(r['provisioner'].values()) == ['셴드랄라 배급원'] and r['provisionerKO'] == '셴드랄라 배급원',
      'Dire Maul Misc: the provisioner has its game name (%s, %s)' % (list(r['provisioner'].values()), r['provisionerKO']))
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
