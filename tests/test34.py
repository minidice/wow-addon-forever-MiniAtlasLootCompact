# 아이템 이름 검색이 이름을 받는 방법: 물어본 뒤 이미 받은 아이템은 도착 알림(GET_ITEM_INFO_RECEIVED)이 없어도 찾는다,
# 새 클라이언트 알림(ITEM_DATA_LOAD_RESULT), 답이 없으면 몇 번만 다시 묻기, 받는 중 안내
import os, sys
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0]
src = src.replace("ns=lua.table()", """lua.execute('''
__cached, __reqs, __now = {}, {}, 100
GetTime = function() return __now end
GetItemInfo = function(id) if __cached[id] then return __cached[id], "|Hitem:"..id.."|h", 3, 20, 15, "Armor", "Plate", 1, "INVTYPE_HEAD", 1 end end
C_Item = { GetItemInfo = GetItemInfo, IsItemDataCachedByID = function(id) return __cached[id] ~= nil end,
  RequestLoadItemDataByID = function(id) __reqs[id] = (__reqs[id] or 0) + 1 end }
''')\nns=lua.table()""", 1)
exec(src)

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local D, L, out = ns.Data, ns.L, {}
  local mf = MiniAtlasLootCompactFrame
  local ev
  for _, f in ipairs(__frames) do if f.__scripts.OnEvent and f.__scripts.OnUpdate then ev = f end end
  local function pass(sec) for _ = 1, sec * 10 do __now = __now + 0.1 ev.__scripts.OnUpdate(ev, 0.1) end end
  local function shown(id)
    for _, f in ipairs(__frames) do
      local d = rawget(f, "data")
      if d and d.itemID == id and f.__shown and (not rawget(f, "row") or f.row.__shown) then return true end
    end
    return false
  end
  local function text(t) for _, f in ipairs(__frames) do local d = rawget(f, "data") if d and d.header and d.text == t and f.__shown then return true end end return false end
  -- 검색에 들어가는 아이템 넷
  local ids = {}
  for _, g in ipairs(D:GetSearchIndex().groups) do for _, e in ipairs(g.entries) do
    if e.itemID and not e.setID and not e.spellID and not e.made and #ids < 4 and not ids[e.itemID] then ids[#ids + 1] = e.itemID ids[e.itemID] = true end
  end end
  local a, b, c, never = ids[1], ids[2], ids[3], ids[4]

  -- 1) 모르는 상태에서 검색 → 물어봄. 알림 없이 받은 뒤 다시 검색
  ns.ItemSearch("책략")
  out.waitTitle = mf.crumb.__text
  out.waitText = text(L.SEARCH_NONE_YET) and not text(L.SEARCH_NONE)
  out.noEnglish = not text(L.SEARCH_EN)
  -- 보내기 전에 시간이 많이 지나도 (대기열이 길 때) 물어본 횟수로 치지 않고, 두 번 넣지도 않는다
  for _ = 1, 4 do __now = __now + 11 ns.ItemSearch("책략") end
  out.queued = __reqs[never] == nil and text(L.SEARCH_NONE_YET)
  for _ = 1, 150 do ev.__scripts.OnUpdate(ev, 0.1) end
  out.once = __reqs[never]
  pass(1)
  out.before = shown(a)
  __cached[a] = "악령들린 책략의 반지"
  ns.ItemSearch("악령들린") -- 다른 말로 바로 다시
  out.again = shown(a)

  -- 2) 검색해 둔 채로 알림 없이 도착 → 저절로 나온다
  ns.ItemSearch("늦은")
  out.lateBefore = shown(b)
  __cached[b] = "늦은 방패"
  pass(3)
  out.late = shown(b)

  -- 3) 새 알림만 와도 나온다
  __cached[c] = "늦은 망치"
  out.registered = true
  ev.__scripts.OnEvent(ev, "ITEM_DATA_LOAD_RESULT", c, true)
  pass(0.6)
  out.event = shown(c)

  -- 4) 끝까지 답이 없는 아이템: 몇 번만 다시 묻는다
  pass(200)
  out.reqs = __reqs[never] or 0
  -- 받을 것이 더 없으면 "없습니다"
  for _, g in ipairs(D:GetSearchIndex().groups) do for _, e in ipairs(g.entries) do
    if e.itemID and not __cached[e.itemID] then __cached[e.itemID] = "x" end
    if e.made and not __cached[e.made] then __cached[e.made] = "x" end
  end end
  ns.ItemSearch("없는말")
  out.none = text(L.SEARCH_NONE) and not text(L.SEARCH_NONE_YET)
  -- 실패로 답했던 아이템도 나중에 받으면 찾는다
  return out end''')(ns)
check(r['queued'] and r['once'] == 1, 'waiting in the queue does not count as asked (%s)' % r['once'])
check(not r['before'] and r['again'], 'an item received without an event is found by the next search')
check(not r['lateBefore'] and r['late'], 'an open search picks up names that arrive without an event')
check(r['event'], 'ITEM_DATA_LOAD_RESULT also brings the name in')
check(2 <= r['reqs'] <= 5, 'an item that never answers is asked only a few times (%d)' % r['reqs'])
check('받는 중' in r['waitTitle'] and r['waitText'], 'while names are loading: "not found yet", not "no items" (%s)' % r['waitTitle'])
check(r['none'], 'all names known: "no matching items"')
check(r['noEnglish'], 'Korean client: no hint about English names')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
