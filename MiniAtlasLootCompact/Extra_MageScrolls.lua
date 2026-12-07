-- 그림자송곳니 성채, 붉은십자군 수도원 도서관, 스칼로맨스 가운데 칸 "기타 목록" 아래 "마법사 두루마리" 줄 (원본 AtlasLoot 던전 페이지에 없는 줄).
-- 무기 두루마리(마법사 전용)를 그 던전 보스가 떨구는 무기에 쓰면 다른 무기가 된다: 두루마리와 변경된 결과물을 보여 준다.
-- 번호: 와우헤드 Forever 두루마리 툴팁(어느 무기에 쓰는지), method.gg / wowforever.be 마법사 두루마리 글(결과물). 게임 확인 전 (2026-12-07).
--
-- 던전 이름이 아니라 재료 무기가 원본 보스 표에 있는 던전에 붙인다. 원본 페이지에 결과물이 들어오면 줄이 사라진다.
-- 지울 때: 이 파일, toc 한 줄, tests/test.py 의 파일 목록, tests/test19.py
local _, ns = ...
local Data, L = ns.Data, ns.L

local MODULE = "AtlasLootContinued_DungeonsAndRaids"
-- { 재료 무기, 두루마리, 결과물 }
local SCROLLS = {
	{ 273637, 277490, 276631 }, -- 실버레인의 칼날 + 사브르의 두루마리 = 냉기화염 사브르
	{ 7714, 217496, 217497 }, -- 최면의 단검 + 칼날의 두루마리 = Narpas Sword
	{ 13964, 277504, 276632 }, -- 마녀의 비수 + 지혜의 두루마리 = Wit's Edge
}

-- 원본 페이지의 어느 줄에든 이 아이템이 있는지
local function hasItem(c, id)
	for _, boss in ipairs(c.items or {}) do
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

Data.AddRows(MODULE, function(c)
	local items = {}
	for _, s in ipairs(SCROLLS) do
		if hasItem(c, s[1]) and not hasItem(c, s[3]) then
			items[#items + 1] = { itemID = s[2] }
			items[#items + 1] = { itemID = s[3], note = L.MAGE_SCROLL_RESULT }
		end
	end
	if #items == 0 then return nil end
	return { { en = "Mage Scrolls", name = L.MAGE_SCROLLS, below = true, items = items } }
end)
