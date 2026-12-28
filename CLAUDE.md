# MiniAtlasLootCompact

WoW Forever(1.60.1) 용 애드온. **AtlasLoot Continued (Okrah)** 의 루트 데이터를 그대로 읽어서,
한글 이름 + 촘촘한 3단 화면(목록 | 보스 | 아이템)으로 보여주는 별도 UI 애드온이다.
원본 애드온은 절대 수정하지 않는다. 데이터는 읽기만 한다.

- 애드온 코드: `MiniAtlasLootCompact/` (이 폴더를 게임 AddOns 에 복사/링크해서 씀)
- 게임 AddOns 폴더: `D:\Game\BattleNet\World of Warcraft\_forever_\Interface\AddOns`
- 원본 참고: 위 AddOns 폴더의 `AtlasLootContinued*` (Forever 클라이언트는 `*_Camelot.toc` 를 읽음)
- 작업 경과/결정/다음 할 일: `Docs/HANDOFF.md`

## 지켜야 할 것

- 폴더명에 `AtlasLootContinued_` 또는 `Atlas_` 접두어 금지. 원본 Loader.lua 가 이 접두어 애드온을 자기 모듈로 인식한다.
- 게임 언어가 koKR 이면 한글 화면, 그 밖에는 영어 화면 + AtlasLoot 원문 이름 (`ns.KO`, `Labels.lua` 끝의 영어 표). 화면 문구는 코드에 직접 쓰지 말고 `ns.L` 에 두 언어 모두 넣는다.
- 모든 FontString 은 `UI.SetFont` 로 만든다 (한국어: Fonts\2002.TTF 우선, 영어: 게임 기본 글꼴).
- 구/신 API 둘 다 대응: `C_Item.GetItemInfo` 우선, 없으면 전역 `GetItemInfo`. 백드롭 API 는 쓰지 않는다.
- 창 모양은 `UI.lua` 의 스킨 부품(`UI.Window`, `UI.Inset`, `UI.Tab`, `UI.Button`, `UI.SearchBox`)으로 만든다. native = 게임 창 템플릿(기본), flat = `SetColorTexture` 색 상자. 템플릿이나 부품이 없으면 그 부품만 flat. `/alk 스킨`, `MiniAtlasLootCompactDB.skin`.
- 한글 번역은 `Dict.lua` (영어 원문 → 한글). Forever 신규 콘텐츠 이름은 비공식 번역.
- SavedVariables: `MiniAtlasLootCompactDB`, 캐릭터별 `MiniAtlasLootCompactCharDB` (즐겨찾기). 슬래시: `/alk`.

## 테스트 (게임 없이)

