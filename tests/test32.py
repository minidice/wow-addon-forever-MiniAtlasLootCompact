# 합치기 · 교환 아이템 (Data.COMBINES): 재료를 누르면 결과(술트라제, 도면, 영약 ...)와 나머지 재료(드랍하는 곳, 개수). 목록 · 아이콘 보기, 검색, 진영, 영어
import os, re, sys
SRC = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0]
exec(SRC)
LUA = lua

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local D, L, out = ns.Data, ns.L, {}
  local function pieces(id)
    local t = {}
    for _, p in ipairs(D.TokenPieces(id) or {}) do t[#t + 1] = p.itemID..(p.part and "-" or "+")..(p.note or "?") end
    return table.concat(t, " / ")
  end
  for _, id in ipairs({ 11086, 9379, 18781, 277174, 7733, 7740, 12344, 12336, 10441, 7666, 18706, 11737, 18333 }) do out["p"..id] = pieces(id) end
  UnitFactionGroup = function() return "Horde" end
  out.horde = pieces(7666)
  UnitFactionGroup = function() return "Alliance" end
  -- 재료의 드랍하는 곳이 원본 표와 같은지. 이름 없는 설명이 없는지
  local at = {}
  for _, tab in ipairs({ "collections", "dungeons" }) do ns.SelectTab(tab)
  for _, d in ipairs(D:BuildContentList()) do if not d.header then
    for _, b in ipairs(D:BuildBossList(d.key)) do if not b.header then
      for _, e in ipairs(D:BuildItemList(d.key, b.index, b.npcID) or {}) do
        if e.itemID and not e.tail then at[e.itemID] = (at[e.itemID] or "").."|"..d.en.."@"..b.kr.."|" end
      end
    end end
  end end end
  local bad, n = {}, 0
  local function place(id, p, boss, npc)
    n = n + 1
    if not at[id] then bad[#bad + 1] = id.." not listed" return end
    if not p or not boss then return end
    local en = type(p) == "number" and "Area"..p or p
    local found = false
    for dun, b in at[id]:gmatch("|([^@|]+)@([^|]+)|") do
      if dun:sub(1, #en) == en and b == D.BossName({ npcID = npc }, boss) then found = true end
    end
    if not found then bad[#bad + 1] = id.." "..en.." "..boss.." not in "..at[id] end
  end
  for _, c in ipairs(D.COMBINES) do
    for _, v in ipairs(c.from) do place(v[1], v[2], v[3], v[4]) end
    for _, v in ipairs(c.mats or {}) do if v[3] then place(v[1], v[3], v[4], v[5]) end end
    for _, v in ipairs(c.gives) do if not L.COMBINE[v[2]] then bad[#bad + 1] = "note "..v[2] end end
  end
  out.bad, out.places = table.concat(bad, "; "), n
  -- 다른 펼침 표와 겹치지 않는다. 결과는 열쇠 둘만 펼친다 (제작 탭의 마력 깃든 토륨 갑옷은 그대로)
  local clash = {}
  for id in pairs(D.COMBINE_TOKENS) do if D.TIER_TOKENS[id] or D.BOOK_TOKENS[id] or D.DECK_TOKENS[id] then clash[#clash + 1] = id end end
  out.clash = #clash
  out.isToken = tostring(D.IsToken(11086))..tostring(D.IsToken(9372))..tostring(D.IsToken(12618))..tostring(D.IsToken(7733))
  -- 화면
  local function vis(f)
    if not f.__shown then return false end
    local p = rawget(f, "__parent")
    while p do if rawget(p, "__hidden") then return false end p = rawget(p, "__parent") end
    return true
  end
  local function shown(id)
    local t = {}
    for _, f in ipairs(__frames) do
      local d = f.data
      if d and d.piece and d.ofSet == D.TokenKey(id) and vis(f) then t[#t + 1] = tostring(d.itemID) end
    end
    table.sort(t)
    return table.concat(t, ",")
  end
  local key, bi
  for _, d in ipairs(D:BuildContentList()) do if d.en == "Area1176" then key = d.key end end
  for _, b in ipairs(D:BuildBossList(key)) do if b.en == "Antu'sul" then bi = b.index end end
  IsShiftKeyDown = function() return false end
  IsControlKeyDown = function() return false end
  for _, view in ipairs({ "list", "icon" }) do
    ns.SetItemView(view)
    ns.SelectDungeon(key, bi)
    out[view.."closed"] = shown(9379)
    -- 진짜 클릭: 화면에 있는 그 아이템 줄을 누른다
    local row
    for _, f in ipairs(__frames) do if f.data and f.data.itemID == 9379 and not f.data.piece and vis(f) and f.__scripts.OnClick then row = f end end
    if row then row.__scripts.OnClick(row, "LeftButton") end
    out[view.."open"] = shown(9379)
    if row then ns.ToggleSet(D.TokenKey(9379)) end
    out[view.."again"] = shown(9379)
  end
  -- 검색: 결과는 나오고, 재료는 제 보스 아래에서만
  local hits = {}
  for _, g in ipairs(D:GetSearchIndex().groups) do
    for _, e in ipairs(g.entries) do
      if e.itemID == 9372 or e.itemID == 11086 then hits[#hits + 1] = e.itemID.."@"..g.text..":"..tostring(e.ofToken) end
    end
  end
  table.sort(hits)
  out.search = table.concat(hits, " ; ")
  return out end''')(ns)
for k in sorted(k for k in r.keys()): print(k, '=', r[k])

SUL = '9372+합치면 / %s'
check(r['p11086'] == SUL % '9379-줄파락 › 안투술', "Jang'thraze: Sul'thraze, then Sang'thraze with its boss")
check(r['p9379'] == SUL % '11086-줄파락 › 족장 우코르즈 샌드스칼프', "Sang'thraze: Sul'thraze, then Jang'thraze with its boss")
check(r['p18781'].startswith('12726+합친 책을 혈투의 전장 도서관에 내면 / 12619+이 도면으로 제작 / 18782-스칼로맨스'), 'Armorsmithing II: plans, leggings, other half')
check(r['p277174'].startswith('277154+합치면 / 277136+') and r['p277174'].count('-지하굴') == 4 and r['p277174'].endswith('12360-재료 x2 / 16203-재료 / 277153-재료'), 'Barrow Deeps shard: gemstone, brooch, four other shards, materials')
check(r['p7740'].startswith('7733+합치면 / 7741-울다만') and r['p7733'].count('+') == 0 and r['p7733'].count('-') == 2, 'staff: from a part and from the staff itself')
check(r['p12336'].startswith('12344+') and r['p12336'].count('-') == 3 and r['p12344'].count('-') == 4, 'Seal of Ascension both ways')
check(r['p10441'].count('+연속 퀘스트 보상') == 2, 'Glowing Shard: two rewards')
check('7673+' in r['p7666'] and '7888' not in r['p7666'] and '7888+' in r['horde'] and '7673' not in r['horde'], 'Shattered Necklace: reward of my faction')
check(r['p18706'] == '19024+12개를 내면', 'Arena Master')
check(r['p11737'].count('+재료와 함께 내면 (하나 선택)') == 5 and '11951-재료 x4' in r['p11737'], 'Libram of Voracity: five arcanums and materials')
check('12753-스칼로맨스 › 일반몹 x2' in r['p18333'], 'material with a place and a count')
check(r['bad'] == '' and r['places'] > 25, 'every ingredient drops where we say (%s)' % r['bad'])
check(r['clash'] == 0 and r['isToken'] == 'truefalsefalsetrue', 'IsToken: ingredient and key result, not the other results')
for v in ('list', 'icon'):
    check(r[v+'closed'] == '' and r[v+'open'] == '11086,9372' and r[v+'again'] == '', '%s view: click opens and closes (%s)' % (v, r[v+'open']))
check(r['search'].count('9372@') == 2 and r['search'].count('11086@') == 1, "search: Sul'thraze under both bosses, Jang'thraze only at its own")

# 원본 Token.lua 의 결과가 우리 표에 다 있는지 (원본이 바뀌면 알 수 있게)
tok = open(os.path.join(U, 'AtlasLootContinued', 'Data', 'Token.lua'), encoding='utf-8').read()
ours = {}
for c in lua.eval('function(ns) return ns.Data.COMBINES end')(ns).values():
    for f in c['from'].values(): ours[f[1]] = {v[1] for v in c['gives'].values()} | {v[1] for v in c['from'].values()} | {v[1] for v in (c['mats'].values() if c['mats'] else [])}
miss = []
for m in re.finditer(r'^\t\[(\d+)\] = \{ ([^\n]*?) \},[ \t]*--', tok[:tok.index('-- If we\'re in SoD')], re.M):
    if int(m[1]) not in ours: continue
    body = re.sub(r'\{ (\d+), \d+ \}', r'\1', re.sub(r'type = \d+', '', m[2]))
    for x in re.findall(r'\d+', body):
        if int(x) and int(x) != int(m[1]) and int(x) not in ours[int(m[1])]: miss.append((int(m[1]), int(x)))
check(not miss, 'AtlasLoot Token.lua has nothing we lack (%s)' % miss)

en = lua.eval('''function(path)
  local save = GetLocale
  GetLocale = function() return "enUS" end
  local t = {}
  assert(loadfile(path))("MiniAtlasLootCompact", t)
  GetLocale = save
  return t.L end''')(os.path.join(ADDON, 'Labels.lua').replace('\\', '/'))
kr = lua.eval('function(ns) return ns.L end')(ns)
check(set(en['COMBINE'].keys()) == set(kr['COMBINE'].keys()) and all(v.isascii() for v in en['COMBINE'].values()) and en['HELP_COMBINE'].isascii(), 'English labels')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
