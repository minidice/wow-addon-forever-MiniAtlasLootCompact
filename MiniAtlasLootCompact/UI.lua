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
