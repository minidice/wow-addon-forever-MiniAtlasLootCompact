# 즐겨찾기 (Favorites.lua): Alt+클릭 등록/해제, 별, 출처, 던전별 카드 탭, 이동, 흐린 줄, 저장값 맞추기
import os, sys
HEAD = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0]
exec(HEAD)

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

lua.execute('''
__alt, __shift, __ctrl, __links, __said = false, false, false, {}, {}
IsAltKeyDown = function() return __alt end
IsShiftKeyDown = function() return __shift end
IsControlKeyDown = function() return __ctrl end
HandleModifiedItemClick = function(link) __links[#__links + 1] = link end
print = function(s) __said[#__said + 1] = tostring(s) end
function __click(row, mod, button)
  __alt, __shift, __ctrl = mod == "alt", mod == "shift", mod == "ctrl"
  row.__scripts.OnClick(row, button or "LeftButton")
  __alt, __shift, __ctrl = false, false, false
end
function __cell(match) -- 화면에 보이는 아이콘 칸
  for _, f in ipairs(__frames) do
    local d = rawget(f, "data")
    if rawget(f, "isCell") and f.__shown and f.row.__shown and d and match(d) then return f end
  end
end
function __line(match) -- 목록 보기 줄
  for _, f in ipairs(__frames) do
    local d = rawget(f, "data")
    if rawget(f, "favButton") and f.__shown and d and match(d) then return f end
  end
end
function __favRow(id)
  for _, f in ipairs(__frames) do
    if rawget(f, "fav") and f.__shown and f.fav.itemID == id then return f end
  end
end
function __find(ns, test) -- 던전 탭에서 조건에 맞는 첫 (칸, 보스, 줄)
  for _, d in ipairs(ns.Data:BuildContentList()) do if not d.header and not d.shared then
    for _, b in ipairs(ns.Data:BuildBossList(d.key)) do if not b.header then
      for _, e in ipairs(ns.Data:BuildItemList(d.key, b.index, b.npcID, ns.Data:DefaultDifficulty(d.key, b.index)) or {}) do
        if test(e, b, d) then return d, b, e end
      end
    end end
  end end
end
''')

