-- 즐겨찾기: Alt+클릭(목록 보기는 줄 끝의 별)으로 등록, `즐겨찾기` 탭에서 던전별 카드로 본다.
-- 캐릭터별 저장 MiniAtlasLootCompactCharDB.favorites[아이템 ID] = 등록한 곳. 이름 · 순서 · 드랍률까지 같이 저장해서
-- 이 탭은 원본 모듈을 불러오지 않고, 전투 중에도 바로 열린다. 원본 AtlasLoot 의 즐겨찾기와는 따로다
local _, ns = ...
local UI, Data, L, Filter = ns.UI, ns.Data, ns.L, ns.Filter
local C = UI.C
local Fav = {}
ns.Favorites = Fav

local CreateFrame, GameTooltip = CreateFrame, GameTooltip
local format, floor, max, min = string.format, math.floor, math.max, math.min
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
-- 별은 그림으로 (글꼴에 ★ 글자가 없을 수 있다)
local STAR = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1"
local FAINT = 0.35

local saved = {}  -- MiniAtlasLootCompactCharDB.favorites
local ghosts = {} -- 즐겨찾기 탭에서 방금 해제한 것: 탭을 떠날 때까지 흐리게 남고, 다시 누르면 되살아난다
local panel       -- 카드 화면 (Build)
-- 이 탭의 필터: 던전 화면과 같은 칸 + 출처. 따로 고르고 캐릭터별로 저장한다
-- MiniAtlasLootCompactCharDB.favFilter = { off = { [칸]=true }, src = { [출처]=true (꺼짐) }, open = 판 열림 }
local filter = { off = {}, src = {} }
local closed = {} -- 접은 카드 [카드 열쇠] = true (MiniAtlasLootCompactCharDB.favClosed)
local SOURCES = { "dungeons", "raids", "crafting", "factions", "pvp", "collections" }
local IS_SOURCE = {}
for _, k in ipairs(SOURCES) do IS_SOURCE[k] = true end

local function say(text) print("|cffffd100Mini AtlasLoot Compact|r "..text) end
local function num(v, default) return type(v) == "number" and v or default end

-- ---------------------------------------------------------------------------
-- 저장
-- ---------------------------------------------------------------------------
function Fav.Init()
	if type(MiniAtlasLootCompactCharDB) ~= "table" then MiniAtlasLootCompactCharDB = {} end
	local db = MiniAtlasLootCompactCharDB
	if type(db.favorites) ~= "table" then db.favorites = {} end
	saved, ghosts = db.favorites, {}
	if type(db.favFilter) ~= "table" then db.favFilter = {} end
	filter = Filter.Clean(db.favFilter)
	if type(filter.src) ~= "table" then filter.src = {} end
	for k in pairs(filter.src) do if not IS_SOURCE[k] then filter.src[k] = nil end end
	if type(db.favClosed) ~= "table" then db.favClosed = {} end
	closed = db.favClosed
	for id, f in pairs(saved) do -- 깨진 저장값은 버린다
		if type(id) ~= "number" or type(f) ~= "table" or type(f.tab) ~= "string"
			or type(f.key) ~= "string" or type(f.place) ~= "string" then
			saved[id] = nil
		end
	end
end

function Fav.Has(itemID) return itemID ~= nil and saved[itemID] ~= nil end
function Fav.Count()
	local n = 0
	for _ in pairs(saved) do n = n + 1 end
	return n
end

-- 저장한 보스를 지금 목록에서 찾기: 번호와 영어 이름이 둘 다 맞으면 그 줄 → npcID → 영어 이름 (원본 업데이트로 번호가 밀려도)
local function npcOf(b) return type(b.npcID) == "table" and b.npcID[1] or b.npcID end
function Fav.FindBoss(list, f)
	for _, b in ipairs(list) do if not b.header and b.index == f.boss and b.en == f.bossEn then return b end end
	for _, b in ipairs(list) do if not b.header and f.npcID and npcOf(b) == f.npcID then return b end end
	for _, b in ipairs(list) do if not b.header and f.bossEn and b.en == f.bossEn then return b end end
end

local function setPlace(f, contents)
	local raid
	for i, d in ipairs(contents) do
		if d.header then raid = d.en == "Raids" or nil
		elseif d.key == f.key then
			f.place, f.placeOrder, f.raid = d.kr, i, raid
			return true
		end
	end
