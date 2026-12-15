-- 수집품 탭: "미구현 세트" 페이지. 아직 Forever 에 공개되지 않은 클래식 세트를 "세트" 묶음 맨 끝 한 칸에 모은다.
--   * 클래식 티어 1·2·2.5·3: 원본은 티어 세트 페이지를 Forever 티어 1 로 바꿔 놓아서 원본 창에는 안 보인다 (세트 표 ItemSet.lua 에는 있다)
--   * 줄구룹 / 안퀴라즈: 원본 페이지(ZGSetsForever, AQSetsForever)를 목록에서 빼고 여기 줄로 둔다.
--     안퀴라즈 사원(40인) 세트는 티어 2.5 와 같은 세트라 한 줄
-- 세트 번호와 칸 번호는 원본 Collections/data.lua, data-forever.lua 그대로. 부위·이름은 원본과 게임이 준다.
-- 공개되면: 원본 티어 세트 페이지에 올라온 티어는 여기서 저절로 빠진다. 줄구룹/안퀴라즈는 ROWS 의 줄과 replaces · takes 를 지울 것
-- (원본이 그 페이지에 새 세트를 넣으면 페이지가 저절로 다시 보인다: Data.lua 의 replaced).
-- 이 파일을 지우면 원본 페이지 두 개가 그대로 다시 나온다.
local _, ns = ...
local Data, L = ns.Data, ns.L
local ipairs = ipairs

local MODULE = "AtlasLootContinued_Collections"

local ROWS = {
	{ en = "Tier 1 Sets (Molten Core)", key = "T1", sets = {
		{ 1, 203 }, { 3, 202 }, { 16, 201 }, { 5, 204 }, { 20, 205 }, { 7, 206 }, { 9, 209 }, { 22, 207 }, { 24, 208 } } },
	{ en = "Tier 2 Sets (Blackwing Lair)", key = "T2", sets = {
		{ 1, 212 }, { 3, 211 }, { 16, 210 }, { 5, 213 }, { 20, 214 }, { 7, 215 }, { 9, 218 }, { 22, 216 }, { 24, 217 } } },
	{ en = "Tier 2.5 Sets (Temple of Ahn'Qiraj)", key = "T25", sets = {
		{ 1, 499 }, { 3, 507 }, { 16, 503 }, { 5, 497 }, { 20, 493 }, { 7, 509 }, { 9, 496 }, { 22, 501 }, { 24, 505 } } },
	{ en = "Tier 3 Sets (Naxxramas)", key = "T3", sets = {
		{ 1, 529 }, { 3, 525 }, { 16, 526 }, { 5, 524 }, { 20, 521 }, { 7, 530 }, { 9, 523 }, { 22, 527 }, { 24, 528 } } },
	{ en = "Ruins of Ahn'Qiraj Sets", key = "AQ20", sets = {
		{ 1, 500 }, { 3, 508 }, { 16, 504 }, { 5, 498 }, { 20, 494 }, { 7, 510 }, { 9, 495 }, { 22, 502 }, { 24, 506 } } },
	{ en = "Zul'Gurub Sets", key = "ZG", sets = {
		{ 1, 481 }, { 3, 480 }, { 16, 482 }, { 5, 478 }, { 20, 479 }, { 7, 477 }, { 9, 474 }, { 22, 476 }, { 24, 475 } } },
	-- 원본은 기타 세트(MiscSetsForever)에 방어구 종류별로 섞어 둠. 거기서는 빠진다 (takes)
	{ en = "Zul'Gurub Crafted Sets", key = "ZGCRAFT", sets = {
		{ 1, 421 }, { 2, 442 }, { 3, 441 }, { 4, 443 }, { 5, 444 } } }, -- Bloodvine Garb / Blood Tiger Harness / Primal Batskin / Bloodsoul Embrace / The Darksoul
}

local function storage()
	local A = _G.AtlasLoot
	return A and A.ItemDB and A.ItemDB.Storage and A.ItemDB.Storage[MODULE]
end

Data.AddPage(MODULE, {
	key = "__page:unreleased",
	en = "Unreleased Sets",
	name = L.UNRELEASED,
	with = "TierSets",
	replaces = { ZGSetsForever = true, AQSetsForever = true },
	takes = { MiscSetsForever = { [421] = true, [442] = true, [441] = true, [443] = true, [444] = true } },
	ready = function() return storage() ~= nil end,
	rows = function()
		-- 원본 티어 세트 페이지에 이미 있는 세트 = 공개된 티어
		local s = storage()
		local live = Data.SetsOfContent(s and s.TierSets)
		local out = {}
		for _, r in ipairs(ROWS) do
			if not live[r.sets[1][2]] then out[#out + 1] = { en = r.en, kr = L.UNRELEASED_SETS[r.key], sets = r.sets } end
		end
		return out
	end,
})
