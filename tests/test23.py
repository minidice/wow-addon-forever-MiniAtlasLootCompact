# Forever 티어 1 토큰: 누르면 아래에 직업별 티어 부위 (Data.TIER_TOKENS / Data.TokenPieces, Core.lua 누르기)
# 부위 아이템은 원본 ItemSet.lua 의 T1 세트(2098~2115)에서. 목록 보기 · 아이콘 보기 · 검색 · 영어 화면
import os, re, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

# 진짜 원본 T1 세트 부위 (harness 의 가짜 GetSetItems 대신)
src = open(os.path.join(U, 'AtlasLootContinued', 'Data', 'ItemSet.lua'), encoding='utf-8').read()
real = {}
for sid in range(2098, 2116):
    m = re.search(r'\[%d\] = \{ \{ ([\d, ]+) \}' % sid, src)
    real[sid] = [int(x) for x in m.group(1).split(',')]
t = lua.table()
for sid, ids in real.items(): t[sid] = lua.table(*ids)
lua.globals().__REALSETS = t
lua.execute('''local old = AtlasLoot.Data.ItemSet.GetSetItems
AtlasLoot.Data.ItemSet.GetSetItems = function(id) return __REALSETS[id] or old(id) end''')

# 원본 드랍표에 토큰이 있는지 (머리 오닉시아, 어깨 카스리스, 가슴 야생왕, 발 스틸윈드)
al = open(os.path.join(U, 'AtlasLootContinued_DungeonsAndRaids', 'data-forever.lua'), encoding='utf-8').read()
check(all(str(i) in al for i in (279030, 279026, 279042, 279033)), 'AtlasLoot boss tables carry the tokens')

r = lua.eval('''function(ns)
  local D, L, out = ns.Data, ns.L, {}
  local function vis(f)
    if not f.__shown then return false end
    local p = rawget(f, "__parent")
    while p do if rawget(p, "__hidden") then return false end p = rawget(p, "__parent") end
    return true
  end
  local function shown(pred) local t = {} for _, f in ipairs(__frames) do if f.data and pred(f.data) and vis(f) then t[#t + 1] = f end end return t end
  local shift = false
  IsShiftKeyDown = function() return shift end
  IsControlKeyDown = function() return false end

  -- 1) 토큰 18개 모두 부위 6개, 같은 부위 번호 (머리 = 세트 첫 부위 ...)
  local all, bad = 0, {}
  for tok, v in pairs(D.TIER_TOKENS) do
    local ps = D.TokenPieces(tok)
    all = all + 1
    if not ps or #ps ~= 6 then bad[#bad + 1] = tok end
  end
  out.tokens, out.bad = all, table.concat(bad, ",")
  local ps = D.TokenPieces(279030) -- 어깨, Harbinger (전사 · 주술사 · 흑마법사)
  local t = {}
  for _, p in ipairs(ps) do t[#t + 1] = p.itemID..":"..p.note end
  out.shoulder = table.concat(t, ",")
  out.notToken = D.TokenPieces(18423) == nil

  -- 2) 목록 보기: 하이잘 정상 > 귀신 들린 카스리스
  ns.SelectTab("dungeons")
  local kathris
  for _, b in ipairs(D:BuildBossList("MountHyjal")) do if b.en == "Kathris the Haunted" then kathris = b.index end end
  ns.SetItemView("list")
  ns.SelectDungeon("MountHyjal", kathris)
  local function pieces() return #shown(function(d) return d.piece and d.ofSet == "tok279030" end) end
  out.before = pieces()
  local row = shown(function(d) return d.itemID == 279030 and not d.piece end)[1]
  out.rowFound = row ~= nil
  out.nameClosed = row and row.name.__text or ""
  row.__scripts.OnClick(row, "LeftButton")
  out.afterList = pieces()
  local firstPiece = shown(function(d) return d.piece and d.ofSet == "tok279030" end)[1]
  out.pieceNote = firstPiece and firstPiece.data.note or ""
  row = shown(function(d) return d.itemID == 279030 and not d.piece end)[1]
  out.nameOpen = row and row.name.__text or ""
  -- 툴팁에 안내 줄
  local lines, oldAdd = {}, GameTooltip.AddLine
  rawset(GameTooltip, "AddLine", function(_, text) lines[#lines + 1] = tostring(text) end)
  row.OnEnterExtra(row)
  rawset(GameTooltip, "AddLine", oldAdd)
  out.tip = table.concat(lines, "|")
  -- 다시 누르면 접힘, Shift+클릭은 펼치지 않는다 (아이템 링크)
  row.__scripts.OnClick(row, "LeftButton")
  out.closedAgain = pieces()
  shift = true
  row = shown(function(d) return d.itemID == 279030 and not d.piece end)[1]
  row.__scripts.OnClick(row, "LeftButton")
  shift = false
  out.shiftNoOpen = pieces()

  -- 3) 아이콘 보기: 토큰 칸 아래에 부위 6개
  ns.SetItemView("icon")
  local cell = shown(function(d) return d.itemID == 279030 and not d.piece end)[1]
  out.cellFound = cell ~= nil
  cell.__scripts.OnClick(cell, "LeftButton")
  out.afterIcon = pieces()
  local grid = D.BuildItemGrid(D:BuildItemList("MountHyjal", kathris), { tok279030 = true })
  local col
  for _, g in ipairs(grid) do
    if g.left and g.left.itemID == 279030 then col = "left" elseif g.right and g.right.itemID == 279030 then col = "right" end
  end
  local under = 0
  for _, g in ipairs(grid) do if g.pieces and g[col] and g[col].ofSet == "tok279030" then under = under + 1 end end
  out.underCell = under
  ns.SetItemView("list")

  -- 4) 검색: 티어 부위 이름으로 그 보스에서 찾는다 (마법사 머리 = 오닉시아)
  out.searchHead, out.searchNote = "", ""
  for _, g in ipairs(D:GetSearchIndex().groups) do
    for _, e in ipairs(g.entries) do
      if e.itemID == 280455 and e.ofToken then out.searchHead, out.searchNote = g.text, e.note end
    end
  end
  return out end''')(ns)

