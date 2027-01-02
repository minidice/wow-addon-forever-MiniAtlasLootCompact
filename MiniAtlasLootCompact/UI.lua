-- 화면 부품: 글꼴, 색, 스크롤 목록
local _, ns = ...
local UI = {}
ns.UI = UI

local CreateFrame = CreateFrame
local floor, max, min = math.floor, math.max, math.min

-- 영어 클라이언트의 기본 글꼴(Friz Quadrata)에는 한글이 없어서 한글 글꼴을 직접 지정한다.
local FONT_CANDIDATES = { "Fonts\\2002.TTF", "Fonts\\2002B.TTF", "Fonts\\K_Pagetext.TTF", "Fonts\\K_Damage.TTF" }
local fontPath
function UI.FontPath()
	if fontPath then return fontPath end
	-- 영어 화면은 게임 기본 글꼴 그대로
	if not ns.KO then fontPath = STANDARD_TEXT_FONT return fontPath end
	local probe = UIParent:CreateFontString(nil, "OVERLAY")
	for _, path in ipairs(FONT_CANDIDATES) do
		local ok = probe:SetFont(path, 12, "")
		if ok == nil then ok = probe:GetFont() == path end
		if ok then fontPath = path break end
	end
	fontPath = fontPath or STANDARD_TEXT_FONT
	return fontPath
end

function UI.SetFont(fs, size, flags)
	fs:SetFont(UI.FontPath(), size, flags or "")
end

-- 색
UI.C = {
	bg       = { 0.06, 0.06, 0.07, 0.96 },
	panel    = { 0.10, 0.10, 0.12, 1 },
	title    = { 0.03, 0.03, 0.04, 1 },
	line     = { 0.25, 0.22, 0.16, 1 },
	gold     = { 1.00, 0.82, 0.00, 1 },
	text     = { 0.93, 0.93, 0.93, 1 },
	sub      = { 0.55, 0.55, 0.58, 1 },
	header   = { 0.85, 0.68, 0.35, 1 },
	hover    = { 1, 1, 1, 0.07 },
	select   = { 1.00, 0.82, 0.00, 0.16 },
	selectBar= { 1.00, 0.82, 0.00, 1 },
	new      = { 0.40, 0.85, 1.00, 1 },
}
local C = UI.C

function UI.Solid(parent, layer, c, sub)
	local t = parent:CreateTexture(nil, layer or "BACKGROUND", nil, sub or 0)
	t:SetColorTexture(c[1], c[2], c[3], c[4] or 1)
	return t
end

function UI.Text(parent, size, c, justify, flags)
	local fs = parent:CreateFontString(nil, "OVERLAY")
	UI.SetFont(fs, size, flags)
	fs:SetTextColor(c[1], c[2], c[3], c[4] or 1)
	fs:SetJustifyH(justify or "LEFT")
	fs:SetJustifyV("MIDDLE")
	if fs.SetWordWrap then fs:SetWordWrap(false) end
	return fs
end

-- 테두리 1px 패널
function UI.Panel(parent, c)
	local f = CreateFrame("Frame", nil, parent)
	f.bg = UI.Solid(f, "BACKGROUND", c or C.panel)
	f.bg:SetAllPoints()
	local function edge(p1, p2, w, h)
		local t = UI.Solid(f, "BORDER", C.line)
		t:SetPoint(p1) t:SetPoint(p2)
		if w then t:SetWidth(w) else t:SetHeight(h) end
	end
	edge("TOPLEFT", "TOPRIGHT", nil, 1)
	edge("BOTTOMLEFT", "BOTTOMRIGHT", nil, 1)
	edge("TOPLEFT", "BOTTOMLEFT", 1, nil)
	edge("TOPRIGHT", "BOTTOMRIGHT", 1, nil)
	return f
end

