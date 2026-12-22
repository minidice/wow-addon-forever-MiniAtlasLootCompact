-- Forever 첫 전설 "탈드라미르 - 속삭이는 나무" (266153, 사제·주술사·드루이드 치유 지팡이) 줄 (원본 AtlasLoot 13094 에 없는 줄).
-- 두 곳에 같은 줄: 수집품 > 전설 아이템 (LegendarysForever), 던전 탭 하이잘 정상 "기타 목록" 아래.
-- 시작은 하이잘 정상 니투스가 떨구는 "세계수의 뒤틀린 가지"(266151), 마지막은 하이잘 정상 야생왕 (니투스 드랍표에 있음. 원본이 13158 전이면 Extra_Raids.lua 보충 드랍).
-- 출처 (2026-12-12): 와우헤드 Forever 가이드 "Taldramir, the Whispering Wood: Healer Legendary Walkthrough" (2026-12-11 판,
--   데이터마이닝이라 일부 단계는 미확인), ForeverDungeonJournal 3.0.7 · DungeonQuestAtlas 의 전설 페이지. 게임 확인 전.
-- 원본 페이지에 266153 이 들어오면 이 줄은 사라진다.
--
-- 지울 때: 이 파일, toc 한 줄, tests/test.py 의 파일 목록, tests/test24.py, Labels.lua 의 LEGEND_ 줄들
local _, ns = ...
local Data, L = ns.Data, ns.L

local tinsert = table.insert
local TALDRAMIR = 266153

-- { 머리글 (L 키), { { 아이템, 아래 글 (L.LEGEND_NOTE 키) } … } }
local GROUPS = {
	{ "LEGEND_STAGES", {
		{ 266151, "NYTHUS" },   -- Twisted Bough of the World Tree (1단계 지팡이)
		{ 266217, "SEED" },     -- Seed of the World Tree (하이잘 영원의 샘)
		{ 266152, "BOUGH" },    -- Bough of the World Tree (2단계 지팡이)
		{ 271789, "RITUAL" },   -- Nordrassil's Hope (달의 숲 스톰레이지 지하굴 의식)
		{ TALDRAMIR, "WILDKING" },
	} },
	{ "LEGEND_VESSELS", {
		{ 266144, "ALCHEMY" }, { 266145, "BLACKSMITHING" }, { 266146, "ENCHANTING" },
		{ 266147, "ENGINEERING" }, { 266149, "LEATHERWORKING" }, { 266150, "TAILORING" },
	} },
	{ "LEGEND_RECIPES", {
		{ 266132, "ALCHEMY" }, { 266133, "BLACKSMITHING" }, { 266134, "ENCHANTING" },
		{ 266135, "ENGINEERING" }, { 266136, "LEATHERWORKING" }, { 266137, "TAILORING" },
	} },
	{ "LEGEND_REAGENTS", {
		{ 266138, "ALCHEMY" }, { 266139, "BLACKSMITHING" }, { 266140, "ENCHANTING" },
		{ 266141, "ENGINEERING" }, { 266142, "LEATHERWORKING" }, { 266143, "TAILORING" },
	} },
}

-- 두 칸이 같은 표를 쓴다 (언어는 불러온 뒤 바뀌지 않는다)
local row
local function taldramirRow()
	if row then return row end
	local items = {}
	for _, g in ipairs(GROUPS) do
		tinsert(items, { header = true, section = true, text = L[g[1]], en = g[1] })
		for _, it in ipairs(g[2]) do tinsert(items, { itemID = it[1], note = L.LEGEND_NOTE[it[2]] }) end
	end
	row = { en = "Legendary: Taldramir", name = L.LEGEND_TALDRAMIR, items = items }
	return row
end

local function has(c, id)
	for _, boss in ipairs(type(c) == "table" and c.items or {}) do
		for diff, rows in pairs(type(boss) == "table" and boss or {}) do
			if type(diff) == "number" and type(rows) == "table" then
				for _, e in ipairs(rows) do
					if type(e) == "table" and e[2] == id then return true end
				end
			end
		end
	end
	return false
end

Data.AddRows("AtlasLootContinued_Collections", function(c, key)
	if key ~= "LegendarysForever" or has(c, TALDRAMIR) then return nil end
	return { taldramirRow() }
end)

-- 하이잘 정상: 보스 아래가 아니라 "기타 목록" 아래 (드랍이 아니라 퀘스트 라인)
Data.AddRows("AtlasLootContinued_DungeonsAndRaids", function(c, key)
	if key ~= "MountHyjal" or has(c, TALDRAMIR) then return nil end
	local r = taldramirRow()
	r.hyjal = r.hyjal or { en = r.en, name = r.name, items = r.items, below = true }
	return { r.hyjal }
end)