r = lua.eval('''function(ns)
  local F, D, L, out = ns.Favorites, ns.Data, ns.L, {}
  local f = MiniAtlasLootCompactFrame
  local function plain(e) return e.itemID and not e.spellID and not e.made and not e.header and not e.setID and not D.IsToken(e) and e.itemID % 2 == 0 end
  for _, x in ipairs(__frames) do if rawget(x, "rowHeight") then x.__h = 6000 end end -- 줄이 다 보이게
  ns.SetItemView("icon")

  -- 1) 아이콘 보기
  local d, b, e = __find(ns, function(e, b, d) return plain(e) and not b.extra and not b.added and e.index <= 10 end)
  ns.SelectDungeon(d.key, b.index)
  local id = e.itemID
  local cell = __cell(function(x) return x.itemID == id end)
  __click(cell, "alt")
  out.added = F.Has(id) and F.Count() == 1
  out.saved = MiniAtlasLootCompactCharDB.favorites[id] ~= nil
  local s = MiniAtlasLootCompactCharDB.favorites[id]
  out.place = s.tab == "dungeons" and s.key == d.key and s.place == d.kr and s.boss == b.index and s.bossEn == b.en and s.bossName == b.kr
  out.star = cell.favStar.__shown == true
  __click(cell, "alt")
  out.removed = not F.Has(id) and F.Count() == 0 and cell.favStar.__shown == false
  __click(cell, "shift") __click(cell, "ctrl")
  out.mods = #__links == 2 and F.Count() == 0
  __click(cell, "alt", "RightButton")
  out.right = F.Count() == 0

  -- 2) 목록 보기: 줄과 별 버튼
  ns.SetItemView("list")
  local line = __line(function(x) return x.itemID == id end)
  __click(line, "alt")
  out.listAdd = F.Has(id) and line.favButton.__shown and line.favButton.star.__alpha == 1
  line.favButton.__scripts.OnClick(line.favButton, "LeftButton")
  out.listStar = not F.Has(id) and line.favButton.star.__alpha < 1 -- 마우스가 아직 위에 있어 흐리게
  line.favButton.__scripts.OnLeave(line.favButton)
  out.listStar = out.listStar and line.favButton.star.__alpha == 0
  line.__scripts.OnEnter(line)
  out.hover = line.favButton.star.__alpha
  line.__scripts.OnLeave(line)
  out.hoverOff = line.favButton.star.__alpha
  ns.SetItemView("icon")

  -- 3) 검색 결과: 가까운 머리글이 출처
  ns.SelectDungeon("BlackrockDepthsForever")
  ns.ItemSearch("item"..id)
  cell = __cell(function(x) return x.itemID == id end)
  __click(cell, "alt")
  s = MiniAtlasLootCompactCharDB.favorites[id]
  out.search = s ~= nil and s.key ~= "BlackrockDepthsForever" and s.boss ~= nil
  -- 그 출처에 정말 있다
  local there = false
  if s then
    for _, x in ipairs(D:BuildItemList(s.key, s.boss, nil, s.diff or D:DefaultDifficulty(s.key, s.boss)) or {}) do if x.itemID == id then there = true end end
  end
  out.searchPlace = there
  if s then __click(cell, "alt") end
  ns.CancelItemSearch()

  -- 4) 토큰: 등록되고 펼쳐지지 않는다
  local td, tb, te = __find(ns, function(e) return e.itemID and not e.spellID and D.IsToken(e) and e.itemID % 2 == 0 end)
  ns.SelectDungeon(td.key, tb.index)
  cell = __cell(function(x) return x.itemID == te.itemID and not x.piece end)
  __click(cell, "alt")
  out.token = F.Has(te.itemID) and __cell(function(x) return x.piece end) == nil
  __click(cell, "alt")

  -- 5) 전문기술: 도안은 만들어지는 아이템, 아이템 없는 주문은 안내만
  ns.SelectTab("crafting")
  local got, none
  for _, c in ipairs(D:BuildContentList()) do if not c.header then
    for _, bb in ipairs(D:BuildBossList(c.key)) do if not bb.header then
      for _, x in ipairs(D:BuildItemList(c.key, bb.index, nil, D:DefaultDifficulty(c.key, bb.index)) or {}) do
        if x.spellID and x.itemID and not got then got = { c, bb, x } end
        if x.spellID and not x.itemID and not none then none = { c, bb, x } end
      end
    end end
  end end
  ns.SelectDungeon(got[1].key, got[2].index)
  __click(__cell(function(x) return x.spellID == got[3].spellID end), "alt")
  s = MiniAtlasLootCompactCharDB.favorites[got[3].itemID]
  out.spell = s ~= nil and s.tab == "crafting" and s.place == got[1].kr
  ns.SelectDungeon(none[1].key, none[2].index)
  local n, said = F.Count(), #__said
  __click(__cell(function(x) return x.spellID == none[3].spellID end), "alt")
  out.noItem = F.Count() == n and __said[#__said] ~= nil and #__said == said + 1 and __said[#__said]:find(L.FAV_NO_ITEM, 1, true) ~= nil

  -- 6) 세트 줄은 안 되고 펼친 부위는 된다
  ns.SelectTab("collections")
  local set
  for _, c in ipairs(D:BuildContentList()) do if not c.header and not set then
    for _, bb in ipairs(D:BuildBossList(c.key)) do if not bb.header and not set then
      for _, x in ipairs(D:BuildItemList(c.key, bb.index, nil, D:DefaultDifficulty(c.key, bb.index)) or {}) do
        if x.setID and not set then set = { c, bb, x } end
      end
    end end
  end end
  ns.SelectDungeon(set[1].key, set[2].index)
  n = F.Count()
  __click(__cell(function(x) return x.setKey == set[3].setKey end), "alt")
  out.setRow = F.Count() == n and __cell(function(x) return x.piece end) == nil
  ns.ToggleSet(set[3].setKey)
  local piece = __cell(function(x) return x.piece end)
  __click(piece, "alt")
  out.setPiece = F.Has(piece.data.itemID)
  out.pieceID = piece.data.itemID
  F.Toggle(out.pieceID) F.Toggle(got[3].itemID)
  out.empty = F.Count() == 0

  -- 7) 여러 보스: 같은 던전의 보스 둘 이상이 주는 아이템
  ns.SelectTab("dungeons")
  local many, single
  for _, c in ipairs(D:BuildContentList()) do if not c.header and not c.shared then
    local at = {}
    for _, bb in ipairs(D:BuildBossList(c.key)) do if not bb.header and not bb.extra and not bb.added then
      local inBoss = {}
      for _, x in ipairs(D:BuildItemList(c.key, bb.index, bb.npcID, D:DefaultDifficulty(c.key, bb.index)) or {}) do
        if x.itemID and not x.spellID and not x.tail and not x.lead and not inBoss[x.itemID] then
          inBoss[x.itemID] = true
          at[x.itemID] = (at[x.itemID] or 0) + 1
          if at[x.itemID] == 2 and not many then many = { c, bb, x } end
        end
      end
    end end
  end end
  out.hasMany = many ~= nil
  if many then
    F.Toggle(many[3].itemID, { tab = "dungeons", key = many[1].key, boss = many[2].index })
    out.many = MiniAtlasLootCompactCharDB.favorites[many[3].itemID].many == true
    F.Toggle(many[3].itemID)
  end
  F.Toggle(270227, { tab = "dungeons", key = "TheHallOfThanes", boss = 1 }, 12.5)
  s = MiniAtlasLootCompactCharDB.favorites[270227]
  F.Toggle(270228, { tab = "dungeons", key = "TheHallOfThanes", boss = 1 }, 7)
  local function shape() local t = {} for _, x in ipairs(F.Cards()[1].lines) do t[#t + 1] = x.header and ("["..x.text.."]") or x.itemID end return table.concat(t, " ") end
  out.lines, out.wantLines = shape(), "["..s.bossName.."] 270227 270228" -- 270227 은 이름을 아직 몰라 앞에
  s.many = true
  out.linesMany, out.wantMany = shape(), "["..s.bossName.."] 270228 ["..L.FAV_MANY.."] 270227"
  s.many = nil
  ns.SelectTab("favorites")
  local fr = __favRow(270228)
  out.sub = fr.sub.__text
  out.bossRow = 0
  for _, x in ipairs(__frames) do local i = rawget(x, "info") if i and i.header and x.__shown then out.bossRow = out.bossRow + 1 out.arrow = x.arrow.__shown x.__scripts.OnClick(x) break end end
  out.bossGo = MiniAtlasLootCompactDB.tab == "dungeons" and MiniAtlasLootCompactDB.lastDungeon == "TheHallOfThanes" and MiniAtlasLootCompactDB.lastBoss == 1
  F.Toggle(270228)

  -- 8) 보스 번호가 밀린 저장값: 이름으로 다시 찾는다 / npcID / 못 찾음
  local bl = D:BuildBossList("BlackrockDepthsForever")
  out.byName = F.FindBoss(bl, { boss = 1, bossEn = bl[3].en }) == bl[3]
  local npc for _, x in ipairs(bl) do if type(x.npcID) == "number" then npc = x end end
  out.byNpc = F.FindBoss(bl, { boss = 1, bossEn = "gone", npcID = npc.npcID }) == npc
  out.byNone = F.FindBoss(bl, { boss = 1, bossEn = "gone" }) == nil
  s.boss, s.place, s.placeOrder = 99, "old", 999
  ns.SelectTab("dungeons")
  out.sync = s.boss == 1 and s.place ~= "old" and s.placeOrder ~= 999
  F.Toggle(270227)
  return out end''')(ns)
