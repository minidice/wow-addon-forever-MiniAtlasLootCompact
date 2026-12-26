-- 아이템 필터: 부위 / 방어구 종류 / 무기 종류 / 기타(장비 아님) 칸으로 전리품 목록과 아이템 검색 결과를 거른다.
-- 판정은 언어와 상관없는 equipLoc / classID / subclassID 로 (한국어 클라이언트는 종류 이름이 한글로 온다).
-- 화면(버튼, 펼침 판)은 Core.lua. 저장: MiniAtlasLootCompactDB.filter = { off = { [칸]=true }, open = 판 열림 }
local _, ns = ...
local Filter = {}
ns.Filter = Filter

-- 칸 묶음 (판에 이 순서로 나온다). 그룹 이름 문구 = L["FILTER_"..key:upper()], 칸 이름 = L.FILTER_KEYS[칸]
Filter.GROUPS = {
	{ key = "slot", keys = { "head", "neck", "shoulder", "back", "chest", "wrist", "hands", "waist", "legs", "feet",
		"finger", "trinket", "onehand", "mainhand", "offhand", "twohand", "ranged" } },
	{ key = "armor", keys = { "cloth", "leather", "mail", "plate", "shield", "libram", "idol", "totem" } },
	{ key = "weapon", keys = { "axe1", "axe2", "mace1", "mace2", "sword1", "sword2", "polearm", "staff", "fist", "dagger",
		"bow", "crossbow", "gun", "thrown", "wand", "fishing" } },
	{ key = "other", keys = { "other" } },
}

-- equipLoc → 부위 칸. 방패·성물은 부위 칸이 없다 (방어구 칸에서 고른다). 속옷·휘장·가방 등은 "장비 아님"
local SLOT = {
	INVTYPE_HEAD = "head", INVTYPE_NECK = "neck", INVTYPE_SHOULDER = "shoulder", INVTYPE_CLOAK = "back",
	INVTYPE_CHEST = "chest", INVTYPE_ROBE = "chest", INVTYPE_WRIST = "wrist", INVTYPE_HAND = "hands",
	INVTYPE_WAIST = "waist", INVTYPE_LEGS = "legs", INVTYPE_FEET = "feet", INVTYPE_FINGER = "finger",
	INVTYPE_TRINKET = "trinket", INVTYPE_WEAPON = "onehand", INVTYPE_WEAPONMAINHAND = "mainhand",
	INVTYPE_WEAPONOFFHAND = "offhand", INVTYPE_HOLDABLE = "offhand", INVTYPE_2HWEAPON = "twohand",
	INVTYPE_RANGED = "ranged", INVTYPE_RANGEDRIGHT = "ranged", INVTYPE_THROWN = "ranged",
}
local TYPED = { INVTYPE_SHIELD = true, INVTYPE_RELIC = true } -- 부위 칸은 없지만 종류로 거르는 것
-- classID 4 (방어구) subclassID. 0(반지·목걸이·장신구·보조장비)은 종류 검사 없음
local ARMOR = { [1] = "cloth", [2] = "leather", [3] = "mail", [4] = "plate", [6] = "shield", [7] = "libram", [8] = "idol", [9] = "totem" }
-- classID 2 (무기) subclassID. 14(기타), 9/11/12(안 쓰는 번호)는 종류 검사 없음
local WEAPON = { [0] = "axe1", [1] = "axe2", [2] = "bow", [3] = "gun", [4] = "mace1", [5] = "mace2", [6] = "polearm",
	[7] = "sword1", [8] = "sword2", [10] = "staff", [13] = "fist", [15] = "dagger", [16] = "thrown", [18] = "crossbow",
	[19] = "wand", [20] = "fishing" }

