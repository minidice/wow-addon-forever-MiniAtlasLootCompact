-- Forever 신규 공격대 세 곳(하이잘 정상, 지하굴, 오닉시아의 둥지)의 "(임시) 보충 드랍" 줄 (원본 AtlasLoot 에 없는 줄).
-- 원본 AtlasLoot 13085 (2026-12-11) 가 와우헤드에서 확인된 드랍만 보스 표에 올렸다. 다른 곳에 더 나온 드랍을 모아 두고,
-- 원본 공격대 표 어디에도 없는 아이템만 보여 준다 (원본이 채워 갈수록 저절로 줄어든다).
--   - 공격대마다 한 줄: 보스 이름 머리글 아래 그 보스의 보충 아이템. 아이템 검색은 이 줄에서 찾는다
--   - 보스를 누르면 원본 전리품 아래에도 그 보스 몫이 같은 이름 머리글로 한 번 더 (perBoss / forBoss, Data.lua)
--   - 원본이 아직 "준비 중" 한 줄뿐인 옛 AtlasLoot (13083) 에서는 이 줄에 모든 보스가 나온다
-- 출처 (2026-12-10 ~ 12-12): 와우헤드 Forever NPC 페이지의 drops (희귀 이상 + 오닉시아 보석 자루·도안·책),
--   ForeverDungeonJournal 3.0.5 Systems/Raids.lua 의 LOOT·RAID_TRASH, wowtbc.gg WoW Forever 공격대 전리품 표
--   (이름만 있어 ForeverMyBis Data/Items.lua 의 이름으로 번호를 찾았다). 여러 곳이 다른 보스에 올린 278474 는 둘이 맞춘 카스리스에.
--   2026-12-12 원본 13089 와 와우헤드·FDJ 3.0.7·wowtbc.gg 를 다시 비교해서 새로 보인 드랍 13개를 더했다.
--   같은 날 저녁 원본 13094 · 와우헤드 재비교: 아나라 279487, 니투스 266151 (전설 탈드라미르 시작 지팡이, 와우헤드 가이드).
--   2026-12-22 원본 13158: 하이잘은 부패의 고대정령 272403 하나만 남았다 (언더마인 무역상도 파는 허리띠. 와우헤드에 이 보스 드랍으로 나옴).
--   오닉시아는 직업 책·도안만 남았고, 지하굴은 새 보스 Umbrinoth 까지 원본에 있다. 아래 목록은 옛 원본에서도 나오게 그대로 둔다.
--   보스 순서는 ForeverDungeonJournal RAIDS, 한글 보스 이름은 Dict.lua (ForeverDungeonJournal koKR). 게임 확인 전.
--
--   2026-12-25 원본 13262: 지하굴 움브리노스 12개 · 소냐 2개를 추정으로 더했다 (ForeverDungeonJournal 3.0.15, NeedRoll, DungeonQuestAtlas,
--   wowtbc.gg 표. 직접 본 드랍 기록이 없거나 애드온끼리 달라서 아이템마다 "추정" 이라고 적는다. 278915 는 NeedRoll 이 보스 모름으로 둠).
--   같은 날 원본 13328 이 그중 다섯(278685 278915 278922 278613 278925)을 움브리노스에 올려 9개가 남았다.
--   2027-01-03 원본 13578: 세 공격대 아이템 전부를 와우헤드 툴팁의 "Dropped by" 와 대조했다 (보스가 다르게 나온 것은 없음).
--   움브리노스는 드랍 기록이 생겨 추정을 뗐고, 원본에 없는 278948 278972 278974 를 더했다. 하이잘 일반몹 도안 넷은 wowf.io 의 드랍 횟수로 확인
--   (모두 지하굴 일반몹도 주는 것. 하이잘 기록은 몇 번뿐).
--   추정: 278452(니투스) · 278987(소냐. NeedRoll 과 wowtbc.gg 는 움브리노스로 적음) 를 더하고, 21106 은 확인되는 곳이 없어 추정으로 바꿨다.
--   소냐는 와우헤드에 드랍 기록이 아예 없어서(원본이 올린 것도) 278978 279503 은 추정 그대로다.
--
-- 지울 때: 이 파일, toc 한 줄, tests/test.py 의 파일 목록, tests/test21.py, Data.lua 의 CONTENT_KR 줄, Labels.lua 의 TEMP_ 두 줄
local _, ns = ...
local Data, L = ns.Data, ns.L

