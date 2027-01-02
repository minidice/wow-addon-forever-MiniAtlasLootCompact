-- Mini AtlasLoot Compact: 던전 | 보스 | 아이템 3단 창, 미니맵 버튼, 슬래시 명령어
local ADDON, ns = ...
local UI, Data, L, T = ns.UI, ns.Data, ns.L, ns.T
local Filter = ns.Filter
local C = UI.C

local CreateFrame, GameTooltip = CreateFrame, GameTooltip
local format, tostring, type = string.format, tostring, type

-- 최신/구버전 API 둘 다 지원
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
local GetItemIcon = (C_Item and C_Item.GetItemIconByID) or _G.GetItemIcon
local RequestItem = C_Item and C_Item.RequestLoadItemDataByID
local function QualityColor(q)
	local c = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
	if c then return c.r, c.g, c.b end
	return 0.8, 0.8, 0.8
end

local DEFAULTS = {
	minimap = { hide = false, minimapPos = 200 },
	-- hideOriginalIcon: 원본 AtlasLoot 미니맵 버튼 숨기기. 처음 값은 boot 에서 정한다 (보통 켜짐)
	scale = 1,
	itemView = "icon", -- "icon" (2열 x 15행) | "list" (한 줄)
	sourceTip = true, -- 아이템 툴팁 모양: true = Compact (출처 줄 한글, 던전 공용 도안 "보스 공용" 한 줄), false = 기본 (SourceTip.lua)
	skin = "native", -- 창 모양: "native" (게임 창 템플릿) | "flat" (색 상자). UI.lua
	filter = { off = {}, stats = {}, open = false }, -- 아이템 필터: 꺼진 칸, 능력치 조건, 판 열림 (Filter.lua)
	filterSets = {}, -- 저장한 필터들 (Filter.Save)
}

local db
local frame, dungeonList, bossList, itemList, itemGrid, searchBox, itemBox
-- 아이템 이름 검색 중이면 { q=, results=, count=, waiting=, over=, open= } (오른쪽 칸이 검색 결과를 보여 준다)
local search
local MAX_RESULTS = 300
local nameQueue, lastNameEvent = {}, 0 -- 이름을 서버에 물어볼 아이템, 마지막으로 이름이 온 시각
local function Now() return GetTime and GetTime() or 0 end
-- dungeon/boss = 왼쪽/가운데 칸에서 고른 것 (탭이 바뀌어도 이름은 그대로 둔다)
-- diff = 오른쪽 칸 난이도(진영, 방어구 종류), openSets = 펼친 세트
-- hidden = 필터로 숨긴 줄 수 (제목 줄과 필터 버튼에), waiting / missing = 능력치 조건을 아직 / 끝내 못 본 아이템 수
local state = { tab = "dungeons", dungeon = nil, boss = nil, dungeons = {}, bosses = {}, items = {},
	diff = nil, diffs = {}, openSets = {}, hidden = 0, waiting = 0, missing = 0 }
-- 아이템 필터 버튼, 펼침 판, 판 안의 칸 버튼들
local filterButton, filterPanel, filterToggles = nil, nil, {}
-- 탭마다 마지막으로 본 것 (탭을 다시 누르면 그대로 돌아온다)
local tabCache = {}

-- ---------------------------------------------------------------------------
-- 레벨 범위 색 (내 레벨 기준)
-- ---------------------------------------------------------------------------
local function LevelText(lr)
	if not lr then return "" end
	local lo, hi = lr[2] or lr[1], lr[3] or lr[2]
	if not lo or not hi then return "" end
	local my = UnitLevel("player") or 0
	local color
	if my < (lr[1] or lo) then color = "|cffff4040"        -- 입장 불가
	elseif my < lo then color = "|cffff9933"               -- 아직 어려움
	elseif my <= hi then color = "|cff66dd66"              -- 적정
	else color = "|cff888888" end                          -- 지난 던전
	return format("%s%d-%d|r", color, lo, hi)
end

-- ---------------------------------------------------------------------------
-- 공통: 한 줄 묶음 머리글 ("던전 34 ─────")
-- ---------------------------------------------------------------------------
local function AddHeader(row)
	row.head = UI.Text(row, 11, C.header)
	row.head:SetPoint("LEFT", 6, 0)
	row.headLine = UI.Solid(row, "ARTWORK", C.line)
	row.headLine:SetHeight(1)
	row.headLine:SetPoint("LEFT", row.head, "RIGHT", 6, 0)
	row.headLine:SetPoint("RIGHT", row, "RIGHT", -4, 0)
end

local function ShowHeader(row, text, count)
	row.head:SetText(count and format("%s |cff888888%d|r", text, count) or text)
	row.head:Show() row.headLine:Show()
	if row.sel then UI.SetSelected(row, false) end
end

local function HideHeader(row)
	row.head:Hide() row.headLine:Hide()
end

-- ---------------------------------------------------------------------------
-- 왼쪽: 던전 목록 (한 줄: 이름 ... [신규] 레벨)
-- ---------------------------------------------------------------------------
-- 칸이 좁으면 이름만 (ApplyLayout 이 정함). 목록 칸은 너비에 따라 한 단계씩: 225 아래 = 신규 표시를 빼고,
-- 180 아래 = 레벨도 뺀다. 보스 칸은 190 아래 = 번호·레벨을 뺀다
local BADGE_C1, LEVEL_C1, NARROW_C2 = 225, 180, 190
local stage1, narrow2 = 0, false -- stage1: 0 = 다, 1 = 레벨만, 2 = 이름만
-- 전리품 칸: 좁으면(NARROW_C3 아래) 목록 보기는 이름만 (부위 · 종류 · 드랍 빼고), 아이콘 보기는 한 줄 칸 수를 너비에 맞춘다
-- (칸 하나 GRID_CELL 이상이 되는 만큼, 1칸부터 상한 없음, 두 칸이면 원본 배치). 좁아서 난이도 버튼이 제목 줄에 안 들어가면 그 아래 한 줄로 (diffDown)
local NARROW_C3, GRID_CELL, GRID_GAP = 420, 230, 4
local narrow3, gridCols, col3W, diffDown = false, 2, 510, false

local function CreateDungeonRow(row)
	UI.RowBase(row)
	row.name = UI.Text(row, 12, C.text)
	row.name:SetPoint("LEFT", 8, 0)
	row.name:SetPoint("RIGHT", row, "RIGHT", -66, 0)
	row.lvl = UI.Text(row, 11, C.text, "RIGHT")
	row.lvl:SetPoint("RIGHT", -4, 0)
	row.badge = UI.Text(row, 9, C.new, "RIGHT")
	row.badge:SetPoint("RIGHT", -40, 0)
	AddHeader(row)
	row.OnEnterExtra = function(self)
		local d = self.data
		if not d or d.header or d.sub then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(d.kr, C.gold[1], C.gold[2], C.gold[3])
		if d.en ~= d.kr then GameTooltip:AddLine(d.en, 0.6, 0.6, 0.6) end
		local lr = d.level
		if lr and lr[1] and lr[2] and lr[3] then GameTooltip:AddLine(format(L.TT_LEVEL, lr[1], lr[2], lr[3]), 1, 1, 1) end
		if d.shared then GameTooltip:AddLine(format(L.SHARED_PLACES, d.places or 0), 1, 1, 1)
		else GameTooltip:AddLine(format(Data.tab.numbered and L.TT_BOSSES or L.TT_ENTRIES, d.numBosses or 0), 1, 1, 1) end
		if d.isNew then GameTooltip:AddLine(L.NEW, C.new[1], C.new[2], C.new[3]) end
		GameTooltip:Show()
	end
	-- 직접 고르면 아이템 검색은 닫는다. 보스 줄(검색 중에만 보임)은 그 보스까지 고른다
	row:SetScript("OnClick", function(self)
		local d = self.data
		if not d or d.header then return end
		ns.CancelItemSearch()
		ns.SelectDungeon(d.key, d.bossIndex)
	end)
end

local function UpdateDungeonRow(row, d)
	if d.header then
		row.name:Hide() row.lvl:Hide() row.badge:Hide()
		ShowHeader(row, d.text, d.count)
		return
	end
	HideHeader(row)
	row.name:ClearAllPoints()
	row.name:SetPoint("RIGHT", row, "RIGHT", (stage1 == 2 and -4) or (stage1 == 1 and -40) or -66, 0)
	if d.sub then
		-- 검색: 이름이 맞은 보스를 던전 아래에 한 칸 들여서
		row.name:SetPoint("LEFT", 20, 0)
		row.name:SetText(L.SUB_MARK..d.text)
		row.name:SetTextColor(C.sub[1], C.sub[2], C.sub[3])
		row.name:Show() row.lvl:Hide() row.badge:Hide()
		UI.SetSelected(row, not search and d.bossIndex ~= nil and d.key == state.dungeon and d.bossIndex == state.boss)
		return
	end
	row.name:SetPoint("LEFT", 8, 0)
	row.name:SetText(d.kr) row.name:SetTextColor(C.text[1], C.text[2], C.text[3]) row.name:Show()
	row.lvl:SetText(LevelText(d.level))
	row.badge:SetText(d.isNew and L.NEW or "")
	if stage1 >= 1 then row.badge:Hide() else row.badge:Show() end
	if stage1 >= 2 then row.lvl:Hide() else row.lvl:Show() end
	UI.SetSelected(row, not search and d.key == state.dungeon)
end

-- ---------------------------------------------------------------------------
-- 가운데: 보스 목록 (한 줄: 번호 <레벨> [희귀 표식] 이름)
-- ---------------------------------------------------------------------------
-- 원본 ItemDB.lua 의 SpecialMobList 와 같은 아틀라스 이름
local SPECIAL_ATLAS = {
	rare = "nameplates-icon-elite-silver", elite = "nameplates-icon-elite-gold",
	quest = "QuestNormal", questTurnIn = "QuestTurnin", vendor = "auctioneer",
}
-- 아이콘을 못 쓰는 클라이언트에서도 구분되도록 이름 색도 바꾼다
local SPECIAL_COLOR = {
	rare = { 0.72, 0.80, 1.00 }, elite = { 1.00, 0.82, 0.40 },
}
local SKULL = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull"

local function BossLevelText(lv)
	if type(lv) == "table" then return format("Lv.%d-%d", lv[1], lv[2]) end
	if type(lv) == "number" and lv ~= 999 then return format("Lv.%d", lv) end
	return ""
end

-- 아틀라스가 아닌 파일 텍스처 (원본 SpecialMobList 의 PATH_TEXTURE/파일ID 항목)
local SPECIAL_FILE = { scourgeInvasion = 133446 }

-- 표식 아이콘을 그린다. 이 클라이언트에 그 아틀라스가 없으면 false (재사용 행에 이전 아이콘이 남지 않게 먼저 비운다)
local function SetMark(tex, special)
	tex:SetTexture(nil)
	local file = special and SPECIAL_FILE[special]
	if file then tex:SetTexture(file) return true end
	local atlas = special and SPECIAL_ATLAS[special]
	if not atlas or not tex.SetAtlas then return false end
	local ok, res = pcall(tex.SetAtlas, tex, atlas)
	if not ok or res == false then return false end
	if tex.GetAtlas then return tex:GetAtlas() == atlas end
	return true
end

