# 평판 탭의 원본 AtlasLoot 페이지 아제로스 상업 관리국 / 듀로타 보급 및 병참국 (원본 13061 부터 원본에 있음).
# 예전에 이 애드온이 따로 붙였던 페이지(Extra_Commerce.lua, Data.AddPage)는 지웠다: 원본 페이지 하나씩만, 한글 이름으로
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local D, out = ns.Data, { keys = {} }
  ns.SelectTab("factions")
  for _, d in ipairs(D:BuildContentList()) do
    if not d.header then
      if d.key == "AzerothCommerceAuthority" then out.ally = d.kr end
      if d.key == "DurotarSupplyAndLogistics" then out.horde = d.kr end
      if type(d.key) == "string" and d.key:find("^__page:") then out.keys[#out.keys + 1] = d.key end
    end
  end
  out.added = table.concat(out.keys, ",")
  -- 평판 단계 머리글: "듀로타 보급 및 병참국 - 확고한 동맹"
  local head
  if out.horde then
    for _, b in ipairs(D:BuildBossList("DurotarSupplyAndLogistics")) do
      if not b.header and not head then
        for _, e in ipairs(D:BuildItemList("DurotarSupplyAndLogistics", b.index, nil, D:DefaultDifficulty("DurotarSupplyAndLogistics", b.index)) or {}) do
          if e.header and e.factionID == 2587 then head = e.text break end
        end
      end
    end
  end
  out.head = head
  return out end''')(ns)

check(r['ally'] == '아제로스 상업 관리국', 'Alliance page name (%s)' % r['ally'])
check(r['horde'] == '듀로타 보급 및 병참국', 'Horde page name (%s)' % r['horde'])
check(r['added'] == '', 'no page added by this addon any more (%s)' % r['added'])
check(r['head'] is None or r['head'].startswith('듀로타 보급 및 병참국 - '), 'reputation header uses the Korean name (%s)' % r['head'])
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
