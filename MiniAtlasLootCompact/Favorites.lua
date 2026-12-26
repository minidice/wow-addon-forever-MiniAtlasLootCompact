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
local faint = {}  -- 여러 옵션 중 하나만 방금 뺀 것 [아이템] = { [열쇠]=true }: ghosts 처럼 흐리게 남는다
local panel       -- 카드 화면 (Build)
-- 다른 내 캐릭터: 캐릭터별 저장값은 그 캐릭터로만 읽을 수 있어서 계정 공용에도 같이 둔다.
-- MiniAtlasLootCompactDB.favChars["주이름 보조이름-서버"] = { name=, realm=, class=, favorites= }. 내 것은 saved 와 같은 표라 늘 같다
local chars = {}
local me          -- 내 열쇠
local view        -- 보고 있는 캐릭터: nil = 나, 열쇠 = 그 캐릭터 (보기만), ALL_CHARS = 모두. 탭을 열 때마다 나부터
local ALL_CHARS = "*"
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
	saved, ghosts, faint = db.favorites, {}, {}
	if type(db.favFilter) ~= "table" then db.favFilter = {} end
	filter = Filter.Clean(db.favFilter)
	if type(filter.src) ~= "table" then filter.src = {} end
	for k in pairs(filter.src) do if not IS_SOURCE[k] then filter.src[k] = nil end end
	if type(db.favClosed) ~= "table" then db.favClosed = {} end
	closed = db.favClosed
	Fav.CleanList(saved)
	Fav.InitChars()
end
function Fav.CleanList(list) -- 깨진 저장값은 버린다
	for id, f in pairs(list) do
		if type(id) ~= "number" or type(f) ~= "table" or type(f.tab) ~= "string"
			or type(f.key) ~= "string" or type(f.place) ~= "string" then
			list[id] = nil
		else
			f.opts = ns.RandomPick.Clean(f.opts, id)
		end
	end
end

-- 내 즐겨찾기를 계정 공용에 올리고, 다른 캐릭터의 저장값을 읽는다
function Fav.InitChars()
	view, me, chars = nil, nil, {}
	local db = MiniAtlasLootCompactDB
	if type(db) ~= "table" then return end
	if type(db.favChars) ~= "table" then db.favChars = {} end
	chars = db.favChars
	for k, c in pairs(chars) do
		if type(k) ~= "string" or type(c) ~= "table" or type(c.name) ~= "string" or type(c.favorites) ~= "table" then
			chars[k] = nil
		else
			Fav.CleanList(c.favorites)
		end
	end
	-- Forever 는 이름이 둘: 주이름, 보조이름 ("마도사", "의문"). 주이름은 다른 캐릭터와 같을 수 있어 둘 다 쓴다
	local get = _G.UnitNameUnmodified or UnitName
	local name, last
	if get then name, last = get("player") end
	local realm = GetRealmName and GetRealmName() or ""
	if type(name) ~= "string" or name == "" or name == _G.UNKNOWNOBJECT then return end
	if type(last) == "string" and last ~= "" then
		name = name.." "..last
		-- 주이름만으로 저장하던 때의 것은 누구 것인지 알 수 없어 버린다 (그 캐릭터로 접속하면 다시 생긴다)
		for k, c in pairs(chars) do if not c.name:find(" ", 1, true) then chars[k] = nil end end
	end
	me = name.."-"..realm
	chars[me] = { name = name, realm = realm, class = UnitClass and select(2, UnitClass("player")) or nil, favorites = saved }
end

function Fav.Has(itemID) return itemID ~= nil and saved[itemID] ~= nil end
function Fav.Count()
	return Fav.CountOf(saved)
end
function Fav.CountOf(list)
	local n = 0
	for _, f in pairs(list) do -- 고른 옵션마다 한 줄
		if f.opts then for _ in pairs(f.opts) do n = n + 1 end else n = n + 1 end
	end
	return n
end

-- 고른 무작위 옵션 { [열쇠]=true }, 없으면 nil = 아무 옵션이나 (고르는 판은 맨 아래 RandomPick)
function Fav.Options(itemID) return saved[itemID] and saved[itemID].opts end
function Fav.SetOption(itemID, key, on)
	local f = saved[itemID]
	if not f then return end
	f.opts = f.opts or {}
	f.opts[key] = on and true or nil
	if faint[itemID] then faint[itemID][key] = nil end
	if not next(f.opts) then f.opts = nil end
	Fav.Refresh()
end
function Fav.ClearOptions(itemID)
	if saved[itemID] then saved[itemID].opts = nil end
	faint[itemID] = nil
	Fav.Refresh()
