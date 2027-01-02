# 능력치 필터와 늦은 서버 답: 먼저 보던 던전의 답 없는 아이템 때문에 지금 목록을 계속 다시 만들지 않기, 알림 없이 온 정보,
# 검색도 다시 찾지 않기, 받기를 그만둔(정보 없음) 뒤에 온 정보, 처음에 빈 능력치를 주는 아이템, 못 읽은 표의 안내 줄, 이름이 긴 저장한 필터 버튼.
# 새 API(C_Item)와 옛 API(전역 함수만) 둘 다
import os, sys
SRC = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0]

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

FAKE = '''
__cached, __reqs, __now, __stats = {}, {}, 100, {}
GetTime = function() return __now end
GetItemInfoInstant = function(id) return id, "T", "S", "INVTYPE_HEAD", 134400, 4, 4 end
local function info(id) if __cached[id] then return __cached[id], "|Hitem:"..id.."|h", 3, 20, 15, "Armor", "Plate", 1, "INVTYPE_HEAD", 1 end end
local function stats(link)
  if __optionStats and link:match("^item:862:") then return __optionStats end
  return __stats[tonumber(link:match("^item:(%d+)"))] or { ITEM_MOD_STAMINA_SHORT = 1 }
end
if __NEW then
  GetItemInfo = info
  C_Item = { GetItemInfo = info, GetItemStats = stats, IsItemDataCachedByID = function(id) return __cached[id] ~= nil end,
    RequestLoadItemDataByID = function(id) __reqs[id] = (__reqs[id] or 0) + 1 end }
else
  C_Item = nil
  GetItemStats = stats
  GetItemInfo = function(id) if not __cached[id] then __reqs[id] = (__reqs[id] or 0) + 1 end return info(id) end
end
'''

RUN = '''function(ns)
  local F, D, L, out = ns.Filter, ns.Data, ns.L, {}
  local mf = MiniAtlasLootCompactFrame
  local event = __NEW and "ITEM_DATA_LOAD_RESULT" or "GET_ITEM_INFO_RECEIVED"
  local ev, panel
  for _, f in ipairs(__frames) do
    if f.__scripts.OnEvent and f.__scripts.OnUpdate then ev = f end
    if rawget(f, "detail") then panel = f end
  end
  local function pass(sec) for _ = 1, sec * 10 do __now = __now + 0.1 ev.__scripts.OnUpdate(ev, 0.1) end end
  local function rows() for _, f in ipairs(__frames) do if f.__parent == mf.c3 and rawget(f, "rowHeight") == 16 then return f.data end end end
  local function shown(id) for _, e in ipairs(rows()) do if e.itemID == id then return true end end return false end
  local builds, apply = 0, F.Apply
  F.Apply = function(...) builds = builds + 1 return apply(...) end

  ns.FilterReset()
  ns.SelectTab("dungeons")
  ns.SetItemView("list")
  local B = "TheDeadminesForever"
  ns.SelectDungeon(B)
  local ids, inB = {}, {}
  for _, e in ipairs(rows()) do
    if e.itemID and not inB[e.itemID] then inB[e.itemID] = true ids[#ids + 1] = e.itemID __cached[e.itemID] = "item"..e.itemID end
  end
  local x, y, z = ids[1], ids[2], ids[3] -- x = 끝내 답이 없음, y = 알림 없이 도착, z = 처음에 빈 능력치
  __cached[x], __cached[y] = nil, nil
  __reqs = {} -- 줄을 그리며 물어본 것은 빼고 센다
  __stats[x], __stats[y], __stats[z] = { ITEM_MOD_STRENGTH_SHORT = 3 }, { ITEM_MOD_STRENGTH_SHORT = 3 }, {}

  -- 1) 다른 던전의 답 없는 아이템들을 물어본 뒤 이 던전으로
  ns.FilterStat("str", true)
  local A
  for _, d in ipairs(D:BuildContentList()) do
    if not d.header and d.key ~= B then
      ns.SelectDungeon(d.key)
      if F.IsActive() and next(F.pending) then A = d.key break end
    end
  end
  local lost = 0
  for _ in pairs(F.pending) do lost = lost + 1 end
  out.lost = lost
  pass(5)
  ns.SelectDungeon(B)
  out.hidden = not shown(x) and not shown(y) and F.pending[x] and F.pending[y] and true
  -- 2) y 가 알림 없이 도착
  pass(2)
  __cached[y] = "item"..y
  if not __NEW then ev.__scripts.OnEvent(ev, event, y, true) end -- 옛 API 는 GetItemInfo 로 물으면 늘 알림이 온다
  pass(2)
  out.silent = shown(y)
  builds = 0
  pass(30)
  out.builds = builds
  -- 3) 몇 번 묻고 그만둔 뒤
  pass(30)
  out.missing = F.missing[x] and not next(F.pending) and mf.crumb.__text:find(L.FILTER_NODATA:format(1), 1, true) ~= nil
  out.reqs = __reqs[x]
  builds = 0
  pass(30)
  out.quiet = builds == 0 and __reqs[x] == out.reqs
  -- 필터가 남긴 답 없는 아이템이 있어도 다른 탭의 검색을 계속 다시 하지 않는다
  ns.SelectDungeon(A)
  pass(5)
  out.left = 0
  for _ in pairs(F.pending) do out.left = out.left + 1 end
  ns.FilterStat("str", false)
  ns.SelectTab("factions")
  for _, g in ipairs(D:GetSearchIndex().groups) do for _, e in ipairs(g.entries) do
    for _, id in ipairs({ e.itemID or 0, e.made or 0 }) do if id > 0 and not __cached[id] then __cached[id] = "fac"..id end end
  end end
  local search, runs = ns.ItemSearch, 0
  ns.ItemSearch = function(...) runs = runs + 1 return search(...) end
  ns.ItemSearch("fac")
  pass(3)
  runs = 0
  pass(30)
  out.runs = runs
  ns.ItemSearch = search
  ns.CancelItemSearch()
  ns.SelectTab("dungeons")
  ns.FilterStat("str", true)
  ns.SelectDungeon(B)
  __cached[x] = "item"..x
  ev.__scripts.OnEvent(ev, event, x, true)
  pass(1)
  out.late = shown(x) and not F.missing[x]
  -- 4) 처음에 빈 표를 준 아이템
  out.empty = not shown(z)
  __stats[z] = { ITEM_MOD_STRENGTH_SHORT = 7 }
  ns.SelectDungeon(B)
  out.filled = shown(z)
  -- 무작위 옵션 장비: 옵션 링크가 처음에 빈 표면 기본 능력치만으로 굳히지 않는다
  local ring = 862
  __cached[ring] = "ring"
  __optionStats = {}
  out.ringEmpty = not F.Pass({ itemID = ring })
  __optionStats = { ITEM_MOD_STRENGTH_SHORT = 9 }
  out.ring = F.Pass({ itemID = ring })

  -- 5) 표 하나를 못 읽음: 걸러도 보스 이름과 안내가 남는다
  local real, target = D.BuildItemList, nil
  for _, b in ipairs(D:BuildBossList(B)) do if not b.header and not b.all then target = b.index break end end
  D.BuildItemList = function(self, key, i, ...) if key == B and i == target then return nil, "boom" end return real(self, key, i, ...) end
  ns.SelectDungeon(B)
  for i, e in ipairs(rows()) do
    if e.header and e.text and e.text:find("boom", 1, true) then out.kept = rows()[i - 1] and rows()[i - 1].top and rows()[i - 1].go.boss == target end
  end
  D.BuildItemList = real
  ns.SelectDungeon(B)
  out.ok = true
  for _, e in ipairs(rows()) do if e.text and e.text:find("boom", 1, true) then out.ok = false end end

  -- 6) 이름이 긴 저장한 필터
  ns.FilterSave()
  local it = panel.detail.sets[1]
  local long, w = 2000, nil
  it.f.text.GetStringWidth = function() return long end
  it.f.SetWidth = function(_, v) w = v end
  ns.FilterPage("stat")
  panel.Refresh()
  panel.Layout(400)
  out.cap = w and w <= 400 - it.left and w
  panel.Layout(260)
  out.cap2 = w and w <= 260 - it.left and w
  long = 300
  panel.Refresh()
  panel.Layout(400) local wide = w
  panel.Layout(260) local narrow = w
  panel.Layout(400)
  out.back = narrow < wide and w == wide
  long = 30
  panel.Refresh()
  out.short = w and w < 60 and w
  return out end'''

