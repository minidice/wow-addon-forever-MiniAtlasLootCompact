# 아이템 필터 (Filter.lua + Core.lua 필터 버튼·판): 부위/방어구/무기/기타 칸, 전체 체크·해제, 내 직업,
# 망토 예외, 정보 없는 아이템은 보임, 세트 줄, 머리글 정리, 보스 목록·검색 결과 거르기(당겨 채우기), 저장
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

# 시험용 아이템: { equipLoc, classID, subclassID } (GetItemInfoInstant 흉내)
lua.execute('''
__INFO = {
  [101] = { "INVTYPE_HEAD", 4, 4 },        -- 판금 머리
  [102] = { "INVTYPE_CHEST", 4, 1 },       -- 천 가슴
  [103] = { "INVTYPE_CLOAK", 4, 1 },       -- 망토 (천)
  [104] = { "INVTYPE_FINGER", 4, 0 },      -- 반지
  [105] = { "INVTYPE_2HWEAPON", 2, 10 },   -- 지팡이
  [106] = { "INVTYPE_WEAPON", 2, 7 },      -- 한손 도검
  [107] = { "", 0, 0 },                    -- 소비용품
  [108] = { "INVTYPE_SHIELD", 4, 6 },      -- 방패
  [109] = { "INVTYPE_RELIC", 4, 7 },       -- 성서
  [110] = { "INVTYPE_RANGEDRIGHT", 2, 19 },-- 마법봉
}
GetItemInfoInstant = function(id)
  local t = __INFO[id]
  if t then return id, "Type", "Sub", t[1], 134400, t[2], t[3] end
end
''')

