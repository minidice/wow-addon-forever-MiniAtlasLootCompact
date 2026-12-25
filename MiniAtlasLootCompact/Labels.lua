-- 화면 문구와 아이템 부위/종류 이름. 게임 언어가 한국어(koKR)면 한글, 그 밖에는 영어 (파일 맨 끝)
local _, ns = ...
-- GetLocale 이 없는 환경(테스트)은 한국어
ns.KO = (GetLocale == nil) or GetLocale() == "koKR"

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
	MM_RIGHT = "|cffffd100오른쪽 클릭|r: 설정",
	MM_SHIFT = "|cffffd100Shift + 클릭|r: AtlasLoot 원본 창",
	MM_DRAG = "|cffffd100드래그|r: 버튼 위치 옮기기",
	HELP_ITEM = "|cff888888Shift+클릭: 채팅에 링크 · Ctrl+클릭: 미리보기|r",
	-- 즐겨찾기 (Favorites.lua)
	TAB_FAVORITES = "즐겨찾기",
	HELP_FAV = "|cff888888Alt+클릭: 즐겨찾기|r",
	FAV_TITLE = "즐겨찾기 %d",
	FAV_EMPTY = "아이템을 Alt+클릭하면 여기에 모입니다.",
	FAV_MANY = "여러 보스",
	FAV_BOSS_GO = "|cff888888클릭: 이 보스 전리품으로|r",
	FAV_FOLD = "|cff888888클릭: 접기/펼치기|r",
	FAV_CARD_GO = "|cff888888오른쪽 클릭: 이 던전 · 목록으로|r",
	FILTER_SOURCE = "출처",
	FAV_SOURCE = { dungeons = "던전", raids = "공격대" }, -- 나머지는 탭 이름
	FAV_ADD = "즐겨찾기에 넣기",
	FAV_REMOVE = "즐겨찾기에서 빼기",
	FAV_NO_ITEM = "이 줄에는 즐겨찾기에 넣을 아이템이 없습니다. 세트는 펼쳐서 부위를 넣으세요.",
	FAV_GONE = "%s: 지금 AtlasLoot 데이터에 없는 목록입니다.",
	HELP_RECIPE = "|cff888888클릭: 만드는 아이템 · 재료 보기|r",
	SLASH_HELP = "/alk - 창 열기, /alk mmb - 미니맵 버튼 표시/숨김, /alk scale 0.9 - 창 배율, /alk reset - 창 위치 초기화, /alk 검수 - 보스·던전 이름을 게임 이름과 비교, /alk 툴팁 - 아이템 툴팁 모양 바꾸기 (Compact / 기본), /alk 스킨 - 창 모양 바꾸기 (와우 기본 / 단순), /alk 설정 - 설정 창",
	-- 설정 창 (Options.lua)
	OPTIONS = "설정",
	OPTIONS_TITLE = "Mini AtlasLoot Compact 설정",
	OPT_SKIN = "창 모양",
	OPT_SKIN_NATIVE = "와우 기본",
	OPT_SKIN_FLAT = "단순",
	OPT_SKIN_NOTE = "창 모양은 다시 불러온 뒤(/reload)에 바뀝니다.",
	OPT_RELOAD = "지금 적용",
	OPT_TIP = "툴팁",
	OPT_TIP_COMPACT = "Compact",
	OPT_TIP_DEFAULT = "기본",
	OPT_MINIMAP = "미니맵 버튼",
	OPT_ORIG_ICON = "AtlasLoot 원본 미니맵 버튼",
	OPT_HIDE = "숨기기",
	OPT_SHOW = "보이기",
	OPT_SCALE = "창 배율",
	SIZE_GRIP = "창 배율 %.2f",
	SIZE_GRIP_HELP = "|cff888888끌기: 배율 조절 · 더블클릭: 원래 배율|r",
	SIZE_GRIP_SIZE = "창 크기 %d × %d",
	SIZE_GRIP_SIZE_HELP = "|cff888888끌기: 가로 · 세로 조절 · 더블클릭: 원래 크기|r",
	SIZE_GRIP_MODE = "|cff888888배율로 끌지 창 크기로 끌지는 설정 > 모서리 끌기|r",
	OPT_GRIP = "모서리 끌기",
	OPT_GRIP_SCALE = "배율",
	OPT_GRIP_SIZE = "창 크기",
	SPLIT = "칸 너비",
	SPLIT_HELP = "|cff888888끌기: 칸 너비 조절 · 더블클릭: 원래 너비|r",
	RESET_SIZE = "원래 크기",
	RESET_SIZE_SHORT = "초기화", ORIGINAL_SHORT = "원본", -- 창이 좁을 때 첫 줄 버튼
	RESET_SIZE_TT = "창 배율 1, 창 크기와 칸 너비를 처음대로 (창 왼쪽 위는 제자리)",
	OPT_POS = "창 위치",
	OPT_RESET = "가운데로",
	OPT_RULES = "규칙 보기",
	RECIPE_RULES_TITLE = "던전 공용 도안 - 만드는 규칙",
	RECIPE_RULES = "던전 공용 도안은 보스마다 하나하나 확인해서 적은 목록이 아닙니다. 원본 AtlasLoot 데이터를 읽어 아래 규칙으로 만듭니다.\n\n"
		.."|cffffd100데이터|r\n"
		.."· AtlasLoot Continued 의 Forever 도안 출처(어느 던전에서 나오는지)와 원본 던전 보스 표. 원본은 고치지 않고 읽기만 합니다.\n\n"
		.."|cffffd100던전 줄 (가운데 칸 맨 아래)|r\n"
		.."· 원본이 그 던전에서 나온다고 적은 도안을 전문기술별로.\n"
		.."· 같은 숙련도 단계 보스는 그 단계 도안을 다 떨궈서, 원본이 다른 던전에만 올린 같은 단계 도안도 채워 넣습니다.\n"
		.."· 원본이 한두 보스 표에만 올린 묶음 도안은 그 보스 전리품에서 빼고 여기로 옮깁니다 (\"○○ 드랍 기록\").\n"
		.."· 원본이 도안 대신 그 도안으로 만드는 아이템을 여러 보스 표에 올린 것(가죽 투구 여섯 개)도 같은 공용 드랍이라 보스 전리품에서 빼고 그 도안을 여기에 둡니다.\n\n"
		.."|cffffd100보스 아래|r\n"
		.."· Forever 묶음 도안(대장기술·가죽세공·재봉술)은 던전이 아니라 떨구는 보스의 레벨로 숙련도가 정해집니다.\n"
		.."    보스 레벨 ~20: 대장 80 / 가죽 75 / 재봉 75\n"
		.."    21~25: 95 / 100 / 100      26~34: 125\n"
		.."    35~45: 200 / 200 / 190      46~: 250 / 250 / 235\n"
		.."· 두 구간에 걸친 보스는 둘 다, 그 던전에 맞는 단계가 없으면 가까운 아래 단계, 레벨을 모르는 보스는 전부.\n"
		.."· 특정 몹만 떨구는 도안과, 도안을 떨구지 않는 보스(스니드의 분쇄기, 아루갈의 공허방랑자)는 빼고.\n\n"
		.."|cffffd100툴팁 (Compact)|r\n"
		.."· 던전 공용 도안은 보스 이름 대신 \"보스 공용 - 던전 이름, ...\" 한 줄.\n\n"
		.."|cff888888규칙은 와우헤드 Forever 드랍 기록(2026년 12월)으로 확인했습니다. 드랍률이 아주 낮은 도안이나 새 패치에서는 다를 수 있습니다.|r",
	OPT_ON = "켜기",
	OPT_OFF = "끄기",
	SKIN_NATIVE = "창 모양: 와우 기본 창 (/reload 후 적용)",
	SKIN_FLAT = "창 모양: 단순한 색 상자 (/reload 후 적용)",
	TIP_ON = "툴팁: Compact. AtlasLoot 출처 줄을 한글로, 던전 공용 도안은 '보스 공용' 한 줄로 바꿉니다.",
	TIP_OFF = "툴팁: 기본. AtlasLoot 출처 줄을 원본 그대로 둡니다.",
	-- 아이템 이름 검색: 여러 던전이 같이 쓰는 목록(열쇠 등)의 머리글
	SHARED_LIST = "%s  ·  %d곳 공용",
	SHARED_PLACES = "던전 %d곳 공용 목록",
	-- 던전 공용 도안 줄 (Extra_Recipes.lua): 줄 이름, 요구 숙련도, 그 몹만 떨굴 때
	DUNGEON_RECIPES = "던전 공용 도안",
	RECIPE_SKILL = "숙련도 %d",
	RECIPE_FROM = "%s 처치",
	RECIPE_SEEN = "%s 드랍 기록",
	TIP_SHARED = "보스 공용 - %s",
	-- 아탈학카르 신전 직업 퀘스트 줄 (Extra_ClassQuests.lua): 줄 이름, 머리글(직업 · 퀘스트 · 보스)
	CLASS_QUESTS = "직업퀘스트 보상",
	CLASS_QUEST_HEAD = "%s  ·  %s  ·  %s",
	-- 던전 마법사 두루마리 줄 (Extra_MageScrolls.lua): 줄 이름, 결과물 아래 글
	MAGE_SCROLLS = "마법사 두루마리",
	MAGE_SCROLL_RESULT = "변경된 결과물",
	-- Forever 신규 공격대 보충 드랍 줄 (Extra_Raids.lua): 줄 이름(보스 아래 머리글도), 일반몹 머리글
	TEMP_EXTRA = "(임시) 보충 드랍",
	TEMP_TRASH = "일반몹",
	TEMP_GUESS = "추정",
	-- 전설 탈드라미르 줄 (Extra_Legendary.lua): 줄 이름, 머리글 넷, 아이템 아래 글
	LEGEND_TALDRAMIR = "전설: 탈드라미르",
	LEGEND_STAGES = "진행 단계 (와우헤드 가이드, 일부 미확인)",
	LEGEND_VESSELS = "의식 그릇 6개 (전문기술 300)",
	LEGEND_RECIPES = "그릇 도안",
	LEGEND_REAGENTS = "그릇 희귀 재료",
	LEGEND_NOTE = {
		NYTHUS = "꿈결속자 니투스 드랍 · 시작", SEED = "하이잘 영원의 샘 퀘스트", BOUGH = "달빛 정화 퀘스트",
		RITUAL = "달의 숲 지하굴 의식", WILDKING = "야생왕 처치 후 퀘스트",
		ALCHEMY = "연금술", BLACKSMITHING = "대장기술", ENCHANTING = "마법부여",
		ENGINEERING = "기계공학", LEATHERWORKING = "가죽세공", TAILORING = "재봉술",
	},
	-- 공격대 퀘스트 보상 줄 (Extra_RaidQuests.lua): 줄 이름, 머리글(퀘스트 · 전할 곳), 시작 아이템 아래 글, 보상 머리글
	RAID_QUESTS = "퀘스트 보상",
	RAID_QUEST_HEAD = "%s  ·  %s",
	RAID_QUEST_TO = { BOLVAR = "스톰윈드 볼바르에게 전하기", THRALL = "오그리마 스랄에게 전하기", LYDROS = "혈투의 전장 라이드로스에게 전하기" },
	RAID_QUEST_START = "퀘스트 시작",
	RAID_QUEST_CHOICE = "보상 (하나 선택)",
	RAID_QUEST_REWARD = "보상",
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
	-- Forever 티어 0.5 (수집품 > 던전 세트 아래 줄) 와 역할별 부위 묶음
	FOREVER_T05 = "던전 세트 2 (Forever)",
	ROLE = { MELEE = "근접", TANK = "방어", HEALER = "치유", CASTER = "주문" },
	-- 수집품 > 던전 세트 아래 던전 드랍 세트 줄, 세트 이름 뒤 드랍 던전, 원본에 없는 세트의 레벨
	SETS_LEVELING = "성장 던전 세트", SETS_SCHOLO = "스칼로맨스 세트", SETS_DUNGEON60 = "60 던전 세트",
	SET_PLACE = {
		DEADMINES = "죽음의 폐광", WAILING = "통곡의 동굴", LORDAERON = "로데론의 폐허", DALARAN = "달라란",
		SCARLET = "붉은십자군 수도원", KROLDOK = "크롤도크 보루", ALCAZ = "알카즈 감옥",
		STRATHOLME = "스트라솔름", DUNGEONS60 = "60 던전 여러 곳", BRD = "검은바위 나락",
		LBRS = "검은바위 첨탑 하층", UBRS = "검은바위 첨탑 상층",
	},
	SET_LEVELS = "레벨 %d~%d",
	-- 수집품 > 미구현 세트 (Extra_Unreleased.lua)
	UNRELEASED = "미구현 세트",
	UNRELEASED_SETS = {
		T1 = "티어 1 세트 (화산 심장부)", T2 = "티어 2 세트 (검은날개 둥지)", T25 = "티어 2.5 세트 (안퀴라즈 사원)",
		T3 = "티어 3 세트 (낙스라마스)", AQ20 = "안퀴라즈 폐허 세트", ZG = "줄구룹 세트", ZGCRAFT = "줄구룹 제작 세트",
	},
	-- Forever 티어 1 토큰: 누르면 직업별 티어 부위
	CLASS = { WARRIOR = "전사", PALADIN = "성기사", HUNTER = "사냥꾼", ROGUE = "도적", PRIEST = "사제",
		SHAMAN = "주술사", MAGE = "마법사", WARLOCK = "흑마법사", DRUID = "드루이드" },
	HELP_TOKEN = "|cff888888클릭: 직업별 티어 부위 펼치기/접기|r",
	HELP_BOOK = "|cff888888클릭: 책으로 얻는 아이템 펼치기/접기|r",
	BOOK_QUELSERRAR = "오닉시아의 둥지에서 벼리기",
	HELP_DECK = "|cff888888클릭: 완성 카드와 카드 8장 펼치기/접기|r",
	DECK_CARD = "묶음을 다크문 유랑단에 내면",
	DECKS = "카드 묶음",
	-- 합치기 · 교환 아이템 (Data.COMBINES)
	HELP_COMBINE = "|cff888888클릭: 합치거나 교환해서 얻는 아이템과 재료 펼치기/접기|r",
	COMBINE = { PART = "재료", JOIN = "합치면", LIBRARY = "합친 책을 혈투의 전장 도서관에 내면", CRAFT = "이 도면으로 제작",
		QUEST = "모아서 퀘스트를 마치면", CHAIN = "연속 퀘스트 보상", ARENA = "12개를 내면", TRADE = "재료와 함께 내면",
		TRADE1 = "재료와 함께 내면 (하나 선택)" },
	-- 수집품: 원본 "변색된 언더마인 레알" 페이지 (Extra_Vendors.lua)
	VENDOR_UNDERMINE = "무법항 <언더마인 무역상>",
	VENDOR_BY_CLASS = "직업별 허리띠 · 성물",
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
	SEARCH_NONE_YET = "아직 못 찾았습니다. 아이템 이름을 받는 중이라 잠시 뒤 나올 수 있습니다",
	SEARCH_EN = "아이템 이름은 게임 클라이언트 언어(영어)로 찾습니다",
	SEARCH_SHORT = "두 글자 이상 입력하세요",
	GO_TT = "|cff888888클릭: 이 목록으로 가기 (검색 닫힘)|r",
	MADE_TT = "|cff888888제작 결과물|r",
	ERROR = "오류: ",
	NO_ATLASLOOT = "AtlasLoot 없음",
	IN_COMBAT = "전투 중 - 전투가 끝나면 다시 여세요",
	SUB_MARK = "└ ",        -- 왼쪽 검색의 보스 줄 앞
	ARROW = "›",            -- "던전 › 보스"
	CLEAR_MARK = "×",       -- 검색창 지우기 버튼
	-- 아이템 필터 (Filter.lua, 전리품 칸 위 버튼)
	FILTER = "필터",
	FILTER_ON = "|cffffd100필터 %d|r", -- 켜져 있으면 숨긴 수
	FILTER_ALL = "전체 체크",
	FILTER_CLEAR = "전체 해제",
	FILTER_CLASS = "내 직업",
	FILTER_HIDDEN = "필터: %d개 숨김",
	FILTER_EMPTY = "필터에 맞는 아이템이 없습니다",
	FILTER_SLOT = "부위", FILTER_ARMOR = "방어구", FILTER_WEAPON = "무기", FILTER_OTHER = "기타",
	FILTER_KEYS = {
		head = "머리", neck = "목", shoulder = "어깨", back = "등", chest = "가슴", wrist = "손목", hands = "손",
		waist = "허리", legs = "다리", feet = "발", finger = "손가락", trinket = "장신구",
		onehand = "한손", mainhand = "주장비", offhand = "보조장비", twohand = "양손", ranged = "원거리",
		cloth = "천", leather = "가죽", mail = "사슬", plate = "판금", shield = "방패",
		libram = "성서", idol = "우상", totem = "토템",
		axe1 = "한손 도끼", axe2 = "양손 도끼", mace1 = "한손 둔기", mace2 = "양손 둔기",
		sword1 = "한손 도검", sword2 = "양손 도검", polearm = "장창", staff = "지팡이", fist = "장착 무기",
		dagger = "단검", bow = "활", crossbow = "석궁", gun = "총", thrown = "투척 무기", wand = "마법봉", fishing = "낚싯대",
		other = "장비 아님",
	},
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
	[2747] = "나무껍질 굴", [2758] = "한밤발톱 드루이드", [2827] = "화약심지", [2819] = "감시자",
	[2586] = "아제로스 상업 관리국", [2587] = "듀로타 보급 및 병참국",
}

