-- 즐겨찾기: Alt+클릭(목록 보기는 줄 끝의 별)으로 등록, `즐겨찾기` 탭에서 던전별 카드로 본다.
-- 캐릭터별 저장 MiniAtlasLootCompactCharDB.favorites[아이템 ID] = 등록한 곳. 이름 · 순서 · 드랍률까지 같이 저장해서
-- 이 탭은 원본 모듈을 불러오지 않고, 전투 중에도 바로 열린다. 원본 AtlasLoot 의 즐겨찾기와는 따로다
local _, ns = ...
local UI, Data, L = ns.UI, ns.Data, ns.L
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
	for i, d in ipairs(contents) do
		if d.key == f.key and not d.header then
			f.place, f.placeOrder = d.kr, i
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
local HEAD_H, ROW_H, FOOT_H = 26, 34, 6

-- 탭 순서 → 목록 순서. 카드 안은 보스 순서 → 이름
function Fav.Cards()
	local tabOrder = {}
	for i, t in ipairs(Data.TABS) do tabOrder[t.key] = i end
	local cards, byKey = {}, {}
	local function add(id, f, ghost)
		local k = f.tab..":"..f.key
		local c = byKey[k]
		if not c then
			c = { tab = f.tab, key = f.key, place = f.place, items = {}, f = f,
				tabOrder = tabOrder[f.tab] or 99, order = num(f.placeOrder, 9999) }
			byKey[k] = c
			cards[#cards + 1] = c
		end
		local name = GetItemInfo(id)
		c.items[#c.items + 1] = { itemID = id, f = f, ghost = ghost, name = name or "", order = num(f.bossOrder, 9999) }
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
			if a.name ~= b.name then return a.name < b.name end
			return a.itemID < b.itemID
		end)
	end
	return cards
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
		local h = HEAD_H + #c.items * ROW_H + FOOT_H
		out[i] = { col = col, y = bottom[col], h = h }
		bottom[col] = bottom[col] + h + GAP
	end
	return out, max(0, max(unpack(bottom)) - GAP)
end

-- 아이템 아랫줄: 보스 드랍률 (여러 보스면 드랍률 없이)
function Fav.SubText(f)
	if f.many then return L.FAV_MANY end
	return (f.bossName or "")..(f.rate and ("  |cffffd100"..tostring(f.rate).."%|r") or "")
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
local cardPool, rowPool = {}, {}

local function buildRow(parent)
	local row = CreateFrame("Button", nil, parent)
	row:SetHeight(ROW_H)
	row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	UI.RowBase(row)
	row.iconBorder = UI.Solid(row, "ARTWORK", { 0.3, 0.3, 0.3, 1 })
	row.iconBorder:SetSize(28, 28)
	row.iconBorder:SetPoint("LEFT", 3, 0)
	row.icon = row:CreateTexture(nil, "OVERLAY")
	row.icon:SetSize(26, 26)
	row.icon:SetPoint("CENTER", row.iconBorder, "CENTER")
	row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	row.slot = UI.Text(row, 10, C.sub, "RIGHT")
	row.slot:SetPoint("RIGHT", -6, 0)
	row.slot:SetWidth(60)
	row.name = UI.Text(row, 12, C.text)
	row.name:SetPoint("TOPLEFT", 36, -4)
	row.name:SetPoint("RIGHT", row.slot, "LEFT", -4, 0)
	row.sub = UI.Text(row, 10, C.sub)
	row.sub:SetPoint("BOTTOMLEFT", 36, 4)
	row.sub:SetPoint("RIGHT", row.slot, "LEFT", -4, 0)
	row.OnEnterExtra = function(self)
		if not self.fav then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetItemByID(self.fav.itemID)
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(L.FAV_HELP_GO)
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
		else
			Fav.Open(x.f, true)
		end
	end)
	return row
end

