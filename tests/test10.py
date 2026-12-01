# 아이템 툴팁의 AtlasLoot 출처 줄("|cFF00ccff던전 - 보스 (드롭률%)|r")을 한글로 바꾸는지 (SourceTip.lua)
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local D, S, out = ns.Data, ns.SourceTip, {}
  -- 원본 던전 모듈을 불러 둔다 (게임에서는 원본 Sources 가 드롭률 표시를 위해 불러 둔다)
  ns.SelectTab("dungeons")

  -- 원본이 출처 줄에 쓰는 이름 그대로 (ItemDB:GetNameData_UNSAFE)
  local c = D:GetContent("TheDrownedCity")
  local iniEn = c:GetName(true)
  local bossEn = c:GetNameForItemTable(1, true)
  local bossKr
  for _, b in ipairs(D:BuildBossList("TheDrownedCity")) do if b.index == 1 then bossKr = b.kr end end
  out.iniEn, out.bossEn, out.bossKr = iniEn, bossEn, bossKr
  local ICON = "|A:ParagonReputation_Bag:0:0|a "
  local function line(s) return ICON.." |cFF00ccff"..s.."|r" end

  -- 진짜 툴팁처럼: AddLine 하면 TextLeftN 글자가 생긴다. hooksecurefunc 는 원래 함수 뒤에 부른다
  hooksecurefunc = function(t, name, f)
    local orig = t[name]
    t[name] = function(...) local a, b = orig(...) f(...) return a, b end
  end
  local tip = { n = 0 }
  function tip:GetName() return "FakeTip" end
  function tip:NumLines() return self.n end
  function tip:AddLine(text)
    self.n = self.n + 1
    _G["FakeTipTextLeft"..self.n] = { __text = text,
      SetText = function(fs, v) fs.__text = v end, GetText = function(fs) return fs.__text end }
  end
  local realGT = GameTooltip
  GameTooltip = tip
  S.Hook()
  GameTooltip = realGT
  local function shown(text)
    tip:AddLine(text)
    return _G["FakeTipTextLeft"..tip.n].__text
  end

  out.boss = shown(line(iniEn.." - "..bossEn.." (12.5%)"))
  out.bossWant = line("가라앉은 도시 - "..bossKr.." (12.5%)")
  out.ini = shown(line(iniEn.." (5%)"))
  out.diff = shown(line(iniEn.." - "..bossEn.." <Heroic>"))
  out.two = shown(line("Blacksmithing\\n"..ICON.."|cFF00ccff"..iniEn.." - "..bossEn))
  out.near = shown(line(iniEn.."x - "..bossEn))
  out.plain = shown("Durability 40 / 40")
  out.korean = shown(line("검은바위 나락 - 사령관 앵거포지"))
  out.n = tip.n

  -- 색 코드가 든 보스 이름(검은바위 나락 법의 심판장)도 줄 전체가 한글로 (원본은 색 코드째 찍는다)
  local brd = D:GetContent("BlackrockDepthsForever")
  for i = 1, #brd.items do
    local raw = brd:GetNameForItemTable(i, true)
    if type(raw) == "string" and raw:find("|c", 1, true) then
      local kr
      for _, b in ipairs(D:BuildBossList("BlackrockDepthsForever")) do if b.index == i then kr = b.kr end end
      out.colorEn = brd:GetName(true).." - "..raw
      out.color = shown(line(out.colorEn.." (3%)"))
      local dkr
      for _, d in ipairs(D:BuildContentList()) do if d.key == "BlackrockDepthsForever" then dkr = d.kr end end
      out.colorWant = line(dkr.." - "..kr.." (3%)")
      break
    end
  end

  -- 던전 이름으로 시작하지만 보스가 아닌 다른 이름이 이어지면 (필드 희귀몹 줄 등) 손대지 않는다
  out.npc = shown(line(iniEn.." Lurker"))

  -- 끄면 원본 그대로, 다시 켜면 한글
  local said = {}
  local oldPrint = print
  print = function(s) said[#said + 1] = tostring(s) end
  SlashCmdList.MINIATLASLOOTCOMPACT("툴팁")
  out.offText = shown(line(iniEn.." - "..bossEn))
  out.offSaved = MiniAtlasLootCompactDB.sourceTip
  SlashCmdList.MINIATLASLOOTCOMPACT("tooltip")
  out.onText = shown(line(iniEn.." - "..bossEn))
  print = oldPrint
  out.said = table.concat(said, " / ")

  -- 영어 클라이언트에서는 손대지 않는다
  ns.KO = false
  out.english = shown(line(iniEn.." - "..bossEn))
  ns.KO = true

  -- 새 Forever 던전·보스 이름은 모두 번역 표에 있다
  local names = S.Build()
  local have = {}
  for _, n in ipairs(names) do have[n[1]] = n[2] end
  out.missing = nil
  for _, d in ipairs(D:BuildContentList()) do
    if not d.header and d.isNew then
      local cc = D:GetContent(d.key)
      local en = cc:GetName(true)
      if en ~= d.kr and not have[en] then out.missing = en end
    end
  end
  out.count = #names
  return out end''')(ns)

check(r['bossKr'] and r['bossKr'] != r['bossEn'], 'test boss has a Korean name (%s / %s)' % (r['bossEn'], r['bossKr']))
check(r['boss'] == r['bossWant'], 'dungeon - boss (rate) line becomes Korean, rate kept (%s)' % r['boss'])
check(r['ini'].endswith('|cFF00ccff가라앉은 도시 (5%)|r'), 'dungeon-only line becomes Korean (%s)' % r['ini'])
check('가라앉은 도시 - ' in r['diff'] and r['diff'].endswith(' <Heroic>|r'), 'difficulty suffix kept (%s)' % r['diff'])
check(r['two'].count('가라앉은 도시') == 1 and r['two'].find('Blacksmithing') >= 0, 'recipe line with a nested source line: the source part is translated (%s)' % r['two'])
check(r['near'].find(r['iniEn'] + 'x') >= 0, 'a longer English name that only starts the same is left alone (%s)' % r['near'])
check(r['plain'] == 'Durability 40 / 40', 'other tooltip lines are untouched')
check(r['colorEn'] is not None and r['color'] == r['colorWant'], 'boss name with a colour code: whole line in Korean (%s -> %s)' % (r['colorEn'], r['color']))
check(r['npc'].find(r['iniEn'] + ' Lurker') >= 0, 'dungeon name followed by another word is left alone (%s)' % r['npc'])
check(r['korean'].find('검은바위 나락 - 사령관 앵거포지') >= 0, 'already Korean classic line is untouched')
check(r['offSaved'] is False and r['iniEn'] in r['offText'], '/alk 툴팁 turns it off: original English line (%s)' % r['offText'])
check('가라앉은 도시' in r['onText'], '/alk tooltip turns it back on')
check('원본 그대로' in r['said'] and '한글로' in r['said'], 'toggle says what it did (%s)' % r['said'])
check(r['iniEn'] in r['english'] and '가라앉은' not in r['english'], 'English client: line left in English')
check(r['missing'] is None and r['count'] > 50, 'every new Forever dungeon is in the name table (%d names, missing %s)' % (r['count'], r['missing']))
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