local tinsert = table.insert
local MODULE = "AtlasLootContinued_DungeonsAndRaids"

-- 옛 원본(13083)은 하이잘 정상 공격대를 지역 이름 "Mount Hyjal" 로 적었다 (13085 부터 "Hyjal Summit", 사전에 있음)
Data.CONTENT_KR.MountHyjal = "하이잘 정상"

-- { 원본 보스 이름(en), 원본 npcID, { 아이템 … } } ({ horde, alliance } = 진영마다 다른 아이템). 순서: 티어 토큰, 장비, 그 밖
-- 네 번째 칸 = 추정 드랍 (아이템 줄에 L.TEMP_GUESS)
local RAIDS = {
	MountHyjal = {
		{ "Bandalar", 249790, { 278202, 278203, 278204, 278205, 278206, 278207, 278208, 278209, 278210, 278211, 278212, 278213,
			278214, 278215, 278496, 278509, 278513, 278519, 18202 } },
		{ "Time-Lost Battalion", 250081, { 278218, 278254, 278255, 278256, 278257, 278258, 278259, 278260, 278263, 278264, 278266,
			278267, 278268, 278269, 278520, 278526, 278539, 279489, 278498 } },
		{ "Old Gloomlurker", 250070, { 278226, 278227, 278413, 278414, 278416, 278417, 278418, 278419, 278420, 278421, 278422,
			278424, 278425, 278426, 278503, 278508, 278510, 278514 } },
		{ "Kathris the Haunted", 250077, { 279028, 279029, 279030, 278229, 278445, 278449, 278450, 278453, 278463, 278474, 278505 } },
		{ "Elder Minderel", 253861, { 278312, 278313, 278314, 278315, 278316, 278317, 278318, 278319, 278320, 278480, 278541, 278542, 278222, 278322, 278501 } },
		{ "Council of Thorns", nil, { 278455, 278506, 278407 } },
		{ "The Wild King", 256409, { 279024, 279025, 279026, 278477, 280213 } },
		{ "Ancient of Decay", 250076, { 272403, 278216, 278217, 278236, 278237, 278238, 278239, 278240, 278247, 278248, 278250,
			278251, 278253, 278270, 278271, 278511, 279484, 279485, 279486, 278497 } },
		{ "Sylvestris Dusksong", 257638, { 278219, 278220, 278272, 278273, 278274, 278275, 278277, 278278, 278280, 278294, 278295,
			278296, 278297, 278546, 278547, 278298, 278537, 18203 } },
		{ "Gharalis the Abyssal", 250075, { 278228, 278428, 278430, 278431, 278432, 278433, 278434, 278435, 278436, 278438, 278439,
			278440, 278441, 278442, 278504, 278545, 279491, 279492, 280206 } },
		{ "Anara Chillwind", 249787, { 278221, 278299, 278300, 278301, 278302, 278303, 278304, 278305, 278306, 278307, 278308,
			278309, 278310, 278311, 278500, 278524, 278538, 279487 } },
		{ "Tracker Stillwind", 250074, { 279040, 279041, 279042, 278224, 278389, 278390, 278410, 278412, 278451, 16665 } },
		{ "Nythus the Dreambound", 250078, { 278394, 278395, 278405, 278429, 278461, 278464, 278473, 278475, 266151 }, { 278452 } },
		{ "Trash", nil, { 279303, 279310, 279311, 279314 } },
	},
	BarrowDeeps = {
		-- 처음 다섯 보스의 "타락한 … 조각" (277172~277179) = 감시자의 브로치(277136) 재료
		{ "Chillhowl", 259867, { 278555, 278607, 278611, 278615, 278616, 278656, 278657, 278666, 279493, 18204, 277172 } },
		{ "Khalith the Dreadspinner", 259902, { 278659, 278660, 278664, 278934, 278935, 278936, 278938, 278939, 278942, 279496,
			277174 } },
		{ "Amethrax", 259907, { 278614, 278658, 278662, 278663, 278914, 278918, 278919, 278920, 278921, 279494, 277179 } },
		{ "Elder Tangleclaw", 259904, { 278668, 278669, 278947, 278958, 278959, 278960, 278961, 278962, 278963, 279497, 277175 } },
		{ "Well of Sorrow", 259866, { 278661, 278927, 278928, 278929, 278930, 278931, 278932, 278933, 279495, 278667, 277178 } },
		{ "Sonya Darkhallow", 259912, {}, { 278978, 279503, 278987 } },
		{ "Umbrinoth", 259913, { 278685, 278915, 278989, 278922, 278613, 278925, 278917, 278956, 278655, 278948, 278972, 278974,
			278990, 280573, 278678 } },
		{ "Trash", nil, { 278992, 279511, 279512, 275985, 279302, 279321 } },
	},
	OnyxiasLair = {
		{ "Onyxia", 10184, { 279031, 279032, 279033, 228162, 228165, 228166, 278548, 278549, 278550, 278551, 278552, 278553,
			279047, 17064, 17067, 17068, 17075, 17078, 18205, 18813, { 18422, 18423 }, 17966, 18705, 15410,
			21108, 17962, 17963, 17964, 17965, 17969, 22389, 22390, 17413, 17414, 17682, 17683, 18600,
			22393, 22890, 22891 }, { 21106 } },
	},
}