r = lua.eval('''function(ns)
  local F, D, L, out = ns.Filter, ns.Data, ns.L, {}
  local function pass(id) return F.Pass({ itemID = id }) end
  local function seen(ids) local t = {} for _, id in ipairs(ids) do t[#t + 1] = pass(id) and "1" or "0" end return table.concat(t) end
  local ALL = { 101, 102, 103, 104, 105, 106, 107, 108, 109, 110 }
  F.Init({})
  out.inactive = not F.IsActive()
  out.allOn = seen(ALL)
  -- 천 끄기: 천 가슴만 빠지고 망토는 남는다
  F.Set("cloth", false)
  out.active = F.IsActive()
  out.noCloth = seen(ALL)
  -- 부위 끄기
  F.Set("head", false)
  out.noHead = seen(ALL)
  -- 전체 해제: 정보 없는 아이템(999)만 보이고 unknown 에 남는다
  F.SetAll(false)
  out.noneKnown = seen(ALL)
  out.unknownShown = pass(999)
  out.unknownMarked = F.unknown[999] == true
  -- 장비 아님 칸
  F.Set("other", true)
  out.otherOnly = seen(ALL)
  out.spellRow = F.Pass({ spellID = 3 })
  -- 전체 체크 = 꺼짐
  F.SetAll(true)
  out.backOff = not F.IsActive()
  -- 내 직업
  F.SetClass("MAGE")
  out.mage = seen(ALL)
  F.SetClass("WARRIOR")
  out.warrior = seen(ALL)
  F.SetClass("PALADIN")
  out.paladin = seen(ALL)
  -- 꺼진 칸만 저장
  local t = {}
  F.Init(t)
  F.Set("plate", false)
  out.saved = t.off and t.off.plate == true and t.off.cloth == nil
  F.Set("plate", true)
  out.savedOn = t.off.plate == nil
  -- 세트 줄: 부위(harness 세트 5 = 52, 54, 56 → 짝수 = 머리) 하나라도 통과하면 보인다
  F.Set("head", false)
  out.setHidden = not F.Pass({ setID = 5, setKey = "s5" })
  F.Set("head", true)
  out.setShown = F.Pass({ setID = 5, setKey = "s5" })
  -- 펼친 세트 부위 줄은 Data.PieceFilter 로 거른다
  F.Set("head", false)
  D.PieceFilter = F.Pass
  out.piecesFiltered = #D.ExpandSets({ { setID = 5, setKey = "s5" } }, { s5 = true })
  D.PieceFilter = nil
  out.piecesAll = #D.ExpandSets({ { setID = 5, setKey = "s5" } }, { s5 = true })
  F.SetAll(true)
  -- 머리글 정리: 비게 된 묶음 머리글은 빠진다
  F.Set("cloth", false)
  local list = {
    { header = true, text = "lead", lead = true },
    { itemID = 102 },
    { header = true, text = "sec", tail = true, section = true },
    { header = true, text = "sub1", tail = true },
    { itemID = 102, tail = true },
    { header = true, text = "sub2", tail = true },
    { itemID = 101, tail = true },
    { header = true, text = "go", go = { key = "x" } },
    { itemID = 102 },
  }
  local res, hidden = F.Apply(list)
  local t2 = {}
  for _, e in ipairs(res) do t2[#t2 + 1] = e.header and e.text or tostring(e.itemID) end
  out.apply = table.concat(t2, ",")
  out.hidden = hidden
  F.SetAll(true)
  -- 문구
  out.labels = (L.FILTER and L.FILTER_ALL and L.FILTER_CLEAR and L.FILTER_CLASS and L.FILTER_HIDDEN and L.FILTER_EMPTY and L.FILTER_ON) and true or false
  local missing = {}
  for _, g in ipairs(F.GROUPS) do
    if not L["FILTER_"..g.key:upper()] then missing[#missing + 1] = g.key end
    for _, k in ipairs(g.keys) do if not F.Label(k) then missing[#missing + 1] = k end end
  end
  out.missing = table.concat(missing, ",")
  -- 표 안 머리글이 맨 위 "전리품"을 밀어내지 않는다
  F.Set("cloth", false)
  local res2 = F.Apply({
    { header = true, text = "lead", lead = true },
    { itemID = 102 },
    { header = true, text = "rare" },
    { itemID = 101 },
    { header = true, text = "sec", tail = true, section = true },
    { itemID = 101, tail = true },
  })
  local t3 = {}
  for _, e in ipairs(res2) do t3[#t3 + 1] = e.header and e.text or tostring(e.itemID) end
  out.apply2 = table.concat(t3, ",")
  F.SetAll(true)
  -- 판에 없는 예전 칸 이름은 버린다
  local old = { off = { fistweapon = true, plate = true } }
  F.Init(old)
  out.stale = old.off.fistweapon == nil and old.off.plate == true
  -- 서버가 없다고 답한 아이템은 다시 묻지 않고 보인다
  F.SetAll(false)
  local asked = 0
  local gi = GetItemInfo
  GetItemInfo = function(id) asked = asked + 1 return gi(id) end
  F.failed[997] = true
  out.failedShown = F.Pass({ itemID = 997 }) and asked == 0 and not F.unknown[997]
  F.failed[997] = nil
  GetItemInfo = gi
  -- 한쪽만 고르기: 전체 해제 후 켠 칸들로
  __INFO[111] = { "INVTYPE_2HWEAPON", 2, 1 } -- 양손 도끼
  local ONE = { 101, 102, 103, 104, 105, 106, 107, 108, 111 }
  local function only(...) F.SetAll(false) for _, k in ipairs({ ... }) do F.Set(k, true) end return seen(ONE) end
  out.one = table.concat({ only("axe2"), only("twohand"), only("head"), only("plate"), only("head", "axe2"), only("finger", "plate"),
    only("head", "shield"), only("onehand", "axe2"), only("twohand", "axe2"), only("head", "cloth") }, " ")
  F.SetAll(true)
  for _, k in ipairs(F.GROUPS[3].keys) do F.Set(k, false) end
  out.noWeapons = seen(ONE)
  F.SetAll(true)
  __INFO[111] = nil
  F.Init(MiniAtlasLootCompactDB.filter) -- 위에서 시험용 표로 바꿨던 저장 위치를 되돌린다
  return out end''')(ns)

