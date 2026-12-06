-- 아이템 툴팁의 AtlasLoot 출처 줄("|cFF00ccff던전 - 보스 (드롭률%)|r")을 한글 이름으로 바꾼다.
-- 원본 Sources 기능은 끄지도 고치지도 않는다. 원본이 툴팁에 줄을 넣는 순간(AddLine) 그 줄의 글자만 바꾼다.
-- 그래서 원본 설정(켜기/끄기, 드롭률)을 그대로 따르고, 원본과 이 애드온 중 누가 먼저 툴팁에 붙든 상관없다.
-- 원본 Forever 신규 던전·보스는 한글 번역이 없어 영어로 나온다. 클래식 이름은 원본 번역으로 이미 한글이라 그대로 둔다 (한국어 클라이언트만).
-- 던전 공용 도안은 보스마다 나오는 출처 줄을 "보스 공용 - 던전, ..." 한 줄로 (아래 SourceTip.Shared, 영어 클라이언트도 영어로).
-- 툴팁 모양 Compact(기본값) / 기본(원본 그대로): 설정 창, /alk 툴팁 (또는 /alk tooltip) [compact|기본|default]
-- (MiniAtlasLootCompactDB.sourceTip: false 면 기본, 그 밖에는 Compact).
local _, ns = ...
local Data = ns.Data

local type, pairs, ipairs, pcall, tinsert, sort, format = type, pairs, ipairs, pcall, table.insert, table.sort, string.format

local SourceTip = {}
ns.SourceTip = SourceTip

-- 원본 Addons/Sources.lua 의 줄 서식 TT_F = "%s |cFF00ccff%s|r" 의 색 부분
local COLOR = "|cFF00ccff"
-- 원본이 출처 줄을 넣는 툴팁 (원본 Core/Tooltip.lua 의 HookTooltipList)
local TOOLTIPS = { "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2", "AtlasLootTooltip" }

local function trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end

-- 원본 이름(원본이 출처 줄에 쓰는 그대로) -> 한글. 긴 것부터 맞춰 본다 ("던전 - 보스" 가 "던전" 보다 먼저)
local names -- { {en, kr, iniOnly}, ... } 또는 nil (아직 못 만듦)

-- 원본 출처 줄의 이름은 ItemDB:GetNameData_UNSAFE = 칸:GetName(true), 칸:GetNameForItemTable(보스, true).
-- 색 코드가 든 이름("|cffC0C0C0법의 심판장:|r ...")도 출처 줄에는 그대로 찍히므로 색 코드는 지우지 않는다
local function aLName(f, c, ...)
	local ok, n = pcall(f, c, ...)
	if ok and type(n) == "string" and n ~= "" then return trim(n) end
end