-- ---------------------------------------------------------------------------
-- 한국어가 아닌 클라이언트: 화면 문구는 영어, 이름은 AtlasLoot·게임이 주는 그대로 (한글 사전을 쓰지 않는다)
-- ---------------------------------------------------------------------------
if not ns.KO then
	ns.L = {
		TITLE = "Mini AtlasLoot Compact",
		DUNGEONS = "Dungeons & Raids",
		BOSSES = "Bosses",
		LOOT = "Loot",
		EXTRA = "Other",
		NEW = "New",
		SEARCH = "Search dungeons, bosses",
		LOADING = "Loading loot data...",
		SELECT_DUNGEON = "Pick a dungeon on the left",
		SELECT_BOSS = "Pick a boss in the middle",
		EMPTY = "No loot listed",
		ORIGINAL = "AtlasLoot",
		ORIGINAL_TT = "Open the original AtlasLoot Continued window",
		CREDIT = "Loot data: AtlasLoot Continued (Okrah, Lag and contributors). This is an unofficial compact viewer.",
		MODULE_FAIL = "Could not load the AtlasLoot Continued [Dungeons and Raids] module: %s",
		DROP = "Drop %s%%",
		LEVEL = "Level",
		PAGE = "Page %d / %d",
		VIEW_ICON = "Icons",
		VIEW_LIST = "List",
		TT_LEVEL = "Entry %d · Recommended %d-%d",
		TT_BOSSES = "%d bosses",
		SPECIAL = { rare = "Rare", elite = "Elite", quest = "Quest", questTurnIn = "Quest", vendor = "Vendor", boss = "Boss", scourgeInvasion = "Scourge Invasion" },
		MM_LEFT = "|cffffd100Left-click|r: open/close window",
		MM_RIGHT = "|cffffd100Right-click|r: options",
		MM_SHIFT = "|cffffd100Shift-click|r: original AtlasLoot window",
		MM_DRAG = "|cffffd100Drag|r: move button",
		HELP_ITEM = "|cff888888Shift+click: link in chat · Ctrl+click: preview|r",
		TAB_FAVORITES = "Favorites",
		HELP_FAV = "|cff888888Alt+click: favorite|r",
		FAV_TITLE = "Favorites %d",
		FAV_EMPTY = "Alt+click an item to collect it here.",
		FAV_MANY = "Several bosses",
		FAV_BOSS_GO = "|cff888888Click: open this boss's loot|r",
		FAV_FOLD = "|cff888888Click: fold/unfold|r",
		FAV_CARD_GO = "|cff888888Right-click: open this list|r",
		FILTER_SOURCE = "Source",
		FAV_SOURCE = { dungeons = "Dungeons", raids = "Raids" },
		FAV_ADD = "Add to favorites",
		FAV_REMOVE = "Remove from favorites",
		FAV_NO_ITEM = "This line has no item to add. Open a set and add its pieces.",
		FAV_GONE = "%s: this list is not in the current AtlasLoot data.",
		HELP_RECIPE = "|cff888888Click: crafted item and reagents|r",
		SLASH_HELP = "/alk - open window, /alk mmb - show/hide minimap button, /alk scale 0.9 - window scale, /alk reset - reset window position, /alk skin - switch window look (WoW style / flat), /alk tooltip - tooltip style (Compact / Default), /alk options - options window",
		OPTIONS = "Options",
		OPTIONS_TITLE = "Mini AtlasLoot Compact options",
		OPT_SKIN = "Window look",
		OPT_SKIN_NATIVE = "WoW style",
		OPT_SKIN_FLAT = "Flat",
		OPT_SKIN_NOTE = "The window look changes after a reload (/reload).",
		OPT_RELOAD = "Apply now",
		OPT_TIP = "Tooltip",
		OPT_TIP_COMPACT = "Compact",
		OPT_TIP_DEFAULT = "Default",
		OPT_MINIMAP = "Minimap button",
		OPT_ORIG_ICON = "Original AtlasLoot minimap button",
		OPT_HIDE = "Hide",
		OPT_SHOW = "Show",
		OPT_SCALE = "Window scale",
		SIZE_GRIP = "Window scale %.2f",
		SIZE_GRIP_HELP = "|cff888888Drag: scale · Double-click: default scale|r",
		SIZE_GRIP_SIZE = "Window size %d × %d",
		SIZE_GRIP_SIZE_HELP = "|cff888888Drag: width and height · Double-click: default size|r",
		SIZE_GRIP_MODE = "|cff888888Scale or size: Options > Corner drag|r",
		OPT_GRIP = "Corner drag",
		OPT_GRIP_SCALE = "Scale",
		OPT_GRIP_SIZE = "Size",
		SPLIT = "Column width",
		SPLIT_HELP = "|cff888888Drag: column width · Double-click: default width|r",
		RESET_SIZE = "Reset size",
		RESET_SIZE_SHORT = "Reset", ORIGINAL_SHORT = "AL",
		RESET_SIZE_TT = "Window scale 1, default window size and column widths (the top-left corner stays put)",
		OPT_POS = "Window position",
		OPT_RESET = "Center",
		OPT_RULES = "Rules",
		RECIPE_RULES_TITLE = "Dungeon Recipes - how the lists are made",
		RECIPE_RULES = "Dungeon Recipes are not checked boss by boss. They are built from AtlasLoot's data with the rules below.\n\n"
			.."|cffffd100Data|r\n"
			.."· AtlasLoot Continued's Forever recipe sources (which dungeon a recipe comes from) and its dungeon boss tables. AtlasLoot is only read, never changed.\n\n"
			.."|cffffd100Dungeon row (bottom of the middle column)|r\n"
			.."· The recipes AtlasLoot lists for that dungeon, by profession.\n"
			.."· Bosses of one skill band drop all recipes of that band, so recipes of the same band that AtlasLoot lists only for other dungeons are filled in.\n"
			.."· Recipe bands that AtlasLoot puts on only one or two boss tables move out of that boss's loot into this row (\"seen from ...\").\n"
			.."· Crafted items that AtlasLoot puts on several boss tables instead of their recipe (six leather helms) are the same shared drop, so they leave the boss loot and their recipe shows here.\n\n"
			.."|cffffd100Under a boss|r\n"
			.."· Forever recipe bands (Blacksmithing, Leatherworking, Tailoring) follow the level of the boss that drops them, not the dungeon.\n"
			.."    Boss level up to 20: Blacksmithing 80 / Leatherworking 75 / Tailoring 75\n"
			.."    21-25: 95 / 100 / 100      26-34: 125\n"
			.."    35-45: 200 / 200 / 190      46+: 250 / 250 / 235\n"
			.."· A boss spanning two bands gets both; if the dungeon has no recipe of that band, the next lower band; a boss without a level gets all.\n"
			.."· Left out: recipes only one kind of mob drops, and bosses that drop no recipes (Sneed's Shredder, Arugal's Voidwalker).\n\n"
			.."|cffffd100Tooltip (Compact)|r\n"
			.."· A dungeon recipe gets one line, \"Shared boss drop - <dungeons>\", instead of boss names.\n\n"
			.."|cff888888The rules were checked against Wowhead Forever drop data (December 2026). Very rare drops or new patches may differ.|r",
		OPT_ON = "On",
		OPT_OFF = "Off",
		SKIN_NATIVE = "Window look: WoW style (after /reload)",
		SKIN_FLAT = "Window look: flat (after /reload)",
		TIP_ON = "Tooltip: Compact. Dungeon recipes get one 'Shared boss drop' source line.",
		TIP_OFF = "Tooltip: Default. AtlasLoot's source lines are left as they are.",
		SHARED_LIST = "%s  ·  shared by %d pages",
		SHARED_PLACES = "Shared by %d dungeons",
		DUNGEON_RECIPES = "Dungeon Recipes",
		RECIPE_SKILL = "skill %d",
		RECIPE_FROM = "from %s",
		RECIPE_SEEN = "seen from %s",
		TIP_SHARED = "Shared boss drop - %s",
		CLASS_QUESTS = "Class Quest Rewards",
		CLASS_QUEST_HEAD = "%s  ·  %s  ·  %s",
		MAGE_SCROLLS = "Mage Scrolls",
		MAGE_SCROLL_RESULT = "Result",
		TEMP_EXTRA = "(Temp) Extra Drops",
		TEMP_TRASH = "Trash",
		TEMP_GUESS = "unconfirmed",
		LEGEND_TALDRAMIR = "Legendary: Taldramir",
		LEGEND_STAGES = "Stages (Wowhead guide, partly unconfirmed)",
		LEGEND_VESSELS = "Six ritual vessels (profession 300)",
		LEGEND_RECIPES = "Vessel recipes",
		LEGEND_REAGENTS = "Vessel rare reagents",
		LEGEND_NOTE = {
			NYTHUS = "Nythus the Dreambound drop · start", SEED = "Well of Eternity quest, Hyjal", BOUGH = "Moonlight cleansing quest",
			RITUAL = "Barrow Dens ritual, Moonglade", WILDKING = "Quest after The Wild King",
			ALCHEMY = "Alchemy", BLACKSMITHING = "Blacksmithing", ENCHANTING = "Enchanting",
			ENGINEERING = "Engineering", LEATHERWORKING = "Leatherworking", TAILORING = "Tailoring",
		},
		RAID_QUESTS = "Quest Rewards",
		RAID_QUEST_HEAD = "%s  ·  %s",
		RAID_QUEST_TO = { BOLVAR = "to Bolvar, Stormwind", THRALL = "to Thrall, Orgrimmar", LYDROS = "to Lydros, Dire Maul" },
		RAID_QUEST_START = "Starts the quest",
		RAID_QUEST_CHOICE = "Rewards (choose one)",
		RAID_QUEST_REWARD = "Reward",
		CHECK_START = "Name check: %d boss NPCs, %d dungeons. Asking the game for names... (takes a few seconds)",
		CHECK_DONE = "%d bosses: same %d, partly %d, |cffff8080different %d|r, no answer %d",
		CHECK_MORE = "  ... %d more (all in the file)",
		CHECK_LFG = "%d dungeons with no matching name in the Dungeon Finder list (raids and events may be missing there):",
		CHECK_AREA = "%d dungeons that differ from the area name:",
		CHECK_SAVED = "Full result is saved after /reload in WTF\Account\<account>\SavedVariables\MiniAtlasLootCompact.lua (nameCheck).",
		CHECK_SECRET = "|cffff8080Names cannot be read inside an instance. Try again outside.|r",
		CHECK_LOCALE = "|cffff8080Game text language is %s. The check compares Korean names, so it needs a Korean (koKR) client.|r",
		CHECK_BUSY = "The name check is already running.",
		CHECK_FAIL = "Could not load dungeon data: %s",
		TAB_DUNGEONS = "Dungeons", TAB_CRAFTING = "Crafting", TAB_FACTIONS = "Factions", TAB_PVP = "PvP", TAB_COLLECTIONS = "Collections",
		COL_PROFESSION = "Professions", COL_FACTION = "Factions", COL_PVP = "PvP", COL_COLLECTION = "Collections",
		COL_CATEGORY = "Category", COL_STANDING = "Standing",
		SELECT_CONTENT = "Pick an entry on the left",
		SEARCH_ANY = "Search names",
		TT_ENTRIES = "%d entries",
		MODULE_FAIL_TAB = "Could not load the AtlasLoot Continued [%s] module: %s",
		SET_OPEN = "|cff66ccff[+]|r", SET_CLOSE = "|cff66ccff[-]|r",
		SET_PIECES = "%d pieces",
		FOREVER_T05 = "Dungeon Set 2 (Forever)",
		ROLE = { MELEE = "Melee", TANK = "Tank", HEALER = "Healer", CASTER = "Caster" },
		SETS_LEVELING = "Leveling Dungeon Sets", SETS_SCHOLO = "Scholomance Sets", SETS_DUNGEON60 = "Level 60 Dungeon Sets",
		SET_PLACE = {
			DEADMINES = "The Deadmines", WAILING = "Wailing Caverns", LORDAERON = "Ruins of Lordaeron", DALARAN = "City of Dalaran",
			SCARLET = "Scarlet Monastery", KROLDOK = "Krol'dok Stronghold", ALCAZ = "Alcaz Prison",
			STRATHOLME = "Stratholme", DUNGEONS60 = "several level 60 dungeons", BRD = "Blackrock Depths",
			LBRS = "Lower Blackrock Spire", UBRS = "Upper Blackrock Spire",
		},
		SET_LEVELS = "Level %d-%d",
		UNRELEASED = "Unreleased Sets",
		UNRELEASED_SETS = {
			T1 = "Tier 1 Sets (Molten Core)", T2 = "Tier 2 Sets (Blackwing Lair)", T25 = "Tier 2.5 Sets (Temple of Ahn'Qiraj)",
			T3 = "Tier 3 Sets (Naxxramas)", AQ20 = "Ruins of Ahn'Qiraj Sets", ZG = "Zul'Gurub Sets", ZGCRAFT = "Zul'Gurub Crafted Sets",
		},
		CLASS = { WARRIOR = "Warrior", PALADIN = "Paladin", HUNTER = "Hunter", ROGUE = "Rogue", PRIEST = "Priest",
			SHAMAN = "Shaman", MAGE = "Mage", WARLOCK = "Warlock", DRUID = "Druid" },
		HELP_TOKEN = "|cff888888Click: show/hide the tier pieces by class|r",
		HELP_BOOK = "|cff888888Click: show/hide what the book gives|r",
		BOOK_QUELSERRAR = "forged in Onyxia's Lair",
		HELP_DECK = "|cff888888Click: show/hide the finished card and the eight cards|r",
		DECK_CARD = "turn the deck in at the Darkmoon Faire",
		DECKS = "Card Decks",
		HELP_COMBINE = "|cff888888Click: show/hide what it combines or trades into, and the other parts|r",
		COMBINE = { PART = "part", JOIN = "when combined", LIBRARY = "return the combined book to the Dire Maul library", CRAFT = "made with these plans",
			QUEST = "gather all, then finish the quest", CHAIN = "quest chain reward", ARENA = "for 12 of them", TRADE = "turn in with the materials",
			TRADE1 = "turn in with the materials (one of these)" },
		VENDOR_UNDERMINE = "Booty Bay <Undermine Trader>",
		VENDOR_BY_CLASS = "Belts & Relics by Class",
		HELP_SET = "|cff888888Click: show/hide pieces · Ctrl+click: preview|r",
		HELP_SPELL = "|cff888888Shift+click: link the recipe in chat · Ctrl+click: preview|r",
		MORE = "... %d more",
		ITEM_SEARCH = "Search items",
		ITEM_SEARCH_TITLE = "Item search \"%s\"  |cff888888%d|r",
		SEARCH_WAIT = "Loading item info %d",
		SEARCH_LIMIT = "Showing the first %d",
		SEARCH_NONE = "No matching items",
		SEARCH_NONE_YET = "Nothing found yet. Item names are still loading, so results may appear shortly",
		SEARCH_EN = "Item names are searched in the game client language",
		SEARCH_SHORT = "Type at least two letters",
		GO_TT = "|cff888888Click: go to this list (closes the search)|r",
		MADE_TT = "|cff888888Crafted item|r",
		ERROR = "Error: ",
		NO_ATLASLOOT = "AtlasLoot not found",
		IN_COMBAT = "In combat - open again after combat",
		SUB_MARK = "- ",
		ARROW = ">",
		CLEAR_MARK = "x",
		FILTER = "Filter",
		FILTER_ON = "|cffffd100Filter %d|r",
		FILTER_ALL = "Select all",
		FILTER_CLEAR = "Clear all",
		FILTER_CLASS = "My class",
		FILTER_HIDDEN = "filter: %d hidden",
		FILTER_EMPTY = "No items match the filter",
		FILTER_SLOT = "Slot", FILTER_ARMOR = "Armor", FILTER_WEAPON = "Weapon", FILTER_OTHER = "Other",
		FILTER_KEYS = {
			head = "Head", neck = "Neck", shoulder = "Shoulder", back = "Back", chest = "Chest", wrist = "Wrist", hands = "Hands",
			waist = "Waist", legs = "Legs", feet = "Feet", finger = "Finger", trinket = "Trinket",
			onehand = "One-Hand", mainhand = "Main Hand", offhand = "Off Hand", twohand = "Two-Hand", ranged = "Ranged",
			cloth = "Cloth", leather = "Leather", mail = "Mail", plate = "Plate", shield = "Shield",
			libram = "Libram", idol = "Idol", totem = "Totem",
			axe1 = "1H Axe", axe2 = "2H Axe", mace1 = "1H Mace", mace2 = "2H Mace",
			sword1 = "1H Sword", sword2 = "2H Sword", polearm = "Polearm", staff = "Staff", fist = "Fist",
			dagger = "Dagger", bow = "Bow", crossbow = "Crossbow", gun = "Gun", thrown = "Thrown", wand = "Wand", fishing = "Fishing Pole",
			other = "Not gear",
		},
	}
	ns.SLOT = {
		INVTYPE_HEAD = "Head", INVTYPE_NECK = "Neck", INVTYPE_SHOULDER = "Shoulder", INVTYPE_BODY = "Shirt",
		INVTYPE_CHEST = "Chest", INVTYPE_ROBE = "Chest", INVTYPE_WAIST = "Waist", INVTYPE_LEGS = "Legs",
		INVTYPE_FEET = "Feet", INVTYPE_WRIST = "Wrist", INVTYPE_HAND = "Hands", INVTYPE_FINGER = "Finger",
		INVTYPE_TRINKET = "Trinket", INVTYPE_CLOAK = "Back", INVTYPE_WEAPON = "One-Hand", INVTYPE_SHIELD = "Shield",
		INVTYPE_2HWEAPON = "Two-Hand", INVTYPE_WEAPONMAINHAND = "Main Hand", INVTYPE_WEAPONOFFHAND = "Off Hand",
		INVTYPE_HOLDABLE = "Held In Off-hand", INVTYPE_RANGED = "Ranged", INVTYPE_RANGEDRIGHT = "Ranged",
		INVTYPE_THROWN = "Thrown", INVTYPE_RELIC = "Relic", INVTYPE_TABARD = "Tabard", INVTYPE_BAG = "Bag",
		INVTYPE_QUIVER = "Quiver", INVTYPE_AMMO = "Ammo",
	}
	ns.STANDING = { "Hated", "Hostile", "Unfriendly", "Neutral", "Friendly", "Honored", "Revered", "Exalted" }
	-- 게임이 주는 종류 이름, AtlasLoot 의 영어 이름을 그대로 쓴다
	ns.SUBTYPE, ns.DIFF_KR, ns.AREA_KR, ns.FACTION_KR = {}, {}, {}, {}
	ns.KR, ns.NPC_KR = {}, {}
end
