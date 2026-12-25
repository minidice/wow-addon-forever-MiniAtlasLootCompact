-- 던전 탭 가운데 칸 맨 아래 "던전 공용 도안" 줄 (원본 AtlasLoot 화면에 없는 줄).
-- Forever 에서 새로 생긴 도안 가운데 어느 전리품 페이지에도 없는 것을, 나오는 던전마다 한 줄로 묶어 보여 준다.
-- 데이터는 Extra_RecipeData.lua (tools/make_recipes.py 가 원본 source-forever-recipes.lua 에서 만든다).
-- 원본 데이터가 보스가 아니라 던전 단위라서 던전에 한 줄. 같은 MapID 날개(붉은십자군 수도원 4곳 등)는 같은 줄을 같이 쓴다.
-- 보스를 누르면 전리품 아래에 "던전 공용 도안" 머리글과 같은 목록이 한 번 더 나온다 (perBoss, 보스 하나만 눌러도 한 번에 보이게).
-- 던전에 있는 숙련도 단계는 원본이 다른 던전에 올린 같은 단계 도안으로 채운다 (zoneRows). 오른쪽 칸: 전문기술별 머리글 아래 숙련도 순. 특정 몹만 떨구는 도안은 아이템 줄 아래에 그 몹 이름,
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

-- 보스 레벨 구간 (와우헤드 Forever "Dropped by" 로 확인, 2026-12-06):
-- Forever 묶음 도안(대장기술·가죽세공·재봉술)은 던전이 아니라 떨구는 보스의 레벨로 숙련도 단계가 정해진다.
--   단계 1 = 대장 80 / 가죽 75 / 재봉 75     보스 레벨 ~20  (성난불길 협곡, 통곡의 동굴 앞쪽, 죽음의 폐광, 그림자송곳니 앞쪽)
--   단계 2 = 대장 95 / 가죽 100 / 재봉 100   21~25          (통곡 뒤쪽, 밴클리프, 그림자송곳니 뒤쪽, 검은심연 앞쪽 둘, 감옥 Targorr)
--   단계 3 = 125                              26~34          (검은심연 뒤쪽, 감옥, 놈리건, 가시덩굴 우리, 수도원 묘지·도서관 Loksey)
--   단계 4 = 대장 200 / 가죽 200 / 재봉 190  35~45          (도서관 Doan, 무기고, 대성당, 가시덩굴 구릉, 울다만, 줄파락 45)
--   단계 5 = 대장 250 / 가죽 250 / 재봉 235  46~            (울다만 Archaedas, 줄파락, 마라우돈, 아탈학카르 신전, 검은바위 나락)
-- 레벨이 구간에 걸치면(19-21, 45-46) 둘 다. 그 던전에 보스 단계의 도안이 없으면 가까운 아래 단계(없으면 위)
-- (예: 그림자송곳니 Arugal 26 → 단계 3 이 없어 단계 2, 와우헤드도 100 짜리만).
-- 묶음 도안 직업 (대장기술, 가죽세공, 재봉술)
local BAND = { [2] = true, [3] = true, [8] = true }
local function tierOfLevel(lv)
	if lv <= 20 then return 1 elseif lv <= 25 then return 2 elseif lv <= 34 then return 3 elseif lv <= 45 then return 4 end
	return 5
end
local function tierOfSkill(skill)
	if skill <= 80 then return 1 elseif skill <= 100 then return 2 elseif skill <= 150 then return 3
	elseif skill <= 210 then return 4 elseif skill <= 260 then return 5 end
end

-- 보스 표(원본)의 레벨 -> { [단계] = true } (레벨이 없으면 nil = 거르지 않음)
local function bossTiers(raw)
	local lv = type(raw) == "table" and raw.Level
	local lo, hi
	if type(lv) == "number" then lo, hi = lv, lv
	elseif type(lv) == "table" and type(lv[1]) == "number" then lo, hi = lv[1], type(lv[2]) == "number" and lv[2] or lv[1]
	else return nil end
	if lo >= 900 then return nil end -- 999 = 해골(레벨 불명)
	local t = {}
	for i = tierOfLevel(lo), tierOfLevel(hi) do t[i] = true end
	return t
end

-- 도안을 하나도 떨구지 않는 보스 (와우헤드 Forever 보스 페이지, 2026-12-06): 이 보스 아래에는 덧붙이지 않는다
--   642 Sneed's Shredder (루팅 9442번, 도안 0), 4627 Arugal's Voidwalker (루팅 3670번, 도안 0)
local NO_RECIPES = { [642] = true, [4627] = true }
local function noRecipes(raw)
	local id = type(raw) == "table" and raw.npcID
	if type(id) == "table" then
		for _, v in ipairs(id) do if NO_RECIPES[v] then return true end end
		return false
	end
	return id and NO_RECIPES[id] or false
end