check(r['tokens'] == 18 and r['bad'] == '', 'all 18 tokens give 6 pieces (%s, bad %s)' % (r['tokens'], r['bad']))
want = ['280903:전사 · 근접', '280909:전사 · 방어', '280944:주술사 · 치유', '280956:주술사 · 근접', '280962:주술사 · 주문', '280882:흑마법사']
check(r['shoulder'] == ','.join(want), 'Harbinger shoulders: warrior, shaman, warlock shoulder pieces (%s)' % r['shoulder'])
check(r['notToken'], 'other items are not tokens')
check(r['rowFound'] and r['before'] == 0, 'Kathris: token row, closed at first')
check(r['nameClosed'].startswith('|cff66ccff[+]|r'), 'closed token name starts with [+] (%s)' % r['nameClosed'])
check(r['afterList'] == 6, 'list view: click opens 6 pieces under the token (%s)' % r['afterList'])
check(r['pieceNote'] == '전사 · 근접', 'piece line shows class and role (%s)' % r['pieceNote'])
check(r['nameOpen'].startswith('|cff66ccff[-]|r'), 'open token name starts with [-] (%s)' % r['nameOpen'])
check('직업별 티어 부위' in r['tip'], 'token tooltip says click shows tier pieces (%s)' % r['tip'][:120])
check(r['closedAgain'] == 0, 'second click closes')
check(r['shiftNoOpen'] == 0, 'Shift+click does not open (item link)')
check(r['cellFound'] and r['afterIcon'] == 6, 'icon view: click opens 6 pieces (%s)' % r['afterIcon'])
check(r['underCell'] == 6, 'icon view: pieces sit under the token cell (%s)' % r['underCell'])
check('오닉시아' in r['searchHead'] and r['searchNote'] == '마법사', 'search: mage head piece found under Onyxia (%s / %s)' % (r['searchHead'], r['searchNote']))

# 영어 화면: Labels.lua 를 enUS 로 한 번 더 읽어 직업 이름 · 안내 줄 확인
en = lua.eval('''function(path)
  local save = GetLocale
  GetLocale = function() return "enUS" end
  local t = {}
  assert(loadfile(path))("MiniAtlasLootCompact", t)
  GetLocale = save
  return t.L end''')(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'MiniAtlasLootCompact', 'Labels.lua').replace('\\', '/'))
check(en['CLASS']['MAGE'] == 'Mage' and 'tier pieces' in en['HELP_TOKEN'], 'English client: class names and tooltip line in English (%s)' % en['CLASS']['MAGE'])
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