check(r['added'] and r['saved'], 'icon view: Alt+click adds the item, saved per character')
check(r['place'], 'saved with its tab, dungeon, boss and their names')
check(r['star'] and r['removed'], 'star on the icon; Alt+click again removes it')
check(r['mods'], 'Shift and Ctrl click still link / preview')
check(r['right'], 'Alt+right click does nothing')
check(r['listAdd'] and r['listStar'], 'list view: Alt+click and the star button')
check(r['hover'] is not None and 0 < r['hover'] < 1 and r['hoverOff'] == 0, 'list view: faint star while the mouse is over the row (%s)' % r['hover'])
check(r['search'] and r['searchPlace'], 'search result: the place is the header above it')
check(r['token'], 'tier token / book: added, not unfolded')
check(r['spell'], 'recipe: the crafted item is added')
check(r['noItem'], 'recipe without an item: only a chat line')
check(r['setRow'] and r['setPiece'], 'set row is not added, an unfolded piece is')
check(r['empty'], 'Toggle without a place removes')
check(r['hasMany'] and r['many'], 'two bosses of one dungeon: "many"')
check(r['lines'] == r['wantLines'] and r['linesMany'] == r['wantMany'], 'boss title above its items, several bosses last (%s | %s)' % (r['lines'], r['linesMany']))
check('머리' in r['sub'] and '드랍 7%' in r['sub'], 'second line: slot, type and rate as in the loot column (%s)' % r['sub'])
check(r['bossRow'] == 1 and r['bossGo'] and r['arrow'], 'boss title has an arrow; click it: that boss')
check(r['byName'] and r['byNpc'] and r['byNone'], 'boss found again by name, then npc id')
check(r['sync'], 'opening a tab refreshes stored names, order and boss number')