-- ---------------------------------------------------------------------------
-- 창 모양 (스킨): "native" = 게임 창 템플릿 (금테 창, 움푹한 칸, 위쪽 탭, 검색창, 빨간 버튼)
--                 "flat"   = 색 상자 (예전 모양)
-- MiniAtlasLootCompactDB.skin 으로 고르고 (/alk 스킨), 창을 처음 만들 때 정해진다 (/reload 후 적용).
-- 템플릿이 없거나 기대한 부품이 없는 클라이언트에서는 그 부품만 flat 으로 그린다. 백드롭 API 는 쓰지 않는다.
-- 부품은 모두 같은 모양으로 쓴다: 버튼은 b.text (글자), b:SetOn(켜짐), 검색창은 box.hint, box.clear.
-- ---------------------------------------------------------------------------
UI.skin = "native"
function UI.IsNative() return UI.skin == "native" end

local function isTable(v) return type(v) == "table" end

-- 템플릿 프레임. 스킨이 flat 이거나 만들 수 없으면 nil
local function fromTemplate(kind, name, parent, template)
	if not UI.IsNative() then return nil end
	local ok, f = pcall(CreateFrame, kind, name, parent, template)
	if ok and isTable(f) then return f end
end

-- 템플릿 버튼용 글꼴 객체 (UI.SetFont 와 같은 글꼴, 색 포함). 버튼은 마우스를 올리거나 눌린 모양이 바뀔 때마다
-- 템플릿 글꼴(GameFontNormal 등)을 다시 입히므로 SetFont 대신 글꼴 객체를 바꿔 낀다. CreateFont 가 없으면 nil
local fontObjects = {}
local function fontObject(size, c)
	if not CreateFont then return nil end
	local key = size..":"..c[1]..":"..c[2]..":"..c[3]
	if not fontObjects[key] then
		local n = 0
		for _ in pairs(fontObjects) do n = n + 1 end
		local f = CreateFont("MiniAtlasLootCompactFont"..(n + 1))
		if not f then return nil end
		f:SetFont(UI.FontPath(), size, "")
		f:SetTextColor(c[1], c[2], c[3])
		fontObjects[key] = f
	end
	return fontObjects[key]
end
local function useFont(b, which, obj)
	if obj and b[which] then pcall(b[which], b, obj) end
end

-- 템플릿 버튼의 글자 (없으면 nil)
local function buttonText(b)
	local ok, fs = pcall(b.GetFontString, b)
	if ok and isTable(fs) then return fs end
end

-- 창. 반환한 창의 f.top = 제목 줄 아래 내용이 시작하는 높이 (flat 은 0)
function UI.Window(name, w, h, title, band)
	local f = fromTemplate("Frame", name, UIParent, "ButtonFrameTemplate")
	if f and isTable(f.CloseButton) then
		if ButtonFrameTemplate_HidePortrait then pcall(ButtonFrameTemplate_HidePortrait, f) end
		if ButtonFrameTemplate_HideButtonBar then pcall(ButtonFrameTemplate_HideButtonBar, f) end
		if isTable(f.Inset) then f.Inset:Hide() end -- 칸은 따로 만든다
		local tc = f.TitleContainer
		local t = (isTable(tc) and isTable(tc.TitleText) and tc.TitleText) or (isTable(f.TitleText) and f.TitleText)
		if t then
			UI.SetFont(t, 13)
			t:SetText(title)
		end
		f:SetSize(w, h)
		f.native, f.top = true, 22
		return f
	end
	if f then f:Hide() end
	f = CreateFrame("Frame", name, UIParent)
	f:SetSize(w, h)
	local bg = UI.Solid(f, "BACKGROUND", C.bg)
	bg:SetAllPoints()
	local titleBg = UI.Solid(f, "BORDER", C.title)
	titleBg:SetPoint("TOPLEFT") titleBg:SetPoint("TOPRIGHT") titleBg:SetHeight(band or 56) -- 단순 모양의 위쪽 띠
	local border = UI.Panel(f, { 0, 0, 0, 0 })
	border:SetAllPoints()
	border:SetFrameLevel(f:GetFrameLevel())
	local t = UI.Text(f, 13, C.gold)
	t:SetPoint("TOPLEFT", 14, -10)
	t:SetText(title)
	f.titleText = t -- 단순 모양의 제목 (부르는 쪽이 옮길 수 있다)
	local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
	close:SetPoint("TOPRIGHT", -2, -2)
	f.top = 0
	return f
