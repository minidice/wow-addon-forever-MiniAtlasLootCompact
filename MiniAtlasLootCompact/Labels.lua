-- 아이템 부위/종류를 한글로 보여주기 위한 표
local _, ns = ...

ns.SLOT = {
	INVTYPE_HEAD = "머리", INVTYPE_NECK = "목", INVTYPE_SHOULDER = "어깨", INVTYPE_BODY = "속옷",
	INVTYPE_CHEST = "가슴", INVTYPE_ROBE = "가슴", INVTYPE_WAIST = "허리", INVTYPE_LEGS = "다리",
	INVTYPE_FEET = "발", INVTYPE_WRIST = "손목", INVTYPE_HAND = "손", INVTYPE_FINGER = "손가락",
	INVTYPE_TRINKET = "장신구", INVTYPE_CLOAK = "등", INVTYPE_WEAPON = "한손", INVTYPE_SHIELD = "방패",
	INVTYPE_2HWEAPON = "양손", INVTYPE_WEAPONMAINHAND = "주장비", INVTYPE_WEAPONOFFHAND = "보조장비",
	INVTYPE_HOLDABLE = "보조장비", INVTYPE_RANGED = "원거리", INVTYPE_RANGEDRIGHT = "원거리",
	INVTYPE_THROWN = "투척", INVTYPE_RELIC = "성물", INVTYPE_TABARD = "휘장", INVTYPE_BAG = "가방",
	INVTYPE_QUIVER = "화살통", INVTYPE_AMMO = "탄약",
}

-- GetItemInfo 의 subType(영문 클라이언트 기준)을 한글로
ns.SUBTYPE = {
	["Cloth"] = "천", ["Leather"] = "가죽", ["Mail"] = "사슬", ["Plate"] = "판금",
	["Shields"] = "방패", ["Miscellaneous"] = "기타", ["Librams"] = "성서", ["Idols"] = "우상", ["Totems"] = "토템",
	["One-Handed Axes"] = "한손 도끼", ["Two-Handed Axes"] = "양손 도끼",
	["One-Handed Maces"] = "한손 둔기", ["Two-Handed Maces"] = "양손 둔기",
	["One-Handed Swords"] = "한손 도검", ["Two-Handed Swords"] = "양손 도검",
	["Daggers"] = "단검", ["Fist Weapons"] = "장착 무기", ["Polearms"] = "장창", ["Staves"] = "지팡이",
	["Bows"] = "활", ["Crossbows"] = "석궁", ["Guns"] = "총", ["Thrown"] = "투척 무기", ["Wands"] = "마법봉",
	["Fishing Poles"] = "낚싯대",
	["Recipe"] = "제조법", ["Quest"] = "퀘스트", ["Reagent"] = "재료", ["Junk"] = "잡동사니",
	["Consumable"] = "소비용품", ["Key"] = "열쇠", ["Trade Goods"] = "직업용품",
	["Book"] = "책", ["Blacksmithing"] = "대장기술", ["Leatherworking"] = "가죽세공", ["Tailoring"] = "재봉술",
	["Engineering"] = "기계공학", ["Alchemy"] = "연금술", ["Enchanting"] = "마법부여", ["Cooking"] = "요리",
	["First Aid"] = "응급치료", ["Fishing"] = "낚시",
}