# 순서: 101 판금머리 102 천가슴 103 망토 104 반지 105 지팡이 106 한손도검 107 소비 108 방패 111 양손 도끼
want = {'axe2': '000000001', 'twohand': '000010001', 'head': '100000000', 'plate': '100000000', 'head+axe2': '100000001', 'finger+plate': '100100000',
    'head+shield': '100000010', 'onehand+axe2': '000000000', 'twohand+axe2': '000000001', 'head+cloth': '000000000'}
got = dict(zip(want, r['one'].split(' ')))
check(got == want, 'only a type or only a slot is enough %s' % {k: v for k, v in got.items() if v != want[k]})
check(r['noWeapons'] == '111100110', 'all slots on, weapon types off: weapons hidden (%s)' % r['noWeapons'])
# 순서: 101 판금머리 102 천가슴 103 망토 104 반지 105 지팡이 106 한손도검 107 소비 108 방패 109 성서 110 마법봉
check(r['inactive'] and r['allOn'] == '1111111111', 'all on: filter inactive, everything shown (%s)' % r['allOn'])
check(r['active'] and r['noCloth'] == '1011111111', 'cloth off: cloth chest hidden, cloak stays (%s)' % r['noCloth'])
check(r['noHead'] == '0011111111', 'head off: plate head hidden (%s)' % r['noHead'])
check(r['noneKnown'] == '0000000000' and r['unknownShown'] and r['unknownMarked'], 'all off: known items hidden, unknown item shown and marked (%s)' % r['noneKnown'])
check(r['otherOnly'] == '0000001000' and r['spellRow'], 'other only: consumable and craft spell rows (%s)' % r['otherOnly'])
check(r['backOff'], 'select all turns the filter off')
check(r['mage'] == '0111111001', 'mage: no plate, shield, libram, staff/sword/wand ok (%s)' % r['mage'])
check(r['warrior'] == '1111111100', 'warrior: plate and shield, no libram, no wand (%s)' % r['warrior'])
check(r['paladin'] == '1111011110', 'paladin: libram, no staff, no wand (%s)' % r['paladin'])
check(r['saved'] and r['savedOn'], 'only switched-off keys are saved')
check(r['setHidden'] and r['setShown'], 'set row follows its pieces')
check(r['piecesFiltered'] == 1 and r['piecesAll'] == 4, 'expanded set pieces filtered by Data.PieceFilter (%s, %s)' % (r['piecesFiltered'], r['piecesAll']))
check(r['apply'] == 'sec,sub2,101' and r['hidden'] == 3, 'Apply drops emptied headers (%s, hidden %s)' % (r['apply'], r['hidden']))
check(r['apply2'] == 'lead,rare,101,sec,101', 'in-table header keeps the lead header (%s)' % r['apply2'])
check(r['stale'], 'saved keys no longer on the panel are dropped')
check(r['failedShown'], 'items the server rejected are shown without asking again')
check(r['labels'] and r['missing'] == '', 'labels for every group and key (missing: %s)' % r['missing'])

if '--filter-only' in sys.argv:
    print('FAILED: %d' % len(fails) if fails else 'ALL OK')
    sys.exit(1 if fails else 0)

