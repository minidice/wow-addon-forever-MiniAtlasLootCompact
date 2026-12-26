# 무작위 옵션 고르기 (Favorites.lua 의 RandomPick): 즐겨찾기에 넣으면 뜨는 선택판, 여러 개, 최근, 더 보기, 바깥 누르면 닫힘,
# 즐겨찾기 탭의 이름과 오른쪽 클릭, 저장값 정리, 영어
import os, sys
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0]
fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)
def load(pre):
    g = {'__file__': os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), 'PRE': pre}
    exec(src.replace("ns=lua.table()", "lua.execute(PRE)\nns=lua.table()", 1), g)
    return g
# 게임의 능력치 API: 링크 번호 13015(곰의) 등이 붙으면 값이 늘어난다
g = load('''ITEM_MOD_STRENGTH_SHORT, ITEM_MOD_STAMINA_SHORT, RESISTANCE0_NAME = "힘", "체력", "방어도"
GetItemStats = function(l) local t = { RESISTANCE0_NAME = 207 }
  if l == "item:13258::::::::::::1:13015" then t.ITEM_MOD_STRENGTH_SHORT = 17 t.ITEM_MOD_STAMINA_SHORT = 17 end return t end''')
r = g['lua'].eval('''function(ns)
  local D, L, Fav, P, out = ns.Data, ns.L, ns.Favorites, ns.RandomPick, {}
  local G = 13258
  local function row(id) for _, f in ipairs(__frames) do local d = rawget(f, "data") if d and d.itemID == id and f.__shown and rawget(f, "sub") and (not rawget(f, "row") or f.row.__shown) and not rawget(f, "fav") and (rawget(f, "isCell") == true) == (MiniAtlasLootCompactDB.itemView == "icon") then return f end end end
  local function fav(id) for _, f in ipairs(__frames) do local x = rawget(f, "fav") if x and x.itemID == id and f.__shown then return f end end end
  local function click(f, b) f.__scripts.OnClick(f, b or "LeftButton") end
  local function alt(f) IsAltKeyDown = function() return true end click(f) IsAltKeyDown = function() return false end end
  local function opts(id) local t = {} for _, k in ipairs(P.ALL) do if (Fav.Options(id) or {})[k] then t[#t + 1] = L.RANDOM_OPTS[k][1] end end return table.concat(t, ",") end
  local function favs(id) local t = {} for _, f in ipairs(__frames) do local x = rawget(f, "fav") if x and x.itemID == id and f.__shown then t[#t + 1] = f end end return t end
  local key, boss
  for _, g in ipairs(D:GetSearchIndex().groups) do for _, e in ipairs(g.entries) do if e.itemID == G and not key then key, boss = g.key, g.boss end end end
  ns.SelectDungeon(key, boss)
  -- 다른 아이템: 판 없음
  alt(row(13178))
  out.other = Fav.Has(13178) and P.panel == nil
  alt(row(G))
  local p = P.panel
  out.open = Fav.Has(G) and p ~= nil and p.__shown and Fav.Options(G) == nil and p.any.on == true and #p.recentKeys == 0
  out.bar = p.opt.monkey.text.__text == "원숭이의 |cff666666|||r |cff999999민첩 · 체력|r"
  out.folded = p.opt.monkey.__shown and not p.opt.magic.__shown
  click(p.opt.monkey)
  out.one = opts(G) == "원숭이의" and p.opt.monkey.on and not p.any.on and p.__shown
  click(p.opt.tiger)
  out.two = opts(G) == "원숭이의,호랑이의"
  click(p.opt.tiger)
  out.off = opts(G) == "원숭이의" and not p.opt.tiger.on
  -- 바깥을 누르면 닫히고, 안쪽이면 그대로
  p.IsMouseOver = function() return true end
  p.__scripts.OnEvent(p, "GLOBAL_MOUSE_DOWN")
  out.inside = p.__shown
  p.IsMouseOver = function() return false end
  p.__scripts.OnEvent(p, "GLOBAL_MOUSE_DOWN")
  out.outside = not p.__shown
  -- 다시 누르면 해제: 판은 안 뜬다
  alt(row(G))
  out.removed = not Fav.Has(G) and not p.__shown
  alt(row(G))
  out.recent = p.__shown and Fav.Options(G) == nil and table.concat(p.recentKeys, ",") == "tiger,monkey" and p.recents[2].__shown and not p.recents[3].__shown
  click(p.recents[2])
  out.recentPick = opts(G) == "원숭이의" and p.recents[2].on and p.opt.monkey.on
  -- 즐겨찾기 탭
  ns.SelectTab("favorites")
  out.tabCloses = not p.__shown
  local name = GetItemInfo(G)
  local f = fav(G)
  out.name1 = f.name.__text == "원숭이의 "..name
  click(f, "RightButton")
  out.right = p.__shown
  click(p.more)
  click(p.opt.magic)
  -- 고른 옵션마다 한 줄: 이름, 능력치
  local t = favs(G)
  out.split = #t == 2 and t[1].name.__text == "원숭이의 "..name and t[2].name.__text == "마법의 "..name
  out.noStats = t[1].sub.__text:find("|cff1eff00민첩 · 체력|r", 1, true) == 1
  Fav.SetOption(G, "monkey", false) Fav.SetOption(G, "bear", true)
  t = favs(G)
  out.stats = t[1].sub.__text
  out.statsOk = out.stats:find("|cff1eff00체력 +17 · 힘 +17|r  ", 1, true) == 1
  -- 툴팁은 그 옵션이 붙은 링크로
  local linked
  GameTooltip.SetHyperlink = function(_, l) linked = l end
  t[1].OnEnterExtra(t[1])
  out.tip = linked == "item:13258::::::::::::1:13015"
  -- 한 줄만 Alt+클릭: 그 옵션만 흐려지고, 다시 누르면 되살아난다
  local count = Fav.Count()
  alt(t[1])
  t = favs(G)
  out.dropOne = opts(G) == "마법의" and #t == 2 and t[1].fav.ghost and not t[2].fav.ghost and Fav.Count() == count - 1
  alt(t[1])
  out.backOne = opts(G) == "곰의,마법의" and not favs(G)[1].fav.ghost
  alt(favs(G)[1]) alt(favs(G)[2])
  t = favs(G)
  out.dropAll = not Fav.Has(G) and #t == 2 and t[1].fav.ghost and t[2].fav.ghost
  alt(t[1])
  t = favs(G)
  out.backFirst = opts(G) == "곰의" and #t == 2 and not t[1].fav.ghost and t[2].fav.ghost
  alt(t[2])
  out.backAll = opts(G) == "곰의,마법의"
  p:Hide()
  click(fav(G), "RightButton")
  out.unfold = p.opt.magic.__shown
  click(p.any)
  out.any = Fav.Options(G) == nil and fav(G).name.__text == name.." |cffffffff("..L.RANDOM..")|r"
  p:Hide()
  click(fav(13178), "RightButton")
  out.rightOther = not p.__shown
  -- 해제했다 되살리면 고른 것도 그대로
  Fav.SetOption(G, "bear", true)
  alt(fav(G)) alt(fav(G))
  out.ghost = opts(G) == "곰의"
  -- 저장값: 모르는 열쇠는 버리고 비면 nil
  local s = MiniAtlasLootCompactCharDB.favorites
  s[G].opts = { bear = true, nope = true, monkey = "x" }
  s[G].opts.arcaneRes = true -- 있는 옵션이지만 이 아이템에는 안 붙는다
  s[13178].opts = { nope = true }
  MiniAtlasLootCompactCharDB.recentOpts = { "nope", "owl", "owl" }
  Fav.Init()
  out.clean = opts(G) == "곰의" and s[G].opts.nope == nil and s[G].opts.arcaneRes == nil and s[13178].opts == nil
  P.Open(fav(G), G)
  out.cleanRecent = table.concat(p.recentKeys, ",") == "owl"
  -- 목록의 열쇠마다 이름이 있다
  local n, ok = 0, true
  for _, t in ipairs({ P.MAIN, P.MORE }) do for _, k in ipairs(t) do n = n + 1 ok = ok and L.RANDOM_OPTS[k] ~= nil end end
  for _ in pairs(L.RANDOM_OPTS) do n = n - 1 end
  out.labels = ok and n == 0
  -- 45개 아이템: 묶음이 있고 열쇠마다 이름이 있다. 저항만 붙는 아이템은 처음부터 다 보인다
  local bad, resist = 0, nil
  for id in pairs(D.RANDOM_ITEMS) do
    local c, main = 0, false
    for k in pairs(D.RandomOptions(id)) do c = c + 1 if not L.RANDOM_OPTS[k] then bad = bad + 1 end end
    for _, k in ipairs(P.MAIN) do main = main or D.RandomOptions(id)[k] ~= nil end
    if c == 0 then bad = bad + 1 end
    if not main then resist = id end
  end
  out.tables = bad == 0 and resist ~= nil
  s[resist] = { tab = "dungeons", key = key, place = "x", boss = boss }
  P.Open(fav(G), resist)
  out.resist = p.opt.fireRes.__shown and not p.opt.monkey.__shown and not p.more.__shown
  P.Open(fav(G), G)
  out.onlyReal = p.opt.monkey.__shown and p.more.__shown and not p.opt.fireRes.__shown
  return out end''')(g['ns'])
