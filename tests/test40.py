# 필터의 능력치 · 저항 · 착용 레벨 조건 (Filter.lua, 판의 [능력치 · 레벨] 장): 모두 포함 / 하나 이상, 장비만, 무작위 옵션,
# 늦게 온 아이템 정보, 티어 토큰, 저장한 필터, 즐겨찾기 필터와 따로, 영어 문구
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

lua.execute('''
-- { equipLoc, classID, subclassID, 착용 레벨, 능력치 }
__INFO = {
  [101] = { "INVTYPE_HEAD", 4, 4, 30, { ITEM_MOD_STRENGTH_SHORT = 12, ITEM_MOD_STAMINA_SHORT = 5, RESISTANCE0_NAME = 300 } },
  [102] = { "INVTYPE_CHEST", 4, 1, 40, { ITEM_MOD_INTELLECT_SHORT = 9, ITEM_MOD_SPELL_HEALING_DONE_SHORT = 30 } },
  [103] = { "INVTYPE_CHEST", 4, 1, 40, { ITEM_MOD_SPELL_POWER_SHORT = 20 } },
  [104] = { "INVTYPE_FINGER", 4, 0, 50, { ITEM_MOD_STRENGTH_SHORT = 4, ITEM_MOD_SPELL_HEALING_DONE_SHORT = 11, RESISTANCE5_NAME = 10 } },
  [105] = { "INVTYPE_2HWEAPON", 2, 1, 55, { ITEM_MOD_HIT_MELEE_RATING_SHORT = 1, ITEM_MOD_CRIT_MELEE_RATING_SHORT = 1, ITEM_MOD_ATTACK_POWER_SHORT = 20, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 50 } },
  [106] = { "INVTYPE_SHIELD", 4, 6, 0, { ITEM_MOD_CRIT_TAKEN_RATING_SHORT = 5, ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = 4, ITEM_MOD_BLOCK_RATING_SHORT = 2 } },
  [107] = { "", 0, 0, 30, {} },
  [108] = { "INVTYPE_NECK", 4, 0, 60, { ITEM_MOD_POWER_REGEN0_SHORT = 5, ITEM_MOD_HEALTH_REGEN_SHORT = 3, ITEM_MOD_DODGE_RATING_SHORT = 1, ITEM_MOD_PARRY_RATING_SHORT = 1, ITEM_MOD_AGILITY_SHORT = -3 } },
  [109] = { "INVTYPE_HEAD", 4, 4, 30, { ITEM_MOD_STRENGTH_SHORT = 1 } }, -- 이름이 안 온 아이템
  [862] = { "INVTYPE_FINGER", 4, 0, 40, {} }, -- 무작위 옵션 (Data.RANDOM_ITEMS)
}
for id in pairs(__INFO) do if id ~= 109 then __LATE[id] = "Item"..id end end -- harness: 이름이 온 아이템 (Core 는 harness 의 GetItemInfo 를 쓴다)
GetItemInfoInstant = function(id) local t = __INFO[id] if t then return id, "T", "S", t[1], 134400, t[2], t[3] end end
local old = GetItemInfo
GetItemInfo = function(id)
  local t = __INFO[id]
  if not t then return old(id) end
  if not __LATE[id] then return nil end -- 아직 안 온 정보
  return "Item"..id, "|Hitem:"..id.."|h", 3, 40, t[4], "T", "S", 1, t[1], 134400
end
-- 무작위 옵션 링크: 곰의(bear) = 힘 + 체력, 독수리의(eagle) = 지능 + 체력
GetItemStats = function(link)
  local id, bonus = link:match("^item:(%d+)::::::::::::1:(%d+)$")
  if id then
    for k, v in pairs(__NS.Data.RandomOptions(tonumber(id))) do
      if v == tonumber(bonus) then
        if k == "eagle" then return { ITEM_MOD_INTELLECT_SHORT = 10, ITEM_MOD_STAMINA_SHORT = 10 } end
        if k == "spirit" then return { ITEM_MOD_SPIRIT_SHORT = 10 } end
      end
    end
    return {}
  end
  local t = __INFO[tonumber(link:match("^item:(%d+)$"))]
  return t and t[5]
end
''')
lua.globals().__NS = ns

