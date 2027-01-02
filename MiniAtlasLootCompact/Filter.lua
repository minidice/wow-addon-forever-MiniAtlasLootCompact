-- 아이템 필터: 부위 / 방어구 종류 / 무기 종류 / 기타(장비 아님) 칸, 그리고 능력치 · 저항 · 착용 레벨 조건으로
-- 전리품 목록과 아이템 검색 결과를 거른다.
-- 판정은 언어와 상관없는 equipLoc / classID / subclassID 와 GetItemStats 열쇠로 (한국어 클라이언트는 종류 이름이 한글로 온다).
-- 화면(버튼, 펼침 판)은 Core.lua. 저장: MiniAtlasLootCompactDB.filter =
--   { off = { [칸]=true }, stats = { [능력치]=true }, any = 하나 이상, lo =, hi = 착용 레벨, open = 판 열림, page = 판의 장 }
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
-- 능력치 · 저항: 위 칸과 반대로 켠 것이 "있어야" 보인다 (아무것도 안 켜면 조건 없음). 이름 = L.FILTER_STATS[칸]
Filter.STATS = {
	{ key = "stat", keys = { "str", "agi", "sta", "int", "spi", "heal", "spell", "ap", "crit", "hit",
		"def", "dodge", "parry", "block", "mp5", "hp5" } },
	{ key = "resist", keys = { "fire", "frost", "nature", "shadow", "arcane" } },
}
-- GetItemStats 열쇠(ITEM_MOD_STRENGTH_SHORT, RESISTANCE2_NAME 등)에 이 글자가 있으면 그 능력치.
-- 근접 · 원거리 · 주문으로 나뉜 것(치명타, 적중, 전투력)은 한 칸으로. 주문력은 피해와 치유를 다 올리므로 치유력에도 든다
local STAT = {
	str = { "STRENGTH" }, agi = { "AGILITY" }, sta = { "STAMINA" }, int = { "INTELLECT" }, spi = { "SPIRIT" },
	heal = { "HEALING", "SPELL_POWER" }, spell = { "SPELL_POWER", "SPELL_DAMAGE", "_DAMAGE_DONE" },
	ap = { "ATTACK_POWER" }, crit = { "CRIT" }, hit = { "_HIT_" },
	def = { "DEFENSE" }, dodge = { "DODGE" }, parry = { "PARRY" }, block = { "BLOCK" },
	mp5 = { "MANA_REGEN", "POWER_REGEN0" }, hp5 = { "HEALTH_REGEN" },
	fire = { "RESISTANCE2" }, nature = { "RESISTANCE3" }, frost = { "RESISTANCE4" }, shadow = { "RESISTANCE5" }, arcane = { "RESISTANCE6" },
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

local saved = { off = {}, stats = {} }
-- 정보를 아직 못 받아서 보여 둔 아이템 (정보가 오면 Core 가 목록을 다시 만든다). 지금 보이는 목록 것만 (Core 가 다시 만들 때 비운다)
Filter.unknown = {}
-- 서버가 없다고 답한 아이템: 다시 묻지 않고 그냥 보인다 (묻고 → 실패 → 다시 거르기 → 또 묻기 반복을 막는다)
Filter.failed = {}
-- 능력치 · 레벨 조건은 아이템 정보를 받아야 알 수 있다. 아직 못 받은 것(pending)은 숨겨 두고, 오면 Core 가 다시 거른다.
-- missing = 끝내 못 받은 것. 둘 다 지금 보이는 목록 것만, 제목 줄에 개수가 나온다
Filter.pending, Filter.missing = {}, {}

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
	if type(saved.stats) ~= "table" then saved.stats = {} end
	for k in pairs(saved.stats) do
		if not STAT[k] then saved.stats[k] = nil end
	end
	if type(saved.lo) ~= "number" then saved.lo = nil end
	if type(saved.hi) ~= "number" then saved.hi = nil end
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

-- 능력치 · 저항 · 착용 레벨 조건
function Filter.IsStat(key) return saved.stats[key] == true end
function Filter.SetStat(key, on) saved.stats[key] = on and true or nil end
function Filter.IsAny() return saved.any == true end -- true = 하나 이상, false = 모두 포함
function Filter.SetAny(any) saved.any = any and true or nil end
function Filter.Level() return saved.lo, saved.hi end
function Filter.SetLevel(lo, hi) saved.lo, saved.hi = lo, hi end
-- 켠 조건 수 (레벨은 하나로)
function Filter.DetailCount()
	local n = (saved.lo or saved.hi) and 1 or 0
	for _ in pairs(saved.stats) do n = n + 1 end
	return n
end

function Filter.IsActive()
	return next(saved.off) ~= nil or Filter.DetailCount() > 0
end

-- ---------------------------------------------------------------------------
-- 저장한 필터: 지금 조건의 복사본 { name =, off =, stats =, any =, lo =, hi = }
-- ---------------------------------------------------------------------------
local function copy(t)
	local out = {}
	for k, v in pairs(t or {}) do out[k] = v end
	return out
end
local function sameKeys(a, b)
	for k in pairs(a) do if not b[k] then return false end end
	for k in pairs(b) do if not a[k] then return false end end
	return true
end
function Filter.Use(t)
	t = Filter.Clean({ off = copy(t.off), stats = copy(t.stats), any = t.any, lo = t.lo, hi = t.hi })
	saved.off, saved.stats, saved.any, saved.lo, saved.hi = t.off, t.stats, t.any, t.lo, t.hi
end
function Filter.Reset() Filter.Use({}) end
function Filter.Same(t)
	return sameKeys(saved.off, t.off or {}) and sameKeys(saved.stats, t.stats or {})
		and (saved.any or false) == (t.any or false) and saved.lo == t.lo and saved.hi == t.hi
end

-- 이름은 고른 조건으로 짓는다: "내 직업 · 힘+치유력 · 30-40" (하나 이상이면 "힘/치유력")
local function describe(classFile)
	local L, out = ns.L, {}
	if next(saved.off) then
		local mine = { off = {}, stats = {} }
		Filter.With(mine, Filter.SetClass, classFile)
		if next(mine.off) and sameKeys(saved.off, mine.off) then out[1] = L.FILTER_CLASS
		else
			-- 한두 개만 켠 묶음은 그 이름으로 ("판금"), 아니면 뭉뚱그려 "장비"
			for _, g in ipairs(Filter.GROUPS) do
				local on = {}
				for _, k in ipairs(g.keys) do if Filter.IsOn(k) then on[#on + 1] = Filter.Label(k) end end
				if #on > 0 and #on <= 2 and #on < #g.keys then out[#out + 1] = table.concat(on, "/") end
			end
			if #out == 0 then out[1] = L.FILTER_PAGE_GEAR end
		end
	end
	local on = {}
	for _, g in ipairs(Filter.STATS) do
		for _, k in ipairs(g.keys) do if Filter.IsStat(k) then on[#on + 1] = L.FILTER_STATS[k] end end
	end
	if #on > 0 then out[#out + 1] = table.concat(on, saved.any and "/" or "+") end
	if saved.lo or saved.hi then out[#out + 1] = (saved.lo or 1).."-"..(saved.hi or "") end
	return table.concat(out, " · ")
end

-- 지금 조건을 list 끝에 저장. 이미 있는 조건이면 그대로 둔다
function Filter.Save(list, classFile)
	for _, t in ipairs(list) do if Filter.Same(t) then return end end
	local base, used = describe(classFile), {}
	for _, t in ipairs(list) do used[t.name] = true end
	local name, n = base, 1
	while used[name] do n = n + 1 name = base.." "..n end
	list[#list + 1] = { name = name, off = copy(saved.off), stats = copy(saved.stats), any = saved.any, lo = saved.lo, hi = saved.hi }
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

-- ---------------------------------------------------------------------------
-- 능력치 · 레벨 조건
-- ---------------------------------------------------------------------------
-- 아이템 정보를 받았나: true | false (서버에 없는 아이템) | nil (아직. 물어본다). Core 가 이름 검색의 대기열로 바꿔 넣는다
function Filter.Loaded(itemID)
	local info = (C_Item and C_Item.GetItemInfo) or GetItemInfo
	if info and info(itemID) then return true end
end

-- 링크 하나의 능력치 { [칸] = true }. 못 읽으면 nil. 빈 표도 nil: 막 받은 아이템이면 게임이 아직 모르는 것일 수 있다
local function readStats(link)
	local get = (C_Item and C_Item.GetItemStats) or _G.GetItemStats
	if not get then return nil end
	local ok, stats = pcall(get, link)
	if not ok or type(stats) ~= "table" or next(stats) == nil then return nil end
	local out = {}
	for name, v in pairs(stats) do
		-- HIT_TAKEN · CRIT_TAKEN(맞을 확률 감소)은 적중 · 치명타가 아니다
		if type(name) == "string" and type(v) == "number" and v > 0 and not name:find("_TAKEN", 1, true) then
			for key, words in pairs(STAT) do
				for _, w in ipairs(words) do
					if name:find(w, 1, true) then out[key] = true break end
				end
			end
		end
	end
	return out
end

-- 아이템의 능력치 묶음들. 보통 하나, 무작위 옵션 장비는 붙을 수 있는 옵션마다 하나 ("곰의", "독수리의" …)
local statSets = {}
local function setsOf(itemID)
	if statSets[itemID] then return statSets[itemID] end
	local out, ok = {}, true
	for _, bonus in pairs(ns.Data.RandomOptions(itemID)) do
		local s = readStats(ns.Data.RandomLink(itemID, bonus))
		if s then out[#out + 1] = s else ok = false end
	end
	if #out == 0 then
		out[1] = readStats("item:"..itemID)
		ok = ok and out[1] ~= nil -- 옵션을 못 읽어 기본 능력치만 있으면 기억하지 않는다
	end
	if ok then statSets[itemID] = out end -- 못 읽은 것은 기억하지 않는다 (다음에 다시)
	return out
end

local function statPass(has)
	for key in pairs(saved.stats) do
		if saved.any and has[key] then return true end
		if not saved.any and not has[key] then return false end
	end
	return not saved.any
end

local function detailPass(itemID)
	local loaded = Filter.Loaded(itemID)
	if not loaded then
		if loaded == nil then Filter.pending[itemID] = true else Filter.missing[itemID] = true end
		return false
	end
	if saved.lo or saved.hi then
		local info = (C_Item and C_Item.GetItemInfo) or GetItemInfo
		local need = math.max(1, select(5, info(itemID)) or 1) -- 착용 레벨이 없는 장비는 1
		if need < (saved.lo or 1) or need > (saved.hi or math.huge) then return false end
	end
	if not next(saved.stats) then return true end
	for _, has in ipairs(setsOf(itemID)) do
		if statPass(has) then return true end
	end
	return false
end

local function itemPass(itemID)
	local detail = Filter.DetailCount() > 0
	local slot, kind, known = Filter.Classify(itemID)
	if known then
		-- 능력치 · 레벨 조건이 있으면 장비만 본다 (도안, 열쇠 등은 숨긴다)
		if not slot and not kind then return not detail and Filter.IsOn("other") end
		local ok
		if slot and kind then ok = bothPass(slot, kind) else ok = Filter.IsOn(slot or kind) end
		if not ok then return false end
	end
	return not detail or detailPass(itemID)
end

-- 능력치 · 레벨 조건에서 티어 토큰 · 합치기 아이템은 바꿔 받는 장비 하나라도 맞으면 보인다
local function tokenPass(e)
	if Filter.DetailCount() == 0 or e.piece or not ns.Data.IsToken(e) then return false end
	for _, p in ipairs(ns.Data.TokenPieces(e.itemID) or {}) do
		if not p.part and itemPass(p.itemID) then return true end
	end
	return false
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
	if e.itemID then return itemPass(e.itemID) or tokenPass(e) end
	-- 제작 주문 줄: 만드는 아이템으로, 없으면 "장비 아님"
	if e.made then return itemPass(e.made) end
	return Filter.DetailCount() == 0 and Filter.IsOn("other")
end

-- 머리글 단계: -1 = "전체" 목록의 보스 이름, 0 = 맨 위 "전리품"과 덧붙임 묶음(던전 공용 도안), 2 = 덧붙임 묶음 안의 소머리글 (전문기술 이름),
-- 1 = 그 밖 (원본 표 안의 머리글, 검색 "던전 › 보스"). 표 안 머리글이 "전리품"을 밀어내지 않게
local function level(h)
	if h.top then return -1 end
	if h.lead or h.section then return 0 end
	return h.tail and 2 or 1
end

-- 걸러진 새 목록과 숨긴 줄 수. 아래에 남은 아이템이 없는 머리글은 뺀다
function Filter.Apply(list)
	local out, hidden, pend = {}, 0, {}
	for _, e in ipairs(list or {}) do
		if e.header and not e.keep then -- keep = 못 읽은 표 안내: 걸러도 보스 이름과 같이 남긴다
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