-- 원본 칸(모든 보스, 모든 난이도)에 있는 아이템 번호
local function originalItems(c)
	local have = {}
	for _, boss in ipairs(c.items or {}) do
		for diff, rows in pairs(type(boss) == "table" and boss or {}) do
			if type(diff) == "number" and type(rows) == "table" then
				for _, e in ipairs(rows) do
					if type(e) == "table" and type(e[2]) == "number" then have[e[2]] = true end
				end
			end
		end
	end
	return have
end

local function itemOf(v)
	if type(v) ~= "table" then return v end
	local horde = UnitFactionGroup and UnitFactionGroup("player") == "Horde"
	return horde and v[1] or v[2]
end

-- 원본 보스 b 의 보충 몫 (Data.lua 가 전리품 아래에 붙인다). 원본 이름이나 npcID 로 맞춘다
local function forBoss(row, b)
	local list = type(b) == "table" and row.byName[b.name]
	if not list and type(b) == "table" then
		local ids = type(b.npcID) == "table" and b.npcID or { b.npcID }
		for _, id in ipairs(ids) do list = list or row.byNpc[id] end
	end
	return list or {}
end

-- 원본 칸 표마다 한 번만 만든다 (원본 표는 불러온 뒤 바뀌지 않는다). false = 보충할 것 없음
local built = setmetatable({}, { __mode = "k" })

local function build(c, raid)
	local have = originalItems(c)
	local items, byName, byNpc = {}, {}, {}
	for _, b in ipairs(raid) do
		local mine = {}
		local function add(list, note)
			for _, v in ipairs(list) do
				local both = type(v) == "table" and v or { v }
				if not have[both[1]] and not have[both[2] or both[1]] then
					tinsert(mine, { itemID = itemOf(v), note = note })
				end
			end
		end
		add(b[3])
		if b[4] then add(b[4], L.TEMP_GUESS) end
		if #mine > 0 then
			local name = b[1] == "Trash" and L.TEMP_TRASH or Data.BossName({ npcID = b[2] }, b[1])
			tinsert(items, { header = true, section = true, text = name, en = b[1] })
			for _, e in ipairs(mine) do tinsert(items, e) end
			byName[b[1]] = mine
			if b[2] then byNpc[b[2]] = mine end
		end
	end
	if #items == 0 then return false end
	return { { en = "(Temp) Extra Drops", name = L.TEMP_EXTRA, items = items,
		perBoss = true, forBoss = forBoss, byName = byName, byNpc = byNpc } }
end

Data.AddRows(MODULE, function(c, key)
	local raid = RAIDS[key]
	if not raid or type(c) ~= "table" then return nil end
	if built[c] == nil then built[c] = build(c, raid) end
	return built[c] or nil
end)
