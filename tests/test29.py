# 창 오른쪽 아래 모서리 손잡이: 끌면 창 배율 (ns.SetScale), 왼쪽 위는 제자리, 더블클릭 = 1, 화면보다 커지지 않음, 설정 창 숫자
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
  local g = f and f.sizeGrip
  out.grip = g ~= nil
  if not g then return out end
  -- 게임처럼: 창 크기·배율·위치, 화면 1920x1080, UIParent 배율 1
  local W, H = 1040, 800
  local st = { s = 1, left = 100, top = 900 } -- left/top = 창 좌표 (화면 좌표 / 배율)
  rawset(f, "GetWidth", function() return W end)
  rawset(f, "GetHeight", function() return H end)
  rawset(f, "SetScale", function(_, s) st.s = s end)
  rawset(f, "GetScale", function() return st.s end)
  rawset(f, "GetLeft", function() return st.left end)
  rawset(f, "GetTop", function() return st.top end)
  rawset(f, "SetPoint", function(_, p, rel, rp, x, y) if p == "TOPLEFT" then st.left, st.top = x, y end end)
  rawset(UIParent, "GetEffectiveScale", function() return 1 end)
  rawset(UIParent, "GetWidth", function() return 1920 end)
  rawset(UIParent, "GetHeight", function() return 1080 end)
  local cx, cy = 0, 0
  GetCursorPosition = function() return cx, cy end
  ns.SetGripMode("scale")
  ns.SetScale(1)
  local function drag(x, y)
    g.__scripts.OnMouseDown(g, "LeftButton")
    cx, cy = x, y
    if g.__scripts.OnUpdate then g.__scripts.OnUpdate(g, 0.01) end
    g.__scripts.OnMouseUp(g, "LeftButton")
  end
  local function corner() return string.format("%.0f,%.0f", st.left * st.s, st.top * st.s) end
  -- 1) 오른쪽 아래 모서리를 창 크기의 80% 자리로
  drag(100 + W * 0.8, 900 - H * 0.8)
  out.s1, out.c1, out.db1 = st.s, corner(), MiniAtlasLootCompactDB.scale
  out.point = table.concat({ tostring(MiniAtlasLootCompactDB.point[1]), tostring(MiniAtlasLootCompactDB.point[2]) }, ",")
  -- 2) 가로로만 끌어도 바뀐다 (줄어든 창의 오른쪽 아래 → 오른쪽으로 더)
  drag(100 + W * 0.9, 900 - H * 0.8)
  out.s2 = st.s
  -- 3) 너무 작게: 0.5 아래로는 안 간다
  drag(110, 890)
  out.s3 = st.s
  -- 4) 화면보다 크게: 1080 / 800 = 1.35 까지
  drag(5000, -5000)
  out.s4, out.c4 = st.s, corner()
  -- 5) 더블클릭 = 1, 왼쪽 위 제자리
  g.__scripts.OnDoubleClick(g, "LeftButton")
  out.s5, out.c5 = st.s, corner()
  -- 6) 오른쪽 클릭은 아무것도 안 한다
  g.__scripts.OnMouseDown(g, "RightButton")
  out.noRight = g.__scripts.OnUpdate == nil
  -- 7) 툴팁: 지금 배율과 설명
  local lines = {}
  rawset(GameTooltip, "AddLine", function(_, t) lines[#lines + 1] = t end)
  g.__scripts.OnEnter(g)
  out.tip = table.concat(lines, " | ")
  return out end''')(ns)

print('scales=', r['s1'], r['s2'], r['s3'], r['s4'], r['s5'], 'corners', r['c1'], r['c4'], r['c5'])
print('tip   =', r['tip'])
check(r['grip'], 'the window has a corner size grip')
check(abs(r['s1'] - 0.8) < 0.011 and abs(r['db1'] - 0.8) < 0.011, 'drag the corner to 80%%: scale 0.8, saved (%s)' % r['s1'])
check(r['c1'] == '100,900' and r['c4'] == '100,900' and r['c5'] == '100,900', 'top-left corner stays put')
check(r['point'] == 'TOPLEFT,BOTTOMLEFT', 'position saved from the top-left corner')
check(r['s2'] > r['s1'], 'dragging only sideways also grows it (%s)' % r['s2'])
check(r['s3'] == 0.5, 'not below 0.5 (%s)' % r['s3'])
check(abs(r['s4'] - 1.35) < 0.011, 'not bigger than the screen (%s)' % r['s4'])
check(r['s5'] == 1, 'double-click: back to 1')
check(r['noRight'], 'right button does not start a drag')
check('창 배율 1.00' in r['tip'] and '더블클릭' in r['tip'], 'tooltip shows the scale and how to use it')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