# --- 화면: 필터 버튼, 판, 보스 목록·검색 결과 거르기, 늦게 온 정보 ---
# harness: 실제 아이템 번호는 GetItemInfoInstant 에 없어서 GetItemInfo 로 → 짝수 = 머리(판정됨), 홀수 = 정보 없음(보임)
u = lua.eval('''function(ns)
  local D, L, F, out = ns.Data, ns.L, ns.Filter, {}
  local mf = MiniAtlasLootCompactFrame
  local function vis(f)
    if not f.__shown then return false end
    local p = rawget(f, "__parent")
    while p do if rawget(p, "__hidden") then return false end p = rawget(p, "__parent") end
    return true
  end
  local function count(pred) local n = 0 for _, f in ipairs(__frames) do local d = rawget(f, "data") if d and vis(f) and pred(d) then n = n + 1 end end return n end
  local function evFrame() for _, f in ipairs(__frames) do if f.__scripts.OnEvent and f.__scripts.OnUpdate then return f end end end
  local function filterButton()
    for _, f in ipairs(__frames) do local t = rawget(f, "text") if t and (t.__text == L.FILTER or tostring(t.__text):find("필터 %d")) then return f end end
  end
  local toggles = {}
  for _, f in ipairs(__frames) do if rawget(f, "filterKey") and f.__parent.__parent == mf.c3 then toggles[#toggles + 1] = f end end
  out.toggles = #toggles
  local nkeys = 0
  for _, g in ipairs(F.GROUPS) do nkeys = nkeys + #g.keys end
  out.nkeys = nkeys

  ns.FilterAll(true)
  ns.SelectTab("dungeons")
  -- 짝수(머리)와 홀수 아이템이 다 있는 첫 보스
  local key, idx, even
  for _, d in ipairs(D:BuildContentList()) do
    if not d.header and not key then
      for _, b in ipairs(D:BuildBossList(d.key)) do
        if not b.header and not b.added then
          local items = D:BuildItemList(d.key, b.index) or {}
          local e, o = 0, 0
          for _, it in ipairs(items) do
            if not it.header and it.itemID and not it.setID then
              if it.itemID % 2 == 0 then e = e + 1 else o = o + 1 end
            end
          end
          if e >= 2 and o >= 2 and #items <= 20 then key, idx, even = d.key, b.index, e break end
        end
      end
    end
  end
  out.found = key ~= nil
  ns.SetItemView("list")
  ns.SelectDungeon(key, idx)
  out.title0 = mf.crumb.__text
  out.btn0 = filterButton() and filterButton().text.__text
  out.evenShown0 = count(function(d) return d.itemID and not d.header and d.itemID % 2 == 0 end)

  -- 머리 끄기 → 짝수 아이템이 빠지고 숨긴 수가 제목과 버튼에
  ns.FilterSet("head", false)
  out.title1 = mf.crumb.__text
  out.even = even
  out.btn1 = filterButton() and filterButton().text.__text
  out.evenShown1 = count(function(d) return d.itemID and not d.header and d.itemID % 2 == 0 end)
  out.oddShown1 = count(function(d) return d.itemID and not d.header and d.itemID % 2 == 1 end)
  -- 아이콘 보기: 당겨 채우기 (왼쪽이 비고 오른쪽만 찬 줄이 없다)
  ns.SetItemView("icon")
  local gaps, cells = 0, 0
  for _, f in ipairs(__frames) do
    local Lc, Rc = rawget(f, "L"), rawget(f, "R")
    if Lc and Rc and vis(f) then
      local l, r = rawget(Lc, "data"), rawget(Rc, "data")
      if l and Lc.__shown then cells = cells + 1 end
      if r and Rc.__shown then cells = cells + 1 end
      if not (l and Lc.__shown) and (r and Rc.__shown) then gaps = gaps + 1 end
    end
  end
  out.gaps, out.cells = gaps, cells
  out.evenIcon = count(function(d) return d.itemID and not d.header and d.itemID % 2 == 0 end)
  ns.SetItemView("list")

  -- 판 열기/닫기 (저장), 칸 버튼 모양
  ns.ToggleFilterPanel()
  local panelOpen = MiniAtlasLootCompactDB.filter.open
  local headBtn, onCount = nil, 0
  for _, b in ipairs(toggles) do
    if b.filterKey == "head" then headBtn = b end
    if rawget(b, "on") then onCount = onCount + 1 end
  end
  out.panelOpen = panelOpen
  out.headOff = headBtn and rawget(headBtn, "on") == false
  out.onCount = onCount
  out.saved = MiniAtlasLootCompactDB.filter.off.head == true
  -- 칸 버튼을 누르면 다시 켜진다 → 필터 꺼짐, 원래 화면
  headBtn.__scripts.OnClick(headBtn)
  out.title2 = mf.crumb.__text
  out.btn2 = filterButton() and filterButton().text.__text
  out.evenShown2 = count(function(d) return d.itemID and not d.header and d.itemID % 2 == 0 end)
  ns.ToggleFilterPanel()
  out.panelClosed = MiniAtlasLootCompactDB.filter.open == false

  -- 검색 결과도 거른다: "item" 은 짝수(이름 Item<번호>)만 맞음 → 머리 끄면 전부 빠져서 안내 한 줄
  ns.FilterSet("head", false)
  ns.ItemSearch("item")
  out.searchEmpty = count(function(d) return d.header and d.text == L.FILTER_EMPTY end)
  out.searchTitle = mf.crumb.__text
  ns.CancelItemSearch()

  -- 늦게 온 정보: 홀수 하나를 머리로 알려 주면 0.5초 뒤 다시 걸러서 빠진다
  local odd
  for _, it in ipairs(D:BuildItemList(key, idx)) do if it.itemID and it.itemID % 2 == 1 and not it.header then odd = it.itemID break end end
  out.unknownMarked = F.unknown[odd] == true
  local before = count(function(d) return d.itemID == odd end)
  __INFO[odd] = { "INVTYPE_HEAD", 4, 4 }
  local ev = evFrame()
  ev.__scripts.OnEvent(ev, "GET_ITEM_INFO_RECEIVED", odd, true)
  ev.__scripts.OnUpdate(ev, 0.2)
  local mid = count(function(d) return d.itemID == odd end)
  ev.__scripts.OnUpdate(ev, 0.4)
  out.late = before .. "," .. mid .. "," .. count(function(d) return d.itemID == odd end)
  __INFO[odd] = nil
  -- 실패 응답은 다시 거르지 않는다 (반복해서 묻지 않게)
  local odd2
  for _, it in ipairs(D:BuildItemList(key, idx)) do if it.itemID and it.itemID % 2 == 1 and it.itemID ~= odd and not it.header then odd2 = it.itemID break end end
  ev.__scripts.OnEvent(ev, "GET_ITEM_INFO_RECEIVED", odd2, false)
  out.failedMarked = F.failed[odd2] == true
  local n0 = 0
  local orig = D.BuildFlatGrid
  D.BuildFlatGrid = function(...) n0 = n0 + 1 return orig(...) end
  ev.__scripts.OnUpdate(ev, 0.6)
  D.BuildFlatGrid = orig
  out.noRebuild = n0 == 0
  F.failed[odd2] = nil
  ns.FilterAll(true)
  return out end''')(ns)

