-- 아이템 툴팁의 AtlasLoot 출처 줄("|cFF00ccff던전 - 보스 (드롭률%)|r")을 한글 이름으로 바꾼다.
-- 원본 Sources 기능은 끄지도 고치지도 않는다. 원본이 툴팁에 줄을 넣는 순간(AddLine) 그 줄의 글자만 바꾼다.
-- 그래서 원본 설정(켜기/끄기, 드롭률)을 그대로 따르고, 원본과 이 애드온 중 누가 먼저 툴팁에 붙든 상관없다.
-- 원본 Forever 신규 던전·보스는 한글 번역이 없어 영어로 나온다. 클래식 이름은 원본 번역으로 이미 한글이라 그대로 둔다.
-- 한국어 클라이언트에서만. /alk 툴팁 (또는 /alk tooltip) 으로 끄고 켠다 (MiniAtlasLootCompactDB.sourceTip).
local _, ns = ...
local Data = ns.Data

local type, pairs, ipairs, pcall, tinsert, sort = type, pairs, ipairs, pcall, table.insert, table.sort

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

function SourceTip.Enabled()
	local db = MiniAtlasLootCompactDB
	return ns.KO and not (db and db.sourceTip == false)
end

-- 툴팁:AddLine 뒤에: 방금 넣은 줄(마지막 왼쪽 글자)이 원본 출처 줄이면 한글로
local function secret(v) return issecretvalue and issecretvalue(v) end
local function translateLine(tt, text)
	if not SourceTip.Enabled() or type(text) ~= "string" then return end
	-- 인스턴스 안의 비밀 값(secret value)은 건드리지 않는다
	if secret(text) then return end
	local new = SourceTip.Translate(text)
	if not new then return end
	local name = tt.GetName and tt:GetName()
	local fs = name and tt.NumLines and _G[name.."TextLeft"..tt:NumLines()]
	local cur = fs and fs:GetText()
	if cur ~= nil and not secret(cur) and cur == text then fs:SetText(new) end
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

-- /alk 툴팁: 켜기/끄기. 끈 뒤 새로 뜨는 툴팁부터 원본 그대로
function SourceTip.Toggle()
	local db = MiniAtlasLootCompactDB
	if not db then return end
	db.sourceTip = (db.sourceTip == false)
	print("|cffffd100Mini AtlasLoot Compact|r "..(db.sourceTip and ns.L.TIP_ON or ns.L.TIP_OFF))
end