c = lua.eval('''function(ns)
  local F, D, L, out = ns.Favorites, ns.Data, ns.L, {}
  local f = MiniAtlasLootCompactFrame
  -- 열 수, 배치
  out.cols = F.Columns(700)..F.Columns(760)..F.Columns(1040)..F.Columns(1400)..F.Columns(3000)
  local it = function(n) return { height = 32 + n * 34 } end
  local pos = F.Arrange({ it(5), it(1), it(1), it(1) }, 2)
  out.arrange = pos[1].col..pos[2].col..pos[3].col..pos[4].col
  out.stack = pos[3].y > pos[2].y and pos[3].y >= pos[2].y + pos[2].h

  -- 목록 순서의 셋째, 첫째 던전 + 평판 칸 하나
  local list = {}
  for _, d in ipairs(D:BuildContentList()) do if not d.header then list[#list + 1] = d end end
  local function pick(d, last)
    local r
    for _, b in ipairs(D:BuildBossList(d.key)) do if not b.header and not b.extra and not b.added then
      for _, e in ipairs(D:BuildItemList(d.key, b.index, b.npcID, D:DefaultDifficulty(d.key, b.index)) or {}) do
        if e.itemID and not e.spellID and e.itemID % 2 == 0 and not F.Has(e.itemID) then
          r = { itemID = e.itemID, place = { tab = "dungeons", key = d.key, boss = b.index, diff = D:DefaultDifficulty(d.key, b.index) }, boss = b, d = d }
          if not last then return r end
        end
      end
    end end
    return r
  end
  local a3, a1 = pick(list[3], true), pick(list[1])
  F.Toggle(a3.itemID, a3.place)
  local b3 = pick(list[3])
  F.Toggle(b3.itemID, b3.place)
  F.Toggle(a1.itemID, a1.place)
  ns.SelectTab("factions")
  local fd for _, d in ipairs(D:BuildContentList()) do if not d.header then fd = d break end end
  F.Toggle(4000, { tab = "factions", key = fd.key, boss = 1 })
  ns.SelectTab("favorites")
  local cards = F.Cards()
  out.cards = #cards == 3 and cards[1].place == list[1].kr and cards[2].place == list[3].kr and cards[3].place == fd.kr
  out.bossOrder = cards[2].items[1].itemID == b3.itemID and cards[2].items[2].itemID == a3.itemID
  local function hidden() return not (f.c1.__shown ~= false and not f.c1.__hidden) and f.c2.__hidden and f.c3.__hidden and f.split1.__hidden and f.split2.__hidden and f.searchBox.__hidden and f.itemBox.__hidden end
  out.hidden = hidden() and f.favorites.__shown
  out.title = f.crumb.__text
  out.tabSaved = MiniAtlasLootCompactDB.tab
  -- 밖에서(퀘스트 플러그인) 칸을 다시 띄워도 숨긴다
  f.c2:Show() f.c3:Show()
  out.stay = hidden()
  -- 배치 다시, 필터, 전투 끝: 제목은 그대로
  ns.ApplyLayout() ns.FilterAll(false) ns.FilterAll(true) ns.EndItemSearch()
  out.titleStay = f.crumb.__text == out.title and hidden()

  -- 해제하면 흐리게, 다시 누르면 되살아남
  local row = __favRow(a1.itemID)
  __click(row, "alt")
  row = __favRow(a1.itemID)
  out.ghost = not F.Has(a1.itemID) and row ~= nil and row.__alpha < 1 and MiniAtlasLootCompactCharDB.favorites[a1.itemID] == nil
  __click(row, "alt")
  row = __favRow(a1.itemID)
  out.revive = F.Has(a1.itemID) and row.__alpha == 1 and MiniAtlasLootCompactCharDB.favorites[a1.itemID].key == list[1].key
  __click(row, "alt")
  -- 흐린 줄을 눌러 이동해도 된다. 탭을 떠나면 사라짐
  ns.SelectTab("pvp")
  out.back = f.favorites.__hidden and not f.c1.__hidden and not f.c2.__hidden and not f.c3.__hidden and not f.split1.__hidden and not f.itemBox.__hidden
  ns.SelectTab("favorites")
  out.ghostGone = __favRow(a1.itemID) == nil and #F.Cards() == 2

  -- Shift = 링크
  local links = #__links
  __click(__favRow(a3.itemID), "shift")
  out.link = #__links == links + 1 and D.tab.key ~= "dungeons"
  -- 이동: 아이템 → 그 보스
  __click(__favRow(a3.itemID))
  out.stayed = MiniAtlasLootCompactDB.tab == "favorites"
  F.Open(MiniAtlasLootCompactCharDB.favorites[a3.itemID], true)
  out.go = MiniAtlasLootCompactDB.tab == "dungeons" and MiniAtlasLootCompactDB.lastDungeon == list[3].key and MiniAtlasLootCompactDB.lastBoss == a3.place.boss
  out.goShown = not f.c2.__hidden and f.favorites.__hidden
  -- 카드 제목 → 그 던전
  ns.SelectDungeon(list[1].key)
  ns.SelectTab("favorites")
  F.Open(MiniAtlasLootCompactCharDB.favorites[a3.itemID], false)
  out.goCard = MiniAtlasLootCompactDB.lastDungeon == list[3].key
  -- 번호가 밀린 저장값도 그 보스로
  local s = MiniAtlasLootCompactCharDB.favorites[a3.itemID]
  s.boss = 77
  F.Open(s, true)
  out.goMoved = MiniAtlasLootCompactDB.lastBoss == a3.place.boss
  -- 사라진 칸: 즐겨찾기에 남고 안내
  MiniAtlasLootCompactCharDB.favorites[5000] = { tab = "dungeons", key = "GoneDungeon", place = "없어진 던전", boss = 1 }
  ns.SelectTab("favorites")
  local said = #__said
  F.Open(MiniAtlasLootCompactCharDB.favorites[5000], true)
  out.gone = MiniAtlasLootCompactDB.tab == "favorites" and #__said == said + 1 and __favRow(5000) ~= nil

  -- 이름이 아직 없는 아이템: 불러오는 중 + 출처. 이름이 오면 다시 그린다
  MiniAtlasLootCompactCharDB.favorites[5001] = { tab = "dungeons", key = "GoneDungeon", place = "없어진 던전", boss = 1, bossName = "보스" }
  F.Refresh()
  row = __favRow(5001)
  out.loading = row.name.__text == L.LOADING
  __LATE[5001] = "늦은 이름"
  for _, fr in ipairs(__frames) do
    if fr.__scripts.OnEvent and fr.__scripts.OnUpdate and rawget(fr, "__parent") == f then
      fr.__scripts.OnEvent(fr, "GET_ITEM_INFO_RECEIVED", 5001, true) fr.__scripts.OnUpdate(fr, 0.1)
    end
  end
  out.late = __favRow(5001).name.__text == "늦은 이름"

  -- 스크롤: 길어졌다가 줄어들면 범위 안으로
  for i = 1, 60 do MiniAtlasLootCompactCharDB.favorites[6000 + i * 2] = { tab = "dungeons", key = "Many", place = "긴 던전", boss = 1 } end
  F.Refresh()
  F.ScrollBy(100000)
  out.scrolled = F.offset > 0
  for i = 1, 60 do MiniAtlasLootCompactCharDB.favorites[6000 + i * 2] = nil end
  F.Refresh()
  F.ScrollBy(0)
  out.clamped = F.offset == F.maxOffset

  -- 다섯 탭일 때 저장한 작은 창: 여섯 탭이 들어가게 넓힌다. 저장값은 그대로
  local last for _, fr in ipairs(__frames) do if rawget(fr, "tabKey") then last = fr end end
  local db, sw = MiniAtlasLootCompactDB, nil
  rawset(f, "GetLeft", function() return 0 end)
  rawset(last, "GetRight", function() return 560 end)
  rawset(f, "SetSize", function(_, w) sw = w end)
  db.size = { 640, 600 } ns.ApplyLayout()
  out.widened = sw == ns.MinWidth() and sw > 640 and db.size[1] == 640
  db.size = { 1200, 600 } ns.ApplyLayout()
  out.widened = out.widened and sw == 1200
  db.size = nil rawset(f, "GetLeft", nil) rawset(last, "GetRight", nil) rawset(f, "SetSize", nil)
  ns.ApplyLayout()

  -- 창을 닫았다 열어도 이 탭
  ns.Toggle(false) ns.Toggle(true)
  out.reopen = f.favorites.__shown and hidden()

  -- 비었을 때
  for id in pairs(MiniAtlasLootCompactCharDB.favorites) do MiniAtlasLootCompactCharDB.favorites[id] = nil end
  F.Refresh()
  out.emptyText = f.favorites.empty.__shown and f.favorites.empty.__text == L.FAV_EMPTY
  -- 깨진 저장값
  MiniAtlasLootCompactCharDB = { favorites = { [10] = "x", foo = {}, [12] = {}, [14] = { tab = "nope", key = "k", place = "p" } } }
  F.Init()
  local ok, err = pcall(F.Refresh)
  out.broken = ok and F.Count() == 1 or tostring(err)
  local ok2 = pcall(F.Open, MiniAtlasLootCompactCharDB.favorites[14], true)
  out.badTab = ok2 and MiniAtlasLootCompactDB.tab == "favorites"
  MiniAtlasLootCompactCharDB = "bad" F.Init() out.badDB = F.Count() == 0
  return out end''')(ns)