end
-- 즐겨찾기 탭의 옵션 줄 하나를 빼거나 되살린다. 마지막 하나를 빼면 아이템도 빠진다
function Fav.ToggleOption(itemID, key)
	local f = saved[itemID]
	local function mark(k, on)
		faint[itemID] = faint[itemID] or {}
		faint[itemID][k] = on
	end
	if f and f.opts and f.opts[key] then
		local n = 0
		for _ in pairs(f.opts) do n = n + 1 end
		if n == 1 then Fav.Toggle(itemID) return end
		f.opts[key] = nil
		mark(key, true)
	elseif f then
		f.opts = f.opts or {}
		f.opts[key] = true
		mark(key, nil)
	elseif ghosts[itemID] then
		local old = ghosts[itemID].opts or {}
		Fav.Toggle(itemID)
		saved[itemID].opts = { [key] = true }
		for k in pairs(old) do mark(k, true) end
		mark(key, nil)
	end
end

-- 다른 캐릭터의 줄을 내 즐겨찾기로 (고른 옵션이 있으면 그 옵션만 더한다). 이미 있으면 false
function Fav.HaveRow(itemID, opt)
	local f = saved[itemID]
	return f ~= nil and (opt == nil or f.opts ~= nil and f.opts[opt] == true)
end
function Fav.Copy(itemID, from, opt)
	if Fav.HaveRow(itemID, opt) then return false end
	local f = saved[itemID]
	if not f then
		f = {}
		for k, v in pairs(from) do if k ~= "opts" then f[k] = v end end
		saved[itemID] = f
	end
	if opt then f.opts = f.opts or {} f.opts[opt] = true end
	return true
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
local function manyBosses(Data, key, bosses, itemID)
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

-- 등록/해제. place = { tab=, key=, boss=, diff= } (전체 검색이면 다른 탭의 칸일 수 있다), 등록했으면 true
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
	local D = Data.For(place.tab)
	setPlace(f, D:BuildContentList())
	local bosses = D:BuildBossList(place.key)
	for _, b in ipairs(bosses) do if not b.header and b.index == place.boss then setBoss(f, bosses, b) break end end
	f.many = manyBosses(D, place.key, bosses, itemID)
	saved[itemID] = f
	closed[cardOf(itemID, f)] = nil -- 접어 둔 카드에 새로 넣으면 펼친다 (안 들어간 것처럼 보이지 않게)
	return true
end

