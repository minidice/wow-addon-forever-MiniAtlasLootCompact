# 전체 검색 (검색창 왼쪽 버튼): 켜면 모든 탭에서 찾고, 머리글에 탭 이름, 누르면 그 탭 · 보스로, 즐겨찾기도 그 탭의 칸으로.
# 원본 모듈은 한 번에 하나씩 연다. 못 연 탭(전투 중, 꺼 둔 모듈)은 제목에 알리고 전투가 끝나면 다시
import os, sys
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0]
exec(src)

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

check(len(LOADED_MODULES) == 1, 'opening the window loads the dungeon module only (%d)' % len(LOADED_MODULES))
r = lua.eval('''function(ns)
  local D, L, out = ns.Data, ns.L, {}
  local mf = MiniAtlasLootCompactFrame
  local ev
  for _, f in ipairs(__frames) do if f.__scripts.OnEvent and f.__scripts.OnUpdate then ev = f end end
  local function tick(n) for _ = 1, n do ev.__scripts.OnUpdate(ev, 0.01) end end
  local info = GetItemInfo
  local function click(b) b.__scripts.OnClick(b, "LeftButton") end
  local function shown(fn) for _, f in ipairs(__frames) do local d = rawget(f, "data") if d and f.__shown and (not rawget(f, "row") or f.row.__shown) and fn(d) then return f, d end end end
  local loads, LM = {}, AtlasLoot.Loader.LoadModule
  AtlasLoot.Loader.LoadModule = function(self, name, cb) loads[#loads + 1] = name if __block == name then return __why end return LM(self, name, cb) end
  MiniAtlasLootCompactDB.itemView = "list" ns.SetItemView("list")

  -- 끈 상태: 지금 탭만, 못 찾으면 전체 검색 안내
  out.off = not MiniAtlasLootCompactDB.searchAll and not mf.allButton.on and mf.itemBox.hint.__text == L.ITEM_SEARCH
  mf.itemBox:SetText("없는말없는말") ns.ItemSearch("없는말없는말")
  out.try = shown(function(d) return d.text == L.SEARCH_TRY_ALL end) ~= nil and #loads == 0

  -- 켜기: 탭을 하나씩 연다. PvP 는 전투 중이라 못 연다
  __block, __why = "AtlasLootContinued_PvP", "InCombat"
  click(mf.allButton)
  out.first = #loads
  out.opening = mf.crumb.__text
  tick(1) out.second = #loads
  tick(6)
  out.loads = #loads
  out.failed = mf.crumb.__text
  out.on = MiniAtlasLootCompactDB.searchAll == true and mf.allButton.on and mf.itemBox.hint.__text == L.ITEM_SEARCH_ALL
  out.noTry = shown(function(d) return d.text == L.SEARCH_TRY_ALL end) == nil
  out.tab = D.tab.key
  tick(20) out.noRetry = #loads == out.loads
  __block = nil
  ev.__scripts.OnEvent(ev, "PLAYER_REGEN_ENABLED")
  tick(80)
  out.retried = not mf.crumb.__text:find(L.TAB_PVP, 1, true) and D.For("pvp"):HasSearchIndex()

  -- 수집품에만 있는 아이템
  local own = {}
  for _, t in ipairs(D.TABS) do if t.key ~= "collections" then
    for _, g in ipairs(D.For(t.key):GetSearchIndex().groups) do for _, e in ipairs(g.entries) do if e.itemID then own[e.itemID] = true end if e.made then own[e.made] = true end end end
  end end
  local id, place
  for _, g in ipairs(D.For("collections"):GetSearchIndex().groups) do for _, e in ipairs(g.entries) do
    if not id and e.itemID and not e.setID and not e.spellID and not e.inSet and not e.ofToken and not own[e.itemID] then id, place = e.itemID, g end
  end end
  local gi = function(i) if i == id then return "굳건한 망토", "|Hitem:"..i.."|h", 3, 20, 15, "Armor", "Cloth", 1, "INVTYPE_CLOAK", 1 end return info(i) end
  GetItemInfo = gi if C_Item then C_Item.GetItemInfo = gi end
  return out, id, place end''')(ns)
