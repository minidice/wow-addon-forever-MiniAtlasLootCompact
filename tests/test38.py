# 다른 내 캐릭터의 즐겨찾기 보기 (Favorites.lua): 계정 공용 저장 favChars, 캐릭터 고르기, 모든 캐릭터(같은 줄은 하나로),
# 보기만 · 내 것으로 복사, 목록에서 지우기(두 번 눌러서), 깨진 저장값
import os, sys
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0]
fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)
PRE = '''UnitName = function() return "나" end GetRealmName = function() return "서버" end UnitClass = function() return "드루이드", "DRUID" end
local function f(boss, opts, key) return { tab = "dungeons", key = key or "LowerBlackrockSpireForever", place = "첨탑", placeOrder = 27, boss = boss, bossOrder = boss, bossName = "보스"..boss, bossEn = "B"..boss, rate = 5, opts = opts } end
MiniAtlasLootCompactDB = { favChars = {
  ["본캐-서버"] = { name = "본캐", realm = "서버", class = "MAGE", favorites = { [13258] = f(11, { bear = true, wolf = true }), [13178] = f(11), ["x"] = 1 } },
  ["먼캐-딴서버"] = { name = "먼캐", realm = "딴서버", class = "ROGUE", favorites = { [13178] = f(11) } },
  ["빈캐-서버"] = { name = "빈캐", realm = "서버", favorites = {} },
  ["나-서버"] = { name = "나", realm = "서버", favorites = { [600] = f(1) } },
  broken = { name = 3 } } }
MiniAtlasLootCompactCharDB = { favorites = { [13258] = f(11, { bear = true }), [13244] = f(3) } }'''
g = {'__file__': os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), 'PRE': PRE}
exec(src.replace("ns=lua.table()", "lua.execute(PRE)\nns=lua.table()", 1), g)
r = g['lua'].eval('''function(ns)
  local L, Fav, out = ns.L, ns.Favorites, {}
  local db, mine = MiniAtlasLootCompactDB.favChars, MiniAtlasLootCompactCharDB.favorites
  local panel = MiniAtlasLootCompactFrame.favorites
  local function favs() local t = {} for _, f in ipairs(__frames) do local x = rawget(f, "fav") if x and f.__shown then t[#t + 1] = f end end return t end
  local function find(id, opt) for _, f in ipairs(favs()) do if f.fav.itemID == id and f.fav.opt == opt then return f end end end
  local function click(f, b) f.__scripts.OnClick(f, b or "LeftButton") end
  local function alt(f) IsAltKeyDown = function() return true end click(f) IsAltKeyDown = function() return false end end
  local function crumb() return panel.frame.crumb.__text end
  -- 저장: 내 것은 같은 표, 깨진 것은 버림
  out.store = db["나-서버"].favorites == mine and db["나-서버"].class == "DRUID" and db.broken == nil and db["본캐-서버"].favorites.x == nil
  out.list = table.concat(Fav.Chars(), ",")
  ns.SelectTab("favorites")
  out.mine = #favs() == 2 and crumb():find("즐겨찾기 2", 1, true) == 1 and panel.charButton.text.__text:find("나|r", 1, true) ~= nil
  -- 메뉴
  click(panel.charButton)
  local m = panel.charMenu
  local function row(key) for _, r in ipairs(m.list.rows) do if r.__shown and r.data and r.data.key == key then return r end end end
  out.menu = m.__shown and #m.list.data == 4 and row("본캐-서버").count.__text == 3 and row("*").count.__text == 6
    and row("먼캐-딴서버").name.__text:find("먼캐-딴서버", 1, true) ~= nil and row("본캐-서버").name.__text:find("본캐|r", 1, true) ~= nil
  out.noForget = not row("나-서버").forget.__shown and not row("*").forget.__shown and row("본캐-서버").forget.__shown
  click(panel.charButton)
  out.toggle = not m.__shown
  click(panel.charButton)
  -- 본캐 보기: 보기만
  click(row("본캐-서버"))
  out.other = not m.__shown and #favs() == 3 and find(13258, "wolf") ~= nil and crumb():find("즐겨찾기 3", 1, true) == 1 and crumb():find("본캐", 1, true) ~= nil
  out.star = find(13258, "bear").have.__shown and not find(13258, "wolf").have.__shown and not find(13178).have.__shown
  click(find(13258, "wolf"), "RightButton")
  out.noPick = not (ns.RandomPick.panel and ns.RandomPick.panel.__shown)
  alt(find(13258, "wolf"))
  out.copyOpt = mine[13258].opts.wolf and mine[13258].opts.bear and db["본캐-서버"].favorites[13258].opts.wolf and find(13258, "wolf").have.__shown
  alt(find(13178))
  out.copy = mine[13178] ~= nil and mine[13178] ~= db["본캐-서버"].favorites[13178] and mine[13178].boss == 11
  alt(find(13178))
  out.again = mine[13178] ~= nil and db["본캐-서버"].favorites[13178] ~= nil and #favs() == 3
  mine[13178] = nil
  mine[13258].opts.wolf = nil
  -- 모든 캐릭터: 같은 줄은 하나로
  Fav.SetChar("*")
  out.all = #favs() == 4 and crumb():find("즐겨찾기 6", 1, true) == 1
  local a, b = find(13258, "bear"), find(13178)
  out.owners = a.owner.__text:find("나", 1, true) ~= nil and a.owner.__text:find("외 1", 1, true) ~= nil and a.fav.mine
    and #b.fav.owners == 2 and not b.fav.mine and find(13258, "wolf").owner.__text:find("본캐", 1, true) ~= nil
  -- 내 것도 있는 줄을 빼면 내 것만 빠지고 줄은 남는다. 다시 누르면 되살아난다
  alt(find(13258, "bear"))
  a = find(13258, "bear")
  out.dropMine = mine[13258] == nil and a ~= nil and not a.fav.ghost and #a.fav.owners == 1 and db["본캐-서버"].favorites[13258].opts.bear
  alt(a)
  out.backMine = mine[13258] ~= nil and mine[13258].opts.bear and #find(13258, "bear").fav.owners == 2
  alt(find(13244))
  out.ghost = mine[13244] == nil and find(13244).fav.ghost
  alt(find(13244))
  -- 목록 보기: 부위 대신 이름
  Fav.SetView("list")
  out.listView = find(13178).sub.__text == "" and find(13178).owner.__text ~= ""
  Fav.SetView("icon")
  -- 지우기: 두 번
  click(panel.charButton)
  click(row("본캐-서버").forget)
  out.sure = db["본캐-서버"] ~= nil and row("본캐-서버").forget.text.__text:find(L.FAV_FORGET_SURE, 1, true) ~= nil
  Fav.SetChar("본캐-서버")
  click(row("본캐-서버").forget)
  out.forget = db["본캐-서버"] == nil and row("본캐-서버") == nil and panel.charButton.text.__text:find("나|r", 1, true) ~= nil and #favs() == 2
  Fav.Forget("나-서버")
  out.keepMe = db["나-서버"] ~= nil and mine[13244] ~= nil
  -- 바깥을 누르면 닫힘, 탭을 다시 열면 나부터
  m.IsMouseOver = function() return false end
  m.__scripts.OnEvent(m, "GLOBAL_MOUSE_DOWN")
  out.outside = not m.__shown
  Fav.SetChar("먼캐-딴서버")
  ns.SelectTab("dungeons") ns.SelectTab("favorites")
  out.reset = panel.charButton.text.__text:find("나|r", 1, true) ~= nil and #favs() == 2
  -- 이름을 아직 모르는 클라이언트: 내 것은 그대로 된다
  UnitName = function() return nil end
  Fav.Init()
  Fav.SetChar("*")
  out.noName = #favs() >= 2 and Fav.Count() == 2
  return out end''')(g['ns'])
