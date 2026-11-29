import os
__file__=__file__
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'test.py'),encoding='utf-8').read().split("dump=")[0])
r=lua.eval('''function(ns)
  local out={}
  ns.SelectDungeon("BlackrockDepthsForever")
  ns.SelectBoss(4)
  ns.SelectDungeon("MountHyjal")
  ns.SelectDungeon("TheHallOfThanes", 2)
  -- fire all OnClick/OnEnter of created frames with data
  local n=0
  for _,f in ipairs(__frames) do
    if f.data then
      if f.__scripts.OnEnter then f.__scripts.OnEnter(f) end
      if f.__scripts.OnClick then f.__scripts.OnClick(f,"LeftButton") n=n+1 end
      if f.__scripts.OnLeave then f.__scripts.OnLeave(f) end
    end
    if f.__scripts.OnMouseWheel then f.__scripts.OnMouseWheel(f,-1) f.__scripts.OnMouseWheel(f,1) end
    if f.__scripts.OnEvent then f.__scripts.OnEvent(f,"GET_ITEM_INFO_RECEIVED",271097) end
    if f.__scripts.OnUpdate then f.__scripts.OnUpdate(f,0.1) end
  end
  out[#out+1]="clicked rows: "..n
  -- search
  for _,f in ipairs(__frames) do if f.__name=="EditBox" and f.__scripts.OnTextChanged then
     f.__text="마그마" f.__scripts.OnTextChanged(f)
     f.__text="roccor" f.__scripts.OnTextChanged(f)
     f.__text="" f.__scripts.OnTextChanged(f) out[#out+1]="search ok" end end
  SlashCmdList.MINIATLASLOOTCOMPACT("mmb") SlashCmdList.MINIATLASLOOTCOMPACT("reset") SlashCmdList.MINIATLASLOOTCOMPACT("scale 1.2") SlashCmdList.MINIATLASLOOTCOMPACT("help")
  SlashCmdList.MINIATLASLOOTCOMPACT("")  SlashCmdList.MINIATLASLOOTCOMPACT("")
  out[#out+1]="db.lastDungeon="..tostring(MiniAtlasLootCompactDB.lastDungeon).." boss="..tostring(MiniAtlasLootCompactDB.lastBoss).." scale="..tostring(MiniAtlasLootCompactDB.scale)
  return table.concat(out,"\\n") end''')(ns)
print(r)
