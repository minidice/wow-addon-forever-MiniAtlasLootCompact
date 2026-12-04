-- 던전 탭 가운데 칸 맨 아래 "던전 공용 도안" 줄 (원본 AtlasLoot 화면에 없는 줄).
-- Forever 에서 새로 생긴 도안 가운데 어느 전리품 페이지에도 없는 것을, 나오는 던전마다 한 줄로 묶어 보여 준다.
-- 데이터는 Extra_RecipeData.lua (tools/make_recipes.py 가 원본 source-forever-recipes.lua 에서 만든다).
-- 원본 데이터가 보스가 아니라 던전 단위라서 던전에 한 줄. 같은 MapID 날개(붉은십자군 수도원 4곳 등)는 같은 줄을 같이 쓴다.
-- 보스를 누르면 전리품 아래에 "던전 공용 도안" 머리글과 같은 목록이 한 번 더 나온다 (perBoss, 보스 하나만 눌러도 한 번에 보이게).
-- 오른쪽 칸: 전문기술별 머리글 아래 숙련도 순. 특정 몹만 떨구는 도안은 아이템 줄 아래에 그 몹 이름,
-- 원본 보스 표에 한두 보스로만 올라간 공용 묶음 도안은 그 보스 이름("스니드, 쿠키 드랍 기록").
--
-- 지울 때 (원본 AtlasLoot 이 이 도안들을 던전 페이지에 넣으면): 이 파일, Extra_RecipeData.lua, toc 의 두 줄,
-- tools/make_recipes.py, tests/test15.py 를 지운다. Data.AddRows 는 등록이 없으면 아무것도 안 한다.
local _, ns = ...
local Data, L = ns.Data, ns.L

local format, tinsert = string.format, table.insert
local MODULE = "AtlasLootContinued_DungeonsAndRaids"

-- 원본 전문기술 번호 (AtlasLoot Data/Profession.lua PROFESSION_NAME) -> 영어 이름, 아이콘
local PROF = {
	[1] = { "First Aid", "Spell_Holy_SealOfSacrifice" },
	[2] = { "Blacksmithing", "Trade_BlackSmithing" },
	[3] = { "Leatherworking", "Trade_LeatherWorking" },
	[4] = { "Alchemy", "Trade_Alchemy" },
	[6] = { "Cooking", "INV_Misc_Food_15" },
	[8] = { "Tailoring", "Trade_Tailoring" },
	[9] = { "Engineering", "Trade_Engineering" },
	[10] = { "Enchanting", "Trade_Engraving" },
	[14] = { "Jewelcrafting", "INV_Misc_Gem_01" },
}

-- 던전 이름 (한국어 클라이언트는 우리 번역, 그 밖에는 게임이 주는 지역 이름)
local function placeName(mapID)
	if ns.AREA_KR[mapID] then return ns.AREA_KR[mapID] end
	if C_Map and C_Map.GetAreaInfo then
		local ok, name = pcall(C_Map.GetAreaInfo, mapID)
		if ok and type(name) == "string" and name ~= "" then return name end
	end
end

-- MapID 마다 한 번 만든다 (같은 표를 돌려줘야 검색에서 한 번만 나온다)
local built = {}
local function rowFor(mapID)
	if built[mapID] ~= nil then return built[mapID] end
	local src = ns.RECIPE_ZONES and ns.RECIPE_ZONES[mapID]
	if not src or #src == 0 then
		built[mapID] = false
		return false
	end
	local items, lastProf = {}, nil
	for _, r in ipairs(src) do
		local itemID, prof, skill, npc, bosses = r[1], r[2], r[3], r[4], r[5]
		if prof ~= lastProf then
			lastProf = prof
			local p = PROF[prof]
			local en = p and p[1] or "Other"
			items[#items + 1] = { header = true, text = ns.T(en), en = en, icon = p and p[2] or "INV_Scroll_03" }
		end
		local note = format(L.RECIPE_SKILL, skill)
		if npc then note = note.."  ·  "..format(L.RECIPE_FROM, ns.T(npc)) end
		-- 원본이 보스 표에 한두 보스로만 올린 공용 묶음 도안: 그 보스들 (게임 이름 표 → 사전).
		-- moved = 보스를 누르면 그 보스 전리품에서는 빼고 아래 "던전 공용 도안" 에만 (그 보스만 떨구는 것처럼 보이지 않게)
		local moved
		if type(bosses) == "table" and #bosses > 0 then
			local names = {}
			for _, b in ipairs(bosses) do names[#names + 1] = (ns.NPC_KR and ns.NPC_KR[b[1]]) or ns.T(b[2]) end
			note = note.."  ·  "..format(L.RECIPE_SEEN, table.concat(names, ", "))
			moved = true
		end
		items[#items + 1] = { itemID = itemID, note = note, moved = moved }
	end
	-- perBoss: 보스마다 전리품 아래에도 같은 목록 (원본 데이터에 어느 보스인지는 없어서 던전의 모든 보스에)
	built[mapID] = { en = "Dungeon Recipes", name = L.DUNGEON_RECIPES, below = true, perBoss = true,
		place = placeName(mapID), items = items }
	return built[mapID]
end

-- 툴팁 출처 줄(SourceTip.lua)용: 도안 -> "나오는 던전 이름, ..." (던전 목록 순서 = 레벨순, 특정 몹만 떨구는 줄은 빼고),
-- 만들어지는 아이템 -> 그 도안. 원본 던전 모듈을 불러온 뒤 처음 물을 때 한 번 만든다
local shared, sharedMade
local function buildShared()
	local tab = Data.TAB_BY_KEY and Data.TAB_BY_KEY.dungeons
	if not tab then return false end
	-- 화면에서 보고 있는 탭은 건드리지 않게 따로 만든 Data 대리 객체로 읽는다 (SourceTip.Build 와 같은 방법)
	local D = setmetatable({ tab = tab, MODULE = tab.module }, { __index = Data })
	if not D:IsLoaded() then return false end
	local order, n = {}, 0
	for _, d in ipairs(D:BuildContentList()) do
		if not d.header and d.mapID and not order[d.mapID] then n = n + 1 order[d.mapID] = n end
	end
	local byItem = {}
	for mapID, rows in pairs(ns.RECIPE_ZONES or {}) do
		for _, r in ipairs(rows) do
			if not r[4] then
				byItem[r[1]] = byItem[r[1]] or {}
				tinsert(byItem[r[1]], mapID)
			end
		end
	end
	shared, sharedMade = {}, {}
	for item, maps in pairs(byItem) do
		table.sort(maps, function(a, b)
			local oa, ob = order[a] or math.huge, order[b] or math.huge
			if oa ~= ob then return oa < ob end
			return a < b
		end)
		local names = {}
		for _, m in ipairs(maps) do names[#names + 1] = placeName(m) end
		if #names > 0 then
			shared[item] = table.concat(names, ", ")
			local made = Data.RecipeMade and Data.RecipeMade(item)
			if made then sharedMade[made] = item end
		end
	end
	return true
end

function ns.RecipeSharedPlaces(itemID)
	if not shared and not buildShared() then return nil end
	return shared[itemID]
end

function ns.RecipeSharedByMade(itemID)
	if not shared and not buildShared() then return nil end
	return sharedMade[itemID]
end

Data.AddRows(MODULE, function(c)
	local row = type(c.MapID) == "number" and rowFor(c.MapID)
	if row then return { row } end
end)