# 한국어로 저장한 다른 캐릭터의 목록을 영어 클라이언트에서: 던전 탭을 열면 던전 · 보스 이름이 영어로 (보스는 npcID 로 찾는다)
g3 = {'__file__': g['__file__'], 'PRE': '''GetLocale = function() return "enUS" end
UnitName = function() return "Me", "Too" end
local function f() return { [13258] = { tab = "dungeons", key = "LowerBlackrockSpireForever", place = "검은바위 첨탑 - (하층)", boss = 99, bossEn = "우르크 둠하울", bossName = "우로크 둠하울", npcID = 10584 } } end
MiniAtlasLootCompactDB = { favChars = { ["본캐 의문-"] = { name = "본캐 의문", realm = "", favorites = f() } } }
MiniAtlasLootCompactCharDB = { favorites = f() }'''}
exec(src.replace("ns=lua.table()", "lua.execute(PRE)\nns=lua.table()", 1), g3)
r3 = g3['lua'].eval('''function(ns)
  ns.SelectTab("pvp") ns.SelectTab("dungeons")
  local a, b = MiniAtlasLootCompactDB.favChars["본캐 의문-"].favorites[13258], MiniAtlasLootCompactCharDB.favorites[13258]
  return a.place, a.bossName, b.place, b.bossName end''')(g3['ns'])