-- 탭의 목록을 채울 때: 그 탭 즐겨찾기의 이름 · 순서 · 보스 번호를 지금 원본에 맞춘다. 사라진 칸은 저장해 둔 이름 그대로
function Fav.Sync(tabKey, contents)
	-- 다른 캐릭터의 목록도: 게임 언어를 바꾸면 저장해 둔 이름이 다른 언어(영어 글꼴에서는 네모)로 남는다
	local lists = {}
	local function sync(favorites)
		for _, f in pairs(favorites) do
			if f.tab == tabKey and setPlace(f, contents) then
				lists[f.key] = lists[f.key] or Data:BuildBossList(f.key)
				local b = Fav.FindBoss(lists[f.key], f)
				if b then setBoss(f, lists[f.key], b) end
			end
		end
	end
	sync(saved)
	for k, c in pairs(chars) do if k ~= me then sync(c.favorites) end end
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
	local added = Fav.Toggle(id, ns.ItemPlace(row), not d.spellID and d.dropRate or nil)
	ns.RefreshItems()
	if added then ns.RandomPick.Open(row, id) end -- 무작위 옵션 아이템만 열린다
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
local INNER = 0    -- 게임 창 모양: 화면 전체가 움푹한 칸이라 카드를 안쪽으로 띄운다 (Build)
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
	local rows = {} -- 모든 캐릭터: 같은 줄은 하나로 모으고 owners 에 캐릭터를 더한다
	local function add(id, f, ghost, opt, order, who)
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
		local x = { itemID = id, f = f, ghost = ghost, name = name or "", opt = opt, optOrder = order or 0, order = num(f.bossOrder, 9999), boss = f.bossName or "" }
		if zones then
			x.common = true
			if c.common then x.order, x.boss = tier, places else x.order, x.boss = 10001, L.DUNGEON_RECIPES end
		elseif f.many then
			x.common, x.order, x.boss = true, 10000, L.FAV_MANY
		end
		x.mine = view == nil or who == me
		if view == ALL_CHARS then
			local rk = k.."|"..id.."|"..(opt or "").."|"..x.order.."|"..x.boss
			local same = rows[rk]
			if not same then rows[rk], x.owners = x, {} same = x else
				same.mine = same.mine or x.mine
				same.ghost = same.ghost and ghost
			end
			if not ghost then same.owners[#same.owners + 1] = who end
			if same ~= x then return end
		end
		if view then x.have = Fav.HaveRow(id, opt) end
		c.items[#c.items + 1] = x
	end
	-- 고른 무작위 옵션마다 한 줄 (방금 뺀 옵션은 흐리게). 고른 것이 없으면 아이템 한 줄
	local function addAll(id, f, ghost, who)
		local off, any = who == me and faint[id] or {}, false
		for i, k in ipairs(ns.RandomPick.ALL) do
			local on = f.opts and f.opts[k]
			if on or off[k] then
				any = any or on
				add(id, f, ghost or not on, k, i, who)
			end
		end
		if not any then add(id, f, ghost, nil, nil, who) end
	end
	if view == nil or view == ALL_CHARS then -- 내 것이 먼저
		for id, f in pairs(saved) do addAll(id, f, nil, me) end
		for id, f in pairs(ghosts) do addAll(id, f, true, me) end
	end
	if view then
		for _, k in ipairs(Fav.Chars()) do
			if k ~= me and (view == k or view == ALL_CHARS) then
				for id, f in pairs(chars[k].favorites) do addAll(id, f, nil, k) end
			end
		end
	end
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
			if a.itemID ~= b.itemID then return a.itemID < b.itemID end
			return a.optOrder < b.optOrder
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
function Fav.Columns(w) return max(2, min(4, floor((w - PAD * 2 - GUTTER - INNER * 2 + GAP) / (CARD_MIN + GAP)))) end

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
	row.owner = UI.Text(row, 10, C.sub, "RIGHT") -- 모든 캐릭터: 누구 것인지
	row.have = row:CreateTexture(nil, "OVERLAY", nil, 7) -- 다른 캐릭터를 볼 때: 내 즐겨찾기에도 있음
	row.have:SetTexture(STAR)
	row.have:SetSize(12, 12)
	row.have:SetPoint("TOPLEFT", row.icon, "TOPLEFT", -3, 3)
	row.OnEnterExtra = function(self)
		if not self.fav then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		ns.RandomPick.Tooltip(self.fav.itemID, self.fav.opt)
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(L.HELP_ITEM)
		if self.fav.owners and #self.fav.owners > 0 then
			local names = {}
			for i, k in ipairs(self.fav.owners) do names[i] = Fav.CharName(k) end
			GameTooltip:AddLine(L.FAV_OWNERS_TT..table.concat(names, ", "), 1, 1, 1, true)
		end
		if self.fav.have and not self.fav.mine then GameTooltip:AddLine(L.FAV_HAVE, 1, 0.82, 0) end
		GameTooltip:AddLine(self.fav.mine and L.HELP_FAV or L.FAV_COPY)
		if self.fav.mine and Data.RANDOM_ITEMS[self.fav.itemID] then
			if not self.fav.ghost then GameTooltip:AddLine(L.RANDOM_HELP) end
		end
		GameTooltip:Show()
	end
	row:SetScript("OnClick", function(self, button)
		local x = self.fav
		if not x then return end
		if button == "RightButton" then -- 무작위 옵션 바꾸기 (그 밖의 아이템은 아무 일 없음)
			if x.mine then ns.RandomPick.Open(self, x.itemID) end
			return
		end
		if IsAltKeyDown and IsAltKeyDown() then
			if not x.mine then -- 다른 캐릭터의 줄: 지우지 않고 내 것으로 복사
				local added = Fav.Copy(x.itemID, x.f, x.opt)
				local _, link = GetItemInfo(x.itemID)
				say(format(added and L.FAV_COPIED or L.FAV_HAVE_SAY, link or ("ID "..x.itemID)))
			elseif x.opt then Fav.ToggleOption(x.itemID, x.opt) else Fav.Toggle(x.itemID) end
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
	for _, r in ipairs({ row.icon, row.iconBorder, row.name, row.sub, row.owner }) do r:ClearAllPoints() end
	if list then
		row.iconBorder:Hide()
		row.icon:SetSize(14, 14)
		row.icon:SetPoint("LEFT", 4, 0)
		row.sub:SetJustifyH("RIGHT")
		row.sub:SetPoint("RIGHT", -4, 0)
		row.sub:SetWidth(140)
		row.owner:SetPoint("RIGHT", -4, 0)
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
		row.owner:SetPoint("TOPRIGHT", -4, -5)
		row.name:SetPoint("RIGHT", -4, 0)
	end
end

local function fillRow(row, x)
	layoutRow(row)
	row.fav = x
	-- 아랫줄은 던전 화면과 같은 "부위 · 종류  드랍". piece: 토큰의 [+] 표시 없이 이름만. 여러 보스 · 공용이면 드랍률 없이
	row.data = { itemID = x.itemID, piece = true, dropRate = not x.common and x.f.rate or nil }
	ns.FillItem(row, row.data)
	local name = x.opt and GetItemInfo(x.itemID)
	if name then -- 옵션 줄: 게임처럼 붙인 이름, 아랫줄 앞에 그 옵션의 능력치 (목록 보기는 자리가 좁아 능력치만)
		row.name:SetText(ns.RandomPick.ItemName(name, x.opt))
		local stats = "|cff1eff00"..ns.RandomPick.Stats(x.itemID, x.opt).."|r"
		row.sub:SetText(listView() and stats or stats.."  "..(row.sub:GetText() or ""))
	end
	-- 누구 것인지. 목록 보기는 자리가 좁아 부위 · 드랍 대신 (자세한 것은 툴팁)
	local who = x.owners and x.owners[1]
	local owner = who and Fav.CharName(who) or ""
	if who and #x.owners > 1 then owner = format(L.FAV_OWNERS, owner, #x.owners - 1) end
	row.owner:SetText(owner)
	if listView() then
		if who then row.sub:SetText("") end
	elseif who then row.name:SetPoint("RIGHT", row.owner, "LEFT", -4, 0)
	else row.name:SetPoint("RIGHT", row, "RIGHT", -4, 0) end
	if x.have and not x.mine then row.have:Show() else row.have:Hide() end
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
	-- 단순 모양: 어두운 상자. 게임 창 모양: 다른 탭처럼 화면 전체가 움푹한 칸(panel.back)이라 카드는 얇은 테두리만
	local card = UI.IsNative() and UI.Panel(parent, { 1, 1, 1, 0.03 }) or UI.Inset(parent)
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

	local scroll = CreateFrame("ScrollFrame", nil, panel) -- 자리는 ToggleFilter
	INNER = UI.IsNative() and 6 or 0
	if UI.IsNative() then
		local level = panel:GetFrameLevel() or 1
		panel.back = UI.Inset(panel)
		panel.back:SetFrameLevel(level)
		panel.back:SetPoint("TOPLEFT", scroll, "TOPLEFT", -INNER, INNER)
		panel.back:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, 0)
		scroll:SetFrameLevel(level + 3)
	end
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
	local cb = UI.Dropdown(panel, 120)
	cb:SetPoint("RIGHT", fb, "LEFT", -10, 0)
	cb:SetScript("OnClick", function(self) Fav.ToggleMenu(self) end)
	cb:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L.FAV_CHARS_TT, 1, 1, 1, true)
		GameTooltip:Show()
	end)
	cb:HookScript("OnLeave", function() GameTooltip:Hide() end)
	panel.charButton = cb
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
	bar:SetFrameLevel((scroll:GetFrameLevel() or 1) + 1)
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
	panel:SetScript("OnHide", function() ghosts, faint = {}, {} end)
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
	if show then scroll:SetPoint("TOPLEFT", fp, "BOTTOMLEFT", INNER, -6 - INNER) else scroll:SetPoint("TOPLEFT", INNER, -INNER) end
	scroll:SetPoint("BOTTOMRIGHT", -GUTTER - INNER, INNER)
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
	local label = view == ALL_CHARS and L.FAV_ALL or view and Fav.CharName(view) or L.FAV_MINE
	panel.charButton.text:SetText(view == nil and me and Fav.CharName(me) or label) -- 내 것도 이름으로
	local sw = panel.charButton.text.GetStringWidth and panel.charButton.text:GetStringWidth()
	if sw and sw > 0 then panel.charButton:SetWidth(max(120, min(190, sw + 34))) end
	panel.charButton:SetOn(view ~= nil)
	panel.frame.crumb:SetText(format(L.FAV_TITLE, Fav.ViewCount(view))..(view and "  "..label or "")
		..(hidden > 0 and "   |cff888888"..format(L.FILTER_HIDDEN, hidden).."|r" or ""))
	updateFilter(hidden)
	for _, b in ipairs(panel.viewButtons) do b:SetOn((b.favView == "list") == listView()) end
	local n = Fav.Columns(Fav.width)
	local inner = Fav.width - PAD * 2 - GUTTER - INNER * 2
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
	ns.RandomPick.Close()
	Fav.CloseMenu()
	ghosts, faint, view = {}, {}, nil
	panel.active = on and true or false
	if on then
		panel:Show()
		Fav.Refresh()
	else
		panel:Hide()
	end