-- 화면에 쓰는 문구
ns.L = {
	TITLE = "Mini AtlasLoot Compact",
	DUNGEONS = "던전 · 공격대",
	BOSSES = "보스",
	LOOT = "전리품",
	EXTRA = "기타 목록",
	NEW = "신규",
	SEARCH = "던전·보스 검색",
	LOADING = "전리품 정보를 불러오는 중...",
	SELECT_DUNGEON = "왼쪽에서 던전을 고르세요",
	SELECT_BOSS = "가운데에서 보스를 고르세요",
	EMPTY = "등록된 전리품이 없습니다",
	ORIGINAL = "AtlasLoot 원본",
	ORIGINAL_TT = "AtlasLoot Continued 원본 창 열기",
	CREDIT = "루트 데이터와 한글 번역: AtlasLoot Continued (Okrah, Lag and contributors). 이 애드온은 비공식 한글 화면입니다.",
	MODULE_FAIL = "AtlasLoot Continued [Dungeons and Raids] 모듈을 불러오지 못했습니다: %s",
	DROP = "드랍 %s%%",
	LEVEL = "레벨",
	PAGE = "%d / %d 페이지",
	VIEW_ICON = "아이콘",
	VIEW_LIST = "목록",
	TT_LEVEL = "입장 %d · 권장 %d-%d",
	TT_BOSSES = "보스 %d",
	SPECIAL = { rare = "희귀", elite = "정예", quest = "퀘스트", questTurnIn = "퀘스트", vendor = "상인", boss = "보스", scourgeInvasion = "스컬지 침공" },
	MM_LEFT = "|cffffd100왼쪽 클릭|r: 창 열기/닫기",
	MM_RIGHT = "|cffffd100오른쪽 클릭|r: AtlasLoot 원본 창",
	MM_DRAG = "|cffffd100드래그|r: 버튼 위치 옮기기",
	HELP_ITEM = "|cff888888Shift+클릭: 채팅에 링크 · Ctrl+클릭: 미리보기|r",
	SLASH_HELP = "/alk - 창 열기, /alk mmb - 미니맵 버튼 표시/숨김, /alk scale 0.9 - 창 크기, /alk reset - 창 위치 초기화, /alk 검수 - 보스·던전 이름을 게임 이름과 비교",
	-- /alk 검수 (Check.lua)
	CHECK_START = "이름 검수 시작: 보스 NPC %d명, 던전 %d곳. 게임에 이름을 묻는 중… (몇 초 걸림)",
	CHECK_DONE = "보스 %d명 중 같음 %d, 이름 일부 %d, |cffff8080다름 %d|r, 답 없음 %d",
	CHECK_MORE = "  … 그 밖에 %d개 (파일에 전부 있음)",
	CHECK_LFG = "파티 찾기 목록에 같은 이름이 없는 던전 %d곳 (공격대·이벤트는 원래 없을 수 있음):",
	CHECK_AREA = "지역 이름과 다른 던전 %d곳:",
	CHECK_SAVED = "전체 결과는 /reload 후 WTF\\Account\\<계정>\\SavedVariables\\MiniAtlasLootCompact.lua 의 nameCheck 에 저장됩니다.",
	CHECK_SECRET = "|cffff8080인스턴스 안이라 이름을 읽을 수 없습니다. 밖에서 다시 하세요.|r",
	CHECK_LOCALE = "|cffff8080게임 텍스트 언어가 %s 입니다. 한국어(koKR)여야 한글 이름이 옵니다.|r",
	CHECK_BUSY = "이름 검수가 이미 진행 중입니다.",
	CHECK_FAIL = "던전 데이터를 불러오지 못했습니다: %s",

	-- 탭 (Data.TABS 가 씀)
	TAB_DUNGEONS = "던전·공격대", TAB_CRAFTING = "전문기술", TAB_FACTIONS = "평판", TAB_PVP = "PvP", TAB_COLLECTIONS = "수집품",
	COL_PROFESSION = "전문기술", COL_FACTION = "평판", COL_PVP = "PvP", COL_COLLECTION = "수집품",
	COL_CATEGORY = "분류", COL_STANDING = "평판 단계",
	SELECT_CONTENT = "왼쪽에서 고르세요",
	SEARCH_ANY = "이름 검색",
	TT_ENTRIES = "항목 %d",
	-- 원본 모듈 이름 (불러오기 실패 문구에 씀)
	MODULE_FAIL_TAB = "AtlasLoot Continued [%s] 모듈을 불러오지 못했습니다: %s",
	-- 세트: 누르면 부위를 펼친다
	SET_OPEN = "|cff66ccff[+]|r", SET_CLOSE = "|cff66ccff[-]|r",
	SET_PIECES = "부위 %d개",
	HELP_SET = "|cff888888클릭: 부위 펼치기/접기 · Ctrl+클릭: 미리보기|r",
	HELP_SPELL = "|cff888888Shift+클릭: 채팅에 제작 링크 · Ctrl+클릭: 미리보기|r",
	-- 왼쪽 검색: 보스 이름이 맞으면 던전 아래에 보스 줄
	MORE = "… 외 %d",
	-- 아이템 이름 검색 (위쪽 검색창 → 오른쪽 칸에 결과)
	ITEM_SEARCH = "아이템 이름 검색",
	ITEM_SEARCH_TITLE = "아이템 검색 “%s”  |cff888888%d개|r",
	SEARCH_WAIT = "아이템 정보 받는 중 %d",
	SEARCH_LIMIT = "처음 %d개까지만 보여줍니다",
	SEARCH_NONE = "찾는 아이템이 없습니다",
	SEARCH_EN = "아이템 이름은 게임 클라이언트 언어(영어)로 찾습니다",
	SEARCH_SHORT = "두 글자 이상 입력하세요",
	GO_TT = "|cff888888클릭: 이 목록으로 가기 (검색 닫힘)|r",
	MADE_TT = "|cff888888제작 결과물|r",
}