function SourceTip.Build()
	local tab = Data.TAB_BY_KEY.dungeons
	-- 화면에서 보고 있는 탭은 건드리지 않게 따로 만든 Data 대리 객체로 읽는다
	local D = setmetatable({ tab = tab, MODULE = tab.module }, { __index = Data })
	if not D:IsLoaded() then return nil end
	local list, seen = {}, {}
	local function add(en, kr, iniOnly)
		if type(en) == "string" and type(kr) == "string" and en ~= "" and en ~= kr and not seen[en] then
			seen[en] = true
			tinsert(list, { en, kr, iniOnly })
		end
	end
	for _, d in ipairs(D:BuildContentList()) do
		if not d.header and not d.shared then -- 맨 아래 공용 목록 줄(열쇠 등)은 던전이 아니다
			local c = D:GetContent(d.key)
			local iniEn = c and aLName(c.GetName, c, true) or d.en
			for _, b in ipairs(D:BuildBossList(d.key)) do
				if not b.header and not b.added then
					local bossEn = c and aLName(c.GetNameForItemTable, c, b.index, true) or b.en
					-- 한쪽만 영어여도 줄 전체를 한 번에 바꾼다 (던전만 바뀌고 보스가 영어로 남지 않게)
					if (iniEn ~= d.kr or bossEn ~= b.kr) and bossEn then add(iniEn.." - "..bossEn, d.kr.." - "..b.kr) end
				end
			end
			add(iniEn, d.kr, true)
		end
	end
	sort(list, function(a, b) return #a[1] > #b[1] end)
	return list
end

-- 출처 줄 글자 바꾸기. 바꿀 것이 없으면 nil
-- 색 시작 바로 뒤에 원본 이름이 있고, 그 뒤가 끝 / 빈칸(" - ", " (", " <") / "|"(색 끝) / 줄바꿈일 때만 바꾼다.
-- 던전 이름만 맞은 경우는 뒤에 보스가 오지 않을 때만 (끝, "|", " (", " <", 줄바꿈): 다른 줄(필드 희귀몹 이름 등)의 앞부분을 바꾸지 않게
local function iniEnd(text, at)
	local two = text:sub(at, at + 1)
	local one = two:sub(1, 1)
	return one == "" or one == "|" or one == "\n" or two == " (" or two == " <"
end

function SourceTip.Translate(text)
	if type(text) ~= "string" or not text:find(COLOR, 1, true) then return nil end
	if not names then
		local ok, list = pcall(SourceTip.Build)
		if not ok then names = {} return nil end -- 목록을 못 만들면 이번 접속 동안은 원본 그대로 (툴팁마다 다시 하지 않게)
		names = list
		if not names then return nil end -- 원본 던전 모듈을 아직 안 불러옴. 다음 툴팁에서 다시
	end
	local out, pos, changed = {}, 1, false
	while true do
		local s, e = text:find(COLOR, pos, true)
		if not s then break end
		tinsert(out, text:sub(pos, e))
		pos = e + 1
		for _, n in ipairs(names) do
			local en = n[1]
			if text:sub(pos, pos + #en - 1) == en then
				local nxt = text:sub(pos + #en, pos + #en)
				if (nxt == "" or nxt == " " or nxt == "|" or nxt == "\n") and (not n[3] or iniEnd(text, pos + #en)) then
					tinsert(out, n[2])
					pos = pos + #en
					changed = true
					break
				end
			end
		end
	end
	if not changed then return nil end
	tinsert(out, text:sub(pos))
	return table.concat(out)
end

-- 던전 공용 도안 (Extra_Recipes.lua 가 있을 때): 원본은 도안 출처를 보스마다 한 줄("던전 - 보스")씩, 또는 "Drops in: 던전, ..." 으로 쓴다.
-- 한 던전 보스 아무나 떨구는 공용 도안이라 "보스 공용 - 던전, 던전, ..." 한 줄로 모은다 (던전 목록 순서).
--   도안 툴팁: 원본 전리품 아이콘 줄 가운데 첫 줄을 그 한 줄로, 나머지는 비운다
--   만들어지는 아이템 툴팁(도안 툴팁 안의 아이템 포함): 원본 전문기술 줄("대장기술 (80)") 아래 도안 출처 줄들을 그 한 줄로 (없으면 붙인다)
-- 툴팁 줄은 지울 수 없어서 남는 줄은 글자를 비운다. 이미 앞줄에 같은 줄이 있으면 또 쓰지 않는다
local LOOT_ICON = "|A:ParagonReputation_Bag:0:0|a " -- 원본 ICON_TEXTURE[1] (전리품)
local RECIPE_ICON = "|T134939:0|t "                -- 원본 RECIPE_ICON (도안 출처)

local function secret(v) return issecretvalue and issecretvalue(v) end

local function itemOf(tt)
	if not tt.GetItem then return nil end
	local ok, _, link = pcall(tt.GetItem, tt)
	if not ok or type(link) ~= "string" or secret(link) then return nil end
	return tonumber(link:match("item:(%d+)"))
end

-- 이 툴팁의 앞줄(1 ~ n-1)에 이미 mark 가 있나
local function written(name, n, mark)
	for i = 1, n - 1 do
		local fs = _G[name.."TextLeft"..i]
		local t = fs and fs.GetText and fs:GetText()
		if type(t) == "string" and not secret(t) and t:find(mark, 1, true) then return true end
	end
	return false
end

-- 바꿀 글자, 손대지 않으면 nil
function SourceTip.Shared(tt, text, name, n)
	if not ns.RecipeSharedPlaces or not name or not n then return nil end
	local item = itemOf(tt)
	if not item then return nil end
	local places = ns.RecipeSharedPlaces(item)
	if places then
		-- 도안 자체: 원본 전리품 아이콘 한 줄 ("던전 - 보스 (드롭률)" 또는 "Drops in: ...")
		if text:sub(1, #LOOT_ICON) ~= LOOT_ICON or text:find("\n", 1, true) or not text:find(COLOR, 1, true) then return nil end
		local mark = COLOR..format(ns.L.TIP_SHARED, places).."|r"
		if written(name, n, mark) then return "" end
		return LOOT_ICON.." "..mark
	end
	local recipe = ns.RecipeSharedByMade and ns.RecipeSharedByMade(item)
	places = recipe and ns.RecipeSharedPlaces(recipe)
	if not places then return nil end
	local mark = COLOR..format(ns.L.TIP_SHARED, places).."|r"
	-- 만들어지는 아이템이 원본 보스 표에 올라간 것 (가죽 투구 여섯 개 = 그 도안의 공용 드랍): 보스마다 나오는 전리품 줄을 "보스 공용" 한 줄로
	if text:sub(1, #LOOT_ICON) == LOOT_ICON then
		if text:find("\n", 1, true) or not text:find(COLOR, 1, true) then return nil end
		if written(name, n, mark) then return "" end
		return LOOT_ICON.." "..mark
	end
	-- 만들어지는 아이템: 원본 전문기술 줄 "|T아이콘|t |cFF00ccff대장기술 (80)[\n도안 출처 줄...]|r"
	if not text:match("^|T[^\n]-|t%s*|cFF00ccff") or text:sub(-2) ~= "|r" then return nil end
	local p = text:find("\n"..RECIPE_ICON, 1, true)
	local head = p and text:sub(1, p - 1) or text:sub(1, -3)
	if written(name, n, mark) then
		-- 위에 이미 "보스 공용" 이 있으면 도안 출처 줄만 뺀다
		return p and head.."|r" or nil
	end
	return head.."\n"..RECIPE_ICON.." "..mark.."|r"
end

function SourceTip.Enabled()
	local db = MiniAtlasLootCompactDB
	return not (db and db.sourceTip == false)
end

-- 툴팁:AddLine 뒤에: 방금 넣은 줄(마지막 왼쪽 글자)이 원본 출처 줄이면 한글로
local function translateLine(tt, text)
	if not SourceTip.Enabled() or type(text) ~= "string" then return end
	-- 인스턴스 안의 비밀 값(secret value)은 건드리지 않는다
	if secret(text) or not text:find(COLOR, 1, true) then return end
	local name = tt.GetName and tt:GetName()
	local n = name and tt.NumLines and tt:NumLines()
	local fs = n and _G[name.."TextLeft"..n]
	local cur = fs and fs:GetText()
	if cur == nil or secret(cur) or cur ~= text then return end
	local new = SourceTip.Shared(tt, text, name, n) or (ns.KO and SourceTip.Translate(text))
	if new then fs:SetText(new) end
end
-- 툴팁 안에서 오류가 나면 아이템에 마우스를 올릴 때마다 오류 창이 뜬다. 오류는 삼키고 원본 줄을 그대로 둔다
local function afterAddLine(tt, text)
	pcall(translateLine, tt, text)
end

local hooked = {}
function SourceTip.Hook()
	if not hooksecurefunc then return end
	for _, n in ipairs(TOOLTIPS) do
		local tt = _G[n]
		if type(tt) == "table" and not hooked[tt] and tt.AddLine then
			hooked[tt] = true
			hooksecurefunc(tt, "AddLine", afterAddLine)
		end
	end
end
SourceTip.Hook()

-- 툴팁 모양: true = Compact, false = 기본 (원본 그대로). 바꾼 뒤 새로 뜨는 툴팁부터
function SourceTip.Set(compact)
	local db = MiniAtlasLootCompactDB
	if not db then return end
	db.sourceTip = compact and true or false
	print("|cffffd100Mini AtlasLoot Compact|r "..(db.sourceTip and ns.L.TIP_ON or ns.L.TIP_OFF))
end

-- /alk 툴팁: 둘을 번갈아
function SourceTip.Toggle()
	SourceTip.Set(not SourceTip.Enabled())
end