check(u['toggles'] == u['nkeys'], 'panel has one button per key (%s / %s)' % (u['toggles'], u['nkeys']))
check(u['found'], 'found a boss with head (even) and unknown (odd) items')
check('숨김' not in u['title0'] and u['btn0'] == '필터' and u['evenShown0'] > 0, 'filter off: no hidden text, plain button, head items shown (%s)' % u['title0'])
check(('필터: %d개 숨김' % u['even']) in u['title1'], 'head off: title shows hidden count %s (%s)' % (u['even'], u['title1']))
check(u['btn1'] == '|cffffd100필터 %d|r' % u['even'], 'head off: button shows the count (%s)' % u['btn1'])
check(u['evenShown1'] == 0 and u['oddShown1'] > 0, 'list view: head items gone, unknown items stay (%s, %s)' % (u['evenShown1'], u['oddShown1']))
check(u['gaps'] == 0 and u['cells'] > 0 and u['evenIcon'] == 0, 'icon view packs remaining items, no gaps (%s cells, %s gaps)' % (u['cells'], u['gaps']))
check(u['panelOpen'] and u['headOff'] and u['onCount'] == u['nkeys'] - 1 and u['saved'], 'panel opens (saved), head button off, others on (%s)' % u['onCount'])
check('숨김' not in u['title2'] and u['btn2'] == '필터' and u['evenShown2'] > 0, 'clicking the head button turns it back on')
check(u['panelClosed'], 'panel closes (saved)')
check(u['searchEmpty'] == 1 and '숨김' in u['searchTitle'], 'search results are filtered too (%s)' % u['searchTitle'])
check(u['failedMarked'] and u['noRebuild'], 'a failed item-info answer does not trigger a rebuild')
check(u['unknownMarked'] and u['late'] == '1,1,0', 'late item info re-filters after 0.5s (%s)' % u['late'])

print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