for new in (True, False):
    src = SRC.replace("ns=lua.table()", "lua.globals().__NEW = %s\nlua.execute(FAKE)\nns=lua.table()" % new, 1)
    env = {'__file__': os.path.abspath(__file__), 'FAKE': FAKE}
    exec(src, env)
    r = env['lua'].eval(RUN)(env['ns'])
    api = 'new API' if new else 'old API'
    check(r['lost'] >= 5 and r['hidden'], '%s: gear without data is hidden and waits (%d in the first dungeon)' % (api, r['lost']))
    check(r['silent'], '%s: data that arrives %s is picked up' % (api, 'without an event' if new else 'with the event'))
    check(r['builds'] <= 5, '%s: unanswered items of another dungeon do not rebuild this list (%d in 30s)' % (api, r['builds']))
    check(r['missing'] and 1 <= r['reqs'] <= 4, '%s: gives up after a few requests and says so (%s)' % (api, r['reqs']))
    check(r['quiet'], '%s: nothing runs after giving up' % api)
    check(r['left'] >= 5 and r['runs'] == 0, '%s: unanswered items left by the filter do not rerun a search in another tab (%d left, %d in 30s)' % (api, r['left'], r['runs']))
    check(r['ringEmpty'] and r['ring'], '%s: random-stat gear is not fixed to its base stats' % api)
    check(r['back'], '%s: a shortened button gets its width back' % api)
    check(r['late'], '%s: data that comes after giving up still shows the item' % api)
    check(r['empty'] and r['filled'], '%s: an empty stat table is not remembered' % api)
    check(r['kept'] and r['ok'], '%s: a boss whose table cannot be read keeps its name and the message' % api)
    check(r['cap'] and r['cap2'] and r['short'], '%s: a long saved filter stays inside the panel (%s, %s, %s)' % (api, r['cap'], r['cap2'], r['short']))
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
