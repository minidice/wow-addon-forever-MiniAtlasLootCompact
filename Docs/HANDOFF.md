# 작업 인계 (2026-11-29, Claude 채팅 → Claude Code)

## 지금까지 된 것 (v0.1.0)

> **v1.0.0 (2026-11-30)**: 첫 배포 버전. 탭 5개, 검색, 도안 결과물, `/alk 검수` 결과 반영(던전 5개·보스 63명), 영어 클라이언트 영어 화면.

채팅에서 `AtlasLootKR` 라는 이름으로 만들었고, 이 저장소로 옮기면서 `MiniAtlasLootCompact` 로 이름을 바꿨다.
(게임 AddOns 폴더에 예전 `AtlasLootKR` 폴더가 남아 있으면 지울 것 — 둘 다 켜면 `/alk` 가 겹친다.)

| 파일 | 내용 |
|---|---|
| `MiniAtlasLootCompact.toc` | Interface 16000/16001/120100, Dependencies: AtlasLootContinued |
| `Dict.lua` | 영어→한글 사전 (`ns.KR`). 원본 koKR 파일 2개(core, DungeonsAndRaids)에서 추출 + Forever 신규 던전/보스 87개 비공식 번역 |
| `Labels.lua` | 장비 부위(`ns.SLOT`), 아이템 종류(`ns.SUBTYPE`), 화면 문구(`ns.L`), 클래식 던전 지역ID→한글(`ns.AREA_KR`) |
| `Data.lua` | 원본 데이터 읽기. `Data:Load`, `BuildDungeonList`, `BuildBossList`, `BuildItemList`, 번역 함수 `ns.T` |
| `UI.lua` | 글꼴(한글 글꼴 탐색), 색, 재사용 스크롤 목록 `UI.List`, 행 공통 `UI.RowBase` |
| `Core.lua` | 메인 창(1000x640, 3단), 검색, 아이템 툴팁/Shift·Ctrl 클릭, 미니맵 버튼(LibDBIcon), 슬래시 `/alk` |

현재는 **던전·공격대 모듈만** 지원 (`AtlasLootContinued_DungeonsAndRaids`, LoadOnDemand).

## 원본 데이터 구조 메모

- 모듈 로드: `AtlasLoot.Loader:LoadModule(moduleName, callback)`
- 저장소: `AtlasLoot.ItemDB:Get(module)` → `{ [contentKey] = content }`, 등록 순서는 `AtlasLoot.ItemDB:GetModuleList(module)`
- Forever 클라이언트에선 같은 모듈 안에 클래식 원본(`data.lua`, gameVersion 1)과 Forever 데이터(`data-forever.lua`, gameVersion 4)가 같이 로드된다.
  화면엔 `content.gameVersion == AtlasLoot:GetGameVersion()` 인 것만 보여준다.
- 클래식 던전을 복사한 항목은 키가 `...Forever` 로 끝난다 → 그 외는 Forever 신규로 표시.
- content: `name`(이미 AL[] 적용된 영어), `MapID`, `LevelRange = {입장, 권장최소, 권장최대}`, `ContentType`, `LoadDifficulty`, `items = { boss, ... }`
- boss: `name`, `npcID`, `Level`, `nameFormat`(예: "Ring of Law:" 접두), `ExtraList`(일반몹/세트 등), `[diff] = { {index, itemID or "INV_icon", nil, text}, ... }`
- 아이템 표는 `AtlasLoot.ItemDB:GetItemTable(module, contentKey, bossIndex, diff)` 로 받는다 (링크/공유 테이블 처리까지 원본이 해줌).
- 드랍률: `AtlasLoot.Data.Droprate:GetData(npcID, itemID)`
- 이름 번역: 화면에서 `ns.T(원본 이름)`. 한국어 클라이언트에서는 원본 AL[] 가 자기 koKR 파일의 한글을 돌려주고, 거기 없는 이름만 영어로 온다. 테스트 환경은 늘 영어라 test5 의 "번역 안 됨" 이 게임에서 영어로 보인다는 뜻은 아니다. 원본 한글을 고치려면 사전에 그 한글을 열쇠로 넣는다 (Dict.lua 끝, 마라우돈 칸 다섯).
  클래식 던전 이름은 `C_Map.GetAreaInfo(MapID)` 에서 오므로 `ns.AREA_KR[MapID]` 로 대체.

## 다음 할 일 (사용자 요청)

> 화면 구성은 `Docs/UI_DESIGN.md` 에 정리됨 (레벨순 던전, 보스 레벨·희귀 표식, 아이템 아이콘/목록 2가지 보기, 세트 펼치기).
>
> **2026-11-29 구현됨 (게임 확인 전)**: 2번(한 줄 행), 레벨순 정렬 + 묶음 개수, 보스 `<레벨>`/해골/희귀·정예 표식,
> 아이템 아이콘 보기(원본 배치 2열 x 15행, 101+ 는 2페이지) / 목록 보기 전환(`db.itemView`). 창 1040x740 (던전 전체가 스크롤 없이 보이는 높이).
> 검증: `tests/test4.py`. 남은 것: 1번(탭), 세트 펼치기(수집품 탭이 생긴 뒤), 3번(게임에서 확인).

> **2026-11-30 (채팅에서)**: 보스 레벨 표시 `<33>` → `Lv.33`, 같은 MapID 던전 묶기(수도원/첨탑/혈투). test4 에 묶음 확인 추가.
> 다음 순서: 1번 탭 — 던전·공격대 / 전문기술 / 평판 / PvP / 수집품.
>
> **2026-11-30 탭 구현됨 (게임 확인 전)**: 1번 탭 5개, 난이도(진영/방어구) 버튼, 전문기술 주문 → 만들어지는 아이템,
> 평판 줄(`f529rep8`), 수집품 세트 펼치기(목록/아이콘 보기 둘 다). 화면 설계는 `UI_DESIGN.md` 의 탭/난이도/전문기술/세트 항목.
> 번역: 4개 모듈의 koKR 파일(139개) + `tools/tabs_kr.json`(평판 단계·전문기술 공식 용어 + 분류 비공식 번역) 을 `Dict.lua` 끝에 추가,
> 진영 이름은 `ns.FACTION_KR`(진영 ID), 전장은 `ns.AREA_KR`.
> **번역 보강 (2026-11-30)**: Forever 제작 세트 55개, Forever 평판 상인 8명, 무기 종류/분류 줄을 비공식 번역으로 추가 → 탭 이름은 전부 한글
> (`tests/test5.py` 가 번역 안 된 이름이 생기면 실패. 숫자 레벨 구간 "40 - 49" 와 "PvP" 는 그대로).
> 아직 영어인 것은 게임 클라이언트가 주는 이름뿐: 아이템 이름, 수집품 세트 이름(`GetItemSetInfo`), 아이템 없는 제작 주문 이름.
> 검증: `tests/test5.py`. 남은 것: 3번(게임에서 확인) — 특히 탭/난이도 버튼 배치, 주문 툴팁, 세트 펼침.
> 검토 후 고친 것: 원본 아이콘이 파일 ID(숫자)라 물음표로 나오던 것, 모듈이 없을 때 "불러오는 중"에 멈추던 것,
> 다른 칸으로 가도 고른 진영이 남던 것(원본처럼 칸마다 기본값), 호드인데 얼라이언스 아이템 ID 로 바뀌던 것,
> 전투 중 못 불러온 연결 표를 전투 끝나면 다시 그리기. 지역명 바꾸기는 `"%s Sets"` 같은 서식 이름의 빈칸에만 쓴다.

> **게임 확인 후 고친 것 / 추가 (2026-11-30, 게임 재확인 전)**:
> 1) 세트를 펼치면 부위가 전부 `[+]` 빈 줄로 나오던 것: 부위 줄이 세트 줄의 `setID` 를 같이 가지고 있어서 세트로 그려졌다 → `ofSet` 으로 바꿈.
> 2) 도안(제작 주문, 도안 아이템) 아래에 결과물 하위 줄 → 그 줄에서 아이템 링크.
> 3) 왼쪽 검색에서 보스 이름이 맞으면 던전 아래에 `└ 보스` 줄 (검색 중에만, 누르면 그 보스).
> 4) 아이템 이름 검색: 위쪽 별도 검색창, 지금 탭 전체에서 찾아 오른쪽 칸에 `던전 › 보스` 별로. 설계는 `UI_DESIGN.md` 마지막 항목.
> 검증: `tests/test6.py`. 게임에서 볼 것: 검색창 위치(탭과 원본 버튼 사이 176px), 큰 탭 첫 검색 때 멈칫함(목록 모으기),
> 이름 받는 속도(0.1초에 30개), `└`/`×`/`“”` 글자가 2002.TTF 에 있는지.

> **번역 검수 (2026-11-30)**: 파티 찾기와 비교해 던전 이름 4개 고침 (달라란, 가라앉은 도시, 크롱도크 보루, 구체자의 정원).
> 보스 이름 확인용 `/alk 검수` 추가 (`Check.lua`): 던전 탭 보스의 NPC 번호로 툴팁(`unit:Creature-0-0-0-0-<번호>`)을 만들어
> 서버가 주는 이름과 우리 번역을 비교. 안 온 이름은 1.5초 뒤 다시(최대 6번). 던전은 지역 이름과 파티 찾기 목록(`GetLFGDungeonInfo` 1~4000)과 비교.
> 결과는 채팅(다른 것 30개까지) + `MiniAtlasLootCompactDB.nameCheck` (`bossDiff`, `bossNoAnswer`, `dungeonNotInLFG`, `dungeonAreaDiff`, `lfg`, `npcNames`).
> 게임 텍스트 언어 한국어 + 인스턴스 밖에서 실행해야 한다. 와우헤드에는 클래식 보스만 한글이 있고 Forever 신규 NPC(26xxxx)는 없다.
> **검수 결과 반영**: 보스 63명을 게임 이름으로 (`Dict.lua` 끝 `ns.NPC_KR` = NPC 번호 → 이름, 사전보다 먼저. 묶음 보스는 첫 번호).
> 설명이 붙은 이름(마라우돈 칸 영혼, 0.5 티어 세트, 은닉품, 발나자르, 묶음 이벤트)은 그대로 두고 검수에서 "이름 일부"(`bossPartialList`)로 따로 센다.
> 던전: 검은심연 나락, 크롤도크 보루.
> 검증: `tests/test7.py`. 게임에서 볼 것: 처음 보는 NPC 도 서버가 이름을 주는지, 파티 찾기 이름이 `GetLFGDungeonInfo` 로 나오는지.

