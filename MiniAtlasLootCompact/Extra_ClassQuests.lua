-- 아탈학카르 신전 가운데 칸 "기타 목록" 아래 "직업퀘스트 보상" 줄 (원본 AtlasLoot 에 없는 줄).
-- 50레벨 직업 퀘스트 9개의 마지막 보상을 직업마다 머리글("직업 · 퀘스트 · 잡아야 하는 보스")로 나눠 보여 준다. 내 직업이 맨 위.
-- 원본의 "퀘스트 보상" 줄(QuestRewards.lua)에는 직업 퀘스트가 없다. Forever 는 성기사·주술사가 양 진영에 다 있어 진영과 상관없이 전부.
-- 보상 번호는 설치된 애드온 셋(DungeonQuestAtlas, ForeverDungeonJournal, ForeverDungeonLoot)의 목록이 서로 같은 것을 확인 (2026-12-07).
-- 퀘스트·직업 이름은 게임이 주는 것을 먼저 쓴다. 게임이 아직 모르면 사전(Dict.lua).
--
-- 원본 신전 페이지에 어느 직업의 보상이 들어오면 그 직업은 여기서 빠진다 (다 들어오면 줄이 사라진다).
-- 지울 때: 이 파일, toc 한 줄, tests/test.py 의 파일 목록, tests/test18.py
local _, ns = ...
local Data, L = ns.Data, ns.L

local format, tinsert = string.format, table.insert
local MODULE = "AtlasLootContinued_DungeonsAndRaids"
local TEMPLE = 1477 -- 아탈학카르 신전 (원본 MapID)

-- 깃털 6개(호박색·푸른색·녹색 2개씩)를 떨구는 발코니 트롤 여섯 / 몰파즈 / 아탈알라리온
local TROLLS, MORPHAZ, GUARDIAN = "Balcony Minibosses", "Morphaz", "Atal'alarion"
-- { 직업, 영어 직업 이름, 퀘스트 번호, 퀘스트 이름, 보스, { 보상 } }
local QUESTS = {
	{ "WARRIOR", "Warrior", 8425, "Voodoo Feathers", TROLLS, { 20521, 20130, 20517 } },
	{ "PALADIN", "Paladin", 8418, "Forging the Mightstone", TROLLS, { 20504, 20512, 20505, 20620 } },
	{ "HUNTER", "Hunter", 8232, "The Green Drake", MORPHAZ, { 20083, 19991, 19992 } },
	{ "ROGUE", "Rogue", 8236, "The Azure Key", MORPHAZ, { 19984, 20255, 19982 } },
	{ "PRIEST", "Priest", 8257, "Blood of Morphaz", MORPHAZ, { 19990, 20082, 20006 } },
	{ "SHAMAN", "Shaman", 8413, "Da Voodoo", TROLLS, { 20369, 20503, 20556 } },
	{ "MAGE", "Mage", 8253, "Destroy Morphaz", MORPHAZ, { 20035, 20037, 20036 } },
	{ "WARLOCK", "Warlock", 8422, "Trolls of a Feather", TROLLS, { 20536, 20534, 20530 } },
	{ "DRUID", "Druid", 9053, "A Better Ingredient", GUARDIAN, { 22274, 22272, 22458 } },
}

-- 직업 이름을 직업 색으로
local function className(token, en)
	local name = _G.LOCALIZED_CLASS_NAMES_MALE and _G.LOCALIZED_CLASS_NAMES_MALE[token] or ns.T(en)
	local color = _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[token]
	if color and type(color.colorStr) == "string" then return "|c"..color.colorStr..name.."|r" end
	return name
end

local function questName(id, en)
	local get = C_QuestLog and (C_QuestLog.GetTitleForQuestID or C_QuestLog.GetQuestInfo)
	if get then
		local ok, name = pcall(get, id)
		if ok and type(name) == "string" and name ~= "" then return name end
	end
	return ns.T(en)
end

-- 원본 신전 페이지에 이미 있는 아이템
local function inOriginal(c)
	local has = {}
	for _, boss in ipairs(c.items or {}) do
		for diff, rows in pairs(type(boss) == "table" and boss or {}) do
			if type(diff) == "number" and type(rows) == "table" then
				for _, e in ipairs(rows) do
					if type(e) == "table" and type(e[2]) == "number" then has[e[2]] = true end
				end
			end
		end
	end
	return has
end

Data.AddRows(MODULE, function(c)
	if c.MapID ~= TEMPLE then return nil end
	local has = inOriginal(c)
	local mine = UnitClass and select(2, UnitClass("player"))
	local order = {}
	for _, q in ipairs(QUESTS) do
		local known = false
		for _, id in ipairs(q[6]) do known = known or has[id] end
		if not known then
			if q[1] == mine then tinsert(order, 1, q) else tinsert(order, q) end
		end
	end
	if #order == 0 then return nil end
	local items = {}
	for _, q in ipairs(order) do
		-- section: 목록 보기에서 앞 직업과 한 줄 띄운다
		items[#items + 1] = { header = true, section = true, en = q[2],
			text = format(L.CLASS_QUEST_HEAD, className(q[1], q[2]), questName(q[3], q[4]), ns.T(q[5])) }
		for _, id in ipairs(q[6]) do items[#items + 1] = { itemID = id } end
	end
	return { { en = "Class Quest Rewards", name = L.CLASS_QUESTS, below = true, items = items } }
end)