end

-- 칸 (움푹한 판)
function UI.Inset(parent)
	local f = fromTemplate("Frame", nil, parent, "InsetFrameTemplate")
	if f and (isTable(f.Bg) or isTable(f.NineSlice)) then return f end
	if f then f:Hide() end
	return UI.Panel(parent)
end

-- 켜고 끄는 버튼 (보기 전환, 진영 등) 과 보통 버튼
function UI.Button(parent, w, h, label, size)
	local b = fromTemplate("Button", nil, parent, "UIPanelButtonTemplate")
	local fs = b and (b:SetText(label or "") or true) and buttonText(b)
	if fs then
		b:SetSize(w, math.max(h, 22))
		UI.SetFont(fs, size or 11)
		b.text = fs
		local onFont, offFont = fontObject(size or 11, C.gold), fontObject(size or 11, C.text)
		function b:SetOn(on)
			if on then self:LockHighlight() else self:UnlockHighlight() end
			local obj = on and onFont or offFont
			if obj then
				-- 보통·마우스 올림·꺼짐 모두 같은 글꼴 (템플릿이 마우스를 올릴 때 색을 바꾸지 않게)
				useFont(self, "SetNormalFontObject", obj)
				useFont(self, "SetHighlightFontObject", obj)
				useFont(self, "SetDisabledFontObject", obj)
			else
				local c = on and C.gold or C.text
				self.text:SetTextColor(c[1], c[2], c[3])
			end
		end
		b:SetOn(false)
		return b
	end
	if b then b:Hide() end
	b = CreateFrame("Button", nil, parent)
	b:SetSize(w, h)
	b.bg = UI.Solid(b, "BACKGROUND", { 1, 1, 1, 0.06 })
	b.bg:SetAllPoints()
	b.text = UI.Text(b, size or 11, C.sub, "CENTER")
	b.text:SetAllPoints()
	b.text:SetText(label or "")
	function b:SetOn(on)
		local c = on and C.gold or C.sub
		self.text:SetTextColor(c[1], c[2], c[3])
		if on then self.bg:SetColorTexture(C.select[1], C.select[2], C.select[3], C.select[4])
		else self.bg:SetColorTexture(1, 1, 1, 0.06) end
	end
	b:SetScript("OnEnter", function(self) if not self.on then self.bg:SetColorTexture(1, 1, 1, 0.14) end end)
	b:SetScript("OnLeave", function(self) if not self.on then self.bg:SetColorTexture(1, 1, 1, 0.06) end end)
	local setOn = b.SetOn
	function b:SetOn(on) self.on = on and true or false setOn(self, on) end
	return b
end

-- 1px 테두리 (펼침 메뉴 상자, 숫자 칸)
local function boxEdges(f)
	local c = UI.IsNative() and { 0.50, 0.42, 0.26, 1 } or C.line
	for _, e in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
		local t = UI.Solid(f, "BORDER", c)
		t:SetPoint(e[1]) t:SetPoint(e[2])
		if e[1]:sub(1, 3) == e[2]:sub(1, 3) then t:SetHeight(1) else t:SetWidth(1) end
	end
end

