# 수집품 > 월드 이벤트 > 다크문 유랑단: 카드 묶음을 누르면 완성 카드와 카드 8장 (Data.DECK_TOKENS), 줄 이름 "카드 묶음" (Data.ROW_NAMES)
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

KEY = 'DarkmoonForever'
r = lua.eval('''function(ns, key)
  local D, L, out = ns.Data, ns.L, {}
  ns.SelectTab("collections")
  local listed = false
  for _, d in ipairs(D:BuildContentList()) do if d.key == key then listed = true end end
  out.listed = listed
  local bi, names = nil, {}
  for _, b in ipairs(D:BuildBossList(key)) do
    if not b.header then names[#names + 1] = b.kr end
    if b.en == "Classic" then bi = b.index end
  end
  out.names = table.concat(names, " / ")
  local decks = {}
  for _, e in ipairs(bi and D:BuildItemList(key, bi) or {}) do decks[#decks + 1] = tostring(e.itemID) end
  out.decks = table.concat(decks, ",")
  -- 토큰 표
  local bad = {}
  for deck, v in pairs(D.DECK_TOKENS) do
    local ps = D.TokenPieces(deck)
    if not ps or #ps ~= 9 or ps[1].itemID ~= v[1] or ps[1].note ~= L.DECK_CARD or ps[2].note then bad[#bad + 1] = deck end
  end
  out.bad = table.concat(bad, ",")
  out.isToken = tostring(D.IsToken(19228))..tostring(D.IsToken(19288))
  -- 화면: 목록 · 아이콘 보기에서 펼치기
  local function vis(f)
    if not f.__shown then return false end
    local p = rawget(f, "__parent")
    while p do if rawget(p, "__hidden") then return false end p = rawget(p, "__parent") end
    return true
  end
  local function shown()
    local t = {}
    for _, f in ipairs(__frames) do
      local d = f.data
      if d and d.piece and d.ofSet == D.TokenKey(19228) and vis(f) then t[#t + 1] = tostring(d.itemID) end
    end
    table.sort(t)
    return table.concat(t, ",")
  end
  IsShiftKeyDown = function() return false end
  IsControlKeyDown = function() return false end
  for _, view in ipairs({ "list", "icon" }) do
    ns.SetItemView(view)
    ns.SelectDungeon(key, bi)
    out[view.."closed"] = shown()
    ns.ToggleSet(D.TokenKey(19228))
    out[view.."open"] = shown()
    ns.ToggleSet(D.TokenKey(19228))
  end
  -- 검색: 완성 카드와 야수의 에이스
  local hits = {}
  for _, g in ipairs(D:GetSearchIndex().groups) do
    for _, e in ipairs(g.entries) do
      if e.itemID == 19288 or e.itemID == 19227 then hits[#hits + 1] = e.itemID..":"..g.text..":"..tostring(e.ofToken) end
    end
  end
  table.sort(hits)
  out.search = table.concat(hits, " / ")
  -- 원본이 줄 이름을 바꾸면 우리 이름도 안 쓴다
  out.renameOnlyClassic = D.ROW_NAMES[key].Classic == "DECKS"
  return out end''')(ns, KEY)

print('names  =', r['names'])
print('decks  =', r['decks'])
print('search =', r['search'])
check(r['listed'], 'Darkmoon Faire page is in Collections')
check(r['names'].endswith('카드 묶음') and '클래식' not in r['names'], 'deck row is named "카드 묶음" (%s)' % r['names'])
check(r['decks'] == '19228,19267,19257,19277', 'the row holds the four decks')
check(r['bad'] == '', 'each deck: finished card (with note) and eight cards (%s)' % r['bad'])
check(r['isToken'] == 'truefalse', 'IsToken: deck yes, finished card no')
OPEN = ','.join(sorted(['19288', '19227', '19230', '19231', '19232', '19233', '19234', '19235', '19236']))
for v in ('list', 'icon'):
    check(r[v+'closed'] == '' and r[v+'open'] == OPEN, '%s view: Beasts Deck opens Blue Dragon and the eight cards (%s)' % (v, r[v+'open']))
check(r['search'].count('19288:') == 1 and r['search'].count('19227:') == 1 and '카드 묶음' in r['search'] and ':19228' in r['search'],
      'search: Blue Dragon and Ace of Beasts once each, under the deck (%s)' % r['search'])
check(r['renameOnlyClassic'], 'rename keyed by the original English name')

en = lua.eval('''function(path)
  local save = GetLocale
  GetLocale = function() return "enUS" end
  local t = {}
  assert(loadfile(path))("MiniAtlasLootCompact", t)
  GetLocale = save
  return t.L end''')(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'MiniAtlasLootCompact', 'Labels.lua').replace('\\', '/'))
check(en['DECKS'] == 'Card Decks' and en['DECK_CARD'] == 'turn the deck in at the Darkmoon Faire' and 'eight cards' in en['HELP_DECK'],
      'English labels')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
