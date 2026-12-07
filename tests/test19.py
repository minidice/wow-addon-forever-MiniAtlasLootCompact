# 던전 세 곳의 "마법사 두루마리" 줄 (Extra_MageScrolls.lua): 두루마리와 변경된 결과물
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local D, L, out = ns.Data, ns.L, {}
  ns.SelectTab("dungeons")
  local function scrollRow(key)
    local rows = D:BuildBossList(key)
    local below = false
    for _, b in ipairs(rows) do
      if b.header and b.text == L.EXTRA then below = true end
      if b.added and b.en == "Mage Scrolls" then return b, below end
    end
  end
  local rows, lib = {}, nil
  for _, d in ipairs(D:BuildContentList()) do
    local b, below
    if not d.header then b, below = scrollRow(d.key) end
    if b then
      local part = {}
      for _, e in ipairs(D:BuildItemList(d.key, b.index)) do part[#part + 1] = e.itemID..(e.note and " "..e.note or "") end
      rows[#rows + 1] = d.key.." | "..b.kr.." | "..tostring(below).." | "..table.concat(part, ", ")
      for _, view in ipairs({ "list", "icon" }) do
        MiniAtlasLootCompactDB.itemView = view
        ns.SelectDungeon(d.key, b.index)
      end
      if d.key == "ScarletMonasteryLibraryForever" then lib = d end
    end
  end
  out.rows = table.concat(rows, " / ")
  out.searchN = 0
  for _, g in ipairs(D:GetSearchIndex().groups) do
    for _, e in ipairs(g.entries) do if e.itemID == 217497 then out.searchN = out.searchN + 1 out.searchHead = g.text end end
  end
  -- 원본 페이지에 결과물이 들어오면 줄이 없다
  local c = D:GetContent(lib.key)
  local n = #c.items + 1
  c.items[n] = { name = "Trash", ExtraList = true, [1] = { { 1, 217497 } } }
  out.gone = scrollRow(lib.key) == nil
  c.items[n] = nil
  return out end''')(ns)

# 던전 | 줄 이름 | 기타 목록 아래 | 두루마리, 결과물
got = sorted(r['rows'].split(' / '))
want = sorted('%s | 마법사 두루마리 | true | %d, %d 변경된 결과물' % x for x in (
    ('ShadowfangKeepForever', 277490, 276631), ('ScarletMonasteryLibraryForever', 217496, 217497), ('ScholomanceForever', 277504, 276632)))
check(got == want, 'three dungeons, each with its scroll and result under "기타 목록" (%s)' % got)
check(r['searchN'] == 1 and '마법사 두루마리' in r['searchHead'], 'item search finds the result once (%s: %s)' % (r['searchN'], r['searchHead']))
check(r['gone'], 'no row once AtlasLoot lists the result')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
