# 세트 부위 줄, 도안/제작 주문의 결과물 줄, 왼쪽 검색의 보스 줄, 아이템 이름 검색 확인
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local D, L, out = ns.Data, ns.L, {}
  local mf = _G.MiniAtlasLootCompactFrame
  -- 부모까지 다 보이는 프레임만 (harness 는 부모를 숨겨도 자식 __shown 이 남는다)
  local function vis(f)
    if not f.__shown then return false end
    local p = rawget(f, "__parent")
    while p do if rawget(p, "__hidden") then return false end p = rawget(p, "__parent") end
    return true
  end
  local function shown(pred) local t = {} for _, f in ipairs(__frames) do if f.data and pred(f.data) and vis(f) then t[#t + 1] = f end end return t end
  local function evFrame() for _, f in ipairs(__frames) do if f.__scripts.OnEvent and f.__scripts.OnUpdate then return f end end end

  -- 1) 펼친 세트의 부위 줄은 세트 줄([+])이 아니라 아이템으로 그린다
  ns.SelectTab("collections")
  ns.SelectDungeon("ZGSetsForever", 1)
  local set
  for _, it in ipairs(D:BuildItemList("ZGSetsForever", 1)) do if it.setID then set = it.setID break end end
  ns.ToggleSet(set)
  local pieces = shown(function(d) return d.piece and d.ofSet == set end)
  out.pieceCount = #pieces
  out.pieceName = pieces[1] and pieces[1].name.__text
  out.pieceIsSet = false
  for _, f in ipairs(pieces) do if f.data.setID or (f.name.__text or ""):find("[+]", 1, true) then out.pieceIsSet = true end end
  ns.SetItemView("list")
  local lp = shown(function(d) return d.piece and d.ofSet == set end)
  out.pieceNameList = lp[1] and lp[1].name.__text
  ns.SetItemView("icon")
  ns.ToggleSet(set)

  -- 2) 제작 주문: 주문 줄 아래에 만들어지는 아이템 줄 (그 줄은 일반 아이템이라 Shift+클릭 = 아이템 링크)
  ns.SelectTab("crafting")
  local items = D:BuildItemList("AlchemyForever", 1)
  local spell
  for _, it in ipairs(items) do if it.spellID and it.made then spell = it break end end
  local ex = D.ExpandSets(items, {})
  local childAfter
  for i, e in ipairs(ex) do if e == spell then childAfter = ex[i + 1] end end
  out.madeChild = childAfter and childAfter.itemID == spell.made and childAfter.madeBy == spell.spellID and childAfter.piece and not childAfter.spellID or false
  out.gridHasChild = false
  for _, g in ipairs(D.BuildItemGrid(items)) do
    for _, c in ipairs({ g.left or false, g.right or false }) do if c and c.madeBy == spell.spellID then out.gridHasChild = true end end
  end
  ns.SelectDungeon("AlchemyForever", 1)
  local mc = shown(function(d) return d.madeBy == spell.spellID end)[1]
  out.madeShownName = mc and mc.name.__text
  local sc = shown(function(d) return d.spellID == spell.spellID end)[1]
  out.spellShownName = sc and sc.name.__text
  -- 도안 아이템 (원본 Recipe 표): 아래 줄에 결과물
  ns.SelectTab("dungeons")
  local key, boss, recipeItem = "ShadowfangKeepForever", nil, nil
  for _, b in ipairs(D:BuildBossList(key)) do
    if not b.header and not recipeItem then
      for _, it in ipairs(D:BuildItemList(key, b.index) or {}) do if it.itemID and not it.spellID then boss, recipeItem = b.index, it.itemID break end end
    end
  end
  AtlasLoot.Data.Recipe = { GetRecipeData = function(id) if id == recipeItem then return { 3, 100, 7001 } end end }
  local made
  for _, it in ipairs(D:BuildItemList(key, boss)) do if it.itemID == recipeItem then made = it.made end end
  AtlasLoot.Data.Recipe = nil
  out.recipeMade, out.recipeExpect = made, 14002

  -- 3) 왼쪽 검색: 보스 이름이 맞으면 던전 아래에 보스 줄, 누르면 그 보스
  local dk, bi, bname
  for _, d in ipairs(D:BuildContentList()) do
    if not d.header and not dk then
      for _, b in ipairs(D:BuildBossList(d.key)) do
        if not b.header and b.index > 1 and not b.kr:find(d.kr, 1, true) and not d.kr:find(b.kr, 1, true) then dk, bi, bname = d.key, b.index, b.kr break end
      end
    end
  end
  out.bossQuery = bname
  local sb = mf.searchBox
  sb.__text = bname sb.__scripts.OnTextChanged(sb)
  local subs = shown(function(d) return d.sub and d.key == dk and d.bossIndex == bi end)
  out.subShown = #subs
  out.subText = subs[1] and subs[1].name.__text
  if subs[1] then subs[1].__scripts.OnClick(subs[1]) end
  out.subPicked = MiniAtlasLootCompactDB.lastDungeon == dk and MiniAtlasLootCompactDB.lastBoss == bi
  sb.__text = "" sb.__scripts.OnTextChanged(sb)
  out.subGone = #shown(function(d) return d.sub == true end)

  -- 4) 아이템 이름 검색 (harness: 짝수 ID 만 이름 "Item<ID>" 이 있고, 홀수는 서버 답을 기다리는 중)
  ns.SelectDungeon("ShadowfangKeepForever", 1)
  local target
  for _, it in ipairs(D:BuildItemList("ShadowfangKeepForever", 1)) do if it.itemID and it.itemID % 2 == 0 and not it.spellID then target = it.itemID break end end
  local q = "Item"..target
  local ib = mf.itemBox
  ib.__text = q
  ns.ItemSearch(q)
  out.searching = ns.IsItemSearching()
  local found = shown(function(d) return d.itemID == target and not d.piece end)
  local heads = shown(function(d) return d.header and d.go end)
  out.foundShown, out.headShown = #found, #heads
  out.headText = heads[1] and heads[1].data.text
  out.crumb = mf.crumb.__text
  out.diffHidden = #shown(function(d) return false end) == 0
  local diffShown = 0
  for _, f in ipairs(__frames) do if f.__shown and f.diff then diffShown = diffShown + 1 end end
  out.diffShown = diffShown
  out.selHidden = true
  -- 여러 아이템이 맞으면 모든 결과 이름에 검색어가 들어 있다
  local bad
  for _, f in ipairs(shown(function(d) return d.itemID and not d.header and not d.piece end)) do
    if not (f.name.__text or ""):lower():find(q:lower(), 1, true) then bad = tostring(f.name.__text).." spell="..tostring(f.data.spellID).." item="..tostring(f.data.itemID).." made="..tostring(f.data.made) end
  end
  out.badResult = bad
  -- 늦게 온 이름: 홀수 ID 는 기다리는 중 → 이름이 오면 0.5초 안에 다시 찾는다
  local odd
  for _, it in ipairs(D:BuildItemList("ShadowfangKeepForever", 1)) do if it.itemID and it.itemID % 2 == 1 then odd = it.itemID break end end
  ns.ItemSearch("late"..odd)
  out.lateBefore = #shown(function(d) return d.itemID == odd end)
  out.waiting = mf.crumb.__text
  __LATE[odd] = "Late"..odd
  local ev = evFrame()
  ev.__scripts.OnEvent(ev, "GET_ITEM_INFO_RECEIVED", odd, true)
  ev.__scripts.OnUpdate(ev, 0.6)
  out.lateAfter = #shown(function(d) return d.itemID == odd end)
  -- 한국어 클라이언트는 아이템 이름도 한글이라 영어 안내가 없다, 한 글자는 "두 글자 이상"
  ns.ItemSearch("없는아이템")
  out.krHint = #shown(function(d) return d.header and d.text == L.SEARCH_EN end)
  ns.ItemSearch("i")
  out.shortHint = #shown(function(d) return d.header and d.text == L.SEARCH_SHORT end)
  -- 머리글을 누르면 그 던전/보스로 가고 검색은 닫힌다
  ns.ItemSearch(q)
  local h = shown(function(d) return d.header and d.go end)[1]
  local go = h and h.data.go
  if h then h.__scripts.OnClick(h) end
  out.goClosed = not ns.IsItemSearching() and ib.__text == ""
  out.goPicked = go and MiniAtlasLootCompactDB.lastDungeon == go.key and MiniAtlasLootCompactDB.lastBoss == go.boss
  -- 왼쪽 칸을 직접 누르면 검색은 닫힌다
  ib.__text = q ns.ItemSearch(q)
  local drow = shown(function(d) return d.key and not d.header and not d.sub end)[1]
  drow.__scripts.OnClick(drow)
  out.clickClosed = not ns.IsItemSearching() and ib.__text == ""
  -- 탭을 바꿔도 검색어가 남아 있으면 그 탭에서 다시 찾는다. 세트 부위 이름으로도 찾는다
  local piece = set * 10 + 2
  ib.__text = "Item"..piece
  ns.ItemSearch(ib.__text)
  ns.SelectTab("collections")
  out.tabKeeps = ns.IsItemSearching()
  out.pieceFound = #shown(function(d) return d.itemID == piece and d.inSet == set end)
  -- 검색 중 세트 펼치기는 보던 목록의 펼침과 따로
  ns.ItemSearch("Set"..set)
  ns.ToggleSet(set)
  out.searchSetOpen = #shown(function(d) return d.piece and d.ofSet == set end)
  ns.CancelItemSearch()
  out.afterCancelOpen = #shown(function(d) return d.piece and d.ofSet == set end)
  -- 제작 주문 이름으로 찾기
  ns.SelectTab("crafting")
  ns.ItemSearch("Spell"..spell.spellID)
  out.spellFound = #shown(function(d) return d.spellID == spell.spellID end)
  out.spellChildFound = #shown(function(d) return d.madeBy == spell.spellID end)
  ns.CancelItemSearch()

  -- 검토에서 나온 것들
  -- a) 아이콘 보기: 하위 줄은 제 칸 아래에만 (왼쪽 칸에 하위 줄이 없으면 오른쪽 것을 왼쪽으로 당기지 않는다)
  local g = D.BuildItemGrid({ { itemID = 2, index = 1 }, { spellID = 5, itemID = 10, made = 10, index = 16 } })
  out.childColumn = g[2] and g[2].pieces and g[2].left == nil and g[2].right and g[2].right.madeBy == 5 or false
  -- b) 결과 머리글은 그 아이템이 있는 난이도로 연다 (PvP: 호드 줄에만 있는 아이템)
  ns.SelectTab("pvp")
  local horde, onlyH, hKey, hBoss
  for _, c in ipairs(D:BuildContentList()) do if c.key and not onlyH then
    for _, b in ipairs(D:BuildBossList(c.key)) do if not b.header and not onlyH then
      local h
      for _, df in ipairs(D:GetDifficulties(c.key, b.index)) do if df.uname == "horde" then h = df.id end end
      if h then
        local inA = {}
        for _, it in ipairs(D:BuildItemList(c.key, b.index, nil, D:DefaultDifficulty(c.key, b.index)) or {}) do if it.itemID then inA[it.itemID] = true end end
        for _, it in ipairs(D:BuildItemList(c.key, b.index, nil, h) or {}) do
          if it.itemID and not it.spellID and it.itemID % 2 == 0 and not inA[it.itemID] and not onlyH then onlyH, horde, hKey, hBoss = it.itemID, h, c.key, b.index end
        end
      end
    end end
  end end
  out.onlyH = onlyH
  if onlyH then
    ib.__text = "Item"..onlyH
    ns.ItemSearch(ib.__text)
    local hh
    for _, f in ipairs(shown(function(d) return d.header and d.go and d.go.key == hKey and d.go.boss == hBoss end)) do hh = hh or f end
    out.goDiff = hh and hh.data.go.diff
    out.goText = hh and hh.data.text
    if hh then hh.__scripts.OnClick(hh) end
    out.goShowsItem = #shown(function(d) return d.itemID == onlyH and not d.piece end)
  end
  out.horde = horde
  -- c) 모듈을 못 불러온 탭에서 찾아도 빈 목록을 저장하지 않는다
  ns.SelectTab("factions") -- 모듈을 불러온다
  D:ForgetIncompleteIndex()
  local saved = AtlasLoot.ItemDB.Storage["AtlasLootContinued_Factions"]
  AtlasLoot.ItemDB.Storage["AtlasLootContinued_Factions"] = nil
  local empty = D:GetSearchIndex()
  AtlasLoot.ItemDB.Storage["AtlasLootContinued_Factions"] = saved
  out.notLoadedEmpty = #empty.groups == 0
  out.loadedAfter = #D:GetSearchIndex().groups
  return out end''')(ns)

check(r['pieceCount'] > 0 and not r['pieceIsSet'], 'set pieces draw as items, not as "[+]" set rows (%s rows)' % r['pieceCount'])
check((r['pieceName'] or '').startswith('Item') and (r['pieceNameList'] or '').startswith('Item'), 'piece shows its item name in both views (%s / %s)' % (r['pieceName'], r['pieceNameList']))
check(r['madeChild'], 'crafting spell gets a crafted-item line right below it')
check(r['gridHasChild'], 'icon view also has the crafted-item line')
check((r['madeShownName'] or '').startswith('Item') and (r['spellShownName'] or '').startswith('Spell'), 'spell line shows the spell, child shows the item (%s / %s)' % (r['spellShownName'], r['madeShownName']))
check(r['recipeMade'] == r['recipeExpect'], 'recipe item gets its crafted item from the Recipe table (%s)' % r['recipeMade'])
check(r['subShown'] == 1 and r['subText'] and r['subText'].endswith(r['bossQuery']), 'left search shows the matching boss under its dungeon (%s)' % r['subText'])
check(r['subPicked'], 'clicking the boss line opens that dungeon and boss')
check(r['subGone'] == 0, 'boss lines go away when the search is cleared')
check(r['searching'] and r['foundShown'] >= 1 and r['headShown'] >= 1, 'item search shows the item under a "dungeon > boss" line (%s)' % r['headText'])
check(r['badResult'] is None, 'every result contains the query (%s)' % r['badResult'])
check(('item%s' % '') in (r['crumb'] or '').lower(), 'title shows the item search (%s)' % r['crumb'])
check(r['diffShown'] == 0, 'difficulty buttons hide during item search')
check(r['lateBefore'] == 0 and r['lateAfter'] == 1, 'item whose name arrives later shows up after a re-search (%s -> %s)' % (r['lateBefore'], r['lateAfter']))
check(r['waiting'] and '아이템 정보 받는 중' in r['waiting'], 'title line says names are still loading (%s)' % r['waiting'])
check(r['krHint'] == 0 and r['shortHint'] >= 1, 'Korean client: no English-name hint (names are Korean), one letter asks for more')
check(r['goClosed'] and r['goPicked'], 'clicking a result line goes there and closes the search')
check(r['clickClosed'], 'picking a left-column entry closes the search')
check(r['tabKeeps'] and r['pieceFound'] >= 1, 'switching tabs re-runs the search there; set pieces are found by name (%s)' % r['pieceFound'])
check(r['searchSetOpen'] > 0 and r['afterCancelOpen'] == 0, 'opening a set in results does not open it in the normal view')
check(r['spellFound'] >= 1 and r['spellChildFound'] >= 1, 'spell name search finds the recipe and its crafted item')
check(r['childColumn'], 'icon view keeps a crafted-item line under its own column')
check(r['onlyH'] and r['goDiff'] == r['horde'] and r['goShowsItem'] >= 1, 'result line opens the difficulty that has the item (item %s: %s, %s)' % (r['onlyH'], r['goDiff'], r['goText']))
check(r['notLoadedEmpty'] and r['loadedAfter'] > 0, 'searching an unloaded tab does not cache an empty index (%s groups later)' % r['loadedAfter'])
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
