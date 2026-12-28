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
-- 3) 평판 탭 하이잘의 수호자 (2026-12-28): 퀘스트 96414 "Choice Ammunition" (아이사라 나이트메도우, 하이잘 산 71, 51) 에서
--   사냥꾼 탄약 설계도 둘 중 하나. 조건(약간 우호적, 60레벨, 기계공학 300)은 Questie 이슈 8868 (직접 확인한 사람의 보고),
--   하나 고르고 나머지는 나중에 준다는 것은 와우헤드 Forever 퀘스트 본문. 나머지를 주는 때(후속 96415 로 보임)는 확인된 자료가 없다.
--   연금술 96404 "A Useful Concoction" (영약 제조법 넷, 연금술 300), 마법부여 96422 "Dust to Dust" (주문식 넷, 300) 도 같은 사람이
--   하나를 고르게 한다. 보상·약간 우호적은 와우헤드 Forever, 마법부여 300 은 QuestieDB. 후속 퀘스트 96405~96407, 96423.
--   QuestieDB 는 이 셋에 직업 제한 값도 적어 두었지만 서로 어긋나고 다른 자료에는 없어 싣지 않는다.
-- 4) 전문기술 탭 "퀘스트 보상 도안" 줄 (2026-12-28): 클래식 퀘스트 보상 도안. 아래 QUEST_RECIPES.
-- 진영 퀘스트는 내 진영만 (모르면 둘 다). 원본 페이지에 묶음의 보상 아이템이 하나라도 들어오면 그 묶음은 사라진다 (둘 다면 줄도).
--
-- 지울 때: 이 파일, toc 한 줄, tests/test.py 의 파일 목록, tests/test25.py, Labels.lua 의 RAID_QUEST 줄들, Dict.lua 의 퀘스트 이름들, HYJAL_ · QUEST_RECIPE 줄들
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

local function questName(id, en, kr)
	local get = C_QuestLog and (C_QuestLog.GetTitleForQuestID or C_QuestLog.GetQuestInfo)
	if get then
		local ok, name = pcall(get, id)
		-- 번역이 안 된 퀘스트는 한국어 클라이언트가 "[영어 이름]" 으로 준다
		if ok and type(name) == "string" and name ~= "" and not name:find("^%[") then return name end
	end
	return kr or ns.T(en)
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

-- 하이잘의 수호자: 아이사라 나이트메도우가 전문기술마다 하나를 고르게 하는 도안 퀘스트 (나머지는 후속 퀘스트)
-- { 퀘스트 번호, 영어 이름, 조건 (L 키), { 도안 } }
local HYJAL = {
	{ 96404, "A Useful Concoction", "HYJAL_NEED_ALCHEMY", { 274277, 274278, 274279, 274280 } }, -- Flask of Natural Accuracy, Aggression, Precision, Swiftness
	{ 96422, "Dust to Dust", "HYJAL_NEED_ENCHANTING", { 274391, 274392, 274395, 274400 } }, -- Off Hand Superior Intellect, Excellent Spirit; Shield Excellent Stamina, Critical Strike
	{ 96414, "Choice Ammunition", "HYJAL_AMMO_NEED", { 274389, 274390 } }, -- Swiftfeather Arrow, Swiftstrike Shot
}
Data.AddRows("AtlasLootContinued_Factions", function(c, key)
	if key ~= "GuardiansOfHyjal" then return nil end
	local items = {}
	for _, q in ipairs(HYJAL) do
		if not inOriginal(c, q[4]) then
			tinsert(items, { header = true, section = true, en = q[2], text = format(L.RAID_QUEST_HEAD, questName(q[1], q[2]), L.HYJAL_AMMO_FROM) })
			tinsert(items, { header = true, section = true, en = "Rewards", text = L.HYJAL_AMMO_CHOICE })
			for _, id in ipairs(q[4]) do tinsert(items, { itemID = id, note = L[q[3]] }) end
		end
	end
	if #items == 0 then return nil end
	return { { en = "Quest Rewards", name = L.RAID_QUESTS, items = items } }
end)