end

-- ---------------------------------------------------------------------------
-- 캐릭터 고르기: 내 캐릭터 / 다른 내 캐릭터 / 모든 캐릭터. 다른 캐릭터는 보기와 복사만
-- ---------------------------------------------------------------------------
-- 이름 (직업 색). 서버가 나와 다르면 서버까지
function Fav.CharName(key)
	local c = chars[key]
	if not c then return "" end
	local name = c.name
	if chars[me] and c.realm ~= chars[me].realm and c.realm ~= "" then name = name.."-"..tostring(c.realm) end
	local color = c.class and _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[c.class]
	return color and color.colorStr and "|c"..color.colorStr..name.."|r" or name
end
-- 나, 그 밖은 이름순. 비어 있는 다른 캐릭터는 뺀다
function Fav.Chars()
	local out = {}
	for k, c in pairs(chars) do if k ~= me and next(c.favorites) then out[#out + 1] = k end end
	table.sort(out)
	if me then table.insert(out, 1, me) end
	return out
end
function Fav.ViewCount(key)
	if key == nil or key == me then return Fav.Count() end
	if key ~= ALL_CHARS then return chars[key] and Fav.CountOf(chars[key].favorites) or 0 end
	local n = me and 0 or Fav.Count()
	for _, k in ipairs(Fav.Chars()) do n = n + Fav.CountOf(chars[k].favorites) end
	return n
end
function Fav.SetChar(key)
	view = key ~= me and (key == ALL_CHARS or chars[key]) and key or nil
	ghosts, faint = {}, {}
	Fav.offset = 0
	ns.RandomPick.Close()
	Fav.Refresh()
end
-- 저장해 둔 다른 캐릭터의 목록을 지운다 (삭제하거나 이름을 바꾼 캐릭터). 그 캐릭터의 저장값은 그대로
function Fav.Forget(key)
	if key == me or not chars[key] then return end
	chars[key] = nil
	if view == key then view = nil end
	Fav.Refresh()
end

do
	local menu, sure -- sure = 지우기를 한 번 누른 캐릭터
	local MW, MH, MAX = 230, 20, 14
	local function fill()
		local list = {}
		for _, k in ipairs(Fav.Chars()) do list[#list + 1] = { key = k } end
		if not me then table.insert(list, 1, { key = false }) end
		if #list > 1 then list[#list + 1] = { key = ALL_CHARS } end
		menu:SetSize(MW, min(#list, MAX) * MH + 8)
		menu.list:SetData(list, true)
	end
	local function createRow(row)
		UI.RowBase(row)
		row.name = UI.Text(row, 12, C.text)
		row.name:SetPoint("LEFT", 8, 0)
		row.count = UI.Text(row, 11, C.sub, "RIGHT")
		row.count:SetPoint("RIGHT", -52, 0)
		row.name:SetPoint("RIGHT", row.count, "LEFT", -6, 0)
		local x = CreateFrame("Button", nil, row)
		x:SetSize(46, MH)
		x:SetPoint("RIGHT", -2, 0)
		x.text = UI.Text(x, 11, C.sub, "CENTER")
		x.text:SetAllPoints()
		x:SetScript("OnClick", function() -- 두 번 눌러야 지운다
			local k = row.data.key
			if sure == k then sure = nil Fav.Forget(k) else sure = k end
			fill()
		end)
		x:SetScript("OnEnter", function(self)
			row.hl:Show()
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:AddLine(L.FAV_FORGET, 1, 1, 1)
			GameTooltip:AddLine(L.FAV_FORGET_TT, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		x:SetScript("OnLeave", function() row.hl:Hide() GameTooltip:Hide() end)
		row.forget = x
		row:SetScript("OnClick", function(self)
			Fav.CloseMenu()
			Fav.SetChar(self.data.key or nil)
		end)
	end
	local function updateRow(row, d)
		local mine = not d.key or d.key == me
		row.name:SetText(d.key == ALL_CHARS and L.FAV_ALL
			or mine and L.FAV_MINE..(me and " ("..Fav.CharName(me)..")" or "") or Fav.CharName(d.key))
		row.count:SetText(Fav.ViewCount(d.key or nil))
		if mine or d.key == ALL_CHARS then row.forget:Hide() else row.forget:Show() end
		row.forget.text:SetText(sure == d.key and "|cffff4040"..L.FAV_FORGET_SURE.."|r" or "×")
		UI.SetSelected(row, d.key == view or mine and view == nil)
	end
	function Fav.CloseMenu() if menu then menu:Hide() end end
	function Fav.ToggleMenu(button)
		if not menu then
			menu = UI.Panel(panel, { 0.05, 0.05, 0.07, 0.98 })
			menu:SetFrameStrata("DIALOG")
			menu:SetClampedToScreen(true)
			menu:EnableMouse(true)
			menu:SetPoint("TOPRIGHT", button, "BOTTOMRIGHT", 0, -2)
			menu:Hide()
			menu.list = UI.List(menu, MH, createRow, updateRow)
			menu.list:SetPoint("TOPLEFT", 4, -4)
			menu.list:SetPoint("BOTTOMRIGHT", -4, 4)
			-- 바깥을 누르면 닫는다 (버튼 위는 버튼이 닫는다)
			menu:SetScript("OnEvent", function(self)
				if not self:IsMouseOver() and not button:IsMouseOver() then self:Hide() end
			end)
			menu:SetScript("OnShow", function(self) button:SetOpen(true) pcall(self.RegisterEvent, self, "GLOBAL_MOUSE_DOWN") end)
			menu:SetScript("OnHide", function(self)
				pcall(self.UnregisterEvent, self, "GLOBAL_MOUSE_DOWN")
				button:SetOpen(false)
				self:Hide()
			end)
			panel.charMenu = menu
		end
		if menu:IsShown() then menu:Hide() return end
		sure = nil
		menu:Show()
		fill()
	end
end

-- ---------------------------------------------------------------------------
-- 무작위 옵션 고르기: 무작위 접미사("원숭이의" 등)가 붙는 장비를 즐겨찾기에 넣으면 뜨는 작은 선택판.
-- 등록은 이미 끝난 상태라 고르지 않아도 된다. 누르면 바로 저장되고 여러 개 고를 수 있다. 바깥을 누르면 닫힌다.
-- 저장: MiniAtlasLootCompactCharDB.favorites[아이템].opts = { [열쇠]=true }, 최근에 고른 것 MiniAtlasLootCompactCharDB.recentOpts
-- 그 아이템에 실제로 붙는 옵션만 보여 준다 (Data.RandomOptions)
-- 따로 파일로 두지 않는다: 게임을 켜 둔 채 업데이트하고 /reload 만 하면 새 파일은 안 불러와져 즐겨찾기까지 멈춘다
-- ---------------------------------------------------------------------------
do
local Pick = {}
ns.RandomPick = Pick

-- 화면 순서. 이름과 능력치 글자는 Labels.lua 의 RANDOM_OPTS
Pick.MAIN = { "monkey", "tiger", "bear", "eagle", "falcon", "gorilla", "owl", "whale", "wolf", "boar" }
Pick.MORE = {
	"agility", "strength", "stamina", "intellect", "spirit", "power", "magic", "healing", "defense",
	"bandit", "beast", "champion", "knight", "defender", "sorcerer", "elder", "channeler", "physician", "hierophant", "prophet",
	"arcaneWrath", "fieryWrath", "frozenWrath", "naturesWrath", "shadowWrath", "holyWrath",
	"arcaneProt", "fireProt", "frostProt", "natureProt", "shadowProt",
	"arcaneRes", "fireRes", "frostRes", "natureRes", "shadowRes", "regeneration", "concentration", "eluding",
}
local ALL, IS_MORE = {}, {}
for _, k in ipairs(Pick.MAIN) do ALL[#ALL + 1] = k end
for _, k in ipairs(Pick.MORE) do ALL[#ALL + 1] = k IS_MORE[k] = true end
Pick.ALL = ALL

local COLS, BW, BH, GAP, PAD = 3, 156, 22, 4, 10
local RECENT = 3
local panel, itemID

local function charDB() return MiniAtlasLootCompactCharDB end

-- 저장값 정리: 그 아이템에 붙는 열쇠만 남기고, 비면 nil
function Pick.Clean(opts, id)
	if type(opts) ~= "table" then return nil end
	local out
	local can = ns.Data.RandomOptions(id)
	for _, k in ipairs(ALL) do
		if opts[k] == true and can[k] then out = out or {} out[k] = true end
	end
	return out
end

-- 게임처럼 붙인 이름: "곰의 검은가죽 건틀릿", "Slaghide Gauntlets of the Bear"
function Pick.ItemName(name, key)
	local o = L.RANDOM_OPTS[key][1]
	return ns.KO and o.." "..name or name.." "..o
end

-- 그 옵션이 붙은 아이템 링크 (게임이 이름과 능력치를 계산한다)
function Pick.Link(id, key)
	local bonus = key and ns.Data.RandomOptions(id)[key]
	return bonus and format("item:%d::::::::::::1:%d", id, bonus)
end
function Pick.Tooltip(id, key)
	local link = Pick.Link(id, key)
	if not (link and pcall(GameTooltip.SetHyperlink, GameTooltip, link)) then GameTooltip:SetItemByID(id) end
end

-- "힘 +17 · 체력 +17": 옵션이 붙은 것과 기본 아이템의 능력치 차이. 게임이 아직 모르면 수치 없이 "힘 · 체력"
local statCache = {}
function Pick.Stats(id, key)
	local link = Pick.Link(id, key)
	if link and statCache[link] then return statCache[link] end
	local get = (C_Item and C_Item.GetItemStats) or _G.GetItemStats
	if link and get then
		local ok, with = pcall(get, link)
		local ok2, base = pcall(get, "item:"..id)
		if ok and ok2 and type(with) == "table" and type(base) == "table" then
			local list = {}
			for k, v in pairs(with) do
				local plus = type(v) == "number" and v - (type(base[k]) == "number" and base[k] or 0) or 0
				if plus > 0 and type(_G[k]) == "string" then list[#list + 1] = { _G[k], floor(plus + 0.5) } end
			end
			table.sort(list, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
			for i, s in ipairs(list) do list[i] = s[1].." +"..s[2] end
			if #list > 0 then
				statCache[link] = table.concat(list, " · ")
				return statCache[link]
			end
		end
	end
	return L.RANDOM_OPTS[key][2]
end

local function recent(all) -- 지금 아이템에 붙는 것만. all = 저장용으로 전부
	local out, seen = {}, {}
	local list = charDB().recentOpts
	local can = ns.Data.RandomOptions(itemID)
	for _, k in ipairs(type(list) == "table" and list or {}) do
		if L.RANDOM_OPTS[k] and (all or can[k]) and not seen[k] and #out < RECENT then seen[k] = true out[#out + 1] = k end
	end
	return out
end
local function remember(key)
	local out = { key }
	for _, k in ipairs(recent(true)) do if k ~= key and #out < RECENT then out[#out + 1] = k end end
	charDB().recentOpts = out
end

local function update()
	local opts = ns.Favorites.Options(itemID)
	for _, b in ipairs(panel.buttons) do b:SetOn(opts ~= nil and opts[b.optKey] == true) end
	panel.any:SetOn(opts == nil)
end
local function choose(key)
	local opts = ns.Favorites.Options(itemID)
	local on = not (opts and opts[key])
	if on then remember(key) end
	ns.Favorites.SetOption(itemID, key, on)
	update()
end

local function optButton(key, text)
	local b = UI.Button(panel, BW, BH, text, 11)
	b.optKey = key
	b:SetScript("OnClick", function(self) choose(self.optKey) end)
	b:HookScript("OnEnter", function(self) -- 고르기 전에 실제 능력치를
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		Pick.Tooltip(itemID, self.optKey)
		GameTooltip:Show()
	end)
	b:HookScript("OnLeave", function() GameTooltip:Hide() end)
	panel.buttons[#panel.buttons + 1] = b
	return b
end

local function build()
	panel = UI.Panel(MiniAtlasLootCompactFrame, { 0.05, 0.05, 0.07, 0.98 })
	panel:SetFrameStrata("DIALOG")
	panel:SetClampedToScreen(true)
	panel:EnableMouse(true)
	panel:Hide()
	panel.buttons, panel.opt, panel.recents = {}, {}, {}
	ns.RandomPick.panel = panel
	panel.title = UI.Text(panel, 12, C.gold)
	panel.title:SetPoint("TOPLEFT", PAD, -8)
	panel.title:SetPoint("RIGHT", panel, "RIGHT", -PAD - 24, 0)
	panel.close = UI.Button(panel, 22, 18, "×", 12)
	panel.close:SetPoint("TOPRIGHT", -6, -4)
	panel.close:SetScript("OnClick", Pick.Close)
	panel.recentText = UI.Text(panel, 11, C.sub)
	panel.recentText:SetText(L.RANDOM_RECENT)
	for i = 1, RECENT do panel.recents[i] = optButton(nil, "") end
	for _, k in ipairs(ALL) do
		local o = L.RANDOM_OPTS[k]
		panel.opt[k] = optButton(k, o[1].." |cff666666|||r |cff999999"..o[2].."|r") -- "||" = 화면의 "|" 한 글자
	end
	panel.any = UI.Button(panel, BW, BH, L.RANDOM_ANY, 11)
	panel.any:SetScript("OnClick", function() ns.Favorites.ClearOptions(itemID) update() end)
	panel.more = UI.Button(panel, BW, BH, L.RANDOM_MORE, 11)
	panel.more:SetScript("OnClick", function() Pick.Layout(not panel.expanded) end)
	-- 바깥을 누르면 닫는다. 누른 것은 그대로 전달되므로 다른 아이템을 바로 Alt+클릭할 수 있다
	panel:SetScript("OnEvent", function(self) if not self:IsMouseOver() then self:Hide() end end)
	panel:SetScript("OnShow", function(self) pcall(self.RegisterEvent, self, "GLOBAL_MOUSE_DOWN") end)
	panel:SetScript("OnHide", function(self) -- 창을 닫을 때도: 다시 열면 떠 있지 않게
		pcall(self.UnregisterEvent, self, "GLOBAL_MOUSE_DOWN")
		self:Hide()
	end)
end

-- 버튼 자리. expanded = "더 보기" 를 펼침
function Pick.Layout(expanded)
	panel.expanded = expanded and true or false
	local h = panel.any:GetHeight()
	if type(h) ~= "number" or h < BH or h > 40 then h = BH end -- 게임 버튼 템플릿은 조금 더 높을 수 있다
	local y = 28
	local function put(b, i)
		b:ClearAllPoints()
		b:SetPoint("TOPLEFT", PAD + ((i - 1) % COLS) * (BW + GAP), -(y + math.floor((i - 1) / COLS) * (h + GAP)))
		b:Show()
	end
	local function skip(n) y = y + math.ceil(n / COLS) * (h + GAP) end
	local used = panel.recentKeys
	panel.recentText:SetShown(#used > 0)
	if #used > 0 then
		panel.recentText:ClearAllPoints()
		panel.recentText:SetPoint("TOPLEFT", PAD, -y)
		y = y + 16
	end
	for i, b in ipairs(panel.recents) do
		b.optKey = used[i]
		if used[i] then b.text:SetText(L.RANDOM_OPTS[used[i]][1]) put(b, i) else b:Hide() end
	end
	if #used > 0 then skip(#used) y = y + 6 end
	-- 이 아이템에 붙는 것만. 자주 쓰는 쪽에 하나도 없으면(저항만 붙는 아이템) 처음부터 다 보여 준다
	local can = ns.Data.RandomOptions(itemID)
	local function group(keys, show)
		local n = 0
		for _, k in ipairs(keys) do
			if can[k] and show then n = n + 1 put(panel.opt[k], n) else panel.opt[k]:Hide() end
		end
		skip(n)
		return n
	end
	local alone = group(Pick.MAIN, true) == 0
	group(Pick.MORE, expanded or alone)
	y = y + 4
	put(panel.any, 1)
	if alone then panel.more:Hide() else put(panel.more, COLS) end
	panel.more.text:SetText(expanded and L.RANDOM_LESS or L.RANDOM_MORE)
	skip(1)
	panel:SetSize(PAD * 2 + COLS * BW + (COLS - 1) * GAP, y + PAD - GAP)
end

function Pick.Close() if panel then panel:Hide() end end

-- row 옆에 연다. 즐겨찾기에 있는 무작위 옵션 아이템만
function Pick.Open(row, id)
	if not (ns.Data.RANDOM_ITEMS[id] and ns.Favorites.Has(id)) then return end
	if not panel then build() end
	itemID = id
	local name = ((C_Item and C_Item.GetItemInfo) or GetItemInfo)(id)
	panel.title:SetText((name or "").."  |cff999999"..L.RANDOM_PICK.."|r")
	panel.recentKeys = recent()
	local opts = ns.Favorites.Options(id)
	local more = false
	for k in pairs(opts or {}) do if IS_MORE[k] then more = true end end
	Pick.Layout(more) -- 접힌 쪽에 고른 것이 있으면 펼쳐서
	update()
	GameTooltip:Hide()
	-- 줄 아래에 (자리가 없으면 위에). 줄은 스크롤하면 다른 아이템이 되므로 연 자리에 고정한다
	panel:ClearAllPoints()
	local bottom = row:GetBottom()
	if type(bottom) == "number" and bottom < panel:GetHeight() + 10 then panel:SetPoint("BOTTOMLEFT", row, "TOPLEFT", 24, 2)
	else panel:SetPoint("TOPLEFT", row, "BOTTOMLEFT", 24, -2) end
	panel:Show()
	local left, top = panel:GetLeft(), panel:GetTop()
	if type(left) == "number" and type(top) == "number" then
		panel:ClearAllPoints()
		panel:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, top)
	end
end
end