for k, m in (('other', 'other items: no panel'), ('open', 'panel opens, item already saved, nothing picked'), ('folded', 'common options first'), ('bar', 'bar between name and stats'),
    ('one', 'click saves at once, panel stays'), ('two', 'several options'), ('off', 'click again: off'), ('inside', 'click inside: stays'),
    ('outside', 'click outside: closes'), ('removed', 'Alt+click again removes, no panel'), ('recent', 'recent options'),
    ('recentPick', 'pick a recent one'), ('tabCloses', 'closes on tab change'), ('name1', 'one option: in front of the name'),
    ('right', 'right-click in Favorites'), ('split', 'one row per option'), ('noStats', 'no numbers yet: names of the stats'),
    ('statsOk', 'real stats in the row (%s)' % r['stats']), ('tip', 'tooltip with the option'), ('dropOne', 'Alt+click removes one option'),
    ('backOne', 'and brings it back'), ('dropAll', 'last option: item removed'), ('backFirst', 'bring one back'), ('backAll', 'bring both back'),
    ('tables', 'options of all 45 items'), ('resist', 'resistance-only item: all shown'), ('onlyReal', 'only the options the item can have'), ('unfold', 'unfolded when a rare option is picked'),
    ('any', 'any'), ('rightOther', 'right-click on other items: nothing'), ('ghost', 'kept when removed and added back'),
    ('clean', 'saved values cleaned'), ('cleanRecent', 'recent list cleaned'), ('labels', 'every option has a label')):
    check(r[k], m)
g = load('GetLocale = function() return "enUS" end')
r = g['lua'].eval('''function(ns)
  local P, L, bad = ns.RandomPick, ns.L, 0
  for _, t in ipairs({ P.MAIN, P.MORE }) do for _, k in ipairs(t) do local o = L.RANDOM_OPTS[k] if not o or (o[1]..o[2]):gsub("·", ""):find("[\\128-\\255]") then bad = bad + 1 end end end
  return P.ItemName("Slaghide Gauntlets", "monkey"), bad end''')(g['ns'])
check(r[0] == 'Slaghide Gauntlets of the Monkey' and r[1] == 0, 'English %s' % (r,))
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
