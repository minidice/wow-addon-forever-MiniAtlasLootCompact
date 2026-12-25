from lupa.lua51 import LuaRuntime
lua=LuaRuntime(unpack_returned_tuples=True)
import os
HERE=os.path.dirname(os.path.abspath(__file__))
ADDON=os.path.join(HERE,'..','MiniAtlasLootCompact')
# 원본 AtlasLoot Continued 가 설치된 AddOns 폴더 (환경변수 ADDONS_DIR 로 바꿀 수 있음)
U=os.environ.get('ADDONS_DIR', r'D:\Game\BattleNet\World of Warcraft\_forever_\Interface\AddOns').rstrip('/\\')+os.sep
loader=lua.eval('function(src,name) local f,e=loadstring(src,"@"..name) if not f then error(e) end return f end')
def run(path,*args):
    src=open(path,encoding='utf-8-sig').read()
    return loader(src,path)(*args)
lua.execute(open(os.path.join(HERE,'harness.lua'),encoding='utf-8').read())
run(os.path.join(U,'AtlasLootContinued','ItemDB','ItemDB.lua'),'AtlasLootContinued',lua.table())
lua.execute('AtlasLoot.Loader.LoadModule=function(self,name,cb) __LOADMOD(name) if cb then cb(name) end return true end')
# 모듈별로 원본 toc(_Camelot) 순서대로 불러온다. 던전은 Forever 데이터만 (클래식 data.lua 는 이 화면에 안 나옴)
MODULE_FILES={
    'AtlasLootContinued_DungeonsAndRaids':['data-forever.lua'],
    'AtlasLootContinued_Crafting':['private.lua','data.lua','data-forever.lua'],
    'AtlasLootContinued_Factions':['data.lua','data-forever.lua'],
    'AtlasLootContinued_PvP':['private.lua','data.lua','data-forever.lua'],
    'AtlasLootContinued_Collections':['private.lua','data.lua','data-forever.lua'],
}
LOADED_MODULES=set()
def load_module(name):
    if name in LOADED_MODULES: return
    LOADED_MODULES.add(name)
    priv=lua.table()
    for f in MODULE_FILES.get(name,[]):
        run(os.path.join(U,name,f),name,priv)
lua.globals().__LOADMOD=load_module
# capture boot frame
lua.execute('''local orig=CreateFrame; __frames={}; CreateFrame=function(t,n,parent,...) local f=orig(t) if type(parent)=="table" then rawset(f,"__parent",parent) end table.insert(__frames,f) if type(n)=="string" then _G[n]=f end return f end''')
ns=lua.table()
for f in ['Dict','Labels','Data','UI','Filter','Core','Favorites','Options','Check','SourceTip','Extra_ClassQuests','Extra_MageScrolls','Extra_RecipeData','Extra_Recipes','Extra_Raids','Extra_Legendary','Extra_RaidQuests','Extra_Unreleased','Extra_Vendors']:
    path=os.path.join(ADDON,'%s.lua')%f
    # 원본에 없는 페이지 파일(Extra_*.lua)은 지웠을 수 있다
    if f.startswith('Extra_') and not os.path.exists(path): continue
    run(path,'MiniAtlasLootCompact',ns)
out=lua.eval('''function(ns)
  local boot=__frames[#__frames]
  boot.__scripts.OnEvent(boot,"ADDON_LOADED","MiniAtlasLootCompact")
  SlashCmdList.MINIATLASLOOTCOMPACT("")
  local r={}
  local function p(s) r[#r+1]=s end
  local f=MiniAtlasLootCompactFrame or nil
  return r
end''')(ns)
dump=lua.eval('''function(ns)
  local r={}
  local fr=nil
  for _,f in ipairs(__frames) do if f.__shown then end end
  return r end''')
# inspect state via Data directly
res=lua.eval('''function(ns)
  local out={}
  local list=ns.Data:BuildDungeonList()
  for i,d in ipairs(list) do
    if d.header then out[#out+1]="== "..d.text
    else out[#out+1]=string.format("%s | %s | %s | new=%s | bosses=%d", d.kr, d.en, d.level and (d.level[2].."-"..d.level[3]) or "-", tostring(d.isNew), d.numBosses) end
  end
  local bosses=ns.Data:BuildBossList("TheHallOfThanes")
  for _,b in ipairs(bosses) do out[#out+1]="  B "..(b.header and ("["..b.text.."]") or (b.kr.." / "..b.en.." lv"..tostring(b.level))) end
  local items=ns.Data:BuildItemList("TheHallOfThanes",1,261306)
  for _,it in ipairs(items) do out[#out+1]="    I "..(it.header and it.text or (it.itemID.." drop="..tostring(it.dropRate))) end
  local b2=ns.Data:BuildBossList("BlackrockDepthsForever")
  for i=1,8 do local b=b2[i]; out[#out+1]="  BRD "..(b.header and b.text or b.kr.." / "..b.en) end
  out[#out+1]="BRD total "..#b2
  for _,b in ipairs(b2) do if b.header or b.extra then out[#out+1]="  BRDx "..(b.header and ("["..b.text.."]") or b.kr) end end
  local it=ns.Data:BuildItemList("MountHyjal",1)
  for _,x in ipairs(it) do out[#out+1]="  HY "..(x.header and x.text or x.itemID) end
  -- every boss of every dungeon builds without error
  local errs=0
  for _,d in ipairs(list) do if not d.header then for _,b in ipairs(ns.Data:BuildBossList(d.key)) do if not b.header then local l,e=ns.Data:BuildItemList(d.key,b.index,b.npcID) if not l then errs=errs+1 out[#out+1]="ERR "..d.key.." "..b.index.." "..tostring(e) end end end end end
  out[#out+1]="errors="..errs
  -- untranslated
  local un={}
  for _,d in ipairs(list) do if not d.header then if d.kr==d.en then un[#un+1]="D:"..d.en end
    for _,b in ipairs(ns.Data:BuildBossList(d.key)) do if not b.header and b.kr==b.en then un[#un+1]="B:"..b.en end end end end
  out[#out+1]="untranslated: "..table.concat(un,", ")
  return table.concat(out,"\\n") end''')(ns)
print(res)