r = lua.eval('''function(ns)
  local F, D, L, out = ns.Filter, ns.Data, ns.L, {}
  local ALL = { 101, 102, 103, 104, 105, 106, 107, 108 }
  local function seen() local t = {} for _, id in ipairs(ALL) do t[#t + 1] = F.Pass({ itemID = id }) and "1" or "0" end return table.concat(t) end
  local function only(any, ...) F.Reset() F.SetAny(any) for _, k in ipairs({ ... }) do F.SetStat(k, true) end return seen() end
  F.Init({})
  out.none = seen()
  out.str = only(false, "str")
  out.active, out.count = F.IsActive(), F.DetailCount()
  out.both = only(false, "str", "heal")
  out.any = only(true, "str", "heal")
  out.spell = only(false, "spell")
  out.shadow = only(false, "shadow")
  out.melee = only(false, "hit", "crit", "ap")
  out.tank = only(false, "def", "block")
  out.crit = only(false, "crit")
  out.neck = only(false, "mp5", "hp5", "dodge", "parry")
  out.agi = only(false, "agi")
  -- 종류 칸과 같이: 힘이 있는 판금만
  only(false, "str")
  F.SetAll(false) F.Set("plate", true)
  out.plateStr = seen()
  -- 전체 체크는 장비 칸만, 초기화는 전부
  F.SetAll(true)
  out.stillStat = F.IsActive()
  F.Reset()
  out.reset = not F.IsActive() and seen()
  -- 착용 레벨 (없는 장비는 1)
  F.SetLevel(40, 55) out.level = seen()
  F.SetLevel(nil, 30) out.levelMax = seen()
  F.Reset()
  -- 능력치 조건이 있으면 도안 · 제작 주문(만드는 아이템이 장비가 아님)은 숨긴다
  only(false, "str")
  out.spellRow = F.Pass({ spellID = 3 })
  out.craft = F.Pass({ spellID = 4, itemID = 101, made = 101 })
  -- 무작위 옵션 장비: 옵션 하나가 다 맞아야 한다 (지능 + 체력 = 독수리의, 지능 + 정신력은 없음)
  local function ring() return F.Pass({ itemID = 862 }) end
  only(false, "int", "sta") out.random = ring()
  only(false, "int", "spi") out.randomNot = not ring()
  only(true, "str", "spi") out.randomAny = ring()
  -- 티어 토큰: 바꿔 받는 부위 하나라도 맞으면. 재료(part)는 안 본다
  local isToken, pieces = D.IsToken, D.TokenPieces
  D.IsToken = function(e) return e.itemID == 107 end
  D.TokenPieces = function() return { { itemID = 102 }, { itemID = 101, part = true } } end
  only(false, "heal") out.token = F.Pass({ itemID = 107 })
  only(false, "str") out.tokenPart = not F.Pass({ itemID = 107 })
  D.IsToken, D.TokenPieces = isToken, pieces
  -- 이름이 아직 안 온 아이템은 숨기고 pending 에
  out.late = not F.Pass({ itemID = 109 }) and F.pending[109] == true
  F.pending[109] = nil
  -- 모르는 칸 이름은 버린다
  local t = { stats = { str = true, zzz = true }, lo = "x" }
  F.Init(t)
  out.clean = t.stats.str and t.stats.zzz == nil and t.lo == nil
  -- 저장한 필터: 이름, 같은 것은 한 번, 다시 쓰기
  local list = {}
  F.Reset() F.SetStat("str", true) F.SetStat("heal", true) F.SetLevel(30, 40)
  F.Save(list, "DRUID") F.Save(list, "DRUID")
  out.saved1, out.nsaved = list[1].name, #list
  F.SetAny(true) F.SetLevel(nil, nil) F.SetClass("DRUID")
  F.Save(list, "DRUID")
  out.saved2 = list[2].name
  F.Reset() F.SetAll(false) F.Set("plate", true) F.Save(list, "DRUID")
  out.saved3 = list[3].name
  F.Reset() F.Set("cloth", false) F.Save(list, "DRUID") F.Set("mail", false) F.Save(list, "DRUID")
  out.saved45 = list[4].name..","..list[5].name
  F.Use(list[1])
  out.used = F.Same(list[1]) and F.IsStat("heal") and select(2, F.Level()) == 40 and not F.IsAny()
  F.SetStat("heal", false)
  out.copied = list[1].stats.heal == true
  F.Reset()
  local missing = {}
  for _, g in ipairs(F.STATS) do
    if not L["FILTER_"..g.key:upper()] then missing[#missing + 1] = g.key end
    for _, k in ipairs(g.keys) do if not L.FILTER_STATS[k] then missing[#missing + 1] = k end end
  end
  out.missing = table.concat(missing, ",")
  F.Init(MiniAtlasLootCompactDB.filter)
  return out end''')(ns)