-- 두 자리 숫자 칸 (착용 레벨). onChange = 사람이 고쳤을 때만. box:Value() = 숫자 또는 nil
function UI.NumberBox(parent, w, onChange)
	local box = CreateFrame("EditBox", nil, parent)
	box:SetSize(w, UI.IsNative() and 22 or 18)
	box:SetAutoFocus(false)
	box:SetNumeric(true)
	box:SetMaxLetters(2)
	box:SetJustifyH("CENTER")
	UI.SetFont(box, 12)
	box:SetTextColor(1, 1, 1)
	UI.Solid(box, "BACKGROUND", { 0, 0, 0, 0.55 }):SetAllPoints()
	boxEdges(box)
	box:SetScript("OnTextChanged", function(_, user) if user then onChange() end end)
	box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
	box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
	function box:Value()
		local n = tonumber(self:GetText())
		return n and n > 0 and n or nil
	end
	return box
end

-- 펼침 메뉴 상자: [이름        ▼]. 누르는 버튼과 달라 보이게 어두운 칸에 글자는 왼쪽, 화살표는 오른쪽.
-- d.text = 글자, d:SetOn(고른 것이 기본이 아님), d:SetOpen(펼침)
function UI.Dropdown(parent, w)
	local d = CreateFrame("Button", nil, parent)
	d:SetSize(w, UI.IsNative() and 22 or 18)
	d.bg = UI.Solid(d, "BACKGROUND", { 0, 0, 0, 0.55 })
	d.bg:SetAllPoints()
	boxEdges(d)
	d.arrow = d:CreateTexture(nil, "OVERLAY")
	d.arrow:SetTexture("Interface\\ChatFrame\\ChatFrameExpandArrow") -- 오른쪽을 보는 화살표를 돌려 쓴다
	d.arrow:SetSize(14, 14)
	d.arrow:SetPoint("RIGHT", -5, 0)
	d.text = UI.Text(d, 12, C.text)
	d.text:SetPoint("LEFT", 8, 0)
	d.hl = UI.Solid(d, "BACKGROUND", C.hover, 1)
	d.hl:SetAllPoints()
	d.hl:Hide()
	d:SetScript("OnEnter", function(self) self.hl:Show() end)
	d:SetScript("OnLeave", function(self) self.hl:Hide() end)
	function d:SetOn(on)
		local c = on and C.gold or C.text
		self.text:SetTextColor(c[1], c[2], c[3])
	end
	function d:SetOpen(open)
		self.open = open and true or false
		self.arrow:SetRotation((open and 1 or -1) * math.pi / 2)
	end
	d:SetOpen(false)
	return d
end

-- 위쪽 탭
function UI.Tab(parent, label)
	local b = fromTemplate("Button", nil, parent, "PanelTopTabButtonTemplate")
	local fs = b and (b:SetText(label) or true) and buttonText(b)
	if fs then
		UI.SetFont(fs, 12)
		if PanelTemplates_TabResize then pcall(PanelTemplates_TabResize, b, 12) end
		b.text = fs
		local onFont, offFont = fontObject(12, C.text), fontObject(12, C.gold)
		function b:SetOn(on)
			local f = on and PanelTemplates_SelectTab or PanelTemplates_DeselectTab
			if f then pcall(f, self) end
			-- 선택/해제가 템플릿 글꼴(10px)을 다시 입히므로 우리 글꼴로 되돌린다 (선택 = 흰색, 나머지 = 금색, 게임 탭과 같은 색)
			useFont(self, "SetDisabledFontObject", onFont)
			useFont(self, "SetNormalFontObject", offFont)
			useFont(self, "SetHighlightFontObject", fontObject(12, C.text))
		end
		b.native = true
		return b
	end
	if b then b:Hide() end
	b = CreateFrame("Button", nil, parent)
	b:SetSize(84, 26)
	b.bg = UI.Solid(b, "BACKGROUND", { 1, 1, 1, 0.06 })
	b.bg:SetAllPoints()
	b.bar = UI.Solid(b, "ARTWORK", C.selectBar)
	b.bar:SetPoint("BOTTOMLEFT") b.bar:SetPoint("BOTTOMRIGHT") b.bar:SetHeight(2)
	b.text = UI.Text(b, 12, C.sub, "CENTER")
	b.text:SetAllPoints()
	b.text:SetText(label)
	function b:SetOn(on)
		local c = on and C.gold or C.sub
		self.text:SetTextColor(c[1], c[2], c[3])
		if on then self.bg:SetColorTexture(C.select[1], C.select[2], C.select[3], C.select[4]) self.bar:Show()
		else self.bg:SetColorTexture(1, 1, 1, 0.06) self.bar:Hide() end
	end
	return b