-- 줄 정의의 forBoss: 이 보스가 떨구는 도안만 (머리글은 Data.lua 가 빈 것을 뺀다). 특정 몹만 떨구는 도안은 보스 것이 아니라 뺀다
local function forBoss(row, raw)
	if noRecipes(raw) then return {} end
	local want = bossTiers(raw)
	if want then
		local has, any = row.tiers, false
		for i in pairs(want) do if has[i] then any = true end end
		if not any then
			-- 가까운 아래 단계, 없으면 위 단계
			local lo = math.huge
			for i in pairs(want) do if i < lo then lo = i end end
			local pick
			for i = lo - 1, 1, -1 do if has[i] then pick = i break end end
			if not pick then for i = lo + 1, 5 do if has[i] then pick = i break end end end
			want = pick and { [pick] = true } or {}
		end
	end
	local out = {}
	for _, it in ipairs(row.items) do
		if it.header then out[#out + 1] = it
		elseif not it.npc and (not want or not it.tier or want[it.tier]) then out[#out + 1] = it end
	end
	return out
end

-- 단계 채우기: 와우헤드 Forever 보스 페이지를 보면 같은 단계 보스는 그 단계 묶음 도안을 다 떨군다 (단계 1 이면 어느 던전이든
-- 대장 사슬 셔츠 5 · 가죽 갑옷 6 · 재봉 화장복 6 이 똑같이, 장갑 같은 다른 묶음은 아주 드물게). 원본 던전별 목록은 그중 일부만 있어서
-- (통곡의 동굴에 재봉 75·100 이 없는 등) 던전에 있는 단계마다 원본이 어느 던전에든 올린 그 단계 도안을 모두 넣는다 (특정 몹 줄 제외).
-- 결과는 원본 데이터와 같은 순서 (전문기술, 숙련도, 아이템 번호). 채운 줄은 r[6] = true
local zones
local function bandTier(r)
	return not r[4] and BAND[r[2]] and type(r[3]) == "number" and tierOfSkill(r[3]) or nil
end
local function zoneRows(mapID)
	if not zones then
		zones = {}
		local union = {}
		for _, rows in pairs(ns.RECIPE_ZONES or {}) do
			for _, r in ipairs(rows) do
				local t = bandTier(r)
				if t then
					union[t] = union[t] or {}
					union[t][r[1]] = union[t][r[1]] or { r[2], r[3] }
				end
			end
		end
		for m, rows in pairs(ns.RECIPE_ZONES or {}) do
			local have, tiers, out = {}, {}, {}
			for _, r in ipairs(rows) do
				have[r[1]] = true
				out[#out + 1] = r
				local t = bandTier(r)
				if t then tiers[t] = true end
			end
			local added
			for t in pairs(tiers) do
				for id, ps in pairs(union[t]) do
					if not have[id] then
						have[id] = true
						out[#out + 1] = { id, ps[1], ps[2], nil, nil, true }
						added = true
					end
				end
			end
			if added then
				table.sort(out, function(a, b)
					if a[2] ~= b[2] then return a[2] < b[2] end
					if a[3] ~= b[3] then return a[3] < b[3] end
					return a[1] < b[1]
				end)
			end
			zones[m] = out
		end
	end
	return zones[mapID]
end

-- MapID 마다 한 번 만든다 (같은 표를 돌려줘야 검색에서 한 번만 나온다)
local built = {}
local function rowFor(mapID)
	if built[mapID] ~= nil then return built[mapID] end
	local src = zoneRows(mapID)
	if not src or #src == 0 then
		built[mapID] = false
		return false
	end
	local items, lastProf, tiers = {}, nil, {}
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
		-- tier = 보스 레벨 구간과 맞출 숙련도 단계 (묶음 도안 직업만, 그 밖은 nil = 모든 보스에)
		local tier = BAND[prof] and type(skill) == "number" and tierOfSkill(skill) or nil
		if tier then tiers[tier] = true end
		items[#items + 1] = { itemID = itemID, note = note, moved = moved, tier = tier, npc = npc and true or nil, filled = r[6] }
	end
	-- perBoss: 보스마다 전리품 아래에도 (forBoss 로 그 보스 레벨에 맞는 단계만, 특정 몹 도안은 빼고)
	built[mapID] = { en = "Dungeon Recipes", name = L.DUNGEON_RECIPES, below = true, perBoss = true,
		place = placeName(mapID), items = items, tiers = tiers, forBoss = forBoss }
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
	for mapID in pairs(ns.RECIPE_ZONES or {}) do
		for _, r in ipairs(zoneRows(mapID)) do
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

-- 즐겨찾기(Favorites.lua)용: 공용 도안(또는 그 도안으로 만드는 아이템)이 나오는 던전 수, "던전, ..." , 숙련도 단계.
-- 공용 도안이 아니면 nil. 던전 모듈이 없어도 된다: 그때는 던전 순서만 숙련도 낮은 던전부터 (불러온 뒤에는 던전 목록 순서)
local common, commonMade
function ns.RecipeCommon(itemID)
	if not common then
		common = {}
		for mapID in pairs(ns.RECIPE_ZONES or {}) do
			local rows, low = zoneRows(mapID), math.huge
			for _, r in ipairs(rows) do low = math.min(low, r[3] or low) end
			for _, r in ipairs(rows) do
				if not r[4] and placeName(mapID) then
					common[r[1]] = common[r[1]] or { tier = tierOfSkill(r[3] or 0) or 9 }
					tinsert(common[r[1]], { mapID, low })
				end
			end
		end
		commonMade = {}
		for id, maps in pairs(common) do
			table.sort(maps, function(a, b)
				if a[2] ~= b[2] then return a[2] < b[2] end
				return a[1] < b[1]
			end)
			local names = {}
			for i, m in ipairs(maps) do names[i] = placeName(m[1]) end
			maps.text = table.concat(names, ", ")
			local made = Data.RecipeMade and Data.RecipeMade(id)
			if made then commonMade[made] = id end
		end
	end
	local id = common[itemID] and itemID or commonMade[itemID]
	local c = id and common[id]
	if not c then return nil end
	return #c, ns.RecipeSharedPlaces(id) or c.text, c.tier
end

Data.AddRows(MODULE, function(c)
	local row = type(c.MapID) == "number" and rowFor(c.MapID)
	if row then return { row } end
end)
