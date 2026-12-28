tinsert=table.insert; print=print
-- generic stub object: any method returns nil (or self for chains) ; records texts
local texts = {}
local function Stub(name)
  local o = {__name=name, __scripts={}, __shown=false, __h=400, __text=""}
  return setmetatable(o, {__index=function(t,k)
    -- 실제 프레임처럼: 소문자로 시작하는 필드(row.data, cell.iconBorder 등)는 안 넣었으면 nil. API 메서드는 대문자로 시작
    if type(k)=="string" and k:match("^%l") then return nil end
    if k=="SetScript" then return function(s,ev,f) s.__scripts[ev]=f end end
    if k=="GetScript" then return function(s,ev) return s.__scripts[ev] end end
    if k=="HookScript" then return function(s,ev,f) local old=s.__scripts[ev]; s.__scripts[ev]=function(...) if old then old(...) end return f(...) end end end
    if k=="SetAlpha" then return function(s,v) s.__alpha=v end end
    if k=="Show" then return function(s) s.__shown=true; rawset(s,"__hidden",false); if s.__scripts.OnShow then s.__scripts.OnShow(s) end end end
    if k=="Hide" then return function(s) s.__shown=false; rawset(s,"__hidden",true) end end
    if k=="IsShown" then return function(s) return s.__shown end end
    if k=="GetHeight" then return function(s) return s.__h end end
    if k=="SetText" then return function(s,v) s.__text=v end end
    if k=="SetTexture" then return function(s,v) s.__tex=v end end
    if k=="GetText" then return function(s) return s.__text end end
    if k=="SetFont" then return function() return true end end
    if k=="GetFont" then return function() return "Fonts\\2002.TTF" end end
    if k=="GetPoint" then return function() return "CENTER",nil,"CENTER",0,0 end end
    if k=="GetFrameLevel" then return function() return 1 end end
    if k=="CreateTexture" then return function() return Stub("tex") end end
    if k=="CreateFontString" then return function() return Stub("fs") end end
    return function() return nil end
  end})
end
CreateFrame=function(t) return Stub(t) end
UIParent=Stub("UIParent"); GameTooltip=Stub("GT"); UISpecialFrames={}
STANDARD_TEXT_FONT="Fonts\\FRIZQT__.TTF"; SlashCmdList={}
ITEM_QUALITY_COLORS={[4]={r=0.6,g=0.2,b=0.9}}
UnitLevel=function() return 30 end
getfenv=getfenv or function() return _G end
__LATE={} -- 나중에 서버에서 온 이름 (테스트가 채운다)
GetItemInfo=function(id) if __LATE[id] then return __LATE[id],"|Hitem:"..id.."|h",3 end if id%2==0 then return "Item"..id,"|Hitem:"..id.."|h",4,20,15,"Armor","Plate",1,"INVTYPE_HEAD",1234 end end
local AN={[1583]="Blackrock Spire",[796]="Scarlet Monastery",[2557]="Dire Maul"}; C_Map={GetAreaInfo=function(id) return AN[id] or ("Area"..id) end}
ATLASLOOT_DUNGEON_COLOR={1,1,1,1}; ATLASLOOT_RAID20_COLOR={1,1,1,1}
FACTION_HORDE="Horde"; FACTION_ALLIANCE="Alliance"
UnitFactionGroup=function() return "Alliance" end
C_Seasons=nil
-- AtlasLoot minimal
AtlasLoot_DIFF={NORMAL={loc="Normal",short="n",id=1}}
local AL=setmetatable({},{__index=function(_,k) return k end})
AtlasLoot={Locales=AL, IngameLocales=AL, FOREVER_VERSION_NUM=4, CLASSIC_VERSION_NUM=1,
  Data={ContentPhase={IsActive=function() return true end}, AutoSelect={AddInstanceTable=function() end},
        Droprate={GetData=function(_,n,i) if n==261306 and i==270227 then return 12.5 end end}},
  Button={CreateFormatTable=function(_,t) return t end},
  Loader={IsMapsModuleAviable=function() return false end},
  db={showLvlRange=true, ContentPhase={}}, DIFFICULTY=AtlasLoot_DIFF,
}
function AtlasLoot:GameVersion_LT(v) return false end
function AtlasLoot:GetGameVersion() return 4 end
function AtlasLoot.ReturnForGameVersion(a,b) return a end
ATLASLOOT_DUNGEON_COLOR="ATLASLOOT_DUNGEON_COLOR"
ATLASLOOT_IT_AMOUNT1="ATLASLOOT_IT_AMOUNT1"
ATLASLOOT_RAID20_COLOR="ATLASLOOT_RAID20_COLOR"
-- 다른 모듈(전문기술/평판/PvP/수집품)을 불러올 때 필요한 값
ATLASLOOT_IT_AMOUNT2="ATLASLOOT_IT_AMOUNT2"
AtlasLoot.BC_VERSION_NUM=2; AtlasLoot.WRATH_VERSION_NUM=3
GENERAL="General"
-- Forever 클라이언트: 클래식(1)과 Forever(4) 콘텐츠만 있다 (원본 Init.lua CLIENT_CONTENT)
local HAS={[1]=true,[4]=true}
function AtlasLoot:GameVersion_GE(v, ret, retFalse) if HAS[v] then return ret or true end return retFalse end
function AtlasLoot:GameVersion_LT(v, ret, retFalse) if not HAS[v] then return ret or true end return retFalse end
function AtlasLoot:GetRetByFaction(horde, alliance) return UnitFactionGroup("player")=="Horde" and horde or alliance end
AtlasLoot.IS_SOD=false
ATLASLOOT_IT_HORDE=901; ATLASLOOT_IT_ALLIANCE=902
AtlasLoot.ItemTags=setmetatable({},{__index=function() return function() end end})
AtlasLoot.Compat=setmetatable({},{__index=function() return function() end end})
-- 전문기술/세트 데이터 흉내: 주문 ID → 만들어지는 아이템, 세트 ID → 부위
AtlasLoot.Data.Profession={
  GetColorSkillRankNoSpell=function(a,b,c) return "" end,
  GetCreatedItemID=function(spellID) if spellID%3~=0 then return spellID*2 end end, -- 3의 배수는 아이템 없는 주문(마법부여처럼)
  GetSpellDescriptionWithRank=function(spellID) return "Skill ("..(spellID%300)..")" end,
  SortBySkill=function() end, -- 원본 13392 부터 제작 표가 불러올 때 부른다
  GetIcon=function() return 136240 end, -- 실제 클라이언트는 파일 ID
  GetChatLink=function(spellID) return "|Henchant:"..spellID.."|h" end,
}
AtlasLoot.Data.ItemSet={
  GetSetName=function(id) return "Set"..id end,
  GetSetItems=function(id) return {id*10+2, id*10+4, id*10+6} end,
  GetSetIcon=function() return 132631 end, -- 실제 클라이언트는 파일 ID
  GetSetDescriptionString=function(id) return "Plate | iLvlAvg: 65" end,
}
AtlasLoot.Data.Requirements={GetPvPRankName=function() return "Rank" end, GetPvPRankIcon=function() return 0 end}
GetSpellInfo=function(id) return "Spell"..id, nil, 136243 end
GetFactionInfoByID=function(id) return "Faction"..id end
for i=1,8 do _G["FACTION_STANDING_LABEL"..i]="Standing"..i end
RAID_CLASS_COLORS=setmetatable({},{__index=function() return {r=1,g=1,b=1,colorStr="ffffffff"} end})
