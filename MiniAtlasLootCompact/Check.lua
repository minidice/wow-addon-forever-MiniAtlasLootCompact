-- /alk 검수 : 보스·던전 한글 이름을 게임이 주는 이름과 맞춰 본다 (번역 확인용)
--   보스: NPC 번호로 툴팁을 만들면 서버가 그 NPC 이름을 클라이언트 언어로 보내준다 (Atlas 애드온과 같은 방법)
--   던전: 지역 이름(C_Map.GetAreaInfo)과 파티 찾기 목록(GetLFGDungeonInfo)
-- 결과는 채팅에 다른 것만 보여주고, 전부 SavedVariables(MiniAtlasLootCompactDB.nameCheck)에 남긴다.
-- 게임 텍스트 언어가 한국어여야 한글 이름이 온다. 인스턴스 안에서는 이름이 잠겨서(비밀 값) 못 읽는다.
local ADDON, ns = ...
local Data, T, plain = ns.Data, ns.T, ns.Plain

local type, pairs, ipairs, pcall, tostring, tonumber = type, pairs, ipairs, pcall, tostring, tonumber
local tinsert, format, sort = table.insert, string.format, table.sort

local Check = {}
ns.NameCheck = Check

local BATCH, STEP = 40, 0.2     -- 0.2초에 40명씩 묻는다
local WAIT, PASSES = 1.5, 6     -- 이름이 안 온 NPC 는 1.5초 뒤 다시, 최대 6번
local CHAT_MAX = 30             -- 채팅에는 다른 것 30개까지 (나머지는 파일에)
local LFG_MAX_ID = 4000

local function say(s) print("|cffffd100Mini AtlasLoot Compact|r "..s) end

-- ---------------------------------------------------------------------------
-- NPC 이름 받기
-- ---------------------------------------------------------------------------
local issecretvalue, canaccesstable = _G.issecretvalue, _G.canaccesstable
local function isSecret(v) return issecretvalue ~= nil and issecretvalue(v) == true end
local function readable(t) return type(t) == "table" and (canaccesstable == nil or canaccesstable(t) == true) end

-- 이름, 잠김 여부
local function cleanName(n)
	if isSecret(n) then return nil, true end
	if type(n) ~= "string" or n == "" or n == _G.UNKNOWN or n == _G.UNKNOWNOBJECT then return nil, false end
	return n, false
end

local scanTip
local function npcName(id)
	local link = format("unit:Creature-0-0-0-0-%d-0000000000", id)
	local CT = _G.C_TooltipInfo
	if CT and CT.GetHyperlink then
		local ok, data = pcall(CT.GetHyperlink, link)
		if ok and type(data) == "table" then
			if not readable(data) or not readable(data.lines) then return nil, true end
			local line = data.lines[1]
			if type(line) == "table" then
				if not readable(line) then return nil, true end
				local n, secret = cleanName(line.leftText)
				if n or secret then return n, secret end
			end
		end
	end
	-- C_TooltipInfo 가 없는 클라이언트: 숨긴 툴팁의 첫 줄
	if not scanTip then
		scanTip = CreateFrame("GameTooltip", "MiniAtlasLootCompactScanTip", UIParent, "GameTooltipTemplate")
	end
	scanTip:SetOwner(UIParent, "ANCHOR_NONE")
	scanTip:ClearLines()
	pcall(scanTip.SetHyperlink, scanTip, link)
	local n
	if (scanTip:NumLines() or 0) > 0 then
		local fs = _G["MiniAtlasLootCompactScanTipTextLeft1"]
		n = fs and fs:GetText()
	end
	scanTip:Hide()
	return cleanName(n)
end

-- ---------------------------------------------------------------------------
-- 우리 쪽 목록 (던전 탭 모듈). 화면에서 보고 있는 탭은 건드리지 않게 따로 만든 Data 대리 객체로 읽는다
-- ---------------------------------------------------------------------------
local function dungeonData()
	local tab = Data.TAB_BY_KEY.dungeons
	return setmetatable({ tab = tab, MODULE = tab.module }, { __index = Data })