check(c['cols'] == '22344', '2 to 4 columns by window width (%s)' % c['cols'])
check(c['arrange'] == '1222' and c['stack'], 'next card goes to the shortest column (%s)' % c['arrange'])
check(c['cards'], 'cards: tab order, then list order')
check(c['bossOrder'], 'items in a card: boss order')
check(c['hidden'], 'favorites tab hides the three columns, splitters and search boxes')
check('4' in c['title'] and c['tabSaved'] == 'favorites', 'title shows the count, tab is remembered (%s)' % c['title'])
check(c['stay'], 'columns shown from outside (Quest Plugin) stay hidden')
check(c['titleStay'], 'layout, filter and search events do not change this tab')
check(c['ghost'] and c['revive'], 'removed row stays faint and comes back')
check(c['back'] and c['ghostGone'], 'other tab shows the columns again; faint rows are gone')
check(c['link'], 'Shift+click links without moving')
check(c['stayed'], 'a plain click on an item does nothing')
check(c['go'] and c['goShown'], 'Open: its dungeon and boss')
check(c['goCard'], 'click the card title: its dungeon')
check(c['goMoved'], 'moved boss number: still the right boss')
check(c['gone'], 'missing dungeon: stay here with a chat line')
check(c['loading'] and c['late'], 'unknown item: name filled in later')
check(c['scrolled'] and c['clamped'], 'scroll stays in range when the list gets shorter')
check(c['widened'], 'a saved small window grows to fit the sixth tab')
check(c['reopen'], 'reopening the window comes back to this tab')
check(c['emptyText'], 'empty tab tells how to add')
check(c['broken'] is True and c['badTab'] and c['badDB'], 'broken saved values are dropped (%s)' % c['broken'])