end
local function setBoss(f, list, b)
	f.boss, f.bossEn, f.bossName, f.npcID = b.index, b.en, b.kr, npcOf(b)
	for i, x in ipairs(list) do if x == b then f.bossOrder = i end end
end

-- 같은 던전의 보스 둘 이상이 주는 아이템인가. 보스가 있는 탭에서만, 일반몹 · 덧붙인 줄은 세지 않는다
local function manyBosses(key, bosses, itemID)
	if not Data.tab.numbered then return nil end
	local function drops(b)
		local diffs = Data:GetDifficulties(key, b.index)
		if #diffs == 0 then diffs = { {} } end
		for _, df in ipairs(diffs) do
			for _, e in ipairs(Data:BuildItemList(key, b.index, b.npcID, df.id) or {}) do
				if e.itemID == itemID and not e.spellID and not e.tail and not e.lead then return true end
			end
		end
	end
	local n = 0
	for _, b in ipairs(bosses) do
		if not b.header and not b.extra and not b.added and drops(b) then
			n = n + 1
			if n > 1 then return true end
		end
	end
end

-- 여러 보스가 공용으로 떨구는 도안(과 그 도안으로 만드는 아이템). 던전 탭에서 등록한 것만: 던전 수, "던전, ...", 숙련도 단계
local function commonOf(id, f)
	if f.tab == "dungeons" and ns.RecipeCommon then return ns.RecipeCommon(id) end
end
-- 들어갈 카드. 던전 둘 이상의 공용 도안은 던전 카드가 아니라 "던전 공용 도안" 카드 하나로
local COMMON = "common"
local function cardOf(id, f)
	local n = commonOf(id, f)
	return n and n > 1 and COMMON or f.tab..":"..f.key
end

-- 등록/해제. place = { tab=, key=, boss=, diff= } (지금 탭의 칸), 등록했으면 true
function Fav.Toggle(itemID, place, rate)
	if saved[itemID] then
		if panel and panel.active then ghosts[itemID] = saved[itemID] end
		saved[itemID] = nil
		return false
	end
	if ghosts[itemID] then
		saved[itemID], ghosts[itemID] = ghosts[itemID], nil
		return true
	end
	if not (place and place.key and place.boss) then return nil end
	local f = { tab = place.tab, key = place.key, place = place.key, boss = place.boss, diff = place.diff, rate = rate }
	setPlace(f, Data:BuildContentList())
	local bosses = Data:BuildBossList(place.key)
	for _, b in ipairs(bosses) do if not b.header and b.index == place.boss then setBoss(f, bosses, b) break end end
	f.many = manyBosses(place.key, bosses, itemID)
	saved[itemID] = f
	closed[cardOf(itemID, f)] = nil -- 접어 둔 카드에 새로 넣으면 펼친다 (안 들어간 것처럼 보이지 않게)
	return true
end

-- 탭의 목록을 채울 때: 그 탭 즐겨찾기의 이름 · 순서 · 보스 번호를 지금 원본에 맞춘다. 사라진 칸은 저장해 둔 이름 그대로
function Fav.Sync(tabKey, contents)
	local lists = {}
	for _, f in pairs(saved) do
		if f.tab == tabKey and setPlace(f, contents) then
			lists[f.key] = lists[f.key] or Data:BuildBossList(f.key)
			local b = Fav.FindBoss(lists[f.key], f)
			if b then setBoss(f, lists[f.key], b) end
		end
	end
end

-- ---------------------------------------------------------------------------
-- 다른 탭의 아이템 줄: 별, Alt+클릭
-- ---------------------------------------------------------------------------
-- 등록할 수 있는 아이템. 제작 주문이면 만들어지는 아이템, 세트 줄 · 머리글은 없음
local function itemOf(d)
	if d and not d.header and not d.spacer and not d.setID then return d.itemID end
end

function Fav.Click(row, d)
	local id = itemOf(d)
	if not id then say(L.FAV_NO_ITEM) return end
	Fav.Toggle(id, ns.ItemPlace(row), not d.spellID and d.dropRate or nil)
	ns.RefreshItems()
end

