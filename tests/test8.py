# 영어(한국어가 아닌) 클라이언트: 화면 문구는 영어, 이름은 AtlasLoot 원문 그대로, 한글이 하나도 안 보인다
import os, sys
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0]
# 애드온을 불러오기 전에 게임 언어를 영어로
src = src.replace("ns=lua.table()", "lua.execute('GetLocale=function() return \"enUS\" end')\nns=lua.table()", 1)
exec(src)

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

# 한국어 문구 표 (비교용): 같은 Labels.lua 를 한국어 환경에서 따로 읽는다
ko = lua.table()
lua.execute('__saveLocale = GetLocale; GetLocale = nil')
run(os.path.join(ADDON, 'Labels.lua'), 'MiniAtlasLootCompact', ko)
lua.execute('GetLocale = __saveLocale')

r = lua.eval('''function(ns, ko)
  local D, L, out = ns.Data, ns.L, {}
  local function hangul(s) return type(s) == "string" and s:find("[\\234-\\237][\\128-\\191][\\128-\\191]") ~= nil end
  out.ko = ns.KO
  out.missing = {}
  for k in pairs(ko.L) do if L[k] == nil then out.missing[#out.missing + 1] = k end end
  out.missing = table.concat(out.missing, ",")
  out.koreanLabel = nil
  for k, v in pairs(L) do
    if hangul(v) then out.koreanLabel = k end
    if type(v) == "table" then for _, s in pairs(v) do if hangul(s) then out.koreanLabel = k end end end
  end
  out.font = ns.UI.FontPath() == STANDARD_TEXT_FONT

  -- 던전·보스 이름은 원문 그대로
  out.dNames, out.dKorean, out.bKorean, out.bossNotEn = 0, nil, nil, nil
  for _, d in ipairs(D:BuildContentList()) do
    if not d.header then
      out.dNames = out.dNames + 1
      if hangul(d.kr) or d.kr ~= d.en then out.dKorean = d.kr end
      for _, b in ipairs(D:BuildBossList(d.key)) do
        if hangul(b.kr) then out.bKorean = b.kr end
        if not b.header and b.kr ~= b.en:gsub("^%s+", ""):gsub("%s+$", "") then out.bossNotEn = b.kr.." / "..b.en end
      end
    elseif hangul(d.text) then out.dKorean = d.text end
  end

  -- 창을 열고 여러 탭·검색을 돌려 본 뒤, 화면 글자에 한글이 있는지
  SlashCmdList.MINIATLASLOOTCOMPACT("")
  for _, t in ipairs({ "dungeons", "crafting", "factions", "pvp", "collections" }) do
    ns.SelectTab(t)
    for _, d in ipairs(D:BuildContentList()) do if not d.header then ns.SelectDungeon(d.key, 1) break end end
  end
  ns.SelectTab("dungeons")
  local first
  for _, d in ipairs(D:BuildContentList()) do if not d.header then first = d break end end
  ns.SelectDungeon(first.key, 1)
  ns.ItemSearch("item")
  ns.CancelItemSearch()
  local seen, bad = {}, nil
  local function scan(o, depth)
    if type(o) ~= "table" or seen[o] or depth > 3 then return end
    seen[o] = true
    local t = rawget(o, "__text")
    if hangul(t) then bad = t end
    for k, v in pairs(o) do if type(v) == "table" and k ~= "__parent" and k ~= "data" then scan(v, depth + 1) end end
  end
  for _, f in ipairs(__frames) do scan(f, 0) end
  out.shownKorean = bad

  -- 원본에 없는 평판 페이지(Extra_Commerce.lua, 있으면): 영어 이름과 "6000 Favor"
  out.page = "none"
  if D.PAGES and D.PAGES.AtlasLootContinued_Factions then
    D:SetTab("factions")
    local bad
    for _, b in ipairs(D:BuildBossList("__page:Commerce")) do if hangul(b.kr) then bad = b.kr end end
    local rew = D:BuildItemList("__page:Commerce", 1) or {}
    for _, e in ipairs(rew) do if hangul(e.note) then bad = e.note end end
    out.page = bad or (rew[1] and rew[1].note) or "empty"
    D:SetTab("dungeons")
  end

  -- 슬래시 도움말, 검수 경고도 영어
  local said = {}
  local oldPrint = print
  print = function(s) said[#said + 1] = tostring(s) end
  SlashCmdList.MINIATLASLOOTCOMPACT("help")
  SlashCmdList.MINIATLASLOOTCOMPACT("check")
  print = oldPrint
  out.chatKorean = nil
  for _, s in ipairs(said) do if hangul(s) then out.chatKorean = s end end
  out.chatN = #said

  -- 툴팁 Compact 는 영어 클라이언트에서도: 던전 공용 도안 줄이 영어 ("Shared boss drop - <게임이 주는 지역 이름>")
  ns.SelectTab("dungeons")
  out.tipOn = ns.SourceTip.Enabled()
  local places = ns.RecipeSharedPlaces and ns.RecipeSharedPlaces(251340)
  out.tipPlaces = places
  hooksecurefunc = function(t, name, f)
    local orig = t[name]
    t[name] = function(...) local a, b = orig(...) f(...) return a, b end
  end
  local tip = { n = 0, item = 251340 }
  function tip:GetName() return "EnTip" end
  function tip:NumLines() return self.n end
  function tip:GetItem() return "x", "|Hitem:"..self.item..":::|h[x]|h" end
  function tip:AddLine(text)
    self.n = self.n + 1
    _G["EnTipTextLeft"..self.n] = { __text = text,
      SetText = function(fs, v) fs.__text = v end, GetText = function(fs) return fs.__text end }
  end
  local realGT = GameTooltip
  GameTooltip = tip
  ns.SourceTip.Hook()
  GameTooltip = realGT
  tip:AddLine("|A:ParagonReputation_Bag:0:0|a  |cFF00ccffDrops in: Ragefire Chasm, The Deadmines|r")
  out.tipLine = EnTipTextLeft1.__text
  return out end''')(ns, ko)

check(r['ko'] is False, 'non-Korean client is detected')
check(r['missing'] == '', 'every Korean UI string has an English one (missing: %s)' % r['missing'])
check(r['koreanLabel'] is None, 'English UI strings contain no Korean (%s)' % r['koreanLabel'])
check(r['font'], 'English UI uses the game default font')
check(r['dNames'] > 30 and r['dKorean'] is None, 'dungeon names stay as AtlasLoot gives them (%s)' % r['dKorean'])
check(r['bKorean'] is None and r['bossNotEn'] is None, 'boss names stay as AtlasLoot gives them (%s / %s)' % (r['bKorean'], r['bossNotEn']))
check(r['shownKorean'] is None, 'no Korean text anywhere on screen after using all tabs and search (%s)' % r['shownKorean'])
check(r['page'] in ('none', '6000 Favor'), 'added Commerce page is English too (%s)' % r['page'])
check(r['tipOn'] and r['tipPlaces'] and not any('가' <= ch <= '힣' for ch in r['tipPlaces']) and r['tipLine'] == '|A:ParagonReputation_Bag:0:0|a  |cFF00ccffShared boss drop - %s|r' % r['tipPlaces'],
      'tooltip Compact on an English client: one English shared line (%s)' % r['tipLine'])
check(r['chatN'] >= 2 and r['chatKorean'] is None, 'help and check messages are English (%s)' % r['chatKorean'])
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