# 필터: 던전 화면과 같은 칸 + 출처, 따로 저장
q = lua.eval('''function(ns)
  local F, D, L, out = ns.Favorites, ns.Data, ns.L, {}
  local f = MiniAtlasLootCompactFrame
  MiniAtlasLootCompactCharDB = {} F.Init()
  GetItemInfoInstant = function(id)
    if id == 100 then return id, "", "", "INVTYPE_HEAD", 1, 4, 4 end
    if id == 102 then return id, "", "", "INVTYPE_WAIST", 1, 4, 1 end
    return id, "", "", "", 1, 0, 0
  end
  ns.SelectTab("dungeons")
  local raid, dungeon, h
  for _, d in ipairs(D:BuildContentList()) do
    if d.header then h = d.en elseif h == "Raids" then raid = raid or d elseif h == "Dungeons" then dungeon = dungeon or d end
  end
  F.Toggle(100, { tab = "dungeons", key = dungeon.key, boss = 1 })
  F.Toggle(102, { tab = "dungeons", key = raid.key, boss = 1 })
  local s = MiniAtlasLootCompactCharDB.favorites
  s[104] = { tab = "crafting", key = "x", place = "x", boss = 1 }
  s[106] = { tab = "factions", key = "x", place = "x", boss = 1 }
  s[108] = { tab = "pvp", key = "x", place = "x", boss = 1 }
  s[110] = { tab = "collections", key = "x", place = "x", boss = 1 }
  ns.SelectTab("favorites")
  local function seen() local t = {} for _, id in ipairs({ 100, 102, 104, 106, 108, 110 }) do t[#t + 1] = __favRow(id) and "1" or "0" end return table.concat(t) end
  local function press(key) for _, b in ipairs(__frames) do if rawget(b, "filterKey") == key and b.__parent.__parent == f.favorites then b.__scripts.OnClick(b) end end end
  out.all = seen()
  local t = {}
  for _, k in ipairs({ "dungeons", "raids", "crafting", "factions", "pvp", "collections" }) do press(k) t[#t + 1] = seen() press(k) end
  out.src = table.concat(t, " ")
  press("raids")
  out.title = f.crumb.__text
  out.btn = f.favorites.filterButton.text.__text
  press("raids") press("head")
  out.head = seen()
  out.separate = not ns.Filter.IsActive() and ns.Filter.IsOn("head")
  F.FilterAll(false)
  out.none = seen()
  out.empty = f.favorites.empty.__shown and f.favorites.empty.__text == L.FILTER_EMPTY
  F.FilterAll(true)
  out.back = seen()
  UnitClass = function() return "", "MAGE" end
  press("pvp") F.FilterMyClass()
  out.mage = seen()
  F.FilterAll(true)
  -- 던전 화면 필터는 여기에 영향이 없다
  ns.FilterSet("head", false) F.Refresh()
  out.other = seen() ns.FilterSet("head", true)
  -- 판 열기/닫기, 저장
  local fb = f.favorites.filterButton
  fb.__scripts.OnClick(fb)
  out.open = f.favorites.filterPanel.__shown and MiniAtlasLootCompactCharDB.favFilter.open
  fb.__scripts.OnClick(fb)
  out.closed = not f.favorites.filterPanel.__shown and MiniAtlasLootCompactCharDB.favFilter.open == false
  press("pvp") F.Init()
  out.kept = not F.FilterIsOn("pvp") and F.FilterIsOn("raids")
  MiniAtlasLootCompactCharDB.favFilter = { off = { old = true }, src = { old = true } } F.Init()
  out.clean = not F.FilterActive()
  GetItemInfoInstant = nil UnitClass = nil
  return out end''')(ns)