end

-- 검색창: box.hint = 빈 칸일 때 글자, box.clear = 지우기 버튼 (스크립트는 부르는 쪽이 단다)
function UI.SearchBox(parent, width, hintText)
	local box = fromTemplate("EditBox", nil, parent, "SearchBoxTemplate")
	if box and isTable(box.Instructions) and isTable(box.clearButton) then
		box:SetSize(width, 22)
		box:SetAutoFocus(false)
		UI.SetFont(box, 12)
		UI.SetFont(box.Instructions, 12)
		box.Instructions:SetText(hintText)
		box.hint, box.clear = box.Instructions, box.clearButton
		box.native = true
		return box
	end
	if box then box:Hide() end
	box = CreateFrame("EditBox", nil, parent)
	box:SetSize(width, 22)
	box:SetAutoFocus(false)
	box:SetTextInsets(8, 22, 0, 0)
	UI.SetFont(box, 12)
	box:SetTextColor(1, 1, 1)
	local bg = UI.Solid(box, "BACKGROUND", { 1, 1, 1, 0.07 })
	bg:SetAllPoints()
	local hint = UI.Text(box, 12, C.sub)
	hint:SetPoint("LEFT", 8, 0)
	hint:SetText(hintText)
	box.hint = hint
	local x = CreateFrame("Button", nil, box)
	x:SetSize(20, 20)
	x:SetPoint("RIGHT", -1, 0)
	x.text = UI.Text(x, 13, C.sub, "CENTER")
	x.text:SetAllPoints()
	x.text:SetText(ns.L.CLEAR_MARK)
	x:SetScript("OnEnter", function(self) self.text:SetTextColor(1, 1, 1) end)
	x:SetScript("OnLeave", function(self) self.text:SetTextColor(C.sub[1], C.sub[2], C.sub[3]) end)
	x:Hide()
	box.clear = x
	return box
end

