# 툴팁 출처 줄: 던전 공용 도안은 원본의 보스별 줄 / "Drops in:" 줄 대신 "보스 공용 - 던전, ..." 한 줄 (SourceTip.lua + Extra_Recipes.lua)
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local D, S, out = ns.Data, ns.SourceTip, {}
  ns.SelectTab("dungeons")
  -- 원본 Recipe 흉내 (harness 에 없음): 도안 -> { 전문기술, 숙련도, 제작 주문 }. 주문이 만드는 아이템은 harness Profession 이 주문*2
  AtlasLoot.Data.Recipe = { GetRecipeData = function(id) return { 2, 80, id * 3 + 1 } end }
  local LOOT = "|A:ParagonReputation_Bag:0:0|a "
  local RI = "|T134939:0|t "
  local PROF = "|T136241:0|t "
  local function line(icon, s) return icon.." |cFF00ccff"..s.."|r" end

  hooksecurefunc = function(t, name, f)
    local orig = t[name]
    t[name] = function(...) local a, b = orig(...) f(...) return a, b end
  end
  -- 진짜 툴팁처럼: AddLine 하면 TextLeftN 이 생기고, GetItem 은 지금 보고 있는 아이템
  local tip = { n = 0 }
  function tip:GetName() return "FakeTip2" end
  function tip:NumLines() return self.n end
  function tip:GetItem() return "x", self.item and ("|Hitem:"..self.item..":::|h[x]|h") end
  function tip:AddLine(text)
    self.n = self.n + 1
    _G["FakeTip2TextLeft"..self.n] = { __text = text,
      SetText = function(fs, v) fs.__text = v end, GetText = function(fs) return fs.__text end }
  end
  function tip:Clear(item) self.n = 0 self.item = item end
  local realGT = GameTooltip
  GameTooltip = tip
  S.Hook()
  GameTooltip = realGT
  local function text(i) return _G["FakeTip2TextLeft"..i].__text end

  -- 1) 원본 보스 표에서 옮긴 공용 묶음 도안 (Plans: Veteran's Gloves): 보스마다 한 줄 -> 첫 줄만 "보스 공용", 나머지 비움
  out.placesBand = ns.RecipeSharedPlaces(251360)
  tip:Clear(251360)
  tip:AddLine("Plans: Veteran's Gloves")
  tip:AddLine(line(LOOT, "The Deadmines - Sneed (0.02%)"))
  tip:AddLine(line(LOOT, "The Deadmines - Cookie"))
  tip:AddLine(line(LOOT, "Ragefire Chasm - Jergosh the Invoker"))
  out.band1, out.band2, out.band3, out.bandName = text(2), text(3), text(4), text(1)

  -- 2) 원본이 "Drops in: ..." 으로 쓰는 도안 (Plans: Veteran's Chain Shirt)
  out.placesZone = ns.RecipeSharedPlaces(251340)
  tip:Clear(251340)
  tip:AddLine(line(LOOT, "Drops in: Ragefire Chasm, The Deadmines, Wailing Caverns, Shadowfang Keep, Somewhere"))
  out.zone1 = text(1)

  -- 3) 만들어지는 아이템 (도안 툴팁 안에 들어간 아이템도): 원본 전문기술 줄 아래에 붙인다, 뒤이은 도안 줄은 비움
  local made = D.RecipeMade(251340)
  out.made = made
  out.byMade = made and ns.RecipeSharedByMade(made)
  tip:Clear(made)
  tip:AddLine(line(PROF, "대장기술 (80)"))
  tip.item = 251340
  tip:AddLine(line(LOOT, "Drops in: Ragefire Chasm, The Deadmines"))
  out.made1, out.made2 = text(1), text(2)

  -- 4) 원본이 도안 출처 줄을 같이 쓴 전문기술 줄 (공용 묶음 도안이 만드는 아이템): 그 줄들을 한 줄로
  local made2 = D.RecipeMade(251360)
  tip:Clear(made2)
  tip:AddLine(PROF.." |cFF00ccff대장기술 (80)\\n"..line(RI, "The Deadmines - Sneed").."\\n"..line(RI, "The Deadmines - Cookie").."|r")
  out.collapse = text(1)

  -- 4b) 원본이 만들어지는 아이템을 보스 표에 올린 것 (가죽 투구): 아이템의 보스별 전리품 줄 -> "보스 공용" 한 줄, 전문기술 줄은 도안 출처만 뺀다
  local helm = D.RecipeMade(252814)
  out.helmPlaces = ns.RecipeSharedPlaces(252814)
  tip:Clear(helm)
  tip:AddLine("Brawler's Leather Helm")
  tip:AddLine(line(LOOT, "Blackfathom Deeps - Gelihast"))
  tip:AddLine(line(LOOT, "Blackfathom Deeps - Lorgus Jett"))
  tip:AddLine(PROF.." |cFF00ccff가죽세공 (125)\\n"..line(RI, "Drops in: Blackfathom Deeps").."|r")
  out.helm1, out.helm2, out.helm3 = text(2), text(3), text(4)

  -- 5) 특정 몹만 떨구는 도안은 공용이 아니다 (원본 줄 그대로, 이름만 한글)
  local mobOnly
  local plain = {}
  for _, rows in pairs(ns.RECIPE_ZONES) do for _, rr in ipairs(rows) do if not rr[4] then plain[rr[1]] = true end end end
  for _, rows in pairs(ns.RECIPE_ZONES) do for _, rr in ipairs(rows) do if rr[4] and not plain[rr[1]] then mobOnly = rr[1] end end end
  out.mobOnly = mobOnly
  out.mobPlaces = mobOnly and ns.RecipeSharedPlaces(mobOnly)
  tip:Clear(mobOnly)
  tip:AddLine(line(LOOT, "Scarlet Monastery - Scarlet Trainee"))
  out.mob = text(1)

  -- 6) 끄면 원본 그대로
  MiniAtlasLootCompactDB.sourceTip = false
  tip:Clear(251360)
  tip:AddLine(line(LOOT, "The Deadmines - Sneed"))
  out.off = text(1)
  MiniAtlasLootCompactDB.sourceTip = nil
  -- 7) 한국어가 아니면 이름 한글 바꾸기는 안 하고, 공용 도안 한 줄은 한다 (영어 문구는 test8)
  ns.KO = false
  tip:Clear(mobOnly)
  tip:AddLine(line(LOOT, "The Deadmines - Sneed"))
  out.english = text(1)
  tip:Clear(251360)
  tip:AddLine(line(LOOT, "The Deadmines - Sneed"))
  out.englishShared = text(1)
  ns.KO = true
  -- 8) /alk 툴팁 기본 / compact
  local said, oldPrint = {}, print
  print = function(s) said[#said + 1] = tostring(s) end
  SlashCmdList.MINIATLASLOOTCOMPACT("툴팁 기본")
  out.slashDefault = MiniAtlasLootCompactDB.sourceTip
  SlashCmdList.MINIATLASLOOTCOMPACT("tooltip compact")
  out.slashCompact = MiniAtlasLootCompactDB.sourceTip
  print = oldPrint
  out.slashSaid = table.concat(said, " / ")
  return out end''')(ns)

band_want = '|A:ParagonReputation_Bag:0:0|a  |cFF00ccff보스 공용 - %s|r' % r['placesBand']
check(r['placesBand'] is not None and '죽음의 폐광' in r['placesBand'] and '성난불길 협곡' in r['placesBand'],
      'band recipe lists its dungeons (%s)' % r['placesBand'])
check(r['band1'] == band_want, 'band recipe: first source line becomes the shared line (%s)' % r['band1'])
check(r['band2'] == '' and r['band3'] == '', 'band recipe: the other boss lines are emptied (%r, %r)' % (r['band2'], r['band3']))
check(r['bandName'] == "Plans: Veteran's Gloves", 'non-source lines untouched')
check(r['placesZone'] == '성난불길 협곡, 통곡의 동굴, 죽음의 폐광, 그림자송곳니 성채',
      'zone recipe: dungeons in dungeon list (level) order, other zones left out (%s)' % r['placesZone'])
check(r['zone1'] == '|A:ParagonReputation_Bag:0:0|a  |cFF00ccff보스 공용 - %s|r' % r['placesZone'], '"Drops in:" line becomes the shared line (%s)' % r['zone1'])
check(r['made'] is not None and r['byMade'] == 251340, 'crafted item maps back to its recipe (%s -> %s)' % (r['made'], r['byMade']))
check(r['made1'] == '|T136241:0|t  |cFF00ccff대장기술 (80)\n|T134939:0|t  |cFF00ccff보스 공용 - %s|r|r' % r['placesZone'],
      'crafted item: shared line under the profession line (%r)' % r['made1'])
check(r['made2'] == '', 'recipe line after it on the same tooltip is emptied (%r)' % r['made2'])
check(r['collapse'] == '|T136241:0|t  |cFF00ccff대장기술 (80)\n|T134939:0|t  |cFF00ccff보스 공용 - %s|r|r' % r['placesBand'],
      'crafted item: the per-boss recipe lines become one (%r)' % r['collapse'])
check(r['helm1'] == '|A:ParagonReputation_Bag:0:0|a  |cFF00ccff보스 공용 - %s|r' % r['helmPlaces'] and r['helm2'] == '',
      'boss-listed crafted item: its boss lines become one shared line (%r, %r)' % (r['helm1'], r['helm2']))
check(r['helm3'] == '|T136241:0|t  |cFF00ccff가죽세공 (125)|r', 'boss-listed crafted item: profession line keeps only the profession (%r)' % r['helm3'])
check(r['mobOnly'] is not None and r['mobPlaces'] is None and '보스 공용' not in r['mob'],
      'mob-only recipe keeps its own line (%s: %s)' % (r['mobOnly'], r['mob']))
check(r['off'].endswith('The Deadmines - Sneed|r'), 'turned off: original line (%s)' % r['off'])
check(r['english'].endswith('The Deadmines - Sneed|r'), 'non-Korean: names are not translated (%s)' % r['english'])
check(r['englishShared'] == band_want, 'non-Korean: the shared line still applies (%s)' % r['englishShared'])
check(r['slashDefault'] is False and r['slashCompact'] is True and '기본' in r['slashSaid'] and 'Compact' in r['slashSaid'],
      '/alk 툴팁 기본 and /alk tooltip compact (%s)' % r['slashSaid'])
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
