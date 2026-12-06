# 설정 창 (Options.lua): 큰 창의 "설정" 버튼 / /alk 설정 으로 열고, 누르면 바로 저장
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test.py'), encoding='utf-8').read().split("dump=")[0])

fails = []
def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond: fails.append(msg)

r = lua.eval('''function(ns)
  local L, out = ns.L, {}
  local db = MiniAtlasLootCompactDB
  local mf = MiniAtlasLootCompactFrame
  -- 큰 창 "설정" 버튼
  mf.optButton.__scripts.OnClick(mf.optButton)
  local win = ns.Options.Frame()
  out.open = win and win:IsShown()
  out.esc = false
  for _, n in ipairs(UISpecialFrames) do if n == "MiniAtlasLootCompactOptions" then out.esc = true end end

  -- 설정 창 안의 버튼: 글자로 찾는다 (같은 글자가 여럿이면 순서대로)
  local function buttons(label)
    local t = {}
    for _, f in ipairs(__frames) do
      if f.text and f.text.__text == label and f.__scripts.OnClick and rawget(f, "__parent") == win then t[#t + 1] = f end
    end
    return t
  end
  local function click(b) b.__scripts.OnClick(b) end
  local said = {}
  local oldPrint = print
  print = function(s) said[#said + 1] = tostring(s) end

  -- 창 모양
  click(buttons(L.OPT_SKIN_FLAT)[1])
  out.skinFlat = db.skin
  click(buttons(L.OPT_SKIN_NATIVE)[1])
  out.skinNative = db.skin
  out.skinSaid = said[1]
  -- 툴팁: Compact / 기본
  local tipDef, tipCompact = buttons(L.OPT_TIP_DEFAULT)[1], buttons(L.OPT_TIP_COMPACT)[1]
  click(tipDef) out.tipOff = db.sourceTip
  click(tipCompact) out.tipOn = db.sourceTip
  out.tipSaid = said[#said]
  -- 미니맵 (켜기/끄기 줄은 이것 하나)
  local offs, ons = buttons(L.OPT_OFF), buttons(L.OPT_ON)
  out.toggleCount = #offs .. "/" .. #ons
  click(offs[1]) out.mmHidden = db.minimap.hide
  click(ons[1]) out.mmShown = db.minimap.hide
  -- 창 크기 +/-: 0.05 씩, 0.5 ~ 2
  db.scale = 1
  click(buttons("+")[1]) out.scaleUp = db.scale
  for _ = 1, 40 do click(buttons("-")[1]) end
  out.scaleMin = db.scale
  -- 위치 초기화
  db.point = { "TOPLEFT", "TOPLEFT", 10, -10 }
  click(buttons(L.OPT_RESET)[1]) out.pointReset = db.point == nil
  -- 던전 공용 도안 규칙 보기: 따로 뜨는 글 창, 다시 누르면 닫힘, ESC 로 닫기
  local rb = buttons(L.OPT_RULES)[1]
  out.rulesBtn = rb ~= nil
  if rb then
    click(rb)
    local rw = ns.Options.RulesFrame()
    out.rulesOpen = rw and rw:IsShown()
    out.rulesText = rw and rw.text and rw.text.__text
    out.rulesEsc = false
    for _, n in ipairs(UISpecialFrames) do if n == "MiniAtlasLootCompactRecipeRules" then out.rulesEsc = true end end
    click(rb)
    out.rulesClosed = rw and not rw:IsShown()
  end
  -- 지금 적용 = ReloadUI
  local reloaded = false
  ReloadUI = function() reloaded = true end
  click(win.reload) out.reload = reloaded
  print = oldPrint

  -- 고른 쪽이 눌린 모양 (flat 버튼은 금색 글자 = on)
  db.sourceTip = false
  ns.Options.Refresh()
  out.offIsOn = tipDef.on == true and tipCompact.on == false

  -- /alk 설정 으로 닫고 열기
  SlashCmdList.MINIATLASLOOTCOMPACT("설정")
  out.closed = not win:IsShown()
  SlashCmdList.MINIATLASLOOTCOMPACT("options")
  out.reopened = win:IsShown()
  return out end''')(ns)

check(r['open'] and r['esc'], 'options button opens the window, ESC closes it')
check(r['skinFlat'] == 'flat' and r['skinNative'] == 'native' and '/reload' in (r['skinSaid'] or ''), 'window look buttons save the skin and mention /reload (%s)' % r['skinSaid'])
check(r['toggleCount'] == '1/1', 'one on/off row: minimap (%s)' % r['toggleCount'])
check(r['tipOff'] is False and r['tipOn'] is True and 'Compact' in (r['tipSaid'] or ''), 'tooltip Compact / Default buttons (%s)' % r['tipSaid'])
check(r['mmHidden'] is True and r['mmShown'] is False, 'minimap button on/off')
check(abs(r['scaleUp'] - 1.05) < 1e-9 and abs(r['scaleMin'] - 0.5) < 1e-9, 'scale +/- by 0.05, not below 0.5 (%s, %s)' % (r['scaleUp'], r['scaleMin']))
check(r['pointReset'], 'position reset')
check(r['reload'], 'apply now reloads the UI')
check(r['rulesBtn'] and r['rulesOpen'] and r['rulesEsc'] and r['rulesClosed'], 'recipe rules button opens and closes its text window, ESC closes it')
t = r['rulesText'] or ''
check('하나하나' in t and '21~25' in t and '스니드의 분쇄기' in t and '보스 공용' in t,
      'rules text: not checked boss by boss, level bands, bosses left out, tooltip line')
check(r['offIsOn'], 'the current choice looks pressed')
check(r['closed'] and r['reopened'], '/alk 설정 and /alk options toggle the window')
print('FAILED: %d' % len(fails) if fails else 'ALL OK')
sys.exit(1 if fails else 0)