-- 전문기술 탭: 클래식 퀘스트가 보상으로 주는 도안 (전문기술마다 "퀘스트 보상 도안" 줄, 주는 사람마다 묶음, 도안 숙련도 순).
-- 원본 출처 자료(source-forever*.lua)와 목록에 없는 것만. 2026-12-28: 도안 → 퀘스트, 주는 사람, 위치, 레벨, 진영은
-- 설치된 QuestieDB (Forever), 한국어 이름은 와우헤드 Forever 한국어 (게임이 이름을 주면 그것을 먼저 쓴다).
-- 원본 전문기술 페이지는 도안이 아니라 제작 주문 번호를 올리므로 번호가 겹칠 수 있어 inOriginal 로 거르지 않는다.
-- recipes = { 도안, 퀘스트, 영어 이름, 한국어 이름, 필요 레벨, class = 직업 전용, book = 퀘스트를 시작하는 책 }
local QUEST_RECIPES = {
	BlacksmithingForever = {
		{ npc = "Tormus Deepforge", kr = "토르무스 딥포지", zone = 1537, x = 49, y = 42, side = "Alliance", recipes = {
			{ 3609, 1578, "Supplying the Front", "전방 보급품 조달", 1 }, -- Plans: Copper Chain Vest
			{ 6735, 1618, "Gearing Redridge", "붉은마루산맥 무기 조달", 1 }, -- Plans: Ironforge Breastplate
		} },
		{ npc = "Orokk Omosh", kr = "오로크 오모쉬", zone = 1637, x = 79, y = 22, side = "Horde", recipes = {
			{ 7978, 2752, "On Iron Pauldrons", "강철 어깨갑옷", 32 }, -- Plans: Barbaric Iron Shoulders
			{ 7979, 2751, "Barbaric Battlements", "야만전사의 갑옷", 32 }, -- Plans: Barbaric Iron Breastplate
			{ 7980, 2754, "Horns of Frenzy", "광란의 뿔", 32 }, -- Plans: Barbaric Iron Helm
			{ 7981, 2753, "Trampled Under Foot", "발 밑의 적", 32 }, -- Plans: Barbaric Iron Boots
			{ 7982, 2755, "Joys of Omosh", "오모쉬의 기쁨", 32 }, -- Plans: Barbaric Iron Gloves
		} },
		{ npc = "Hank the Hammer", kr = "쇠망치 행크", zone = 1519, x = 63, y = 37, side = "Alliance", recipes = {
			{ 9367, 2758, "The Origins of Smithing", "대장기술의 근원", 40 }, -- Plans: Golden Scale Gauntlets
		} },
		{ npc = "Galvan the Ancient", kr = "전설의 대장장이 갈반", zone = 33, x = 51, y = 20, recipes = {
			{ 7983, 2761, "Smelt On, Smelt Off", "대장기술과 채광", 40 }, -- Plans: Ornate Mithril Pants
			{ 7984, 2762, "The Great Silver Deceiver", "훌륭한 가짜배기 은", 40 }, -- Plans: Ornate Mithril Gloves
			{ 7985, 2763, "The Art of the Imbue", "보석 채취", 40 }, -- Plans: Ornate Mithril Shoulder
		} },
		{ npc = "Derotain Mudsipper", kr = "데로타인 머드시퍼", zone = 440, x = 51, y = 29, recipes = {
			{ 12687, 7659, "Imperial Plate Shoulders", "황제의 판금 어깨보호구", 50 }, -- Plans: Imperial Plate Shoulders
			{ 12688, 7653, "Imperial Plate Belt", "황제의 판금 허리띠", 50 }, -- Plans: Imperial Plate Belt
			{ 12690, 7655, "Imperial Plate Bracer", "황제의 판금 팔보호구", 50 }, -- Plans: Imperial Plate Bracers
			{ 12700, 7654, "Imperial Plate Boots", "황제의 판금 장화", 50 }, -- Plans: Imperial Plate Boots
			{ 12701, 7657, "Imperial Plate Helm", "황제의 판금 투구", 50 }, -- Plans: Imperial Plate Helm
			{ 12705, 7656, "Imperial Plate Chest", "황제의 판금 흉갑", 50 }, -- Plans: Imperial Plate Chest
			{ 12715, 7658, "Imperial Plate Leggings", "황제의 판금 다리보호구", 50 }, -- Plans: Imperial Plate Leggings
		} },
		{ npc = "Kilram", kr = "킬램", zone = 618, x = 61, y = 37, recipes = {
			{ 12821, 5306, "Snakestone of the Shadow Huntress", "어둠사냥꾼의 뱀돌", 50 }, -- Plans: Dawn's Edge
		} },
		{ npc = "Lilith the Lithe", kr = "호리호리한 릴리스", zone = 618, x = 61, y = 37, recipes = {
			{ 12824, 5305, "Sweet Serenity", "진홍십자군 작업복", 50 }, -- Plans: Enchanted Battlehammer
		} },
		{ npc = "Seril Scourgebane", kr = "세릴 스컬지베인", zone = 618, x = 61, y = 37, recipes = {
			{ 12825, 5307, "Corruption", "부패의 검", 50 }, -- Plans: Blazing Rapier
		} },
		{ npc = "Lorax", kr = "로락스", zone = 618, x = 64, y = 74, recipes = {
			{ 12696, 5127, "The Demon Forge", "악마의 룬", 55 }, -- Plans: Demon Forged Breastplate
		} },
		{ npc = "Malyfous Darkhammer", kr = "말리퍼스 다크해머", zone = 618, x = 61, y = 39, recipes = {
			{ 12699, 5124, "Fiery Plate Gauntlets", "불꽃의 판금 건틀릿", 55 }, -- Plans: Fiery Plate Gauntlets
		} },
		{ recipes = {
			{ 12725, 7651, "Enchanted Thorium Platemail: Volume III", "마력깃든 토륨 갑옷 III", 55, book = 18771 }, -- Plans: Enchanted Thorium Helm
			{ 12726, 7650, "Enchanted Thorium Platemail: Volume II", "마력깃든 토륨 갑옷 II", 60, book = 18770 }, -- Plans: Enchanted Thorium Leggings
			{ 12727, 7649, "Enchanted Thorium Platemail: Volume I", "마력깃든 토륨 갑옷 I", 60, book = 18769 }, -- Plans: Enchanted Thorium Breastplate
		} },
	},
	LeatherworkingForever = {
		{ npc = "Veren Tallstrider", kr = "베렌 톨스트라이더", zone = 1638, x = 44, y = 45, side = "Horde", recipes = {
			{ 5083, 769, "Kodo Hide Bag", "코도 가죽 가방", 4 }, -- Pattern: Kodo Hide Bag
		} },
		{ npc = "Lotherias", kr = "로서리아스", zone = 1657, x = 64, y = 22, side = "Alliance", recipes = {
			{ 6710, 1582, "Moonglow Vest", "달빛 조끼", 8 }, -- Pattern: Moonglow Vest
		} },
		{ npc = "Ebru", kr = "에브루", zone = 17, x = 46, y = 36, recipes = {
			{ 6476, 1487, "Deviate Eradication", "돌연변이 짐승 섬멸", 15 }, -- Pattern: Deviate Scale Belt
		} },
		{ npc = "Pratt McGrubben", kr = "프랫 맥그루벤", zone = 357, x = 31, y = 43, side = "Alliance", recipes = {
			{ 8403, 2848, "Wild Leather Shoulders", "야생 가죽 어깨보호구", 30 }, -- Pattern: Wild Leather Shoulders
			{ 8404, 2849, "Wild Leather Vest", "야생 가죽 조끼", 30 }, -- Pattern: Wild Leather Vest
			{ 8405, 2850, "Wild Leather Helmet", "야생 가죽 투구", 30 }, -- Pattern: Wild Leather Helmet
			{ 8406, 2851, "Wild Leather Boots", "야생 가죽 장화", 30 }, -- Pattern: Wild Leather Boots
			{ 8407, 2852, "Wild Leather Leggings", "야생 가죽 다리보호구", 30 }, -- Pattern: Wild Leather Leggings
			{ 8408, 2853, "Master of the Wild Leather", "야생 가죽 세공의 대가", 30 }, -- Pattern: Wild Leather Cloak
		} },
		{ npc = "Jangdor Swiftstrider", kr = "장도르 스위프트스트라이더", zone = 357, x = 74, y = 43, side = "Horde", recipes = {
			{ 8403, 2855, "Wild Leather Shoulders", "야생 가죽 어깨보호구", 30 }, -- Pattern: Wild Leather Shoulders
			{ 8404, 2856, "Wild Leather Vest", "야생 가죽 조끼", 30 }, -- Pattern: Wild Leather Vest
			{ 8405, 2857, "Wild Leather Helmet", "야생 가죽 투구", 30 }, -- Pattern: Wild Leather Helmet
			{ 8406, 2858, "Wild Leather Boots", "야생 가죽 장화", 30 }, -- Pattern: Wild Leather Boots
			{ 8407, 2859, "Wild Leather Leggings", "야생 가죽 다리보호구", 30 }, -- Pattern: Wild Leather Leggings
			{ 8408, 2860, "Master of the Wild Leather", "야생 가죽 세공의 대가", 30 }, -- Pattern: Wild Leather Cloak
		} },
	},
	AlchemyForever = {
		{ npc = "Rane Yorick", kr = "레인 요릭", zone = 130, x = 53, y = 13, side = "Horde", recipes = {
			{ 4597, 429, "Wild Hearts", "늑대의 심장", 10 }, -- Recipe: Discolored Healing Potion
		} },
		{ npc = "Quinn Yorick", kr = "쿠인 요릭", zone = 130, x = 53, y = 13, side = "Horde", recipes = {
			{ 4597, 91920, "Wild Eyes", "야생의 눈", 10 }, -- Recipe: Discolored Healing Potion
		} },
		{ npc = "Odd Child", kr = "특이한 아이", zone = 40, x = 43, y = 73, side = "Alliance", recipes = {
			{ 4597, 92110, "My First Real Potion", "생애 첫 진짜 물약", 10 }, -- Recipe: Discolored Healing Potion
		} },
		{ npc = "Lucien Tosselwrench", kr = "루시앙 토셀렌치", zone = 3, x = 26, y = 44, recipes = {
			{ 4624, 715, "Liquid Stone", "액체 돌", 35 }, -- Recipe: Lesser Stoneshield Potion
		} },
	},
	CookingForever = {
		{ npc = "Zarrin", kr = "자린", zone = 141, x = 57, y = 61, side = "Alliance", recipes = {
			{ 5482, 4161, "Recipe of the Kaldorei", "칼도레이 조리법", 1 }, -- Recipe: Kaldorei Spider Kabob
		} },
		{ npc = "Ragnar Thunderbrew", kr = "라그나르 썬더브루", zone = 1, x = 47, y = 52, side = "Alliance", recipes = {
			{ 2889, 384, "Beer Basted Boar Ribs", "맥주로 양념한 멧돼지 갈비", 5 }, -- Recipe: Beer Basted Boar Ribs
		} },
		{ npc = "Salma Saldean", kr = "살마 살딘", zone = 40, x = 56, y = 31, side = "Alliance", recipes = {
			{ 2697, 22, "Goretusk Liver Pie", "뿔엄니멧돼지 간 파이", 9 }, -- Recipe: Goretusk Liver Pie
			{ 728, 38, "Westfall Stew", "서부정통 스튜 조리", 9 }, -- Recipe: Westfall Stew
		} },
		{ npc = "Alanndarian Nightsong", kr = "알란다리안 나이트송", zone = 148, x = 38, y = 41, side = "Alliance", recipes = {
			{ 5486, 2178, "Easy Strider Living", "간단한 타조 요리", 9 }, -- Recipe: Strider Stew
		} },
		{ npc = "Vidra Hearthstove", kr = "비드라 하트스토브", zone = 38, x = 35, y = 49, side = "Alliance", recipes = {
			{ 3679, 418, "Thelsamar Blood Sausages", "텔사마 선지 소시지", 7 }, -- Recipe: Blood Sausage
		} },
		{ npc = "Agent Kearnen", kr = "첩보원 켈넌", zone = 40, x = 68, y = 70, side = "Alliance", recipes = {
			{ 18160, 2359, "Klaven's Tower", "클라벤의 탑", 20, class = "ROGUE" }, -- Recipe: Thistle Tea
		} },
		{ npc = "Taskmaster Fizzule", kr = "감독관 피줄", zone = 17, x = 55, y = 6, side = "Horde", recipes = {
			{ 18160, 2478, "Mission: Possible But Not Probable", "미션 임파서블: 잘하면 가능", 20, class = "ROGUE" }, -- Recipe: Thistle Tea
		} },
		{ npc = "Marek Ironheart", kr = "마렉 아이언하트", zone = 38, x = 82, y = 62, side = "Alliance", recipes = {
			{ 3678, 385, "Crocolisk Hunting", "악어 사냥", 10 }, -- Recipe: Crocolisk Steak
		} },
		{ npc = "Dockmaster Baren", kr = "항구주임 바렌", zone = 44, x = 23, y = 47, side = "Alliance", recipes = {
			{ 3680, 127, "Selling Fish", "물고기 매매", 16 }, -- Recipe: Murloc Fin Soup
		} },
		{ npc = "Grub", kr = "그럽", zone = 17, x = 55, y = 32, side = "Horde", recipes = {
			{ 5487, 862, "Dig Rat Stew", "들쥐 스튜", 15 }, -- Recipe: Dig Rat Stew
		} },
		{ npc = "Chef Breanna", kr = "주방장 브리나", zone = 44, x = 18, y = 44, side = "Alliance", recipes = {
			{ 2699, 92, "Redridge Goulash", "붉은마루산 굴라시 스튜", 15 }, -- Recipe: Redridge Goulash
		} },
		{ npc = "Chef Grual", kr = "주방장 그루얼", zone = 10, x = 74, y = 43, side = "Alliance", recipes = {
			{ 2701, 90, "Seasoned Wolf Kabobs", "늑대 양념 케밥", 18 }, -- Recipe: Seasoned Wolf Kabob
			{ 3683, 93, "Dusky Crab Cakes", "갈색 게살 케이크", 17 }, -- Recipe: Gooey Spider Cake
		} },
		{ npc = "Krusk", kr = "크루스크", zone = 267, x = 63, y = 21, side = "Horde", recipes = {
			{ 3734, 498, "The Rescue", "포로 구출", 17 }, -- Recipe: Big Bear Steak
		} },
		{ npc = "James Halloran", kr = "제임스 할로란", zone = 11, x = 9, y = 56, side = "Alliance", recipes = {
			{ 3681, 471, "Apprentice's Duties", "수습생의 임무", 18 }, -- Recipe: Crocolisk Gumbo
		} },
		{ npc = "Apothecary Lydon", kr = "연금술사 라이던", zone = 267, x = 61, y = 19, side = "Horde", recipes = {
			{ 3735, 501, "Elixir of Pain", "고통의 비약", 21 }, -- Recipe: Hot Lion Chops
		} },
		{ npc = "Ormer Ironbraid", kr = "오머 아이언브레이드", zone = 11, x = 38, y = 51, side = "Alliance", recipes = {
			{ 3682, 296, "Ormer's Revenge", "오머의 복수", 22 }, -- Recipe: Curiously Tasty Omelet
		} },
		{ npc = "Darren Malvew", kr = "다렌 말뷰", zone = 267, x = 52, y = 56, side = "Alliance", recipes = {
			{ 3736, 564, "Costly Menace", "크나큰 위협", 30 }, -- Recipe: Tasty Lion Steak
		} },
		{ npc = "Chef Jessen", kr = "주방장 예센", zone = 267, x = 52, y = 59, side = "Alliance", recipes = {
			{ 3737, 555, "Soothing Turtle Bisque", "독특한 거북이 비스크", 28 }, -- Recipe: Soothing Turtle Bisque
		} },
		{ npc = "Christoph Jeffcoat", kr = "크리스토프 제프코트", zone = 267, x = 62, y = 19, side = "Horde", recipes = {
			{ 3737, 7321, "Soothing Turtle Bisque", "독특한 거북이 비스크", 28 }, -- Recipe: Soothing Turtle Bisque
		} },
		{ npc = "Rigglefuzz", kr = "리글퍼즈", zone = 3, x = 42, y = 53, recipes = {
			{ 4609, 703, "Barbecued Buzzard Wings", "대머리수리 날개 구이", 33 }, -- Recipe: Barbecued Buzzard Wing
		} },
	},
	TailoringForever = {
		{ npc = "Nilith Lokrav", kr = "닐리스 로크라브", zone = 51, x = 41, y = 75, recipes = {
			{ 10463, 3402, "The Undermarket", "암거래상단", 43 }, -- Pattern: Shadoweave Mask
		} },
	},
	EngineeringForever = {
		{ npc = "Rigglefuzz", kr = "리글퍼즈", zone = 3, x = 42, y = 53, recipes = {
			{ 6672, 1559, "Flash Bomb Recipe", "섬광탄 제조법", 30 }, -- Schematic: Flash Bomb
		} },
	},
}

