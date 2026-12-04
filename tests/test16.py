# 아이콘 보기의 도안·제작 주문: 원본 AtlasLoot 처럼 누르면 만드는 아이템 · 재료 창 (Core.lua ToggleRecipePopup)
# 목록 보기는 예전처럼 도안 아래 만드는 아이템 줄. 원본 창 함수는 여기서 흉내 낸다 (harness 에는 없다 → test6 이 예전 동작을 본다)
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
  local function shown(pred) local t = {} for _, f in ipairs(__frames) do if f.data and pred(f.data) and vis(f) then t[#t + 1] = f end end return t end
  -- 원본 창 흉내: 연 칸과 목록, 닫은 횟수
  local calls = { opened = {}, cleared = 0 }
  AtlasLoot.Button.ExtraItemFrame_GetFrame = function(self, button, list) calls.opened[#calls.opened + 1] = { button = button, list = list } end
  AtlasLoot.Button.ExtraItemFrame_ClearFrame = function() calls.cleared = calls.cleared + 1 end
  AtlasLoot.Data.Profession.GetDataForExtraFrame = function(spellID) return { spellID * 2, 0, "prof"..spellID, { 2589, 3 } } end
  local shift = false
  IsShiftKeyDown = function() return shift end
  IsControlKeyDown = function() return false end

  ns.SelectTab("crafting")
  ns.SetItemView("icon")
  local items = D:BuildItemList("AlchemyForever", 1)
  local spell
  for _, it in ipairs(items) do if it.spellID and it.made then spell = it break end end
  ns.SelectDungeon("AlchemyForever", 1)

  -- 1) 아이콘 보기: 만드는 아이템 줄이 없다
  out.iconChild = #shown(function(d) return d.madeBy ~= nil end)
  -- 2) 주문 칸을 누르면 그 칸 아래에 원본 창 (만드는 아이템, 재료)
  local cell = shown(function(d) return d.spellID == spell.spellID end)[1]
  out.cellFound = cell ~= nil
  cell.__scripts.OnClick(cell, "LeftButton")
  local o = calls.opened[1]
  out.opened = #calls.opened
  out.openedOnCell = o and o.button == cell
  out.firstIsMade = o and o.list[1] == spell.spellID * 2
  -- 3) 다시 누르면 닫힌다
  local c0 = calls.cleared
  cell.__scripts.OnClick(cell, "LeftButton")
  out.closed = calls.cleared > c0 and #calls.opened == 1
  -- 4) Shift+클릭은 창 대신 링크 (창을 열지 않는다)
  shift = true
  cell.__scripts.OnClick(cell, "LeftButton")
  shift = false
  out.shiftNoPopup = #calls.opened == 1
  -- 5) 열어 둔 채 목록 보기로 바꾸면 닫히고, 목록 보기는 만드는 아이템 줄 그대로
  cell.__scripts.OnClick(cell, "LeftButton")
  local c1 = calls.cleared
  ns.SetItemView("list")
  out.clearedOnView = calls.cleared > c1
  out.listChild = #shown(function(d) return d.madeBy == spell.spellID end)
  -- 6) 목록 보기 줄을 눌러도 창은 안 열린다 (목록 보기는 아래 줄로 본다)
  local n0 = #calls.opened
  local row = shown(function(d) return d.spellID == spell.spellID end)[1]
  if row then row.__scripts.OnClick(row, "LeftButton") end
  out.listNoPopup = row ~= nil and #calls.opened == n0
  ns.SetItemView("icon")
  -- 7) 원본 창 데이터가 없는 주문은 예전처럼 아래 줄 (그 주문만)
  AtlasLoot.Data.Profession.GetDataForExtraFrame = function(spellID) if spellID == spell.spellID then return nil end return { 1 } end
  ns.SelectDungeon("AlchemyForever", 1)
  out.fallbackChild = #shown(function(d) return d.madeBy == spell.spellID end)
  out.otherChild = #shown(function(d) return d.madeBy ~= nil and d.madeBy ~= spell.spellID end)
  -- 8) 툴팁 안내 문구
  out.help = L.HELP_RECIPE
  return out end''')(ns)

check(r['iconChild'] == 0, 'icon view: no crafted-item rows (%s)' % r['iconChild'])
check(r['cellFound'] and r['opened'] == 1 and r['openedOnCell'] and r['firstIsMade'], 'click opens the AtlasLoot popup on that cell with the crafted item')
check(r['closed'], 'clicking again closes it')
check(r['shiftNoPopup'], 'Shift+click does not open it')
check(r['clearedOnView'] and r['listChild'] >= 1, 'switching to list closes it; list view keeps the crafted-item row (%s)' % r['listChild'])
check(r['listNoPopup'], 'list rows do not open the popup')
check(r['fallbackChild'] >= 1 and r['otherChild'] == 0, 'a recipe without popup data keeps its row, only that one (%s, %s)' % (r['fallbackChild'], r['otherChild']))
check(r['help'] == '|cff888888클릭: 만드는 아이템 · 재료 보기|r', 'tooltip hint text')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