-- 아이콘 보기: 아이콘 모서리의 별 (표시만)
local function markCell(cell, on)
	if not cell.favStar then
		if not on then return end
		cell.favStar = cell:CreateTexture(nil, "OVERLAY", nil, 7)
		cell.favStar:SetTexture(STAR)
		cell.favStar:SetSize(14, 14)
		cell.favStar:SetPoint("TOPLEFT", cell.iconBorder, "TOPLEFT", -3, 3)
	end
	if on then cell.favStar:Show() else cell.favStar:Hide() end
end

-- 목록 보기: 줄 끝의 별 버튼. 버튼은 늘 떠 있고 그림만 투명하게 한다
-- (마우스를 올릴 때 버튼을 띄우면 줄의 OnLeave 와 서로 번갈아 불려 깜빡인다)
local function starAlpha(row, over)
	row.favButton.star:SetAlpha(Fav.Has(itemOf(row.data)) and 1 or over and FAINT or 0)
end
local function starTip(row)
	GameTooltip:SetOwner(row.favButton, "ANCHOR_RIGHT")
	GameTooltip:AddLine(Fav.Has(itemOf(row.data)) and L.FAV_REMOVE or L.FAV_ADD, 1, 1, 1)
	GameTooltip:Show()
end
local function buildStar(row)
	local b = CreateFrame("Button", nil, row)
	b:SetSize(16, 16)
	b:SetPoint("RIGHT", -2, 0)
	b.star = b:CreateTexture(nil, "OVERLAY")
	b.star:SetTexture(STAR)
	b.star:SetSize(12, 12)
	b.star:SetPoint("CENTER")
	row.favButton = b
	b:SetScript("OnClick", function() if row.data then Fav.Click(row, row.data) starAlpha(row, true) end end)
	b:SetScript("OnEnter", function()
		row.hl:Show()
		starAlpha(row, true)
		starTip(row)
	end)
	b:SetScript("OnLeave", function() row.hl:Hide() starAlpha(row, false) GameTooltip:Hide() end)
	row:HookScript("OnEnter", function() starAlpha(row, true) end)
	row:HookScript("OnLeave", function() starAlpha(row, false) end)
end

function Fav.Mark(row, d)
	local id = itemOf(d)
	if row.isCell then markCell(row, Fav.Has(id)) return end
	if not row.favButton then buildStar(row) end
	if not id then row.favButton:Hide() return end
	-- 별 위에서 누르거나 휠로 내용이 바뀌면 툴팁도 지금 상태로
	if GameTooltip.IsOwned and GameTooltip:IsOwned(row.favButton) then row.data = d starTip(row) end
	row.favButton:Show()
	row.favButton.star:SetAlpha(Fav.Has(id) and 1 or row:IsMouseOver() and FAINT or 0)
end

-- ---------------------------------------------------------------------------
-- 카드: 칸(던전 등) 하나 = 카드 하나
-- ---------------------------------------------------------------------------
local PAD, GAP, CARD_MIN = 12, 8, 320
local GUTTER = 10 -- 스크롤바 자리
local HEAD_H, BOSS_H, FOOT_H = 26, 20, 6
local ROW_ICON, ROW_LIST = 34, 18 -- 아이템 한 줄 높이: 아이콘 보기 (두 줄 글자) / 목록 보기 (한 줄)
-- 보기는 던전 화면과 따로 기억한다 (MiniAtlasLootCompactDB.favView = "icon" | "list")
local function listView() return MiniAtlasLootCompactDB ~= nil and MiniAtlasLootCompactDB.favView == "list" end
local function rowH() return listView() and ROW_LIST or ROW_ICON end

-- 필터 (화면 문구와 버튼은 아래 Build)
local function sourceOf(f) return f.tab == "dungeons" and f.raid and "raids" or f.tab end
local function pass(id, f)
	return not filter.src[sourceOf(f)] and Filter.With(filter, Filter.Pass, { itemID = id })
end
function Fav.FilterActive() return next(filter.src) ~= nil or next(filter.off) ~= nil end
function Fav.FilterIsOn(key)
	if IS_SOURCE[key] then return not filter.src[key] end
	return Filter.With(filter, Filter.IsOn, key)
end
function Fav.FilterSet(key, on)
	if IS_SOURCE[key] then filter.src[key] = (not on) and true or nil else Filter.With(filter, Filter.Set, key, on) end
	Fav.Refresh()
end
function Fav.FilterAll(on)
	for _, k in ipairs(SOURCES) do filter.src[k] = (not on) and true or nil end
	Filter.With(filter, Filter.SetAll, on)
	Fav.Refresh()
