# 창 모양 (스킨): 게임 창 템플릿을 흉내 내서 "native" 경로가 템플릿 부품을 쓰는지, flat 으로도 바꿀 수 있는지
# (실제 모양은 게임에서 확인해야 한다. 여기서는 템플릿을 고르고 부품을 연결하는 것까지)
import os, sys
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0]
TEMPLATES = r'''
-- 템플릿 이름 -> 그 템플릿이 만드는 부품 (게임의 ButtonFrameTemplate 등과 같은 이름)
__templ = {}
__tabCalls = {}
local function fs() local f = UIParent:CreateFontString() return f end
local inner = CreateFrame
CreateFrame = function(kind, name, parent, template, ...)
  local f = inner(kind, name, parent, template, ...)
  if template then
    __templ[template] = (__templ[template] or 0) + 1
    rawset(f, "__template", template)
  end
  if template == "ButtonFrameTemplate" then
    rawset(f, "CloseButton", inner("Button"))
    rawset(f, "Inset", inner("Frame"))
    rawset(f, "TitleContainer", { TitleText = fs() })
  elseif template == "InsetFrameTemplate" then
    rawset(f, "Bg", f:CreateTexture())
  elseif template == "UIPanelButtonTemplate" or template == "PanelTopTabButtonTemplate" then
    local t = fs()
    rawset(f, "GetFontString", function() return t end)
    rawset(f, "SetText", function(s, v) t.__text = v end)
    rawset(f, "LockHighlight", function(s) rawset(s, "__locked", true) end)
    rawset(f, "SetNormalFontObject", function(s, o) rawset(s, "__normalFont", o) end)
    rawset(f, "SetHighlightFontObject", function(s, o) rawset(s, "__highlightFont", o) end)
    rawset(f, "SetDisabledFontObject", function(s, o) rawset(s, "__disabledFont", o) end)
    rawset(f, "UnlockHighlight", function(s) rawset(s, "__locked", false) end)
  elseif template == "SearchBoxTemplate" then
    rawset(f, "Instructions", fs())
    rawset(f, "clearButton", inner("Button"))
  end
  return f
end
ButtonFrameTemplate_HidePortrait = function(f) rawset(f, "__noPortrait", true) end
-- 글꼴 객체: 색을 기록한다
CreateFont = function(name)
  local o = UIParent:CreateFontString()
  rawset(o, "SetTextColor", function(s, r, g, b) rawset(s, "__color", string.format("%.2f,%.2f,%.2f", r, g, b)) end)
  rawset(o, "__fontName", name)
  return o
end
PanelTemplates_SelectTab = function(b) __tabCalls[b] = "on" end
PanelTemplates_DeselectTab = function(b) __tabCalls[b] = "off" end
PanelTemplates_TabResize = function() end
'''
src = src.replace("ns=lua.table()", "lua.execute(%r)\nns=lua.table()" % TEMPLATES, 1)
exec(src)

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local D, L, UI, out = ns.Data, ns.L, ns.UI, {}
  local f = MiniAtlasLootCompactFrame
  out.skin = UI.skin
  out.dbSkin = MiniAtlasLootCompactDB.skin
  out.window = rawget(f, "__template")
  out.native = f.native
  out.noPortrait = rawget(f, "__noPortrait")
  out.insetHidden = rawget(f.Inset, "__hidden")
  out.title = f.TitleContainer.TitleText.__text
  out.insets = __templ.InsetFrameTemplate or 0
  out.tabs = __templ.PanelTopTabButtonTemplate or 0
  out.searchBoxes = __templ.SearchBoxTemplate or 0
  out.buttons = __templ.UIPanelButtonTemplate or 0

  -- 탭: 지금 탭만 선택 표시 (게임의 PanelTemplates_SelectTab)
  ns.SelectTab("factions")
  local on, off = 0, 0
  for _, v in pairs(__tabCalls) do if v == "on" then on = on + 1 else off = off + 1 end end
  out.tabOn, out.tabOff = on, off

  -- 검색창: 템플릿의 빈 칸 글자에 탭 안내가 들어가고, 쓰면 걸러지고 지우기 버튼이 보인다
  ns.SelectTab("dungeons")
  local sb = f.searchBox
  out.hint = sb.hint.__text
  out.hintIsTemplate = sb.hint == sb.Instructions
  sb.__text = "죽음" sb.__scripts.OnTextChanged(sb)
  out.clearShown = sb.clear.__shown
  local n = 0
  for _, fr in ipairs(__frames) do if fr.data and fr.data.key and fr.__shown and not fr.data.header and fr.data.kr and fr.data.kr:find("죽음", 1, true) then n = n + 1 end end
  out.filtered = n
  sb.clear.__scripts.OnClick(sb.clear)
  out.cleared = sb.__text

  -- 보기 전환 버튼: 고른 쪽이 눌린 모양 (LockHighlight)
  ns.SetItemView("list")
  local locked, fonts = {}, {}
  for _, fr in ipairs(__frames) do
    if fr.mode then
      locked[fr.mode] = rawget(fr, "__locked")
      local nf, hf = rawget(fr, "__normalFont"), rawget(fr, "__highlightFont")
      fonts[fr.mode] = (nf and nf.__color or "none").."|"..tostring(nf == hf)
    end
  end
  out.listLocked, out.iconLocked = locked.list, locked.icon
  out.listFont, out.iconFont = fonts.list, fonts.icon
  ns.SetItemView("icon")

  -- /alk 스킨: flat 으로 바꾸면 저장되고 /reload 안내
  local said = {}
  local oldPrint = print
  print = function(s) said[#said + 1] = tostring(s) end
  SlashCmdList.MINIATLASLOOTCOMPACT("스킨")
  out.afterToggle = MiniAtlasLootCompactDB.skin
  SlashCmdList.MINIATLASLOOTCOMPACT("skin")
  out.afterToggle2 = MiniAtlasLootCompactDB.skin
  print = oldPrint
  out.said = table.concat(said, " / ")

  -- flat 이면 템플릿을 쓰지 않는다 (새 창을 만들어 본다)
  UI.skin = "flat"
  local before = __templ.ButtonFrameTemplate or 0
  local w = UI.Window("TestFlatWindow", 100, 100, "x")
  local b = UI.Button(UIParent, 40, 18, "y")
  out.flatWindowTemplate = (__templ.ButtonFrameTemplate or 0) - before
  out.flatTop = w.top
  out.flatHasBg = b.bg ~= nil
  UI.skin = "native"
  return out end''')(ns)

check(r['skin'] == 'native' and r['dbSkin'] == 'native', 'WoW style is the default (%s / %s)' % (r['skin'], r['dbSkin']))
check(r['window'] == 'ButtonFrameTemplate' and r['native'] and r['noPortrait'] and r['insetHidden'], 'window is the game frame without portrait or its own inset')
check(r['title'] == 'Mini AtlasLoot Compact' or (r['title'] or '').find('AtlasLoot') >= 0, 'title goes in the frame title bar (%s)' % r['title'])
check(r['insets'] >= 3, 'the three columns are inset frames (%d)' % r['insets'])
check(r['tabs'] == 6, 'six game top tabs (%d)' % r['tabs'])
check(r['searchBoxes'] == 2, 'both search boxes use the game search box (%d)' % r['searchBoxes'])
check(r['buttons'] >= 11, 'original-window, view and faction buttons are game buttons (%d)' % r['buttons'])
check(r['tabOn'] == 1 and r['tabOff'] == 5, 'only the current tab is selected (%d on, %d off)' % (r['tabOn'], r['tabOff']))
check(r['hintIsTemplate'] and bool(r['hint']), "search hint is the template's Instructions text (%s)" % r['hint'])
check(r['clearShown'] and r['filtered'] >= 1 and r['cleared'] == '', 'typing filters, clear button shows and clears (%s, %d)' % (r['clearShown'], r['filtered']))
check(r['listLocked'] is True and r['iconLocked'] is False, 'chosen view button looks pressed')
check(r['listFont'] == '1.00,0.82,0.00|true' and r['iconFont'] == '0.93,0.93,0.93|true',
      'button colour is a font object, same on hover, so the template cannot reset it (%s / %s)' % (r['listFont'], r['iconFont']))
check(r['afterToggle'] == 'flat' and r['afterToggle2'] == 'native' and '/reload' in r['said'], '/alk 스킨 switches and says /reload (%s)' % r['said'])
check(r['flatWindowTemplate'] == 0 and r['flatTop'] == 0 and r['flatHasBg'], 'flat skin uses no templates')
r = lua.eval('''function(ns)
  local panel = MiniAtlasLootCompactFrame.favorites
  local out = {}
  MiniAtlasLootCompactCharDB.favorites[13258] = { tab = "dungeons", key = "x", place = "x" }
  local n = __templ.InsetFrameTemplate
  ns.SelectTab("favorites")
  local shown = false
  for _, f in ipairs(__frames) do if rawget(f, "fav") and f.__shown then shown = true end end
  out.cards = shown and __templ.InsetFrameTemplate == n
  out.back = panel.back ~= nil and rawget(panel.back, "__template") == "InsetFrameTemplate"
  out.drop = rawget(panel.charButton, "__template") == nil and panel.charButton.arrow ~= nil and not panel.charButton.open
  panel.charButton.__scripts.OnClick(panel.charButton)
  out.open = panel.charButton.open
  return out end''')(ns)
check(r['back'] and r['cards'], 'Favorites: one inset for the whole view, cards are not insets')
check(r['drop'] and r['open'], 'character menu: a field with an arrow, not a red button')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
