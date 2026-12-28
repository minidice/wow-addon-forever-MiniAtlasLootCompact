# "무작위 옵션" 표시 (Data.RANDOM_ITEMS): 무작위 접미사가 붙는 장비. 던전 두 보기, 검색, 즐겨찾기, 영어 클라이언트.
# 목록은 원본 드랍표에 있는 아이템만이고, ForeverDungeonLoot 가 깔려 있으면 그 툴팁 자료와 같은지 본다
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0]
fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)
def load(pre):
    g = {'__file__': os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), 'PRE': pre}
    exec(src.replace("ns=lua.table()", "lua.execute(PRE)\nns=lua.table()", 1), g)
    return g
# 13258 = 검은가죽 건틀릿 (검은바위 첨탑 하층 우로크 둠하울), 13178 = 같은 보스의 다른 아이템
g = load('')
r = g['lua'].eval('''function(ns)
  local D, L, out = ns.Data, ns.L, {}
  local mf = MiniAtlasLootCompactFrame
  local function row(id) for _, f in ipairs(__frames) do local d = rawget(f, "data") if d and d.itemID == id and f.__shown and rawget(f, "sub") and (not rawget(f, "row") or f.row.__shown) and not rawget(f, "fav") and (rawget(f, "isCell") == true) == (MiniAtlasLootCompactDB.itemView == "icon") then return f end end end
  local function fav(id) for _, f in ipairs(__frames) do local x = rawget(f, "fav") if x and x.itemID == id and f.__shown then return f end end end
  local key, boss
  for _, g in ipairs(D:GetSearchIndex().groups) do for _, e in ipairs(g.entries) do if e.itemID == 13258 and not key then key, boss = g.key, g.boss end end end
  ns.SetItemView("list")
  ns.SelectDungeon(key, boss)
  local function has(f) return f ~= nil and (f.name.__text or ""):find("("..L.RANDOM..")", 1, true) ~= nil and not (f.sub.__text or ""):find(L.RANDOM, 1, true) end
  out.list, out.sub = has(row(13258)), row(13258) and row(13258).name.__text
  out.other = row(13178) ~= nil and not has(row(13178))
  ns.SetItemView("icon")
  out.icon = has(row(13258))
  -- Shift+클릭 채팅 링크: 게임 링크 그대로
  local sent = {}
  local shift, handle, insert, ctrl = IsShiftKeyDown, HandleModifiedItemClick, ChatEdit_InsertLink, IsControlKeyDown
  IsShiftKeyDown = function() return true end
  HandleModifiedItemClick = function(l) sent[#sent + 1] = l end
  ChatEdit_InsertLink = function(l) sent[#sent + 1] = l end
  local cell = row(13258)
  cell.__scripts.OnClick(cell, "LeftButton")
  IsShiftKeyDown, HandleModifiedItemClick, ChatEdit_InsertLink = shift, handle, insert
  out.link = #sent == 1 and sent[1] == select(2, GetItemInfo(13258)) and not sent[1]:find(L.RANDOM, 1, true)
  mf.itemBox:SetText("item13258") ns.ItemSearch("item13258")
  out.search = has(row(13258))
  ns.CancelItemSearch()
  ns.Favorites.Toggle(13258, { tab = "dungeons", key = key, boss = boss }, 21.74)
  ns.SelectTab("favorites")
  out.fav = has(fav(13258))
  ns.Favorites.SetView("list")
  out.favList = has(fav(13258))
  local ids = {}
  for id in pairs(D.RANDOM_ITEMS) do ids[#ids + 1] = id end
  out.ids = table.concat(ids, ",")
  return out end''')(g['ns'])
check(r['list'], 'list view (%s)' % r['sub'])
check(r['other'], 'other items of the boss: no mark')
check(r['icon'] and r['search'], 'icon view and search')
check(r['link'], 'chat link: the link of the game, no mark')
check(r['fav'] and r['favList'], 'Favorites, both views')
ids = set(map(int, r['ids'].split(',')))
U = g['U']
al = open(os.path.join(U, 'AtlasLootContinued_DungeonsAndRaids', 'data-forever.lua'), encoding='utf-8-sig').read()
loot = set(map(int, re.findall(r'\{\s*\d+,\s*(\d{3,6})\b', al)))
check(len(ids) == 45 and ids <= loot, '%d items, all in the loot tables of AtlasLoot' % len(ids))
p = os.path.join(U, 'ForeverDungeonLoot', 'ItemDetails.lua')
if os.path.exists(p):
    # 1.15 부터 줄 문구가 압축돼 있어 파일을 실행해서 읽는다 (아이템 이름은 그 애드온의 Data.lua 에서)
    from lupa.lua51 import LuaRuntime
    lua2 = LuaRuntime()
    lua2.execute(open(os.path.join(os.path.dirname(p), 'Data.lua'), encoding='utf-8-sig').read())
    book = lua2.execute(open(p, encoding='utf-8-sig').read() + '\nreturn book')
    web = {int(k) for k, v in book.items() if v['enUS'] and v['enUS']['lines'] and '<Random enchantment>' in list(v['enUS']['lines'].values())}
    check(web & loot == ids, 'same as the tooltips of ForeverDungeonLoot (%s)' % sorted((web & loot) ^ ids))
g = load('GetLocale = function() return "enUS" end')
check(g['lua'].eval('function(ns) return ns.L.RANDOM end')(g['ns']) == 'Random stats', 'English text')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
