# 미니맵 버튼: 왼쪽 = 창, 오른쪽 = 설정, Shift+클릭 = 원본 창. 원본 AtlasLoot 미니맵 버튼 숨기기 (기본 켜짐, 설정 창 줄)
# LibDBIcon 은 게임에서처럼 흉내 낸다: PLAYER_LOGIN 에 숨기지 않은 버튼을 모두 보이게 한다
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

FAKE = """lua.execute('''
__obj, __btn, __shift = {}, {}, false
IsShiftKeyDown = function() return __shift end
__orig = %s
local I = {
  Register = function(_, n, o, d) __obj[n] = o __btn[n] = { db = d, shown = false } end,
  Hide = function(_, n) if __btn[n] then __btn[n].shown = false end end,
  Show = function(_, n) if __btn[n] then __btn[n].shown = true end end,
  Refresh = function(_, n) local b = __btn[n] if b then b.shown = not b.db.hide end end,
}
LibStub = function(n) if n:find("Broker") then return { NewDataObject = function(_, _, o) return o end } end return I end
I:Register("AtlasLoot", {}, __orig)
MiniAtlasLootCompactDB = %s
__login = function()
  for _, b in pairs(__btn) do b.shown = not b.db.hide end
  for _, f in ipairs(__frames) do
    local e = f.__scripts and f.__scripts.OnEvent
    if f == __boot then e(f, "PLAYER_ENTERING_WORLD", true, false) end
  end
end
''')
ns=lua.table()"""

def start(saved='nil', orig='{ shown = true, minimapPos = 218 }'):
    src = open(os.path.join(HERE, 'test.py'), encoding='utf-8').read().split("dump=")[0]
    assert src.count("ns=lua.table()") == 1 and src.count("local boot=__frames[#__frames]") == 1
    src = src.replace("ns=lua.table()", FAKE % (orig, saved))
    src = src.replace("local boot=__frames[#__frames]", "local boot=__frames[#__frames] __boot=boot")
    g = {'__file__': os.path.join(HERE, 'test.py'), '__name__': 'x'}
    exec(src, g)
    g['lua'].eval('__login')()
    return g['lua'], g['ns']

lua, ns = start()
r = lua.eval('''function(ns)
  local L, out, o = ns.L, {}, __obj.MiniAtlasLootCompact
  local db, main = MiniAtlasLootCompactDB, MiniAtlasLootCompactFrame
  out.default, out.hidden, out.ours = db.hideOriginalIcon, not __btn.AtlasLoot.shown, __btn.MiniAtlasLootCompact.shown
  out.origDB = __orig.hide == nil and __orig.shown == true and __orig.minimapPos == 218
  local opened = 0
  local save = ns.OpenOriginal
  ns.OpenOriginal = function() opened = opened + 1 end
  local was = main:IsShown()
  o.OnClick(nil, "LeftButton") out.left = main:IsShown() ~= was and opened == 0
  o.OnClick(nil, "RightButton")
  local win = ns.Options.Frame()
  out.right = win and win:IsShown() and opened == 0
  local before = main:IsShown()
  __shift = true
  o.OnClick(nil, "LeftButton") o.OnClick(nil, "RightButton")
  __shift = false
  out.shift = opened == 2 and main:IsShown() == before and win:IsShown()
  ns.OpenOriginal = save
  local tip = {}
  o.OnTooltipShow({ AddLine = function(_, s) tip[#tip + 1] = s end })
  out.tip = table.concat(tip, "/")
  local function button(label)
    for _, f in ipairs(__frames) do
      if f.text and f.text.__text == label and f.__scripts.OnClick and rawget(f, "__parent") == win then return f end
    end
  end
  local hide, show = button(L.OPT_HIDE), button(L.OPT_SHOW)
  out.pressed = hide.on == true and show.on == false
  show.__scripts.OnClick(show)
  out.show = db.hideOriginalIcon == false and __btn.AtlasLoot.shown and show.on == true and hide.on == false
  __orig.hide = true show.__scripts.OnClick(show)
  out.respect = not __btn.AtlasLoot.shown
  __orig.hide = nil
  hide.__scripts.OnClick(hide)
  out.hide = db.hideOriginalIcon == true and not __btn.AtlasLoot.shown and __orig.hide == nil
  return out end''')(ns)
check(r['default'] is True and r['hidden'] and r['ours'], 'new user: after login the original icon is hidden, ours is shown')
check(r['origDB'], "AtlasLoot's own minimap settings are not written")
check(r['left'], 'left click toggles our window')
check(r['right'], 'right click opens the options')
check(r['shift'], 'Shift + left/right click opens the original window, nothing else')
check('오른쪽 클릭|r: 설정' in r['tip'] and 'Shift + 클릭|r: AtlasLoot 원본 창' in r['tip'], 'tooltip lists the clicks')
check(r['pressed'] and r['show'] and r['hide'], 'options row: hide pressed by default, show and hide work at once')
check(r['respect'], 'showing it again respects "hidden" in AtlasLoot itself (/al mmb)')

def state(lua): return lua.eval('function() return MiniAtlasLootCompactDB.hideOriginalIcon, __btn.AtlasLoot.shown end')()
lua, ns = start('{ minimap = { hide = false, minimapPos = 10 } }')
check(state(lua) == (True, False), 'update with our icon on: the original is hidden')
lua, ns = start('{ minimap = { hide = true, minimapPos = 10 } }')
check(state(lua) == (False, True), 'update with our icon off: the original stays, so one icon is left')
lua, ns = start('{ hideOriginalIcon = false }')
check(state(lua) == (False, True), 'a saved "show" survives a new login')
lua, ns = start('{ hideOriginalIcon = true, minimap = { hide = true } }')
check(state(lua) == (True, False), 'a saved "hide" survives a new login')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