local function areaName(id)
	local ok, name = pcall(function() return ns.AREA_KR and ns.AREA_KR[id] or C_Map.GetAreaInfo(id) end)
	return ok and type(name) == "string" and name or ""
end

Data.AddRows("AtlasLootContinued_Crafting", function(_, key)
	local groups = QUEST_RECIPES[key]
	if not groups then return nil end
	local mine = UnitFactionGroup and UnitFactionGroup("player")
	if mine ~= "Alliance" and mine ~= "Horde" then mine = nil end
	local function forMe(g) return not (mine and g.side) or g.side == mine end
	-- 내 진영도 받는 도안은 내 진영 퀘스트만. 상대 진영만 받는 도안은 뒤에 (진영은 머리글에)
	local got = {}
	for _, g in ipairs(groups) do
		if forMe(g) then for _, r in ipairs(g.recipes) do got[r[1]] = true end end
	end
	local items = {}
	local function add(own)
		for _, g in ipairs(groups) do
			if forMe(g) == own then
				local rows = {}
				for _, r in ipairs(g.recipes) do
					if own or not got[r[1]] then
						if r.book then tinsert(rows, { itemID = r.book, note = L.RAID_QUEST_START, noToken = true }) end
						local note = format(L.QUEST_RECIPE_NOTE, questName(r[2], r[3], ns.KO and r[4]), r[5])
						if r.class then
							-- 직업 이름을 직업 색으로 (Extra_ClassQuests.lua 의 머리글과 같게)
							local name = _G.LOCALIZED_CLASS_NAMES_MALE and _G.LOCALIZED_CLASS_NAMES_MALE[r.class] or L.QUEST_RECIPE_ROGUE
							local color = _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[r.class]
							if color and type(color.colorStr) == "string" then name = "|c"..color.colorStr..name.."|r" end
							note = note.." · "..name
						end
						tinsert(rows, { itemID = r[1], note = note })
					end
				end
				if #rows > 0 then
					local text = g.npc and format(L.QUEST_RECIPE_FROM, areaName(g.zone), ns.KO and g.kr or g.npc, g.x, g.y) or L.QUEST_RECIPE_BOOK
					if g.side then text = text.." · "..(ns.KO and ns.DIFF_KR[g.side] or g.side) end
					tinsert(items, { header = true, section = true, en = g.npc or "Book", text = text })
					for _, r in ipairs(rows) do tinsert(items, r) end
				end
			end
		end
	end
	add(true)
	add(false)
	if #items == 0 then return nil end
	return { { en = "Quest Recipes", name = L.QUEST_RECIPES, items = items } }
end)