check(r3[0] == r3[2] and r3[1] == r3[3] and (r3[0] + r3[1]).isascii(), 'names follow the game language for every character %s' % (r3,))
# Forever 이름: 주이름 + 보조이름. 주이름이 같은 캐릭터도 따로, 주이름만 저장하던 때의 것은 버림
r2 = g['lua'].eval('''function(ns)
  local Fav = ns.Favorites
  local function item() return { [13258] = { tab = "dungeons", key = "x", place = "x" } } end
  MiniAtlasLootCompactDB.favChars = { ["마도사-"] = { name = "마도사", realm = "", favorites = item() }, ["마도사 무명-"] = { name = "마도사 무명", realm = "", class = "MAGE", favorites = item() } }
  GetRealmName = function() return "" end
  UnitName = function() return "마도사", "의문" end
  Fav.Init()
  local db = MiniAtlasLootCompactDB.favChars
  return table.concat(Fav.Chars(), ","), db["마도사-"] == nil, Fav.CharName("마도사 의문-"), Fav.CharName("마도사 무명-") end''')(g['ns'])
check(r2[0] == '마도사 의문-,마도사 무명-' and r2[1] and '마도사 의문' in r2[2] and '마도사 무명' in r2[3], 'first and last name of Forever characters %s' % (r2,))
check(r['list'] == '나-서버,먼캐-딴서버,본캐-서버', 'me first, empty characters left out (%s)' % r['list'])
for k, m in (('store', 'account copy is my own table, broken values dropped'), ('mine', 'the tab opens with this character'), ('menu', 'menu: names, realm, counts'),
    ('noForget', 'only other characters can be removed'), ('toggle', 'button closes the menu'), ('other', 'another character'), ('star', 'star: also mine'),
    ('noPick', 'no option panel for others'), ('copyOpt', 'copy one option'), ('copy', 'copy an item (own table)'), ('again', 'twice: nothing removed'),
    ('all', 'all characters, same lines merged'), ('owners', 'owner names'), ('dropMine', 'removing mine keeps the other'), ('backMine', 'and back'),
    ('ghost', 'only mine: faint'), ('listView', 'list view: owner'), ('sure', 'remove asks first'), ('forget', 'removed, back to mine'),
    ('keepMe', 'cannot remove myself'), ('outside', 'closes on a click outside'), ('reset', 'opens with this character again'), ('noName', 'no character name yet')):
    check(r[k], m)
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