end

local function collect(D)
	local bosses, byID, dungeons = {}, {}, {}
	for _, d in ipairs(D:BuildContentList()) do
		if not d.header and not d.shared then -- 맨 아래 공용 목록 줄(열쇠 등)은 던전이 아니다
			tinsert(dungeons, d)
			local c = D:GetContent(d.key)
			for i, b in ipairs(c and c.items or {}) do
				if type(b) == "table" and b.npcID then
					local en = type(b.name) == "string" and plain(b.name) or nil
					if not en then
						local ok, n = pcall(c.GetNameForItemTable, c, i, true)
						en = ok and type(n) == "string" and plain(n) or ("#"..i)
					end
					local ids = type(b.npcID) == "table" and b.npcID or { b.npcID }
					for _, id in ipairs(ids) do
						id = tonumber(id)
						-- 같은 NPC 가 두 던전에 나오면 처음 것만
						if id and id > 0 and not byID[id] then
							local e = { id = id, dungeon = d.kr, en = en, ours = Data.BossName(b, en), group = #ids > 1 }
							byID[id] = e
							tinsert(bosses, e)
						end
					end
				end
			end
		end
	end
	return bosses, dungeons
end

-- ---------------------------------------------------------------------------
-- 던전 이름: 지역 이름, 파티 찾기 목록
-- ---------------------------------------------------------------------------
local function lfgList()
	local list, names = {}, {}
	local get = _G.GetLFGDungeonInfo
	if type(get) ~= "function" then return list, names end
	for id = 1, LFG_MAX_ID do
		local ok, name, _, _, minLv, maxLv = pcall(get, id)
		if ok and type(name) == "string" and name ~= "" and not isSecret(name) then
			tinsert(list, format("%d / %s / %s-%s", id, name, tostring(minLv or "?"), tostring(maxLv or "?")))
			names[name] = true
		end
	end
	return list, names
end

local function checkDungeons(dungeons, lfgNames)
	local areaDiff, notInLFG = {}, {}
	local getArea = C_Map and C_Map.GetAreaInfo
	local hasLFG = next(lfgNames) ~= nil
	for _, d in ipairs(dungeons) do
		local lv = d.level and format("%s-%s", tostring(d.level[2] or d.level[1]), tostring(d.level[3] or "?")) or "?"
		if d.mapID and getArea then
			local ok, area = pcall(getArea, d.mapID)
			if ok and type(area) == "string" and area ~= "" then
				-- 수도원·첨탑처럼 "지역 - 구역" 이름은 앞부분이 지역 이름
				local ours = ns.AREA_KR[d.mapID] or d.kr
				if area ~= ours and d.kr:sub(1, #area) ~= area then
					tinsert(areaDiff, format("%s / %s / 우리: %s / 게임 지역: %s / 지역ID %d", d.key, d.en, d.kr, area, d.mapID))
				end
			end
		end
		if hasLFG and not lfgNames[d.kr] then
			tinsert(notInLFG, format("%s / %s / %s / Lv %s", d.key, d.en, d.kr, lv))
		end
	end
	return areaDiff, notInLFG
end

-- ---------------------------------------------------------------------------
-- 실행
-- ---------------------------------------------------------------------------
local runner

local function finish(job)
	runner:SetScript("OnUpdate", nil)
	Check.running = nil
	local same, diff, partial, missing, names = 0, {}, {}, {}, {}
	for _, e in ipairs(job.bosses) do
		if e.game then
			names[e.id] = e.game
			if e.game == e.ours then
				same = same + 1
			elseif e.ours:find(e.game, 1, true) then
				-- 묶음 보스("A / B")나 설명이 붙은 이름("벵의 영혼 <제5대 칸>")은 따로 (채팅엔 안 보임)
				tinsert(partial, e)
			else
				tinsert(diff, e)
			end
		else
			tinsert(missing, e)
		end
	end
	local lfg, lfgNames = lfgList()
	local areaDiff, notInLFG = checkDungeons(job.dungeons, lfgNames)

	local function line(e) return format("%s / %s / 우리: %s / 게임: %s / npc %d", e.dungeon, tostring(e.en), tostring(e.ours), tostring(e.game or "?"), e.id) end
	local out = {
		when = date and date("%Y-%m-%d %H:%M") or nil,
		locale = GetLocale and GetLocale() or nil,
		bossTotal = #job.bosses, bossSame = same,
		bossPartial = #partial, bossDiff = {}, bossPartialList = {}, bossNoAnswer = {},
		dungeonAreaDiff = areaDiff, dungeonNotInLFG = notInLFG,
		lfg = lfg,
		npcNames = names,
	}
	for _, e in ipairs(diff) do tinsert(out.bossDiff, line(e)) end
	for _, e in ipairs(missing) do tinsert(out.bossNoAnswer, line(e)) end
	for _, e in ipairs(partial) do tinsert(out.bossPartialList, line(e)) end
	local db = _G.MiniAtlasLootCompactDB
	if type(db) == "table" then db.nameCheck = out end
	Check.last = out

	if job.secret then say(ns.L.CHECK_SECRET) end
	say(format(ns.L.CHECK_DONE, #job.bosses, same, #partial, #diff, #missing))
	for i, e in ipairs(diff) do
		if i > CHAT_MAX then say(format(ns.L.CHECK_MORE, #diff - CHAT_MAX)) break end
		say(format("  %s · |cffff8080%s|r → |cff80ff80%s|r (%d)", e.dungeon, tostring(e.ours), e.game, e.id))
	end
	if #lfg > 0 then
		say(format(ns.L.CHECK_LFG, #notInLFG))
		for i, s in ipairs(notInLFG) do
			if i > CHAT_MAX then break end
			say("  "..s)
		end
	end
	if #areaDiff > 0 then
		say(format(ns.L.CHECK_AREA, #areaDiff))
		for i, s in ipairs(areaDiff) do
			if i > CHAT_MAX then break end
			say("  "..s)
		end
	end
	say(ns.L.CHECK_SAVED)
	return out
end

local function start(D)
	local bosses, dungeons = collect(D)
	local job = { bosses = bosses, dungeons = dungeons, queue = {}, pass = 1, wait = 0, tick = 0 }
	for _, e in ipairs(bosses) do tinsert(job.queue, e) end
	Check.job = job
	say(format(ns.L.CHECK_START, #bosses, #dungeons))
	runner = runner or CreateFrame("Frame")
	Check.frame = runner
	runner:SetScript("OnUpdate", function(_, elapsed)
		if job.wait > 0 then job.wait = job.wait - elapsed return end
		job.tick = job.tick - elapsed
		if job.tick > 0 then return end
		job.tick = STEP
		local n = 0
		while n < BATCH and #job.queue > 0 do
			local e = table.remove(job.queue)
			local name, secret = npcName(e.id)
			if secret then job.secret = true end
			if name then e.game = name end
			n = n + 1
		end
		if #job.queue == 0 then
			local left = {}
			for _, e in ipairs(job.bosses) do if not e.game then tinsert(left, e) end end
			if #left == 0 or job.pass >= PASSES or job.secret then return finish(job) end
			job.pass = job.pass + 1
			job.queue = left
			job.wait = WAIT
		end
	end)
end

function Check.Run()
	if Check.running then return say(ns.L.CHECK_BUSY) end
	if GetLocale and GetLocale() ~= "koKR" then say(format(ns.L.CHECK_LOCALE, tostring(GetLocale()))) end
	Check.running = true
	local D = dungeonData()
	D:Load(function(ok, err)
		if not ok then
			Check.running = nil
			return say(format(ns.L.CHECK_FAIL, tostring(err or "?")))
		end
		start(D)
	end)
end
