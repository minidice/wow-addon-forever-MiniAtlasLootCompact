-- 설정 창: 창 모양, 아이템 툴팁 (Compact / 기본), 던전 공용 도안 규칙 보기, 미니맵 버튼, 원본 미니맵 버튼 숨기기, 창 배율, 모서리 끌기 (창 크기 / 배율), 창 위치.
-- 큰 창의 "설정" 버튼이나 /alk 설정 (/alk options) 으로 연다. 바꾸면 바로 저장된다 (창 모양만 /reload 후).
-- 줄마다: 왼쪽 이름, 오른쪽 버튼들 (고른 쪽이 눌린 모양, UI.Button 의 SetOn).
local _, ns = ...
local UI, L = ns.UI, ns.L
local C = UI.C

local Options = {}
ns.Options = Options

local W, ROW = 380, 30
local win, rules
local refreshers = {}

local function db() return MiniAtlasLootCompactDB or {} end

-- 한 줄: 이름 + 버튼들. choices = { { label, onClick, isOn() }, ... }
local function Row(parent, y, label, choices)
	local text = UI.Text(parent, 12, C.text)
	text:SetPoint("TOPLEFT", 18, y - 4)
	text:SetText(label)
	local prev
	local buttons = {}
	for i = #choices, 1, -1 do
		local ch = choices[i]
		local b = UI.Button(parent, ch.width or 64, 20, ch[1], 11)
		if prev then b:SetPoint("RIGHT", prev, "LEFT", -4, 0) else b:SetPoint("TOPRIGHT", -16, y) end
		b:SetScript("OnClick", function()
			ch[2]()
			Options.Refresh()
		end)
		b.isOn = ch[3]
		buttons[#buttons + 1] = b
		prev = b
	end
	refreshers[#refreshers + 1] = function()
		for _, b in ipairs(buttons) do
			if b.isOn then b:SetOn(b.isOn() and true or false) end
		end
	end
	return text, buttons
end

-- 던전 공용 도안 규칙 창: 도안 목록이 보스마다 하나하나 확인한 것이 아니라 규칙으로 만든 것이라는 설명 (L.RECIPE_RULES)
local RW = 470
local function BuildRules()
	rules = UI.Window("MiniAtlasLootCompactRecipeRules", RW, 0, L.RECIPE_RULES_TITLE, 30)
	local Y = rules.top or 0
	rules:SetPoint("CENTER")
	rules:SetFrameStrata("DIALOG")
	rules:SetToplevel(true)
	rules:SetClampedToScreen(true)
	rules:SetMovable(true)
	rules:EnableMouse(true)
	rules:RegisterForDrag("LeftButton")
	rules:SetScript("OnDragStart", rules.StartMoving)
	rules:SetScript("OnDragStop", rules.StopMovingOrSizing)
	tinsert(UISpecialFrames, "MiniAtlasLootCompactRecipeRules")
	local text = UI.Text(rules, 12, C.text)
	text:SetPoint("TOPLEFT", 18, -(40 + Y))
	text:SetWidth(RW - 36)
	text:SetJustifyV("TOP")
	if text.SetWordWrap then text:SetWordWrap(true) end
	if text.SetSpacing then text:SetSpacing(2) end
	text:SetText(L.RECIPE_RULES)
	rules.text = text
	-- 글 높이에 맞춘 창 높이 (높이를 못 재면 넉넉히)
	local ok, h = pcall(text.GetStringHeight, text)
	h = (ok and type(h) == "number" and h > 0) and h or 400
	text:SetHeight(h)
	rules:SetSize(RW, 40 + Y + h + 24)
	rules:Hide()
end

function Options.ToggleRules(show)
	if not rules then BuildRules() end
	if show == nil then show = not rules:IsShown() end
	if show then rules:Show() else rules:Hide() end
end

function Options.RulesFrame() return rules end

local function Build()
	local rows = 8
	win = UI.Window("MiniAtlasLootCompactOptions", W, 0, L.OPTIONS_TITLE, 30) -- 단순 모양의 제목 띠는 30px
	local Y = win.top or 0
	win:SetSize(W, 54 + Y + rows * ROW + 46)
	win:SetPoint("CENTER")
	win:SetFrameStrata("DIALOG")
	win:SetToplevel(true)
	win:SetClampedToScreen(true)
	win:SetMovable(true)
	win:EnableMouse(true)
	win:RegisterForDrag("LeftButton")
	win:SetScript("OnDragStart", win.StartMoving)
	win:SetScript("OnDragStop", win.StopMovingOrSizing)
	tinsert(UISpecialFrames, "MiniAtlasLootCompactOptions") -- ESC 로 닫기
	win:Hide()

	local y = -(36 + Y)
	-- 창 모양 (/reload 후)
	Row(win, y, L.OPT_SKIN, {
		{ L.OPT_SKIN_NATIVE, function() ns.SetSkin("native") end, function() return db().skin ~= "flat" end, width = 76 },
		{ L.OPT_SKIN_FLAT, function() ns.SetSkin("flat") end, function() return db().skin == "flat" end },
	})
	y = y - ROW
	-- 아이템 툴팁: Compact (출처 줄 한글 + 던전 공용 도안 "보스 공용" 한 줄) / 기본 (원본 그대로). SourceTip.lua
	Row(win, y, L.OPT_TIP, {
		{ L.OPT_TIP_COMPACT, function() ns.SourceTip.Set(true) end, function() return db().sourceTip ~= false end, width = 76 },
		{ L.OPT_TIP_DEFAULT, function() ns.SourceTip.Set(false) end, function() return db().sourceTip == false end },
	})
	y = y - ROW
	-- 던전 공용 도안: 규칙 보기 (따로 뜨는 글 창)
	Row(win, y, L.DUNGEON_RECIPES, {
		{ L.OPT_RULES, function() Options.ToggleRules() end, nil, width = 76 },
	})
	y = y - ROW
	-- 미니맵 버튼
	Row(win, y, L.OPT_MINIMAP, {
		{ L.OPT_ON, function() ns.SetMinimapShown(true) end, function() return not (db().minimap and db().minimap.hide) end },
		{ L.OPT_OFF, function() ns.SetMinimapShown(false) end, function() return db().minimap and db().minimap.hide end },
	})
	y = y - ROW
	-- 원본 AtlasLoot 미니맵 버튼
	Row(win, y, L.OPT_ORIG_ICON, {
		{ L.OPT_HIDE, function() ns.SetOriginalIconHidden(true) end, function() return db().hideOriginalIcon end },
		{ L.OPT_SHOW, function() ns.SetOriginalIconHidden(false) end, function() return not db().hideOriginalIcon end },
	})
	y = y - ROW
	-- 창 배율: 1.00 [-] [+]
	local _, sb = Row(win, y, L.OPT_SCALE, {
		{ "-", function() ns.SetScale((db().scale or 1) - 0.05) end, nil, width = 28 },
		{ "+", function() ns.SetScale((db().scale or 1) + 0.05) end, nil, width = 28 },
	})
	local scaleText = UI.Text(win, 12, C.gold, "CENTER")
	scaleText:SetWidth(44)
	scaleText:SetPoint("RIGHT", sb[2], "LEFT", -4, 0) -- sb = { +, - } (오른쪽부터 만든다), - 버튼 바로 왼쪽
	refreshers[#refreshers + 1] = function() scaleText:SetText(string.format("%.2f", db().scale or 1)) end
	y = y - ROW
	-- 창 오른쪽 아래 모서리를 끌면: 창 크기 (가로·세로, 배율 그대로, 기본) / 배율
	Row(win, y, L.OPT_GRIP, {
		{ L.OPT_GRIP_SIZE, function() ns.SetGripMode("size") end, function() return db().gripMode ~= "scale" end },
		{ L.OPT_GRIP_SCALE, function() ns.SetGripMode("scale") end, function() return db().gripMode == "scale" end },
	})
	y = y - ROW
	-- 창 위치
	Row(win, y, L.OPT_POS, {
		{ L.OPT_RESET, function() ns.ResetPosition() end, nil, width = 76 },
	})
	y = y - ROW

	-- 창 모양 안내 + 지금 적용 (/reload)
	local note = UI.Text(win, 11, C.sub)
	note:SetPoint("TOPLEFT", 18, y - 6)
	note:SetSize(W - 18 - 110, 28) -- 두 줄까지 (오른쪽은 지금 적용 버튼)
	note:SetJustifyV("TOP")
	note:SetText(L.OPT_SKIN_NOTE)
	if note.SetWordWrap then note:SetWordWrap(true) end
	local reload = UI.Button(win, 84, 22, L.OPT_RELOAD, 11)
	reload:SetPoint("TOPRIGHT", -16, y - 6)
	reload:SetScript("OnClick", function() if ReloadUI then ReloadUI() end end)
	win.reload = reload
	win:SetScript("OnShow", function() Options.Refresh() end)
end

function Options.Refresh()
	if not win then return end
	for _, f in ipairs(refreshers) do f() end
end

function Options.Toggle(show)
	if not win then Build() end
	if show == nil then show = not win:IsShown() end
	if show then win:Show() Options.Refresh() else win:Hide() end
end

function Options.Frame() return win end
