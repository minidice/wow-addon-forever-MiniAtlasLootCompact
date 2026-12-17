-- 수집품 > 월드 이벤트 > 원본 "변색된 언더마인 레알" 페이지 (원본 키 TarnishedUndermineRealForever).
-- 무법항의 픽스 시직스 <언더마인 무역상> 이 레알을 받고 파는 물건이다. 화폐 이름 대신 상인으로 이름을 바꾼다 (Data.CONTENT_NAMES).
--   * 가운데 칸: 원본 "허리띠" / "성물" 줄을 빼고 그 자리에 "직업별 허리띠 · 성물" 한 줄. 직업 머리글(직업 색) 아래 그 직업이
--     쓸 수 있는 것, 내 직업이 맨 위. 여러 직업이 쓰는 것(마술사의 허리끈: 마법사·사제·흑마법사)은 직업마다 나온다.
--     원본 줄에 아래 CLASSES 에 없는 아이템이 생기면 그 줄은 원본 그대로 다시 나온다.
--   * 툴팁: 이 상인이 파는 아이템에 "무법항 <언더마인 무역상>  [레알] 100" 한 줄. 원본 AtlasLoot 은 상인 창을 한 번 열어
--     가격을 저장하기 전까지 이 물건들에 출처 줄을 넣지 않는다 (저장한 뒤에는 원본 가격 줄이 있어 우리 줄은 가격 없이).
--     툴팁 모양이 기본(원본 그대로)이면 넣지 않는다.
-- 직업은 와우헤드 Forever 의 상인 목록(착용 가능 직업)에서 (2026-12-17). 위치는 가시덤불 골짜기 28.4, 75.8 (무법항).
-- 지울 때: 이 파일, toc 한 줄, tests/test.py 의 파일 목록, tests/test30.py, Labels.lua 의 VENDOR_ 두 줄
local _, ns = ...
local Data, L = ns.Data, ns.L

local ipairs, pairs, type, pcall, tonumber, tinsert, sort = ipairs, pairs, type, pcall, tonumber, table.insert, table.sort

local MODULE = "AtlasLootContinued_Collections"
local KEY = "TarnishedUndermineRealForever"
local REAL = 226404 -- Tarnished Undermine Real (원본 VendorPrice.lua 의 "TUF")

Data.CONTENT_NAMES[KEY] = "VENDOR_UNDERMINE"

local ORDER = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
-- [아이템] = { 쓸 수 있는 직업, ... }
local CLASSES = {
	[272405] = { "PALADIN" }, [272404] = { "PALADIN" },            -- Redeemer's Waistcord, Vindicator's Belt
	[272403] = { "WARRIOR" },                                      -- Valiant's Waistguard
	[272402] = { "SHAMAN" }, [272399] = { "SHAMAN" }, [272410] = { "SHAMAN" }, -- Prophet's Waistcord, Stormseeker's Girdle, Windseeker's Belt
	[272401] = { "DRUID" }, [272398] = { "DRUID" }, [272396] = { "DRUID" },    -- Elunite Cord, Caretaker's Cord, Shifter's Belt
	[272397] = { "HUNTER" },                                       -- Ranger's Belt
	[272395] = { "ROGUE" },                                        -- Assassin's Waistguard
	[272394] = { "PRIEST" },                                       -- Penitent's Cinch
	[272393] = { "MAGE", "PRIEST", "WARLOCK" },                    -- Magician's Cord
	[272436] = { "PALADIN" }, [272435] = { "PALADIN" }, [272434] = { "PALADIN" }, [228175] = { "PALADIN" }, -- 성서
	[272433] = { "SHAMAN" }, [272432] = { "SHAMAN" }, [272431] = { "SHAMAN" }, [228176] = { "SHAMAN" },     -- 토템
	[272430] = { "DRUID" }, [272429] = { "DRUID" }, [272428] = { "DRUID" }, [272427] = { "DRUID" },         -- 우상
}

local function className(token)
	local name = _G.LOCALIZED_CLASS_NAMES_MALE and _G.LOCALIZED_CLASS_NAMES_MALE[token] or L.CLASS[token]
	local color = _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[token]
	if color and type(color.colorStr) == "string" then return "|c"..color.colorStr..name.."|r" end
	return name
end

-- 원본 줄 b 의 아이템 { {칸, 아이템}, ... }, 모두 CLASSES 에 있으면 true
local function rowItems(b)
	local out, all, seen = {}, true, {}
	for d, rows in pairs(b) do
		if type(d) == "number" and type(rows) == "table" then
			for _, e in ipairs(rows) do
				if type(e) == "table" and type(e[2]) == "number" and not seen[e[2]] then
					seen[e[2]] = true
					if CLASSES[e[2]] then tinsert(out, { e[1], e[2] }) else all = false end
				end
			end
		end
	end
	sort(out, function(a, b2) return a[1] < b2[1] end)
	return out, all and #out > 0
end

Data.AddRows(MODULE, function(c, key)
	if key ~= KEY then return nil end
	local hides, pool = {}, {}
	for _, b in ipairs(c.items) do
		if type(b) == "table" and not b.ExtraList then
			local ids, whole = rowItems(b)
			if whole then
				tinsert(hides, b)
				for _, x in ipairs(ids) do tinsert(pool, x[2]) end
			end
		end
	end
	if #hides == 0 then return nil end
	local mine = UnitClass and select(2, UnitClass("player"))
	local order = {}
	for _, token in ipairs(ORDER) do
		if token == mine then tinsert(order, 1, token) else tinsert(order, token) end
	end
	local items = {}
	for _, token in ipairs(order) do
		local head = { header = true, section = true, en = L.CLASS[token], text = className(token) }
		for _, id in ipairs(pool) do
			for _, t in ipairs(CLASSES[id]) do
				if t == token then
					if head then tinsert(items, head) head = nil end
					tinsert(items, { itemID = id })
				end
			end
		end
	end
	return { { en = "Belts & Relics by Class", name = L.VENDOR_BY_CLASS, items = items, hides = hides, at = hides[1] } }
end)

