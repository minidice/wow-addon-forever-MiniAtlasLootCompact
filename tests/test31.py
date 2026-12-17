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
  -- 좁은 칸: 이름만 (목록 칸 레벨·신규, 보스 칸 번호·레벨 숨김)
  local function rowsShown()
    local d, b = {}, {}
    for _, fr in ipairs(__frames) do
      local x = rawget(fr, "data")
      if x and not x.header and not x.sub and rawget(fr, "badge") and fr.__shown then d[#d + 1] = tostring(fr.lvl.__shown) end
      if x and not x.header and rawget(fr, "skull") and fr.__shown then b[#b + 1] = tostring(fr.num.__shown)..tostring(fr.lvl.__shown) end
    end
    return (d[1] or "?")..","..(b[1] or "?")
  end
  ns.SelectDungeon(ns.Data:BuildContentList()[2].key)
  db.cols = nil ns.ApplyLayout()
  out.wide = rowsShown()
  db.cols = { 150, 150 } ns.ApplyLayout()
  out.narrow = rowsShown()
  db.cols = nil ns.ApplyLayout()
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
check(r['colsA'] == '350,240', 'drag the list|boss edge 100 right: list column 350 (%s)' % r['colsA'])
check(r['colsB'] == '430,240,330', 'loot column stays at least 330 (%s)' % r['colsB'])
check(r['colsC'] == '430,110,460', 'boss column stays at least 110 (%s)' % r['colsC'])
check(r['colsDbl'] == 'nil', 'double-click an edge: default widths')
check(r['colsHalf'] == '350,240', 'at scale 0.5 the cursor moves twice the column width (%s)' % r['colsHalf'])
check(r['colsNarrow'] == '280,110,330', 'saved widths that do not fit shrink boss column first (%s)' % r['colsNarrow'])
check(r['wide'] == 'true,truetrue' and r['narrow'] == 'false,falsefalse', 'narrow columns show names only (wide %s, narrow %s)' % (r['wide'], r['narrow']))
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