-- "전체" 목록의 보스 머리글: "7. 로데론 대장  Lv.19 · 희귀"
local function BossHead(b)
	local sub = {}
	local lv = b.level == 999 and "Lv.??" or BossLevelText(b.level)
	if lv ~= "" then sub[1] = lv end
	if b.special and L.SPECIAL[b.special] then sub[#sub + 1] = L.SPECIAL[b.special] end
	return (b.num and (b.num..". ") or "")..b.kr..(#sub > 0 and ("  |cff888888"..table.concat(sub, " · ").."|r") or "")
end

local function CreateBossRow(row)
	UI.RowBase(row)
	row.num = UI.Text(row, 11, C.gold, "RIGHT")
	row.num:SetPoint("LEFT", 2, 0)
	row.num:SetWidth(18)
	row.lvl = UI.Text(row, 10, C.sub, "CENTER")
	row.lvl:SetPoint("LEFT", 22, 0)
	row.lvl:SetWidth(48)
	row.skull = row:CreateTexture(nil, "OVERLAY")
	row.skull:SetSize(12, 12)
	row.skull:SetPoint("CENTER", row.lvl, "CENTER")
	row.skull:SetTexture(SKULL)
	row.mark = row:CreateTexture(nil, "OVERLAY")
	row.mark:SetSize(13, 13)
	row.mark:SetPoint("LEFT", 70, 0)
	row.name = UI.Text(row, 12, C.text)
	row.name:SetPoint("RIGHT", row, "RIGHT", -4, 0)
	AddHeader(row)
	row.OnEnterExtra = function(self)
		local b = self.data
		if not b or b.header then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(b.kr, C.gold[1], C.gold[2], C.gold[3])
		if b.en ~= b.kr then GameTooltip:AddLine(b.en, 0.6, 0.6, 0.6) end
		if b.all then GameTooltip:AddLine(L.ALL_BOSSES_TT, 1, 1, 1, true) end
		local lv = BossLevelText(b.level)
		if lv ~= "" then GameTooltip:AddLine(L.LEVEL.." "..(lv:gsub("^Lv%.", "")), 1, 1, 1) end
		local sp = b.special and L.SPECIAL[b.special]
		if sp then
			local c = SPECIAL_COLOR[b.special] or C.text
			GameTooltip:AddLine(sp, c[1], c[2], c[3])
		end
		GameTooltip:Show()
	end
	row:SetScript("OnClick", function(self)
		if self.data and not self.data.header then
			ns.CancelItemSearch()
			ns.SelectBoss(self.data.index)
		end
	end)
end

local function UpdateBossRow(row, b)
	if b.header then
		row.num:Hide() row.lvl:Hide() row.skull:Hide() row.mark:Hide() row.name:Hide()
		ShowHeader(row, b.text)
		return
	end
	HideHeader(row)
	row.num:SetText(b.num or "")
	local lv = BossLevelText(b.level)
	row.lvl:SetText(lv)
	if narrow2 then row.num:Hide() row.lvl:Hide() else row.num:Show() row.lvl:Show() end
	if b.level == 999 and not narrow2 then row.skull:Show() else row.skull:Hide() end
	-- 보스: [번호][레벨 Lv.xx][표식 70][이름 86]. 번호/레벨이 없는 기타 목록(또는 좁은 칸)은 왼쪽으로 붙여 [표식 6][이름 22] 또는 [이름 8]
	local numbered = (b.num or b.level) and not narrow2 and true or false
	local hasMark = SetMark(row.mark, b.special)
	local markX = numbered and 70 or 6
	row.mark:ClearAllPoints()
	row.mark:SetPoint("LEFT", markX, 0)
	if hasMark then row.mark:Show() else row.mark:Hide() end
	local left = numbered and 86 or (hasMark and 22 or 8)
	row.name:ClearAllPoints()
	row.name:SetPoint("LEFT", left, 0)
	row.name:SetPoint("RIGHT", row, "RIGHT", -4, 0)
	row.name:SetText(b.kr) row.name:Show()
	local c = (b.all and C.gold) or (b.extra and { 0.75, 0.75, 0.78 }) or SPECIAL_COLOR[b.special] or C.text
	row.name:SetTextColor(c[1], c[2], c[3])
	UI.SetSelected(row, not search and b.index == state.boss)
end

-- ---------------------------------------------------------------------------
-- 오른쪽: 아이템 (아이콘 보기 2열 x 15행 / 목록 보기 한 줄)
-- ---------------------------------------------------------------------------
local function ItemSubLine(itemID, dropRate, note)
	local _, _, _, _, _, itemType, subType, _, equipLoc = GetItemInfo(itemID)
	local parts = {}
	if equipLoc and equipLoc ~= "" and ns.SLOT[equipLoc] then parts[#parts + 1] = ns.SLOT[equipLoc] end
	if subType and subType ~= "" then
		local s = ns.SUBTYPE[subType] or subType
		if s ~= parts[1] then parts[#parts + 1] = s end
	elseif itemType and itemType ~= "" then
		parts[#parts + 1] = ns.SUBTYPE[itemType] or itemType
	end
	local text = table.concat(parts, " · ")
	if dropRate then
		text = text..(text ~= "" and "  " or "").."|cffffd100"..format(L.DROP, tostring(dropRate)).."|r"
	end
	-- 원본에 없는 페이지의 덧붙임 (예: 상업 관리국 도안의 호의 가격 · 숙련도)
	if note then
		text = text..(text ~= "" and "  " or "").."|cffffd100"..note.."|r"
	end
	return text
end

-- Ctrl+클릭 미리보기 (세트는 부위 전부)
local function DressUp(itemIDs)
	if not DressUpItemLink then return end
	for _, id in ipairs(itemIDs) do
		local _, link = GetItemInfo(id)
		if link then DressUpItemLink(link) end
	end
end

-- 아이콘 보기의 도안·제작 주문: 원본 AtlasLoot 처럼 누르면 칸 아래에 작은 창(만드는 아이템 · 재료). 다시 누르면 닫힘.
-- 원본의 창(AtlasLoot.Button:ExtraItemFrame_GetFrame)을 그대로 빌려 쓴다. 없으면(원본이 바뀌면) 예전처럼 아래 줄로 보여 준다
local popupOwner
local function RecipePopupLib()
	local B = _G.AtlasLoot and _G.AtlasLoot.Button
	if B and type(B.ExtraItemFrame_GetFrame) == "function" and type(B.ExtraItemFrame_ClearFrame) == "function" then return B end
end
ns.RecipePopupLib = RecipePopupLib
local function RecipePopupData(d)
	if not d or d.header or d.setID then return nil end
	local list
	if d.spellID then list = Data.Call("Profession", "GetDataForExtraFrame", d.spellID)
	elseif d.itemID and d.made then list = Data.Call("Recipe", "GetRecipeDataForExtraFrame", d.itemID) end
	return type(list) == "table" and #list > 0 and list or nil
end
local function ClearRecipePopup()
	if not popupOwner then return end
	popupOwner = nil
	local B = RecipePopupLib()
	if B then pcall(B.ExtraItemFrame_ClearFrame, B) end
end
ns.ClearRecipePopup = ClearRecipePopup
-- 열었으면 true (원본 창은 같은 칸을 다시 누르면 닫는다)
local function ToggleRecipePopup(cell, d)
	local B, list = RecipePopupLib(), RecipePopupData(d)
	if not B or not list then return false end
	if popupOwner == cell then ClearRecipePopup() return true end
	ClearRecipePopup()
	local ok = pcall(B.ExtraItemFrame_GetFrame, B, cell, list)
	if ok then popupOwner = cell end
	return ok
end

-- 툴팁, Shift/Ctrl 클릭 (두 보기 공통)
local function ItemButtonScripts(btn)
	btn.OnEnterExtra = function(self)
		local d = self.data
		if d and d.go then -- 검색 결과 · "전체" 목록의 머리글: 눌러서 그 목록으로
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:AddLine(d.text, 1, 1, 1)
			GameTooltip:AddLine(d.top and L.ALL_GO_TT or L.GO_TT)
			GameTooltip:Show()
			return
		end
		if not d or d.header then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		if d.setID then
			GameTooltip:AddLine(d.name or "", 1, 1, 1)
			if d.desc then GameTooltip:AddLine(d.desc, 0.8, 0.8, 0.8, true) end
			GameTooltip:AddLine(format(L.SET_PIECES, d.count or 0), 0.8, 0.8, 0.8)
			GameTooltip:AddLine(" ")
			GameTooltip:AddLine(L.HELP_SET)
		elseif d.spellID then
			-- 원본처럼 제작 주문 툴팁 (재료가 보인다). 주문을 모르는 클라이언트면 만들어지는 아이템
			if GameTooltip.SetSpellByID then GameTooltip:SetSpellByID(d.spellID)
			elseif d.itemID then GameTooltip:SetItemByID(d.itemID) end
			GameTooltip:AddLine(" ")
			if self.isCell and RecipePopupLib() then GameTooltip:AddLine(L.HELP_RECIPE) end
			GameTooltip:AddLine(L.HELP_SPELL)
			if d.itemID then GameTooltip:AddLine(L.HELP_FAV) end
		elseif d.itemID then
			GameTooltip:SetItemByID(d.itemID)
			GameTooltip:AddLine(" ")
			if d.madeBy then GameTooltip:AddLine(L.MADE_TT) end
			if self.isCell and d.made and RecipePopupLib() then GameTooltip:AddLine(L.HELP_RECIPE) end
			if not d.piece and Data.IsToken(d) then GameTooltip:AddLine(Data.TIER_TOKENS[d.itemID] and L.HELP_TOKEN or Data.DECK_TOKENS[d.itemID] and L.HELP_DECK or Data.COMBINE_TOKENS[d.itemID] and L.HELP_COMBINE or L.HELP_BOOK) end
			GameTooltip:AddLine(L.HELP_ITEM)
			GameTooltip:AddLine(L.HELP_FAV)
		end
		GameTooltip:Show()
	end
	btn:SetScript("OnClick", function(self, mouseButton)
		local d = self.data
		if d and d.go then ns.GoTo(d.go) return end
		if not d or d.header then return end
		-- Alt+클릭: 즐겨찾기 (도안 창 · 토큰 · 세트 펼치기보다 먼저)
		if IsAltKeyDown and IsAltKeyDown() then
			if mouseButton ~= "RightButton" then ns.Favorites.Click(self, d) end
			return
		end
		-- 아이콘 보기: 도안·제작 주문을 그냥 누르면 원본처럼 만드는 아이템 · 재료 창
		if self.isCell and mouseButton ~= "RightButton"
			and not (IsShiftKeyDown and IsShiftKeyDown()) and not (IsControlKeyDown and IsControlKeyDown())
			and ToggleRecipePopup(self, d) then
			return
		end
		if d.setID then
			if IsControlKeyDown and IsControlKeyDown() then DressUp(Data.SetItems(d.setID, d.part))
			else ns.ToggleSet(d.setKey) end
			return
		end
		if d.spellID and IsShiftKeyDown and IsShiftKeyDown() then
			local link = Data.Call("Profession", "GetChatLink", d.spellID)
			local B = _G.AtlasLoot and _G.AtlasLoot.Button
			if link and not (B and B.AddChatLink and pcall(B.AddChatLink, B, link)) and ChatEdit_InsertLink then
				ChatEdit_InsertLink(link)
			end
			return
		end
		if not d.itemID then return end
		-- 티어 토큰, 혈투의 전장 책: 그냥 누르면 아래 아이템을 펼치고 접는다 (Shift/Ctrl 은 아이템 그대로)
		if not d.piece and Data.IsToken(d) and mouseButton ~= "RightButton"
			and not (IsShiftKeyDown and IsShiftKeyDown()) and not (IsControlKeyDown and IsControlKeyDown()) then
			ns.ToggleSet(Data.TokenKey(d.itemID))
			return
		end
		local _, link = GetItemInfo(d.itemID)
		if link and HandleModifiedItemClick then HandleModifiedItemClick(link) end
	end)
end

local function IconPath(icon)
	if type(icon) == "number" then return icon end -- 원본 GetSetIcon / 전문기술 아이콘은 파일 ID
	if type(icon) ~= "string" then return 134400 end
	if icon:find("\\", 1, true) then return icon end
	return "Interface\\Icons\\"..icon
end

-- cell: icon, name, sub(선택), iconBorder(선택)
local pendingItems, failedItems = {}, {}
local function FillItem(cell, d)
	if d.header then -- 칸 안의 글자 항목 (예: "희귀 드랍", "Loot data not yet available")
		cell.icon:SetTexture(IconPath(d.icon))
		cell.name:SetText(d.text)
		cell.name:SetTextColor(C.header[1], C.header[2], C.header[3])
		cell.sub:SetText("")
		if cell.iconBorder then cell.iconBorder:SetColorTexture(0.3, 0.3, 0.3, 1) end
		return
	end
	if d.setID then -- 세트: 이름(원본이 등급 색을 넣어 줌), [+]/[-], 부위 수
		cell.icon:SetTexture(IconPath(d.icon))
		local open = search and search.open or state.openSets
		cell.name:SetText((open[d.setKey] and L.SET_CLOSE or L.SET_OPEN).." "..(d.name or ""))
		cell.name:SetTextColor(1, 1, 1)
		cell.sub:SetText(d.desc or format(L.SET_PIECES, d.count or 0))
		if cell.iconBorder then cell.iconBorder:SetColorTexture(0.64, 0.21, 0.93, 1) end
		return
	end
	if d.spellID then
		-- 제작 주문 (= 도안). 만들어지는 아이템은 바로 아래 하위 줄에 따로 나온다 (그 줄에서 아이템 링크)
		local icon = d.icon
		if not icon and d.itemID then icon = select(10, GetItemInfo(d.itemID)) or (GetItemIcon and GetItemIcon(d.itemID)) end
		cell.icon:SetTexture(IconPath(icon))
		cell.name:SetText(d.name or (d.itemID and GetItemInfo(d.itemID)) or ("Spell "..d.spellID))
		cell.name:SetTextColor(1.0, 0.82, 0.0)
		cell.sub:SetText(d.sub or "")
		if cell.iconBorder then cell.iconBorder:SetColorTexture(0.8, 0.65, 0.1, 1) end
		return
	end
	local name, _, quality, _, _, _, _, _, _, texture = GetItemInfo(d.itemID)
	cell.icon:SetTexture(texture or (GetItemIcon and GetItemIcon(d.itemID)) or 134400)
	if name then
		local r, g, b = QualityColor(quality)
		if not d.piece and Data.IsToken(d) then -- 티어 토큰, 혈투의 전장 책: 세트처럼 [+]/[-]
			local open = search and search.open or state.openSets
			name = (open[Data.TokenKey(d.itemID)] and L.SET_CLOSE or L.SET_OPEN).." "..name
		end
		-- 무작위 접미사가 붙는 장비: 화면의 이름 뒤에만. 채팅 링크는 게임 링크 그대로. 흰색 = 초록·파란 이름과 구별
		if Data.RANDOM_ITEMS[d.itemID] then name = name.." |cffffffff("..L.RANDOM..")|r" end
		cell.name:SetText(name)
		cell.name:SetTextColor(r, g, b)
		if cell.iconBorder then cell.iconBorder:SetColorTexture(r * 0.8, g * 0.8, b * 0.8, 1) end
		-- 제작 주문이면 숙련도, 아니면 부위 · 종류 · 드랍률
		cell.sub:SetText(ItemSubLine(d.itemID, d.dropRate, d.note))
	else
		cell.name:SetText(L.LOADING)
		cell.name:SetTextColor(0.6, 0.6, 0.6)
		if cell.iconBorder then cell.iconBorder:SetColorTexture(0.3, 0.3, 0.3, 1) end
		cell.sub:SetText("ID "..d.itemID)
		-- 서버가 모른다고 답한 아이템은 다시 요청하지 않는다 (요청 → 실패 → 다시 그림 → 요청 반복 방지)
		if not failedItems[d.itemID] then
			pendingItems[d.itemID] = true
			if RequestItem then RequestItem(d.itemID) end
		end
	end
end

ns.FillItem = FillItem -- 즐겨찾기 카드도 같은 방법으로 채운다 (늦게 오는 아이템 정보 포함)

-- 목록 보기: [아이콘16] 이름 .................. 부위 · 종류  드랍
local function CreateItemLine(row)
	UI.RowBase(row)
	row.icon = row:CreateTexture(nil, "OVERLAY")
	row.icon:SetSize(14, 14)
	row.icon:SetPoint("LEFT", 4, 0)
	row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	row.iconBorder = false -- 목록 보기엔 테두리 없음 (FillItem 이 건너뜀)
	row.sub = UI.Text(row, 10, C.sub, "RIGHT")
	row.sub:SetPoint("RIGHT", -20, 0) -- 오른쪽 끝은 즐겨찾기 별 (Favorites.lua)
	row.sub:SetWidth(190)
	row.name = UI.Text(row, 12, C.text)
	row.name:SetPoint("LEFT", 24, 0)
	row.name:SetPoint("RIGHT", row.sub, "LEFT", -6, 0)
	AddHeader(row)
	ItemButtonScripts(row)
end

local function UpdateItemLine(row, d)
	ns.Favorites.Mark(row, d)
	if d.spacer then -- 덧붙임 묶음 앞 빈 줄
		row.icon:Hide() row.name:Hide() row.sub:Hide()
		HideHeader(row)
		return
	end
	if d.header then
		row.icon:Hide() row.name:Hide() row.sub:Hide()
		ShowHeader(row, d.text)
		return
	end
	HideHeader(row)
	row.icon:Show() row.name:Show()
	if narrow3 then row.sub:Hide() else row.sub:Show() end
	-- 펼친 세트의 부위는 한 칸 들여쓴다
	local indent = d.piece and 14 or 0
	row.icon:ClearAllPoints()
	row.icon:SetPoint("LEFT", 4 + indent, 0)
	row.name:ClearAllPoints()
	row.name:SetPoint("LEFT", 24 + indent, 0)
	if narrow3 then row.name:SetPoint("RIGHT", row, "RIGHT", -20, 0) else row.name:SetPoint("RIGHT", row.sub, "LEFT", -6, 0) end
	FillItem(row, d)
end

-- 아이콘 보기: 한 줄에 gridCols 칸. 두 칸이면 왼쪽 칸(index 1~15) + 오른쪽 칸(16~30), 아니면 Data.BuildItemGrid 가 나눈 순서
local function CreateCell(parent)
	local cell = CreateFrame("Button", nil, parent)
	cell:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	UI.RowBase(cell)
	cell.iconBorder = UI.Solid(cell, "ARTWORK", { 0.3, 0.3, 0.3, 1 })
	cell.iconBorder:SetSize(30, 30)
	cell.iconBorder:SetPoint("LEFT", 3, 0)
	cell.icon = cell:CreateTexture(nil, "OVERLAY")
	cell.icon:SetSize(28, 28)
	cell.icon:SetPoint("CENTER", cell.iconBorder, "CENTER")
	cell.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	cell.name = UI.Text(cell, 12, C.text)
	cell.name:SetPoint("TOPLEFT", 38, -4)
	cell.name:SetPoint("RIGHT", cell, "RIGHT", -4, 0)
	cell.sub = UI.Text(cell, 10, C.sub)
	cell.sub:SetPoint("BOTTOMLEFT", 38, 4)
	cell.sub:SetPoint("RIGHT", cell, "RIGHT", -4, 0)
	cell.isCell, cell.row = true, parent
	ItemButtonScripts(cell)
	return cell
end

local function CreateGridRow(row)
	row.cells = { CreateCell(row), CreateCell(row) } -- 더 넓으면 LayoutGridRow 가 더 만든다
	row.L, row.R = row.cells[1], row.cells[2]
	AddHeader(row)
	-- 검색 결과 머리글(go)만 눌린다. row.hl 이 아니라 goHl: RefreshHover 가 일반 줄 전체를 강조하지 않게
	row.goHl = UI.Solid(row, "BACKGROUND", C.hover, 1)
	row.goHl:SetAllPoints()
	row.goHl:Hide()
	row:SetScript("OnEnter", function(self)
		local g = self.data
		if not (g and g.go) then return end
		self.goHl:Show()
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(g.text, 1, 1, 1)
		GameTooltip:AddLine(g.top and L.ALL_GO_TT or L.GO_TT)
		GameTooltip:Show()
	end)
	row:SetScript("OnLeave", function(self) self.goHl:Hide() GameTooltip:Hide() end)
	row:SetScript("OnClick", function(self)
		if self.data and self.data.go then ns.GoTo(self.data.go) end
	end)
end

local function UpdateCell(cell, d)
	-- 스크롤 등으로 칸 내용이 바뀌면 그 칸에 열린 도안 창은 닫는다
	if popupOwner == cell and cell.data ~= d then ClearRecipePopup() end
	cell.data = d
	if d then FillItem(cell, d) cell:Show() else cell:Hide() end
	ns.Favorites.Mark(cell, d)
	UI.RefreshHover(cell)
end

-- 칸 자리: 줄 너비(gridRowW = 전리품 칸 - 14)를 gridCols 로 나눈다. 바뀌었을 때만 다시
local function LayoutGridRow(row)
	local w = col3W - 14
	if row.layoutN == gridCols and row.layoutW == w then return end
	row.layoutN, row.layoutW = gridCols, w
	for k = #row.cells + 1, gridCols do row.cells[k] = CreateCell(row) end
	local cw = (w - GRID_GAP * (gridCols - 1)) / gridCols
	for k, cell in ipairs(row.cells) do
		cell:ClearAllPoints()
		local x = (k - 1) * (cw + GRID_GAP)
		cell:SetPoint("TOPLEFT", x, 0)
		cell:SetPoint("BOTTOMLEFT", x, 0)
		cell:SetWidth(cw)
	end
end

local function UpdateGridRow(row, g)
	LayoutGridRow(row)
	if not g.go then row.goHl:Hide() end
	if g.header then
		for _, cell in ipairs(row.cells) do UpdateCell(cell, nil) end
		ShowHeader(row, g.text)
		-- 덧붙임 묶음(던전 공용 도안) 머리글은 줄 아래쪽에: 위 전리품과 띄운다
		row.head:ClearAllPoints()
		if g.section then row.head:SetPoint("BOTTOMLEFT", 6, 4) else row.head:SetPoint("LEFT", 6, 0) end
		return
	end
	HideHeader(row)
	local cells = g.cells or { g.left, g.right }
	for k, cell in ipairs(row.cells) do UpdateCell(cell, k <= gridCols and cells[k] or nil) end
end

-- ---------------------------------------------------------------------------
-- 선택
-- ---------------------------------------------------------------------------
-- 필터로 숨긴 줄이 있으면 제목 뒤에 회색으로
local function HiddenText()
	if not Filter.IsActive() then return "" end
	local t = {}
	if (state.hidden or 0) > 0 then t[1] = format(L.FILTER_HIDDEN, state.hidden) end
	if state.waiting > 0 then t[#t + 1] = format(L.FILTER_WAIT, state.waiting) end
	if state.missing > 0 then t[#t + 1] = format(L.FILTER_NODATA, state.missing) end
	return #t > 0 and "   |cff888888"..table.concat(t, " · ").."|r" or ""
end

local function UpdateTitle()
	if state.tab == "favorites" then return end -- 제목은 Favorites.lua 가 쓴다
	if search then
		local sub = ""
		-- 서버가 끝내 답하지 않는 아이템도 있으므로, 5초 동안 새 이름이 안 오면 "받는 중" 을 내린다
		if search.waiting > 0 and (#nameQueue > 0 or Now() - lastNameEvent < 5) then
			sub = format(L.SEARCH_WAIT, search.waiting)
		elseif search.over then
			sub = format(L.SEARCH_LIMIT, MAX_RESULTS)
		end
		if search.pending then sub = L.SEARCH_TABS
		elseif search.failed then sub = sub..(sub ~= "" and "   " or "")..format(L.SEARCH_TAB_FAIL, search.failed) end
		-- 상태(이름 받는 중, 결과 너무 많음)는 같은 줄 뒤에 회색으로
		frame.crumb:SetText(format(search.all and L.ITEM_SEARCH_ALL_TITLE or L.ITEM_SEARCH_TITLE, (search.q:gsub("|", "||")), search.count)
			..(sub ~= "" and ("   |cff888888"..sub.."|r") or "")..HiddenText())
		return
	end
	local d
	if state.dungeon then
		for _, e in ipairs(state.dungeons) do if e.key == state.dungeon then d = e break end end
	end
	if not d then
		frame.crumb:SetText(Data.tab.numbered and L.SELECT_DUNGEON or L.SELECT_CONTENT)
		return
	end
	local bossName
	for _, b in ipairs(state.bosses) do if state.boss and b.index == state.boss then bossName = b.kr break end end
	if bossName == d.kr then bossName = nil end -- "열쇠 › 열쇠" 처럼 같은 이름은 한 번만
	frame.crumb:SetText(d.kr..(bossName and ("  |cff888888"..L.ARROW.."|r  "..bossName) or "")..HiddenText())
end

-- 난이도 버튼 (오른쪽 칸 위). 고를 것이 2개 이상일 때만 보인다
local diffButtons = {}
local function UpdateDiffButtons()
	local shown = (not search and #state.diffs > 1) and #state.diffs or 0
	for i, b in ipairs(diffButtons) do
		local d = state.diffs[i]
		if i <= shown and d then
			b.diff = d.id
			b.text:SetText(d.kr)
			b:SetOn(d.id == state.diff)
			b:SetWidth(math.max(40, (b.text.GetStringWidth and b.text:GetStringWidth() or 30) + (b.bg and 16 or 20)))
			b:Show()
		else
			b.diff = nil
			b:Hide()
		end
	end
	-- 좁은 전리품 칸: 제목 줄(필터 · 보기 버튼 왼쪽)에 안 들어가면 제목 줄 아래 한 줄로
	local total = 0
	for i = 1, shown do total = total + (diffButtons[i]:GetWidth() or 48) + 4 end
	local right = 110 + (filterButton and filterButton:GetWidth() or 56) + 10 -- 보기 버튼 둘 + 필터 버튼
	local down = shown > 0 and 64 + total > col3W - right
	if diffButtons[1] then
		diffButtons[1]:ClearAllPoints()
		if down then diffButtons[1]:SetPoint("TOPLEFT", 8, -26) else diffButtons[1]:SetPoint("TOPLEFT", 64, -4) end
	end
	if down ~= diffDown then
		diffDown = down
		if ns.PlaceItemLists then ns.PlaceItemLists() end
	end
end

-- 필터 버튼 글자(켜져 있으면 숨긴 수)와 판 안 칸 버튼 모양
local function UpdateFilterButton()
	if not filterButton then return end
	filterButton.text:SetText(Filter.IsActive() and format(L.FILTER_ON, state.hidden or 0) or L.FILTER)
	local sw = filterButton.text.GetStringWidth and filterButton.text:GetStringWidth()
	if sw and sw > 0 then filterButton:SetWidth(math.max(56, sw + (filterButton.bg and 12 or 20))) end
	filterButton:SetOn(filterPanel and filterPanel:IsShown() or false)
	for _, b in ipairs(filterToggles) do b:SetOn(Filter.IsOn(b.filterKey)) end
	if filterPanel and filterPanel:IsShown() then filterPanel.Refresh() end
end

-- 필터가 켜져 있으면 걸러서 두 칸씩 당겨 채운다 (원본 배치 대신). 다 걸러지면 안내 한 줄
local function FilteredView(items, open, noMade)
	local f
	f, state.hidden = Filter.Apply(items)
	-- 아이템 없이 글만 있는 페이지(안내 머리글뿐)는 필터 탓이 아니므로 그대로
	if #f == 0 and state.hidden == 0 then f = items end
	if #f == 0 then
		local list = { { header = true, text = next(Filter.pending) and L.FILTER_EMPTY_WAIT or L.FILTER_EMPTY } }
		return list, list
	end
	return Data.ExpandSets(f, open), Data.BuildFlatGrid(f, open, noMade, gridCols)
end

-- 지금 고른 칸/항목/난이도로 오른쪽 칸을 다시 만든다 (펼친 세트 반영)
-- refilter = 늦게 온 아이템 정보로 다시 거르기만 할 때 (열어 둔 도안 창은 그 칸이 그대로면 둔다)
local function RebuildItems(keepOffset, refilter)
	local items = state.items
	local list, grid
	if not refilter then ClearRecipePopup() end
	local filtering = Filter.IsActive()
	for _, t in ipairs({ Filter.unknown, Filter.pending, Filter.missing }) do -- 지금 그리는 목록의 모르는 아이템만 남긴다
		for k in pairs(t) do t[k] = nil end
	end
	Data.PieceFilter = filtering and Filter.Pass or nil -- 펼친 세트 부위도 거른다
	state.hidden = 0
	-- 아이콘 보기: 원본 창으로 볼 수 있는 도안이면 만드는 아이템 줄을 넣지 않는다 (목록 보기는 그대로)
	local noMade = RecipePopupLib() and function(e) return RecipePopupData(e) ~= nil end or nil
	if search then
		-- 아이템 검색 결과: "던전 › 보스" 머리글(누르면 그 목록으로) + 찾은 아이템
		local res = search.results
		if #res == 0 then
			list = { { header = true, text = search.short and L.SEARCH_SHORT or (search.waiting > 0 or search.pending) and L.SEARCH_NONE_YET or L.SEARCH_NONE } }
			if not ns.KO and not search.short and search.q:find("[\128-\255]") then list[2] = { header = true, text = L.SEARCH_EN } end
			if not search.short and not search.all then list[#list + 1] = { header = true, text = L.SEARCH_TRY_ALL } end
			grid = list
		elseif filtering then
			list, grid = FilteredView(res, search.open, noMade)
		else
			list = Data.ExpandSets(res, search.open)
			grid = Data.BuildFlatGrid(res, search.open, noMade, gridCols)
		end
	elseif items.error then
		list = { { header = true, text = L.ERROR..tostring(items.error) } }
		grid = list
	elseif #items == 0 then
		list = { { header = true, text = L.EMPTY } }
		grid = list
	elseif filtering then
		list, grid = FilteredView(items, state.openSets, noMade)
	else
		list = Data.ExpandSets(items, state.openSets)
		-- "전체" 목록은 보스마다 원본 칸 번호가 겹치므로 검색 결과처럼 순서대로 채운다
		grid = (state.boss == Data.ALL and Data.BuildFlatGrid or Data.BuildItemGrid)(items, state.openSets, noMade, gridCols)
	end
	state.waiting, state.missing = 0, 0
	for _ in pairs(Filter.pending) do state.waiting = state.waiting + 1 end
	for _ in pairs(Filter.missing) do state.missing = state.missing + 1 end
	itemList:SetData(list, keepOffset)
	itemGrid:SetData(grid, keepOffset)
	UpdateFilterButton()
end

-- 필터를 바꾸면 오른쪽 칸과 제목을 다시 (맨 위부터)
local function FilterChanged()
	if not frame then return end
	RebuildItems()
	UpdateTitle()
end
function ns.FilterSet(key, on) Filter.Set(key, on) FilterChanged() end
function ns.FilterAll(on) Filter.SetAll(on) FilterChanged() end
function ns.FilterMyClass()
	Filter.SetClass(UnitClass and select(2, UnitClass("player")))
	FilterChanged()
end
-- 능력치 · 레벨 조건, 초기화, 저장한 필터 (db.filterSets)
function ns.FilterStat(key, on) Filter.SetStat(key, on) FilterChanged() end
function ns.FilterAny(any) Filter.SetAny(any) FilterChanged() end
function ns.FilterLevel(lo, hi) Filter.SetLevel(lo, hi) FilterChanged() end
function ns.FilterReset() Filter.Reset() FilterChanged() end
function ns.FilterPage(page) db.filter.page = page UpdateFilterButton() end
function ns.FilterSave()
	if not Filter.IsActive() then return end
	Filter.Save(db.filterSets, UnitClass and select(2, UnitClass("player")))
	UpdateFilterButton()
end
function ns.FilterUse(i) if db.filterSets[i] then Filter.Use(db.filterSets[i]) FilterChanged() end end
function ns.FilterDrop(i) table.remove(db.filterSets, i) UpdateFilterButton() end

function ns.SelectBoss(index, diff)
	if state.boss ~= index then state.openSets = {} end
	state.boss = index
	if Data.tab.key == "dungeons" then db.lastBoss = index end
	local all = index == Data.ALL -- 던전 탭은 모든 줄이 난이도 하나라 "전체" 에는 난이도 버튼이 없다
	local npcID
	for _, b in ipairs(state.bosses) do if b.index == index then npcID = b.npcID break end end
	-- 난이도: 이 항목에 있으면 지금 것 유지, 없으면 기본값
	state.diffs = all and {} or Data:GetDifficulties(state.dungeon, index)
	local keep = diff or state.diff
	local found = false
	for _, d in ipairs(state.diffs) do if d.id == keep then found = true break end end
	if all then
		state.diff = nil
		state.items = Data:BuildAllList(state.dungeon, state.bosses, BossHead)
	else
		state.diff = found and keep or Data:DefaultDifficulty(state.dungeon, index, state.diffs)
		local items, err = Data:BuildItemList(state.dungeon, index, npcID, state.diff)
		state.items = items or { error = err }
	end
	RebuildItems()
	UpdateDiffButtons()
	bossList:Refresh()
	dungeonList:Refresh() -- 왼쪽 검색의 보스 줄 선택 표시
	UpdateTitle()
	tabCache[Data.tab.key] = { content = state.dungeon, boss = index, diff = state.diff }
end

function ns.SelectDifficulty(diff)
	if not state.boss or diff == state.diff then return end
	state.openSets = {}
	ns.SelectBoss(state.boss, diff)
end

-- 세트 부위 펼치기/접기. setKey = 세트 줄의 setKey (역할 묶음이 있으면 "세트:묶음")
function ns.ToggleSet(setKey)
	local open = search and search.open or state.openSets
	if open[setKey] then open[setKey] = nil else open[setKey] = true end
	RebuildItems(true)
end

function ns.SelectDungeon(key, bossIndex, diff)
	if state.dungeon ~= key then
		state.openSets = {}
		state.diff = diff -- nil 이면 SelectBoss 가 이 칸의 기본 난이도(LoadDifficulty → 내 진영)를 고른다
	elseif diff then
		state.diff = diff -- 같은 칸이라도 난이도를 정해서 열 때 (검색 결과 머리글)
	end
	state.dungeon = key
	if Data.tab.key == "dungeons" then db.lastDungeon = key end
	state.bosses = Data:BuildBossList(key)
	local all = Data:AllRow(state.bosses)
	if all then table.insert(state.bosses, 1, all) end
	bossList:SetData(state.bosses)
	dungeonList:Refresh()
	local first, firstAny
	for _, b in ipairs(state.bosses) do
		if not b.header then
			firstAny = firstAny or b.index
			if bossIndex == nil or b.index == bossIndex then first = b.index break end
		end
	end
	-- 저장해 둔 항목이 이 칸에 없으면(예: 맨 아래로 옮긴 열쇠 목록) 첫 항목
	first = first or firstAny
	if first then ns.SelectBoss(first) else
		state.boss = nil
		state.items, state.diffs = {}, {}
		RebuildItems()
		UpdateDiffButtons()
		UpdateTitle()
	end
end

-- 검색: 한글/영문 왼쪽 칸 이름 또는 가운데 칸 이름 (지금 탭 안에서)
-- 반환: 왼쪽 칸 이름이 맞음, 이름이 맞은 가운데 칸 항목들
local bossCache = {}
local MAX_SUB = 4 -- 던전 하나 아래에 보여 줄 보스 줄 수
local function MatchDungeon(d, q)
	local hit = (d.kr:lower():find(q, 1, true) or d.en:lower():find(q, 1, true)) and true or false
	local ck = Data.MODULE..":"..d.key
	local bosses = bossCache[ck]
	if not bosses then
		bosses = Data:BuildBossList(d.key)
		bossCache[ck] = bosses
	end
	local found = {}
	for _, b in ipairs(bosses) do
		-- 맨 아래 공용 목록 줄은 가운데 칸도 같은 이름 하나라 보스 줄을 따로 붙이지 않는다
		if not b.header and not d.shared and (b.kr:lower():find(q, 1, true) or b.en:lower():find(q, 1, true)) then found[#found + 1] = b end
	end
	if d.shared and #bosses > 0 and not hit then
		local b = bosses[1]
		hit = (b.kr:lower():find(q, 1, true) or b.en:lower():find(q, 1, true)) and true or false
	end
	return hit, found
end

local function ApplyFilter()
	local q = searchBox:GetText() or ""
	q = q:gsub("^%s+", ""):gsub("%s+$", ""):lower()
	if q == "" then
		dungeonList:SetData(state.dungeons, true)
		return
	end
	-- 머리글 개수는 찾은 개수로 (원본 머리글은 그대로 두고 복사본에 넣는다)
	-- 보스 이름이 맞으면 그 던전 아래에 보스 줄 (검색 중에만. 누르면 그 던전의 그 보스)
	local out, lastHeader, shown = {}, nil, nil
	for _, d in ipairs(state.dungeons) do
		if d.header then lastHeader = d
		else
			local hit, bosses = MatchDungeon(d, q)
			if hit or #bosses > 0 then
				if lastHeader then
					shown = { header = true, text = lastHeader.text, en = lastHeader.en, count = 0 }
					out[#out + 1] = shown
					lastHeader = nil
				end
				shown.count = shown.count + 1
				out[#out + 1] = d
				for i, b in ipairs(bosses) do
					if i > MAX_SUB then
						out[#out + 1] = { sub = true, key = d.key, text = format(L.MORE, #bosses - MAX_SUB) }
						break
					end
					out[#out + 1] = { sub = true, key = d.key, bossIndex = b.index, text = b.kr }
				end
			end
		end
	end
	dungeonList:SetData(out)
end

-- ---------------------------------------------------------------------------
-- 아이템 이름 검색 (위쪽 검색창). 지금 탭의 모든 칸을 뒤져서 오른쪽 칸에 "던전 › 보스" 별로 보여 준다.
-- 왼쪽/가운데 칸을 직접 누르거나 × / ESC 를 누르면 끝나고, 보던 목록으로 돌아간다. 탭을 바꾸면 그 탭에서 다시 찾는다
-- ---------------------------------------------------------------------------
-- 아이템 이름: 소문자 이름 | false(서버에 없는 아이템) | nil(아직 모름 → 서버에 물어본다)
local IsCached = C_Item and C_Item.IsItemDataCachedByID
local nameCache, waiting = {}, {}
local asks, MAX_ASKS = {}, 3 -- 아이템마다 서버에 물어본 횟수. 끝내 답이 없으면 그만 묻는다
local searchDirty, searchDelay = false, nil
local function ItemName(id)
	local n = nameCache[id]
	if n then return n end
	-- 이미 받은 아이템이면 바로 읽는다. 물어본 적이 있어도 여기서 먼저 본다: 도착 알림이 안 오거나
	-- (RequestLoadItemDataByID 는 GET_ITEM_INFO_RECEIVED 를 안 보낼 수 있다) 다른 화면이 먼저 받아 둔 아이템이 검색에서 빠지지 않게
	if IsCached and IsCached(id) then
		local name = GetItemInfo(id)
		if name then
			waiting[id] = nil
			n = name:lower()
			nameCache[id] = n
			return n
		end
	end
	if failedItems[id] then return false end
	-- 물어본 지 10초가 지나도 답이 없으면 다시 물어본다 (서버가 흘린 요청)
	local asked = waiting[id]
	if asked and Now() - asked < 10 then return nil end
	if (asks[id] or 0) >= MAX_ASKS then waiting[id] = nil return false end
	if asked or (IsCached and not IsCached(id)) then
		waiting[id] = math.huge -- 대기열에 있는 동안은 물어본 것이 아니다 (시각과 횟수는 보낼 때 ns.SendNames)
		nameQueue[#nameQueue + 1] = id -- 조금씩 나눠서 물어본다 (OnUpdate)
		return nil
	end
	asks[id] = (asks[id] or 0) + 1
	waiting[id] = Now()
	local name = GetItemInfo(id) -- 캐시에 없으면 이 호출이 서버에 묻는다
	if name then
		waiting[id] = nil
		n = name:lower()
		nameCache[id] = n
		return n
	end
	return nil
end

-- 능력치 필터도 같은 대기열로 아이템 정보를 받는다 (이름이 왔으면 능력치도 읽을 수 있다)
function Filter.Loaded(id)
	local name = ItemName(id)
	return name and true or name
end

-- 받기를 그만둔 아이템의 정보가 뒤늦게 왔다. 옛 API 는 받았는지 물어볼 수 없어 ItemName 이 계속 "없음" 이라고 하므로 여기서 이름을 넣는다
function ns.NameArrived(id)
	local name = not IsCached and GetItemInfo(id)
	if name then nameCache[id] = name:lower() end
end

-- 능력치 필터가 정보를 기다리는 동안 1초마다: 지금 목록의 아이템 중 알림 없이 도착했거나 다시 물어볼 때가 된 것이 있으면 true.
-- waiting 전체를 보지 않는다: 먼저 보던 던전의 답 없는 아이템 때문에 지금 목록을 계속 다시 만들지 않게
function ns.FilterArrived()
	for id in pairs(Filter.pending) do
		if (IsCached and IsCached(id)) or Now() - (waiting[id] or 0) >= 10 then return true end
	end
	return false
end

-- 검색을 열어 둔 동안 1초마다: 알림 없이 도착한 이름, 다시 물어볼 때가 된 이름이 있으면 다시 찾게 한다
-- (ns 에 두는 까닭: 창을 만드는 함수가 Lua 5.1 의 바깥 지역 변수 한도 60개에 닿아 있다)
-- 지금 검색이 이름을 못 본 아이템(search.asked)만 본다: 필터나 다른 탭 검색이 남긴 답 없는 요청 때문에 계속 다시 찾지 않게
function ns.PollNames()
	for id in pairs(search and search.asked or {}) do
		if IsCached and IsCached(id) then
			searchDirty, lastNameEvent = true, Now()
			return
		end
		if Now() - (waiting[id] or 0) >= 10 then searchDirty = true end
	end
end

-- 대기열에서 30개를 서버에 물어본다. 그 사이 이름이 온 것은 건너뛴다
function ns.SendNames()
	local n = 0
	while n < 30 do
		local id = table.remove(nameQueue)
		if not id then break end
		if waiting[id] then
			waiting[id] = Now()
			asks[id] = (asks[id] or 0) + 1
			n = n + 1
			if RequestItem then RequestItem(id) else GetItemInfo(id) end
		end
	end
	lastNameEvent = Now()
end

local function RefreshAll(keepOffset)
	RebuildItems(keepOffset)
	UpdateDiffButtons()
	UpdateTitle()
	dungeonList:Refresh()
	bossList:Refresh()
end

-- 찾을 탭들 { { tab=, groups= }, ... }, 아직 안 연 탭이 있나, 못 연 탭 이름들.
-- 전체 검색: 지금 탭 먼저. 원본 모듈을 불러오고 목록을 모으는 일은 오래 걸려 한 번에 한 탭만 하고, 나머지는 다음 화면 갱신 때 (OnUpdate)
local tabFail = {} -- [탭] = 못 연 까닭
function ns.SearchTabs()
	if not db.searchAll then return { { tab = Data.tab, groups = Data:GetSearchIndex().groups } } end
	local order, out, failed, opened, pending = { Data.tab }, {}, {}, false, nil
	for _, t in ipairs(Data.TABS) do if t ~= Data.tab then order[#order + 1] = t end end
	for _, t in ipairs(order) do
		local D = Data.For(t.key)
		if not D:HasSearchIndex() and not opened and (D:IsLoaded() or not tabFail[t.key]) then
			opened = true
			if not D:IsLoaded() then
				D:Load(function(ok, err) tabFail[t.key] = not ok and (err or "?") or nil end)
			end
			if D:IsLoaded() then D:GetSearchIndex() end
		end
		if D:HasSearchIndex() then out[#out + 1] = { tab = t, groups = D:GetSearchIndex().groups }
		elseif tabFail[t.key] then failed[#failed + 1] = t.label
		else pending = true end
	end
	return out, pending, #failed > 0 and table.concat(failed, ", ") or nil
end
-- 전투가 끝나면: 전투 때문에 못 연 탭을 다시 연다
function ns.RetryTabs()
	for k, err in pairs(tabFail) do if err == L.IN_COMBAT then tabFail[k] = nil end end
	if search and search.all then searchDirty = true end
end
-- 전체 검색 켜기/끄기 (저장). 검색 중이면 바로 다시 찾는다
function ns.SetSearchAll(on)
	db.searchAll = on and true or nil
	frame.allButton:SetOn(on and true or false)
	itemBox.hint:SetText(on and L.ITEM_SEARCH_ALL or L.ITEM_SEARCH)
	if itemBox:GetText():match("%S") then ns.ItemSearch(itemBox:GetText()) end
end

function ns.ItemSearch(text)
	if not frame then return end
	local q = (text or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
	if q == "" then ns.EndItemSearch() return end
	-- 이 탭 모듈을 아직 못 불러왔으면 찾지 않는다 (불러오기 실패 문구를 덮지 않게. 불러오면 FillData 가 다시 찾는다)
	if not db.searchAll and not Data:IsLoaded() then return end
	local prev = search
	local same = prev and prev.q == q
	if #q < 2 then -- 한 글자(영문)는 너무 많이 맞는다. 한글 한 글자는 3바이트라 통과
		search = { q = q, results = {}, count = 0, waiting = 0, short = true, open = {}, all = db.searchAll }
	else
		local tabs, pending, failed = ns.SearchTabs()
		local out, count, wait, over = {}, 0, 0, false
		local asked = {} -- 아직 이름을 모르는 아이템 (ns.PollNames)
		local function nameOf(id)
			local name = ItemName(id)
			if name == nil then asked[id] = true end
			return name
		end
		for _, t in ipairs(tabs) do for _, g in ipairs(t.groups) do
			-- 난이도가 여럿인 항목(진영, 방어구 종류)은 난이도마다 머리글을 따로: 누르면 그 아이템이 있는 난이도로 연다
			local byDiff, order, setHit = {}, {}, {}
			for _, e in ipairs(g.entries) do
				local ok, w = Data.MatchEntry(e, q, nameOf)
				if w then wait = wait + 1 end
				if ok and e.setID then setHit[e.setKey] = true end
				-- 세트 이름이 맞았으면 그 부위는 따로 넣지 않는다 (세트를 펼치면 나온다)
				if ok and not (e.inSet and setHit[e.inSet]) then
					if count >= MAX_RESULTS then over = true
					else
						local df = g.diffOf[e] or false
						if not byDiff[df] then byDiff[df] = {} order[#order + 1] = df end
						local t = byDiff[df]
						t[#t + 1] = e
						count = count + 1
					end
				end
			end
			for _, df in ipairs(order) do
				local text = g.text
				if g.multi and df and g.diffName[df] then text = text.."  ·  "..g.diffName[df] end
				if db.searchAll then text = t.tab.label.."  "..L.ARROW.."  "..text end -- 어느 탭인지 앞에
				out[#out + 1] = { header = true, text = text, go = { tab = t.tab.key, key = g.key, boss = g.boss, diff = df or nil } }
				for _, e in ipairs(byDiff[df]) do out[#out + 1] = e end
			end
		end end
		search = { q = q, results = out, count = count, waiting = wait, over = over,
			all = db.searchAll, pending = pending, failed = failed, asked = asked,
			open = same and prev.open or {} }
	end
	searchDirty = search.pending or false -- 안 연 탭이 남았으면 다음 갱신 때 이어서
	RefreshAll(same)
end

-- 검색 화면만 닫는다 (검색창 글자는 그대로)
function ns.EndItemSearch()
	searchDelay = nil
	if not search then return end
	search = nil
	RefreshAll()
end

-- 검색창을 비우고 검색을 닫는다 (왼쪽/가운데 칸을 직접 누를 때, ×, ESC)
function ns.CancelItemSearch()
	if itemBox and itemBox:GetText() ~= "" then itemBox:SetText("") end
	ns.EndItemSearch()
end

function ns.IsItemSearching() return search ~= nil end

-- 검색 결과 머리글을 누르면 그 던전/보스로
function ns.GoTo(go)
	ns.CancelItemSearch()
	if go.tab and go.tab ~= Data.tab.key then -- 전체 검색 결과: 그 탭으로 옮긴 뒤
		ns.SelectTab(go.tab, function() ns.GoTo(go) end)
		return
	end
	ns.SelectDungeon(go.key, go.boss, go.diff)
	for i, d in ipairs(dungeonList.data) do
		if d.key == go.key and not d.sub and not d.header then dungeonList:ScrollTo(i) break end
	end
end

-- 아이템 줄이 있는 곳 { tab=, key=, boss=, diff= } (즐겨찾기 등록). 검색 중이거나 "전체" 목록이면 그 줄 위의 가장 가까운 머리글
function ns.ItemPlace(row)
	if not search and state.boss ~= Data.ALL then return { tab = Data.tab.key, key = state.dungeon, boss = state.boss, diff = state.diff } end
	local line, data = row, itemList.data
	if row.isCell then line, data = row.row, itemGrid.data end
	for i = line.dataIndex or 0, 1, -1 do
		local go = data[i] and data[i].go
		if go then return { tab = go.tab or Data.tab.key, key = go.key, boss = go.boss, diff = go.diff } end
	end
end

function ns.RefreshItems()
	if db.itemView == "list" then itemList:Refresh() else itemGrid:Refresh() end
end

-- ---------------------------------------------------------------------------
-- 창 만들기
-- ---------------------------------------------------------------------------
local W, H = 1040, 772 -- 던전 37개 + 머리글 2줄 + 맨 아래 "기타 목록 > 열쇠" 2줄(16px)이 스크롤 없이 다 보이는 높이
local TOP = 64
local COL1, COL2 = 250, 240
local ROW_D, ROW_B, ROW_I = 16, 16, 16 -- 한 줄 행
local ROW_GRID = 34                    -- 아이콘 보기 한 줄 (15줄이 한 화면)

-- 아이템 보기 전환 ("icon" | "list")
local viewButtons, tabButtons = {}, {}
function ns.SetItemView(mode)
	if mode ~= "list" then mode = "icon" end
	db.itemView = mode
	ClearRecipePopup()
	if itemList then
		if mode == "list" then
			itemGrid:Hide() itemList:Show() itemList:Refresh()
		else
			itemList:Hide() itemGrid:Show() itemGrid:Refresh()
		end
	end
	for _, b in ipairs(viewButtons) do b:SetOn(b.mode == mode) end
end

local function ViewButton(parent, text, mode)
	local b = UI.Button(parent, 46, 18, text, 11)
	b.mode = mode
	b:SetScript("OnClick", function() ns.SetItemView(mode) end)
	viewButtons[#viewButtons + 1] = b
	return b
end

-- 칸 자리: 왼쪽 x, 너비 (nil = 창 오른쪽 끝까지). 창 크기·칸 너비를 바꾸면 다시 부른다 (ApplyLayout)
local function PlaceColumn(p, x, width)
	local parent = p.owner
	p:ClearAllPoints()
	p:SetPoint("TOPLEFT", x, -(TOP + (parent.top or 0)))
	p:SetPoint("BOTTOMLEFT", x, 12)
	if width then p:SetWidth(width) else p:SetPoint("RIGHT", parent, "RIGHT", -12, 0) end
end

local function Column(parent, x, width, title)
	local p = UI.Inset(parent)
	p.owner = parent
	PlaceColumn(p, x, width)
	p.title = UI.Text(p, 12, C.gold)
	p.title:SetPoint("TOPLEFT", 10, -8)
	p.title:SetText(title)
	return p
end

-- 아이템 필터 판 (전리품 칸 위쪽). 첫 줄 = 전체 체크 / 전체 해제 / 내 직업, 다음 줄부터 묶음 이름 + 칸 버튼 (넘치면 다음 줄).
-- 전리품 칸의 판(detail)은 두 장: [장비] 와 [능력치 · 레벨]. 판이 길어져 목록을 가리지 않게 한 장씩. 저장한 필터 줄은 두 장 모두 맨 아래
local COL3 = W - (12 + COL1 + 8 + COL2 + 8) - 12
-- set = { groups=, toggles=, label=, isOn=, set=, all=, class= } (즐겨찾기 탭은 자기 것을 넣는다). 없으면 전리품 칸
local function BuildFilterPanel(parent, set)
	set = set or { groups = Filter.GROUPS, toggles = filterToggles, label = Filter.Label, isOn = Filter.IsOn,
		set = ns.FilterSet, all = ns.FilterAll, class = ns.FilterMyClass, detail = true }
	local p = CreateFrame("Frame", nil, parent)
	p:SetPoint("TOPLEFT", parent, "TOPLEFT", 6, -26)
	p:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -6, -26)
	local bg = UI.Solid(p, "BACKGROUND", { 0, 0, 0, 0.3 })
	bg:SetAllPoints()
	local BH = UI.IsNative() and 22 or 18 -- 게임 버튼 템플릿은 22 보다 낮게 안 된다
	local LABEL_W = 56
	-- { f = 부품, w = 너비, left = 줄이 넘칠 때 시작하는 곳, page = 이 장에서만, gap = 앞에 띄움, text = 글자만, off = 숨김 } 또는 { label = 새 줄 이름, page = }
	local parts = {}
	local function fit(b)
		local tw = b.text.GetStringWidth and b.text:GetStringWidth() or 0
		if not tw or tw <= 0 then tw = 30 end
		local bw = math.floor(tw + (b.bg and 12 or 20))
		b:SetWidth(bw)
		return bw
	end
	local function put(f, w, left, page)
		local it = { f = f, w = w, left = left, page = page }
		parts[#parts + 1] = it
		return it
	end
	local function add(text, onClick, left, page)
		local b = UI.Button(p, 40, 18, text, 11)
		b:SetScript("OnClick", onClick)
		return b, put(b, fit(b), left, page)
	end
	local function addRow(text, page)
		local label = UI.Text(p, 11, C.gold)
		label:SetText(text)
		parts[#parts + 1] = { label = label, page = page }
	end
	local GEAR, STAT = set.detail and "gear" or nil, "stat"
	local d = set.detail and { stats = {}, sets = {} } or nil
	if d then
		d.gear = add(L.FILTER_PAGE_GEAR, function() ns.FilterPage(GEAR) end, 4)
		d.stat = add(L.FILTER_PAGE_STAT.." 00", function() ns.FilterPage(STAT) end, 4) -- 너비는 켠 조건 수까지
		local _, it
		d.all, it = add(L.FILTER_MODE_ALL, function() ns.FilterAny(false) end, 4, STAT)
		it.gap = 10
		d.any = add(L.FILTER_MODE_ANY, function() ns.FilterAny(true) end, 4, STAT)
		_, it = add(L.FILTER_ALL, function() set.all(true) end, 4, GEAR)
		it.gap = 10
	else
		add(L.FILTER_ALL, function() set.all(true) end, 4)
	end
	add(L.FILTER_CLEAR, function() set.all(false) end, 4, GEAR)
	add(L.FILTER_CLASS, function() set.class() end, 4, GEAR)
	if d then add(L.FILTER_RESET, function() ns.FilterReset() end, 4) end
	for _, g in ipairs(set.groups) do
		addRow(L["FILTER_"..g.key:upper()], GEAR)
		for _, k in ipairs(g.keys) do
			local b = add(set.label(k), function(self) set.set(self.filterKey, not set.isOn(self.filterKey)) end, LABEL_W, GEAR)
			b.filterKey = k
			set.toggles[#set.toggles + 1] = b
		end
	end
	if d then
		for _, g in ipairs(Filter.STATS) do
			addRow(L["FILTER_"..g.key:upper()], STAT)
			for _, k in ipairs(g.keys) do
				local b = add(L.FILTER_STATS[k], function(self) ns.FilterStat(self.statKey, not Filter.IsStat(self.statKey)) end, LABEL_W, STAT)
				b.statKey = k
				d.stats[#d.stats + 1] = b
			end
		end
		addRow(L.FILTER_LEVEL, STAT)
		local function level() ns.FilterLevel(d.lo:Value(), d.hi:Value()) end
		d.lo, d.hi = UI.NumberBox(p, 36, level), UI.NumberBox(p, 36, level)
		local dash = UI.Text(p, 11, C.text)
		dash:SetText("~")
		put(d.lo, 36, LABEL_W, STAT)
		put(dash, 8, LABEL_W, STAT).text = true
		put(d.hi, 36, LABEL_W, STAT)
		addRow(L.FILTER_SAVED)
		for i = 1, 10 do
			local b, it = add("", function(_, mouseButton)
				if mouseButton == "RightButton" then ns.FilterDrop(i) else ns.FilterUse(i) end
			end, LABEL_W)
			b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
			b:HookScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				GameTooltip:AddLine(self.text:GetText(), 1, 1, 1, true)
				GameTooltip:AddLine(L.FILTER_SAVED_TT)
				GameTooltip:Show()
			end)
			b:HookScript("OnLeave", function() GameTooltip:Hide() end)
			b.setIndex = i
			it.cap = true
			if b.text.SetWordWrap then b.text:SetWordWrap(false) end -- 너비를 줄인 이름이 두 줄이 되지 않게
			d.sets[i] = it
		end
		d.saveButton, d.save = add(L.FILTER_SAVE, function() ns.FilterSave() end, LABEL_W)
		local hint = UI.Text(p, 11, C.sub)
		hint:SetText(L.FILTER_SAVE_HINT)
		d.hint = put(hint, 200, LABEL_W)
		d.hint.text = true
	end
	p.detail = d
	-- 켠 조건, 저장한 필터, 보이는 장을 지금 값으로 (UpdateFilterButton)
	function p.Refresh()
		if not d then return end
		p.page = db.filter.page == STAT and STAT or GEAR
		d.gear:SetOn(p.page == GEAR) d.stat:SetOn(p.page == STAT)
		local n = Filter.DetailCount()
		d.stat.text:SetText(n > 0 and L.FILTER_PAGE_STAT.." "..n or L.FILTER_PAGE_STAT)
		d.all:SetOn(not Filter.IsAny()) d.any:SetOn(Filter.IsAny())
		for _, b in ipairs(d.stats) do b:SetOn(Filter.IsStat(b.statKey)) end
		local lo, hi = Filter.Level()
		if d.lo:Value() ~= lo then d.lo:SetText(lo or "") end
		if d.hi:Value() ~= hi then d.hi:SetText(hi or "") end
		local known = false
		for i, it in ipairs(d.sets) do
			local t = db.filterSets[i]
			it.off = not t
			if t then
				local same = Filter.Same(t)
				known = known or same
				if it.f.text.SetWidth then it.f.text:SetWidth(0) end -- 지난번에 줄인 너비를 풀고 잰다
				it.f.text:SetText(t.name)
				it.w = fit(it.f)
				it.f:SetOn(same)
			end
		end
		d.save.off = known or not Filter.IsActive() or #db.filterSets >= #d.sets
		d.hint.off = #db.filterSets > 0 or not d.save.off
		p.Layout()
	end
	-- 버튼 늘어놓기 (넘치면 다음 줄). 전리품 칸 너비가 바뀌면 다시 (ApplyLayout)
	function p.Layout(width)
		width = width or p.width
		p.width = width
		local textY = math.floor((BH - 11) / 2)
		local x, y = 4, -4
		for _, it in ipairs(parts) do
			local f = it.label or it.f
			if it.off or (it.page and it.page ~= p.page) then f:Hide()
			else
				f:Show()
				f:ClearAllPoints()
				if it.label then
					x, y = LABEL_W, y - BH - 6
					f:SetPoint("TOPLEFT", 6, y - textY)
				else
					local w = it.w
					if it.cap then -- 이름이 긴 저장한 필터: 판 너비까지만 (전체 이름은 툴팁). 판이 다시 넓어지면 제 너비로
						local long = w > width - it.left
						if long then w = width - it.left end
						f:SetWidth(w)
						f.text:SetWidth(long and w - 12 or 0)
					end
					x = x + (it.gap or 0)
					if x + w > width and x > it.left then x = it.left y = y - BH - 2 end
					f:SetPoint("TOPLEFT", x, it.text and y - textY or y)
					x = x + w + 3
				end
			end
		end
		p:SetHeight(-y + BH + 4)
	end
	p.page = GEAR
	p.Layout(COL3 - 12)
	p:Hide()
	return p
end
ns.BuildFilterPanel = BuildFilterPanel

-- 판이 열리면 아이템 목록은 판 아래부터 (덮지 않고 밀어낸다)
local function PlaceItemLists()
	local c3 = frame.c3
	local open = filterPanel:IsShown()
	local top = diffDown and -50 or -26 -- 난이도 버튼이 제목 줄 아래 한 줄이면 그 아래부터
	filterPanel:ClearAllPoints()
	filterPanel:SetPoint("TOPLEFT", c3, "TOPLEFT", 6, top)
	filterPanel:SetPoint("TOPRIGHT", c3, "TOPRIGHT", -6, top)
	for _, list in ipairs({ itemList, itemGrid }) do
		list:ClearAllPoints()
		if open then list:SetPoint("TOPLEFT", filterPanel, "BOTTOMLEFT", -4, -4)
		else list:SetPoint("TOPLEFT", c3, "TOPLEFT", 2, top) end
		list:SetPoint("BOTTOMRIGHT", c3, "BOTTOMRIGHT", -2, 4)
	end
end

function ns.ToggleFilterPanel(show)
	if not filterPanel then return end
	if show == nil then show = not filterPanel:IsShown() end
	if show then filterPanel:Show() else filterPanel:Hide() end
	db.filter.open = show and true or false
	PlaceItemLists()
	UpdateFilterButton()
end
ns.PlaceItemLists = PlaceItemLists

-- 배율을 바꾸면서 창 왼쪽 위 모서리는 화면의 같은 곳에 둔다. left, top = UIParent 좌표 (창 좌표 × 창 배율)
local function ScaleAround(s, left, top)
	s = ns.SetScale(s)
	if not s or not left or not top then return s end
	frame:ClearAllPoints()
	frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left / s, top / s)
	db.point = { "TOPLEFT", "BOTTOMLEFT", left / s, top / s }
	return s
end
ns.ScaleAround = ScaleAround

-- 창 크기·칸 너비 (배율과 따로). db.size = { 너비, 높이 } (창 좌표, nil = 기본), db.cols = { 목록 칸, 보스 칸 } (nil = 기본).
-- 전리품 칸은 남는 너비 전부. 칸 목록은 높이에 맞춰 줄 수를 다시 센다 (UI.List)
local MIN_C1, MIN_C2, MIN_C3 = 120, 110, 250
local MIN_W, MIN_H = 760, 480 -- MIN_W = 첫 줄을 잴 수 없을 때 (MinWidth)
local DEFAULT_H -- 기본 창 높이 (BuildFrame 에서: H + 제목 줄)

-- 창 너비 w 에서 칸 너비 (목록, 보스, 전리품). db.cols = { 목록, 보스, 전리품 칸이 바라는 너비 (최대 COL3) }, 저장값은 그대로.
-- 창이 좁아지면 덜 중요한 것부터 줄인다: 1) 목록 칸을 NAMES_C1 까지 (신규 표시, 레벨 순으로 빠짐)
-- 2) 보스 칸을 NAMES_C2 까지 (번호·레벨 빠짐) 3) 전리품 칸을 MIN_C3 까지 4) 목록·보스 칸을 가장 작은 너비까지 같이
local NAMES_C1, NAMES_C2 = 170, 170
local function ColumnWidths(w)
	local cols = db.cols or {}
	local a = math.max(MIN_C1, cols[1] or COL1)
	local b = math.max(MIN_C2, cols[2] or COL2)
	local c = math.max(MIN_C3, math.min(COL3, cols[3] or COL3))
	local over = a + b + c - (w - 40) -- 여백 12 + 8 + 8 + 12
	local function take(x, floor)
		local d = math.max(0, math.min(over, x - floor))
		over = over - d
		return x - d
	end
	if over > 0 then
		a = take(a, NAMES_C1)
		b = take(b, NAMES_C2)
		c = take(c, MIN_C3)
		if over > 0 then
			local sa, sb = a - MIN_C1, b - MIN_C2
			if sa + sb <= over then
				a, b = MIN_C1, MIN_C2
			else
				local da = math.floor(over * sa / (sa + sb) + 0.5)
				a, b = a - da, b - (over - da)
			end
		end
	end
	return a, b, w - 40 - a - b
end
ns.ColumnWidths = ColumnWidths

-- 첫 줄 = 왼쪽 탭들 ...... 오른쪽 [원래 크기] [AtlasLoot 원본] [설정] (단순 모양은 그 왼쪽에 제목).
-- 창이 좁아 안 들어가면 짧은 글자([초기화] [원본])로 줄이고 단순 모양 제목은 숨긴다
local ORIG_SHORT_W, RESET_SHORT_W = 48, 56
local function TabsWidth() -- 창 왼쪽부터 마지막 탭 오른쪽까지 (못 재면 nil)
	local last = tabButtons[#tabButtons]
	local fl, tr = frame:GetLeft(), last and last.GetRight and last:GetRight()
	if fl and tr then return tr - fl end
end
local function TopGroupWidth(compact) -- 오른쪽 버튼 묶음 (창 오른쪽 여백 포함)
	local o, r = frame.origButton, frame.resetSizeButton
	return (frame.optRight or 12) + 56 + 6 + (compact and ORIG_SHORT_W or o.fullW) + 6 + (compact and RESET_SHORT_W or r.fullW)
end
local compactTop = false
local function UpdateTopRow(w)
	local o, r, title = frame.origButton, frame.resetSizeButton, frame.titleText
	if not (o and r) then return end
	local tabs = TabsWidth()
	local titleW = title and ((title:GetStringWidth() or 0) + 14) or 0
	local compact = tabs ~= nil and w < tabs + 12 + TopGroupWidth(false) + titleW
	if compact == compactTop then return end
	compactTop = compact
	o.text:SetText(compact and L.ORIGINAL_SHORT or L.ORIGINAL)
	o:SetWidth(compact and ORIG_SHORT_W or o.fullW)
	r.text:SetText(compact and L.RESET_SIZE_SHORT or L.RESET_SIZE)
	r:SetWidth(compact and RESET_SHORT_W or r.fullW)
	if title then if compact then title:Hide() else title:Show() end end
end

-- 가장 작은 창 너비: 칸 최소 너비 합, 그리고 첫 줄(탭 + 짧은 오른쪽 버튼)이 겹치지 않게. 못 재면 MIN_W
local function MinWidth()
	local need = 40 + MIN_C1 + MIN_C2 + MIN_C3
	local tabs = frame.origButton and TabsWidth()
	if not tabs then return MIN_W end
	return math.max(need, math.ceil(tabs + 12 + TopGroupWidth(true)))
end
ns.MinWidth = MinWidth

local function ApplyLayout()
	if not frame or not frame.c3 then return end
	local w = db.size and db.size[1] or W
	local h = db.size and db.size[2] or DEFAULT_H
	-- 탭이 늘기 전에 저장한 작은 창: 첫 줄이 겹치지 않게 넓힌다 (저장값은 그대로)
	if TabsWidth() then w = math.max(w, MinWidth()) end
	frame:SetSize(w, h)
	local a, b, c = ColumnWidths(w)
	stage1 = (a < LEVEL_C1 and 2) or (a < BADGE_C1 and 1) or 0
	narrow2 = b < NARROW_C2
	narrow3, col3W = c < NARROW_C3, c
	local n = math.max(1, math.floor((c - 14 + GRID_GAP) / (GRID_CELL + GRID_GAP)))
	local regrid = n ~= gridCols
	gridCols = n
	UpdateTopRow(w)
	UpdateDiffButtons()
	if regrid and (search or state.items) then RebuildItems(true) end
	PlaceColumn(frame.c1, 12, a)
	PlaceColumn(frame.c2, 12 + a + 8, b)
	PlaceColumn(frame.c3, 12 + a + 8 + b + 8, nil)
	searchBox:SetWidth(a - 4)
	frame.crumb:SetPoint("TOPLEFT", state.tab == "favorites" and 14 or a + 26, -35 - frame.top)
	if filterPanel then filterPanel.Layout(c - 12) end
	for _, list in ipairs({ dungeonList, bossList, itemList, itemGrid }) do
		if list then list:Refresh() end
	end
	ns.Favorites.Layout(w)
end
ns.ApplyLayout = ApplyLayout

-- 창 왼쪽 위 모서리 (UIParent 좌표)와 커서 (UIParent 좌표)
local function Corner()
	local s, left, top = frame:GetScale() or 1, frame:GetLeft(), frame:GetTop()
	if not left or not top then return nil end
	return left * s, top * s
end
local function Cursor()
	local x, y = GetCursorPosition()
	if not x or not y then return nil end
	local es = UIParent:GetEffectiveScale() or 1
	return x / es, y / es
end
-- 크기를 바꿔도 왼쪽 위 모서리가 제자리에 있게 그 모서리에 붙인다
local function PinTopLeft()
	local left, top = Corner()
	if left then ScaleAround(frame:GetScale() or 1, left, top) end
	return left, top
end

-- 원래 크기: 배율 1, 창 크기·칸 너비 기본 (왼쪽 위 제자리). 창 위 "원래 크기" 버튼
function ns.ResetSize()
	db.size, db.cols = nil, nil
	if not frame then ns.SetScale(1) return end
	local left, top = Corner()
	if left then ScaleAround(1, left, top) else ns.SetScale(1) end
	ApplyLayout()
end

-- 모서리 끌기 방식: "size" (창 가로·세로, 배율 그대로, 기본) | "scale" (배율). 설정 창 `모서리 끌기`
local function SizeMode() return db.gripMode ~= "scale" end
ns.GripSizeMode = SizeMode
function ns.SetGripMode(mode)
	db.gripMode = (mode == "scale") and "scale" or "size"
	if ns.Options and ns.Options.Refresh then ns.Options.Refresh() end
end

-- 창 오른쪽 아래 모서리 손잡이. 모서리 끌기가 배율이면 창 배율(ns.SetScale, 설정 창 `창 배율` · /alk scale 과 같은 값),
-- 창 크기면 창 가로·세로(db.size, 글자·아이콘 크기는 그대로). 더블클릭 = 원래 배율 / 원래 크기
local function BuildSizeGrip()
	local grip = CreateFrame("Button", nil, frame)
	frame.sizeGrip = grip
	grip:SetSize(16, 16)
	grip:SetPoint("BOTTOMRIGHT", -2, 2)
	grip:SetFrameLevel((frame:GetFrameLevel() or 1) + 20)
	grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
	grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
	grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
	local corner, cursor = Corner, Cursor
	grip:SetScript("OnMouseDown", function(self, button)
		if button ~= "LeftButton" then return end
		local left, top = corner()
		local w, h = frame:GetWidth(), frame:GetHeight()
		if not left or not w or not h or w <= 0 or h <= 0 then return end
		self.drag = { left = left, top = top, w = w, h = h }
		GameTooltip:Hide()
		if SizeMode() then
			PinTopLeft()
			self.drag.minW = MinWidth()
			self:SetScript("OnUpdate", function()
				local d = self.drag
				local cx, cy = cursor()
				if not d or not cx then return end
				local s = frame:GetScale() or 1
				local nw, nh = (cx - d.left) / s, (d.top - cy) / s
				local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
				if sw and sh and sw > 0 and sh > 0 then nw, nh = math.min(nw, sw / s), math.min(nh, sh / s) end
				nw, nh = math.floor(math.max(d.minW, nw) + 0.5), math.floor(math.max(MIN_H, nh) + 0.5)
				db.size = { nw, nh }
				ApplyLayout()
			end)
			return
		end
		self:SetScript("OnUpdate", function()
			local d = self.drag
			local cx, cy = cursor()
			if not d or not cx then return end
			-- 커서를 창 대각선 위에 내린 길이 = 새 배율 (가로로만 끌어도, 세로로만 끌어도 바뀐다)
			local s = ((cx - d.left) * d.w + (d.top - cy) * d.h) / (d.w * d.w + d.h * d.h)
			-- 화면보다 커지지 않게
			local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
			if sw and sh and sw > 0 and sh > 0 then s = math.min(s, sw / d.w, sh / d.h) end
			ScaleAround(s, d.left, d.top)
		end)
	end)
	grip:SetScript("OnMouseUp", function(self)
		self:SetScript("OnUpdate", nil)
		self.drag = nil
	end)
	grip:SetScript("OnDoubleClick", function()
		if SizeMode() then
			PinTopLeft()
			db.size = nil
			ApplyLayout()
			return
		end
		local left, top = corner()
		ScaleAround(1, left, top)
	end)
	grip:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		if SizeMode() then
			GameTooltip:AddLine(format(L.SIZE_GRIP_SIZE, math.floor((frame:GetWidth() or W) + 0.5), math.floor((frame:GetHeight() or DEFAULT_H) + 0.5)), 1, 1, 1)
			GameTooltip:AddLine(L.SIZE_GRIP_SIZE_HELP)
		else
			GameTooltip:AddLine(format(L.SIZE_GRIP, db.scale or 1), 1, 1, 1)
			GameTooltip:AddLine(L.SIZE_GRIP_HELP)
		end
		GameTooltip:AddLine(L.SIZE_GRIP_MODE, nil, nil, nil, true)
		GameTooltip:Show()
	end)
	grip:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

-- 칸 사이 경계 (목록|보스 = 1, 보스|전리품 = 2): 끌면 왼쪽 칸 너비 (db.cols), 전리품 칸이 남는 너비. 더블클릭 = 원래 너비
local function BuildSplitter(n)
	local left = n == 1 and frame.c1 or frame.c2
	local sp = CreateFrame("Button", nil, frame)
	sp:SetPoint("TOPLEFT", left, "TOPRIGHT", 0, 0)
	sp:SetPoint("BOTTOMLEFT", left, "BOTTOMRIGHT", 0, 0)
	sp:SetWidth(8)
	sp:SetFrameLevel((frame:GetFrameLevel() or 1) + 20)
	local line = UI.Solid(sp, "OVERLAY", { C.gold[1], C.gold[2], C.gold[3], 0.6 })
	line:SetWidth(2)
	line:SetPoint("TOP", 0, -4)
	line:SetPoint("BOTTOM", 0, 4)
	line:Hide()
	sp.line = line
	frame["split"..n] = sp
	sp:SetScript("OnMouseDown", function(self, button)
		if button ~= "LeftButton" then return end
		local cx = Cursor()
		if not cx then return end
		local a, b = ColumnWidths(frame:GetWidth() or W)
		self.drag = { x = cx, a = a, b = b, w = frame:GetWidth() or W }
		GameTooltip:Hide()
		self:SetScript("OnUpdate", function()
			local d = self.drag
			local x = Cursor()
			if not d or not x then return end
			local dx = (x - d.x) / (frame:GetScale() or 1)
			local a2, b2 = d.a, d.b
			if n == 1 then a2 = d.a + dx else b2 = d.b + dx end
			-- 칸마다 가장 작은 너비, 전리품 칸도
			a2 = math.max(MIN_C1, math.min(a2, d.w - 40 - MIN_C3 - b2))
			b2 = math.max(MIN_C2, math.min(b2, d.w - 40 - MIN_C3 - a2))
			a2, b2 = math.floor(a2 + 0.5), math.floor(b2 + 0.5)
			db.cols = { a2, b2, math.min(COL3, d.w - 40 - a2 - b2) } -- 전리품 칸은 지금 너비를 바라는 너비로 (창을 줄일 때 기준)
			ApplyLayout()
		end)
	end)
	sp:SetScript("OnMouseUp", function(self)
		self:SetScript("OnUpdate", nil)
		self.drag = nil
		if not self:IsMouseOver() then line:Hide() end
	end)
	sp:SetScript("OnDoubleClick", function()
		db.cols = nil
		ApplyLayout()
	end)
	sp:SetScript("OnEnter", function(self)
		line:Show()
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L.SPLIT, 1, 1, 1)
		GameTooltip:AddLine(L.SPLIT_HELP)
		GameTooltip:Show()
	end)
	sp:SetScript("OnLeave", function(self)
		if not self.drag then line:Hide() end
		GameTooltip:Hide()
	end)
end

local function BuildFrame()
	frame = UI.Window("MiniAtlasLootCompactFrame", W, H, L.TITLE, 64)
	-- 게임 창 모양은 제목 줄만큼 아래부터 (Y). 탭 줄은 S 만큼 더 높게 (둘째 줄부터 그만큼 아래로). 창도 그만큼 길게
	local Y = frame.top or 0
	local S = 8
	frame:SetSize(W, H + Y + S)
	DEFAULT_H = H + Y + S
	frame.top = Y + S -- 칸(Column)은 이 아래부터
	frame:SetPoint("CENTER")
	frame:SetFrameStrata("HIGH")
	frame:SetToplevel(true)
	frame:SetClampedToScreen(true)
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local p, _, rp, x, y = self:GetPoint()
		db.point = { p, rp, x, y }
	end)
	frame:SetScale(db.scale or 1)
	if db.point then
		frame:ClearAllPoints()
		frame:SetPoint(db.point[1], UIParent, db.point[2], db.point[3], db.point[4])
	end
	tinsert(UISpecialFrames, "MiniAtlasLootCompactFrame") -- ESC 로 닫기
	frame:Hide()
	BuildSizeGrip()

	-- 둘째 줄: 고른 것 이름 (왼쪽) ...... 영어 이름 · 레벨 (오른쪽)
	-- 배치 (2026-12-02):
	--   첫 줄:  [탭 5개 (왼쪽, 목록 칸 오른쪽부터)] ................ [AtlasLoot 원본] [설정]
	--   둘째 줄: [던전·보스 검색] [고른 것 이름 (검색 중이면 상태)] ...... [아이템 검색]
	-- 고른 것의 영어 이름·레벨 줄은 없앴다 (왼쪽 목록에 레벨, 마우스 올림 툴팁에 영어 이름·입장/권장 레벨이 있다)
	frame.crumb = UI.Text(frame, 16, C.text)
	frame.crumb:SetPoint("TOPLEFT", COL1 + 26, -35 - Y - S)

	-- 첫 줄: 탭 (던전·공격대 / 전문기술 / 평판 / PvP / 수집품)
	for _, t in ipairs(Data.TABS) do
		local b = UI.Tab(frame, t.label)
		b.tabKey = t.key
		b:SetScript("OnClick", function(self) ns.SelectTab(self.tabKey) end)
		tabButtons[#tabButtons + 1] = b
	end
	-- 즐겨찾기 탭: 원본 모듈이 없어서 Data.TABS 에 넣지 않는다
	local favTab = UI.Tab(frame, L.TAB_FAVORITES)
	favTab.tabKey = "favorites"
	favTab:SetScript("OnClick", function() ns.SelectTab("favorites") end)
	tabButtons[#tabButtons + 1] = favTab
	-- 탭은 창 왼쪽 끝(왼쪽 목록 칸 위)부터 오른쪽으로.
	-- 게임 탭(32px)은 제목 줄 아래 S 만큼 띄워 아랫변을 -(54 + S) 에, 단순 탭(26px)은 위에서 8px
	for i, b in ipairs(tabButtons) do
		local prevTab = tabButtons[i - 1]
		if prevTab then b:SetPoint("LEFT", prevTab, "RIGHT", b.native and 2 or 4, 0)
		elseif b.native then b:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 12, -54 - S)
		else b:SetPoint("TOPLEFT", 12, -8 - Y) end
	end
	-- 첫 줄 오른쪽 버튼의 세로 가운데 (게임 탭: 아랫변 -(54+S) 높이 32, 단순: -8 에서 26)
	local row1Y = tabButtons[1].native and (-38 - S) or -21

	-- 원본 창 버튼 (닫기 버튼은 UI.Window 가 만든다)
	-- 설정 창 버튼 (첫 줄 오른쪽 끝. 단순 모양은 오른쪽 위 닫기 버튼을 비켜서)
	local opt = UI.Button(frame, 56, 22, L.OPTIONS, 11)
	opt:SetPoint("RIGHT", frame, "TOPRIGHT", Y > 0 and -12 or -40, row1Y)
	opt:SetScript("OnClick", function() ns.Options.Toggle() end)
	frame.optButton = opt
	frame.optRight = Y > 0 and 12 or 40
	local orig = UI.Button(frame, 96, 22, L.ORIGINAL, 11)
	orig:SetPoint("RIGHT", opt, "LEFT", -6, 0)
	orig.fullW = 96
	frame.origButton = orig
	-- 단순 모양: 제목은 첫 줄 오른쪽, AtlasLoot 원본 버튼 왼쪽에 (왼쪽 끝은 탭 자리)
	if frame.titleText then
		frame.titleText:ClearAllPoints()
		frame.titleText:SetPoint("RIGHT", orig, "LEFT", -14, 0)
	end
	orig:SetScript("OnEnter", function(self)
		if self.bg then self.bg:SetColorTexture(1, 1, 1, 0.14) end
		GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
		GameTooltip:AddLine(L.ORIGINAL_TT)
		GameTooltip:AddLine(L.CREDIT, 0.7, 0.7, 0.7, true)
		GameTooltip:Show()
	end)
	orig:SetScript("OnLeave", function(self)
		if self.bg then self.bg:SetColorTexture(1, 1, 1, 0.06) end
		GameTooltip:Hide()
	end)
	orig:SetScript("OnClick", function() ns.OpenOriginal() end)
	-- 원래 크기 버튼 (AtlasLoot 원본 버튼 왼쪽): 배율 1, 창 크기·칸 너비 기본
	local resetSize = UI.Button(frame, 40, 22, L.RESET_SIZE, 11)
	local rw = resetSize.text and resetSize.text.GetStringWidth and resetSize.text:GetStringWidth() or 0
	if rw and rw > 0 then resetSize:SetWidth(math.floor(rw + (resetSize.bg and 12 or 20))) end
	resetSize:SetPoint("RIGHT", orig, "LEFT", -6, 0)
	resetSize:SetScript("OnClick", function() ns.ResetSize() end)
	resetSize:SetScript("OnEnter", function(self)
		if self.bg then self.bg:SetColorTexture(1, 1, 1, 0.14) end
		GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
		GameTooltip:AddLine(L.RESET_SIZE_TT, nil, nil, nil, true)
		GameTooltip:Show()
	end)
	resetSize:SetScript("OnLeave", function(self)
		if self.bg then self.bg:SetColorTexture(1, 1, 1, 0.06) end
		GameTooltip:Hide()
	end)
	resetSize.fullW = (rw and rw > 0) and math.floor(rw + (resetSize.bg and 12 or 20)) or 40
	frame.resetSizeButton = resetSize
	if frame.titleText then
		frame.titleText:ClearAllPoints()
		frame.titleText:SetPoint("RIGHT", resetSize, "LEFT", -14, 0)
	end

	-- 검색창 (글자가 있으면 오른쪽에 × 버튼)
	local function SearchBox(width, hintText, onChanged, onClear)
		local box = UI.SearchBox(frame, width, hintText)
		local hint, x = box.hint, box.clear
		x:SetScript("OnClick", function()
			box:SetText("")
			box:ClearFocus()
			onClear()
		end)
		x:Hide()
		box:SetScript("OnTextChanged", function(self, ...)
			-- 게임 검색창이면 템플릿 처리(돋보기 색 등)를 먼저
			if box.native and SearchBoxTemplate_OnTextChanged then pcall(SearchBoxTemplate_OnTextChanged, self, ...) end
			local empty = self:GetText() == ""
			if empty then hint:Show() x:Hide() else hint:Hide() x:Show() end
			onChanged(self)
		end)
		box:SetScript("OnEscapePressed", function(self)
			self:SetText("")
			self:ClearFocus()
			onClear()
		end)
		box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
		return box
	end

	-- 왼쪽 칸 이름 검색 (던전·보스)
	searchBox = SearchBox(COL1 - 4, L.SEARCH, ApplyFilter, ApplyFilter)
	searchBox:SetPoint("TOPLEFT", 14, -32 - Y - S)
	frame.searchBox, frame.searchHint = searchBox, searchBox.hint

	-- 아이템 이름 검색 (탭 오른쪽). 입력이 멈추면 0.3초 뒤에 찾는다
	itemBox = SearchBox(176, L.ITEM_SEARCH, function(self)
		if self:GetText():match("^%s*$") then ns.EndItemSearch() else searchDelay = 0.3 end
	end, function() ns.EndItemSearch() end)
	itemBox:SetPoint("TOPRIGHT", -12, -32 - Y - S) -- 둘째 줄 오른쪽 끝
	frame.itemBox = itemBox
	-- 전체 검색 켜기/끄기 (검색창 왼쪽)
	local all = UI.Button(frame, 68, 22, L.SEARCH_ALL, 11)
	all:SetPoint("RIGHT", itemBox, "LEFT", -6, 0)
	all:SetScript("OnClick", function() ns.SetSearchAll(not db.searchAll) end)
	all:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
		GameTooltip:AddLine(L.SEARCH_ALL, 1, 1, 1)
		GameTooltip:AddLine(L.SEARCH_ALL_TT, 0.8, 0.8, 0.8, true)
		GameTooltip:Show()
	end)
	all:HookScript("OnLeave", function() GameTooltip:Hide() end)
	frame.allButton = all
	ns.SetSearchAll(db.searchAll)
	frame.crumb:SetPoint("RIGHT", all, "LEFT", -12, 0)

	-- 세 칸
	local c1 = Column(frame, 12, COL1, L.DUNGEONS)
	local c2 = Column(frame, 12 + COL1 + 8, COL2, L.BOSSES)
	local c3 = Column(frame, 12 + COL1 + 8 + COL2 + 8, nil, L.LOOT)
	frame.c1, frame.c2, frame.c3 = c1, c2, c3

	local function place(list, parent)
		list:SetPoint("TOPLEFT", parent, "TOPLEFT", 2, -26)
		list:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -2, 4)
	end
	dungeonList = UI.List(c1, ROW_D, CreateDungeonRow, UpdateDungeonRow) place(dungeonList, c1)
	bossList = UI.List(c2, ROW_B, CreateBossRow, UpdateBossRow) place(bossList, c2)
	itemList = UI.List(c3, ROW_I, CreateItemLine, UpdateItemLine) place(itemList, c3)
	itemGrid = UI.List(c3, ROW_GRID, CreateGridRow, UpdateGridRow) place(itemGrid, c3)

	-- 아이템 보기 전환 버튼 (전리품 칸 오른쪽 위)
	local vList = ViewButton(c3, L.VIEW_LIST, "list")
	vList:SetPoint("TOPRIGHT", -6, -4)
	local vIcon = ViewButton(c3, L.VIEW_ICON, "icon")
	vIcon:SetPoint("RIGHT", vList, "LEFT", -4, 0)
	ns.SetItemView(db.itemView)

	-- 아이템 필터 버튼 (보기 전환 버튼 왼쪽). 누르면 전리품 칸 위쪽에 판이 펼쳐진다
	filterButton = UI.Button(c3, 56, 18, L.FILTER, 11)
	filterButton:SetPoint("RIGHT", vIcon, "LEFT", -8, 0)
	filterButton:SetScript("OnClick", function() ns.ToggleFilterPanel() end)
	filterPanel = BuildFilterPanel(c3)
	ns.ToggleFilterPanel(db.filter.open)

	-- 칸 사이 경계 끌기, 저장한 창 크기·칸 너비
	BuildSplitter(1)
	BuildSplitter(2)
	-- 즐겨찾기 탭의 카드 화면. 퀘스트 플러그인은 탭을 바꾼 뒤 가운데 · 전리품 칸을 다시 보이므로 그 탭에서는 도로 숨긴다
	ns.Favorites.Build(frame, TOP + frame.top)
	for _, p in ipairs({ c2, c3 }) do
		p:HookScript("OnShow", function(self) if state.tab == "favorites" then self:Hide() end end)
	end
	ApplyLayout()

	-- 난이도 버튼 (전리품 제목 오른쪽): 얼라이언스/호드, 가죽/사슬/판금 등
	local prevDiff
	for i = 1, 8 do
		local b = UI.Button(c3, 48, 18, "", 11)
		if prevDiff then b:SetPoint("LEFT", prevDiff, "RIGHT", 4, 0) else b:SetPoint("TOPLEFT", 64, -4) end
		b:SetScript("OnClick", function(self) if self.diff then ns.SelectDifficulty(self.diff) end end)
		b:Hide()
		diffButtons[i] = b
		prevDiff = b
	end

	-- 아이템 정보가 늦게 오면 보이는 행만 다시 그림
	local ev = CreateFrame("Frame", nil, frame)
	ev:RegisterEvent("GET_ITEM_INFO_RECEIVED")
	pcall(ev.RegisterEvent, ev, "ITEM_DATA_LOAD_RESULT") -- RequestLoadItemDataByID 의 답 (없는 클라이언트도 있다)
	ev:RegisterEvent("PLAYER_REGEN_ENABLED")
	local dirty, filterDirty, filterTimer = false, false, 0
	ev:SetScript("OnEvent", function(_, event, itemID, success)
		if event == "PLAYER_REGEN_ENABLED" then
			ns.RetryTabs()
			Data:ForgetIncompleteIndex() -- 전투 중 못 읽은 표가 있던 검색 목록은 다시 모은다
			if state.items and (state.items.error or state.items.incomplete) and state.boss then ns.SelectBoss(state.boss) end
			return
		end
		-- 이 알림의 실패는 "없는 아이템" 으로 보지 않는다 (다시 물어보고, 그래도 없으면 MAX_ASKS 에서 멈춘다)
		if event == "ITEM_DATA_LOAD_RESULT" and success == false then return end
		if itemID and pendingItems[itemID] then
			pendingItems[itemID] = nil
			if success == false then failedItems[itemID] = true end
			dirty = true
		end
		-- 능력치 조건을 기다리던 아이템, 받기를 그만둔 뒤에 온 아이템
		if itemID and Filter.pending[itemID] then filterDirty = true
		elseif itemID and success ~= false and Filter.missing[itemID] then ns.NameArrived(itemID) filterDirty = true end
		-- 필터가 몰라서 보여 둔 아이템의 정보가 오면 다시 거른다 (OnUpdate 에서 묶어서 한 번)
		if itemID and Filter.unknown[itemID] then
			Filter.unknown[itemID] = nil
			if success == false then Filter.failed[itemID] = true else filterDirty = true end
		end
		if itemID and waiting[itemID] then
			waiting[itemID] = nil
			if success == false then failedItems[itemID] = true end
			lastNameEvent = Now()
			searchDirty = true
		end
	end)
	local queueTimer, rerunTimer, titleTimer = 0, 0, 0
	ev:SetScript("OnUpdate", function(_, elapsed)
		elapsed = elapsed or 0
		-- 아이템 검색: 입력이 멈추면 찾기
		if searchDelay then
			searchDelay = searchDelay - elapsed
			if searchDelay <= 0 then
				searchDelay = nil
				ns.ItemSearch(itemBox:GetText())
			end
		end
		-- 이름 모르는 아이템을 0.1초에 30개씩 서버에 물어본다
		if #nameQueue > 0 then
			queueTimer = queueTimer + elapsed
			if queueTimer >= 0.1 then
				queueTimer = 0
				ns.SendNames()
			end
		end
		-- 이름이 새로 오면 0.5초마다 다시 찾기 (스크롤 위치는 그대로)
		if search then
			rerunTimer = rerunTimer + elapsed
			if searchDirty and (rerunTimer >= 0.5 or search.pending) then
				rerunTimer = 0
				ns.ItemSearch(search.q)
			end
			titleTimer = titleTimer + elapsed
			if titleTimer >= 1 then
				titleTimer = 0
				ns.PollNames()
				if ns.FilterArrived() then filterDirty = true end -- 찾은 줄의 만드는 아이템 · 세트 부위
				UpdateTitle()
			end
		elseif state.waiting > 0 then
			titleTimer = titleTimer + elapsed
			if titleTimer >= 1 then
				titleTimer = 0
				if ns.FilterArrived() then filterDirty = true end
			end
		end
		if filterDirty then
			filterTimer = filterTimer + elapsed
			if filterTimer >= 0.5 then
				filterTimer, filterDirty = 0, false
				if Filter.IsActive() and frame:IsShown() then RebuildItems(true, true) UpdateTitle() end
			end
		end
		if dirty and frame:IsShown() then
			dirty = false
			if state.tab == "favorites" then ns.Favorites.Refresh() else ns.RefreshItems() end
		end
	end)
	frame:SetScript("OnShow", function() if state.dungeon then dungeonList:Refresh() end end)
	frame:HookScript("OnHide", function() ClearRecipePopup() end)
end

-- ---------------------------------------------------------------------------
-- 열기
-- ---------------------------------------------------------------------------
-- 탭 버튼 모양
local function UpdateTabButtons()
	for _, b in ipairs(tabButtons) do b:SetOn(b.tabKey == state.tab) end
end

-- 탭 하나의 목록을 채운다. 마지막으로 본 칸/항목이 있으면 그것을 다시 고른다
local loadedTabs = {}
local function FillData()
	local t = Data.tab
	state.dungeons = Data:BuildContentList()
	dungeonList:SetData(state.dungeons)
	ns.Favorites.Sync(t.key, state.dungeons)
	local last = tabCache[t.key] or {}
	local key, bossIndex = last.content, last.boss
	if t.key == "dungeons" and not key then key, bossIndex = db.lastDungeon, db.lastBoss end
	local found = false
	for _, d in ipairs(state.dungeons) do if d.key == key then found = true break end end
	if not found then
		key = nil
		for _, d in ipairs(state.dungeons) do if not d.header then key = d.key break end end
	end
	if key then
		ns.SelectDungeon(key, found and bossIndex or nil, found and last.diff or nil)
		for i, d in ipairs(state.dungeons) do if d.key == key then dungeonList:ScrollTo(i) break end end
	else
		state.dungeon, state.boss, state.bosses, state.items, state.diffs = nil, nil, {}, {}, {}
		bossList:SetData({})
		RebuildItems()
		UpdateDiffButtons()
		UpdateTitle()
	end
	-- 아이템 검색 중에 탭을 바꿨으면 이 탭에서 같은 이름으로 다시 찾는다
	if itemBox:GetText():match("%S") then ns.ItemSearch(itemBox:GetText()) end
	-- SelectTab 에 예약한 일 (즐겨찾기에서 그 보스로 이동)
	local after = state.after
	state.after = nil
	if after then after() end
end

-- 즐겨찾기 탭 켜기/끄기: 세 칸 · 경계 · 검색창 대신 카드 화면
local function ShowFavorites(on)
	for _, p in ipairs({ frame.c1, frame.c2, frame.c3, frame.split1, frame.split2, searchBox, itemBox, frame.allButton }) do
		if on then p:Hide() else p:Show() end
	end
	ns.Favorites.Show(on)
	ApplyLayout()
end

-- 탭 바꾸기: 칸 이름을 바꾸고, 그 탭의 원본 모듈을 (처음이면) 불러온 뒤 목록을 채운다
-- after = 목록을 채운 뒤 한 번 할 일. 그 전에 다른 탭을 고르면 버린다
function ns.SelectTab(key, after)
	if not frame then BuildFrame() end
	state.after = after
	local wasFavorites = state.tab == "favorites"
	if key == "favorites" then
		-- Data.tab 은 마지막 탭 그대로 둔다 (원본 모듈을 불러오지 않는다)
		ClearRecipePopup()
		search, searchDelay = nil, nil
		state.dungeon, state.boss, state.items = nil, nil, {}
		state.tab, db.tab = key, key
		UpdateTabButtons()
		ShowFavorites(true)
		return
	end
	local t = Data:SetTab(key)
	state.tab = t.key
	db.tab = t.key
	UpdateTabButtons()
	if wasFavorites then ShowFavorites(false) end
	frame.c1.title:SetText(t.col1)
	frame.c2.title:SetText(t.col2)
	frame.searchHint:SetText(t.search or L.SEARCH_ANY)
	if searchBox:GetText() ~= "" then searchBox:SetText("") end
	search, searchDelay = nil, nil -- 지난 탭의 검색 결과는 버린다 (FillData 가 이 탭에서 다시 찾는다)
	state.dungeon, state.boss, state.openSets = nil, nil, {}
	state.dungeons, state.bosses, state.items, state.diffs = {}, {}, {}, {}
	dungeonList:SetData({})
	bossList:SetData({})
	RebuildItems()
	UpdateDiffButtons()
	frame.crumb:SetText(L.LOADING)
	if loadedTabs[t.key] then FillData() return end
	Data:Load(function(ok, err)
		if state.tab ~= t.key then return end -- 불러오는 사이 다른 탭을 눌렀다
		if not ok then
			frame.crumb:SetText(format(L.MODULE_FAIL_TAB, t.moduleName, tostring(err or "?")))
			return
		end
		if loadedTabs[t.key] then return end
		loadedTabs[t.key] = true
		FillData()
	end)
end

function ns.Toggle(show)
	if not frame then BuildFrame() end
	if show == nil then show = not frame:IsShown() end
	if not show then frame:Hide() return end
	frame:Show()
	-- 처음 열 때, 또는 지난번에 모듈을 못 불러왔을 때(전투 중 등) 다시 시도
	if not loadedTabs[state.tab] or not frame.opened then
		if not frame.opened then ApplyLayout() end -- 화면에 나온 뒤라야 탭 너비를 잴 수 있다
		frame.opened = true
		ns.SelectTab(db.tab or state.tab)
	end
end

function ns.OpenOriginal()
	local A = _G.AtlasLoot
	if not A then return end
	if A.SlashCommands and A.SlashCommands.Run then
		if frame then frame:Hide() end
		A.SlashCommands:Run("")
	elseif A.GUI and A.GUI.Toggle then
		if frame then frame:Hide() end
		A.GUI:Toggle()
	end
end

-- ---------------------------------------------------------------------------
-- 미니맵 버튼
-- ---------------------------------------------------------------------------
local function SetupMinimap()
	local LibStub = _G.LibStub
	local LDB = LibStub and LibStub("LibDataBroker-1.1", true)
	local Icon = LibStub and LibStub("LibDBIcon-1.0", true)
	if not LDB or not Icon then return end
	local obj = LDB:NewDataObject("MiniAtlasLootCompact", {
		type = "launcher",
		text = L.TITLE,
		icon = "Interface\\Icons\\INV_Misc_Book_09",
		OnClick = function(_, button)
			if IsShiftKeyDown and IsShiftKeyDown() then ns.OpenOriginal()
			elseif button == "RightButton" then ns.Options.Toggle()
			else ns.Toggle() end
		end,
		OnTooltipShow = function(tt)
			tt:AddLine("|cffffd100"..L.TITLE.."|r")
			tt:AddLine(L.MM_LEFT)
			tt:AddLine(L.MM_RIGHT)
			tt:AddLine(L.MM_SHIFT)
			tt:AddLine(L.MM_DRAG)
		end,
	})
	Icon:Register("MiniAtlasLootCompact", obj, db.minimap)
	ns.MinimapIcon = Icon
end

-- 미니맵 버튼 보이기/숨기기 (show 가 nil 이면 바꾸기)
function ns.SetMinimapShown(show)
	if show == nil then show = db.minimap.hide end
	db.minimap.hide = not show
	if not ns.MinimapIcon then return end
	if db.minimap.hide then ns.MinimapIcon:Hide("MiniAtlasLootCompact") else ns.MinimapIcon:Show("MiniAtlasLootCompact") end
end
local function ToggleMinimap() ns.SetMinimapShown() end

-- 원본 AtlasLoot 미니맵 버튼 숨기기 (db.hideOriginalIcon). 화면에서만 숨기고 원본 저장값은 건드리지 않는다.
-- 다시 보일 때는 원본 설정대로 (원본에서 /al mmb 로 껐으면 그대로 숨김).
function ns.SetOriginalIconHidden(hide)
	db.hideOriginalIcon = hide and true or false
	local Icon = ns.MinimapIcon
	if not Icon then return end
	if db.hideOriginalIcon then Icon:Hide("AtlasLoot") else Icon:Refresh("AtlasLoot") end
end

-- 창 크기 (0.5 ~ 2), 창 위치 초기화, 창 모양 ("native" | "flat", /reload 후 적용)
function ns.SetScale(s)
	if type(s) ~= "number" then return end
	s = math.floor(math.max(0.5, math.min(2, s)) * 100 + 0.5) / 100
	db.scale = s
	if frame then frame:SetScale(s) end
	if ns.Options and ns.Options.Refresh then ns.Options.Refresh() end -- 설정 창의 `창 크기` 숫자
	return s
end
function ns.ResetPosition()
	db.point = nil
	if frame then frame:ClearAllPoints() frame:SetPoint("CENTER") end
end
function ns.SetSkin(skin)
	db.skin = (skin == "flat") and "flat" or "native"
	print("|cffffd100Mini AtlasLoot Compact|r "..(db.skin == "flat" and L.SKIN_FLAT or L.SKIN_NATIVE))
end

-- ---------------------------------------------------------------------------
-- 시작
-- ---------------------------------------------------------------------------
local function CopyDefaults(dst, src)
	for k, v in pairs(src) do
		if type(v) == "table" then
			if type(dst[k]) ~= "table" then dst[k] = {} end
			CopyDefaults(dst[k], v)
		elseif dst[k] == nil then
			dst[k] = v
		end
	end
end

local boot = CreateFrame("Frame")
boot:RegisterEvent("ADDON_LOADED")
boot:SetScript("OnEvent", function(self, event, name)
	if event == "PLAYER_ENTERING_WORLD" then
		self:UnregisterEvent("PLAYER_ENTERING_WORLD")
		if db.hideOriginalIcon then ns.SetOriginalIconHidden(true) end
		return
	end
	if name ~= ADDON then return end
	self:UnregisterEvent("ADDON_LOADED")
	-- LibDBIcon 이 PLAYER_LOGIN 에 버튼을 모두 보이게 하므로 그 다음에 숨긴다
	self:RegisterEvent("PLAYER_ENTERING_WORLD")
	MiniAtlasLootCompactDB = MiniAtlasLootCompactDB or {}
	db = MiniAtlasLootCompactDB
	CopyDefaults(db, DEFAULTS)
	-- 처음 한 번: 숨기기 켜짐. 우리 버튼을 이미 꺼 둔 사람은 버튼이 하나도 안 남으므로 원본을 그대로 둔다
	if db.hideOriginalIcon == nil then db.hideOriginalIcon = not db.minimap.hide end
	Filter.Init(db.filter)
	ns.Favorites.Init()
	UI.skin = db.skin == "flat" and "flat" or "native"
	SetupMinimap()
end)

SLASH_MINIATLASLOOTCOMPACT1 = "/alk"
SLASH_MINIATLASLOOTCOMPACT2 = "/아틀라스"
SlashCmdList.MINIATLASLOOTCOMPACT = function(msg)
	msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
	if msg == "mmb" then
		ToggleMinimap()
	elseif msg == "reset" then
		ns.ResetPosition()
	elseif msg:match("^scale") then
		local s = tonumber(msg:match("scale%s+([%d%.]+)"))
		if s and s >= 0.5 and s <= 2 then ns.SetScale(s) end
	elseif msg == "설정" or msg == "options" or msg == "config" then
		ns.Options.Toggle()
	elseif msg == "검수" or msg == "check" then
		ns.NameCheck.Run()
	elseif msg == "툴팁" or msg == "tooltip" then
		ns.SourceTip.Toggle()
	elseif msg:match("^툴팁%s") or msg:match("^tooltip%s") then
		-- /alk 툴팁 compact | 기본 (default)
		local arg = msg:match("^%S+%s+(.-)%s*$"):lower()
		if arg == "compact" or arg == "컴팩트" then ns.SourceTip.Set(true)
		elseif arg == "기본" or arg == "default" then ns.SourceTip.Set(false)
		else ns.SourceTip.Toggle() end
	elseif msg == "스킨" or msg == "skin" then
		-- 창은 처음 열 때 한 번 만들어서, 바꾼 모양은 /reload 후에 보인다
		ns.SetSkin(db.skin == "flat" and "native" or "flat")
	elseif msg == "help" or msg == "?" then
		print("|cffffd100Mini AtlasLoot Compact|r "..L.SLASH_HELP)
	else
		ns.Toggle()
	end
end

-- 다른 애드온(Mini AtlasLoot Compact Quest Plugin)이 탭을 붙일 수 있게 공개
_G.MiniAtlasLootCompact = ns