check(q['all'] == '111111', 'filter off: everything')
check(q['src'] == '011111 101111 110111 111011 111101 111110', 'each source toggle hides its own (%s)' % q['src'])
check('필터: 1개 숨김' in q['title'] and '필터 1' in q['btn'], 'title and button tell how many are hidden')
check(q['head'] == '011111' and q['separate'], 'slot toggle works; the loot filter is not touched')
check(q['none'] == '000000' and q['empty'] and q['back'] == '111111', 'clear all / select all')
check(q['mage'] == '011101', 'my class keeps the chosen sources (%s)' % q['mage'])
check(q['other'] == '111111', 'the loot filter does not hide favorites')
check(q['open'] and q['closed'] and q['kept'] and q['clean'], 'panel and choices are saved; unknown keys dropped')

# 공용 도안, 카드 접기
k = lua.eval('''function(ns)
  local F, D, L, out = ns.Favorites, ns.Data, ns.L, {}
  local f = MiniAtlasLootCompactFrame
  MiniAtlasLootCompactCharDB = {} F.Init()
  -- 여러 던전 / 한 던전 / 특정 몹만 떨구는 도안
  local many, one, mob
  for m, rows in pairs(ns.RECIPE_ZONES) do for _, r in ipairs(rows) do
    local n = ns.RecipeCommon(r[1])
    if n and n > 1 and not many then many = r[1] end
    if r[4] and not n and not mob then mob = r[1] end
  end end
  -- 한 던전에서만 나오는 공용 도안은 지금 데이터에 없어서 흉내
  one = 500
  local real = ns.RecipeCommon
  ns.RecipeCommon = function(id) if id == one then return 1, "A", 1 end return real(id) end
  out.found = many ~= nil and mob ~= nil
  local function fav(key, name) return { tab = "dungeons", key = key, place = key, placeOrder = 5, boss = 1, bossEn = name, bossName = name, bossOrder = 1, rate = 9 } end
  local s = MiniAtlasLootCompactCharDB.favorites
  s[many], s[one], s[mob] = fav("A", "코브란"), fav("A", "코브란"), fav("A", "코브란")
  s[400] = { tab = "factions", key = "A", place = "평판", boss = 1 }
  local function shape(c) local t = {} for _, x in ipairs(c.lines) do t[#t + 1] = x.header and ("["..x.text.."]") or tostring(x.itemID) end return table.concat(t, " ") end
  local cards = F.Cards()
  out.order = #cards == 3 and cards[1].place == "A" and cards[2].place == L.DUNGEON_RECIPES and cards[3].place == "평판"
  local _, places = ns.RecipeCommon(many)
  out.dungeon = shape(cards[1]) == "[코브란] "..mob.." ["..L.DUNGEON_RECIPES.."] "..one
  out.common = shape(cards[2]) == "["..places.."] "..many and places:find(", ", 1, true) ~= nil
  out.places = places
  -- 보기 전환: 높이, 던전 화면과 따로
  ns.SelectTab("favorites")
  out.noArrow = false
  for _, x in ipairs(__frames) do local i = rawget(x, "info") if i and i.header and x.__shown and i.text == places then out.noArrow = not x.arrow.__shown end end
  local h1, lootView = F.Cards()[1].height, MiniAtlasLootCompactDB.itemView
  local function view(m) for _, b in ipairs(f.favorites.viewButtons) do if b.favView == m then b.__scripts.OnClick(b) end end end
  view("list")
  out.list = h1 - F.Cards()[1].height == 2 * (34 - 18) and __favRow(one).listView == true and MiniAtlasLootCompactDB.favView == "list" and MiniAtlasLootCompactDB.itemView == lootView
  view("icon")
  out.icon = F.Cards()[1].height == h1 and __favRow(one).listView == false
  -- 전문기술 탭에서 등록했으면 그 탭 카드에
  s[many].tab = "crafting"
  out.crafting = true
  for _, c in ipairs(F.Cards()) do if c.common then out.crafting = false end end
  s[many].tab = "dungeons"
  -- 접기
  ns.SelectTab("favorites")
  local function head(place) for _, c in ipairs(__frames) do local i = rawget(c, "__parent") and rawget(c.__parent, "head") == c and rawget(c.__parent, "info") if i and c.__parent.__shown and i.place == place then return c end end end
  local h = head("A")
  out.rowBefore = __favRow(one) ~= nil
  h.__scripts.OnClick(h, "LeftButton")
  out.folded = __favRow(one) == nil and __favRow(many) ~= nil and h.text.__text:find("[+]", 1, true) ~= nil and h.text.__text:find("2", 1, true) ~= nil
  out.height = F.Cards()[1].height
  F.Init() F.Refresh()
  out.kept = __favRow(one) == nil
  h = head("A") h.__scripts.OnClick(h, "LeftButton")
  out.unfolded = __favRow(one) ~= nil and next(MiniAtlasLootCompactCharDB.favClosed) == nil
  -- 접은 카드에 새로 넣으면 펼친다
  ns.SelectTab("dungeons")
  local d for _, x in ipairs(D:BuildContentList()) do if not x.header then d = x break end end
  MiniAtlasLootCompactCharDB.favClosed["dungeons:"..d.key] = true
  F.Toggle(402, { tab = "dungeons", key = d.key, boss = 1 })
  out.reopen = MiniAtlasLootCompactCharDB.favClosed["dungeons:"..d.key] == nil
  -- 제목 오른쪽 클릭 = 그 던전
  ns.SelectTab("favorites")
  h = head(d.kr) h.__scripts.OnClick(h, "RightButton")
  out.go = MiniAtlasLootCompactDB.tab == "dungeons" and MiniAtlasLootCompactDB.lastDungeon == d.key
  return out end''')(ns)