# 순서: 101 판금머리(힘) 102 천(지능 치유) 103 천(주문력) 104 반지(힘 치유 암흑저항) 105 도끼(적중 치명타 전투력) 106 방패 107 소비 108 목걸이
check(r['none'] == '11111111', 'no conditions: everything shown')
check(r['str'] == '10010000' and r['active'] and r['count'] == 1, 'strength: only gear with strength (%s)' % r['str'])
check(r['both'] == '00010000', 'match all: strength and healing (%s)' % r['both'])
check(r['any'] == '11110000', 'match any: strength or healing, spell power heals too (%s)' % r['any'])
check(r['spell'] == '00100000', 'spell damage: not healing-only gear (%s)' % r['spell'])
check(r['shadow'] == '00010000' and r['melee'] == '00001000' and r['tank'] == '00000100' and r['neck'] == '00000001', 'resist, hit/crit/ap, defense/block, regen/dodge/parry (%s %s %s %s)' % (r['shadow'], r['melee'], r['tank'], r['neck']))
check(r['crit'] == '00001000' and r['agi'] == '00000000', 'crit taken is not crit, negative stats do not count (%s %s)' % (r['crit'], r['agi']))
check(r['plateStr'] == '10000000', 'type and stat together (%s)' % r['plateStr'])
check(r['stillStat'] and r['reset'] == '11111111', 'select all keeps the stats, reset clears everything')
check(r['level'] == '01111000' and r['levelMax'] == '10000100', 'required level range, gear only, no requirement = 1 (%s %s)' % (r['level'], r['levelMax']))
check(r['spellRow'] is False and r['craft'], 'stat condition: non-gear crafts hidden, crafted gear by its stats')
check(r['random'] and r['randomNot'] and r['randomAny'], 'random-stat gear passes when one of its options fits')
check(r['token'] and r['tokenPart'], 'tokens follow the gear they turn into')
check(r['late'], 'items without data wait, hidden')
check(r['clean'], 'bad saved values are dropped')
check(r['saved1'] == '힘+치유력 · 30-40' and r['nsaved'] == 1, 'saved filter name, same filter once (%s, %s)' % (r['saved1'], r['nsaved']))
check(r['saved2'] == '내 직업 · 힘/치유력' and r['saved3'] == '판금' and r['saved45'] == '장비,장비 2', 'names: my class, a type, otherwise Gear (%s | %s | %s)' % (r['saved2'], r['saved3'], r['saved45']))
check(r['used'] and r['copied'], 'using a saved filter copies it')
check(r['missing'] == '', 'labels for every stat (%s)' % r['missing'])

