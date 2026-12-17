# 창 크기 (배율과 따로): 설정 `모서리 끌기` = 창 크기면 모서리 끌기가 가로·세로 (db.size), 칸 사이 경계 끌기 = 칸 너비 (db.cols),
# 창 위 `원래 크기` 버튼 = 배율 1 + 크기·칸 너비 기본. 왼쪽 위 모서리는 제자리
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local out = {}
  ns.Toggle(true)
  local f = MiniAtlasLootCompactFrame
  local db = MiniAtlasLootCompactDB
  local g, s1, s2 = f.sizeGrip, f.split1, f.split2
  out.parts = (g and s1 and s2 and f.resetSizeButton) and true or false
  if not out.parts then return out end
  -- 게임처럼: 창 크기·배율·위치, 화면 1920x1080
  local st = { w = f:GetWidth() or 0, h = f:GetHeight() or 0, s = 1, left = 100, top = 900 }
  out.w0, out.h0 = st.w, st.h
  rawset(f, "SetSize", function(_, w, h) st.w, st.h = w, h end)
  rawset(f, "GetWidth", function() return st.w end)
  rawset(f, "GetHeight", function() return st.h end)
  rawset(f, "SetScale", function(_, s) st.s = s end)
  rawset(f, "GetScale", function() return st.s end)
  rawset(f, "GetLeft", function() return st.left end)
  rawset(f, "GetTop", function() return st.top end)
  rawset(f, "SetPoint", function(_, p, rel, rp, x, y) if p == "TOPLEFT" then st.left, st.top = x, y end end)
  rawset(UIParent, "GetEffectiveScale", function() return 1 end)
  rawset(UIParent, "GetWidth", function() return 1920 end)
  rawset(UIParent, "GetHeight", function() return 1080 end)
  ns.ApplyLayout() -- 기본 크기 (1040 x 높이)
  out.w0, out.h0 = st.w, st.h
  local cx, cy = 0, 0
  GetCursorPosition = function() return cx, cy end
  local function drag(b, x0, y0, x, y)
    cx, cy = x0, y0
    b.__scripts.OnMouseDown(b, "LeftButton")
    cx, cy = x, y
    if b.__scripts.OnUpdate then b.__scripts.OnUpdate(b, 0.01) end
    b.__scripts.OnMouseUp(b, "LeftButton")
  end
  local function size() return db.size and (db.size[1].."x"..db.size[2]) or "nil" end
  local function corner() return string.format("%.0f,%.0f", st.left * st.s, st.top * st.s) end
  local function cols() local a, b, c = ns.ColumnWidths(st.w) return a..","..b..","..c end
  out.cols0 = cols()

  -- 설정 기본: 창 크기
  out.modeDefault = tostring(ns.GripSizeMode())
  -- 창 크기 모드
  ns.SetGripMode("size")
  out.mode = db.gripMode
  drag(g, 0, 0, 100 + 800, 900 - 600)
  out.size1, out.scale1, out.corner1, out.fw1 = size(), st.s, corner(), st.w
  drag(g, 0, 0, 110, 890)
  out.sizeMin = size()
  drag(g, 0, 0, 5000, -5000)
  out.sizeMax = size()
  -- 툴팁
  local lines = {}
  rawset(GameTooltip, "AddLine", function(_, t) lines[#lines + 1] = t end)
  g.__scripts.OnEnter(g)
  out.tip = table.concat(lines, " | ")
  -- 더블클릭: 원래 크기
  g.__scripts.OnDoubleClick(g, "LeftButton")
  out.sizeDbl, out.fwDbl, out.cornerDbl = size(), st.w, corner()

  -- 칸 경계: 목록|보스를 오른쪽으로 100
  drag(s1, 500, 500, 600, 500)
  out.colsA = table.concat(db.cols, ",")
  -- 너무 많이: 전리품 칸이 330 아래로 안 간다
  drag(s1, 500, 500, 1500, 500)
  out.colsB = cols()
  -- 보스|전리품을 왼쪽으로 많이: 보스 칸 최소 140
  drag(s2, 500, 500, 0, 500)
  out.colsC = cols()
  -- 배율 0.5 에서는 커서 50 이 칸 100
  s1.__scripts.OnDoubleClick(s1, "LeftButton")
  out.colsDbl = tostring(db.cols)
  st.s = 0.5 db.scale = 0.5
  drag(s1, 500, 500, 550, 500)
  out.colsHalf = table.concat(db.cols, ",")
  -- 좁은 창: 저장한 너비가 안 맞으면 보스 칸부터 줄인다
  db.cols = { 430, 240 }
  out.colsNarrow = (function() local a, b, c = ns.ColumnWidths(760) return a..","..b..","..c end)()
  db.cols = nil
  out.colsDefault760 = (function() local o = {} for _, w in ipairs({ 1000, 960, 900, 760, 600 }) do
    local a, b, c = ns.ColumnWidths(w) o[#o + 1] = a..","..b..","..c end return table.concat(o, "|") end)()
  -- 가장 작은 창 너비: 못 재면 760, 재면 첫 줄 (탭 끝 + 12 + 오른쪽 버튼들)
  out.minFallback = ns.MinWidth()
  local last
  for _, fr in ipairs(__frames) do if rawget(fr, "tabKey") then last = fr end end
  rawset(f, "GetRight", function() return st.left + st.w end)
  rawset(last, "GetRight", function() return st.left + 480 end)
  rawset(f.resetSizeButton, "GetLeft", function() return st.left + st.w - 200 end)
  out.minMeasured = ns.MinWidth()
  rawset(last, "GetRight", function() return st.left + 300 end)
  out.minFloor = ns.MinWidth()
  rawset(f, "GetRight", nil) rawset(last, "GetRight", nil) rawset(f.resetSizeButton, "GetLeft", nil)
  db.cols = { 430, 240 }
  -- 좁은 칸: 이름만 (목록 칸 레벨·신규, 보스 칸 번호·레벨 숨김)
  local function rowsShown()
    local d, b = {}, {}
    for _, fr in ipairs(__frames) do
      local x = rawget(fr, "data")
      if x and not x.header and not x.sub and rawget(fr, "badge") and fr.__shown then d[#d + 1] = tostring(fr.badge.__shown).."/"..tostring(fr.lvl.__shown) end
      if x and not x.header and rawget(fr, "skull") and fr.__shown then b[#b + 1] = tostring(fr.num.__shown)..tostring(fr.lvl.__shown) end
    end
    return (d[1] or "?")..","..(b[1] or "?")
  end
  ns.SelectDungeon(ns.Data:BuildContentList()[2].key)
  db.cols = nil ns.ApplyLayout()
  out.wide = rowsShown()
  db.cols = { 200, 240 } ns.ApplyLayout()
  out.mid = rowsShown()
  db.cols = { 150, 150 } ns.ApplyLayout()
  out.narrow = rowsShown()
  db.cols = nil ns.ApplyLayout()
  -- 전리품 칸 너비: 아이콘 보기 한 줄 칸 수, 목록 보기는 이름만, 첫 줄 짧은 버튼
  local function gridN()
    for _, fr in ipairs(__frames) do if rawget(fr, "cells") and rawget(fr, "layoutN") and fr.__shown and fr.data then return fr.layoutN end end
  end
  local function cellsShown() -- 가장 많이 찬 줄의 칸 수
    local most = 0
    for _, fr in ipairs(__frames) do if rawget(fr, "cells") and fr.__shown and fr.data and not fr.data.header then
      local n = 0 for _, c in ipairs(fr.cells) do if c.__shown then n = n + 1 end end most = math.max(most, n) end end
    return most
  end
  local function subShown()
    for _, fr in ipairs(__frames) do local x = rawget(fr, "data")
      if x and x.itemID and rawget(fr, "sub") and not rawget(fr, "isCell") and fr.__shown then return tostring(fr.sub.__shown) end end
    return "?"
  end
  ns.SetItemView("icon")
  local gn = {}
  for _, w in ipairs({ 700, 1040, 1300, 1600, 2240 }) do db.size = { w, 600 } ns.ApplyLayout() gn[#gn + 1] = tostring(gridN())..":"..tostring(cellsShown()) end
  out.gridN = table.concat(gn, ",")
  ns.SetItemView("list")
  db.size = { 1040, 600 } ns.ApplyLayout() local wideSub = subShown()
  db.size = { 700, 600 } ns.ApplyLayout() out.subs = wideSub..","..subShown()
  local tabs
  for _, fr in ipairs(__frames) do if rawget(fr, "tabKey") then tabs = fr end end
  rawset(tabs, "GetRight", function() return st.left + 480 end)
  db.size = { 1040, 600 } ns.ApplyLayout() local o1, r1 = f.origButton.text.__text, f.resetSizeButton.text.__text
  db.size = { 700, 600 } ns.ApplyLayout() local o2, r2 = f.origButton.text.__text, f.resetSizeButton.text.__text
  rawset(tabs, "GetRight", nil)
  out.topRow = o1.."|"..r1.."|"..o2.."|"..r2
  db.size = nil ns.ApplyLayout() ns.SetItemView("icon")
  local D = ns.Data
  local function lay(g) -- H = 머리글, 줄은 칸마다 itemID (빈 칸 -, 끝의 빈 칸은 뺌)
    local t = {}
    for _, x in ipairs(g) do
      if x.header then t[#t + 1] = "H" else
        local cs, c = x.cells or { x.left, x.right }, {}
        for k = 1, x.cells and #x.cells or 2 do c[k] = cs[k] and tostring(cs[k].itemID) or "-" end
        t[#t + 1] = table.concat(c, "/")
      end
    end
    return table.concat(t, " ")
  end
  local sample = { {itemID=10,index=1}, {itemID=11,index=2}, {itemID=12,index=16}, {itemID=13,index=101}, {itemID=14,index=31} }
  out.grid1 = lay(D.BuildItemGrid(sample, nil, nil, 1))
  out.grid2 = lay(D.BuildItemGrid(sample, nil, nil, 2))
  out.grid3 = lay(D.BuildItemGrid(sample, nil, nil, 3))
  local nine = {} for i = 1, 9 do nine[i] = { itemID = i, index = i } end
  out.grid4 = lay(D.BuildItemGrid(nine, nil, nil, 4))
  -- 원래 크기 버튼
  db.size = { 900, 600 }
  ns.ApplyLayout()
  st.left, st.top = 200, 800 -- 배율 0.5 의 창 좌표 = 화면 100, 400
  f.resetSizeButton.__scripts.OnClick(f.resetSizeButton)
  out.reset = string.format("%s %s %s %s", tostring(db.scale), tostring(db.size), tostring(db.cols), tostring(st.w))
  out.resetCorner = corner()
  -- 배율 모드로 돌아가면 모서리 끌기 = 배율
  ns.SetGripMode("scale")
  drag(g, 0, 0, 100 + st.w * 0.8, 400 - st.h * 0.8)
  out.scaleAgain, out.sizeAgain = st.s, size()
  ns.SetGripMode("nonsense")
  out.modeBad = db.gripMode
  return out end''')(ns)

check(r['gridN'] == '1:1,2:2,3:3,4:4,7:7', 'icon view: as many icons a row as fit (cell >= 230), no upper limit (%s)' % r['gridN'])
check(r['subs'] == 'true,false', 'list view: a narrow loot column shows names only (%s)' % r['subs'])
check(r['topRow'] == 'AtlasLoot 원본|원래 크기|원본|초기화', 'narrow window: short buttons in the top row (%s)' % r['topRow'])
check(r['grid2'] == 'H 10/12 11/- 14/- H 13/-', 'two a row: original layout (%s)' % r['grid2'])
check(r['grid1'] == 'H 10 11 12 14 H 13', 'one a row: left column, then right, then the rest (%s)' % r['grid1'])
check(r['grid3'] == 'H 10/12/14 11 H 13', 'three a row: same order, down each column (%s)' % r['grid3'])
check(r['grid4'] == '1/4/6/8 2/5/7/9 3', 'nine items four a row: every column used, 3 2 2 2 (%s)' % r['grid4'])
for k in ('cols0', 'size1', 'sizeMin', 'sizeMax', 'tip', 'colsA', 'colsB', 'colsC', 'colsHalf', 'colsNarrow', 'reset', 'resetCorner'):
    print('%-10s = %s' % (k, r[k]))
check(r['parts'], 'grip, two column splitters and the reset button exist')
check(r['cols0'] == '250,240,510', 'default columns 250 / 240 / rest (%s)' % r['cols0'])
check(r['modeDefault'] == 'true', 'corner drag is window size by default (%s)' % r['modeDefault'])
check(r['mode'] == 'size' and r['size1'] == '800x600' and r['scale1'] == 1 and r['corner1'] == '100,900' and r['fw1'] == 800,
      'size mode: the corner sets width and height, scale and top-left stay (%s)' % r['size1'])
check(r['sizeMin'] == '760x480', 'not smaller than 760 x 480 (%s)' % r['sizeMin'])
check(r['sizeMax'] == '1920x1080', 'not bigger than the screen (%s)' % r['sizeMax'])
check('창 크기 1920 × 1080' in r['tip'] and '가로' in r['tip'] and '설정' in r['tip'], 'size tooltip shows the size and where to switch')
check(r['sizeDbl'] == 'nil' and r['fwDbl'] == r['w0'] and r['cornerDbl'] == '100,900', 'double-click: default size, top-left stays')
check(r['colsA'] == '350,240,410', 'drag the list|boss edge 100 right: list column 350 (%s)' % r['colsA'])
check(r['colsB'] == '510,240,250', 'loot column stays at least 250 (%s)' % r['colsB'])
check(r['colsC'] == '510,110,380', 'boss column stays at least 110 (%s)' % r['colsC'])
check(r['colsDbl'] == 'nil', 'double-click an edge: default widths')
check(r['colsHalf'] == '350,240,410', 'at scale 0.5 the cursor moves twice the column width (%s)' % r['colsHalf'])
check(r['colsNarrow'] == '170,170,380', 'saved widths that do not fit: list, then boss, then loot column (%s)' % r['colsNarrow'])
check(r['colsDefault760'] == '210,240,510|170,240,510|170,180,510|170,170,380|156,154,250',
      'smaller window: list column first (names only), then boss column, then loot, then both lists (%s)' % r['colsDefault760'])
check(r['wide'] == 'true/true,truetrue' and r['mid'] == 'false/true,truetrue' and r['narrow'] == 'false/false,falsefalse',
      'list column: new mark goes first (< 225), then the level (< 180); boss column: names only < 190 (%s | %s | %s)' % (r['wide'], r['mid'], r['narrow']))
check(r['minFallback'] == 760 and r['minMeasured'] == 704 and r['minFloor'] == 524, 'smallest window: tabs + short right buttons (%s, %s, %s)' % (r['minFallback'], r['minMeasured'], r['minFloor']))
check(r['reset'].startswith('1 nil nil') and r['reset'].endswith(str(r['w0'])), 'reset button: scale 1, default size and columns (%s)' % r['reset'])
check(r['resetCorner'] == '100,400', 'reset keeps the top-left corner (%s)' % r['resetCorner'])
check(r['scaleAgain'] < 1 and r['sizeAgain'] == 'nil', 'scale mode: the corner changes the scale again')
check(r['modeBad'] == 'size', 'unknown mode falls back to window size')

en = lua.eval('''function(path)
  local save = GetLocale
  GetLocale = function() return "enUS" end
  local t = {}
  assert(loadfile(path))("MiniAtlasLootCompact", t)
  GetLocale = save
  return t.L end''')(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'MiniAtlasLootCompact', 'Labels.lua').replace('\\', '/'))
check(en['RESET_SIZE'] == 'Reset size' and en['OPT_GRIP'] == 'Corner drag' and en['OPT_GRIP_SIZE'] == 'Size' and en['SPLIT'] == 'Column width',
      'English labels')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