> **영어 클라이언트 (2026-11-30)**: koKR 이 아니면 화면 문구는 영어(`Labels.lua` 끝), 이름은 AtlasLoot 원문 그대로
> (한글 사전 `ns.KR`/`NPC_KR`/`AREA_KR` 등을 비운다), 글꼴은 게임 기본. `└ › ×` 도 문구 표로 (`- > x`). 검증: `tests/test8.py`.

> **Forever 티어 0.5 (2026-11-30, v1.0.1)**: 수집품 > 던전 세트에 `던전 세트 2 (Forever)` 줄 추가 (`Data.EXTRA`, 원본에 없는 줄).
> 원본은 이 세트(예: 성령의 철권 226982)를 SoD 페이지 `Collections/data-sod.lua` 에만 넣어 Forever toc 에서는 안 보인다.
> 세트 데이터(`ItemSet.lua` 1667~1681, 1778)는 Forever 에서도 있으므로 세트 번호 + 부위 묶음 번호만 적는다. 원본 세트 목록은 역할별 묶음을 `0` 으로 나눈다
> (`Data.SetItems(setID, part)`). 묶음 중 Forever 에 있는 18개만 (ForeverDungeonJournal `TierSets.lua` SETS2 와 대조, SoD 전용 5개 제외).
> 세트 줄마다 `setKey`("1673:2") 로 펼침·검색. 원본에 `DungeonSetsForever` 가 생기면 `DungeonSets` 가 숨겨져 이 줄도 사라진다.
> 클래식 `던전 세트 2`(511~519, 아이템 21994~)가 Forever 에서 실제로 쓰이는지는 게임에서 확인 못 함. 검증: `tests/test9.py`.

> **툴팁 출처 줄 한글 (2026-12-02, v1.1.0)**: `SourceTip.lua`. 원본 `Addons/Sources.lua` 가 아이템 툴팁에 붙이는 줄
> (`TT_F = "%s |cFF00ccff%s|r"`, 내용 `던전 - 보스 <난이도> (드롭률%)`, 이름은 `ItemDB:GetNameData_UNSAFE` = `GetName(true)`/`GetNameForItemTable(보스, true)`)
> 의 Forever 신규 이름이 영어라서, 툴팁 `AddLine` 뒤(hooksecurefunc)에 방금 넣은 줄 글자만 한글로 바꾼다. 원본 기능은 끄지 않는다(원본 설정을 따름, 중복 없음).
> 번역 표는 던전 탭 목록에서 (원본 이름 → 우리 한글, `던전 - 보스` 와 `던전` 단독), 긴 것부터. 색 시작 바로 뒤에서만, 다음 글자가 끝/빈칸/`|`/줄바꿈일 때만 바꾼다.
> 한국어 클라이언트만, `/alk 툴팁` 으로 끄기 (`MiniAtlasLootCompactDB.sourceTip`). 걸어 두는 툴팁: GameTooltip, ItemRefTooltip, ShoppingTooltip1/2, AtlasLootTooltip.
> 게임에서 볼 것: 줄이 실제로 바뀌는지, 한글이 길어져 잘리지 않는지. 검증: `tests/test10.py`.

> **공용 목록 (2026-12-02, v1.1.0)**: 원본은 열쇠 목록 `KEYS` 하나를 던전 10곳(죽음의 폐광, 붉은십자군 4, 혈투의 전장 3, 스칼로맨스, 스트라솔름)에,
> 혈투의 전장 도서 `DM_BOOKS` 를 3곳에 같은 Lua 테이블로 붙인다 (클래식 data.lua 도 같음, 원본 설계라 원작자 요청은 안 함). 죽음의 폐광이 레벨이 가장 낮아 열쇠가 거기 몰려 보였다.
> `Data:BuildContentList` 가 서로 다른 곳(MapID, 없으면 칸 키) 2곳 이상이 같이 쓰는 테이블을 찾아 각 던전 가운데 칸에서 빼고(`Data:SharedTables`),
> 맨 아래 `기타 목록` 머리글 + 공용 줄(키 `__shared:<원본 칸>:<번호>`, `d.shared = true`)로 둔다. `GetContent`/`GetDifficulties`/`BuildItemList` 는 `resolve` 로 원본 칸을 읽는다.
> 같은 MapID 안에서만 같이 쓰는 도서는 그대로 두고, 아이템 검색에서만 한 번 (`도서 · 3곳 공용`, `L.SHARED_LIST`). `/alk 검수`·툴팁 번역 표는 공용 줄을 건너뛴다.
> 41줄이 되어 창 높이 740 → 772. 게임에서 볼 것: 맨 아래까지 스크롤 없이 보이는지. 검증: `tests/test11.py`.

> **아제로스 상업 관리국 페이지 (2026-12-02, v1.1.0)**: 평판 탭 `기타 진영` 끝에 원본에 없는 페이지 (`__page:Commerce`). 원본은 SoD 파일(data-sod.lua, Forever 에서 안 불러옴)에만 있고 내용도 SoD 것.
> 데이터: Backorder: Azeroth Commerce Rep Tracker (Legend, GPL-3.0) 의 Data.lua/Core.lua 에서 **평판 번호, 아이템 번호(보상·도안·만드는 아이템), 상인의 호의 가격, 요구 숙련도만**
> `tools/make_commerce.py` 로 읽어 `Extra_Commerce.lua` 를 만든다 (이름·글·코드는 안 가져옴, 평판 영어 이름은 생성기에 직접 적음. 도안 줄 모양이 바뀌면 생성기가 멈춘다. 우리 라이선스 GPL v2 유지, 사용자 결정 2026-12-02). Backorder 업데이트 때 다시 돌린다.
> 구조: `Data.AddPage(module, page)` 로 등록 (Data.lua 공용, 등록 없으면 아무 일 없음). 가운데 칸 = 보상 + 직업 7개, 아이템 줄의 `note` 가 줄 아래 금색 글.
> 내 진영 것만 (얼라이언스 2586 / 호드 2587), 이름은 `GetFactionInfoByID` (없으면 한국어는 `아제로스 상업 관리국`, 호드 한글명은 미확인이라 영어).
> **지울 때**: `Extra_Commerce.lua`, toc 의 그 한 줄과 X-Credits 의 Backorder 부분, `tests/test12.py`, `tools/make_commerce.py`, README·DESCRIPTION 의 상업 관리국 줄
> (`Labels.lua` 의 FAVOR 문구는 남겨도 무해. `tests/test.py` 와 test8 은 파일이 없으면 건너뛴다). 게임에서 볼 것: 평판 이름이 한글로 오는지, 도안 아래 결과물 줄. 검증: `tests/test12.py`.

> **창 모양 스킨 (2026-12-02, v1.1.1)**: NeedRoll 의 "native" 스킨처럼 게임 창 템플릿으로. `UI.lua` 의 `UI.Window`(ButtonFrameTemplate, 초상화·자체 Inset 숨김,
> 제목 줄 22px 만큼 아래로 `f.top`), `UI.Inset`(InsetFrameTemplate), `UI.Tab`(PanelTopTabButtonTemplate, PanelTemplates_SelectTab), `UI.Button`(UIPanelButtonTemplate, 켜짐 = LockHighlight + 금색 글자),
> `UI.SearchBox`(SearchBoxTemplate, Instructions/clearButton). 각 부품은 템플릿이나 기대한 부품이 없으면 flat(예전 색 상자). 기본 native, `/alk 스킨` 으로 flat (`db.skin`, /reload 후).
> 템플릿 글자도 `UI.SetFont`. 목록 줄·아이템 칸·스크롤바는 그대로. 게임에서 볼 것: 탭 높이와 둘째 줄(제목·검색) 겹침, 칸 테두리, 버튼 크기. 검증: `tests/test13.py`.

> **던전 레벨 = 파티 찾기 → 되돌림 (2026-12-02)**: AtlasLoot `LevelRange` 는 Forever 에서 클래식 값이라 파티 찾기와 다른 던전이 있다
> (영주의 전당 13-18 vs 13-20, 그림자송곳니 성채 22-30 vs 20-30). `GetLFGDungeonInfo` 의 최소·최대·권장으로 맞춰 봤으나 게임에서 영주의 전당이 `13` 으로만 나와
> (파티 찾기 화면이 쓰는 값이 이 함수가 아닌 듯) 되돌렸다. 지금은 AtlasLoot 값 그대로. 다시 하려면 파티 찾기 화면이 어디서 숫자를 가져오는지 먼저 확인.

> **설정 창 · 배치 (2026-12-02, v1.1.1)**: `Options.lua` (`ns.Options.Toggle`, 창 이름 MiniAtlasLootCompactOptions, ESC 로 닫힘). 줄마다 UI.Button 짝(SetOn):
> 창 모양(`ns.SetSkin`, /reload 후, `지금 적용` = ReloadUI), 툴팁 출처 줄(`db.sourceTip`), 미니맵(`ns.SetMinimapShown`), 창 크기 ±0.05(`ns.SetScale`, 0.5~2), 위치(`ns.ResetPosition`).
> 큰 창 배치: 첫 줄 = 탭(창 왼쪽 끝 x = 12, 줄 높이 +8px = S, 단순 탭 26px) ... (단순 모양 제목) AtlasLoot 원본 · 설정, 둘째 줄 = 검색 · 고른 이름(아이템 검색 중이면 상태도 같은 줄 회색) ... 아이템 검색.
> 고른 것의 영어 이름·레벨 줄(crumbSub)은 없앰 (목록 레벨, 툴팁에 있음). 검증: `tests/test14.py`.