# --- 화면: 판의 장, 버튼, 레벨 칸, 저장 줄, "전체" 목록 거르기, 늦게 온 정보 ---
u = lua.eval('''function(ns)
  local F, D, L, out = ns.Filter, ns.Data, ns.L, {}
  local mf, db = MiniAtlasLootCompactFrame, MiniAtlasLootCompactDB
  local panel
  for _, f in ipairs(__frames) do if rawget(f, "detail") then panel = f end end
  local d = panel.detail
  local function stat(k) for _, b in ipairs(d.stats) do if b.statKey == k then return b end end end
  local function gear(k) for _, f in ipairs(__frames) do if rawget(f, "filterKey") == k and f.__parent == panel then return f end end end
  local function itemList() for _, f in ipairs(__frames) do if f.__parent == mf.c3 and rawget(f, "rowHeight") == 16 then return f end end end
  local function ids() local t = {} for _, e in ipairs(itemList().data) do if e.itemID then t[#t + 1] = e.itemID end end return t end
  local ev
  for _, f in ipairs(__frames) do if f.__scripts.OnEvent and f.__scripts.OnUpdate then ev = f break end end
  ns.FilterReset()
  ns.SelectTab("dungeons")
  ns.SetItemView("list")
  ns.SelectDungeon("TheDeadminesForever")
  ns.ToggleFilterPanel(true)
  out.gearPage = gear("head").__shown and not stat("str").__shown
  d.stat.__scripts.OnClick(d.stat)
  out.statPage = not gear("head").__shown and stat("str").__shown and d.lo.__shown and db.filter.page == "stat"
  out.hint = d.hint.f.__shown and not d.saveButton.__shown
  -- 죽음의 폐광의 짝수 아이템 둘에 힘을 준다 (harness 는 짝수만 이름이 있다)
  local a, b, odd
  for _, id in ipairs(ids()) do
    if id % 2 == 0 and not __INFO[id] and not (D.RecipeMade(id)) then
      if not a then a = id elseif not b and id ~= a then b = id end
    elseif id % 2 == 1 and not odd then odd = id end
  end
  __LATE[a], __LATE[b] = "Item"..a, "Item"..b
  __INFO[a] = { "INVTYPE_HEAD", 4, 4, 20, { ITEM_MOD_STRENGTH_SHORT = 5 } }
  __INFO[b] = { "INVTYPE_HEAD", 4, 4, 20, { ITEM_MOD_STRENGTH_SHORT = 5, ITEM_MOD_STAMINA_SHORT = 5 } }
  stat("str").__scripts.OnClick(stat("str"))
  out.found = #ids() == 2 and ids()[1] == a and ids()[2] == b
  out.heads = 0
  for _, e in ipairs(itemList().data) do if e.top then out.heads = out.heads + 1 end end
  out.title = mf.crumb.__text
  out.on = rawget(stat("str"), "on") and d.all.on and not d.any.on
  out.pageText = d.stat.text.__text
  out.save = d.saveButton.__shown and not d.hint.f.__shown
  stat("sta").__scripts.OnClick(stat("sta"))
  out.both = #ids()
  d.any.__scripts.OnClick(d.any)
  out.any = #ids()
  d.all.__scripts.OnClick(d.all)
  -- 레벨 칸: 사람이 고치면 바로
  d.lo:SetText("30") d.lo.__scripts.OnTextChanged(d.lo, true)
  out.level = #ids() == 0 and db.filter.lo == 30
  d.lo:SetText("") d.lo.__scripts.OnTextChanged(d.lo, true)
  out.levelOff = #ids() == 1 and db.filter.lo == nil
  -- 저장, 초기화, 다시 쓰기, 지우기
  d.saveButton.__scripts.OnClick(d.saveButton)
  local setButton = d.sets[1].f
  out.savedText, out.savedOn = setButton.text.__text, setButton.__shown and setButton.on and not d.saveButton.__shown
  ns.FilterReset()
  out.resetAll = not F.IsActive() and #ids() > 2 and not rawget(stat("str"), "on")
  setButton.__scripts.OnClick(setButton, "LeftButton")
  out.reuse = F.IsStat("sta") and #ids() == 1
  setButton.__scripts.OnClick(setButton, "RightButton")
  out.dropped = #db.filterSets == 0 and not setButton.__shown

  -- 늦게 온 정보: 홀수 아이템(이름 없음)이 힘 장비였다
  ns.FilterStat("sta", false)
  out.waitTitle = mf.crumb.__text
  __INFO[odd] = { "INVTYPE_HEAD", 4, 4, 20, { ITEM_MOD_STRENGTH_SHORT = 5 } }
  local before = #ids()
  __LATE[odd] = "Item"..odd
  ev.__scripts.OnEvent(ev, "GET_ITEM_INFO_RECEIVED", odd, true)
  ev.__scripts.OnUpdate(ev, 0.6)
  out.lateShown = before == 2 and #ids() == 3
  -- 다 받는 중이면 빈 목록 안내가 다르다
  ns.FilterStat("str", false) ns.FilterStat("arcane", true)
  out.emptyText = itemList().data[1].text
  -- 즐겨찾기 탭의 필터에는 영향 없음
  out.fav = not ns.Favorites.FilterActive()
  -- 검색 결과도 거른다
  ns.FilterReset() ns.FilterStat("str", true) ns.FilterStat("sta", true)
  ns.ItemSearch("item")
  out.search = #ids() == 1 and ids()[1] == b
  ns.CancelItemSearch()
  ns.FilterReset()
  __INFO[a], __INFO[b], __INFO[odd] = nil, nil, nil
  return out end''')(ns)

check(u['gearPage'] and u['statPage'], 'the panel has a gear page and a stat page (saved)')
check(u['found'] and 1 <= u['heads'] <= 2, 'All list shows only the matching gear under its bosses (%s headers)' % u['heads'])
check('숨김' in u['title'] and '정보 받는 중' in u['title'], 'title: hidden and waiting counts (%s)' % u['title'])
check(u['on'] and u['pageText'] == '능력치 · 레벨 1', 'buttons show what is on (%s)' % u['pageText'])
check(u['both'] == 1 and u['any'] == 2, 'match all / match any buttons (%s, %s)' % (u['both'], u['any']))
check(u['level'] and u['levelOff'], 'typing a level filters right away')
check(u['hint'] and u['save'] and u['savedText'] == '힘+체력' and u['savedOn'], 'save button and the saved filter (%s)' % u['savedText'])
check(u['resetAll'] and u['reuse'] and u['dropped'], 'reset, use and delete a saved filter')
check(u['lateShown'], 'late item data adds the match after 0.5s (%s)' % u['waitTitle'])
check(u['emptyText'] == '아이템 정보를 받는 중입니다. 잠시 뒤 나올 수 있습니다', 'empty list while loading says so (%s)' % u['emptyText'])
check(u['fav'], 'the Favorites filter is separate')
check(u['search'], 'item search results follow the stat filter')

print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
