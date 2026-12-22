# 수집품 > 원본 "변색된 언더마인 레알" 페이지 (Extra_Vendors.lua): 이름 "무법항 <언더마인 무역상>",
# 허리띠 · 성물 줄 대신 "직업별 허리띠 · 성물" (내 직업이 맨 위, 여러 직업 아이템은 직업마다), 툴팁 상인 줄
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

KEY = 'TarnishedUndermineRealForever'
r = lua.eval('''function(ns, key)
  local D, L, out = ns.Data, ns.L, {}
  UnitClass = function() return "사냥꾼", "HUNTER" end
  ns.SelectTab("collections")
  for _, d in ipairs(D:BuildContentList()) do if d.key == key then out.name = d.kr end end
  local names, bi = {}, nil
  for _, b in ipairs(D:BuildBossList(key)) do
    if not b.header then names[#names + 1] = b.kr end
    if b.added then bi = b.index end
  end
  out.rows = table.concat(names, " / ")
  local seq, heads = {}, {}
  for _, e in ipairs(bi and D:BuildItemList(key, bi) or {}) do
    if e.header then heads[#heads + 1] = e.en seq[#seq + 1] = "#"..e.en else seq[#seq + 1] = tostring(e.itemID) end
  end
  out.heads = table.concat(heads, ",")
  out.seq = table.concat(seq, ",")
  -- 검색: 순찰자의 허리띠 / 마술사의 허리끈 은 한 번씩, 직업별 줄에서
  local hits = {}
  for _, g in ipairs(D:GetSearchIndex().groups) do
    for _, e in ipairs(g.entries) do
      if e.itemID == 272397 or e.itemID == 272393 or e.itemID == 272436 then hits[#hits + 1] = e.itemID..":"..g.text end
    end
  end
  table.sort(hits)
  out.search = table.concat(hits, " / ")
  -- 툴팁 줄
  out.tip = ns.VendorLine(272397) or "nil"
  out.tipRing = ns.VendorLine(272406) or "nil"
  out.tipNone = tostring(ns.VendorLine(19019))
  -- 원본 13158 에서 빠진 것 (강철 영약 제조법, 용암 핵심, 유물 둘) / 새 보급품 상자
  out.tipGone = tostring(ns.VendorLine(13518))..tostring(ns.VendorLine(17011))..tostring(ns.VendorLine(228175))..tostring(ns.VendorLine(228176))
  out.tipCrate = ns.VendorLine(293714) or "nil"
  AtlasLoot.Data.VendorPrice = { ItemHasVendorPrice = function(id) return id == 272397 end }
  out.tipScanned = ns.VendorLine(272397) or "nil"
  AtlasLoot.Data.VendorPrice = nil
  local lines = {}
  local tt = { GetItem = function() return "순찰자의 허리띠", "|cffa335ee|Hitem:272397::::|h[x]|h|r" end,
    AddLine = function(self, t) lines[#lines + 1] = t end }
  ns.VendorTooltip(tt)
  out.added = #lines
  MiniAtlasLootCompactDB.sourceTip = false
  ns.VendorTooltip(tt)
  out.addedOff = #lines
  MiniAtlasLootCompactDB.sourceTip = nil
  -- 원본 줄에 모르는 아이템이 생기면 그 줄은 원본 그대로
  local c = D:GetContent(key)
  local belts
  for _, b in ipairs(c.items) do if b.name and tostring(b.name):find("Belt") then belts = b end end
  local diff = belts and belts[1]
  if diff then
    table.insert(diff, { 30, 19019 })
    local n = {}
    for _, b in ipairs(D:BuildBossList(key)) do if not b.header then n[#n + 1] = b.en end end
    out.rowsUnknown = table.concat(n, " / ")
    table.remove(diff)
  end
  return out end''')(ns, KEY)

print('name   =', r['name'])
print('rows   =', r['rows'])
print('seq    =', r['seq'])
print('search =', r['search'])
print('tip    =', r['tip'])
check(r['name'] == '무법항 <언더마인 무역상>', 'page is named after the vendor (%s)' % r['name'])
rows = r['rows'].split(' / ')
check(rows[:2] == ['장비', '직업별 허리띠 · 성물'] and len(rows) == 4 and '허리띠' not in rows and '성물' not in rows,
      'Belts and Relics rows replaced by one class row in the Belts place (%s)' % r['rows'])
check(r['heads'] == '사냥꾼,전사,성기사,도적,사제,주술사,마법사,흑마법사,드루이드', 'class headers, my class (Hunter) first (%s)' % r['heads'])
check(r['seq'].startswith('#사냥꾼,272397,#전사,272403,#성기사,272405,272404,272436,272435,272434,#'), 'Hunter: Ranger\'s Belt; Paladin: belts then librams')
check(r['seq'].count('272393') == 3 and '#마법사,272393,' in r['seq'] and '#흑마법사,272393,' in r['seq'] and '#사제,272394,272393,' in r['seq'],
      'Magician\'s Cord under Mage, Priest and Warlock')
check(r['seq'].endswith('#드루이드,272401,272398,272396,272430,272429,272428,272427'), 'Druid: belts then idols')
check(r['search'].count('272397:') == 1 and r['search'].count('272393:') == 1 and r['search'].count('272436:') == 1
      and '직업별 허리띠 · 성물' in r['search'] and '무법항' in r['search'], 'search: each item once, in the class row (%s)' % r['search'])
check('무법항 <언더마인 무역상>' in r['tip'] and '100|r' in r['tip'] and 'Auctioneer' in r['tip'], 'tooltip line with vendor and price')
check('|cFFffffff1|r' in r['tipRing'], 'Channeler\'s Ring: 1 Blessed Band of Light')
check(r['tipScanned'].endswith('무법항 <언더마인 무역상>|r'), 'after the vendor scan the original price line exists: no price in ours (%s)' % r['tipScanned'])
check(r['tipNone'] == 'nil', 'no line for an item the vendor does not sell')
check(r['tipGone'] == 'nil' * 4 and '|cFFffffff5|r' in r['tipCrate'], 'no line for items the vendor stopped selling, new supply crate costs 5 (%s)' % r['tipCrate'])
check(r['added'] == 1 and r['addedOff'] == 1, 'tooltip hook adds one line, none when the tooltip style is default (%s, %s)' % (r['added'], r['addedOff']))
check('Belts' in (r['rowsUnknown'] or '') , 'Belts row comes back when it has an item without a class (%s)' % r['rowsUnknown'])

en = lua.eval('''function(path)
  local save = GetLocale
  GetLocale = function() return "enUS" end
  local t = {}
  assert(loadfile(path))("MiniAtlasLootCompact", t)
  GetLocale = save
  return t.L end''')(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'MiniAtlasLootCompact', 'Labels.lua').replace('\\', '/'))
check(en['VENDOR_UNDERMINE'] == 'Booty Bay <Undermine Trader>' and en['VENDOR_BY_CLASS'] == 'Belts & Relics by Class', 'English labels')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
