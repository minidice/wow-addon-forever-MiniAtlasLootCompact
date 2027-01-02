# Forever 신규 공격대 세 곳의 "(임시) 보충 드랍" 줄 (Extra_Raids.lua): 하이잘 정상, 지하굴, 오닉시아의 둥지
# 원본 AtlasLoot 13578 (2027-01-03) 을 기준으로 본다. 기대값은 원본 표에 아직 없는 번호만 남기므로 원본이 아이템을 더 올리면 저절로 줄어든다
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local D, L, out = ns.Data, ns.L, {}
  ns.SelectTab("dungeons")
  local function items(key, index)
    local part = {}
    for _, e in ipairs(D:BuildItemList(key, index)) do
      part[#part + 1] = e.header and ("#"..e.text) or tostring(e.itemID)
    end
    return table.concat(part, ",")
  end
  -- 원본 칸(모든 보스)에 있는 아이템
  local function original(c)
    local have = {}
    for _, b in ipairs(c.items) do
      for diff, rows in pairs(b) do
        if type(diff) == "number" and type(rows) == "table" then
          for _, e in ipairs(rows) do if type(e[2]) == "number" then have[e[2]] = true end end
        end
      end
    end
    return have
  end
  out.untranslated = {}
  for _, d in ipairs(D:BuildContentList()) do
    local key = d.key
    if key == "MountHyjal" or key == "BarrowDeeps" or key == "OnyxiasLair" then
      local added, under, bosses = {}, false, {}
      for _, b in ipairs(D:BuildBossList(key)) do
        if b.header and b.text == L.EXTRA then under = true end
        if b.added and b.en == "(Temp) Extra Drops" then added[#added + 1] = (under and "below:" or "")..b.kr..":"..b.index
        elseif not b.header then
          bosses[b.en] = b.index
          if not b.kr:find("[\\128-\\255]") and b.en ~= "Trash" then out.untranslated[#out.untranslated + 1] = b.en end
        end
      end
      out[key] = d.kr.."|"..table.concat(added, ",")
      -- 보충 줄: 원본 표에 있는 아이템이 하나도 없어야 한다
      local have, dup, row = original(D:GetContent(key)), 0, nil
      for _, b in ipairs(D:BuildBossList(key)) do if b.added and b.en == "(Temp) Extra Drops" then row = b.index end end
      out[key.."_row"] = row and items(key, row) or ""
      for id in (out[key.."_row"]):gmatch("[^,]+") do if have[tonumber(id)] then dup = dup + 1 end end
      out[key.."_dup"] = dup
      out[key.."_bosses"] = bosses
      -- 목록 보기·아이콘 보기 둘 다 화면이 오류 없이 그려지는지 (보스마다, 보충 줄까지)
      for _, view in ipairs({ "list", "icon" }) do
        MiniAtlasLootCompactDB.itemView = view
        for _, i in pairs(bosses) do ns.SelectDungeon(key, i) end
        if row then ns.SelectDungeon(key, row) end
      end
    end
  end
  local hy, ony = out.MountHyjal_bosses, out.OnyxiasLair_bosses
  out.bandalar = items("MountHyjal", hy["Bandalar"])
  out.wildking = items("MountHyjal", hy["The Wild King"])
  out.kathris = items("MountHyjal", hy["Kathris the Haunted"])
  out.decay = items("MountHyjal", hy["Ancient of Decay"])
  local um = out.BarrowDeeps_bosses["Umbrinoth"]
  for _, b in ipairs(D:BuildBossList("BarrowDeeps")) do
    if b.en == "Umbrinoth" then out.umbrinoth = b.kr.."|"..items("BarrowDeeps", um) end
  end
  -- 추정 표시: 보충 줄과 보스 아래 둘 다, 원본 아이템에는 없다
  out.sonya = items("BarrowDeeps", out.BarrowDeeps_bosses["Sonya Darkhallow"])
  out.nythus = items("MountHyjal", hy["Nythus the Dreambound"])
  out.hyTrash = items("MountHyjal", hy["Trash"])
  out.guess, out.guessBoss, out.wrong = {}, {}, 0
  for _, key in ipairs({ "MountHyjal", "BarrowDeeps", "OnyxiasLair" }) do
    for _, b in ipairs(D:BuildBossList(key)) do if not b.header then
      local tail = b.added
      for _, e in ipairs(D:BuildItemList(key, b.index)) do
        if e.header and e.text == L.TEMP_EXTRA then tail = true end
        if e.itemID and e.note == L.TEMP_GUESS then
          local to = b.added and out.guess or out.guessBoss
          to[#to + 1] = e.itemID
          if not tail then out.wrong = out.wrong + 1 end
        end
      end
    end end
  end
  out.guess, out.guessBoss = table.concat(out.guess, ","), table.concat(out.guessBoss, ",")
  MiniAtlasLootCompactDB.itemView = "list"
  ns.SelectDungeon("BarrowDeeps", um)
  local cell = { icon = CreateFrame("Frame"):CreateTexture(), name = CreateFrame("Frame"):CreateFontString(), sub = CreateFrame("Frame"):CreateFontString() }
  ns.FillItem(cell, { itemID = 278990, note = L.TEMP_GUESS })
  out.sub = cell.sub.__text or ""
  out.onyxia = items("OnyxiasLair", ony["Onyxia"])
  out.trash = items("BarrowDeeps", out.BarrowDeeps_bosses["Trash"])
  -- 아이템 검색: 보충 아이템은 보충 줄에서 한 번, 원본 아이템은 원본 보스 줄에서만
  local function found(id)
    local n, head = 0, ""
    for _, g in ipairs(D:GetSearchIndex().groups) do
      for _, e in ipairs(g.entries) do if e.itemID == id then n = n + 1 head = g.text end end
    end
    return n..":"..head
  end
  out.s272403, out.s278505, out.s279031 = found(272403), found(278505), found(279031)
  -- 옛 원본(13083, "준비 중" 한 줄뿐): 모든 보스가 보충 줄에 / 원본이 다 채우면 줄이 없다
  local fn = D.ROWS["AtlasLootContinued_DungeonsAndRaids"]
  local function call(c, key)
    for _, f in ipairs(fn) do
      local rows = f(c, key)
      if rows and rows[1] and rows[1].en == "(Temp) Extra Drops" then return rows end
    end
  end
  local old = call({ items = { { name = "Coming Soon", [1] = { { 1, "INV_Box_01", nil, "Coming Soon" } } } } }, "OnyxiasLair")
  out.old = old and (old[1].items[1].text..","..old[1].items[2].itemID..","..#old[1].items) or "none"
  out.oldHead = ""
  for _, e in ipairs(old and old[1].items or {}) do
    if e.itemID == 18422 or e.itemID == 18423 then out.oldHead = out.oldHead..e.itemID end
  end
  local full = { name = "Onyxia", [1] = {} }
  for _, e in ipairs(old and old[1].items or {}) do
    if e.itemID then full[1][#full[1] + 1] = { #full[1] + 1, e.itemID } end
  end
  full[1][#full[1] + 1] = { 99, 18422 }
  out.full = call({ items = { full } }, "OnyxiasLair") and "row" or "none"
  return out end''')(ns)

for k in ('MountHyjal', 'BarrowDeeps', 'OnyxiasLair'):
    print(k, '=', r[k], '| dup', r[k + '_dup'], '| row', r[k + '_row'][:70])
untr = list(r['untranslated'].values())
check(not untr, 'every boss of the three raids has a Korean name (%s)' % untr)
for k, name in (('MountHyjal', '하이잘 정상'), ('BarrowDeeps', '지하굴'), ('OnyxiasLair', '오닉시아의 둥지')):
    kr, added = r[k].split('|')
    check(kr == name and added.startswith('(임시) 보충 드랍:') and ',' not in added,
          '%s: one "(임시) 보충 드랍" row among the bosses (%s)' % (name, r[k]))
    check(r[k + '_dup'] == 0, '%s: the extra row has nothing AtlasLoot already lists' % name)
# 보충 목록 가운데 원본이 그 공격대에 아직 안 올린 것만 남는다
AL21 = open(os.path.join(U, 'AtlasLootContinued_DungeonsAndRaids', 'data-forever.lua'), encoding='utf-8-sig').read()
CUT = [AL21.index('data["%s"]' % k) for k in ('MountHyjal', 'BarrowDeeps', 'OnyxiasLair')]
part = {'H': AL21[CUT[0]:CUT[1]], 'B': AL21[CUT[1]:CUT[2]], 'O': AL21[CUT[2]:AL21.index('-- Dungeons', CUT[2])]}
left = lambda raid, ids: ','.join(i for i in ids.split(',') if i not in part[raid])
ROWS = lambda *blocks: ','.join('#' + n + ',' + ids for n, ids in blocks if ids)
SONYA = left('B', '278978,279503,278987')
UMBRI = left('B', '278685,278915,278989,278922,278613,278925,278917,278956,278655,278948,278972,278974,278990,280573,278678')
DECAY, NYTHUS, HTRASH = left('H', '272403'), left('H', '278452'), left('H', '279303,279310,279311,279314')
GUESS = ','.join(x for x in (NYTHUS, SONYA, left('O', '21106')) if x)
check(r['BarrowDeeps_row'] == ROWS(('소냐 다크할로우', SONYA), ('움브리노스', UMBRI)), 'Barrow Deeps row: the items of Sonya and Umbrinoth AtlasLoot does not list (%s)' % r['BarrowDeeps_row'])
check(r['sonya'].endswith('#(임시) 보충 드랍,' + SONYA), 'Sonya: AtlasLoot loot, then the extra block')
check(r['guess'] == GUESS and r['guessBoss'] == GUESS and r['wrong'] == 0, 'only the drops nobody has confirmed say "추정", in the row and under the boss (%s | %s)' % (r['guess'], r['guessBoss']))
print('sub line:', r['sub'])
row = r['MountHyjal_row']
check(row == ROWS(('부패의 고대정령', DECAY), ('꿈결속자 니투스', NYTHUS), ('일반몹', HTRASH)), 'Hyjal row: bosses AtlasLoot covers in full are left out (%s)' % row)
check(r['nythus'].endswith('#(임시) 보충 드랍,' + NYTHUS) and not r['nythus'].startswith('#(임시)'), 'Nythus: AtlasLoot loot, then the extra block (%s)' % r['nythus'][-40:])
check('#(임시) 보충 드랍' not in r['hyTrash'], 'Hyjal trash: no extra block under it')
check(r['decay'].endswith(',#(임시) 보충 드랍,272403') and not r['decay'].startswith('#(임시)'),
      'Ancient of Decay: AtlasLoot loot, then the extra block (%s ... %s)' % (r['decay'][:20], r['decay'][-40:]))
check(r['umbrinoth'].startswith('움브리노스|#전리품,') and r['umbrinoth'].endswith('#(임시) 보충 드랍,' + UMBRI), 'Umbrinoth: AtlasLoot loot, then the extra block (%s)' % r['umbrinoth'])
check('#(임시) 보충 드랍' not in r['bandalar'] and '#(임시) 보충 드랍' not in r['wildking'],
      'Bandalar, The Wild King (AtlasLoot lists all): no extra block (%s)' % r['wildking'])
check('278463' in r['kathris'].split(',') and '#(임시)' not in r['kathris'], 'Kathris: AtlasLoot lists 278463 now, no extra block (%s)' % r['kathris'][-40:])
ony = r['onyxia'].split(',')
tail = ony[ony.index('#(임시) 보충 드랍') + 1:] if '#(임시) 보충 드랍' in ony else []
check('17413' in tail and '279031' not in tail and '18422' not in tail and '18423' not in tail,
      'Onyxia: extra block has class books, not the token or head AtlasLoot lists (%s)' % tail[:6])
check('#(임시) 보충 드랍' not in r['trash'], 'Barrow Deeps trash: no extra block under it')
check(r['s272403'].startswith('1:') and '(임시) 보충 드랍' in r['s272403'], 'search: extra item once, under the extra row (%s)' % r['s272403'])
check(r['s278505'].startswith('1:') and '보충' not in r['s278505'], 'search: item AtlasLoot now lists only under its boss (%s)' % r['s278505'])
check(r['s279031'].startswith('1:') and '보충' not in r['s279031'], 'search: AtlasLoot item only under its boss (%s)' % r['s279031'])
check(r['old'].startswith('오닉시아,279031,'), 'old AtlasLoot (coming soon only): every boss in the extra row (%s)' % r['old'])
check(r['oldHead'] == '18423', 'Head of Onyxia: Alliance version for an Alliance player (%s)' % r['oldHead'])
check(r['full'] == 'none', 'no extra row once AtlasLoot lists everything')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