`pip install lupa` 후 `python tests/test.py` (그리고 test2.py, test3.py, test4.py — test4 는 화면 설계 항목 확인, test5 는 탭 5개(전문기술/평판/PvP/수집품 모듈) 확인, test6 은 세트 부위·도안 결과물 줄·보스 검색 줄·아이템 이름 검색 확인, test7 은 `/alk 검수`(보스 이름 비교) 확인, test8 은 영어 클라이언트(영어 문구, 원문 이름, 한글 없음) 확인, test9 는 수집품 `던전 세트 2 (Forever)`(원본에 없는 줄, 역할별 티어 0.5) 확인, test10 은 아이템 툴팁의 AtlasLoot 출처 줄 한글 바꾸기(`SourceTip.lua`) 확인, test11 은 공용 목록(여러 던전 공용 열쇠는 맨 아래 `기타 목록 > 열쇠`, 한 던전 공용 도서는 검색에서 한 번만) 확인, test12 는 원본 평판 페이지 `아제로스 상업 관리국` / `듀로타 보급 및 병참국` 한글 이름(예전에 따로 붙인 페이지는 없음) 확인, test13 은 창 모양(게임 템플릿을 흉내 내서 native 스킨 부품 연결, `/alk 스킨`) 확인, test14 는 설정 창(`Options.lua`, 던전 공용 도안 규칙 보기 창 포함) 확인. test15 는 던전 탭 `던전 공용 도안` 줄(`Extra_Recipes.lua`, 원본 툴팁 전용 도안 출처를 던전마다 한 줄로, 보스 아래에는 보스 레벨 구간에 맞는 숙련도만, 같은 단계 도안 채우기, 도안 안 떨구는 보스 제외) 확인, test16 은 아이콘 보기에서 도안을 누르면 원본 AtlasLoot 처럼 만드는 아이템·재료 창(목록 보기는 아래 줄 그대로) 확인, test17 은 툴팁 출처 줄의 던전 공용 도안 한 줄(`보스 공용 - 던전, ...`) 확인, test18 은 아탈학카르 신전 `직업퀘스트 보상` 줄(`Extra_ClassQuests.lua`) 확인, test19 는 던전 세 곳(그림자송곳니 성채, 수도원 도서관, 스칼로맨스)의 `마법사 두루마리` 줄(`Extra_MageScrolls.lua`) 확인, test20 은 아이템 필터(`Filter.lua`, 전리품 칸 `필터` 버튼과 판: 부위·방어구·무기·장비 아님 칸, 전체 체크/해제, 내 직업, 부위나 종류 한쪽만 골라도 됨, 보스 목록·검색 결과 거르기, 아이콘 보기 당겨 채우기, 늦게 온 아이템 정보) 확인, test21 은 신규 공격대 세 곳(하이잘 정상, 지하굴, 오닉시아의 둥지)의 `(임시) 보충 드랍` 줄(`Extra_Raids.lua`, 원본 드랍표에 없는 아이템만, 보스 전리품 아래에도, 원본이 다 올리면 사라짐, 지하굴의 추정 드랍은 `추정` 표시)과 보스 한글 이름 확인, test22 는 수집품 > 던전 세트의 던전 드랍 세트 세 줄(`성장 던전 세트`·`스칼로맨스 세트`·`60 던전 세트`, 세트 이름 뒤 드랍 던전, 원본 세트 표에 없는 Forever 신규 던전 세트 `Data.OWN_SETS`) 확인, test23 은 신규 공격대 티어 1 토큰을 누르면 아래에 직업별 티어 부위(`Data.TIER_TOKENS`, 부위는 원본 ItemSet.lua T1 세트에서, 목록·아이콘 보기, 부위 이름 검색) 확인, test24 는 전설 탈드라미르 줄(`Extra_Legendary.lua`, 수집품 > 전설 아이템과 하이잘 정상 `기타 목록` 아래, 진행 단계·의식 그릇·도안·재료, 시작 지팡이는 니투스 드랍, 원본이 올리면 사라짐) 확인, test25 는 오닉시아의 둥지 `기타 목록` 아래 `퀘스트 보상` 줄(`Extra_RaidQuests.lua`, 내 진영 오닉시아의 머리 퀘스트와 보상 셋, 쿠엘세라 벼리기, 묶음마다 원본이 올리면 사라짐)과 평판 탭 하이잘의 수호자 `퀘스트 보상` 줄(영약 · 마법부여 · 탄약 도안 퀘스트 셋)과 혈투의 전장 `도서` 책을 누르면 얻는 아이템(`Data.BOOK_TOKENS`, 포로르의 용 사냥 개론 → 쿠엘세라) 확인, 전문기술 탭 `퀘스트 보상 도안` 줄(클래식 퀘스트 도안 59종, 주는 사람마다 묶음, 내 진영 먼저) 확인, test26 은 미니맵 버튼(왼쪽 = 창, 오른쪽 = 설정, Shift+클릭 = 원본 창)과 원본 AtlasLoot 미니맵 버튼 숨기기(`db.hideOriginalIcon`, 기본 켜짐, 원본 저장값은 안 바꿈) 확인, test27 은 수집품 `미구현 세트` 칸(`Extra_Unreleased.lua`, 클래식 티어 1·2·2.5·3·안퀴라즈 폐허·줄구룹, 줄구룹 제작 세트, 원본 줄구룹/안퀴라즈 칸은 목록에서, 제작 세트는 기타 세트에서 뺌) 확인, test28 은 수집품 > 월드 이벤트 > 다크문 유랑단 카드 묶음을 누르면 완성 카드와 카드 8장(`Data.DECK_TOKENS`, 목록·아이콘 보기, 카드 이름 검색)과 줄 이름 `카드 묶음`(`Data.ROW_NAMES`) 확인, test29 는 창 오른쪽 아래 모서리 손잡이(끌면 창 배율, 왼쪽 위 제자리, 0.5 ~ 화면 크기, 더블클릭 = 1, 툴팁) 확인, test30 은 수집품 원본 `변색된 언더마인 레알` 칸(`Extra_Vendors.lua`, 이름 `무법항 <언더마인 무역상>`(`Data.CONTENT_NAMES`), 허리띠·성물 줄 대신 `직업별 허리띠 · 성물`(AddRows 의 `hides`·`at`, 내 직업 먼저), 툴팁 상인 줄, 판매 중단된 물건은 줄 없음) 확인, test31 은 창 크기 모드(설정 `모서리 끌기` 기본 = 창 크기, 모서리 끌기가 가로·세로 `db.size`, 760×480 ~ 화면), 칸 사이 경계 끌기(`db.cols`, 칸 최소 너비, 배율 고려, 목록 칸은 신규 → 레벨 순으로 빠짐, 창을 줄이면 목록 → 보스 → 전리품 칸 순으로 줄어듦, 가장 작은 창 너비 `MinWidth`, 첫 줄 짧은 버튼), 전리품 칸 너비(아이콘 보기 한 줄에 들어가는 만큼 `BuildItemGrid` 의 cols, 좁으면 목록 보기는 이름만), 창 위 `원래 크기` 버튼(배율 1 + 크기·칸 너비 기본, 왼쪽 위 제자리) 확인, test32 는 합치기 · 교환 아이템(`Data.COMBINES`, 장트라제 · 상트라제 → 술트라제 등, 재료를 누르면 결과와 나머지 재료, 결과만 검색, 진영 보상, 원본 Token.lua · 드랍표와 대조), test33 은 즐겨찾기(`Favorites.lua`, Alt+클릭 · 목록 보기 별로 등록, `즐겨찾기` 탭 던전별 카드, 카드 안 보스 소제목, 공용 도안은 `던전 공용 도안` 카드·소제목, 카드 접기, 아이콘/목록 보기, 출처 줄이 있는 따로 저장하는 필터, 이동, 해제한 줄 흐리게, 저장값 맞추기, 모듈을 불러오는 사이 탭 바꾸기), test34 는 아이템 이름 검색이 이름을 받는 방법(알림 없이 이미 받은 아이템, `ITEM_DATA_LOAD_RESULT`, 답 없는 아이템 재요청 제한, 받는 중 안내), test35 는 전체 검색(검색창 왼쪽 버튼 `db.searchAll`, 모든 탭에서 찾기, 모듈은 한 번에 하나씩, 못 연 탭 안내, 머리글 앞 탭 이름과 이동, 즐겨찾기는 그 탭의 칸으로), test36 은 무작위 접미사가 붙는 아이템의 이름 뒤 `(무작위 옵션)` 표시(채팅 링크에는 없음, `Data.RANDOM_ITEMS`, 게임 툴팁에는 그 줄이 없어 번호 목록, 던전·검색·즐겨찾기, ForeverDungeonLoot 툴팁 자료와 대조, 영어), test37 은 무작위 옵션 고르기(`Favorites.lua` 의 `ns.RandomPick`, 즐겨찾기에 넣으면 뜨는 선택판, 아이템마다 실제로 붙는 옵션 `Data.RandomOptions`, 즐겨찾기 탭 오른쪽 클릭, 옵션마다 한 줄과 실제 능력치, 한 줄만 빼기/되살리기, 최근에 고른 옵션, 저장값 `favorites[].opts`), test38 은 다른 내 캐릭터의 즐겨찾기 보기(계정 공용 `MiniAtlasLootCompactDB.favChars`, 캐릭터 고르기, 모든 캐릭터, 내 것으로 복사, 목록에서 지우기) 확인. 다른 테스트는 harness 에 템플릿이 없어 flat 으로 돈다. test4~38 는 실패하면 종료 코드 1).
Windows 콘솔에서 한글이 깨지면 `PYTHONIOENCODING=utf-8` 을 붙인다.
WoW API 를 흉내 낸 `tests/harness.lua` 위에서 실제 원본 `ItemDB.lua` + `data-forever.lua` 를 불러와
목록 생성/클릭/검색/미니맵을 돌려본다. 원본 위치는 환경변수 `ADDONS_DIR` 로 바꿀 수 있다.
실제 화면(배치, 글꼴)은 게임에서 확인해야 한다.
