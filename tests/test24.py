# 전설 "탈드라미르 - 속삭이는 나무" 줄 (Extra_Legendary.lua): 수집품 > 전설 아이템, 던전 탭 하이잘 정상 "기타 목록" 아래.
# 시작 지팡이(266151)는 하이잘 정상 니투스 드랍 (원본 13158 부터 원본 드랍표, 그 전에는 Extra_Raids.lua 보충 드랍)
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local D, L, out = ns.Data, ns.L, {}
  local function items(key, index)
    local part = {}
    for _, e in ipairs(D:BuildItemList(key, index)) do
      part[#part + 1] = e.header and ("#"..e.text) or (tostring(e.itemID)..(e.note and ("="..e.note) or ""))
    end
    return table.concat(part, ",")
  end
  local function find(key, en)
    local i, under
    for _, b in ipairs(D:BuildBossList(key)) do
      if b.header and b.text == L.EXTRA then under = true end
      if b.en == en then i = b.index out[key.."_under"] = under and true or false out[key.."_name"] = b.kr end
    end
    return i
  end
  -- 수집품 > 전설 아이템
  ns.SelectTab("collections")
  local keys = {}
  for _, d in ipairs(D:BuildContentList()) do if d.key then keys[d.key] = d.kr or d.en or "?" end end
  out.legendPage = keys.LegendarysForever or "none"
  local ci = find("LegendarysForever", "Legendary: Taldramir")
  out.col = ci and items("LegendarysForever", ci) or ""
  for _, view in ipairs({ "list", "icon" }) do
    MiniAtlasLootCompactDB.itemView = view
    if ci then ns.SelectDungeon("LegendarysForever", ci) end
  end
  -- 던전 탭 하이잘 정상
  ns.SelectTab("dungeons")
  local hi = find("MountHyjal", "Legendary: Taldramir")
  out.hyjal = hi and items("MountHyjal", hi) or ""
  for _, view in ipairs({ "list", "icon" }) do
    MiniAtlasLootCompactDB.itemView = view
    if hi then ns.SelectDungeon("MountHyjal", hi) end
  end
  local bosses = {}
  for _, b in ipairs(D:BuildBossList("MountHyjal")) do if not b.header then bosses[b.en] = b.index end end
  out.nythus = items("MountHyjal", bosses["Nythus the Dreambound"])
  out.anara = items("MountHyjal", bosses["Anara Chillwind"])
  -- 검색 (탭마다 따로): 탈드라미르
  local function search()
    local n, heads = 0, {}
    for _, g in ipairs(D:GetSearchIndex().groups) do
      for _, e in ipairs(g.entries) do if e.itemID == 266153 then n = n + 1 heads[#heads + 1] = g.text end end
    end
    return n..":"..table.concat(heads, " / ")
  end
  out.search = search()
  ns.SelectTab("collections")
  out.searchCol = search()
  ns.SelectTab("dungeons")
  -- 원본에 266153 이 들어오면 줄이 사라진다
  local gone = true
  for _, fn in ipairs(D.ROWS["AtlasLootContinued_Collections"]) do
    local rows = fn({ items = { { name = "Legendarys", [1] = { { 1, 266153 } } } } }, "LegendarysForever")
    if rows then gone = false end
  end
  for _, fn in ipairs(D.ROWS["AtlasLootContinued_DungeonsAndRaids"]) do
    local rows = fn({ items = { { name = "x", [1] = { { 1, 266153 } } } } }, "MountHyjal")
    for _, x in ipairs(rows or {}) do if x.en == "Legendary: Taldramir" then gone = false end end
  end
  out.gone = gone
  return out end''')(ns)

print('legend page =', r['legendPage'])
print('col   =', r['col'][:200])
print('hyjal =', r['hyjal'][:120])
print('search =', r['search'], '|', r['searchCol'])
check(r['legendPage'] != 'none', 'Collections has the Forever legendary page (%s)' % r['legendPage'])
check(r['LegendarysForever_name'] == '전설: 탈드라미르' and not r['LegendarysForever_under'],
      'Collections > legendaries: a "전설: 탈드라미르" row (%s)' % r['LegendarysForever_name'])
col = r['col']
check(col.startswith('#진행 단계') and '266151=꿈결속자 니투스 드랍 · 시작' in col and '266153=야생왕 처치 후 퀘스트' in col,
      'legend row: stages from the Nythus staff to Taldramir')
for head, ids in (('#의식 그릇 6개', (266144, 266145, 266146, 266147, 266149, 266150)),
                  ('#그릇 도안', range(266132, 266138)), ('#그릇 희귀 재료', range(266138, 266144))):
    check(head in col and all(('%d=' % i) in col for i in ids), 'legend row: %s with all six items' % head)
check(r['MountHyjal_name'] == '전설: 탈드라미르' and r['MountHyjal_under'], 'Hyjal Summit: the same row under "기타 목록"')
check(r['hyjal'] == col, 'Hyjal row lists the same items as the Collections row')
own, _, extra = r['nythus'].partition('#(임시) 보충 드랍')
check('266151' in own.split(',') and '266151' not in extra, 'Nythus: AtlasLoot lists the starting staff 266151, so the extra block does not (%s)' % r['nythus'][-50:])
check('279487' in r['anara'].split(',') and '#(임시)' not in r['anara'], 'Anara Chillwind: AtlasLoot lists 279487, no extra block (%s)' % r['anara'][-40:])
check(r['search'] == '1:하이잘 정상  ›  전설: 탈드라미르', 'dungeon search: Taldramir once, under the Hyjal row (%s)' % r['search'])
check(r['searchCol'].startswith('1:') and '전설: 탈드라미르' in r['searchCol'], 'collections search: Taldramir once (%s)' % r['searchCol'])
check(r['gone'], 'no Taldramir row once AtlasLoot lists 266153')

# 영어 화면 문구: Labels.lua 를 enUS 로 한 번 더 읽는다
en = lua.eval('''function(path)
  local save = GetLocale
  GetLocale = function() return "enUS" end
  local t = {}
  assert(loadfile(path))("MiniAtlasLootCompact", t)
  GetLocale = save
  return t.L end''')(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'MiniAtlasLootCompact', 'Labels.lua').replace('\\', '/'))
check(en['LEGEND_TALDRAMIR'] == 'Legendary: Taldramir' and en['LEGEND_NOTE']['WILDKING'] == 'Quest after The Wild King',
      'English labels')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