check(k['found'], 'recipes of several dungeons and of one mob exist')
check(k['order'] and k['common'], 'recipe shared by dungeons: its own card, after the dungeons (%s)' % k['places'])
check(k['dungeon'], 'recipe of one dungeon: under the shared title, not the boss; mob recipe stays with its source')
check(k['noArrow'], 'shared recipes: no arrow, nowhere single to go')
check(k['list'] and k['icon'], 'list view: one-line rows, remembered apart from the loot column')
check(k['crafting'], 'added from the Crafting tab: stays in that card')
check(k['rowBefore'] and k['folded'] and k['height'] == 32, 'click a card title folds it, with the count')
check(k['kept'] and k['unfolded'], 'folded cards are saved; click again unfolds')
check(k['reopen'], 'a new item unfolds its card')
check(k['go'], 'right-click a card title: that dungeon')

# 모듈을 불러오는 사이 탭을 바꾸면: 늦게 온 콜백이 화면을 바꾸지 않고, 예약한 이동은 버린다
exec(HEAD.replace("ns=lua.table()", "ns=lua.table()\nlua.execute('__late={} __wait=false')", 1))
a = lua.eval('''function(ns)
  local out, F, f = {}, ns.Favorites, MiniAtlasLootCompactFrame
  local load = AtlasLoot.Loader.LoadModule
  local late = {}
  AtlasLoot.Loader.LoadModule = function(self, name, cb) late[#late + 1] = function() load(self, name, cb) end return "InCombatX" end
  local realLoad = ns.Data.Load
  ns.Data.Load = function(self, cb) late[#late + 1] = function() realLoad(self, cb) end end
  local function flush() AtlasLoot.Loader.LoadModule = load local t = late late = {} for _, fn in ipairs(t) do fn() end end
  ns.SelectTab("factions")
  ns.SelectTab("favorites")
  local title = f.crumb.__text
  flush()
  out.title = f.crumb.__text == title and f.c1.__hidden and MiniAtlasLootCompactDB.tab == "favorites"
  local ran = false
  ns.SelectTab("pvp", function() ran = true end)
  ns.SelectTab("dungeons")
  flush()
  out.dropped = not ran
  ns.SelectTab("collections", function() ran = true end)
  flush()
  out.after = ran
  return out end''')(ns)
check(a['title'], 'module loaded late: favorites tab is not overwritten')
check(a['dropped'] and a['after'], 'a planned move is dropped when another tab is chosen')

# 영어 화면
exec(HEAD.replace("ns=lua.table()", "lua.execute('GetLocale=function() return \"enUS\" end')\nns=lua.table()", 1))
e = lua.eval('''function(ns)
  local out, L = {}, ns.L
  ns.Favorites.Toggle(270227, { tab = "dungeons", key = "TheHallOfThanes", boss = 1 }, 12.5)
  ns.SelectTab("favorites")
  local t = { ns.Favorites.Cards()[1].lines[1].text, MiniAtlasLootCompactFrame.crumb.__text }
  for k, v in pairs(L) do if type(k) == "string" and (k:find("^FAV") or k == "TAB_FAVORITES" or k == "FILTER_SOURCE" or k == "HELP_FAV") then t[#t + 1] = type(v) == "table" and v.dungeons..v.raids or v end end
  return table.concat(t, "\\n") end''')(ns)
check(not any('\uac00' <= ch <= '\ud7a3' for ch in e) and 'Favorites' in e and 'Raids' in e, 'English client: no Korean')

print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
