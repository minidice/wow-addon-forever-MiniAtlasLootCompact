-- AtlasLoot Continued 의 데이터를 읽어서 화면용 목록으로 바꾸는 부분.
-- 원본 데이터는 그대로 두고 읽기만 합니다.
local _, ns = ...
local Data = {}
ns.Data = Data

local type, pairs, ipairs, pcall, tostring, tonumber = type, pairs, ipairs, pcall, tostring, tonumber
local sort, tinsert, format = table.sort, table.insert, string.format

-- ---------------------------------------------------------------------------
-- 탭 = 원본 모듈 하나. 칸 이름과 정렬 방식만 다르고 데이터 구조는 같다
--   (content = 왼쪽 칸, content.items[i] = 가운데 칸, items[i][난이도] = 오른쪽 칸)
-- ---------------------------------------------------------------------------
local L = ns.L
Data.TABS = {
	{ key = "dungeons", module = "AtlasLootContinued_DungeonsAndRaids", moduleName = "Dungeons and Raids",
	  label = L.TAB_DUNGEONS, col1 = L.DUNGEONS, col2 = L.BOSSES, search = L.SEARCH,
	  sortByLevel = true, markNew = true, numbered = true },
	{ key = "crafting", module = "AtlasLootContinued_Crafting", moduleName = "Crafting",
	  label = L.TAB_CRAFTING, col1 = L.COL_PROFESSION, col2 = L.COL_CATEGORY },
	{ key = "factions", module = "AtlasLootContinued_Factions", moduleName = "Factions",
	  label = L.TAB_FACTIONS, col1 = L.COL_FACTION, col2 = L.COL_STANDING },
	{ key = "pvp", module = "AtlasLootContinued_PvP", moduleName = "PvP",
	  label = L.TAB_PVP, col1 = L.COL_PVP, col2 = L.COL_CATEGORY },
	{ key = "collections", module = "AtlasLootContinued_Collections", moduleName = "Collections",
	  label = L.TAB_COLLECTIONS, col1 = L.COL_COLLECTION, col2 = L.COL_CATEGORY },
}
Data.TAB_BY_KEY = {}
for _, t in ipairs(Data.TABS) do Data.TAB_BY_KEY[t.key] = t end

-- 지금 보고 있는 탭. 아래 함수들은 모두 이 탭의 모듈을 읽는다
Data.tab = Data.TABS[1]
Data.MODULE = Data.tab.module
function Data:SetTab(key)
	local t = self.TAB_BY_KEY[key] or self.TABS[1]
	self.tab = t
	self.MODULE = t.module
	return t
end

-- 화면의 탭은 그대로 두고 다른 탭의 모듈을 읽는 Data (전체 검색, 그 결과의 즐겨찾기 등록)
local byTab = {}
function Data.For(key)
	local t = Data.TAB_BY_KEY[key]
	if not t then return Data end
	byTab[key] = byTab[key] or setmetatable({ tab = t, MODULE = t.module }, { __index = Data })
	return byTab[key]
end