local function fillRow(row, x)
	row.fav = x
	row.data = { itemID = x.itemID, piece = true } -- piece: 토큰의 [+] 표시 없이 이름만
	ns.FillItem(row, row.data)
	row.sub:SetText(Fav.SubText(x.f))
	local _, _, _, _, _, _, _, _, equipLoc = GetItemInfo(x.itemID)
	row.slot:SetText(equipLoc and ns.SLOT[equipLoc] or "")
	row:SetAlpha(x.ghost and 0.4 or 1)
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
		GameTooltip:AddLine(L.GO_TT)
		GameTooltip:Show()
	end)
	head:SetScript("OnLeave", function(self) self.hl:Hide() GameTooltip:Hide() end)
	head:SetScript("OnClick", function() Fav.Open(card.info.f, false) end)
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
	local child = CreateFrame("Frame", nil, scroll)
	child:SetSize(1, 1)
	scroll:SetScrollChild(child)
	panel.scroll, panel.child = scroll, child

	local bar = CreateFrame("Slider", nil, panel)
	bar:SetWidth(6)
	bar:SetPoint("TOPRIGHT", 0, -2)
	bar:SetPoint("BOTTOMRIGHT", 0, 2)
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
	panel.empty:SetPoint("CENTER")
	panel.empty:SetText(L.FAV_EMPTY)
	panel:SetScript("OnMouseWheel", function(_, delta) Fav.ScrollBy(-delta * ROW_H * 2) end)
	panel:SetScript("OnSizeChanged", function() Fav.ScrollBy(0) end)
	-- 창을 닫으면 흐린 줄은 사라진다
	panel:SetScript("OnHide", function() ghosts = {} end)
	panel:SetScript("OnShow", function() Fav.Refresh() end)
	panel:Hide()
end

Fav.offset, Fav.maxOffset, Fav.width = 0, 0, 1040
function Fav.ScrollBy(dy)
	if not panel then return end
	Fav.maxOffset = max(0, (panel.contentH or 0) - (panel:GetHeight() or 0))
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
	panel.frame.crumb:SetText(format(L.FAV_TITLE, Fav.Count()))
	local cards = Fav.Cards()
	local n = Fav.Columns(Fav.width)
	local inner = Fav.width - PAD * 2 - GUTTER
	local cw = (inner - GAP * (n - 1)) / n
	local pos, height = Fav.Arrange(cards, n)
	local used = 0
	for i, c in ipairs(cards) do
		local card = cardPool[i]
		if not card then card = buildCard(panel.child) cardPool[i] = card end
		card.info = c
		card.head.text:SetText(c.place)
		card:ClearAllPoints()
		card:SetPoint("TOPLEFT", (pos[i].col - 1) * (cw + GAP), -pos[i].y)
		card:SetSize(cw, pos[i].h)
		card:Show()
		for k, x in ipairs(c.items) do
			used = used + 1
			local row = rowPool[used]
			if not row then row = buildRow(panel.child) rowPool[used] = row end
			row:SetParent(card)
			row:SetFrameLevel((card:GetFrameLevel() or 1) + 2)
			row:ClearAllPoints()
			row:SetPoint("TOPLEFT", 4, -(HEAD_H + (k - 1) * ROW_H))
			row:SetPoint("RIGHT", card, "RIGHT", -4, 0)
			fillRow(row, x)
			row:Show()
			-- 스크롤로 가려진 줄도 마우스 아래라고 나오므로, 카드 화면 위에 있을 때만
			if panel.scroll:IsMouseOver() then UI.RefreshHover(row) else row.hl:Hide() end
		end
	end
	for i = #cards + 1, #cardPool do cardPool[i]:Hide() end
	for i = used + 1, #rowPool do rowPool[i].fav, rowPool[i].data = nil, nil rowPool[i]:Hide() end
	if #cards == 0 then panel.empty:Show() else panel.empty:Hide() end
	panel.contentH = height
	panel.child:SetSize(max(1, inner), max(1, height))
	Fav.ScrollBy(0)
end

-- 창 너비가 바뀌면 (Core 의 ApplyLayout)
function Fav.Layout(w)
	Fav.width = w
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