end
function Fav.FilterMyClass() -- 출처는 그대로
	Filter.With(filter, Filter.SetClass, UnitClass and select(2, UnitClass("player")))
	Fav.Refresh()
end

-- 탭 순서 → 목록 순서. 카드 안은 보스 순서 → 이름, 여러 보스가 주는 것은 맨 아래. 둘째 반환값 = 필터로 숨긴 수
-- 공용 도안은 보스 대신 "던전 공용 도안": 한 던전 것이면 그 카드 맨 아래 소제목으로, 여러 던전 것이면 따로 카드 (소제목 = 나오는 던전들)
-- card.lines = 보스 소제목 { header=true, text=, f= } 과 아이템
function Fav.Cards()
	local hidden = 0
	local tabOrder = {}
	for i, t in ipairs(Data.TABS) do tabOrder[t.key] = i end
	local cards, byKey = {}, {}
	local function add(id, f, ghost)
		if not pass(id, f) then
			if not ghost then hidden = hidden + 1 end
			return
		end
		local zones, places, tier = commonOf(id, f)
		local k = cardOf(id, f)
		local c = byKey[k]
		if not c then
			c = { tab = f.tab, key = f.key, place = f.place, items = {}, f = f,
				tabOrder = tabOrder[f.tab] or 99, order = num(f.placeOrder, 9999) }
			if k == COMMON then c.common, c.place, c.order = true, L.DUNGEON_RECIPES, 10000 end
			c.id = k
			byKey[k] = c
			cards[#cards + 1] = c
		end
		local name = GetItemInfo(id)
		local x = { itemID = id, f = f, ghost = ghost, name = name or "", order = num(f.bossOrder, 9999), boss = f.bossName or "" }
		if zones then
			x.common = true
			if c.common then x.order, x.boss = tier, places else x.order, x.boss = 10001, L.DUNGEON_RECIPES end
		elseif f.many then
			x.common, x.order, x.boss = true, 10000, L.FAV_MANY
		end
		c.items[#c.items + 1] = x
	end
	for id, f in pairs(saved) do add(id, f) end
	for id, f in pairs(ghosts) do add(id, f, true) end
	table.sort(cards, function(a, b)
		if a.tabOrder ~= b.tabOrder then return a.tabOrder < b.tabOrder end
		if a.order ~= b.order then return a.order < b.order end
		if a.tab ~= b.tab then return a.tab < b.tab end
		return a.key < b.key
	end)
	for _, c in ipairs(cards) do
		table.sort(c.items, function(a, b)
			if a.order ~= b.order then return a.order < b.order end
			if a.boss ~= b.boss then return a.boss < b.boss end
			if a.name ~= b.name then return a.name < b.name end
			return a.itemID < b.itemID
		end)
		c.lines, c.height, c.closed = {}, HEAD_H + FOOT_H, closed[c.id] == true
		local last
		for _, x in ipairs(c.closed and {} or c.items) do
			-- 보스가 바뀌면 소제목. 카드 제목과 같은 이름이면 넣지 않는다
			if x.boss ~= last then
				last = x.boss
				if x.boss ~= "" and x.boss ~= c.place then
					c.lines[#c.lines + 1] = { header = true, text = x.boss, f = not x.common and x.f or nil }
					c.height = c.height + BOSS_H
				end
			end
			c.lines[#c.lines + 1] = x
			c.height = c.height + rowH()
		end
	end
	return cards, hidden
end

-- 창 너비 → 열 수 (2 ~ 4, 카드 하나 320 이상)
function Fav.Columns(w) return max(2, min(4, floor((w - PAD * 2 - GUTTER + GAP) / (CARD_MIN + GAP)))) end

-- 카드 자리: 순서대로 지금 가장 짧은 열에. { {col=, y=, h=}, ... }, 전체 높이
function Fav.Arrange(cards, n)
	local bottom, out = {}, {}
	for i = 1, n do bottom[i] = 0 end
	for i, c in ipairs(cards) do
		local col = 1
		for k = 2, n do if bottom[k] < bottom[col] then col = k end end
		out[i] = { col = col, y = bottom[col], h = c.height }
		bottom[col] = bottom[col] + c.height + GAP
	end
	return out, max(0, max(unpack(bottom)) - GAP)
end

-- 등록한 곳으로. withBoss 면 그 보스 · 난이도까지, 아니면 그 칸
function Fav.Open(f, withBoss)
	local function gone()
		say(format(L.FAV_GONE, f.place))
		if not (panel and panel.active) then ns.SelectTab("favorites") end
	end
	if not Data.TAB_BY_KEY[f.tab] then gone() return end
	ns.SelectTab(f.tab, function()
		for _, d in ipairs(Data:BuildContentList()) do
			if d.key == f.key and not d.header then
				local b = withBoss and Fav.FindBoss(Data:BuildBossList(f.key), f)
				ns.GoTo({ key = f.key, boss = b and b.index or nil, diff = b and f.diff or nil })
				return
			end
		end
		gone()
	end)
end

-- ---------------------------------------------------------------------------
-- 카드 화면
-- ---------------------------------------------------------------------------
local cardPool, rowPool, bossPool = {}, {}, {}
local filterToggles = {}

local function buildRow(parent)
	local row = CreateFrame("Button", nil, parent)
	row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	UI.RowBase(row)
	row.iconBorder = UI.Solid(row, "ARTWORK", { 0.3, 0.3, 0.3, 1 })
	row.icon = row:CreateTexture(nil, "OVERLAY")
	row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	row.name = UI.Text(row, 12, C.text)
	row.sub = UI.Text(row, 10, C.sub)
	row.OnEnterExtra = function(self)
		if not self.fav then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetItemByID(self.fav.itemID)
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(L.HELP_ITEM)
		GameTooltip:AddLine(L.HELP_FAV)
		GameTooltip:Show()
	end
	row:SetScript("OnClick", function(self, button)
		local x = self.fav
		if not x or button == "RightButton" then return end
		if IsAltKeyDown and IsAltKeyDown() then
			Fav.Toggle(x.itemID)
			Fav.Refresh()
		elseif (IsShiftKeyDown and IsShiftKeyDown()) or (IsControlKeyDown and IsControlKeyDown()) then
			local _, link = GetItemInfo(x.itemID)
			if link and HandleModifiedItemClick then HandleModifiedItemClick(link) end
		end -- 그냥 누르면 아무 일 없음: 이동은 보스 소제목으로
	end)
	return row
end

-- 줄 모양: 아이콘 보기 = 큰 아이콘 + 두 줄, 목록 보기 = 작은 아이콘, 이름 ... 부위 · 종류  드랍 (던전 화면의 두 보기와 같다)
local function layoutRow(row)
	local list = listView()
	if row.listView == list then return end
	row.listView = list
	row:SetHeight(rowH())
	for _, r in ipairs({ row.icon, row.iconBorder, row.name, row.sub }) do r:ClearAllPoints() end
	if list then
		row.iconBorder:Hide()
		row.icon:SetSize(14, 14)
		row.icon:SetPoint("LEFT", 4, 0)
		row.sub:SetJustifyH("RIGHT")
		row.sub:SetPoint("RIGHT", -4, 0)
		row.sub:SetWidth(140)
		row.name:SetPoint("LEFT", 24, 0)
		row.name:SetPoint("RIGHT", row.sub, "LEFT", -6, 0)
	else
		row.iconBorder:Show()
		row.iconBorder:SetSize(28, 28)
		row.iconBorder:SetPoint("LEFT", 3, 0)
		row.icon:SetSize(26, 26)
		row.icon:SetPoint("CENTER", row.iconBorder, "CENTER")
		row.sub:SetJustifyH("LEFT")
		row.sub:SetWidth(0)
		row.sub:SetPoint("BOTTOMLEFT", 36, 4)
		row.sub:SetPoint("RIGHT", -4, 0)
		row.name:SetPoint("TOPLEFT", 36, -4)
		row.name:SetPoint("RIGHT", -4, 0)
	end
end

local function fillRow(row, x)
	layoutRow(row)
	row.fav = x
	-- 아랫줄은 던전 화면과 같은 "부위 · 종류  드랍". piece: 토큰의 [+] 표시 없이 이름만. 여러 보스 · 공용이면 드랍률 없이
	row.data = { itemID = x.itemID, piece = true, dropRate = not x.common and x.f.rate or nil }
	ns.FillItem(row, row.data)
	row:SetAlpha(x.ghost and 0.4 or 1)
end

-- 카드 안의 보스 소제목 ("군주 코브란 ▶ ─────"). 누르면 그 보스로. 화살표는 갈 수 있는 소제목에만 (여러 보스 · 공용 도안은 없음)
local ARROW = "Interface\\ChatFrame\\ChatFrameExpandArrow"
local function buildBoss(parent)
	local b = CreateFrame("Button", nil, parent)
	b:SetHeight(BOSS_H)
	b.text = UI.Text(b, 11, C.header)
	b.text:SetPoint("LEFT", 6, 0)
	b.arrow = b:CreateTexture(nil, "OVERLAY")
	b.arrow:SetTexture(ARROW)
	b.arrow:SetSize(14, 14)
	b.arrow:SetPoint("LEFT", b.text, "RIGHT", 2, 0)
	b.line = UI.Solid(b, "ARTWORK", C.line)
	b.line:SetHeight(1)
	b.hl = UI.Solid(b, "BACKGROUND", C.hover, 1)
	b.hl:SetAllPoints()
	b.hl:Hide()
	b:SetScript("OnEnter", function(self)
		if self.info.f then self.hl:Show() end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(self.info.text, 1, 1, 1, true) -- 던전이 많으면 줄에서는 잘린다
		if self.info.f then GameTooltip:AddLine(L.FAV_BOSS_GO) end
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function(self) self.hl:Hide() GameTooltip:Hide() end)
	b:SetScript("OnClick", function(self) if self.info.f then Fav.Open(self.info.f, true) end end)
	return b
end

local function buildCard(parent)
	local card = UI.Inset(parent)
	local head = CreateFrame("Button", nil, card)
	head:SetPoint("TOPLEFT", 4, -3)
	head:SetPoint("TOPRIGHT", -4, -3)
	head:SetHeight(HEAD_H - 4)
	head.text = UI.Text(head, 13, C.gold)
	head.text:SetPoint("LEFT", 6, 0)
	head.text:SetPoint("RIGHT", -6, 0)
	head.hl = UI.Solid(head, "BACKGROUND", C.hover, 1)
	head.hl:SetAllPoints()
	head.hl:Hide()
	head:SetScript("OnEnter", function(self)
		self.hl:Show()
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(card.info.place, 1, 1, 1)
		GameTooltip:AddLine(L.FAV_FOLD)
		if not card.info.common then GameTooltip:AddLine(L.FAV_CARD_GO) end
		GameTooltip:Show()
	end)
	head:SetScript("OnLeave", function(self) self.hl:Hide() GameTooltip:Hide() end)
	head:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	head:SetScript("OnClick", function(_, button)
		local c = card.info
		if button == "RightButton" then
			if not c.common then Fav.Open(c.f, false) end
			return
		end
		closed[c.id] = not closed[c.id] or nil
		Fav.Refresh()
	end)
	card.head = head
	return card
end

-- 창에 붙이기 (Core 의 BuildFrame). top = 칸이 시작하는 높이
function Fav.Build(frame, top)
	panel = CreateFrame("Frame", nil, frame)
	panel:SetPoint("TOPLEFT", PAD, -top)
	panel:SetPoint("BOTTOMRIGHT", -PAD, PAD)
	panel:EnableMouseWheel(true)
	panel.frame = frame
	frame.favorites = panel

	local scroll = CreateFrame("ScrollFrame", nil, panel)
	scroll:SetPoint("TOPLEFT")
	scroll:SetPoint("BOTTOMRIGHT", -GUTTER, 0)
	-- 둘째 줄 오른쪽 (다른 탭의 아이템 검색 자리): [필터] [아이콘] [목록], 전리품 칸과 같은 순서
	panel.viewButtons = {}
	local anchor
	for _, v in ipairs({ { "list", L.VIEW_LIST }, { "icon", L.VIEW_ICON } }) do
		local b = UI.Button(panel, 46, 18, v[2], 11)
		b.favView = v[1]
		if anchor then b:SetPoint("RIGHT", anchor, "LEFT", -4, 0) else b:SetPoint("RIGHT", frame.itemBox, "RIGHT", 0, 0) end
		b:SetScript("OnClick", function(self) Fav.SetView(self.favView) end)
		panel.viewButtons[#panel.viewButtons + 1] = b
		anchor = b
	end
	-- 필터 판은 카드 위에 (카드를 밀어낸다)
	local fb = UI.Button(panel, 56, 18, L.FILTER, 11)
	fb:SetPoint("RIGHT", anchor, "LEFT", -8, 0)
	fb:SetScript("OnClick", function() Fav.ToggleFilter() end)
	panel.filterButton = fb
	local groups = { { key = "source", keys = SOURCES } }
	for _, g in ipairs(Filter.GROUPS) do groups[#groups + 1] = g end
	panel.filterPanel = ns.BuildFilterPanel(panel, { groups = groups, toggles = filterToggles,
		label = function(k) return IS_SOURCE[k] and (L.FAV_SOURCE[k] or L["TAB_"..k:upper()]) or Filter.Label(k) end,
		isOn = Fav.FilterIsOn, set = Fav.FilterSet, all = Fav.FilterAll, class = Fav.FilterMyClass })
	panel.filterPanel:ClearAllPoints()
	panel.filterPanel:SetPoint("TOPLEFT")
	panel.filterPanel:SetPoint("TOPRIGHT")
	local child = CreateFrame("Frame", nil, scroll)
	child:SetSize(1, 1)
	scroll:SetScrollChild(child)
	panel.scroll, panel.child = scroll, child

	local bar = CreateFrame("Slider", nil, panel)
	bar:SetWidth(6)
	bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 4, -2)
	bar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 4, 2)
	bar:SetOrientation("VERTICAL")
	bar:SetMinMaxValues(0, 0)
	bar:SetValueStep(1)
	UI.Solid(bar, "BACKGROUND", { 1, 1, 1, 0.05 }):SetAllPoints()
	local thumb = bar:CreateTexture(nil, "OVERLAY")
	thumb:SetColorTexture(C.gold[1], C.gold[2], C.gold[3], 0.55)
	thumb:SetSize(6, 40)
	bar:SetThumbTexture(thumb)
	bar:SetScript("OnValueChanged", function(_, v)
		if not panel.updating then Fav.ScrollBy(v - Fav.offset) end
	end)
	panel.bar = bar

	panel.empty = UI.Text(panel, 13, C.sub, "CENTER")
	panel.empty:SetPoint("CENTER", scroll, "CENTER")
	panel:SetScript("OnMouseWheel", function(_, delta) Fav.ScrollBy(-delta * ROW_ICON * 2) end)
	scroll:SetScript("OnSizeChanged", function() Fav.ScrollBy(0) end)
	-- 창을 닫으면 흐린 줄은 사라진다
	panel:SetScript("OnHide", function() ghosts = {} end)
	panel:SetScript("OnShow", function() Fav.Refresh() end)
	panel:Hide()
	Fav.ToggleFilter(filter.open == true)
end

function Fav.SetView(mode)
	MiniAtlasLootCompactDB.favView = mode == "list" and "list" or "icon"
	Fav.Refresh()
end

function Fav.ToggleFilter(show)
	local fp, scroll = panel.filterPanel, panel.scroll
	if show == nil then show = not fp:IsShown() end
	filter.open = show and true or false
	if show then fp:Show() else fp:Hide() end
	scroll:ClearAllPoints()
	if show then scroll:SetPoint("TOPLEFT", fp, "BOTTOMLEFT", 0, -6) else scroll:SetPoint("TOPLEFT") end
	scroll:SetPoint("BOTTOMRIGHT", -GUTTER, 0)
	Fav.Refresh()
end

-- 필터 버튼과 칸: 켜져 있으면 숨긴 수
local function updateFilter(hidden)
	local fb, on = panel.filterButton, Fav.FilterActive()
	fb.text:SetText(on and format(L.FILTER_ON, hidden) or L.FILTER)
	local sw = fb.text.GetStringWidth and fb.text:GetStringWidth()
	if sw and sw > 0 then fb:SetWidth(max(56, sw + (fb.bg and 12 or 20))) end
	fb:SetOn(panel.filterPanel:IsShown() or false)
	for _, b in ipairs(filterToggles) do b:SetOn(Fav.FilterIsOn(b.filterKey)) end
end

Fav.offset, Fav.maxOffset, Fav.width = 0, 0, 1040
function Fav.ScrollBy(dy)
	if not panel then return end
	Fav.maxOffset = max(0, (panel.contentH or 0) - (panel.scroll:GetHeight() or 0))
	Fav.offset = max(0, min(Fav.maxOffset, Fav.offset + dy))
	panel.scroll:SetVerticalScroll(Fav.offset)
	panel.updating = true
	panel.bar:SetMinMaxValues(0, Fav.maxOffset)
	panel.bar:SetValue(Fav.offset)
	panel.updating = false
	if Fav.maxOffset > 0 then panel.bar:Show() else panel.bar:Hide() end
end

-- 카드를 다시 그린다 (스크롤 자리는 그대로)
function Fav.Refresh()
	if not (panel and panel.active) then return end
	local cards, hidden = Fav.Cards()
	panel.frame.crumb:SetText(format(L.FAV_TITLE, Fav.Count())
		..(hidden > 0 and "   |cff888888"..format(L.FILTER_HIDDEN, hidden).."|r" or ""))
	updateFilter(hidden)
	for _, b in ipairs(panel.viewButtons) do b:SetOn((b.favView == "list") == listView()) end
	local n = Fav.Columns(Fav.width)
	local inner = Fav.width - PAD * 2 - GUTTER
	local cw = (inner - GAP * (n - 1)) / n
	local pos, height = Fav.Arrange(cards, n)
	local used, bosses = 0, 0
	local function put(w, card, y)
		w:SetParent(card)
		w:SetFrameLevel((card:GetFrameLevel() or 1) + 2)
		w:ClearAllPoints()
		w:SetPoint("TOPLEFT", 4, -y)
		w:SetPoint("RIGHT", card, "RIGHT", -4, 0)
	end
	for i, c in ipairs(cards) do
		local card = cardPool[i]
		if not card then card = buildCard(panel.child) cardPool[i] = card end
		card.info = c
		card.head.text:SetText((c.closed and L.SET_OPEN or L.SET_CLOSE).." "..c.place.."  |cff888888"..#c.items.."|r")
		card:ClearAllPoints()
		card:SetPoint("TOPLEFT", (pos[i].col - 1) * (cw + GAP), -pos[i].y)
		card:SetSize(cw, pos[i].h)
		card:Show()
		local y = HEAD_H
		for _, x in ipairs(c.lines) do
			if x.header then
				bosses = bosses + 1
				local b = bossPool[bosses]
				if not b then b = buildBoss(panel.child) bossPool[bosses] = b end
				b.info = x
				b.text:SetWidth(0)
				b.text:SetText(x.text)
				-- 긴 던전 목록은 카드 안에서 자른다
				if (b.text:GetStringWidth() or 0) > cw - 30 then b.text:SetWidth(cw - 30) end
				b.hl:Hide()
				if x.f then b.arrow:Show() else b.arrow:Hide() end
				b.line:ClearAllPoints()
				b.line:SetPoint("LEFT", b.text, "RIGHT", x.f and 20 or 6, 0)
				b.line:SetPoint("RIGHT", -4, 0)
				put(b, card, y)
				b:Show()
				y = y + BOSS_H
			else
				used = used + 1
				local row = rowPool[used]
				if not row then row = buildRow(panel.child) rowPool[used] = row end
				put(row, card, y)
				fillRow(row, x)
				row:Show()
				-- 스크롤로 가려진 줄도 마우스 아래라고 나오므로, 카드 화면 위에 있을 때만
				if panel.scroll:IsMouseOver() then UI.RefreshHover(row) else row.hl:Hide() end
				y = y + rowH()
			end
		end
	end
	for i = #cards + 1, #cardPool do cardPool[i]:Hide() end
	for i = used + 1, #rowPool do rowPool[i].fav, rowPool[i].data = nil, nil rowPool[i]:Hide() end
	for i = bosses + 1, #bossPool do bossPool[i]:Hide() end
	panel.empty:SetText(hidden > 0 and L.FILTER_EMPTY or L.FAV_EMPTY)
	if #cards == 0 then panel.empty:Show() else panel.empty:Hide() end
	panel.contentH = height
	panel.child:SetSize(max(1, inner), max(1, height))
	Fav.ScrollBy(0)
end

-- 창 너비가 바뀌면 (Core 의 ApplyLayout)
function Fav.Layout(w)
	Fav.width = w
	if panel then panel.filterPanel.Layout(w - PAD * 2) end
	Fav.Refresh()
end

function Fav.Show(on)
	if not panel then return end
	ghosts = {}
	panel.active = on and true or false
	if on then
		panel:Show()
		Fav.Refresh()
	else
		panel:Hide()
	end
end