-- 이름 안의 지역 이름(클라이언트가 주는 영어)을 한글 지역명으로 바꾼다. 예: "Zul'Gurub Sets" -> "줄구룹 Sets"
local areaNames
function ns.LocalizeAreas(s)
	if not areaNames then
		areaNames = {}
		if C_Map and C_Map.GetAreaInfo then
			for id, kr in pairs(ns.AREA_KR) do
				local ok, name = pcall(C_Map.GetAreaInfo, id)
				if ok and type(name) == "string" and name ~= "" then tinsert(areaNames, { name, kr }) end
			end
			-- 긴 이름 먼저 ("Ahn'Qiraj Temple" 이 "Ahn'Qiraj" 보다 먼저)
			sort(areaNames, function(a, b) return #a[1] > #b[1] end)
		end
	end
	for _, a in ipairs(areaNames) do
		local i, j = s:find(a[1], 1, true)
		if i then s = s:sub(1, i - 1)..a[2]..s:sub(j + 1) end
	end
	return s
end

local FORMATS = {
	{ "^(.+) Sets$", "%s Sets" },
	{ "^Dungeon Set (.+)$", "Dungeon Set %s" },
	{ "^Season (.+)$", "Season %s" },
}

-- 영어 원문 -> 한글 (없으면 원문 그대로)
local function trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
function ns.T(en)
	if type(en) ~= "string" then return en end
	local KR = ns.KR
	local hit = KR[en] or KR[trim(en)]
	if hit then return hit end
	-- 원본이 이름 앞에 붙인 아이콘 표시("|A:QuestNormal:0:0|a Kolk", "|T133446:0|t Scorn")는 그대로 두고 이름만
	local icon, name = en:match("^(|[AT][^|]*|[at]%s*)(.+)$")
	if icon then return icon..ns.T(name) end
	-- "A - B" 처럼 이어 붙은 이름은 조각별로 번역
	if en:find(" %- ") then
		local parts = {}
		for part in (en.." - "):gmatch("(.-) %- ") do parts[#parts + 1] = KR[trim(part)] or trim(part) end
		return table.concat(parts, " - ")
	end
	-- 서식으로 만든 이름: "%s Sets", "Dungeon Set %s", "Season %s" (원본 AL 서식 문자열의 번역을 쓴다)
	for _, f in ipairs(FORMATS) do
		local part = en:match(f[1])
		local tpl = part and KR[f[2]]
		if tpl then return (tpl:gsub("%%s", (ns.LocalizeAreas(part):gsub("%%", "%%%%")))) end
	end
	return en
end
local T = ns.T

-- 색 코드 제거
local function plain(s)
	if type(s) ~= "string" then return s end
	return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end
ns.Plain = plain

-- 무작위 접미사("원숭이의" 등)가 붙는 장비. 게임이 애드온에 주는 툴팁에는 "<무작위 마법부여>" 줄이 없어서(2026-12-26 게임 확인) 번호로 둔다.
-- 원본 던전 · 공격대 드랍표의 아이템 중 45개. 아이템 번호만: 제작 주문 · PvP 세트 번호와 겹칠 수 있다.
-- [아이템] = 옵션 묶음, [옵션 묶음] = "열쇠=링크 번호 ..." : 게임 데이터 1.60.1.71619 의 ItemXBonusTree / ItemBonusTreeNode (wago.tools).
-- 링크 번호를 "item:번호::::::::::::1:링크 번호" 로 넣으면 게임이 그 옵션이 붙은 이름 · 능력치를 보여 준다
Data.RANDOM_ITEMS = {
	[862] = 5701, [9387] = 5657, [9388] = 5656, [9389] = 5655, [9390] = 5654, [9409] = 5710,
	[9410] = 5717, [9428] = 5709, [9455] = 5709, [9461] = 5720, [9640] = 5717, [10777] = 5708,
	[10783] = 5709, [10784] = 5711, [10785] = 5655, [10786] = 5656, [10787] = 5704, [10788] = 5657,
	[10795] = 5721, [10796] = 5707, [10800] = 5709, [10828] = 5705, [11118] = 5720, [11764] = 5692,
	[11765] = 5691, [11766] = 5690, [11767] = 5689, [11934] = 5704, [11945] = 5658, [11946] = 5658,
	[12527] = 5699, [12926] = 5719, [12952] = 5693, [12953] = 5693, [12960] = 5693, [13258] = 5709,
	[13386] = 5701, [13387] = 6070, [13409] = 5704, [18295] = 5697, [18319] = 5693, [18382] = 5697,
	[18529] = 5696, [18684] = 5698, [22225] = 5693,
}
Data.RANDOM_TREES = {
	[5654] = "eagle=12718 whale=12719 owl=12720 spirit=12730 stamina=12731 intellect=12729 arcaneWrath=12756 fieryWrath=12757 frozenWrath=12758 holyWrath=12759 shadowWrath=12761 magic=12734 healing=12735 arcaneProt=12740 fireProt=12741 frostProt=12742 natureProt=12743 shadowProt=12744 sorcerer=12745 elder=12746 channeler=12747 physician=12748 prophet=12749 hierophant=12750",
	[5655] = "eagle=12718 whale=12719 owl=12720 monkey=12721 bear=12722 gorilla=12723 falcon=12724 boar=12725 wolf=12726 tiger=12727 agility=12728 intellect=12729 spirit=12730 stamina=12731 strength=12732 power=12733 magic=12734 healing=12735 defense=12736 arcaneProt=12740 fireProt=12741 frostProt=12742 natureProt=12743 shadowProt=12744 arcaneWrath=12756 naturesWrath=12760 sorcerer=12745 elder=12746 channeler=12747 physician=12748 prophet=12749 hierophant=12750 bandit=12751 beast=12752 champion=12753",
	[5656] = "eagle=12718 whale=12719 owl=12720 monkey=12721 bear=12722 gorilla=12723 falcon=12724 boar=12725 wolf=12726 tiger=12727 agility=12728 intellect=12729 spirit=12730 stamina=12731 strength=12732 power=12733 magic=12734 healing=12735 arcaneProt=12740 fireProt=12741 frostProt=12742 natureProt=12743 shadowProt=12744 naturesWrath=12760 sorcerer=12745 elder=12746 channeler=12747 physician=12748 prophet=12749 hierophant=12750 bandit=12751 beast=12752 knight=12755",
	[5657] = "eagle=12718 whale=12719 owl=12720 monkey=12721 bear=12722 gorilla=12723 falcon=12724 boar=12725 wolf=12726 tiger=12727 agility=12728 intellect=12729 spirit=12730 stamina=12731 strength=12732 power=12733 magic=12734 healing=12735 arcaneProt=12740 fireProt=12741 frostProt=12742 natureProt=12743 shadowProt=12744 holyWrath=12759 physician=12748 prophet=12749 hierophant=12750 beast=12752 knight=12755 defense=12736 champion=12753 defender=12754",
	[5658] = "eagle=12718 whale=12719 owl=12720 monkey=12721 bear=12722 gorilla=12723 falcon=12724 boar=12725 wolf=12726 tiger=12727 agility=12728 intellect=12729 spirit=12730 stamina=12731 strength=12732 power=12733 arcaneProt=12740 fireProt=12741 frostProt=12742 natureProt=12743 shadowProt=12744 physician=12748 prophet=12749 hierophant=12750 beast=12752 knight=12755 champion=12753 defender=12754 sorcerer=12745 elder=12746 channeler=12747 bandit=12751 regeneration=12737 concentration=12738 eluding=12739",
	[5689] = "eagle=12945 whale=12946 owl=12947 monkey=12948 bear=12949 gorilla=12950 falcon=12951 boar=12952 wolf=12953 tiger=12954 agility=12956 intellect=12955 spirit=12957 stamina=12958 strength=12959 power=12960 magic=12961 healing=12962 arcaneRes=12963 fireProt=12964 frostProt=12965 natureProt=12966 shadowProt=12967 holyWrath=12968 physician=12969 prophet=12970 hierophant=12971 beast=12972 knight=12973 defense=12974 champion=12975 defender=12976",
	[5690] = "eagle=12945 whale=12946 owl=12947 spirit=12957 stamina=12958 intellect=12955 arcaneWrath=12977 fieryWrath=12978 frozenWrath=12979 holyWrath=12968 shadowWrath=12980 magic=12961 healing=12962 arcaneRes=12963 fireProt=12964 frostProt=12965 natureProt=12966 shadowProt=12967 sorcerer=12981 elder=12982 channeler=12983 physician=12969 prophet=12970 hierophant=12971",
	[5691] = "eagle=12945 whale=12946 owl=12947 monkey=12948 bear=12949 gorilla=12950 falcon=12951 boar=12952 wolf=12953 tiger=12954 agility=12956 intellect=12955 spirit=12957 stamina=12958 strength=12959 power=12960 magic=12961 healing=12962 arcaneRes=12963 fireProt=12964 frostProt=12965 natureProt=12966 shadowProt=12967 naturesWrath=12984 sorcerer=12981 elder=12982 channeler=12983 physician=12969 prophet=12970 hierophant=12971 bandit=12985 beast=12972 knight=12973",
	[5692] = "eagle=12945 whale=12946 owl=12947 monkey=12948 bear=12949 gorilla=12950 falcon=12951 boar=12952 wolf=12953 tiger=12954 agility=12956 intellect=12955 spirit=12957 stamina=12958 strength=12959 power=12960 magic=12961 healing=12962 defense=12974 arcaneRes=12963 fireProt=12964 frostProt=12965 natureProt=12966 shadowProt=12967 arcaneWrath=12977 naturesWrath=12984 sorcerer=12981 elder=12982 channeler=12983 physician=12969 prophet=12970 hierophant=12971 bandit=12985 beast=12972 champion=12975",
	[5693] = "arcaneRes=13098 frostRes=12986 natureRes=12987 shadowRes=12988 fireRes=12989",
	[5696] = "arcaneRes=12997 frostRes=12998 natureRes=12999 shadowRes=13000 fireRes=13001",
	[5697] = "arcaneRes=13002 frostRes=13003 natureRes=13004 shadowRes=13005 fireRes=13006",
	[5698] = "arcaneRes=13007 frostRes=13008 natureRes=13004 shadowRes=13009 fireRes=13011",
	[5699] = "eagle=13012 whale=13013 monkey=13014 bear=13015 boar=13016 wolf=13017 tiger=13018 agility=13019 stamina=13020 strength=13021 power=13022 beast=13023 bandit=13024 holyWrath=13025 champion=13026 defender=13027",
	[5701] = "eagle=13028 whale=13029 owl=13044 intellect=13045 spirit=13046 physician=13047 prophet=13048 hierophant=13049 sorcerer=13050 elder=13051 channeler=13052 magic=13053 healing=13054 arcaneRes=13002 frostRes=13003 natureRes=13004 shadowRes=13005 fireRes=13006 arcaneWrath=13084 fieryWrath=13085 frozenWrath=13086 naturesWrath=13087 shadowWrath=13088 holyWrath=13041",
	[5704] = "eagle=13012 whale=13013 owl=13089 spirit=13090 stamina=13020 intellect=13091 arcaneWrath=13057 fieryWrath=13058 frozenWrath=13059 holyWrath=13060 shadowWrath=13062 magic=13055 healing=13056 arcaneRes=13007 fireRes=13011 frostRes=13008 natureRes=13010 shadowRes=13009 sorcerer=13092 elder=13093 channeler=13094 physician=13096 prophet=13095 hierophant=13097",
	[5705] = "eagle=13012 whale=13013 owl=13089 monkey=13014 bear=13015 gorilla=13099 falcon=13100 boar=13016 wolf=13017 tiger=13018 agility=13019 intellect=13091 spirit=13090 stamina=13020 strength=13021 power=13022 arcaneRes=13007 fireRes=13011 frostRes=13008 natureRes=13010 shadowRes=13009 champion=13026 bandit=13024 magic=13101 healing=13102 defense=13103 holyWrath=13060 sorcerer=13104 elder=13105 channeler=13106 physician=13107 prophet=13108 hierophant=13109",
	[5707] = "eagle=13012 whale=13013 owl=13089 intellect=13091 spirit=13090 stamina=13020 arcaneProt=13177 fireProt=13178 frostProt=13179 natureProt=13180 shadowProt=13181 physician=13096 prophet=13095 hierophant=13097 sorcerer=13092 elder=13093 channeler=13094 magic=13055 healing=13056 arcaneWrath=13057 fieryWrath=13058 frozenWrath=13059 holyWrath=13060 naturesWrath=13061 shadowWrath=13062",
	[5708] = "eagle=13138 whale=13139 owl=13140 monkey=13141 bear=13142 gorilla=13144 falcon=13143 boar=13145 wolf=13146 tiger=13147 agility=13148 intellect=13149 spirit=13150 stamina=13151 strength=13152 power=13153 magic=13154 healing=13155 defense=13156 arcaneRes=13157 fireProt=13158 frostProt=13159 natureProt=13160 shadowProt=13161 arcaneWrath=13162 naturesWrath=13163 sorcerer=13164 elder=13165 channeler=13166 physician=13167 prophet=13168 hierophant=13169 bandit=13170 beast=13171 champion=13172",
	[5709] = "eagle=13012 whale=13013 owl=13089 monkey=13014 bear=13015 gorilla=13099 falcon=13100 boar=13016 wolf=13017 tiger=13018 agility=13019 intellect=13091 spirit=13090 stamina=13020 strength=13021 power=13022 magic=13055 healing=13056 defense=13103 arcaneProt=13177 fireProt=13178 frostProt=13179 natureProt=13180 shadowProt=13181 arcaneWrath=13057 naturesWrath=13061 sorcerer=13092 elder=13093 channeler=13094 physician=13096 prophet=13095 hierophant=13097 bandit=13024 beast=13023 champion=13026",
	[5710] = "eagle=13012 whale=13013 owl=13089 monkey=13014 bear=13015 gorilla=13099 falcon=13100 boar=13016 wolf=13017 tiger=13018 agility=13019 intellect=13091 spirit=13090 stamina=13020 strength=13021 power=13022 magic=13055 healing=13056 arcaneProt=13177 fireProt=13178 frostProt=13179 natureProt=13180 shadowProt=13181 naturesWrath=13061 sorcerer=13092 elder=13093 channeler=13094 physician=13096 prophet=13095 hierophant=13097 bandit=13024 beast=13023 knight=13182",
	[5711] = "eagle=13012 whale=13013 owl=13089 monkey=13014 bear=13015 gorilla=13099 falcon=13100 boar=13016 wolf=13017 tiger=13018 agility=13019 intellect=13091 spirit=13090 stamina=13020 strength=13021 power=13022 arcaneProt=13177 fireProt=13178 frostProt=13179 natureProt=13180 shadowProt=13181 bandit=13024 beast=13023 knight=13182",
	[5717] = "eagle=13012 whale=13013 monkey=13014 bear=13015 boar=13016 wolf=13017 tiger=13018 agility=13019 stamina=13020 strength=13021 power=13022 arcaneProt=13177 fireProt=13178 frostProt=13179 natureProt=13180 shadowProt=13181 holyWrath=13060 beast=13023 knight=13182 defense=13103 champion=13026 defender=13027",
	[5719] = "eagle=13200 whale=13201 owl=13202 intellect=13203 spirit=13204",
	[5720] = "eagle=13012 whale=13013 owl=13089 monkey=13014 bear=13015 gorilla=13099 falcon=13100 boar=13016 wolf=13017 tiger=13018 agility=13019 intellect=13091 spirit=13090 stamina=13020 strength=13021 power=13022 arcaneProt=13177 fireProt=13178 frostProt=13179 natureProt=13180 shadowProt=13181 physician=13096 prophet=13095 hierophant=13097 beast=13023 knight=13182 champion=13026 defender=13027 sorcerer=13092 elder=13093 channeler=13094 bandit=13024 regeneration=13063 concentration=13064 eluding=13205",
	[5721] = "eagle=13012 whale=13013 monkey=13014 bear=13015 boar=13016 wolf=13017 tiger=13018 agility=13019 stamina=13020 strength=13021 power=13022 beast=13023 bandit=13024 holyWrath=13025 champion=13026 defender=13027",
	[6070] = "eagle=13028 whale=13029 owl=13044 monkey=13030 bear=13031 gorilla=13777 falcon=13778 boar=13032 wolf=13033 tiger=13034 agility=13035 intellect=13045 spirit=13046 stamina=13036 strength=13037 power=13038 magic=13053 healing=13054 arcaneRes=13002 fireProt=13779 frostProt=13780 natureProt=13781 shadowProt=13782 naturesWrath=13783 sorcerer=13050 elder=13051 channeler=13052 physician=13047 prophet=13048 hierophant=13049 bandit=13040 beast=13039 knight=13784",
}
-- 그 아이템에 붙을 수 있는 옵션 { [열쇠] = 링크 번호 }
local randomOptions = {}
function Data.RandomOptions(itemID)
	local tree = Data.RANDOM_ITEMS[itemID]
	if not tree then return {} end
	if not randomOptions[tree] then
		local t = {}
		for k, v in (Data.RANDOM_TREES[tree] or ""):gmatch("(%w+)=(%d+)") do t[k] = tonumber(v) end
		randomOptions[tree] = t
	end
	return randomOptions[tree]
end
function Data.RandomLink(itemID, bonus) return format("item:%d::::::::::::1:%d", itemID, bonus) end

local function AL() return _G.AtlasLoot end

function Data:IsLoaded(module)
	module = module or self.MODULE
	local A = AL()
	return A and A.ItemDB and A.ItemDB.Storage and A.ItemDB.Storage[module] ~= nil
end

-- 지금 탭의 모듈(LoadOnDemand)을 불러온 뒤 callback(ok, err)
function Data:Load(callback)
	local module = self.MODULE
	local A = AL()
	if not A or not A.Loader then return callback(false, L.NO_ATLASLOOT) end
	if self:IsLoaded(module) then return callback(true) end
	local state = A.Loader:LoadModule(module, function() callback(Data:IsLoaded(module)) end)
	if state == "DISABLED" or state == "MISSING" or state == "INCOMPATIBLE" then
		return callback(false, tostring(state))
	end
	if state == "InCombat" then return callback(false, L.IN_COMBAT) end
	-- 일부 클라이언트는 콜백 없이 바로 로드가 끝난다. LoadAddOn 은 그 자리에서 끝나므로 여기서도 안 됐으면 실패
	-- (모듈이 없으면 nil, 그 밖에 INTERFACE_VERSION / DEP_MISSING / BANNED / CORRUPT 같은 이유가 그대로 온다)
	if self:IsLoaded(module) then callback(true)
	else callback(false, tostring(state or "MISSING")) end
end

local function contentType(c)
	local ok, name, index = pcall(c.GetContentType, c)
	if ok and name then return plain(name), index end
	return "Dungeons", nil
end

local function contentName(c, key)
	if type(c.name) == "string" then return plain(c.name) end
	local ok, name = pcall(c.GetName, c, true)
	if ok and name then return plain(name) end
	return key
end

local function storageOf(self)
	local A = AL()
	return A and A.ItemDB and A.ItemDB.Storage and A.ItemDB.Storage[self.MODULE]
end

-- 원본 창(GUI.lua LoadAtlasLootModule)과 같은 규칙: 이 클라이언트용 게임 버전이거나 0(모든 버전)인 항목만
local function visibleVersion(storage)
	local A = AL()
	local wanted = A.GetGameVersion and A:GetGameVersion() or nil
	if wanted == nil then return nil end
	if storage.GetAviableGameVersion then
		local ok, v = pcall(storage.GetAviableGameVersion, storage, wanted)
		if ok and v ~= nil then return v end
	end
	return wanted
end

local function isVisible(c, avail)
	return type(c) == "table" and type(c.items) == "table"
		and (avail == nil or c.gameVersion == avail or c.gameVersion == 0)
end

-- ---------------------------------------------------------------------------
-- 원본에 없는 왼쪽 칸 페이지. 다른 파일이 Data.AddPage 로 등록한다 (지금은 Extra_Unreleased.lua).
-- 등록한 파일만 지우면 페이지도 사라진다.
--   page = { key = "__page:...", en = 문자열|함수, name = 문자열|함수 (화면 이름), group = 원본 묶음 영어 이름
--            (그 묶음 끝에, 없으면 맨 아래 새 묶음), isNew = bool,
--            with = 원본 칸 키 (그 칸이 있는 묶음 끝에. group 보다 먼저), replaces = { [원본 칸 키] = true } (그 칸의 세트가 모두 이 페이지에 있으면 목록에서 뺀다),
--            takes = { [원본 칸 키] = { [세트 번호] = true } } (그 칸에서 이 세트 줄만 뺀다),
--            rows = 함수 -> { { en =, kr =, items = { { itemID =, note = 아이템 줄 아래 글, made = 만드는 아이템 }, ... } }, ... } }
--                   items 대신 sets = { { 칸 번호, 세트 번호, 묶음 번호, 역할/던전 }, ... } (Data.EXTRA 와 같은 모양)
-- ---------------------------------------------------------------------------
Data.PAGES = {}
function Data.AddPage(module, page)
	Data.PAGES[module] = Data.PAGES[module] or {}
	tinsert(Data.PAGES[module], page)
end
local function value(v) if type(v) == "function" then return v() end return v end
local function pageOf(self, key)
	for _, p in ipairs(Data.PAGES[self.MODULE] or {}) do
		if p.key == key then return p end
	end
end
-- 페이지의 가운데 칸 줄들. 한 번 만들어 둔다 (진영처럼 접속 중에 안 바뀌는 것만 쓴다).
-- page.ready() 가 false 면(예: 아직 진영을 모름) 이번 것은 쓰고 저장하지 않는다
local function pageRows(p)
	if p._rows then return p._rows end
	local ok, rows = pcall(p.rows)
	if not ok and not p._warned then
		p._warned = true
		print("|cffffd100Mini AtlasLoot Compact|r "..tostring(p.key)..": "..tostring(rows))
	end
	rows = ok and type(rows) == "table" and rows or {}
	if ok and (not p.ready or p.ready()) then p._rows = rows end
	return rows
end

-- 원본 칸 c 에 있는 세트 번호 { [세트 번호] = true } (모든 줄, 모든 난이도)
function Data.SetsOfContent(c)
	local out = {}
	for _, b in ipairs(type(c) == "table" and c.items or {}) do
		for d, rows in pairs(type(b) == "table" and b or {}) do
			if type(d) == "number" and type(rows) == "table" then
				for _, e in ipairs(rows) do
					if type(e) == "table" and type(e[2]) == "number" then out[e[2]] = true end
				end
			end
		end
	end
	return out
end

-- 등록한 페이지가 이 원본 칸을 대신하는지. 원본 칸에 그 페이지에 없는 세트가 생기면 다시 보여 준다
local function replaced(self, key, c)
	for _, p in ipairs(Data.PAGES[self.MODULE] or {}) do
		if p.replaces and p.replaces[key] then
			local have = {}
			for _, r in ipairs(pageRows(p)) do
				for _, s in ipairs(r.sets or {}) do have[s[2]] = true end
			end
			for id in pairs(Data.SetsOfContent(c)) do
				if not have[id] then return false end
			end
			return true
		end
	end
	return false
end

-- 맨 아래 공용 목록 줄의 키 앞부분, 탭(모듈)마다 찾은 공용 목록, 가운데 칸 한 줄 만들기 (아래에서 정의)
local SHARED_PREFIX = "__shared:"
local sharedByModule = {}
local bossEntry, addedRows

-- 왼쪽 칸 목록. { {header=true, text=...}, {key=..., kr=..., en=..., level={a,b,c}, isNew=bool, numBosses=n}, ... }
function Data:BuildContentList()
	local A = AL()
	local storage = storageOf(self)
	local ok, order = pcall(A.ItemDB.GetModuleList, A.ItemDB, self.MODULE)
	if not ok or not storage or type(order) ~= "table" then return {} end
	local avail = visibleVersion(storage)
	local tab = self.tab

	local groups, groupOrder, groupIndex = {}, {}, {}
	for i = 1, #order do
		local key = order[i]
		local c = storage[key]
		-- 클래식 페이지와 그 Forever 복사본("Darkmoon" / "DarkmoonForever")이 둘 다 보이면 Forever 쪽만 둔다
		local twin = storage[key.."Forever"]
		if isVisible(c, avail) and not isVisible(twin, avail) and not replaced(self, key, c) then
			local typ, typIndex = contentType(c)
			if not groups[typ] then
				groups[typ] = {}
				tinsert(groupOrder, typ)
				groupIndex[typ] = typIndex or (1000 + #groupOrder)
			end
			local en = contentName(c, key)
			local kr = T(en)
			-- 클래식 던전: 이름 앞부분이 클라이언트 지역명이면 한글 지역명으로 바꾼다
			local areaKR = c.MapID and ns.AREA_KR[c.MapID]
			if areaKR and not ns.KR[en] then
				local okA, area = pcall(C_Map.GetAreaInfo, c.MapID)
				if okA and type(area) == "string" and en:sub(1, #area) == area then
					local rest = (en:sub(#area + 1):gsub("^%s*%-%s*", ""))
					kr = rest ~= "" and (areaKR.." - "..T(rest)) or areaKR
				elseif kr == en then
					kr = areaKR
				end
			end
			-- 평판 페이지: 진영 ID 로 한글 이름
			if type(c.FactionID) == "number" and ns.FACTION_KR[c.FactionID] and kr == en then
				kr = ns.FACTION_KR[c.FactionID]
			end
			-- 원본 이름과 게임 이름이 다른 칸 (Data.CONTENT_KR, 한국어 화면만)
			if ns.KO and Data.CONTENT_KR[key] then kr = Data.CONTENT_KR[key] end
			-- 원본 이름 대신 쓰는 이름 (Data.CONTENT_NAMES, 두 언어 모두)
			if Data.CONTENT_NAMES[key] then kr = ns.L[Data.CONTENT_NAMES[key]] or kr end
			local lr = c.LevelRange
			tinsert(groups[typ], {
				key = key,
				en = en,
				kr = kr,
				mapID = type(c.MapID) == "number" and c.MapID or nil,
				level = (type(lr) == "table" and type(lr[2] or lr[1]) == "number") and lr or nil,
				-- 클래식 던전을 Forever 용으로 복사한 항목은 키가 ...Forever 로 끝난다. 그 밖의 것은 Forever 신규 콘텐츠
				-- 다른 탭은 원본이 Forever 신규 페이지에 붙인 표시(ForeverOnly / NewPage)를 쓴다
				isNew = (tab.markNew and not key:find("Forever$")) or ((not tab.markNew) and (c.ForeverOnly or c.NewPage) and true) or false,
				numBosses = #c.items,
			})
		end
	end

	if tab.sortByLevel then
		-- 레벨순: 권장 최소 → 권장 최대 → 원본 등록 순서. 레벨 범위가 없는 항목(데이터 미완성)은 묶음 맨 끝
		local NOLEVEL = math.huge
		local function lv(d, i)
			local v = d.level and (d.level[i] or d.level[1])
			return type(v) == "number" and v or NOLEVEL
		end
		-- 같은 MapID 를 쓰는 던전(붉은십자군 수도원 4곳, 검은바위 첨탑 상·하층, 혈투의 전장 동·서·북)은
		-- 한 덩어리로 붙여서 보여준다. 덩어리는 그중 가장 낮은 레벨 자리에 놓이고, 안에서는 다시 레벨순.
		local function byLevel(a, b)
			if lv(a, 2) ~= lv(b, 2) then return lv(a, 2) < lv(b, 2) end
			if lv(a, 3) ~= lv(b, 3) then return lv(a, 3) < lv(b, 3) end
			return a.order < b.order
		end
		for _, typ in ipairs(groupOrder) do
			local g = groups[typ]
			for i, d in ipairs(g) do d.order = i end
			local series = {}
			for _, d in ipairs(g) do
				if d.mapID then
					series[d.mapID] = series[d.mapID] or {}
					tinsert(series[d.mapID], d)
				end
			end
			for _, members in pairs(series) do
				if #members > 1 then
					sort(members, byLevel)
					for n, d in ipairs(members) do
						d.lead = members[1]
						d.seriesPos, d.seriesSize = n, #members
					end
				end
			end
			sort(g, function(a, b)
				local la, lb = a.lead or a, b.lead or b
				if la ~= lb then return byLevel(la, lb) end
				return byLevel(a, b)
			end)
			for _, d in ipairs(g) do d.lead = nil end
			g.minLevel = lv(g[1], 2)
		end
		-- 묶음도 가장 낮은 레벨 순 (던전 → 공격대). 레벨이 하나도 없는 묶음은 뒤로
		local gIndex = {}
		for i, typ in ipairs(groupOrder) do gIndex[typ] = i end
		sort(groupOrder, function(a, b)
			local la, lb = groups[a].minLevel, groups[b].minLevel
			if la ~= lb then return la < lb end
			return gIndex[a] < gIndex[b]
		end)
	else
		-- 원본 창과 같은 순서: 묶음은 원본 AddContentType 순서, 묶음 안은 원본 등록 순서
		sort(groupOrder, function(a, b) return groupIndex[a] < groupIndex[b] end)
	end

	-- 여러 던전(서로 다른 MapID, MapID 가 없으면 서로 다른 칸)이 같이 쓰는 원본 목록(예: 던전 10곳의 "열쇠")은
	-- 각 던전에서 빼고 목록 맨 아래 "기타 목록" 묶음에 한 줄로 둔다. 원본은 같은 Lua 테이블을 여러 칸에 붙인다.
	-- 한 던전의 여러 칸만 같이 쓰는 목록(혈투의 전장 동·서·북의 "도서")은 그 던전 것이라 그대로 둔다.
	local shared = { tables = {}, order = {} }
	local count, seenAt, firstAt, order = {}, {}, {}, {}
	for _, typ in ipairs(groupOrder) do
		for _, d in ipairs(groups[typ]) do
			local place = d.mapID or d.key
			for i, t in ipairs(storage[d.key].items) do
				if type(t) == "table" then
					if not firstAt[t] then
						firstAt[t] = { d.key, i }
						seenAt[t] = {}
						count[t] = 0
						tinsert(order, t)
					end
					if not seenAt[t][place] then
						seenAt[t][place] = true
						count[t] = count[t] + 1
					end
				end
			end
		end
	end
	for _, t in ipairs(order) do
		-- 보스 표가 아니라 덧붙인 목록(ExtraList: 열쇠 등)만. 보스가 던전에서 사라지면 안 된다
		if count[t] > 1 and t.ExtraList then
			local vkey = SHARED_PREFIX..firstAt[t][1]..":"..firstAt[t][2]
			shared.tables[t] = vkey
			tinsert(shared.order, { vkey = vkey, key = firstAt[t][1], index = firstAt[t][2], places = count[t] })
		end
	end
	sharedByModule[self.MODULE] = shared

	-- 원본에 없는 페이지 (Data.AddPage): 지정한 묶음 끝에, 없으면 맨 아래 새 묶음
	for _, p in ipairs(Data.PAGES[self.MODULE] or {}) do
		local okE, en = pcall(value, p.en)
		local okN, kr = pcall(value, p.name)
		-- 페이지 하나가 잘못돼도 나머지 목록은 그대로 (그 페이지만 뺀다)
		if okE and type(en) == "string" then
			local typ = p.group or "Added pages"
			for _, t in ipairs(p.with and groupOrder or {}) do
				for _, d in ipairs(groups[t]) do if d.key == p.with then typ = t end end
			end
			if not groups[typ] then
				groups[typ] = {}
				tinsert(groupOrder, typ)
			end
			tinsert(groups[typ], { key = p.key, en = en, kr = (okN and type(kr) == "string") and kr or en,
				isNew = p.isNew and true or false, numBosses = #pageRows(p), page = true })
		end
	end

	local list = {}
	for _, typ in ipairs(groupOrder) do
		tinsert(list, { header = true, text = T(typ), en = typ, count = #groups[typ] })
		for _, d in ipairs(groups[typ]) do tinsert(list, d) end
	end
	if #shared.order > 0 then
		tinsert(list, { header = true, text = ns.L.EXTRA, en = "Other", count = #shared.order })
		for _, s in ipairs(shared.order) do
			local c = storage[s.key]
			local e = bossEntry(c, s.index, c.items[s.index])
			tinsert(list, { key = s.vkey, en = e.en, kr = e.kr, isNew = false, numBosses = 1, shared = true, places = s.places })
		end
	end
	return list
end
-- 예전 이름 (던전 탭)
Data.BuildDungeonList = Data.BuildContentList

-- 맨 아래 공용 목록 줄의 키 -> 원본 칸 키, 그 안의 번호 (키 자체에 적혀 있어 목록을 다시 만들지 않아도 된다)
local function resolve(key)
	if type(key) == "string" and key:sub(1, #SHARED_PREFIX) == SHARED_PREFIX then
		local owner, index = key:sub(#SHARED_PREFIX + 1):match("^(.+):(%d+)$")
		if owner then return owner, tonumber(index) end
	end
	return key, nil
end
Data.ResolveKey = resolve

function Data:GetContent(key)
	local storage = storageOf(self)
	return storage and storage[(resolve(key))]
end

-- 이 탭에서 맨 아래로 옮긴 공용 목록 { [원본 테이블] = 공용 줄 키 }
function Data:SharedTables()
	if not sharedByModule[self.MODULE] then self:BuildContentList() end
	local s = sharedByModule[self.MODULE]
	return s and s.tables or {}
end

-- 보스 한글 이름: 게임 이름 표(NPC 번호, ns.NPC_KR) → 사전(ns.T). 앞뒤 빈칸은 뺀다
function Data.BossName(b, en)
	local id = type(b.npcID) == "table" and b.npcID[1] or b.npcID
	local fixed = id and ns.NPC_KR and ns.NPC_KR[id]
	if fixed then return fixed end
	local kr = T(en)
	return type(kr) == "string" and trim(kr) or kr
end

-- 가운데 칸 한 줄 (원본 칸 c 의 i 번째 항목 b)
function bossEntry(c, i, b) -- luacheck: ignore (위에서 local 로 선언)
	local en = b.name
	if type(en) ~= "string" then
		local ok, n = pcall(c.GetNameForItemTable, c, i, true)
		en = ok and n or ("#"..i)
	end
	en = plain(en)
	local kr = Data.BossName(b, en)
	if type(b.nameFormat) == "string" then
		local pre = b.nameFormat:match("|c%x%x%x%x%x%x%x%x(.-):|r") or b.nameFormat:match("^(.-):")
		if pre and pre ~= "" then
			kr = T(plain(pre))..": "..kr
			en = plain(pre)..": "..en
		end
	end
	-- Level: 숫자, {최소, 최대}, 또는 999(해골 = 레벨 불명 보스)
	local level = b.Level
	if type(level) == "table" then
		level = (type(level[1]) == "number" and type(level[2]) == "number") and { level[1], level[2] } or nil
	elseif type(level) ~= "number" then
		level = nil
	end
	return {
		index = i, en = en, kr = kr,
		level = level,
		-- "rare" | "elite" | "quest" | ... (원본 ItemDB.lua SpecialMobList 와 같은 값)
		special = type(b.specialType) == "string" and b.specialType or nil,
		npcID = b.npcID,
		extra = b.ExtraList and true or false,
	}
end

-- 가운데 칸 목록. 일반 항목 먼저, 그다음 ExtraList(일반몹, 세트 등). 맨 아래로 옮긴 공용 목록(열쇠 등)은 빼고
function Data:BuildBossList(key)
	local p = pageOf(self, key)
	if p then
		local list = {}
		for i, r in ipairs(pageRows(p)) do tinsert(list, { index = i, en = r.en, kr = r.kr or r.en }) end
		return list
	end
	local c = self:GetContent(key)
	if not c then return {} end
	-- 맨 아래 공용 목록 줄: 그 목록 하나
	local _, sharedIndex = resolve(key)
	if sharedIndex then
		local b = c.items[sharedIndex]
		if type(b) ~= "table" then return {} end
		local e = bossEntry(c, sharedIndex, b)
		e.extra = false
		return { e }
	end
	local moved = self:SharedTables()
	local bosses, extras = {}, {}
	local rename = Data.ROW_NAMES[key]
	-- 원본에 없는 줄 (Data.EXTRA, Data.AddRows): 원본 줄 뒤 번호를 쓴다. below 면 "기타 목록" 아래에.
	-- hides 의 원본 줄은 빼고, at 이 있으면 그 뺀 줄 자리에 둔다
	local added, hidden, placed = addedRows(self, key, c), {}, {}
	for n, x in ipairs(added) do
		for _, t in ipairs(x.hides or {}) do hidden[t] = true end
		if x.at then placed[x.at] = placed[x.at] or {} tinsert(placed[x.at], n) end
	end
	local function addedEntry(n, x)
		return { index = #c.items + n, en = x.en, kr = x.name, added = true, extra = x.below and true or false }
	end
	local done = {}
	for i, b in ipairs(c.items) do
		if type(b) == "table" and hidden[b] then
			for _, n in ipairs(placed[b] or {}) do
				if not done[n] then
					done[n] = true
					local e = addedEntry(n, added[n])
					tinsert(e.extra and extras or bosses, e)
				end
			end
		elseif type(b) == "table" and not moved[b] then
			local entry = bossEntry(c, i, b)
			if rename and rename[entry.en] then entry.kr = ns.L[rename[entry.en]] end
			tinsert(entry.extra and extras or bosses, entry)
		end
	end
	for n, x in ipairs(added) do
		if not done[n] then
			local e = addedEntry(n, x)
			tinsert(e.extra and extras or bosses, e)
		end
	end
	local list = {}
	local numbered = self.tab.numbered
	for n, b in ipairs(bosses) do
		if numbered then b.num = n end
		tinsert(list, b)
	end
	if #extras > 0 then
		tinsert(list, { header = true, text = ns.L.EXTRA })
		for _, b in ipairs(extras) do tinsert(list, b) end
	end
	return list
end

-- ---------------------------------------------------------------------------
-- 난이도 (진영, 방어구 종류 등). 가운데 칸 항목마다 가진 난이도가 다르다
-- ---------------------------------------------------------------------------
local function playerFaction()
	local f = UnitFactionGroup and UnitFactionGroup("player")
	return f == "Horde" and "horde" or "alliance"
end

-- { {id=, en=, kr=, uname=}, ... } (id 순)
function Data:GetDifficulties(key, bossIndex)
	local storage = storageOf(self)
	local c = storage and storage[(resolve(key))]
	local b = c and c.items[bossIndex]
	if type(b) ~= "table" then return {} end
	local list = {}
	for d, v in pairs(b) do
		if type(d) == "number" and v ~= nil then
			local en = storage.GetDifficultyName and storage:GetDifficultyName(d)
			local uname = storage.GetDifficultyUName and storage:GetDifficultyUName(d)
			en = type(en) == "string" and plain(en) or tostring(d)
			tinsert(list, { id = d, en = en, kr = ns.DIFF_KR[en] or T(en), uname = uname })
		end
	end
	sort(list, function(x, y) return x.id < y.id end)
	return list
end

-- 처음 고를 난이도: 원본 LoadDifficulty → 내 진영 → 첫 번째
function Data:DefaultDifficulty(key, bossIndex, diffs)
	diffs = diffs or self:GetDifficulties(key, bossIndex)
	local c = self:GetContent(key)
	local load = c and c.LoadDifficulty
	for _, d in ipairs(diffs) do if d.id == load then return d.id end end
	local mine = playerFaction()
	for _, d in ipairs(diffs) do if d.uname == mine then return d.id end end
	return diffs[1] and diffs[1].id or load or 1
end

-- ---------------------------------------------------------------------------
-- 원본 Data 보조 기능 (전문기술 주문, 아이템 세트). 없으면 nil
-- ---------------------------------------------------------------------------
local function call(lib, fn, ...)
	local A = AL()
	local t = A and A.Data and A.Data[lib]
	local f = t and t[fn]
	if not f then return nil end
	local ok, a, b, c = pcall(f, ...)
	if ok then return a, b, c end
end
Data.Call = call

local function spellNameIcon(spellID)
	if C_Spell and C_Spell.GetSpellInfo then
		local ok, info = pcall(C_Spell.GetSpellInfo, spellID)
		if ok and type(info) == "table" then return info.name, info.iconID end
	end
	if GetSpellInfo then
		local ok, name, _, icon = pcall(GetSpellInfo, spellID)
		if ok then return name, icon end
	end
end

local function factionName(id)
	if C_Reputation and C_Reputation.GetFactionDataByID then
		local ok, info = pcall(C_Reputation.GetFactionDataByID, id)
		if ok and type(info) == "table" and info.name then return info.name end
	end
	if GetFactionInfoByID then
		local ok, name = pcall(GetFactionInfoByID, id)
		if ok and name then return name end
	end
end
ns.FactionName = factionName -- 평판 이름 (게임 언어), 모르면 nil

-- 세트 부위 아이템 ID 목록 (원본은 숫자, 가끔 "item:123:..." 문자열)
-- 역할별 부위가 따로 있는 세트(티어 0.5 등)는 원본 목록이 0 으로 나뉜다. part = 몇 번째 묶음 (없으면 전부)
-- 원본 세트 표(ItemSet.lua)에 없는 Forever 신규 던전 세트. 원본에 들어오면 원본 것을 쓴다.
-- 세트 번호·부위·레벨은 와우헤드 Forever 세트 목록 (2026-12-11), 드랍 던전은 원본 던전 드랍표.
--   [세트 번호] = { 영어 이름, 방어구 종류(영문 subType), 최소 레벨, 최대 레벨, { 부위 … }, 한글 이름 (비공식, 사용자 표기) }
Data.OWN_SETS = {
	[2133] = { "Rotmender's Raiment", "Cloth", 22, 24, { 286978, 286980, 271207, 271214, 286979 }, "부패치유사의 의복" },           -- 로데론의 폐허
	[2134] = { "Violet Sorcerer's Vestments", "Cloth", 32, 35, { 273051, 286988, 286987, 286989, 273044 }, "보랏빛 마술사의 예복" },   -- 달라란
	[2135] = { "Krol'dok Battlegear", "Plate", 45, 46, { 275006, 287014, 275005, 287013, 287012 }, "크롤도크 전투 장비" },         -- 크롤도크 보루
	[2136] = { "Defias Enforcer's Garb", "Leather", 53, 55, { 287019, 276741, 287020, 276746, 287021 }, "데피아즈단 집행자의 의복" },     -- 알카즈 감옥
}
local GetItemIconByID = (C_Item and C_Item.GetItemIconByID) or _G.GetItemIcon

-- Forever 티어 1 토큰 (Corrupted <부위> of the Warden/Sentinel/Harbinger): 누르면 아래에 직업별 티어 부위.
-- 원본 AtlasLoot 은 토큰과 세트(수집품 > 티어 세트 > 티어 1)를 따로 보여 주고 둘을 잇지 않는다. 부위 아이템은 원본 세트 표에서 읽는다.
-- 계열마다 세 직업, 세트 6개 (역할 = ForeverDungeonJournal TierSets.lua). 세트 부위 순서 = 머리, 어깨, 가슴, 장갑, 다리, 발 (와우헤드로 108개 확인, 2026-12-12)
local TIER1_SETS = {
	{ { "HUNTER", 2101 }, { "MAGE", 2098 }, { "DRUID", 2112, "HEALER" }, { "DRUID", 2113, "TANK" }, { "DRUID", 2114, "CASTER" }, { "DRUID", 2115, "MELEE" } }, -- Warden
	{ { "PALADIN", 2106, "MELEE" }, { "PALADIN", 2107, "HEALER" }, { "PALADIN", 2108, "TANK" }, { "ROGUE", 2099 }, { "PRIEST", 2104, "HEALER" }, { "PRIEST", 2105, "CASTER" } }, -- Sentinel
	{ { "WARRIOR", 2102, "MELEE" }, { "WARRIOR", 2103, "TANK" }, { "SHAMAN", 2109, "HEALER" }, { "SHAMAN", 2110, "MELEE" }, { "SHAMAN", 2111, "CASTER" }, { "WARLOCK", 2100 } }, -- Harbinger
}
-- [토큰 아이템] = { 부위 번호, 계열 }
Data.TIER_TOKENS = {
	[279031] = { 1, 1 }, [279032] = { 1, 2 }, [279033] = { 1, 3 }, -- Helm (오닉시아)
	[279028] = { 2, 1 }, [279029] = { 2, 2 }, [279030] = { 2, 3 }, -- Pauldrons (귀신 들린 카스리스)
	[279024] = { 3, 1 }, [279025] = { 3, 2 }, [279026] = { 3, 3 }, -- Chestguard (야생왕)
	[279034] = { 4, 1 }, [279035] = { 4, 2 }, [279036] = { 4, 3 }, -- Gloves (라부스와 달리사)
	[279037] = { 5, 1 }, [279038] = { 5, 2 }, [279039] = { 5, 3 }, -- Leggings (소냐 다크할로우)
	[279040] = { 6, 1 }, [279041] = { 6, 2 }, [279042] = { 6, 3 }, -- Boots (추적자 스틸윈드)
}
-- 혈투의 전장 "도서" 목록의 책: 누르면 책으로 얻는 아이템 (원본 Token.lua 의 도서 줄과 같다).
-- 원본 도서 목록은 쿠엘세라 칸을 막아 두고 포로르의 용 사냥 개론을 눌러야 보여 주는데, 우리는 원본 Token 표를 읽지 않는다.
--   [책] = { 얻는 아이템, 직업 (L.CLASS 키) 또는 설명 (L 키) }
Data.BOOK_TOKENS = {
	[18401] = { 18348, "BOOK_QUELSERRAR" }, -- Foror's Compendium of Dragon Slaying → Quel'Serrar (오닉시아의 둥지에서 벼린다)
	[18362] = { 18469, "PRIEST" },  -- Holy Bologna
	[18358] = { 18468, "MAGE" },    -- The Arcanist's Cookbook
	[18360] = { 18467, "WARLOCK" }, -- Harnessing Shadows
	[18356] = { 18465, "ROGUE" },   -- Garona: A Study on Stealth and Treachery
	[18364] = { 18470, "DRUID" },   -- The Emerald Dream
	[18361] = { 18473, "HUNTER" },  -- The Greatest Race of Hunters
	[18363] = { 18471, "SHAMAN" },  -- Frost Shock and You
	[18359] = { 18472, "PALADIN" }, -- The Light and How to Swing It
	[18357] = { 18466, "WARRIOR" }, -- Codex of Defense
}
-- 다크문 카드 묶음 (수집품 > 월드 이벤트 > 다크문 유랑단): 누르면 완성 카드와 카드 8장 (에이스 ~ 8).
-- 원본 페이지는 묶음만 두고 Token.lua 의 다크문 카드 줄(묶음 클릭)로 카드를 보여 준다. 그 줄 그대로.
--   [묶음] = { 완성 카드, { 에이스, 2, 3, 4, 5, 6, 7, 8 } }
Data.DECK_TOKENS = {
	[19228] = { 19288, { 19227, 19230, 19231, 19232, 19233, 19234, 19235, 19236 } }, -- Beasts Deck → Darkmoon Card: Blue Dragon
	[19257] = { 19287, { 19258, 19259, 19260, 19261, 19262, 19263, 19264, 19265 } }, -- Warlords Deck → Darkmoon Card: Heroism
	[19267] = { 19289, { 19268, 19269, 19270, 19271, 19272, 19273, 19274, 19275 } }, -- Elementals Deck → Darkmoon Card: Maelstrom
	[19277] = { 19290, { 19276, 19278, 19279, 19280, 19281, 19282, 19283, 19284 } }, -- Portals Deck → Darkmoon Card: Twisting Nether
}
-- 합치기 · 교환 아이템: 재료를 누르면 아래에 결과와 나머지 재료 (드랍하는 곳, 개수).
-- 원본은 같은 연결을 Token.lua 에 두는데 우리는 원본 Token 표를 읽지 않는다 (위 책 · 카드와 같다).
-- 원본과 다른 점: 갑옷제작 책은 합친 책을 도서관에 내야 도면을 준다, 타락한 파편은 원본에 없다, 부서진 목걸이의 호드 보상.
--   전부 와우헤드 Forever 아이템 · 퀘스트 페이지로 확인 (2026-12-22)
--   from  = 누르는 재료 { 아이템, 던전 (지역 번호 또는 영어 이름), 보스 영어 이름, 보스 NPC 번호 }
--   gives = 결과 { 아이템, 설명 (L.COMBINE 키), 진영 (한쪽만 받는 보상) }
--   mats  = 그 밖의 재료 { 아이템, 개수, 던전, 보스, NPC }
--   back  = 결과도 목록에 있어(열쇠) 그 줄을 눌러 재료를 본다
Data.COMBINES = {
	-- 술트라제: 줄파락 검 두 자루
	{ from = { { 11086, 1176, "Chief Ukorz Sandscalp", 7267 }, { 9379, 1176, "Antu'sul", 8127 } }, gives = { { 9372, "JOIN" } } },
	-- 고급 방어구제작 I · II · III: 합친 책(퀘스트 7649 ~ 7651)을 혈투의 전장 도서관에 → 도면 → 마력 깃든 토륨 갑옷
	{ from = { { 18780, "Dire Maul North", "King Gordok", 11501 }, { 18779, "Upper Blackrock Spire", "Goraluk Anvilcrack ", 10899 } },
		gives = { { 12727, "LIBRARY" }, { 12618, "CRAFT" } } },
	{ from = { { 18782, 2057, "Rattlegore", 11622 }, { 18781, 2017, "Crimson Hammersmith", 11120 } },
		gives = { { 12726, "LIBRARY" }, { 12619, "CRAFT" } } },
	{ from = { { 18784, "Lower Blackrock Spire", "Urok Doomhowl", 10584 }, { 18783, 2017, "Black Guard Swordsmith", 11121 } },
		gives = { { 12725, "LIBRARY" }, { 12620, "CRAFT" } } },
	-- 지하굴 파편 다섯 → 타락한 보석 (퀘스트 96265 시작) → 감시관의 브로치 (퀘스트 97252)
	{ from = { { 277172, "Barrow Deeps", "Chillhowl", 259867 }, { 277175, "Barrow Deeps", "Elder Tangleclaw", 259904 },
			{ 277174, "Barrow Deeps", "Khalith the Dreadspinner", 259902 }, { 277178, "Barrow Deeps", "Well of Sorrow", 259866 },
			{ 277179, "Barrow Deeps", "Amethrax", 259907 } },
		gives = { { 277154, "JOIN" }, { 277136, "QUEST" } }, mats = { { 12360, 2 }, { 16203, 1 }, { 277153, 1 } } },
	-- 잃어버린 역사의 지팡이 (울다만), 승천의 인장 (검은바위 첨탑)
	{ from = { { 7740, 1337 }, { 7741, 1337, "Revelosh", 6910 } }, gives = { { 7733, "JOIN" } }, back = true },
	{ from = { { 12219, "Lower Blackrock Spire", "Trash" }, { 12336, "Lower Blackrock Spire", "Highlord Omokk", 9196 },
			{ 12335, "Lower Blackrock Spire", "War Master Voone", 9237 }, { 12337, "Lower Blackrock Spire", "Overlord Wyrmthalak", 9568 } },
		gives = { { 12344, "QUEST" } }, back = true },
	-- 퀘스트 시작 아이템 → 연퀘 끝 보상
	{ from = { { 10441, 718, "Mutanus the Devourer", 3654 } }, gives = { { 10657, "CHAIN" }, { 10658, "CHAIN" } } },
	{ from = { { 7666, 1337, "Trash" } }, gives = { { 7673, "CHAIN", "alliance" }, { 7888, "CHAIN", "horde" } } },
	-- 전문 검투사의 징표 12개 → 최고검투사의 징표
	{ from = { { 18706, "Gurubashi Arena" } }, gives = { { 19024, "ARENA" } } },
	-- 고서 (불타는 평원에서 교환), 성서 (혈투의 전장 도서관에서 교환)
	{ from = { { 11733 } }, gives = { { 11642, "TRADE" } }, mats = { { 11754, 1 }, { 8411, 1 }, { 11952, 4 } } },
	{ from = { { 11732 } }, gives = { { 11622, "TRADE" } }, mats = { { 11754, 1 }, { 11752, 1, 1584, "Dark Coffer" }, { 8424, 1 } } },
	{ from = { { 11734 } }, gives = { { 11643, "TRADE" } }, mats = { { 11754, 1 }, { 11753, 1, 1584, "Dark Coffer" }, { 11564, 4 } } },
	{ from = { { 11736 } }, gives = { { 11644, "TRADE" } }, mats = { { 11754, 1 }, { 11751, 1, 1584, "Dark Coffer" }, { 11567, 4 } } },
	{ from = { { 11737 } }, gives = { { 11645, "TRADE1" }, { 11646, "TRADE1" }, { 11647, "TRADE1" }, { 11648, "TRADE1" }, { 11649, "TRADE1" } },
		mats = { { 11754, 1 }, { 11951, 4 }, { 11563, 4 } } },
	{ from = { { 18333 } }, gives = { { 18330, "TRADE" } }, mats = { { 18335, 1 }, { 14344, 4 }, { 12753, 2, 2057, "Trash" } } },
	{ from = { { 18334 } }, gives = { { 18331, "TRADE" } }, mats = { { 18335, 1 }, { 14344, 2 }, { 12735, 1, 2017, "Trash" } } },
	{ from = { { 18332 } }, gives = { { 18329, "TRADE" } }, mats = { { 18335, 1 }, { 14344, 2 }, { 12938, 2 } } },
}
Data.COMBINE_TOKENS = {} -- [재료 또는 결과 아이템] = COMBINES 의 묶음
for _, c in ipairs(Data.COMBINES) do
	for _, v in ipairs(c.back and c.gives or {}) do Data.COMBINE_TOKENS[v[1]] = c end
	for _, v in ipairs(c.from) do Data.COMBINE_TOKENS[v[1]] = c end
end
-- 재료 줄 설명: "던전 › 보스", 드랍하는 곳을 모르면 "재료 x4"
local function partNote(count, place, boss, npcID)
	local L = ns.L
	if type(place) == "number" then
		local ok, name = pcall(function() return ns.AREA_KR[place] or C_Map.GetAreaInfo(place) end)
		place = ok and name or nil
	elseif place then place = ns.T(place) end
	local s = place or L.COMBINE.PART
	if place and boss then s = s.." "..L.ARROW.." "..Data.BossName({ npcID = npcID }, boss) end
	if (count or 1) > 1 then s = s.." x"..count end
	return s
end
local function combinePieces(c, itemID)
	local L, out, isPart = ns.L, {}, false
	for _, v in ipairs(c.from) do if v[1] == itemID then isPart = true end end
	if isPart then
		local mine = playerFaction()
		for _, v in ipairs(c.gives) do
			if not v[3] or v[3] == mine then
				out[#out + 1] = { itemID = v[1], note = L.COMBINE[v[2]] }
			end
		end
	end
	-- part = 재료: 검색에는 넣지 않는다 (굴절의 상트라제를 찾았는데 우코르즈 아래에도 나오면 헷갈린다)
	for _, v in ipairs(c.from) do
		if v[1] ~= itemID then out[#out + 1] = { itemID = v[1], note = partNote(1, v[2], v[3], v[4]), part = true } end
	end
	for _, v in ipairs(c.mats or {}) do
		out[#out + 1] = { itemID = v[1], note = partNote(v[2], v[3], v[4], v[5]), part = true }
	end
	return out
end
-- 원본 줄 이름 바꾸기: [원본 페이지 키] = { [원본 영어 이름] = L 키 }. 원본이 이름을 바꾸면 저절로 원래대로
Data.ROW_NAMES = {
	DarkmoonForever = { Classic = "DECKS" }, -- 카드 묶음 넷이 든 줄이 "Classic"
}
function Data.TokenKey(itemID) return "tok"..itemID end
-- 눌러서 아래에 아이템을 펼치는 줄 (티어 토큰, 혈투의 전장 책, 다크문 카드 묶음, 합치기 · 교환 아이템). e = 줄 (아이템 번호만 줘도 된다).
-- noToken 줄은 펼치지 않는다 (퀘스트 시작 아이템으로 넣은 책: 얻는 아이템이 바로 아래 보상에 있다)
function Data.IsToken(e)
	local id = type(e) == "table" and e.itemID or e
	if type(e) == "table" and e.noToken then return false end
	return id ~= nil and (Data.TIER_TOKENS[id] or Data.BOOK_TOKENS[id] or Data.DECK_TOKENS[id] or Data.COMBINE_TOKENS[id]) ~= nil
end
-- 토큰이면 { { itemID =, note = "직업 · 역할" }, ... } (원본 세트 표에 없으면 빠진다), 아니면 nil
function Data.TokenPieces(itemID)
	local L = ns.L
	local b = itemID and Data.BOOK_TOKENS[itemID]
	if b then return { { itemID = b[1], note = L.CLASS[b[2]] or L[b[2]] } } end
	local d = itemID and Data.DECK_TOKENS[itemID]
	if d then
		local out = { { itemID = d[1], note = L.DECK_CARD } }
		for _, id in ipairs(d[2]) do out[#out + 1] = { itemID = id } end
		return out
	end
	local c = itemID and Data.COMBINE_TOKENS[itemID]
	if c then return combinePieces(c, itemID) end
	local t = itemID and Data.TIER_TOKENS[itemID]
	if not t then return nil end
	local out = {}
	for _, s in ipairs(TIER1_SETS[t[2]]) do
		local id = Data.SetItems(s[2])[t[1]]
		if id then out[#out + 1] = { itemID = id, note = L.CLASS[s[1]]..(s[3] and (" · "..L.ROLE[s[3]]) or "") } end
	end
	return #out > 0 and out or nil
end

function Data.SetItems(setID, part)
	local items = call("ItemSet", "GetSetItems", setID)
	if type(items) ~= "table" and Data.OWN_SETS[setID] then items = Data.OWN_SETS[setID][5] end
	if type(items) ~= "table" then return {} end
	local out, n = {}, 1
	for _, id in ipairs(items) do
		if type(id) == "string" then id = tonumber(id:match("item:(%d+)") or id) end
		if id == 0 then n = n + 1
		elseif type(id) == "number" and (part == nil or part == n) then out[#out + 1] = id end
	end
	return out
end

-- 세트 한 줄. setKey = 펼침 상태와 검색에 쓰는 이름 (역할 묶음마다 다르다)
local function setEntry(setID, index, part, role)
	local own = not call("ItemSet", "GetSetItems", setID) and Data.OWN_SETS[setID]
	if own then
		-- 이름: 한국어 화면은 표의 한글 이름, 그 밖에는 게임이 주는 세트 이름, 없으면 영어. 희귀 등급 색
		local okN, gameName = pcall(_G.GetItemSetInfo or function() end, setID)
		local name = (ns.KO and own[6]) or ((okN and type(gameName) == "string" and gameName ~= "") and gameName) or own[1]
		if role then name = name.." ("..role..")" end
		name = "|cff0070dd"..name.."|r"
		local armor = ns.KO and ns.SUBTYPE[own[2]] or own[2]
		local okI, icon = pcall(GetItemIconByID or function() end, own[5][1])
		return {
			setID = setID, part = part, setKey = part and (setID..":"..part) or setID, index = index,
			name = name, icon = okI and icon or nil,
			desc = armor.." | "..format(ns.L.SET_LEVELS, own[3], own[4]),
			count = #Data.SetItems(setID, part),
		}
	end
	local name = call("ItemSet", "GetSetName", setID, true) or ("Set "..setID)
	-- 역할은 세트 이름과 같은 등급 색으로 (원본 이름은 "|cff..이름|r")
	if role then
		local base = name:match("^(.*)|r$")
		name = base and (base.." ("..role..")|r") or (name.." ("..role..")")
	end
	return {
		setID = setID, part = part, setKey = part and (setID..":"..part) or setID, index = index,
		name = name,
		icon = call("ItemSet", "GetSetIcon", setID, true),
		desc = call("ItemSet", "GetSetDescriptionString", setID),
		count = #Data.SetItems(setID, part),
	}
end

-- ---------------------------------------------------------------------------
-- 원본에 없는 줄. Forever 티어 0.5 세트는 원본이 SoD 페이지(Collections/data-sod.lua)에만 넣어서
-- Forever 에서는 안 보인다. 세트 데이터(ItemSet.lua)는 Forever 에서도 불러오므로, 여기에는 세트 번호와
-- 부위 묶음 번호만 적는다 (아이템·이름·세트 효과는 원본과 게임이 준다).
-- 세트마다 0 으로 나뉜 묶음 중 Forever 에 있는 것만 (ForeverDungeonJournal 의 Forever 세트 목록과 대조).
-- 원본이 Forever 용 던전 세트 페이지(DungeonSetsForever)를 만들면 DungeonSets 가 안 보이게 되어 이 줄도 사라진다.
--   { 칸 번호(아이콘 보기 배치: 1~15 왼쪽, 16~30 오른쪽. 18줄이 한 화면에 들도록 빈칸 없이 9줄), 세트 번호, 묶음 번호, 역할 }
-- ---------------------------------------------------------------------------
Data.EXTRA = {
	AtlasLootContinued_Collections = {
		DungeonSets = {
			{ name = L.FOREVER_T05, en = "Dungeon Set 2 (Forever)", sets = {
				{ 1, 1778, 1, "MELEE" }, { 2, 1778, 2, "TANK" },                          -- 전사
				{ 3, 1673, 1, "MELEE" }, { 4, 1673, 2, "HEALER" }, { 5, 1673, 3, "TANK" }, -- 성기사
				{ 6, 1669, 1 },                                                             -- 사냥꾼
				{ 7, 1676, 1 },                                                             -- 도적
				{ 8, 1675, 1, "CASTER" }, { 9, 1675, 2, "HEALER" },                       -- 사제
				{ 16, 1679, 1, "CASTER" }, { 17, 1679, 2, "MELEE" }, { 18, 1679, 3, "HEALER" }, -- 주술사
				{ 19, 1671, 1 },                                                            -- 마법사
				{ 20, 1681, 1 },                                                            -- 흑마법사
				{ 21, 1667, 1, "CASTER" }, { 22, 1667, 2, "MELEE" }, { 23, 1667, 3, "HEALER" }, { 24, 1667, 4, "TANK" }, -- 드루이드
			} },
			-- 던전에서 모으는 티어 아닌 세트 (원본은 "기타 세트" 페이지에 방어구 종류별로 섞어 둠). 네 번째 칸 = 드랍 던전 (L.SET_PLACE)
			-- 성장 구간: 레벨 순. 2133~2136 은 Forever 신규 던전 세트 (Data.OWN_SETS)
			{ name = L.SETS_LEVELING, en = "Leveling Dungeon Sets", sets = {
				{ 1, 161, nil, "DEADMINES" },    -- Defias Leather 19-22
				{ 2, 162, nil, "WAILING" },      -- Embrace of the Viper 19-23
				{ 3, 2133, nil, "LORDAERON" },   -- Rotmender's Raiment 22-24
				{ 4, 2134, nil, "DALARAN" },     -- Violet Sorcerer's Vestments 32-35
				{ 5, 163, nil, "SCARLET" },      -- Chain of the Scarlet Crusade 35-44
				{ 6, 2135, nil, "KROLDOK" },     -- Krol'dok Battlegear 45-46
				{ 7, 2136, nil, "ALCAZ" },       -- Defias Enforcer's Garb 53-55
			} },
			{ name = L.SETS_SCHOLO, en = "Scholomance Sets", sets = {
				{ 1, 122 }, { 2, 121 }, { 3, 123 }, { 4, 124 }, -- Necropile Raiment / Cadaverous Garb / Bloodmail Regalia / Deathbone Guardian
			} },
			{ name = L.SETS_DUNGEON60, en = "Level 60 Dungeon Sets", sets = {
				{ 1, 81, nil, "STRATHOLME" },    -- The Postmaster
				{ 2, 520, nil, "DUNGEONS60" },   -- Ironweave Battlesuit
				{ 3, 1, nil, "BRD" },            -- The Gladiator
				{ 16, 65, nil, "LBRS" },         -- Spider's Kiss
				{ 17, 41, nil, "UBRS" },         -- Dal'Rend's Arms
			} },
		},
	},
}

-- 칸마다 원본에 없는 줄을 만드는 함수. 다른 파일이 Data.AddRows(module, fn) 로 등록한다 (지금은 Extra_ClassQuests.lua, Extra_MageScrolls.lua, Extra_Recipes.lua).
--   fn(content, key) -> { { en =, name =, below = bool (가운데 칸 "기타 목록" 아래에), place = 검색 머리글 앞 이름,
--                           hides = { 원본 c.items 의 표, ... } (그 원본 줄을 가운데 칸에서 뺀다), at = 원본 표 (뺀 그 줄 자리에 둔다),
--                           items = { { itemID =, note = } | { header = true, text =, icon = }, ... } }, ... } 또는 nil
-- 같은 줄을 여러 칸에 줄 때(같은 MapID 의 날개들) 같은 표를 돌려주면 아이템 검색에서 한 번만 나온다.
Data.ROWS = {}
-- 칸 키 -> 한글 이름 (원본 이름을 사전으로 바꾸면 안 되는 칸. 지금은 Extra_Raids.lua 의 MountHyjal)
Data.CONTENT_KR = {}
-- 칸 키 -> L 키 (원본 이름 대신 쓰는 이름, 두 언어 모두. 지금은 Extra_Vendors.lua 의 언더마인 무역상)
Data.CONTENT_NAMES = {}
function Data.AddRows(module, fn)
	Data.ROWS[module] = Data.ROWS[module] or {}
	tinsert(Data.ROWS[module], fn)
end

-- key 칸(원본 c)에 원본 줄 뒤로 붙는 줄들: Data.EXTRA 먼저, 그다음 Data.AddRows 순서
function addedRows(self, key, c) -- luacheck: ignore (위에서 local 로 선언)
	local rows = {}
	local byKey = self.EXTRA[self.MODULE]
	for _, x in ipairs(byKey and byKey[key] or {}) do tinsert(rows, x) end
	for _, fn in ipairs(Data.ROWS[self.MODULE] or {}) do
		local ok, r = pcall(fn, c, key)
		if ok and type(r) == "table" then
			for _, x in ipairs(r) do tinsert(rows, x) end
		end
	end
	return rows
end

-- key 칸의 bossIndex 번째 줄이 원본에 없는 줄이면 그 정의
function Data:ExtraEntry(key, bossIndex)
	if type(bossIndex) ~= "number" or resolve(key) ~= key then return nil end
	local c = self:GetContent(key)
	if not c or bossIndex <= #c.items then return nil end
	return addedRows(self, key, c)[bossIndex - #c.items]
end

-- 도안(제조법 아이템)이면 만들어지는 아이템 ID. 원본 Recipe 표: [도안] = { 전문기술, 숙련도, 제작 주문 }
local function recipeMade(itemID)
	local r = call("Recipe", "GetRecipeData", itemID)
	local spell = type(r) == "table" and r[3]
	if type(spell) ~= "number" or spell == 0 then return nil end
	local made = call("Profession", "GetCreatedItemID", spell)
	if type(made) == "number" and made ~= itemID then return made end
end
Data.RecipeMade = recipeMade

-- 이 줄이 내 진영에서 안 보이는 줄이면 nil, 아니면 (내 진영용으로 바뀐) 값 (원본 Button.lua 의 진영 처리와 같다)
local function factionValue(e, v)
	local H, A = _G.ATLASLOOT_IT_HORDE, _G.ATLASLOOT_IT_ALLIANCE
	if not H or not A then return v end
	local horde, alliance = e[H], e[A]
	if horde == nil and alliance == nil then return v end
	local mine = playerFaction()
	if mine == "alliance" and alliance == false then return nil end
	if mine == "horde" and horde == false then return nil end
	local own
	if mine == "horde" then own = horde else own = alliance end
	if type(own) == "number" then return own end
	return v
end

-- 아이템 목록. 항목 종류:
--   {itemID=, index=, dropRate=}               일반 아이템
--   {spellID=, itemID=만들어지는 아이템|nil, ...} 전문기술 주문
--   {setID=, name=, icon=, desc=, count=}       아이템 세트 (누르면 부위 펼침)
--   {header=true, text=, icon=}                 글자 줄 (예: "희귀 드랍", 평판 단계)
-- 반환: list 또는 nil, 오류문
function Data:BuildItemList(key, bossIndex, npcID, diff)
	local A = AL()
	local p = pageOf(self, key)
	if p then
		local r = pageRows(p)[bossIndex]
		if not r then return nil, "no boss" end
		-- 원본 배치 규칙에 맞춰 30칸(왼쪽 15, 오른쪽 15)씩 다음 페이지로: index = 페이지 * 100 + 칸
		local list = {}
		for _, s in ipairs(r.sets or {}) do
			tinsert(list, setEntry(s[2], s[1], s[3], s[4] and (ns.L.ROLE[s[4]] or ns.L.SET_PLACE[s[4]])))
		end
		for n, it in ipairs(r.items or {}) do
			local idx = math.floor((n - 1) / 30) * 100 + (n - 1) % 30 + 1
			tinsert(list, { itemID = it.itemID, index = idx, note = it.note, noToken = it.noToken, made = it.made or recipeMade(it.itemID) })
		end
		return list
	end
	local x = self:ExtraEntry(key, bossIndex)
	if x then
		local list = {}
		for _, s in ipairs(x.sets or {}) do
			-- 네 번째 칸: 역할(ROLE) 또는 드랍 던전(SET_PLACE)
			tinsert(list, setEntry(s[2], s[1], s[3], s[4] and (ns.L.ROLE[s[4]] or ns.L.SET_PLACE[s[4]])))
		end
		-- 아이템 목록 줄 (Data.AddRows): 원본 칸 번호 없이 flat = true.
		-- 아이콘 보기는 보스 아래 덧붙임처럼 머리글(전문기술)은 한 줄, 아이템은 두 칸씩 (BuildItemGrid)
		for _, it in ipairs(x.items or {}) do
			if it.header then
				tinsert(list, { header = true, text = it.text, en = it.en, icon = it.icon, section = it.section, flat = true })
			else
				tinsert(list, { itemID = it.itemID, note = it.note, noToken = it.noToken, made = recipeMade(it.itemID), flat = true })
			end
		end
		return list
	end
	local c = self:GetContent(key)
	if not c or not c.items[bossIndex] then return nil, "no boss" end
	diff = diff or self:DefaultDifficulty(key, bossIndex)
	local ok, tab, typ = pcall(A.ItemDB.GetItemTable, A.ItemDB, self.MODULE, (resolve(key)), bossIndex, diff)
	if not ok then return nil, tostring(tab) end
	if type(tab) ~= "table" then return nil, tostring(tab) end
	-- 원본 AddItemTableType 의 첫 칸: "Item" | "Profession" | "Set" | "Dummy"
	local kind = type(typ) == "table" and typ[1] or "Item"

	local rows = {}
	for _, e in ipairs(tab) do
		if type(e) == "table" and type(e[1]) == "number" then tinsert(rows, e) end
	end
	sort(rows, function(a, b) return a[1] < b[1] end)

	local Droprate = A.Data and A.Data.Droprate
	local list = {}
	local function addItem(itemID, index)
		local rate
		if Droprate and npcID then
			local okr, r = pcall(Droprate.GetData, Droprate, npcID, itemID)
			if okr then rate = r end
		end
		-- made = 도안이면 만들어지는 아이템 (바로 아래 줄에 따로 보여 준다)
		tinsert(list, { itemID = itemID, index = index, dropRate = rate, made = recipeMade(itemID) })
	end
	local function addSpell(spellID, index)
		local made = call("Profession", "GetCreatedItemID", spellID)
		made = type(made) == "number" and made or nil
		local name, icon = spellNameIcon(spellID)
		tinsert(list, {
			spellID = spellID, itemID = made, made = made, index = index,
			name = name, icon = call("Profession", "GetIcon", spellID) or icon,
			sub = call("Profession", "GetSpellDescriptionWithRank", spellID, true),
		})
	end
	-- 등록한 페이지로 옮긴 세트(page.takes)는 빼고, 같은 열의 아래 줄을 그만큼 올린다 (아이콘 보기에 빈 줄이 안 남게)
	local taken, gone = {}, {}
	for _, pg in ipairs(Data.PAGES[self.MODULE] or {}) do
		for id in pairs(pg.takes and pg.takes[key] or {}) do taken[id] = true end
	end
	local function addSet(setID, index)
		local col = math.floor(index / 100) * 2 + (index % 100 > 15 and 1 or 0)
		if taken[setID] then gone[col] = (gone[col] or 0) + 1 return end
		tinsert(list, setEntry(setID, index - (gone[col] or 0)))
	end

	for _, e in ipairs(rows) do
		local v = factionValue(e, e[2])
		if type(v) == "number" then
			if kind == "Profession" then addSpell(v, e[1])
			elseif kind == "Set" then addSet(v, e[1])
			else addItem(v, e[1]) end
		elseif type(v) == "string" then
			local text = e[4] or e[3]
			local fid, rep = v:match("^f(%d+)rep(%d+)")
			if fid then
				-- 평판 줄 "f529rep8" = 은빛 여명회 확고한 동맹
				local id = tonumber(fid)
				local name = ns.FACTION_KR[id] or (factionName(id) and T(factionName(id)))
				local standing = ns.STANDING[tonumber(rep)] or ""
				local t = name and (name.." - "..standing) or standing
				tinsert(list, { header = true, text = t, icon = "Achievement_Reputation_01", index = e[1], factionID = tonumber(fid) })
			elseif v:match("^set%d+") then
				addSet(tonumber(v:match("^set(%d+)")), e[1])
			elseif v:match("^prof%d+") then
				addSpell(tonumber(v:match("^prof(%d+)")), e[1])
			elseif type(text) == "string" and text ~= "" then
				tinsert(list, { header = true, text = T(plain(text)), en = plain(text), icon = v, index = e[1] })
			elseif v:match("^i(%d+)") then
				addItem(tonumber(v:match("^i(%d+)")), e[1])
			end
		end
	end
	-- 원본에 없는 줄 가운데 perBoss 인 것(던전 공용 도안)은 보스마다 전리품 아래에도 한 번 더 (일반몹·세트 같은 덧붙인 목록은 빼고).
	-- 보스 전리품 위에 "전리품", 그 아래에 줄 이름 머리글. 이 항목들은 tail = true (원본 배치 밖, 아이템 검색에서는 뺀다)
	local b = c.items[bossIndex]
	if type(b) == "table" and not b.ExtraList and resolve(key) == key then
		local rowsHere = addedRows(self, key, c)
		-- 덧붙임 줄이 moved 로 표시한 도안(원본이 한두 보스 표에만 올린 공용 묶음, 예: 스니드 표의 Plans: Veteran's Gloves)은
		-- 보스 전리품에서 빼고 아래 덧붙임에만 둔다 (그 보스만 떨구는 것처럼 보이지 않게). 칸 번호 자리는 빈칸으로 남는다
		-- 원본이 도안 대신 그 도안으로 만드는 아이템을 보스 표에 올린 것도 (가죽 투구 여섯 개: 여러 던전 보스 표에 같은 투구) 같은 공용 드랍이라
		-- 전리품에서 빼고 아래 덧붙임에 그 도안을 둔다
		local moved, madeBy = {}, {}
		for _, x in ipairs(rowsHere) do
			if x.perBoss then
				for _, it in ipairs(x.items or {}) do
					if it.itemID and not it.header then
						if it.moved then moved[it.itemID] = true end
						local m = recipeMade(it.itemID)
						if m and m ~= it.itemID then madeBy[m] = it.itemID end
					end
				end
			end
		end
		local taken = {} -- 이 보스 표에서 뺀 것(도안): 레벨 단계가 달라도 아래 덧붙임에는 둔다
		if next(moved) or next(madeBy) then
			for i = #list, 1, -1 do
				local e = list[i]
				if e.itemID and not e.spellID then
					if moved[e.itemID] then taken[e.itemID] = true table.remove(list, i)
					elseif madeBy[e.itemID] then taken[madeBy[e.itemID]] = true table.remove(list, i) end
				end
			end
		end
		-- 그 밖에 이 보스 전리품에 이미 있는 아이템은 덧붙임에서 뺀다. 비게 된 전문기술 머리글도 뺀다
		local own = {}
		for _, e in ipairs(list) do if e.itemID then own[e.itemID] = true end end
		local tail = {}
		for _, x in ipairs(rowsHere) do
			if x.perBoss and x.items and #x.items > 0 then
				-- forBoss: 이 보스 레벨에 맞는 숙련도 단계만 (Extra_Recipes.lua). 이 보스 표에서 옮긴 것은 단계와 상관없이
				local mine = x.forBoss and x.forBoss(x, b) or x.items
				local keep = {}
				for _, it in ipairs(mine) do keep[it] = true end
				local part, head = {}, nil
				for _, it in ipairs(x.items) do
					if not keep[it] and not (it.itemID and taken[it.itemID]) then
						-- 이 보스 것이 아님
					elseif it.header then
						head = { header = true, text = it.text, en = it.en, icon = it.icon, tail = true, common = x.below }
					elseif not own[it.itemID] then
						if head then tinsert(part, head) head = nil end
						tinsert(part, { itemID = it.itemID, note = it.note, noToken = it.noToken, made = recipeMade(it.itemID), tail = true, common = x.below })
					end
				end
				if #part > 0 then
					-- common = 보스마다 똑같이 붙는 공용 목록 ("전체" 목록에서는 보스 아래에서 빼고 맨 아래에 한 번)
					tinsert(tail, { header = true, text = x.name, en = x.en, tail = true, section = true, common = x.below })
					for _, e in ipairs(part) do tinsert(tail, e) end
				end
			end
		end
		if #tail > 0 then
			if #list > 0 then tinsert(list, 1, { header = true, text = L.LOOT, en = "Loot", lead = true }) end
			for _, e in ipairs(tail) do tinsert(list, e) end
		end
	end
	return list
end

-- ---------------------------------------------------------------------------
-- 던전 탭 가운데 칸 맨 위 "전체" 줄: 모든 보스의 전리품을 한 목록으로
-- ---------------------------------------------------------------------------
Data.ALL = "all" -- 그 줄의 index (원본 줄 번호와 겹치지 않게 글자)
-- 가운데 칸 맨 위에 넣을 줄. 던전 탭이 아니거나 줄이 하나뿐이면 nil
function Data:AllRow(bosses)
	local n = 0
	for _, b in ipairs(bosses) do if not b.header then n = n + 1 end end
	if self.tab.key ~= "dungeons" or n < 2 then return nil end
	return { index = Data.ALL, en = "All", kr = L.ALL_BOSSES, all = true }
end

-- 보스 순서대로 [이름 머리글(누르면 그 보스만)] + 전리품, 그 아래 일반몹 · 세트 같은 기타 목록, 공용 목록(던전 공용 도안)은 맨 아래에 한 번.
-- bosses = 가운데 칸 목록, head(b) = 머리글 글자. 못 읽은 표가 있으면(전투 중 등) list.incomplete = true
function Data:BuildAllList(key, bosses, head)
	local list, last = {}, {}
	local given = {} -- 보스 아래에 이미 붙인 보충 드랍
	for _, b in ipairs(bosses) do
		if not b.header and not b.all then
			local x = self:ExtraEntry(key, b.index)
			local items, err = self:BuildItemList(key, b.index, b.npcID)
			if not items then
				list.incomplete = true
				items = { { header = true, keep = true, text = L.ERROR..tostring(err) } }
			end
			local part, sub = {}, nil
			for _, e in ipairs(items) do
				if e.lead or e.common then
					-- "전리품" 머리글은 보스 이름이 대신하고, 공용 목록은 맨 아래에
				elseif e.header then
					e.section = nil
					if x and x.perBoss then sub = e else tinsert(part, e) end
				elseif not (x and x.perBoss and given[e.itemID]) then
					-- 보충 드랍 줄: 보스 아래에 못 붙인 것(일반몹 등)만 남긴다
					if sub then tinsert(part, sub) sub = nil end
					if e.tail then given[e.itemID] = true end
					tinsert(part, e)
				end
			end
			if #part > 0 then
				local out = x and x.perBoss and x.below and last or list
				tinsert(out, { header = true, top = true, section = true, text = head(b), en = b.en,
					go = { tab = self.tab.key, key = key, boss = b.index } })
				for _, e in ipairs(part) do tinsert(out, e) end
			end
		end
	end
	for _, e in ipairs(last) do tinsert(list, e) end
	return list
end

-- 한 줄 아래에 붙는 하위 줄: 펼친 세트의 부위, 도안/제작 주문이 만드는 아이템. open = { [setKey] = true }
-- 하위 줄은 piece = true (한 칸 들여쓰기). 세트 줄과 헷갈리지 않게 setID 대신 ofSet 을 쓴다
local function children(e, open, noMade)
	local out = {}
	if e.setID and open and open[e.setKey] then
		for _, id in ipairs(Data.SetItems(e.setID, e.part)) do
			local c = { itemID = id, piece = true, ofSet = e.setKey }
			-- 필터가 켜져 있으면 부위도 거른다 (Core 가 Filter.Pass 를 넣는다)
			if not Data.PieceFilter or Data.PieceFilter(c) then tinsert(out, c) end
		end
	end
	-- 펼친 티어 토큰: 직업별 티어 부위 (부위 아래에 직업 · 역할)
	if e.itemID and not e.piece and not e.spellID and not e.noToken and open and open[Data.TokenKey(e.itemID)] then
		for _, p in ipairs(Data.TokenPieces(e.itemID) or {}) do
			local c = { itemID = p.itemID, piece = true, ofSet = Data.TokenKey(e.itemID), note = p.note }
			if not Data.PieceFilter or Data.PieceFilter(c) then tinsert(out, c) end
		end
	end
	-- noMade(e) 가 참이면 넣지 않는다: 아이콘 보기에서 원본 AtlasLoot 처럼 눌러서 보는 도안 (true 면 전부)
	if e.made and not (noMade == true or (type(noMade) == "function" and noMade(e))) then tinsert(out, { itemID = e.made, piece = true, madeBy = e.spellID or e.itemID }) end
	return out
end
Data.Children = children

-- 목록 보기용: 각 줄 바로 뒤에 하위 줄을 끼워 넣는다
function Data.ExpandSets(items, open)
	local out = {}
	for _, e in ipairs(items or {}) do
		-- 덧붙임 묶음(던전 공용 도안) 머리글 앞에 빈 줄 하나: 전리품과 띄운다
		if e.section and #out > 0 then tinsert(out, { header = true, text = "", spacer = true }) end
		tinsert(out, e)
		if not e.header then
			for _, c in ipairs(children(e, open)) do tinsert(out, c) end
		end
	end
	return out
end

-- 아이콘 보기 한 줄 + 그 줄 두 칸의 하위 줄들 (두 칸씩)
local function addGridRow(grid, left, right, open, noMade)
	tinsert(grid, { left = left, right = right })
	-- 하위 줄은 제 칸(왼쪽/오른쪽) 아래에만. 섞어서 두 칸씩 채우면 남의 아이템 밑에 그려진다
	local ls = left and children(left, open, noMade) or {}
	local rs = right and children(right, open, noMade) or {}
	for i = 1, math.max(#ls, #rs) do tinsert(grid, { left = ls[i], right = rs[i], pieces = true }) end
end

-- 한 줄에 n 칸(1, 3, 4)일 때: 항목(바로 뒤에 그 하위 줄)을 읽는 순서대로 세로로 채운다 (원본처럼 위에서 아래, 다음 칸).
-- 줄 = { cells = { 칸1, 칸2, ... } }. 두 칸이면 원본 배치 그대로 { left =, right = }
local function addColumns(grid, list, n, open, noMade)
	local seq = {}
	for _, e in ipairs(list) do
		tinsert(seq, e)
		for _, c in ipairs(children(e, open, noMade)) do tinsert(seq, c) end
	end
	-- 칸 높이를 고르게: 앞 칸들이 한 줄씩 더 (9개를 4칸 = 3, 2, 2, 2). 올림으로 똑같이 자르면 끝 칸이 빈다 (3, 3, 3, 0)
	local base, extra = math.floor(#seq / n), #seq % n
	local rows = base + (extra > 0 and 1 or 0)
	local start, len = {}, {}
	local at = 1
	for k = 1, n do
		start[k], len[k] = at, base + (k <= extra and 1 or 0)
		at = at + len[k]
	end
	for i = 1, rows do
		local cells = {}
		for k = 1, n do if i <= len[k] then cells[k] = seq[start[k] + i - 1] end end
		tinsert(grid, { cells = cells })
	end
end

-- 아이콘 보기용: BuildItemList 결과를 원본 배치(2열 x 15행)대로 줄 단위로 묶는다. n = 한 줄 칸 수 (기본 2)
-- 원본 규칙: 페이지 = floor(index / 100), 칸 = index % 100. 칸 1~15 왼쪽, 16~30 오른쪽.
-- 반환: { {left=entry|nil, right=entry|nil}, {header=true, text=...}, ... }
--   각 페이지는 실제로 채워진 줄까지만 만든다. 31 이상인 칸은 그 페이지 끝에 두 칸씩 이어 붙인다.
--   하위 줄(펼친 세트 부위, 만들어지는 아이템)은 그 줄 바로 아래에 두 칸씩 끼워 넣는다.
local ROWS = 15
local flatInto
function Data.BuildItemGrid(items, open, noMade, cols)
	cols = cols or 2
	local pages, pageOrder = {}, {}
	-- lead = 맨 위 한 줄 머리글, tail = 원본 배치 뒤에 붙는 덧붙임(던전 공용 도안), flat = 칸 번호 없는 목록(던전 공용 도안 줄):
	-- 머리글은 한 줄, 아이템은 두 칸씩
	local lead, tail = {}, {}
	for _, e in ipairs(items or {}) do
		local idx = e.index
		if e.lead then tinsert(lead, e)
		elseif e.tail or e.flat then tinsert(tail, e)
		elseif type(idx) == "number" then
			local p = math.floor(idx / 100)
			local slot = idx % 100
			if not pages[p] then
				pages[p] = { slots = {}, extra = {} }
				tinsert(pageOrder, p)
			end
			local pg = pages[p]
			if slot >= 1 and slot <= ROWS * 2 and not pg.slots[slot] then
				pg.slots[slot] = e
			else
				tinsert(pg.extra, e)
			end
		end
	end
	sort(pageOrder)

	local grid = {}
	for _, e in ipairs(lead) do tinsert(grid, e) end
	for n, p in ipairs(pageOrder) do
		local pg = pages[p]
		if #pageOrder > 1 then
			tinsert(grid, { header = true, text = format(ns.L.PAGE, n, #pageOrder) })
		end
		if cols ~= 2 then
			local seq = {}
			for slot = 1, ROWS * 2 do if pg.slots[slot] then tinsert(seq, pg.slots[slot]) end end
			for _, e in ipairs(pg.extra) do tinsert(seq, e) end
			addColumns(grid, seq, cols, open, noMade)
		else
			local last = 0
			for r = 1, ROWS do
				if pg.slots[r] or pg.slots[r + ROWS] then last = r end
			end
			for r = 1, last do addGridRow(grid, pg.slots[r], pg.slots[r + ROWS], open, noMade) end
			for i = 1, #pg.extra, 2 do addGridRow(grid, pg.extra[i], pg.extra[i + 1], open, noMade) end
		end
	end
	-- index 가 없는 항목(드묾)은 맨 끝에
	local loose = {}
	for _, e in ipairs(items or {}) do
		if type(e.index) ~= "number" and not e.lead and not e.tail and not e.flat then tinsert(loose, e) end
	end
	if cols ~= 2 then addColumns(grid, loose, cols, open, noMade)
	else for i = 1, #loose, 2 do addGridRow(grid, loose[i], loose[i + 1], open, noMade) end end
	flatInto(grid, tail, open, noMade, cols)
	return grid
end

-- 아이콘 보기용 (검색 결과처럼 원본 배치가 없는 목록): 머리글은 한 줄, 그 아래 항목은 두 칸씩
function flatInto(grid, list, open, noMade, n) -- luacheck: ignore (위에서 local 로 선언)
	local buf = {}
	local function flush()
		if n and n ~= 2 then addColumns(grid, buf, n, open, noMade)
		else for i = 1, #buf, 2 do addGridRow(grid, buf[i], buf[i + 1], open, noMade) end end
		buf = {}
	end
	for _, e in ipairs(list or {}) do
		if e.header then flush() tinsert(grid, e) else tinsert(buf, e) end
	end
	flush()
	return grid
end
function Data.BuildFlatGrid(list, open, noMade, n)
	return flatInto({}, list, open, noMade, n)
end

-- ---------------------------------------------------------------------------
-- 아이템 이름 검색: 지금 탭의 모든 칸 x 항목 x 난이도에 있는 아이템을 한 번 모아 둔다
--   groups = { {key=, boss=, text="던전 › 보스", entries={...}, diffOf={[entry]=난이도}, diffName={[난이도]=한글}, multi=bool}, ... }
--   entries 는 BuildItemList 의 항목 그대로 (세트 부위는 따로 아이템 항목으로 넣어 부위 이름으로도 찾는다)
--   diffOf = 그 항목이 처음 나온 난이도 (결과 머리글을 누르면 그 난이도로 연다: PvP 진영, 대장기술 사슬/판금 등)
-- ---------------------------------------------------------------------------
local searchIndex = {}
function Data:GetSearchIndex()
	local module = self.MODULE
	if searchIndex[module] then return searchIndex[module] end
	-- 모듈을 아직 못 불러왔으면(전투 중 등) 빈 목록을 저장하지 않는다
	if not self:IsLoaded() then return { groups = {}, complete = false } end
	local idx = { groups = {}, complete = true }
	local contents = self:BuildContentList()
	-- 원본이 표 하나를 여러 칸에 같이 붙인 공용 목록(예: 던전 10곳의 "열쇠")은 검색 결과에 한 번만.
	-- 같은 표(같은 Lua 테이블)를 쓰는 칸 수를 먼저 센다. 첫 칸(목록 순서상 맨 위)으로 가고, 머리글에 "던전 N곳 공용"
	local shareCount, sharedDone = {}, {}
	-- 원본 표, 원본에 없는 줄이면 그 정의 (같은 MapID 날개들이 같이 쓰는 도안 줄은 같은 표)
	local function itemTable(key, index)
		local c = self:GetContent(key)
		local t = c and (c.items[index] or self:ExtraEntry(key, index))
		return type(t) == "table" and t or nil
	end
	-- 화면의 가운데 칸 기준으로 센다 (맨 아래로 옮긴 공용 목록은 그 줄 한 곳에만 있다)
	local bossLists = {}
	for _, d in ipairs(contents) do
		if not d.header then
			bossLists[d] = self:BuildBossList(d.key)
			local inPage = {}
			for _, b in ipairs(bossLists[d]) do
				local t = not b.header and itemTable(d.key, b.index)
				-- 칸 수를 센다 (한 칸에 같은 표가 두 번 있어도 한 곳)
				if t and not inPage[t] then
					inPage[t] = true
					shareCount[t] = (shareCount[t] or 0) + 1
				end
			end
		end
	end
	for _, d in ipairs(contents) do
		if not d.header then
			for _, b in ipairs(bossLists[d]) do
				local t = not b.header and itemTable(d.key, b.index)
				local shared = t and (shareCount[t] or 0) > 1
				if not b.header and not (shared and sharedDone[t]) then
					-- 여러 칸이 같이 쓰는 원본에 없는 줄은 그 줄이 정한 이름(던전 이름)을 앞에 둔다
					local place = shared and b.added and t.place
					local g = { key = d.key, boss = b.index, entries = {}, diffOf = {}, diffName = {},
						text = place and (place.."  "..L.ARROW.."  "..b.kr)
							or shared and format(L.SHARED_LIST, b.kr, shareCount[t])
							or (b.kr == d.kr) and d.kr or (d.kr.."  "..L.ARROW.."  "..b.kr) }
					local seen, curDiff = {}, nil
					local function add(e, k)
						if seen[k] then return end
						seen[k] = true
						tinsert(g.entries, e)
						g.diffOf[e] = curDiff
					end
					local diffs = self:GetDifficulties(d.key, b.index)
					g.multi = #diffs > 1
					if #diffs == 0 then diffs = { {} } end
					for _, df in ipairs(diffs) do
						curDiff = df.id
						if df.id then g.diffName[df.id] = df.kr end
						local items = self:BuildItemList(d.key, b.index, b.npcID, df.id)
						if not items then idx.complete = false end
						for _, e in ipairs(items or {}) do
							-- 보스 아래에 한 번 더 붙인 덧붙임(던전 공용 도안)은 검색에서 뺀다. 그 줄 자체에서 한 번 찾는다
							if e.tail or e.lead then
								-- 건너뜀
							elseif e.setID then
								add(e, "s"..e.setKey)
								for _, id in ipairs(Data.SetItems(e.setID, e.part)) do add({ itemID = id, inSet = e.setKey }, "i"..id) end
							elseif e.spellID then
								add(e, "p"..e.spellID)
							elseif e.itemID then
								add(e, "i"..e.itemID)
								-- 티어 토큰: 바꿀 수 있는 티어 부위 이름으로도 찾는다 (그 보스 아래에 직업 · 역할과 함께)
								for _, p in ipairs(not e.noToken and Data.TokenPieces(e.itemID) or {}) do
									if not p.part then add({ itemID = p.itemID, note = p.note, ofToken = e.itemID }, "i"..p.itemID) end
								end
							end
						end
					end
					if #g.entries > 0 then
						tinsert(idx.groups, g)
						-- 공용 목록은 실제로 결과가 들어간 첫 칸 하나만 (첫 칸을 못 읽었으면 다음 칸으로)
						if shared then sharedDone[t] = true end
					end
				end
			end
		end
	end
	-- 못 읽은 표가 있어도(전투 중, 다른 모듈 연결) 일단 이대로 쓴다. 전투가 끝나면 ForgetIncompleteIndex 로 다시 모은다
	searchIndex[module] = idx
	return idx
end

function Data:HasSearchIndex() return searchIndex[self.MODULE] ~= nil end

function Data:ForgetIncompleteIndex()
	for m, idx in pairs(searchIndex) do
		if not idx.complete then searchIndex[m] = nil end
	end
end

-- 항목 하나가 검색어에 맞는지. nameOf(itemID) = 소문자 이름 | false(없는 아이템) | nil(아직 모름)
-- 반환: 맞음, 아직 모르는 이름이 있음
function Data.MatchEntry(e, q, nameOf)
	local waiting = false
	local function test(s)
		if s == nil then waiting = true return false end
		return type(s) == "string" and s:find(q, 1, true) ~= nil
	end
	if e.setID then
		if test(plain(e.name or ""):lower()) then return true, false end
	elseif e.spellID and type(e.name) == "string" then
		if test(e.name:lower()) then return true, false end
	end
	if e.itemID and not e.setID and test(nameOf(e.itemID)) then return true, false end
	if e.made and e.made ~= e.itemID and test(nameOf(e.made)) then return true, false end
	return false, waiting
end
