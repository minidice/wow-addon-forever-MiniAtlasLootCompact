import os
__file__=__file__
src=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'test.py'),encoding='utf-8').read().split("dump=")[0]
src=src.replace("ns=lua.table()","lua.execute('''__reg={}; local LDB={NewDataObject=function(_,n,o) return o end}; local I={Register=function(_,n,o,d) __reg.n=n __reg.o=o __reg.d=d end, Hide=function() __reg.hidden=true end, Show=function() __reg.hidden=false end}; LibStub=function(n) if n:find('Broker') then return LDB end return I end''')\nns=lua.table()")
exec(src)
print(lua.eval('''function() local o=__reg.o; o.OnClick(nil,"LeftButton"); local tt={AddLine=function(_,s) io.write(s,"\\n") end}; o.OnTooltipShow(tt); SlashCmdList.MINIATLASLOOTCOMPACT("mmb"); return __reg.n.." hide="..tostring(__reg.hidden).." pos="..tostring(__reg.d.minimapPos) end''')())