-- ---------------------------------------------------------------------------
-- 툴팁 줄
-- ---------------------------------------------------------------------------
-- 원본 페이지에서 읽은 값: [아이템] = "TUF:100" (값 형식은 원본 VendorPrice 와 같다. "272407:1" = 그 아이템 1개)
-- 원본 모듈을 아직 안 불러왔으면 아래 값(원본 data-forever.lua, 2026-12-17)
local SNAPSHOT = {
	[272440] = "TUF:125", [272439] = "TUF:125", [272438] = "TUF:125", [272437] = "TUF:125",
	[272409] = "TUF:75", [272408] = "TUF:75", [272407] = "TUF:75", [272406] = "272407:1",
	[272415] = "TUF:75", [272414] = "TUF:75", [272413] = "TUF:75", [272411] = "TUF:75",
	[272405] = "TUF:100", [272404] = "TUF:100", [272403] = "TUF:100", [272402] = "TUF:100", [272401] = "TUF:100",
	[272399] = "TUF:100", [272398] = "TUF:100", [272397] = "TUF:100", [272396] = "TUF:100", [272395] = "TUF:100",
	[272394] = "TUF:100", [272393] = "TUF:100", [272410] = "TUF:100",
	[272436] = "TUF:50", [272435] = "TUF:50", [272434] = "TUF:50", [228175] = "TUF:15",
	[272433] = "TUF:50", [272432] = "TUF:50", [272431] = "TUF:50", [228176] = "TUF:15",
	[272430] = "TUF:50", [272429] = "TUF:50", [272428] = "TUF:50", [272427] = "TUF:50",
	[226405] = "TUF:5", [272151] = "TUF:5", [236414] = "TUF:10",
	[232457] = "TUF:5", [232456] = "TUF:5", [232455] = "TUF:5", [232454] = "TUF:5", [228189] = "TUF:25",
	[17012] = "TUF:10", [17011] = "TUF:15", [17010] = "TUF:15",
	[13522] = "TUF:50", [13521] = "TUF:50", [13520] = "TUF:50", [13519] = "TUF:50", [13518] = "TUF:50",
}
local prices -- 원본 페이지에서 읽은 표 (한 번)

local function priceOf(id)
	if not prices then
		local A = _G.AtlasLoot
		local s = A and A.ItemDB and A.ItemDB.Storage and A.ItemDB.Storage[MODULE]
		local c = s and s[KEY]
		if type(c) == "table" and type(c.items) == "table" then
			prices = {}
			for _, b in ipairs(c.items) do
				for d, rows in pairs(type(b) == "table" and b or {}) do
					if type(d) == "number" and type(rows) == "table" then
						for _, e in ipairs(rows) do
							if type(e) == "table" and type(e[2]) == "number" then
								for k, v in pairs(e) do
									if type(k) ~= "number" or k > 4 then
										if type(v) == "string" and v:match("^%w+:%d+") then prices[e[2]] = v end
									end
								end
							end
						end
					end
				end
			end
		end
	end
	return (prices and prices[id]) or SNAPSHOT[id]
end

local GetItemIconByID = (C_Item and C_Item.GetItemIconByID) or _G.GetItemIcon
local function iconOf(id)
	if not GetItemIconByID then return nil end
	local ok, t = pcall(GetItemIconByID, id)
	return ok and t or nil
end

-- 원본이 가격 줄("상인: 가격")을 따로 넣는 아이템 (상인 창을 연 뒤 저장한 가격)
local function originalPrice(id)
	local A = _G.AtlasLoot
	local V = A and A.Data and A.Data.VendorPrice
	if not (V and V.ItemHasVendorPrice) then return false end
	local ok, has = pcall(V.ItemHasVendorPrice, id)
	return ok and has and true or false
end

-- 툴팁 한 줄 (아이템이 이 상인 것이 아니면 nil). 원본이 가격 줄을 넣는 아이템이면 가격은 뺀다
function ns.VendorLine(id)
	local price = type(id) == "number" and priceOf(id)
	if not price then return nil end
	local cost = {}
	if originalPrice(id) then price = "" end
	for typ, n in price:gmatch("([^:]+):(%d+)") do
		local item = typ == "TUF" and REAL or tonumber(typ)
		local tex = item and iconOf(item)
		tinsert(cost, (tex and ("|T"..tex..":0|t") or "").."|cFFffffff"..n.."|r")
	end
	local line = "|A:Auctioneer:0:0|a |cFF00ccff"..L.VENDOR_UNDERMINE.."|r"
	return #cost > 0 and (line.."  "..table.concat(cost, " ")) or line
end

local function secret(v) return issecretvalue and issecretvalue(v) end

function ns.VendorTooltip(tt)
	if not ns.SourceTip or not ns.SourceTip.Enabled() then return end
	if tt.IsForbidden and tt:IsForbidden() then return end
	if not tt.GetItem then return end
	local ok, _, link = pcall(tt.GetItem, tt)
	if not ok or type(link) ~= "string" or secret(link) then return end
	local line = ns.VendorLine(tonumber(link:match("item:(%d+)")))
	if line then tt:AddLine(line) end
end

-- 원본 AtlasLoot 의 아이템 툴팁 훅 (원본 출처 줄과 같은 때, 같은 툴팁들에)
local A = _G.AtlasLoot
if A and A.Tooltip and A.Tooltip.AddHookFunction then
	A.Tooltip:AddHookFunction("OnTooltipSetItem", ns.VendorTooltip)
end