r, item, place = r
check(r['off'] and r['try'], 'off by default: current tab only, an empty result points at the button')
check(r['first'] == 1 and r['second'] == 2 and r['loads'] == 4, 'on: one module at a time (%s, %s, %s)' % (r['first'], r['second'], r['loads']))
check('다른 탭 여는 중' in r['opening'], 'title while opening: %s' % r['opening'])
check('못 연 탭: PvP' in r['failed'], 'title names a tab that did not open: %s' % r['failed'])
check(r['on'] and r['noTry'] and r['tab'] == 'dungeons', 'button lit, hint changed, the screen stays on its tab')
check(r['noRetry'] and r['retried'], 'a failed tab is not retried in a loop, but after combat')
check(item is not None, 'an item only Collections has (%s, %s)' % (item, place['text']))

# 이름을 읽는 함수는 Core 가 처음에 잡아 두므로 GetItemInfo 를 먼저 바꾸고 새로 불러온다
def fresh():
    g = {'__file__': os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py')}
    s = src.replace("ns=lua.table()", '''lua.execute("""local real = GetItemInfo
GetItemInfo = function(i) if i == %d then return "굳건한 망토", "|Hitem:"..i.."|h", 3, 20, 15, "Armor", "Cloth", 1, "INVTYPE_CLOAK", 1 end return real(i) end""")\nns=lua.table()''' % item, 1)
    exec(s, g)
    return g
g = fresh()
q = g['lua'].eval('''function(ns, id, key, boss)
  local D, L, out = ns.Data, ns.L, {}
  local mf = MiniAtlasLootCompactFrame
  local ev
  for _, f in ipairs(__frames) do if f.__scripts.OnEvent and f.__scripts.OnUpdate then ev = f end end
  local function shown(fn) for _, f in ipairs(__frames) do local d = rawget(f, "data") if d and f.__shown and (not rawget(f, "row") or f.row.__shown) and fn(d) then return f, d end end end
  local function find(view)
    ns.SelectTab("dungeons") ns.SetItemView(view)
    mf.itemBox:SetText("굳건한 망토") ns.ItemSearch("굳건한 망토")
    for _ = 1, 10 do ev.__scripts.OnUpdate(ev, 0.01) end
    return shown(function(d) return d.itemID == id end), shown(function(d) return d.go and d.go.tab == "collections" end)
  end
  local row = find("list")
  out.off = row == nil
  ns.SetSearchAll(true)
  for _, view in ipairs({ "list", "icon" }) do
    local cell, head = find(view)
    out[view] = cell ~= nil and head ~= nil
    out.head = head and head.data.text
    out.title = mf.crumb.__text
    if cell then
      -- 즐겨찾기: 수집품의 칸으로
      MiniAtlasLootCompactCharDB.favorites[id] = nil
      ns.Favorites.Click(cell, cell.data)
      local f = MiniAtlasLootCompactCharDB.favorites[id]
      out[view.."Fav"] = f and f.tab == "collections" and f.key == key and f.boss == boss and f.place ~= key and f.bossName ~= nil
    end
    if head then
      head.__scripts.OnClick(head, "LeftButton")
      out[view.."Go"] = D.tab.key == "collections" and MiniAtlasLootCompactDB.tab == "collections" and not ns.IsItemSearching()
        and mf.itemBox:GetText() == "" and shown(function(d) return d.itemID == id end) ~= nil
    end
  end
  -- 즐겨찾기 탭에서는 버튼도 숨는다
  ns.SelectTab("favorites") out.hidden = not mf.allButton.__shown
  ns.SelectTab("pvp") out.back = mf.allButton.__shown
  -- 다시 끄면 지금 탭만
  ns.SetSearchAll(false)
  mf.itemBox:SetText("굳건한 망토") ns.ItemSearch("굳건한 망토")
  out.offAgain = mf.crumb.__text:find("|cff8888880개", 1, true) ~= nil and mf.crumb.__text:find("^아이템 검색") ~= nil
  return out end''')(g['ns'], item, place['key'], place['boss'])
check(q['off'], 'off: not found from the dungeon tab')
check(q['list'] and q['icon'], 'on: found from the dungeon tab in both views (%s)' % q['title'])
check((q['head'] or '').startswith('수집품  ›  '), 'header starts with the tab (%s)' % q['head'])
check(q['listFav'] and q['iconFav'], 'Alt+click saves it under Collections')
check(q['listGo'] and q['iconGo'], 'click the header: that tab and list, search closed')
check(q['hidden'] and q['back'], 'button hidden in the Favorites tab')
check(q['offAgain'], 'off again: current tab only')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
