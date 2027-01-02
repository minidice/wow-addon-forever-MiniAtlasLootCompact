# 탭 확인: 전문기술 / 평판 / PvP / 수집품 모듈을 불러와서 목록, 난이도(진영), 제작 주문, 평판 줄, 세트 펼치기를 돌려본다
import os, sys
__file__ = __file__
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local D, out = ns.Data, {}
  local function shown(pred) local n = 0 for _, f in ipairs(__frames) do if f.__shown and pred(f) then n = n + 1 end end return n end
  -- 모든 탭: 목록이 있고, 모든 항목 x 모든 난이도가 오류 없이 만들어진다. 번역 안 된 이름도 모은다
  out.tabs, out.errors, out.untranslated = {}, {}, {}
  for _, t in ipairs(D.TABS) do
    ns.SelectTab(t.key)
    local list = D:BuildContentList()
    local n, nb, ni = 0, 0, 0
    for _, d in ipairs(list) do if not d.header then
      n = n + 1
      if d.kr == d.en then out.untranslated[#out.untranslated + 1] = t.key..":"..d.en end
      for _, b in ipairs(D:BuildBossList(d.key)) do if not b.header then
        nb = nb + 1
        if b.kr == b.en and t.key ~= "dungeons" then out.untranslated[#out.untranslated + 1] = t.key..":"..b.en end
        local diffs = D:GetDifficulties(d.key, b.index)
        if #diffs == 0 then diffs = { { id = nil } } end
        for _, df in ipairs(diffs) do
          local items, err = D:BuildItemList(d.key, b.index, b.npcID, df.id)
          if not items then out.errors[#out.errors + 1] = t.key..":"..d.key..":"..b.index..":"..tostring(err)
          else
            ni = ni + #items
            for _, it in ipairs(items) do
              if it.header and it.en and it.en == it.text then out.untranslated[#out.untranslated + 1] = t.key..":"..it.en end
            end
          end
        end
      end end
    end end
    out.tabs[t.key] = { contents = n, bosses = nb, items = ni, col1 = ns.__col1 }
  end
  -- 칸 이름이 탭마다 바뀐다 (가운데 칸 제목 FontString 을 찾아서 확인)
  ns.SelectTab("factions")
  local mf = _G.MiniAtlasLootCompactFrame
  out.col2Factions = mf.c2.title.__text == ns.L.COL_STANDING and mf.c1.title.__text == ns.L.COL_FACTION
  -- 평판: 원본 클래식 평판(은빛 여명회 등) + Forever 신규가 다 보이고, "f529rep8" 줄이 평판 단계 글자로
  local fl = D:BuildContentList()
  local keys = {} for _, d in ipairs(fl) do if d.key then keys[d.key] = true end end
  out.factionClassic, out.factionNew = keys.ArgentDawn or false, keys.BarkskinBurrow or false
  local rep
  for _, it in ipairs(D:BuildItemList("ArgentDawn", 1)) do if it.factionID then rep = it.text break end end
  out.repText = rep
  -- 전문기술: 아이템이 나오는 주문과 안 나오는 주문(마법부여류)
  ns.SelectTab("crafting")
  local withItem, noItem = 0, 0
  for _, it in ipairs(D:BuildItemList("AlchemyForever", 1)) do
    if it.spellID and it.itemID then withItem = withItem + 1 elseif it.spellID then noItem = noItem + 1 end
  end
  out.spellWithItem, out.spellNoItem = withItem, noItem
  -- 대장기술: 사슬/판금 난이도가 있는 항목은 버튼이 생긴다
  local bsBoss
  for _, b in ipairs(D:BuildBossList("BlacksmithingForever")) do
    if not b.header and #D:GetDifficulties("BlacksmithingForever", b.index) > 1 then bsBoss = b.index break end
  end
  out.bsBoss = bsBoss
  -- PvP: 진영 난이도, 기본은 내 진영(얼라이언스), 호드로 바꾸면 목록이 바뀐다
  ns.SelectTab("pvp")
  ns.SelectDungeon("AlteracValleyForever", 1)
  local function diffButtons()
    local t = {}
    for _, f in ipairs(__frames) do if f.__shown and f.diff and f.text then t[#t + 1] = f.text.__text end end
    return table.concat(t, ",")
  end
  out.pvpButtons = diffButtons()
  local diffs = D:GetDifficulties("AlteracValleyForever", 1)
  local horde
  for _, d in ipairs(diffs) do if d.uname == "horde" then horde = d.id end end
  local a = D:BuildItemList("AlteracValleyForever", 1, nil, D:DefaultDifficulty("AlteracValleyForever", 1))
  local h = D:BuildItemList("AlteracValleyForever", 1, nil, horde)
  out.pvpRepA, out.pvpRepH = a[1] and a[1].factionID, h[1] and h[1].factionID
  ns.SelectDifficulty(horde)
  out.pvpAfterHorde = MiniAtlasLootCompactDB and true
  -- 수집품: 클래식/Forever 쌍둥이 페이지는 Forever 쪽만, 세트는 눌러서 펼친다
  ns.SelectTab("collections")
  local cl = D:BuildContentList()
  local ck = {} for _, d in ipairs(cl) do if d.key then ck[d.key] = true end end
  out.twinHidden = (not ck.Darkmoon) and ck.DarkmoonForever and true or false
  out.classicOnlyKept = ck.TierSets and true or false
  ns.SelectDungeon("ZGSetsForever", 1)
  local items = D:BuildItemList("ZGSetsForever", 1)
  local set
  for _, it in ipairs(items) do if it.setID then set = it break end end
  out.setFound = set and set.setID
  local function listLen() local n = 0 for _ in ipairs(D.ExpandSets(items, {})) do n = n + 1 end return n end
  local before = #D.ExpandSets(items, {})
  local opened = D.ExpandSets(items, { [set.setID] = true })
  out.expandAdds = #opened - before
  out.pieceAfterSet = opened[2] and opened[2].piece and opened[2].ofSet == set.setID and not opened[2].setID or false
  local g0, g1 = D.BuildItemGrid(items), D.BuildItemGrid(items, { [set.setID] = true })
  out.gridAdds = #g1 - #g0
  -- 화면에서 누르기: ToggleSet 두 번이면 원래대로
  ns.ToggleSet(set.setID)
  local pieceRows = shown(function(f) return f.data and f.data.piece end)
  ns.ToggleSet(set.setID)
  local pieceRows2 = shown(function(f) return f.data and f.data.piece end)
  out.uiPieces, out.uiPieces2 = pieceRows, pieceRows2
  -- 던전 탭으로 돌아오면 마지막 던전 그대로
  ns.SelectTab("dungeons")
  ns.SelectDungeon("ShadowfangKeepForever")
  ns.SelectTab("collections")
  ns.SelectTab("dungeons")
  out.backToDungeon = MiniAtlasLootCompactDB.lastDungeon
  out.dbTab = MiniAtlasLootCompactDB.tab
  return out end''')(ns)

for k in ['dungeons', 'crafting', 'factions', 'pvp', 'collections']:
    t = r['tabs'][k]
    check(t['contents'] > 0 and t['items'] > 0, 'tab %s lists content: %d pages, %d entries, %d rows' % (k, t['contents'], t['bosses'], t['items']))
errs = list(r['errors'].values())
check(len(errs) == 0, 'every page x difficulty builds (%d errors) %s' % (len(errs), errs[:5]))
check(r['col2Factions'], 'column title changes per tab (factions: %s)' % ns.L.COL_STANDING)
check(r['factionClassic'] and r['factionNew'], 'factions tab shows classic and Forever factions')
check(r['repText'] and r['repText'].endswith('확고한 동맹'), 'reputation row shows standing in Korean: %s' % r['repText'])
check(r['spellWithItem'] > 0 and r['spellNoItem'] > 0, 'crafting: spells with/without crafted item (%d/%d)' % (r['spellWithItem'], r['spellNoItem']))
check(r['bsBoss'] is not None, 'blacksmithing has a page with mail/plate choices (%s)' % r['bsBoss'])
check(r['pvpButtons'] == '얼라이언스,호드', 'PvP shows faction buttons: %s' % r['pvpButtons'])
check(r['pvpRepA'] == 730 and r['pvpRepH'] == 729, 'PvP default is my faction, Horde switches rows (%s/%s)' % (r['pvpRepA'], r['pvpRepH']))
check(r['twinHidden'] and r['classicOnlyKept'], 'collections hides classic twin pages, keeps classic-only ones')
check(r['setFound'] is not None and r['expandAdds'] == 3 and r['pieceAfterSet'], 'set expands its pieces right below it (+%s)' % r['expandAdds'])
check(r['gridAdds'] >= 2, 'icon view inserts piece rows under the set (+%s rows)' % r['gridAdds'])
check(r['uiPieces'] > 0 and r['uiPieces2'] == 0, 'clicking a set opens and closes it on screen (%s -> %s)' % (r['uiPieces'], r['uiPieces2']))
check(r['backToDungeon'] == 'ShadowfangKeepForever' and r['dbTab'] == 'dungeons', 'switching tabs keeps the last dungeon and saves the tab')
# 검토에서 나온 것들
r2 = lua.eval('''function(ns)
  local D, out = ns.Data, {}
  local function shownWith(pred) for _, f in ipairs(__frames) do if f.__shown and f.data and pred(f.data) then return f end end end
  -- 세트/아이템 없는 주문 아이콘: 원본은 파일 ID(숫자)를 준다 → 물음표(134400)가 아니라 그 아이콘
  ns.SelectTab("collections")
  ns.SelectDungeon("ZGSetsForever", 1)
  local cell = shownWith(function(d) return d.setID end)
  out.setIcon = cell and cell.icon.__tex
  ns.SelectTab("crafting")
  local noItemBoss
  for _, b in ipairs(D:BuildBossList("AlchemyForever")) do if not b.header then noItemBoss = noItemBoss or b.index end end
  ns.SelectDungeon("AlchemyForever", noItemBoss)
  local sc = shownWith(function(d) return d.spellID and not d.itemID end)
  out.spellIcon = sc and sc.icon.__tex
  -- 난이도: PvP 한 칸에서 호드를 골라도 다른 칸으로 가면 그 칸 기본값(내 진영 = 얼라이언스)
  ns.SelectTab("pvp")
  ns.SelectDungeon("AlteracValleyForever", 1)
  local horde
  for _, d in ipairs(D:GetDifficulties("AlteracValleyForever", 1)) do if d.uname == "horde" then horde = d.id end end
  ns.SelectDifficulty(horde)
  ns.SelectDungeon("WarsongGulchForever", 1)
  local items = D:BuildItemList("WarsongGulchForever", 1)
  local first
  for _, f in ipairs(__frames) do if f.__shown and f.data and f.data.factionID then first = f.data.factionID break end end
  out.wsgFaction = first
  -- 호드 플레이어: 얼라이언스 전용 아이템 ID 로 바뀌면 안 된다 (원본 Button.lua 는 horde 값만 본다)
  local saved = UnitFactionGroup
  UnitFactionGroup = function() return "Horde" end
  local storage = AtlasLoot.ItemDB.Storage["AtlasLootContinued_PvP"]
  local c = storage.WarsongGulchForever
  local rows = c.items[1][horde]
  table.insert(rows, { 29, 20257, [ATLASLOOT_IT_ALLIANCE] = 20264 })
  local got
  for _, it in ipairs(D:BuildItemList("WarsongGulchForever", 1, nil, horde)) do if it.index == 29 then got = it.itemID end end
  table.remove(rows)
  UnitFactionGroup = saved
  out.hordeSwap = got
  -- 모듈을 못 불러오면(없는 모듈 = nil) "불러오는 중" 에 멈추지 않고 실패 문구
  local LM = AtlasLoot.Loader.LoadModule
  AtlasLoot.Loader.LoadModule = function() return nil end
  local savedStorage = AtlasLoot.ItemDB.Storage["AtlasLootContinued_Factions"]
  AtlasLoot.ItemDB.Storage["AtlasLootContinued_Factions"] = nil
  ns.__forgetTab = true
  local mf = _G.MiniAtlasLootCompactFrame
  -- 평판 탭은 이미 불러왔으므로, 아직 안 부른 척 한 번 더
  local ok = pcall(function()
    local key = "factions"
    D:SetTab(key)
    D:Load(function(okL, err) out.loadOk, out.loadErr = okL, err end)
  end)
  AtlasLoot.ItemDB.Storage["AtlasLootContinued_Factions"] = savedStorage
  AtlasLoot.Loader.LoadModule = LM
  out.loadCalled = ok
  return out end''')(ns)
check(r2['setIcon'] == 132631, 'set icon uses the file ID from the original (%s)' % r2['setIcon'])
check(r2['spellIcon'] == 136240, 'spell without item uses its file ID icon (%s)' % r2['spellIcon'])
check(r2['wsgFaction'] == 890, 'difficulty resets to my faction on another page (%s)' % r2['wsgFaction'])
check(r2['hordeSwap'] == 20257, 'Horde player keeps the item when only an Alliance swap exists (%s)' % r2['hordeSwap'])
check(r2['loadOk'] is False and r2['loadErr'], 'missing module reports failure instead of loading forever (%s)' % r2['loadErr'])

# 번역이 필요 없는 것: 숫자(레벨 구간 "40 - 49"), "PvP", 테스트 흉내 값(Area/Faction/Standing 번호)
import re
def needs_kr(x):
    name = x.split(':', 1)[1]
    if not re.search('[A-Za-z]', name) or name == 'PvP': return False
    if re.match(r'^(Area|Faction|Standing|Spell|Set)\d', name): return False
    return True
un = sorted(set(x for x in r['untranslated'].values() if needs_kr(x)))
check(len(un) == 0, 'all tab names are translated (%d left) %s' % (len(un), ', '.join(un[:10])))
# 원본이 이름 앞에 붙인 아이콘 표시: 아이콘은 그대로, 이름만 한글. 모르는 이름은 원문 그대로
T = lambda s: ns['T'](s)
got = [T('|A:QuestNormal:0:0|a Kolk'), T('|T133446:0|t Scorn'), T('|A:QuestNormal:0:0|a No Such Name'), T('|T133446:0|t Scarlet Monastery - Graveyard')]
check(got[:3] == ['|A:QuestNormal:0:0|a 콜크', '|T133446:0|t 냉소의 영혼', '|A:QuestNormal:0:0|a No Such Name'] and got[3] == '|T133446:0|t ' + T('Scarlet Monastery - Graveyard'),
      'an icon before a name stays, the name is translated (%s)' % ' / '.join(got))
# 한국어 클라이언트에서는 원본이 자기 한글 이름을 넘겨준다 (이 테스트 환경은 늘 영어 이름). 두 경우에 같은 이름이 나와야 한다
official = {}
for m in ('AtlasLootContinued', 'AtlasLootContinued_DungeonsAndRaids'):
    for k, v in re.findall(r'^AL\["(.+?)"\] = "(.*)"', open(os.path.join(U, m, 'Locales', 'constants.kr.lua'), encoding='utf-8-sig').read(), re.M): official[k] = v
want = { 'Darkstone Tablet': '다크스톤 서판', 'The Nameless Prophet': '이름 없는 예언자', 'Balzaphon': '발자폰', 'Scorn': '냉소의 영혼',
         'Kolk': '콜크', 'Gelk': '겔크', 'Magra': '마그라', 'Maraudos': '마라우도스', 'Veng': '벵' }
icon = '|A:QuestNormal:0:0|a '
bad = [k for k, v in want.items() if T(icon + k) != icon + v or T(icon + official.get(k, k)) != icon + v]
check(not bad, 'the nine quest and event names are right on an English and a Korean AtlasLoot %s' % bad)
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