-- ---------------------------------------------------------------------------
-- 스크롤 목록: 행을 재사용하고 마우스 휠과 스크롤바로 움직인다.
--   list = UI.List(parent, rowHeight, createRow(row), updateRow(row, data, index))
--   list:SetData(t), list:Refresh(), list:ScrollTo(index)
-- ---------------------------------------------------------------------------
function UI.List(parent, rowHeight, createRow, updateRow)
	local list = CreateFrame("Frame", nil, parent)
	list.rowHeight, list.rows, list.data, list.offset = rowHeight, {}, {}, 0
	list:EnableMouseWheel(true)

	local bar = CreateFrame("Slider", nil, list)
	bar:SetWidth(6)
	bar:SetPoint("TOPRIGHT", -2, -2)
	bar:SetPoint("BOTTOMRIGHT", -2, 2)
	bar:SetOrientation("VERTICAL")
	bar:SetMinMaxValues(0, 0)
	bar:SetValueStep(1)
	if bar.SetObeyStepOnDrag then bar:SetObeyStepOnDrag(true) end
	local track = UI.Solid(bar, "BACKGROUND", { 1, 1, 1, 0.05 })
	track:SetAllPoints()
	local thumb = bar:CreateTexture(nil, "OVERLAY")
	thumb:SetColorTexture(C.gold[1], C.gold[2], C.gold[3], 0.55)
	thumb:SetSize(6, 40)
	bar:SetThumbTexture(thumb)
	list.bar = bar

	local function visibleCount()
		return max(1, floor((list:GetHeight() or rowHeight) / rowHeight))
	end

	function list:Refresh()
		local n = visibleCount()
		local total = #self.data
		local maxOffset = max(0, total - n)
		if self.offset > maxOffset then self.offset = maxOffset end
		if self.offset < 0 then self.offset = 0 end
		for i = 1, n do
			local row = self.rows[i]
			if not row then
				row = CreateFrame("Button", nil, self)
				row:SetHeight(rowHeight)
				row:SetPoint("TOPLEFT", 0, -(i - 1) * rowHeight)
				row:SetPoint("RIGHT", self, "RIGHT", -10, 0)
				row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
				createRow(row)
				self.rows[i] = row
			end
			local index = self.offset + i
			local d = self.data[index]
			if d then
				row.data, row.dataIndex = d, index
				updateRow(row, d, index)
				row:Show()
			else
				row.data = nil
				row:Hide()
			end
			UI.RefreshHover(row)
		end
		for i = n + 1, #self.rows do self.rows[i]:Hide() end
		self.updating = true
		bar:SetMinMaxValues(0, maxOffset)
		bar:SetValue(self.offset)
		self.updating = false
		if maxOffset > 0 then bar:Show() else bar:Hide() end
	end

	function list:SetData(t, keepOffset)
		self.data = t or {}
		if not keepOffset then self.offset = 0 end
		self:Refresh()
	end

	-- index 가 보이도록 스크롤
	function list:ScrollTo(index)
		local n = visibleCount()
		if index <= self.offset then
			self.offset = index - 1
		elseif index > self.offset + n then
			self.offset = index - n
		end
		self:Refresh()
	end

	list:SetScript("OnMouseWheel", function(self, delta)
		self.offset = self.offset - delta * 3
		self:Refresh()
	end)
	bar:SetScript("OnValueChanged", function(_, value)
		if list.updating then return end
		value = floor(value + 0.5)
		if value ~= list.offset then
			list.offset = value
			list:Refresh()
		end
	end)
	list:SetScript("OnSizeChanged", function(self) self:Refresh() end)
	return list
end

-- 행 공통: 마우스 오버/선택 표시
function UI.RowBase(row)
	row.hl = UI.Solid(row, "BACKGROUND", C.hover, 1)
	row.hl:SetAllPoints()
	row.hl:Hide()
	row.sel = UI.Solid(row, "BACKGROUND", C.select, 2)
	row.sel:SetAllPoints()
	row.sel:Hide()
	row.selBar = UI.Solid(row, "ARTWORK", C.selectBar)
	row.selBar:SetPoint("TOPLEFT")
	row.selBar:SetPoint("BOTTOMLEFT")
	row.selBar:SetWidth(3)
	row.selBar:Hide()
	row:SetScript("OnEnter", function(self)
		-- 머리글은 강조하지 않는다. 눌러서 이동하는 머리글(go, 검색 결과)만 예외
		if self.data and (not self.data.header or self.data.go) then self.hl:Show() end
		if self.OnEnterExtra then self:OnEnterExtra() end
	end)
	row:SetScript("OnLeave", function(self)
		self.hl:Hide()
		GameTooltip:Hide()
	end)
end

-- 스크롤/다시 그리기로 마우스 아래 행의 내용이 바뀌면 OnEnter/OnLeave 가 다시 오지 않는다.
-- 그래서 강조와 툴팁을 지금 내용에 맞춰 다시 맞춘다. (RowBase 를 쓴 행/칸만 해당)
function UI.RefreshHover(row)
	if not row.hl then return end
	local d = row.data
	local over = d and row:IsShown() and row.IsMouseOver and row:IsMouseOver()
	local active = d and (not d.header or d.go)
	if over and active then row.hl:Show() else row.hl:Hide() end
	if GameTooltip.IsOwned and GameTooltip:IsOwned(row) then
		GameTooltip:Hide()
		if over and active and row.OnEnterExtra then row:OnEnterExtra() end
	end
end

function UI.SetSelected(row, on)
	if on then row.sel:Show() row.selBar:Show() else row.sel:Hide() row.selBar:Hide() end
end