-- 평판 단계 (원본 "f529rep8" 의 rep 숫자)
ns.STANDING = { "매우 적대적", "적대적", "약간 적대적", "중립", "약간 우호적", "우호적", "매우 우호적", "확고한 동맹" }

-- 난이도/진영/방어구 종류 이름 (원본 AddDifficulty 이름, 영문)
ns.DIFF_KR = {
	["Normal"] = "일반", ["NORMAL"] = "일반", ["HEROIC"] = "영웅",
	["Alliance"] = "얼라이언스", ["Horde"] = "호드",
	["Cloth"] = "천", ["Leather"] = "가죽", ["Mail"] = "사슬", ["Plate"] = "판금",
	["Rare"] = "희귀", ["Epic"] = "영웅급", ["Tier 1"] = "티어 1", ["PVP"] = "PvP", ["Vendor"] = "상인",
	["10RAID"] = "10인", ["10RAIDH"] = "10인 영웅", ["25RAID"] = "25인", ["25RAIDH"] = "25인 영웅",
}

-- 클래식 던전은 이름을 게임 클라이언트(C_Map.GetAreaInfo)에서 받아오므로 지역 ID로 한글 이름을 붙인다
ns.AREA_KR = {
	[2437] = "성난불길 협곡", [718] = "통곡의 동굴", [1581] = "죽음의 폐광", [209] = "그림자송곳니 성채",
	[719] = "검은심연 나락", [717] = "스톰윈드 지하감옥", [796] = "붉은십자군 수도원", [491] = "가시덩굴 우리",
	[721] = "놈리건", [722] = "가시덩굴 구릉", [1337] = "울다만", [1176] = "줄파락", [2100] = "마라우돈",
	[1477] = "아탈학카르 신전", [1584] = "검은바위 나락", [1583] = "검은바위 첨탑", [2557] = "혈투의 전장",
	[2057] = "스칼로맨스", [2017] = "스트라솔름", [2717] = "화산 심장부", [2677] = "검은날개 둥지",
	[1977] = "줄구룹", [3429] = "안퀴라즈 폐허", [3428] = "안퀴라즈 사원", [3456] = "낙스라마스", [2159] = "오닉시아의 둥지",
	-- 전장 (PvP 탭)
	[2597] = "알터랙 계곡", [3277] = "전쟁노래 협곡", [3358] = "아라시 분지",
}

-- 평판 이름 (클라이언트가 영어라 진영 ID 로 붙인다). 2700 번대는 Forever 신규 진영 = 비공식 번역
ns.FACTION_KR = {
	[529] = "은빛 여명회", [576] = "나무구렁 부족", [59] = "토륨 대장조합", [609] = "세나리온 의회",
	[270] = "잔달라 부족", [910] = "노즈도르무 혈족", [749] = "히드락시안 물의 군주", [87] = "붉은 해적단",
	[589] = "눈호랑이 조련사", [909] = "다크문 유랑단", [21] = "무법항", [369] = "가젯잔", [577] = "눈망루 마을",
	[470] = "톱니항", [730] = "스톰파이크 경비대", [729] = "서리늑대 부족", [890] = "은빛날개 파수대",
	[889] = "전쟁노래 침략자", [509] = "아라소르 연맹", [510] = "모독자", [1090] = "키린 토",
	[2740] = "키린 토", [2787] = "대지 고리회", [2765] = "하이잘의 수호자",
	[2747] = "나무껍질 굴", [2758] = "밤발톱 드루이드", [2827] = "화약심지", [2819] = "감시자",
}