> **던전 공용 도안 (2026-12-04, v1.2.0, 게임 확인 전)**: 던전 탭 가운데 칸 맨 아래 `기타 목록` 아래 `던전 공용 도안` 줄 (원본에 없는 줄). NeedRoll 이 보스 전리품 밑에 도안을 따로 보여 주는 것을 보고 추가.
> 데이터: 원본 `AtlasLootContinued_Data/source-forever-recipes.lua` ("어느 전리품 페이지에도 없는 Forever 도안"의 `zones` = 나오는 던전, `drops` = 몹+지역).
> 원본은 `Sources:SetRecipeData` 로 Sources.lua 지역 변수에 넣고 툴팁에만 쓴다. 원본 Sources 가 AtlasLoot ADDON_LOADED 때(우리 애드온보다 먼저) 이 모듈을 불러오므로 게임 안에서 가로챌 수 없다
> → `tools/make_recipes.py` 가 도안 번호·던전 지역 번호·몹 영어 이름과 원본 `Data/Recipe.lua` 의 전문기술 번호·숙련도를 `Extra_RecipeData.lua` 로 옮긴다 (원본 던전 MapID 와 맞는 지역만, AtlasLoot 업데이트 때 다시 돌림).
> `Extra_Recipes.lua` 가 `Data.AddRows`(Data.lua, 칸마다 원본에 없는 줄을 만드는 함수 등록. `Data.EXTRA` 다음 번호, `below` 면 기타 목록 아래, `items` = 아이템/머리글 줄)로 등록.
> 원본 데이터가 보스가 아니라 던전 단위라 던전에 한 줄. 같은 MapID(수도원 4곳, 검은바위 첨탑 상·하, 혈투의 전장 3곳)는 같은 표를 같이 써서 아이템 검색에 한 번(`던전 › 던전 공용 도안`).
> 혈투의 전장·검은바위 첨탑의 몹 전용 도안은 날개를 가리지 않고 모든 날개에 나온다 (줄 아래 `<몹> 처치` 로 구분). 몹 이름은 영어 그대로 (한글 공식명 미확인).
> **보스마다도 (같은 날, 사용자 요청)**: 줄 정의에 `perBoss = true` → `BuildItemList` 가 보스(ExtraList 아닌 원본 줄)마다 맨 위 `전리품` 머리글(`lead`), 원본 전리품, 그 아래 `던전 공용 도안` 머리글(`section`) + 같은 목록(`tail`)을 붙인다.
> 아이콘 보기는 `BuildItemGrid` 가 lead 를 맨 위, tail 을 원본 배치 뒤에 한 줄 머리글 + 두 칸씩. 아이템 검색은 tail/lead 를 빼서(보스마다 나오면 결과가 넘침) 던전 줄에서 한 번만.
> 원본 데이터에 어느 보스인지가 없어서 던전의 모든 보스에 같은 목록. NeedRoll 의 보스별 도안은 파일 머리말대로 "손으로 관리하는 묶음 줄"이고, 던전 안에서 앞쪽 보스 묶음과 뒤쪽 보스 묶음(부위별: 바지/투구/장갑 등)으로 나뉜다. "막보스만 다름"은 틀림 (검은심연 나락은 첫 두 보스만 바지 95~100, 나머지 6명이 투구 125). 웹 검색(2026-12-04): 검은심연 나락 바지 묶음이 첫 두 보스에서 확인됨(space4games), 아탈학카르 신전은 보스마다 다르다는 표(pewpewshop, 자료 수집 중)로 NeedRoll 과 어긋남. 확정 자료가 없어 사용자 결정으로 던전의 모든 보스에 그 던전 도안 전부를 보여 준다.
> 지울 때: `Extra_Recipes.lua`, `Extra_RecipeData.lua`, toc 두 줄, `tools/make_recipes.py`, `tests/test15.py`, README·DESCRIPTION 의 한 줄. 검증: `tests/test15.py`.
> **아이콘 보기 도안 = 원본처럼 누르면 창 (같은 날, 사용자 요청)**: 아이콘 보기에서는 도안·제작 주문 아래 만드는 아이템 줄을 빼고(그 줄이 반대쪽 열을 한 칸씩 밀었음),
> 그냥 누르면 원본 `AtlasLoot.Button:ExtraItemFrame_GetFrame(칸, Recipe.GetRecipeDataForExtraFrame / Profession.GetDataForExtraFrame)` 창을 그 칸 아래에 연다 (다시 누르면 닫힘, Shift/Ctrl 은 그대로 링크·미리보기).
> 다시 그리기·보기 전환·스크롤로 칸 내용이 바뀔 때·창 닫을 때 `ExtraItemFrame_ClearFrame`. 원본 함수가 없거나 그 도안의 창 데이터가 없으면 그 도안만 예전처럼 아래 줄 (`BuildItemGrid(items, open, noMade)` 의 noMade 함수).
> 목록 보기는 그대로 아래 줄. 아이콘 보기 빈칸의 다른 원인은 원본 칸 번호(1~15 왼쪽, 16~30 오른쪽, 원작자가 종류별로 번호를 비움, 클래식 data.lua 도 같음) — 그대로 둔다. 검증: `tests/test16.py`.
> **보스 표에 붙은 공용 묶음 도안 (같은 날, 사용자 지적: 죽음의 폐광 스니드에만 붙은 Forever 도안 3개)**: 원본 data-forever.lua 는 Forever 묶음 도안을
> 와우헤드 드랍 기록이 있는 보스 한두 명 표에만 넣는다 (예: Plans: Veteran's Gloves = 스니드·쿠키). 같은 부위 묶음이 던전 보스 여러 명에 흩어져 있어 공용 드랍으로 본다.
> `make_recipes.py` 가 data-forever.lua 의 던전 보스 표를 훑어 다음 규칙에 맞는 도안을 그 던전 `던전 공용 도안` 에 넣는다: 아이템 번호 ≥ 200000, 대장기술·가죽세공·재봉술,
> 이름이 `Blueprint` 아님(캠핑 도면 = 보스 고유), ExtraList(일반몹) 표 제외. 이번 데이터로 94개 들어가고 34개 빠짐(Blueprint·Schematic·Formula·일반몹 전용).
> 데이터 줄 5번째 칸 `{ {NPC, 영어 이름}, ... }` → 줄 아래 `숙련도 80  ·  스니드, 쿠키 드랍 기록` (`L.RECIPE_SEEN`, 보스 이름은 NPC_KR → 사전).
> 보스를 누르면 이 묶음 도안(Extra_Recipes 의 `moved = true`)은 그 보스 전리품에서 빼고 아래 `던전 공용 도안` 에만 둔다
> (사용자 지적: 1.2.0 은 스니드 전리품에 역전용사의 장갑이 남아 스니드 전용처럼 보였음). 원본 칸 번호 자리는 아이콘 보기에서 빈칸.
> 그 밖에 보스 전리품에 이미 있는 아이템은 덧붙임에서 빼고, 빈 전문기술 머리글도 안 붙인다.
> **아이콘 보기 `던전 공용 도안` 줄 (같은 날, 사용자 요청)**: 원본 칸 번호 없이(`flat`) 보스 아래 덧붙임처럼 전문기술 머리글 한 줄 + 두 칸씩 (예전엔 가짜 칸 번호로 왼쪽/오른쪽 열에 섞였음). 목록 보기는 그대로.
> **툴팁 출처 줄 `보스 공용 - 던전, ...` (같은 날, 사용자 요청, v1.2.0)**: 다른 애드온이 도안 툴팁에 "던전 우두머리 랜덤 드랍 · 던전들" 을 보여 주는 것을 보고.
> 원본 Sources 는 공용 묶음 도안을 보스마다 한 줄("던전 - 보스"), source-forever-recipes 의 zones 도안을 "Drops in: 지역, ..." 한 줄로 쓴다 (Drops in 은 한글 번역 없음).
> SourceTip(한국어, `/alk 툴팁` 켬)이 그 도안의 전리품 아이콘 줄 첫 줄을 `보스 공용 - 던전, ...`(던전 목록 순서, 특정 몹 줄 빼고, 던전 데이터에 없는 지역 빼고: 예 16611)으로 바꾸고 나머지 줄은 글자를 비운다.
> 만들어지는 아이템 툴팁(도안 툴팁 안의 아이템 포함)은 원본 전문기술 줄 `대장기술 (80)` 아래 도안 출처 줄들을 그 한 줄로 바꾸거나 없으면 붙인다. 이미 앞줄에 있으면 또 안 쓴다.
> 데이터: `ns.RecipeSharedPlaces(도안)`, `ns.RecipeSharedByMade(아이템)` (Extra_Recipes.lua, 처음 물을 때 만듦; `Data.RecipeMade` 사용). 검증: `tests/test17.py`.
> 게임 확인(2026-12-04, 사용자): 잘 나옴 (비운 줄 문제 없음).
> **툴팁 Compact / 기본 (같은 날, 사용자 요청)**: 설정 `툴팁 출처 줄 한글 켜기/끄기` → `툴팁: Compact / 기본` (`L.OPT_TIP_COMPACT/DEFAULT`, `SourceTip.Set`, `/alk 툴팁 [기본|compact]`).
> 저장 값은 그대로 `MiniAtlasLootCompactDB.sourceTip` (false = 기본, 그 밖 = Compact) 이라 옮길 것 없음. Compact 는 영어 클라이언트에서도 켜짐:
> 공용 도안 한 줄은 `Shared boss drop - <게임 지역 이름>`, 이름 한글 바꾸기(Translate)만 한국어일 때. 검증: test8(영어), test14(설정 창), test17(/alk 툴팁 기본|compact).
> 같은 날: 평판 `한밤발톱 드루이드`(2758, Nightclaw Druids) 번역 고침 (`밤발톱` 이었음, 게임 koKR 지명 `한밤발톱 동굴`).
> **AtlasLoot 13061 (2026-12-06): 상업 관리국 페이지는 원본으로**: 원본에 `AzerothCommerceAuthority`(2586) / `DurotarSupplyAndLogistics`(2587) 평판 페이지가 생겨
> 우리 `Extra_Commerce.lua`, `tools/make_commerce.py`, 옛 test12, toc 의 그 줄·X-Credits 의 Backorder, `L.FAVOR*`, README·DESCRIPTION 의 줄을 지웠다 (위 v1.1.0 항목의 "지울 때" 대로).
> `Data.AddPage` 는 등록이 없어도 그대로 둔다. 한글 이름은 `ns.FACTION_KR[2586] = 아제로스 상업 관리국`, `[2587] = 듀로타 보급 및 병참국` (사용자 지정, 사용자가 "보금" 이라 쓴 것은 "보급" 오타로 봄).
> 새 test12 = 원본 페이지 한글 이름, 평판 단계 머리글, 우리가 붙인 페이지 없음. test8 은 영어 클라이언트에서 한글 없음.
> 같은 업데이트로 test5 의 번역 안 된 이름이 10개 (전문기술 `Stormcloth Set` 추가). 공식 한글 이름 미확인이라 그대로.
> **Forever 묶음 도안은 보스 레벨로 갈린다 (2026-12-06 조사, 같은 날 반영함)**: 사용자가 검은심연 나락에서 재봉 도안 두 개를 얻고
> "죽음의 폐광·그림자송곳니 = 재봉 75/100, 검은심연 = 100/125" 라고 추측. 와우헤드 Forever 아이템 페이지의 "Dropped by" (`g_listviews['dropped-by']`, 인앱 브라우저로 읽음):
>   75 Filigreed Shining Gown 253912 = 레벨 16~21 보스 (성난불길 협곡, 통곡의 동굴, 죽음의 폐광 VanCleef 빼고, 그림자송곳니 Rethilgore·Fel Steed·Shadow Charger), 보스마다 약 0.5~1%. 검은심연 없음
>   100 Filigreed Pristine Leggings 253938 = 레벨 21~26 보스 (통곡 21~22, 죽음의 폐광 VanCleef 21, 그림자송곳니 22~26, 검은심연 Ghamoo-ra·Sarevess 25, 감옥 Targorr 24)
>   125 Filigreed Pristine Circlet 253976 = 레벨 26~34 보스 (검은심연 Gelihast 26 부터 Aku'mai 28, 감옥 26~29, 놈리건, 가시덩굴 우리, 수도원 묘지·도서관)
> → 던전이 아니라 **보스 레벨 구간**으로 나온다 (경계 21·26 은 겹침). DungeonQuestAtlas(Data/Bosses.lua, 와우헤드 집계)의 던전별 숙련도 구간도 같다:
>   죽음의 폐광 재봉 75/100, 그림자송곳니 75/100, 검은심연 100/125, 감옥 100/125, 놈리건·가시덩굴 우리 125, 수도원 무기고·대성당 190, 마라우돈 235.
> 사용자가 검은심연에서 얻었다는 75 화장복(253912)은 와우헤드에 검은심연 출처가 하나도 없음 (검은심연 보스마다 약 6000~12000번 루팅 기록) → 다른 곳에서 얻었거나 100 다리보호구와 헷갈렸을 수 있음, 사용자에게 물음.
> 더 높은 단계도 같은 방식으로 확인: 190/200 (254038, 252843) = 레벨 37~45 보스, 235/250 (254096, 251403) = 46~55. 줄파락 Theka·Nekrum(45-46)은 둘 다.
> **반영**: `Extra_Recipes.lua` 의 `forBoss` 가 보스 표의 `Level` 로 단계를 고른다 (~20 / 21~25 / 26~34 / 35~45 / 46~, 걸치면 둘 다).
>   그 던전에 보스 단계가 없으면 가까운 아래 단계, 없으면 위 (그림자송곳니 Arugal 26 → 100, 와우헤드도 100 만). 레벨 없는 보스(검은바위 나락 Dark Coffer)는 전부.
>   특정 몹만 떨구는 줄(npc)은 보스 아래에서 뺀다 (검은바위 첨탑 하층 등은 보스 아래 덧붙임 없음). 단계는 대장기술·가죽세공·재봉술만, 다른 직업은 거르지 않음.
>   보스 표에서 옮긴(moved) 도안은 단계가 달라도 그 보스 아래에 둔다. 던전 줄(가운데 칸 맨 아래)은 그대로 전부. test15 9) 항목.
> **레벨 규칙 크로스 체크와 단계 채우기 (2026-12-06, 1.2.1 뒤, 사용자 요청)**: 레벨 구간 가설을 두 곳과 맞춰 봄.
>   DungeonQuestAtlas `Data/Bosses.lua` (와우헤드 Forever 집계, 보스 레벨 포함): 18개 던전 보스×묶음 도안 1142쌍, 구간 밖 0.
>   와우헤드 Forever 보스 페이지 (`/forever/npc=` 를 인앱 브라우저에서 fetch, `new Listview({... id: 'drops' ... data:[...]`):
>   보스 37명(성난불길~검은심연) 확인 뒤 "Human Verification"(405) 이 떠서 멈춤 (우회하지 않음). 구간 밖은 Arugal 26 → 95/100 (그림자송곳니에 125 가 없어 대체 규칙과 같음),
>   Fel Steed 125 투구 1/5106 (잡음). 같은 단계 보스는 똑같은 17개 (대장 5·가죽 6·재봉 6, 단계 1 가슴 / 2 다리 / 3 투구)를 0.4~0.8% 씩.
>   장갑·은빛 사슬 투구·가죽 두건·은빛 사슬 다리 계열은 와우헤드 보스 페이지에 없고 DQA 에 0.01~0.15% 로만 (같은 레벨 구간).
>   검은심연 Gelihast(26) 는 125 라서 경계 26 은 던전 따라 갈리는 듯.
> **반영**: (1) `zoneRows`: 던전에 있는 단계마다 원본이 어느 던전에든 올린 그 단계 도안(npc 줄 제외)을 다 넣는다 (원본 목록에 빠진 것: 통곡 재봉 75·100 전부,
>   경비병의 사슬 셔츠, 그림자송곳니·검은심연 재봉 100 다리, 125 서클릿 등). 209개 추가 중 123개는 DQA/와우헤드에서 그 던전 기록 확인, 나머지는 드문 계열이거나
>   붉은십자군 수도원 날개 공용 줄. 던전 줄·보스 아래·툴팁 `보스 공용` 장소 모두 같은 표. 원본 데이터 어디에도 없는 251384 / 252802 (DQA 는 검은심연에서 봄) 는 못 넣음.
>   (2) `NO_RECIPES` (npcID): 642 Sneed's Shredder (루팅 9442), 4627 Arugal's Voidwalker (루팅 3670) 는 도안 0 이라 보스 아래 덧붙임 없음.
>   놈리건 Techbot 도 DQA 에서 0 이지만 와우헤드 확인을 못 해서 그대로. test15 10) 항목.
>   (3) 설정 창 `던전 공용 도안` 줄 `규칙 보기` → 따로 뜨는 글 창 (`Options.ToggleRules`, `L.RECIPE_RULES`): 사용자 요청, 도안이 보스마다 하나하나 확인한 게 아니라
>   규칙으로 만든 것이라는 설명 (보스별 툴팁 안은 사용자가 "너무 많아 보임" 이라 안 함, 툴팁은 던전 이름만). 규칙을 바꾸면 이 글도 고칠 것. test14.
>   1.2.1 은 아직 배포 전이라 버전은 1.2.1 그대로, CHANGELOG 1.2.1 에 합침 (사용자 지시).
>   (4) 사용자 지적 "도안: 싸움꾼의 가죽 투구도 공용인데 보스 지정으로": 도안(252814)은 원본 보스 표에 없고, 원본이 만들어지는 투구 아이템 252512 를
>   검은심연·감옥·가시덩굴 우리·수도원 묘지 보스 표 4~12곳에 올림. 이런 아이템은 가죽 125 투구 여섯 개뿐 (252455/252456/252512~252515, DQA 주석도 "여러 보스 공용 가죽 투구 여섯").
>   규칙: 던전 공용 도안 줄의 도안이 만드는 아이템이 보스 표에 있으면 moved 처럼 전리품에서 빼고 그 도안을 덧붙임에 (Data.lua `madeBy`),
>   툴팁은 그 아이템의 보스별 전리품 줄을 "보스 공용" 한 줄로, 전문기술 줄은 도안 출처만 뺀다 (SourceTip.Shared). 투구 아이템 자체가 떨어지는지는 와우헤드 확인 못 함 (사람 확인 화면). test15 11), test17.
> **아탈학카르 신전 `직업퀘스트 보상` (2026-12-07, 사용자 요청, 1.2.2. 1.2.1 은 이미 배포됨)**: `Extra_ClassQuests.lua` (`Data.AddRows`). 원본 `퀘스트 보상`(QuestRewards.lua)에 직업 퀘스트가 없어서
>   따로 한 줄. 직업마다 머리글로 나누고(사용자 지시) 내 직업 먼저. Forever 는 성기사·주술사가 양 진영에 있으므로 진영과 상관없이 9개 직업 전부 (사용자 지시).
>   보상 28개는 DungeonQuestAtlas·ForeverDungeonJournal·ForeverDungeonLoot 가 같음, 게임 확인 전. 반대 진영 성기사·주술사의 퀘스트가 따로 있는지(번호·보상)는 자료가 없어 모름.
>   원본 신전 페이지에 그 직업 보상이 들어오면 그 직업은 빠진다. test18.
> **던전 `마법사 두루마리` (그림자송곳니 성채, 붉은십자군 수도원 도서관, 스칼로맨스) (2026-12-07, 사용자 요청, 1.2.3)**: `Extra_MageScrolls.lua`. 최면의 단검 7714 + 칼날의 두루마리 217496 = Narpas Sword 217497
>   (와우헤드 한글 이름 없음, method.gg·wowforever.be 의 링크 번호, 게임 확인 전). 재료 무기가 원본 보스 표에 있는 던전에 붙인다. 실버레인의 칼날 273637 + 사브르의 두루마리 277490 = 냉기화염 사브르 276631 (그림자송곳니),
>   마녀의 비수 13964 + 지혜의 두루마리 277504 = Wit's Edge 276632 (스칼로맨스). test19.
> **아이템 필터 (2026-12-09, 사용자 요청, 1.2.4, 게임 확인 전)**: 전리품 칸 `필터` 버튼 → 위쪽 판 (전체 체크/해제, 내 직업, 부위·방어구·무기·장비 아님).
>   보스 목록과 검색 결과 둘 다 (사용자 답), 필터 중엔 아이콘 보기도 당겨 채우기 (사용자 고름). 설계 `Docs/superpowers/specs/2026-12-09-item-filter-design.md`,
>   화면 `UI_DESIGN.md` "아이템 필터". test20. 게임에서 볼 것: 판 줄 넘김·높이(native 버튼 22px), `GetItemInfoInstant` 가 Forever 에 있는지(없으면 GetItemInfo 로),
>   Forever 직업별 무기·방어구가 클래식 표(`Filter.CLASS`)와 같은지.
>   1.2.17 (2026-12-27, 사용자 보고): 부위나 종류 한쪽만 골라도 나온다 (`bothPass`). 고르지 않은 쪽 묶음이 전부 꺼져 있으면 고른 쪽만 본다. 게임 확인 전.
> **신규 공격대 세 곳 `(임시) 보스` 줄 (2026-12-10, 사용자 요청, 레이드 연 날, 게임 확인 전)**: `Extra_Raids.lua`. 원본 AtlasLoot 13083 은 하이잘 정상(키 `MountHyjal`)·지하굴(`BarrowDeeps`)·오닉시아의 둥지(`OnyxiasLair`)를
>   `준비 중` 한 줄로만 둔다. 보스마다 `(임시) 보스` 줄(하이잘 13, 지하굴 8 + 기타 목록 아래 일반몹, 오닉시아 1), 아이템은 티어 토큰 / 장비 / 기타 순.
>   출처: 와우헤드 Forever NPC drops (희귀 이상, 2026-12-10 처치 수 적음) + ForeverDungeonJournal 3.0.5 `Systems/Raids.lua` LOOT·RAID_TRASH (합집합, 번호 0 은 뺌).
>   보스 순서·한글 이름도 FDJ koKR. 드랍 없는 보스(가시 의회, 라부스와 달리사, 델리나르 송우드, 소냐 다크할로우)는 `아직 드랍 정보 없음`.
>   오닉시아는 와우헤드 23번 처치 기록의 세계 드랍(일반·희귀 장비)·도안을 빼고, 주문책·가방·머리(진영별)는 넣었다.
>   원본 칸에 아이템이 들어오면 그 공격대의 임시 줄은 다 사라진다. 이름: `Barrow Deeps` = `지하굴` (예전 비공식 `묘지 심연`, FDJ koKR·사용자 표기),
>   원본이 하이잘 정상을 지역 이름 `Mount Hyjal` 로 적어 `Data.CONTENT_KR.MountHyjal = "하이잘 정상"` (사전은 지역명 `하이잘 산` 그대로). test21.
>   드랍표가 채워지면 다시 모을 것: 와우헤드 NPC 번호는 FDJ `RAID_NPCS` (우물 259866, 야생왕 256466 쪽에 드랍이 붙어 있음, 가시 의회 번호 모름).
> **신규 공격대 `(임시) 보충 드랍` (2026-12-11, 사용자 요청, 1.2.5, 게임 확인 전)**: 원본 AtlasLoot 13085 (12-11 07:39, 모듈 10개 모두) 가 세 곳 드랍표를 채웠다
>   (와우헤드에서 확인된 것만 114개, 가시 의회·야생왕·니투스·라부스와 달리사·장로 얽힌발톱·델리나르·소냐는 `NoLootYet()`, 하이잘 이름은 `Hyjal Summit`).
>   그래서 보스별 `(임시) 보스` 줄 대신 공격대마다 `(임시) 보충 드랍` 한 줄: 보스 이름 머리글 + 원본 공격대 표 어디에도 없는 아이템만 (실행할 때 원본 표와 비교, 원본 표마다 한 번 만들어 둠).
>   `perBoss`/`forBoss` 로 보스 전리품 아래에도 그 보스 몫 (원본 이름, 없으면 npcID 로 맞춤. 일반몹 같은 ExtraList 아래는 안 붙음, 검색은 보충 줄에서만).
>   보충 목록 271개 = 1.2.4 목록 + 와우헤드 12-11 drops (오닉시아 56킬·반달라 172킬 등, 오닉시아는 17000 이상 번호만) + wowtbc.gg 하이잘·지하굴 표 (이름뿐이라
>   ForeverMyBis 0.2.75 `Data/Items.lua` 이름으로 번호 찾음, 토큰 9개는 직접). 278474 는 1.2.4·와우헤드가 카스리스, wowtbc 가 니투스라 카스리스에만.
>   와우헤드 272679 의 276894(고대 구루바시 우상)는 상관없는 아이템이라 뺌. ForeverMyBis 의 드랍 출처(`so`)는 1.2.4 목록 안에 다 있었다.
>   보스 21명 + `Hyjal Summit` 한글 이름을 `tools/forever_kr.json` 과 Dict.lua 끝에 넣음 (FDJ koKR). Labels: `TEMP_EXTRA`, `TEMP_TRASH` 만 남김. test21 다시 씀.
>   AtlasLoot 13085 에 새로 생긴 재봉 `Stormcloth Set` = `폭풍매듭 세트` (와우헤드 한국어 아이템 이름 `폭풍매듭 조끼` 등) 를 Dict.lua 끝에 넣음. test5 는 다시 퀘스트 아이콘 9개만.
> **수집품 > 던전 세트의 던전 드랍 세트 세 줄 (2026-12-11, 사용자 요청·이름은 제안 받아들임, 1.2.5, 게임 확인 전)**: `Data.EXTRA` 의 DungeonSets 에 `성장 던전 세트`·`스칼로맨스 세트`·`60 던전 세트`.
>   새 왼쪽 묶음 대신 기존 던전 세트 페이지에 줄을 더함 (원본 `기타 세트(MiscSetsForever)` 는 방어구 종류별로 섞여 있음, 그건 그대로). 세트 칸 네 번째 값 = 드랍 던전 키 (`L.SET_PLACE`, 역할 `L.ROLE` 과 같은 자리).
>   드랍 던전은 원본 Forever 던전 드랍표에서 부위 번호로 확인. 무쇠매듭(520)은 60 던전 여러 곳.
>   Forever 신규 던전 세트 4개는 원본 ItemSet.lua 에 없어서 `Data.OWN_SETS` (와우헤드 Forever item-sets 목록의 `new`, 2026-12-11):
>   2133 Rotmender's Raiment(로데론의 폐허, 천 22~24), 2134 Violet Sorcerer's Vestments(달라란, 천 32~35), 2135 Krol'dok Battlegear(크롤도크 보루, 판금 45~46), 2136 Defias Enforcer's Garb(알카즈 감옥, 가죽 53~55).
>   이름: 한국어 화면은 `OWN_SETS` 여섯째 칸 한글 이름(사용자 표기: 부패치유사의 의복, 보랏빛 마술사의 예복, 크롤도크 전투 장비, 데피아즈단 집행자의 의복), 그 밖에는 게임 `GetItemSetInfo`, 없으면 영어. 원본 세트 표에 들어오면 원본 것을 쓴다. 와우헤드 `new` 세트 중 나머지(2098~2115 Manaflare 등 18개 출처 모름 = 신규 공격대 티어 추정,
>   2138~2146 레벨 30 영웅 세트 9개, Blessing of Kalimdor 등 필드 드랍, Blessed Plate 제작)는 던전 드랍이 아니라 뺌. test22, test9 는 Forever 줄을 이름으로 찾게 고침.
> **티어 토큰 → 직업별 티어 부위 (2026-12-12, 사용자 요청, 1.2.6, 게임 확인 전)**: AtlasLoot 13089 (12-12 01:14) 에 `수집품 > 티어 세트 > 티어 1 세트` (Forever T1, ItemSet 2098~2115) 가 생김. 토큰과 세트는 원본에서 안 이어짐.
>   `Data.TIER_TOKENS[토큰] = { 부위 번호, 계열 }` + `TIER1_SETS` (계열별 직업·역할, 역할은 FDJ TierSets.lua `SETS3`). 부위는 `Data.SetItems(세트)[부위 번호]` (머리·어깨·가슴·장갑·다리·발, 와우헤드 툴팁으로 108개 확인).
>   펼침은 세트와 같은 `openSets` 에 `"tok"..토큰` 키. 부위 줄 note = "직업 · 역할". 검색 색인에 토큰 부위를 `ofToken` 항목으로 넣음. Shift/Ctrl 클릭은 아이템 그대로.
>   토큰 드랍: 머리 오닉시아, 어깨 카스리스, 가슴 야생왕(와우헤드는 Valdrus Blackthorne 도), 발 스틸윈드, 장갑(279034~6)·다리(279037~9)는 아직 어디에도 없음.
>   교환은 퀘스트 (가슴 Warden 토큰: Loren Ravenlock `Heart of Flesh, Heart of Stone` 99020, 운고로 Shaper's Terrace 심장 2개), 보상 아이템은 와우헤드에 아직 없음. test23.
> **AtlasLoot 13089 확인 (2026-12-12)**: 보충 줄 271개 중 212개가 원본에 들어감(저절로 빠짐). 원본·보충 어디에도 없는 새 드랍 13개 찾음 → 사용자 요청으로 1.2.6 에서 `Extra_Raids.lua` 에 넣음 (scratchpad `new2.json`, 228350 은 뺌). test21 은 13089 기준으로 고침 (반달라·야생왕은 보충 몫 없음, 카스리스 보충 278463·278474·278505, 새 13개 확인, 278505 검색). 원본이 더 올리면 test21 기대값을 다시 맞춰야 함.
> **AtlasLoot 13094 · 전설 탈드라미르 (2026-12-12 저녁, 1.2.7, 게임 확인 전. 1.2.6 은 토큰 + 13개까지로 이미 배포됨)**: 원본 13094 가 지하굴 전부와 13개 대부분을 올림 → 보충 31개 남음 (하이잘 15칸·오닉시아), 지하굴 보충 줄 없음. 와우헤드 NPC drops 재비교로 아나라 279487 추가 (지하굴 248824 · 오닉시아 249429 는 무두질 재료라 뺌, 야생왕 페이지는 drops 없음). FDJ 3.0.7 그대로, FMB 0.2.82.
>   전설 탈드라미르(266153): 원본에 없음. `Extra_Legendary.lua` 가 수집품 `LegendarysForever` 와 하이잘 정상(`MountHyjal`, below) 에 같은 줄. 아이템 번호는 와우헤드 가이드 `taldramir-the-whispering-wood-legendary-walkthrough` 의 링크 (단계 266151·266217·266152·271789·266153, 그릇 266144~266150(266148 없음), 도안 266132~266137, 재료 266138~266143). 시작 지팡이 266151 은 Extra_Raids 니투스 보충에도. test24. test21 은 13094 기준으로 다시 고침.
>   능력치 필터 · 던전 `전체` 줄 (2027-01-02, 사용자 요청 "다른 사람은 능력치 체크하고 각 던전 아이템을 본다 / 맨 위는 1보스가 아니라 전체, 공용은 가장 아래", 1.2.18, 게임 확인 전): 설계 `Docs/superpowers/specs/2027-01-02-stat-filter-all-row-design.md`.
>   (1) `Data:AllRow`·`BuildAllList` (Data.lua). `BuildBossList` 에는 넣지 않고 Core `SelectDungeon` 이 맨 앞에 끼운다: 왼쪽 검색, 아이템 검색 목록, 검수, 즐겨찾기가 원본 줄만 보게. index = `Data.ALL` ("all"), `db.lastBoss` 에도 그대로 저장. 머리글 `top` (Filter.Apply 단계 -1), `go` 로 그 보스 이동. 덧붙임의 `common` = 보스마다 똑같은 공용 목록 (perBoss + below).
>   (2) `Filter.STATS`·`detailPass` (Filter.lua). 아이템 정보는 이름 검색의 대기열(`ItemName`, `Filter.Loaded`)로 받고, 못 받은 것은 `Filter.pending` / `missing`. 검색을 안 열었으면 1초마다 `ns.FilterArrived` 가 지금 목록의 `pending` 만 본다 (`waiting` 전체를 보면 먼저 보던 던전의 답 없는 아이템 때문에 목록을 매초 다시 만든다). 검색 중에는 `ns.PollNames` 가 그 검색이 이름을 못 본 아이템(`search.asked`)만 본다. 받기를 그만둔 뒤 온 정보는 `missing` 과 `ns.NameArrived` 로. 빈 `GetItemStats` 결과는 기억하지 않는다. (3) 판 두 장 · 저장한 필터 (`BuildFilterPanel` 의 detail, `db.filterSets`).
>   게임에서 확인할 것: `GetItemStats` 가 "착용 효과" 능력치(치유력, 적중, 마나/5초)를 열쇠로 주는지 (다른 애드온 세 개가 그렇게 읽음), 판 줄 배치, 레벨 칸 입력. test39 · test40 · test41.
>   찾았지만 안 고친 것: `FillData` 가 저장된 칸이 없을 때 머리글 줄(key = nil)을 "찾음" 으로 봐서 탭을 처음 열면 아무 칸도 안 골라진다 (주석의 의도는 첫 칸).
>   하이잘의 수호자 탄약 설계도 (2026-12-28, 사용자 요청, 1.2.17 에 합쳐 ZIP 다시 만듦, 게임 확인 전): `Extra_RaidQuests.lua` 끝, 평판 칸 `GuardiansOfHyjal` 에 `퀘스트 보상` 줄. 퀘스트 96414, 보상 274389 / 274390 중 하나. 조건은 Questie 이슈 8868, 나머지 하나를 받는 때(후속 96415, 우호적으로 보임)는 미확인이라 적지 않음. test25.
>   하이잘 연금술 · 마법부여 도안과 클래식 퀘스트 보상 도안 (2026-12-28, 사용자 요청, 1.2.17 에 합쳐 ZIP 다시 만듦, 게임 확인 전): 같은 파일. 하이잘은 `HYJAL` 표(퀘스트 셋), 전문기술 탭은 `QUEST_RECIPES`(도안 59종).
>   퀘스트 · 주는 사람 · 좌표 · 레벨은 QuestieDB, 한국어 이름은 와우헤드 Forever 한국어. 뺀 것: 원본이 이미 싣는 것(축제 도안, 술푸론 망치, 키메로크), 원본 툴팁에 출처가 나오는 Forever 신규 퀘스트 도안.
>   아직 출처를 모르는 도안: 폭죽 12종, Argent · Devilcore 등. 죽음의 고개 `조리법: 무쇠비늘 철갑어`(바닥 물건, Questie 694054)는 안 넣었다.
>   오닉시아 머리 보상 (2026-12-13, 1.2.8, 게임 확인 전. 1.2.7 은 탈드라미르 · 13094 재확인까지로 배포): `Extra_RaidQuests.lua` 가 `OnyxiasLair` 기타 목록 아래 `퀘스트 보상` 줄 (en "Quest Rewards"). 내 진영 머리 퀘스트(7495 볼바르 / 7490 스랄) 머리글 + 머리(18423/18422) + `보상 (하나 선택)` 18406·18403·18404. 보상은 와우헤드 Forever 퀘스트 7496 (플레이어 댓글로 확인) · ForeverDungeonLoot · NeedRoll · 원본 Token.lua 가 같음. 원본 DUNGEON_QUESTS 에는 공격대가 없음. 원본 페이지에 보상이 들어오면 줄이 사라짐. 다른 공격대 퀘스트 보상도 이 파일 `RAIDS` 표에 더하면 됨. test25.
>   합치기 · 교환 아이템 (2026-12-22, 사용자 피드백 "장트 술트 합친 게 표시가 안 돼 불편", 1.2.13, 게임 확인 전): 원본 Token.lua 표 전체를 화면 아이템과 대조해 빠진 연결을 `Data.COMBINES` (Data.lua, 카드 묶음 아래)에 우리 표로 넣음. 묶음 = from(누르는 재료 + 던전 · 보스 · NPC) / gives(결과 + `L.COMBINE` 설명 키, 진영) / mats(그 밖의 재료, 개수) / back(열쇠 목록의 결과 줄도 누름: 7733, 12344).
>   `Data.COMBINE_TOKENS[아이템]` 으로 `IsToken` · `TokenPieces` 를 책 · 카드와 같은 길로. 재료 줄은 `part = true` 라 검색에 안 넣음 (결과만). 도면으로 만드는 갑옷(12618~12620)은 제작 탭에 나오므로 토큰으로 두지 않음.
>   원본과 다른 점(와우헤드 Forever 확인): 고급 방어구제작은 합친 책(18769~18771)을 도서관에 내야 도면(퀘스트 7649~7651), 지하굴 파편 → 277154 → 277136(퀘스트 97252)은 원본에 없음, 부서진 목걸이 호드 보상 7888. 뺀 것: 은빛 여명회 휘장(낙스라마스), 보석 주머니 내용물. test32 가 원본 Token.lua · 드랍표와 대조.
>   원본 13158 맞춤 (2026-12-22, 1.2.13, 게임 확인 전): 지하굴 새 보스 `Umbrinoth` = `움브리노스` (Dict.lua, ForeverDungeonLoot 표기, 공식 이름 미확인). 보충 드랍은 하이잘 272403 하나 + 오닉시아 책·도안만 남음 (목록은 옛 원본용으로 그대로). 무역상 17개 판매 중단 (원본 변경 기록 · NeedRoll · ForeverDungeonJournal 이 같음) → `SNAPSHOT` 에서 빼고, `priceOf` 는 원본 페이지를 읽었으면 그 페이지만 봄.
>   움브리노스 엄니 278990 · 280573 은 ForeverDungeonLoot 이 "추정" 으로만 올려 넣지 않음. test21 · test24 · test30 기대값을 13158 로 고침. 남은 실패는 예전부터 있던 test4 1 · test5 1 · test7 1 · test11 9.
>   즐겨찾기 (2026-12-25, 사용자 요청 "던전별 드랍 모음처럼 카드로, 적중 배지는 빼고", 1.2.14, 카드 · 소제목은 게임 확인, 접기 · 목록 보기 · 화살표는 확인 전): `Favorites.lua`, test33. 설계 `Docs/superpowers/specs/2026-12-25-favorites-tab-design.md`. 저장은 캐릭터별 `MiniAtlasLootCompactCharDB`. 퀘스트 플러그인이 탭을 바꾼 뒤 `c2`/`c3` 를 다시 보이므로 두 칸 OnShow 에서 도로 숨긴다. 첫 게임 확인 뒤 사용자 요청으로 부위를 아랫줄로, 보스 소제목, 출처 필터(`favFilter`, 던전 필터와 따로), 공용 도안 따로(`ns.RecipeCommon`), 카드 접기(`favClosed`)를 더함. 게임에서 볼 것: 필터 판과 소제목 모양, 별 위치(아이콘 모서리 · 목록 줄 끝), 긴 이름 잘림, 좁은 창에서 탭 여섯 개, 플러그인을 켠 상태.
>   아이템 이름 검색 (2026-12-25, 사용자 제보 "악령들린 책략의 반지가 검색에 안 나옴", 1.2.14, 게임 확인 전): 한 번 물어본 이름은 도착 알림만 기다려 "받는 중" 에 남던 것을 고침. 캐시를 먼저 보고(`ItemName`), 1초마다 확인(`ns.PollNames`), 보낼 때 횟수를 세어 3번까지(`ns.SendNames`). test34. `BuildFrame` 은 upvalue 60개 한도라 새 함수는 `ns` 에 둔다.
>   지하굴 추정 드랍 (2026-12-25, 사용자 승인, 1.2.14, 게임 확인 전): 원본 13262 와 다른 애드온을 대조해 움브리노스 12 · 소냐 2 를 `Extra_Raids.lua` 네 번째 칸(추정)에. 줄마다 `L.TEMP_GUESS`. 전에 뺐던 엄니 278990 · 280573 도 이번에 넣음. 미룬 것: 퀘스트 보상 276786 (퀘스트 97273) · 286014 (92545) 는 ForeverDungeonJournal 한 곳뿐. 온라인에는 원본 13313 이 나와 있음.
>   신규 공격대 드랍 재확인 (2027-01-03, 사용자 요청 "세 공격대 드랍 템들 한번 체크", 1.2.18 에 합쳐 ZIP 다시 만듦, 게임 확인 전): 원본 13578 · NeedRoll 2.8.0 · ForeverDungeonLoot 1.15.17 · DungeonQuestAtlas 5.01 · ForeverDungeonJournal 4.0.3 · ForeverLevelingBiS · BeestersDungeonMaps 의 보스별 목록을 프로그램으로 맞추고, 나온 아이템 약 470개의 와우헤드 툴팁(`nether.wowhead.com/forever/tooltip/item/번호`, "Dropped by" · "Drop Chance")과 대조.
>     와우헤드와 보스가 어긋난 아이템은 없음. 움브리노스는 드랍 기록이 생겨 추정 7개 확정 + 278948 · 278972 · 278974 추가. 하이잘 일반몹 도안 279303 · 279310 · 279311 · 279314 추가 (wowf.io 드랍 횟수). 추정 추가: 278452 니투스, 278987 소냐 (NeedRoll · wowtbc.gg 는 움브리노스). 21106 은 원본이 뺐고 와우헤드 · wowf.io 에 드랍 기록이 없어 추정으로.
>     오닉시아의 책 · 도면 · 보석 자루 14개는 2026-12-11 와우헤드 오닉시아 드랍표(56킬)에서 온 것이라 추정 표시 없이 둠 (툴팁에는 출처가 여럿인 아이템의 드랍 줄이 안 나온다. 원본이 올린 21108 · 18705 도 그렇다).
>     와우헤드에 드랍 기록이 아직 하나도 없는 보스: 소냐 다크할로우, 델리나르 송우드 (원본이 올린 것도 가이드 기준). 니투스도 9개는 기록 없음. 다음에 볼 때 이 셋부터.
>     안 넣은 것: 지하굴 일반몹 12717 · 17414 · 17683 · 22393 (DungeonQuestAtlas 와 method.gg 만, 드랍 기록 없음), 276786 (소냐 드랍이 아니라 글레이브 269027 퀘스트 97273 보상). 다른 애드온이 278408 · 278411 · 278441 을 다른 보스에 적지만 와우헤드에 기록이 없거나 원본과 같아 원본대로 둠.
>   전체 검색 (2026-12-26, 사용자 요청 "어디에 속하는지 모를 때 한 번에", 1.2.15, 게임 확인 전): 검색창 왼쪽 `전체 검색` 버튼 (`db.searchAll`, 기본 꺼짐). 화면 탭은 그대로 두고 `Data.For(탭)` 대리 객체로 읽음. `ns.SearchTabs` 가 화면 갱신마다 모듈 하나씩 열고 목록을 모음. 결과 `go.tab` 으로 이동 · 즐겨찾기. 게임에서 볼 것: 처음 켤 때 멈칫하는 정도, 이름 받는 시간, 버튼과 제목 자리. test35. 원본 13328 이 지하굴 추정 5개를 올려 우리 줄은 9개.
>   무작위 옵션 표시 (2026-12-26, 사용자 요청, 1.2.15): 이름 뒤에 흰색 `(무작위 옵션)` (처음엔 부위 줄, 사용자 의견으로 옮김. 채팅 링크에는 없음). 처음엔 게임 툴팁의 `<무작위 마법부여>` 줄을 읽었으나 게임에서 안 나와(그 줄이 없음) 번호 목록 `Data.RANDOM_ITEMS` 45개로 바꿈. 원본이 새 던전 장비를 올리면 목록도 볼 것 (test36 이 ForeverDungeonLoot 가 깔려 있으면 대조).
>   원하는 옵션 고르기 (2026-12-26, 사용자 요청, 1.2.15, 게임 확인 전): `Favorites.lua` 맨 아래 `ns.RandomPick`. 처음엔 새 파일이었으나 게임을 켜 둔 채 /reload 하면 새 파일이 안 불러와져 즐겨찾기 탭이 멈춰서 합침 (앞으로도 새 파일을 추가하면 재시작 필요). 무작위 옵션 장비를 즐겨찾기에 넣으면 선택판, 즐겨찾기 탭에서 오른쪽 클릭으로 다시. 바깥 누름은 `GLOBAL_MOUSE_DOWN` 으로 닫음. 옵션마다 한 줄(사용자 의견: 묶으면 능력치를 알 수 없음), 능력치는 `item:번호::::::::::::1:링크 번호` 를 `GetItemStats` 로 읽은 차이, 툴팁도 그 링크. 아이템별 옵션과 링크 번호 `Data.RANDOM_TREES` 는 wago.tools 의 게임 데이터(1.60.1.71619 ItemXBonusTree / ItemBonusTreeNode / ItemBonus)에서 뽑음. 방어도가 오르는 접미사는 Forever 에 없음(방어의 = 방어 숙련). 게임에서 볼 것: 판 자리, 버튼 글자 잘림, 바깥 눌러 닫힘. test37.
>   다른 내 캐릭터의 즐겨찾기 (2026-12-26, 사용자 요청, 1.2.16, 외형은 사용자 확정): 캐릭터별 저장값은 다른 캐릭터에서 못 읽어 계정 공용 `favChars["주이름 보조이름-서버"]` (Forever 의 UnitName 은 주이름, 보조이름을 준다. 주이름만 쓰면 같은 주이름끼리 덮어씀) 에도 둔다 (내 것은 같은 표, 캐릭터별 저장값이 기준). 탭을 열 때마다 나부터, 다른 캐릭터는 보기와 복사만. test38. 고르는 상자는 `UI.Dropdown`(빨간 버튼은 펼침 메뉴로 안 보인다는 의견), 게임 창 모양은 화면 전체가 `panel.back` 칸 하나 + 카드는 얇은 테두리 (단순 모양은 그대로). 이름은 등록할 때의 글자를 저장하므로 언어를 바꾸면 그 탭을 열 때 `Fav.Sync` 가 모든 캐릭터 것을 맞춘다. npcID 없는 칸의 소제목과 영어 클라이언트의 한글 캐릭터 이름(네모)은 그대로 두기로 함.
>   창 크기 모드 · 칸 너비 · 원래 크기 버튼 (2026-12-17, 사용자 세 명 의견: ① 지금 배율 끌기 좋음 ② 배율 말고 창 가로·세로만 줄이고 칸 가로 조정 ③ 설정 안 가고 바로 리셋하는 작은 버튼. 사용자 결정 = 설정에서 고르기, 1.2.12, 게임 확인 전):
>   (같은 날 이어서, 사용자 피드백 "좁힐 때 던전·보스 이름만, 레벨·신규·순번 필요 없음 / 기본값은 창 크기"): 칸 최소 너비 120/110 으로 낮춤, 목록 칸 < 200 이면 레벨·신규, 보스 칸 < 190 이면 번호·레벨·해골 숨김 (`narrow1/2`, ApplyLayout 이 정하고 목록 Refresh). 기본값 = 창 크기 (`db.gripMode ~= "scale"`, `ns.GripSizeMode`). 퀘스트 플러그인(별도 저장소 MiniAtlasLootCompactQuestPulgin-Forever)은 가운데 칸 위 탭 76×2, `내 직업/모든 직업` 112×2 고정 너비라 좁은 보스 칸에서 잘림 → 플러그인 쪽에서 칸 너비에 맞출 일. 퀘스트 본문 줄바꿈도 그리기 때 q3 너비라 너비가 바뀌면 다시 그려야 함. → 플러그인 1.0.1 에서 고침 (칸 OnSizeChanged 로 버튼 너비 (c2-16)/2, 내용 다시 그림).
>   (사용자 피드백 "크기 줄어들 때 신규 표기와 레벨도 사라져서 가로 사이즈 줄어들었으면", 1.2.12 에 합침): 창을 줄여도 목록 칸이 250 그대로였던 문제. 처음엔 전리품 330 다음에 목록·보스를 같이 줄였는데, 게임에서는 첫 줄 탭 때문에 창이 760~780 아래로 안 줄어 목록 200 / 보스 190 에서 멈춤 → 보스 번호·레벨이 오히려 안 빠지고 목록도 거의 안 줆 (사용자 확인). 지금 `ColumnWidths` 순서: 목록 → NAMES_C1 170, 보스 → NAMES_C2 170, 전리품 → 330, 그다음 목록·보스를 최소(120/110)까지 비례. 바라는 너비 `db.cols = { 목록, 보스, 전리품(최대 COL3 510) }` (칸 경계를 끌 때 그때 전리품 너비를 셋째로 저장, 옛 두 칸 값은 전리품 510). 기본 너비로 1000 → 210/240/510, 900 → 170/180/510, 760 → 170/170/380.
>   (사용자 요청 "넓히면 아이콘 한 줄 3~4개, 최소 너비 더 줄여 아이콘 한 줄 1개, 그때 목록 보기는 이름만"): MIN_C3 330 → 250. ApplyLayout 이 `gridCols` = floor((c3 - 14 + 4) / 234) (1 이상, 상한 없음: 사용자 "최소 너비만 지키고 비율로") 를 정하고 바뀌면 RebuildItems. `Data.BuildItemGrid/BuildFlatGrid(…, cols)`: 2 = 원본 배치 { left, right } 그대로, 그 밖에는 `addColumns` 가 페이지마다 칸 1~30 순서 + 남는 것을 (하위 줄은 제 항목 바로 뒤) 세로로 채워 { cells = {…} }. 칸 높이는 고르게 (9개 4칸 = 3/2/2/2. 처음엔 올림으로 잘라 3/3/3/0 이 되어 검은바위 나락 불의군주 록코르 등이 3칸만 찼음, 사용자 확인). 줄 위젯은 처음 칸 2개 (`row.cells`, L/R = 1/2), 더 넓으면 `LayoutGridRow` 가 더 만든다, `LayoutGridRow` 가 너비 c3 - 14 를 나눔. `narrow3` (c3 < 420): 목록 보기 sub 숨김. 난이도 버튼이 제목 줄(64 + 버튼들 > c3 - 보기·필터 버튼)에 안 들어가면 `diffDown` → 제목 줄 아래(-26), 필터 판·목록은 -50 부터 (`PlaceItemLists`). 첫 줄: `UpdateTopRow` 가 탭 + 12 + 오른쪽 묶음(전체 글자) + 단순 모양 제목이 안 들어가면 `ORIGINAL_SHORT`(원본, 48) · `RESET_SIZE_SHORT`(초기화, 56), 제목 숨김. `MinWidth` = 탭 + 12 + 짧은 묶음 (optRight 12 게임 / 40 단순 + 56 + 6 + 48 + 6 + 56). 목록 칸 단계 `stage1`: < 225 신규 빼기(이름 오른쪽 -40), < 180 레벨도(-4). 가장 작은 창 너비 `MinWidth` = 마지막 탭 오른쪽 + 12 + 오른쪽 버튼 묶음(원래 크기 버튼 왼쪽부터), 단순 모양은 제목 폭도, 최소 600, 못 재면 760. 끌기 시작할 때 한 번 잰다 (`drag.minW`).
>   `db.gripMode` "size"(기본, nil 도) | "scale" (설정 창 `모서리 끌기`, `ns.SetGripMode`). size 면 모서리 끌기 = `db.size = {w, h}` (창 좌표, 최소 760×480, 최대 화면/배율), 더블클릭 = nil. 칸 경계 버튼 둘(`frame.split1/2`, 칸 오른쪽 8px 틈) = `db.cols = {목록, 보스}` (최소 160/140, 전리품 ≥ 330), 더블클릭 = nil.
>   `ApplyLayout` (Core.lua, BuildSizeGrip 위): 창 SetSize, `PlaceColumn` 으로 세 칸 다시 놓기, 목록 검색창 너비, 이름 줄 위치, 필터 판 `p.Layout(너비)` (버튼 다시 늘어놓기, 예전에는 COL3 고정). 칸 목록은 UI.List 가 높이로 줄 수를 다시 센다. 좁은 창에서 저장 너비가 안 맞으면 `ColumnWidths` 가 보스 칸부터 줄임(저장값은 그대로).
>   `원래 크기` 버튼(`frame.resetSizeButton`, AtlasLoot 원본 버튼 왼쪽, 단순 모양 제목은 그 왼쪽으로) = `ns.ResetSize` (배율 1 + size/cols nil, 왼쪽 위 제자리). `OPT_SCALE` 은 `창 배율` 로 이름 바꿈. 아이콘 보기 칸 두 개는 줄 가운데 기준이라 저절로 늘고 줆. 첫 줄(탭 다섯 + 원래 크기 + 원본 + 설정)이 760 에서 안 겹치는지는 게임 확인 필요. test31.
>   창 크기 손잡이 (2026-12-17, 사용자에게 온 요청 "화면 크기를 작게", 사용자 결정 = 모서리 끌기, 1.2.12, 게임 확인 전): 창 오른쪽 아래 16px 버튼(`frame.sizeGrip`, 채팅창 SizeGrabber 텍스처). 끌면 커서를 창 대각선에 내린 길이 = 새 배율 → `ns.SetScale` (0.5 ~ 2, 화면 가로·세로를 넘지 않게) + `ns.ScaleAround` 가 왼쪽 위를 제자리에 (db.point = TOPLEFT/BOTTOMLEFT). 더블클릭 = 1. 3단 배치(1040×772)는 그대로 = 글자도 같이 작아짐. 창 자체 크기를 바꾸는 방식(글자 유지, 칸 다시 배치)은 처음엔 안 했다가 위 `창 크기 모드` 로 넣음. `ns.SetScale` 이 설정 창 숫자도 새로 그림. test29.
>   언더마인 무역상 (2026-12-17, 사용자 요청 "순찰자의 허리띠 어디서 나온거지 / 레알 말고 무법항 <언더마인 무역상> / 자기 직업으로 그룹핑 / 툴팁이 안 나와서 없는 줄", 1.2.12, 게임 확인 전): `Extra_Vendors.lua`. 원본 수집품 `TarnishedUndermineRealForever`(픽스 시직스 NPC 227853, 가시덤불 28.4,75.8 = 무법항).
>   (1) 이름: `Data.CONTENT_NAMES[키] = L 키` (새로 만듦, 두 언어 모두, `BuildContentList`). (2) `Data.AddRows` 줄에 `hides`(원본 c.items 표 목록, 가운데 칸에서 뺌)와 `at`(뺀 줄 자리에 둠)을 새로 넣음 (`BuildBossList`). 원본 줄의 아이템이 모두 `CLASSES`(와우헤드 reqclass) 에 있을 때만 뺀다 → 모르는 아이템이 생기면 원본 줄이 다시 나옴. 직업 머리글 + 내 직업 먼저 (Extra_ClassQuests 와 같은 모양).
>   (3) 툴팁: 원본 Sources 는 상인 물건을 VendorPrice(정적 표 + 상인 창 스캔 `dbGlobal.VendorPrice`) 로만 보여 주고, Forever 출처 표(BuildForeverSource)는 던전 모듈만 읽어서 이 물건에는 줄이 없었다. `AtlasLoot.Tooltip:AddHookFunction("OnTooltipSetItem", ns.VendorTooltip)` 로 한 줄 (가격은 수집품 모듈을 불렀으면 원본 페이지에서, 아니면 SNAPSHOT). `SourceTip.Enabled()` 가 false(툴팁 모양 기본)면 안 붙임. 상인 창을 연 뒤(원본 `VendorPrice.ItemHasVendorPrice`)에는 원본 "상인: 가격" 줄이 있으니 우리 줄은 가격 없이 파는 곳만. test30.
>   다크문 카드 (2026-12-17, 사용자 요청 "다크문 카드들을 확인할수있는게 없으려나", 1.2.12, 게임 확인 전): 원본 수집품 `DarkmoonForever` 의 두 번째 줄(en "Classic")은 카드 묶음 넷(19228·19257·19267·19277)만 두고 Token.lua 다크문 카드 줄(묶음 클릭)로 완성 카드 + 카드 8장을 보여 줌. 쿠엘세라와 같은 이유로 안 보였음.
>   `Data.DECK_TOKENS` (Data.lua, 책 옆): 묶음 → { 완성 카드 (`DECK_CARD` 설명), 카드 8장 }. `IsToken`·`TokenPieces`·툴팁(`HELP_DECK`)은 책과 같은 길. 줄 이름은 `Data.ROW_NAMES` (원본 키 + 원본 영어 이름 → L 키, `BuildBossList` 에서 kr 만 바꿈, 검색 머리글도 따라감) 로 `카드 묶음`. 같은 Token.lua 에 SoD 묶음(235275~235278)도 있지만 Forever 페이지에는 없음. Forever 신규 다크문 카드는 원본 데이터에 없어 모름. test28.
>   쿠엘세라 (2026-12-15, 사용자 요청 "쿠엘세라가 없네", 1.2.11 (1.2.10 은 이미 배포됨), 게임 확인 전): 원본 DM_BOOKS 는 `--{ 16, 18348 }` 로 막아 두고 Token.lua `[18401] = { 18348 }` (책 클릭)으로만 보여 줌. 우리는 Token 표를 안 읽어서 화면·검색 어디에도 없었음.
>   (1) `Data.BOOK_TOKENS` (Data.lua, 티어 토큰 옆): 혈투의 전장 책 10권 → 얻는 아이템 (Token.lua 도서 줄 그대로). `Data.IsToken(e)` 가 티어 토큰 + 책, `noToken` 줄은 제외. 펼침·검색·툴팁(`HELP_BOOK`)은 티어 토큰과 같은 길.
>   (2) `Extra_RaidQuests.lua` 의 `RAIDS.OnyxiasLair` 를 묶음 목록으로: 머리 퀘스트 묶음 + 쿠엘세라 묶음 (7509 "The Forging of Quel'Serrar", 시작 18401 `noToken`, 라이드로스, 보상 18348, 진영 없음). 원본 페이지에 묶음 보상이 들어오면 그 묶음만 사라짐. test25.
>   미니맵 버튼 정리 (2026-12-14, 1.2.10, 게임 확인 전): 왼쪽 = 창, 오른쪽 = 설정, Shift+클릭 = 원본 창. 원본 미니맵 버튼 숨기기 `db.hideOriginalIcon` (`ns.SetOriginalIconHidden`, 설정 창 줄) 기본 켜짐 = 사용자 결정 (버튼이 너무 많아서). LibDBIcon 이 PLAYER_LOGIN 에 버튼을 다 보이게 하므로 PLAYER_ENTERING_WORLD 에서 `Icon:Hide("AtlasLoot")`. 원본 저장값(global.minimap)은 안 건드림, 되돌릴 때 `Refresh` 로 원본 설정대로. 업데이트할 때 우리 버튼이 꺼져 있던 사람은 처음 값이 꺼짐. test26.
>   미구현 세트 (2026-12-14, 1.2.10, 게임 확인 전): `Extra_Unreleased.lua` 가 `Data.AddPage` 로 `세트` 묶음 끝에 한 칸. 클래식 티어 1~3 은 원본이 `TierSets.items` 를 Forever 티어 1 로 바꿔서 안 보이던 것 (세트 번호는 원본 data.lua). 원본 `ZGSetsForever` · `AQSetsForever` 는 page.replaces 로 목록에서 뺌 (AQ40 = 티어 2.5 같은 세트 번호라 한 줄, 진영 구분 없이 9직업). 공개될 때: 티어는 원본 티어 세트 페이지에 올라오면 저절로 빠짐, 줄구룹·안퀴라즈는 파일의 줄과 `replaces` 를 손으로 지울 것. 원본 기타 세트 안의 줄구룹 제작 세트 5개(421·442·441·443·444)도 사용자 결정으로 옮김 (page.takes = 원본 칸에서 그 세트 줄만 빼기, 빈칸은 당김). 공개될 때 takes 도 지울 것. test27. 원본 13099 에서 확인.
> **AtlasLoot 13046 (2026-12-03 업데이트) 뒤 실패하는 테스트**: test4(기타 목록 묶음 없음), test5(퀘스트 아이콘 붙은 탭 이름 9개) → 2027-01-03 고침, 1.2.18 에 합쳐 ZIP 다시 만듦 (`ns.T` 가 이름 앞 아이콘 표시를 떼고 찾음), test7(NPC 14371 셴드랄라 배급원이 보스로), test11(공용 열쇠 목록이 없어짐). 2027-01-03 모두 고침: 원본이 열쇠를 각 던전 `기타` 와 수집품 `Keys` 로 나눠서 지금은 `기타 목록 > 열쇠` 줄이 없다 (test4 · test11 기대값 고침. 공용 목록 코드는 다시 생길 때를 위해 두고 test11 이 예전 모양 목록을 넣어 확인). 셴드랄라 배급원은 `기타` 안 머리글이 되어 NPC_KR 이 안 걸려 원본의 `셴드렐라` 로 나오던 것 → Dict.lua 로 옮김. 이제 test 1~41 모두 통과.

1. **탭 추가**: 던전·공격대 / 전문기술 / 평판 / PvP / 수집품
   - 모듈: `AtlasLootContinued_DungeonsAndRaids`, `_Crafting`, `_Factions`, `_PvP`, `_Collections`
   - 각 모듈의 data 파일 구조가 던전과 다를 수 있으니 먼저 확인 (Faction/Profession/Set 버튼 타입: 원본 `Button/*_type.lua`)
   - 각 모듈의 koKR 파일(`Locales/constants.kr.lua`)도 `tools/extract.py` 로 사전에 합칠 것
2. **한 줄 행으로 압축**: 지금은 두 줄(한글 + 영어 작은 글씨), 행 높이 40~42px (`Core.lua` 의 `ROW_D`, `ROW_B`, `ROW_I`).
   한 줄 ~20px 로 줄이고, 영어 이름은 같은 줄 회색 또는 툴팁으로. 자세한 정보는 유지하면서 한 화면에 최대한 많이.
3. 게임에서 실제 확인: 한글 글꼴(2002.TTF)이 영어 클라이언트에 있는지, 레이아웃, 아이템 정보 늦게 오는 경우 갱신.

## 배포 (2026-11-29 정리)

- 원본 AtlasLoot Continued 는 GPL v2 (Okrah, Lag). `Dict.lua` 한글 이름 대부분이 원본 koKR 번역에서 왔으므로 이 애드온도 GPL v2.
- 배포 폴더 `MiniAtlasLootCompact/` 안에 `LICENSE`(원본과 같은 GPL v2 전문), `README.md`(필요 조건, 비공식 표시, 출처) 포함. 저장소 루트에도 `LICENSE`.
- toc: `X-License`, `X-Credits`, `X-Tested-With: AtlasLoot Continued 3.7.0 (13014)`, Notes 에 "비공식 · 원작자와 관계없음".
- 화면 안에서도: 제목줄 오른쪽 위 `AtlasLoot 원본` 버튼(툴팁에 출처), 미니맵 Shift + 클릭 = 원본 창 (1.2.10 부터, 오른쪽 클릭은 설정). `tests/test4.py` 8번이 확인.
- AtlasLoot 업데이트 후 동작 확인하면 toc `X-Tested-With` 와 README 의 확인 버전을 같이 올릴 것.
- 배포 페이지에도 "AtlasLoot Continued 필요", "비공식", 출처를 적는다. 원작자에게 알리는 것은 사용자 판단.

## 도구

- `tools/extract.py <kr파일들...>` → `kr.json` (AL["en"] = "ko" 추출)
- `tools/forever_kr.json` : Forever 신규 이름 비공식 번역 원본, `tools/missing.txt` : 번역이 없던 키 목록
- Dict.lua 는 kr.json + forever_kr.json 으로 생성 후 수동 추가분이 맨 끝에 있다.
- `tools/tabs_kr.json` : 탭(전문기술/평판/PvP/수집품) 이름 번역 원본. 평판 단계·전문기술 이름은 게임 공식 용어, 나머지는 비공식
- `tools/dict_add.py <json> "<설명>"` : json 의 번역 중 Dict.lua 에 없는 것만 맨 끝에 덧붙인다 (고친 번역은 Dict.lua 에서 직접 고칠 것)
