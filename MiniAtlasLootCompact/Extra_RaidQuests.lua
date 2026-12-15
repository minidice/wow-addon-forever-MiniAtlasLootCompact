-- 공격대 "기타 목록" 아래 "퀘스트 보상" 줄 (원본 AtlasLoot 13094 에 없는 줄).
-- 원본은 던전 퀘스트 보상 줄(QuestRewards.lua, data-forever-quests.lua)만 만들고 공격대는 없다.
-- 지금은 오닉시아의 둥지 하나, 묶음 둘.
-- 1) 오닉시아의 머리 → 수도에 전하는 퀘스트 → 다음 퀘스트에서 보상 셋 중 하나.
--   얼라이언스 7495 "Victory for the Alliance" (볼바르) → 7496 "Celebrating Good Times" (매팅글리)
--   호드 7490 "Victory for the Horde" (스랄) → 7491 "For All To See" (룬탁)
-- 보상 (2026-12-13): 와우헤드 Forever 퀘스트 7496 (Forever 플레이어 댓글로 확인), ForeverDungeonLoot 1.14.2,
--   NeedRoll 2.5.4, 원본 Token.lua 의 [18423]/[18422] 가 모두 18406, 18403, 18404.
-- 2) 쿠엘세라 (2026-12-15): 혈투의 전장 책 18401 포로르의 용 사냥 개론 → 7507 라이드로스에게 전하기 → 7508 → 7509
--   "The Forging of Quel'Serrar" (오닉시아가 불을 뿜어 달군 칼날을 시체에 꽂는다), 보상 18348 쿠엘세라.
--   와우헤드 classic 퀘스트 7509, warcraft.wiki.gg. 원본은 쿠엘세라를 도서 목록에서 막아 두고 책 토큰으로만 보여 준다.
-- 진영 퀘스트는 내 진영만 (모르면 둘 다). 원본 페이지에 묶음의 보상 아이템이 하나라도 들어오면 그 묶음은 사라진다 (둘 다면 줄도).
--
-- 지울 때: 이 파일, toc 한 줄, tests/test.py 의 파일 목록, tests/test25.py, Labels.lua 의 RAID_QUEST 줄들, Dict.lua 의 퀘스트 이름 셋
local _, ns = ...
local Data, L = ns.Data, ns.L

local format, tinsert = string.format, table.insert

-- [원본 페이지 키] = { 묶음 … }, 묶음 = { 보상 = { … }, 퀘스트 = { { 진영 (nil = 둘 다), 퀘스트 번호, 영어 이름, 시작 아이템, 전할 곳 (L.RAID_QUEST_TO 키) } … } }
local RAIDS = {
	OnyxiasLair = {
		{
			rewards = { 18406, 18403, 18404 }, -- Onyxia Blood Talisman, Dragonslayer's Signet, Onyxia Tooth Pendant
			quests = {
				{ "Alliance", 7495, "Victory for the Alliance", 18423, "BOLVAR" },
				{ "Horde", 7490, "Victory for the Horde", 18422, "THRALL" },
			},
		},
		{
			rewards = { 18348 }, -- Quel'Serrar
			quests = { { nil, 7509, "The Forging of Quel'Serrar", 18401, "LYDROS" } },
		},
	},
}

local function questName(id, en)
	local get = C_QuestLog and (C_QuestLog.GetTitleForQuestID or C_QuestLog.GetQuestInfo)
	if get then
		local ok, name = pcall(get, id)
		if ok and type(name) == "string" and name ~= "" then return name end
	end
	return ns.T(en)
end

local function inOriginal(c, ids)
	local want = {}
	for _, id in ipairs(ids) do want[id] = true end
	for _, boss in ipairs(type(c) == "table" and c.items or {}) do
		for diff, rows in pairs(type(boss) == "table" and boss or {}) do
			if type(diff) == "number" and type(rows) == "table" then
				for _, e in ipairs(rows) do
					if type(e) == "table" and want[e[2]] then return true end
				end
			end
		end
	end
	return false
end

Data.AddRows("AtlasLootContinued_DungeonsAndRaids", function(c, key)
	local raid = RAIDS[key]
	if not raid then return nil end
	local mine = UnitFactionGroup and UnitFactionGroup("player")
	local items = {}
	for _, g in ipairs(raid) do
		if not inOriginal(c, g.rewards) then
			for _, q in ipairs(g.quests) do
				if q[1] == nil or mine ~= "Alliance" and mine ~= "Horde" or q[1] == mine then
					tinsert(items, { header = true, section = true, en = q[3],
						text = format(L.RAID_QUEST_HEAD, questName(q[2], q[3]), L.RAID_QUEST_TO[q[5]]) })
					tinsert(items, { itemID = q[4], note = L.RAID_QUEST_START, noToken = true })
				end
			end
			tinsert(items, { header = true, section = true, en = "Rewards",
				text = #g.rewards > 1 and L.RAID_QUEST_CHOICE or L.RAID_QUEST_REWARD })
			for _, id in ipairs(g.rewards) do tinsert(items, { itemID = id }) end
		end
	end
	if #items == 0 then return nil end
	return { { en = "Quest Rewards", name = L.RAID_QUESTS, below = true, items = items } }
end)