-- 내 직업 (클래식 기준, 레벨 무관): 입을 수 있는 방어구 종류와 무기 종류. 부위 칸과 "장비 아님"은 전부 켠다
local ALL_WEAPONS = {}
for _, k in ipairs(Filter.GROUPS[3].keys) do ALL_WEAPONS[#ALL_WEAPONS + 1] = k end
local function except(list, ...)
	local skip, out = {}, {}
	for _, k in ipairs({ ... }) do skip[k] = true end
	for _, k in ipairs(list) do if not skip[k] then out[#out + 1] = k end end
	return out
end
Filter.CLASS = {
	WARRIOR = { armor = { "cloth", "leather", "mail", "plate", "shield" }, weapon = except(ALL_WEAPONS, "wand") },
	PALADIN = { armor = { "cloth", "leather", "mail", "plate", "shield", "libram" },
		weapon = { "axe1", "axe2", "mace1", "mace2", "sword1", "sword2", "polearm", "fishing" } },
	HUNTER = { armor = { "cloth", "leather", "mail" },
		weapon = { "axe1", "axe2", "sword1", "sword2", "dagger", "fist", "polearm", "staff", "bow", "crossbow", "gun", "thrown", "fishing" } },
	ROGUE = { armor = { "cloth", "leather" },
		weapon = { "dagger", "fist", "mace1", "sword1", "bow", "crossbow", "gun", "thrown", "fishing" } },
	PRIEST = { armor = { "cloth" }, weapon = { "mace1", "dagger", "staff", "wand", "fishing" } },
	SHAMAN = { armor = { "cloth", "leather", "mail", "shield", "totem" },
		weapon = { "axe1", "axe2", "mace1", "mace2", "dagger", "fist", "staff", "fishing" } },
	MAGE = { armor = { "cloth" }, weapon = { "dagger", "sword1", "staff", "wand", "fishing" } },
	WARLOCK = { armor = { "cloth" }, weapon = { "dagger", "sword1", "staff", "wand", "fishing" } },
	DRUID = { armor = { "cloth", "leather", "idol" }, weapon = { "dagger", "fist", "mace1", "mace2", "staff", "fishing" } },
}

local saved = { off = {} }
-- 정보를 아직 못 받아서 보여 둔 아이템 (정보가 오면 Core 가 목록을 다시 만든다). 지금 보이는 목록 것만 (Core 가 다시 만들 때 비운다)
Filter.unknown = {}
-- 서버가 없다고 답한 아이템: 다시 묻지 않고 그냥 보인다 (묻고 → 실패 → 다시 거르기 → 또 묻기 반복을 막는다)
Filter.failed = {}

-- 저장 표를 정리해서 돌려준다 (즐겨찾기 탭의 필터도 쓴다)
function Filter.Clean(t)
	local saved = t or {}
	if type(saved.off) ~= "table" then saved.off = {} end
	-- 예전 판의 칸 이름이 남아 있으면 버린다 (판에 없는 칸 때문에 필터가 안 꺼지지 않게)
	local known = {}
	for _, g in ipairs(Filter.GROUPS) do
		for _, k in ipairs(g.keys) do known[k] = true end
	end
	for k in pairs(saved.off) do
		if not known[k] then saved.off[k] = nil end
	end
	return saved
end
function Filter.Init(t) saved = Filter.Clean(t) end

-- 다른 저장 표로 fn 을 한 번 부른다 (즐겨찾기 탭은 던전 화면과 따로 고른다)
function Filter.With(t, fn, ...)
	local keep = saved
	saved = t
	local a, b = fn(...)
	saved = keep
	return a, b
end

function Filter.IsOn(key) return not saved.off[key] end

-- 꺼진 칸만 저장한다 (나중에 칸이 늘어도 새 칸은 켜진 채로)
function Filter.Set(key, on)
	saved.off[key] = (not on) and true or nil
end

function Filter.SetAll(on)
	for _, g in ipairs(Filter.GROUPS) do
		for _, k in ipairs(g.keys) do Filter.Set(k, on) end
	end
end

function Filter.SetClass(classFile)
	local c = classFile and Filter.CLASS[classFile]
	Filter.SetAll(true)
	if not c then return end
	for _, g in ipairs(Filter.GROUPS) do
		local allow = c[g.key]
		if allow then
			local yes = {}
			for _, k in ipairs(allow) do yes[k] = true end
			for _, k in ipairs(g.keys) do Filter.Set(k, yes[k]) end
		end
	end
end

function Filter.IsActive()
	return next(saved.off) ~= nil
end

function Filter.Label(key)
	return ns.L.FILTER_KEYS and ns.L.FILTER_KEYS[key]
end

-- 아이템 하나의 부위 칸, 종류 칸. 정보가 없으면 known = false (그 아이템은 보인다)
function Filter.Classify(itemID)
	if Filter.failed[itemID] then return nil, nil, false end
	local loc, cls, sub
	local instant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
	if instant then
		local _
		_, _, _, loc, _, cls, sub = instant(itemID)
	end
	if loc == nil then
		local info = (C_Item and C_Item.GetItemInfo) or GetItemInfo
		local name, _
		if info then name, _, _, _, _, _, _, _, loc, _, _, cls, sub = info(itemID) end
		if not name then loc = nil end
	end
	if loc == nil then
		Filter.unknown[itemID] = true
		return nil, nil, false
	end
	Filter.unknown[itemID] = nil
	local slot = SLOT[loc]
	local kind
	if slot or TYPED[loc] then
		if cls == 4 then
			-- 망토는 천이지만 누구나 입는다
			if loc ~= "INVTYPE_CLOAK" then kind = ARMOR[sub] end
		elseif cls == 2 then
			kind = WEAPON[sub]
		end
	end
	return slot, kind, true
end

-- 부위와 종류를 다 가진 장비(무기, 천~판금)는 둘 다 켜져 있어야 보인다. 단, 한쪽을 하나도 안 골랐으면 고른 쪽만 본다:
-- 전체 해제 후 "양손 도끼" 만 켜면 부위 "양손" 을 안 켜도 나온다. 무기 부위와 방어구 부위는 따로 센다 ("머리" + "양손 도끼" = 둘 다).
-- 부위가 전부 켜진 채 종류만 다 끈 것은 "그 종류 숨기기" 라서 숨긴다
local BODY_SLOTS = { "head", "shoulder", "chest", "wrist", "hands", "waist", "legs", "feet" }
local BODY_KINDS = { "cloth", "leather", "mail", "plate" }
local WEAPON_SLOTS = { "onehand", "mainhand", "offhand", "twohand", "ranged" }
local IS_BODY = { cloth = true, leather = true, mail = true, plate = true }
local function count(keys)
	local n = 0
	for _, k in ipairs(keys) do if Filter.IsOn(k) then n = n + 1 end end
	return n
end
local function bothPass(slot, kind)
	local slotOn, kindOn = Filter.IsOn(slot), Filter.IsOn(kind)
	if slotOn == kindOn then return slotOn end
	if kindOn then return count(IS_BODY[kind] and BODY_SLOTS or WEAPON_SLOTS) == 0 end
	local all = Filter.GROUPS[1].keys
	return count(IS_BODY[kind] and BODY_KINDS or Filter.GROUPS[3].keys) == 0 and count(all) < #all
end

local function itemPass(itemID)
	local slot, kind, known = Filter.Classify(itemID)
	if not known then return true end
	if not slot and not kind then return Filter.IsOn("other") end
	if slot and kind then return bothPass(slot, kind) end
	return Filter.IsOn(slot or kind)
end

-- 한 줄이 보이는지 (머리글은 Apply 가 따로 본다)
function Filter.Pass(e)
	if e.header then return true end
	if e.setID then
		-- 세트 줄: 부위 하나라도 통과하면
		local pieces = ns.Data.SetItems(e.setID, e.part)
		if #pieces == 0 then return true end
		for _, id in ipairs(pieces) do
			if itemPass(id) then return true end
		end
		return false
	end
	if e.itemID then return itemPass(e.itemID) end
	-- 제작 주문 줄: 만드는 아이템으로, 없으면 "장비 아님"
	if e.made then return itemPass(e.made) end
	return Filter.IsOn("other")
end

-- 머리글 단계: 0 = 맨 위 "전리품"과 덧붙임 묶음(던전 공용 도안), 2 = 덧붙임 묶음 안의 소머리글 (전문기술 이름),
-- 1 = 그 밖 (원본 표 안의 머리글, 검색 "던전 › 보스"). 표 안 머리글이 "전리품"을 밀어내지 않게
local function level(h)
	if h.lead or h.section then return 0 end
	return h.tail and 2 or 1
end

-- 걸러진 새 목록과 숨긴 줄 수. 아래에 남은 아이템이 없는 머리글은 뺀다
function Filter.Apply(list)
	local out, hidden, pend = {}, 0, {}
	for _, e in ipairs(list or {}) do
		if e.header then
			local lv = level(e)
			while #pend > 0 and level(pend[#pend]) >= lv do pend[#pend] = nil end
			pend[#pend + 1] = e
		elseif Filter.Pass(e) then
			for _, h in ipairs(pend) do out[#out + 1] = h end
			pend = {}
			out[#out + 1] = e
		else
			hidden = hidden + 1
		end
	end
	return out, hidden
end
