# Changelog

새 버전은 이 파일 맨 위에 덧붙입니다. (한글 / English)

## 1.2.3 (2026-12-08)

- **마법사 두루마리**: 던전 무기에 마법사 두루마리를 쓰면 무엇으로 바뀌는지 보여 주는 줄을 `기타 목록` 에 새로 만들었습니다 (원본 AtlasLoot 던전 페이지에 없는 줄)
  - 그림자송곳니 성채: 실버레인의 칼날 + 사브르의 두루마리 → 냉기화염 사브르
  - 붉은십자군 수도원 도서관: 최면의 단검 + 칼날의 두루마리 → Narpas Sword
  - 스칼로맨스: 마녀의 비수 + 지혜의 두루마리 → Wit's Edge

## 1.2.3 (2026-12-08)

- **Mage Scrolls**: a new row (not on AtlasLoot's dungeon pages) with the Mage scroll that changes a dungeon weapon, and the weapon it becomes
  - Shadowfang Keep: Blade of Silverlaine + Scroll of the Saber → Coldflame Saber
  - Scarlet Monastery Library: Hypnotic Blade + Scroll of the Blade → Narpas Sword
  - Scholomance: Witchblade + Scroll of Wit → Wit's Edge

## 1.2.2 (2026-12-07)

- **직업퀘스트 보상**: 아탈학카르 신전의 `기타 목록` 에 50레벨 직업 퀘스트 보상 줄을 새로 만들었습니다 (원본 AtlasLoot 에 없는 줄). 9개 직업을 `직업 · 퀘스트 · 보스` 머리글로 나누고 내 직업이 맨 위에 나옵니다

## 1.2.2 (2026-12-07)

- **Class Quest Rewards**: the Temple of Atal'Hakkar gets a row (not in AtlasLoot) with the level 50 class quest rewards, one `class · quest · boss` header per class, your own class first

## 1.2.1 (2026-12-06)

- **보스마다 레벨에 맞는 도안만**: 보스를 누르면 나오는 `던전 공용 도안` 에 그 보스 레벨에 맞는 숙련도 도안만 보여 줍니다
  - Forever 묶음 도안(대장기술·가죽세공·재봉술)은 던전이 아니라 떨구는 보스의 레벨로 숙련도가 정해집니다 (와우헤드 Forever 드랍 기록)
  - 보스 레벨 ~20 = 80/75, 21~25 = 95/100, 26~34 = 125, 35~45 = 200/190, 46~ = 250/235. 두 구간에 걸친 보스는 둘 다
  - 예: 검은심연의 나락 가무라·여왕 사레베스는 100, 겔리하스트부터 아쿠마이는 125. 그 던전에 맞는 단계가 없으면 가까운 아래 단계 (그림자송곳니 아루갈 → 100)
  - 특정 몹만 떨구는 도안은 보스 아래에 나오지 않습니다. 가운데 칸 맨 아래 `던전 공용 도안` 줄은 예전처럼 전부
  - 도안을 떨구지 않는 보스(스니드의 분쇄기, 아루갈의 공허방랑자) 아래에는 도안을 붙이지 않습니다
  - 원본이 도안 대신 만들어지는 가죽 투구(싸움꾼의 가죽 투구 등 여섯 개)를 여러 보스 표에 올린 것도 공용 드랍으로 봅니다: 보스 전리품에서 빼고 그 도안을 `던전 공용 도안` 에, 투구 툴팁은 보스마다 나오던 줄 대신 `보스 공용 - 던전, ...` 한 줄
- **빠진 도안 채우기**: 같은 숙련도 단계 보스는 그 단계 도안을 다 떨구는데 원본 던전별 목록에는 일부만 있어서, 던전에 있는 단계는 원본이 다른 던전에 올린 같은 단계 도안으로 채웁니다
  (예: 통곡의 동굴 재봉 75 화장복·100 다리보호구, 검은심연의 나락 125 서클릿 전부). 던전 줄, 보스 아래, 툴팁의 `보스 공용 - 던전, ...` 이 모두 같은 목록입니다
- **도안 규칙 보기**: 설정 창의 `던전 공용 도안` 줄 `규칙 보기` 버튼. 도안 목록이 보스마다 하나하나 확인한 것이 아니라 어떤 규칙으로 만들어졌는지 글로 보여 줍니다
- **아제로스 상업 관리국**: AtlasLoot Continued 13061 부터 원본에 평판 페이지가 생겨, 이 애드온이 따로 붙였던 페이지를 지웠습니다 (원본 페이지를 한글 이름으로 보여 줌)
- **평판 이름**: 새 원본 페이지 `Durotar Supply and Logistics` 를 `듀로타 보급 및 병참국` 으로 보여 줍니다

## 1.2.0 (2026-12-04)

- **던전 공용 도안**: 던전 가운데 칸 맨 아래 `기타 목록` 아래에 `던전 공용 도안` 줄을 새로 만들었습니다 (원본 AtlasLoot 에 없는 줄)
  - Forever 신규 도안 가운데 원본 던전 페이지에 없는 것을 던전마다 모아 전문기술(대장기술·가죽세공·재봉술 등)별로 보여 줍니다 (17개 던전)
  - 아이템 줄 아래에 요구 숙련도와 특정 몹만 떨구면 그 몹 이름을 보여 줍니다
  - 원본 보스 표에 한두 보스로만 올라가 있던 Forever 묶음 도안(예: 죽음의 폐광 스니드의 도안 3개)도 공용 드랍이라 이 줄에 넣고 `스니드, 쿠키 드랍 기록` 처럼 표시합니다. 전부 획득 시 귀속입니다
  - 보스를 누르면 `전리품` 아래에 `던전 공용 도안` 으로 같은 목록이 나옵니다. 원본이 그 보스 전리품에 넣어 둔 공용 도안은 전리품에서 빼고 여기에만 보여 줍니다 (그 보스만 떨구는 것처럼 보이지 않게)
  - 원본은 이 정보를 툴팁에만 씁니다. 데이터: AtlasLoot Continued `source-forever-recipes.lua`, Forever 던전 페이지
- **툴팁 Compact / 기본**: 설정 창의 `툴팁 출처 줄 한글 (켜기/끄기)` 을 `툴팁: Compact / 기본` 으로 바꿨습니다 (`/alk 툴팁`, `/alk 툴팁 기본`, `/alk 툴팁 compact`). 예전에 끄셨으면 기본입니다
  - Compact (기본값): 출처 줄의 Forever 신규 이름을 한글로, 그리고 던전 공용 도안은 보스마다 나오던 출처 줄(`죽음의 폐광 - 스니드` …)이나 `Drops in: ...` 대신 `보스 공용 - 성난불길 협곡, 통곡의 동굴, ...` 한 줄로 보여 줍니다.
    만들어지는 아이템 툴팁의 `대장기술 (80)` 아래에도 나옵니다. 영어 클라이언트에서도 `Shared boss drop - ...` 으로 나옵니다
  - 기본: AtlasLoot 원본 그대로
- **아이콘 보기에서 도안 누르기**: 원본 AtlasLoot 처럼 도안을 누르면 만드는 아이템·재료 창이 열립니다 (다시 누르면 닫힘). 목록 보기는 예전처럼 아래 줄
- **아이콘 보기 정리**: 도안 아래 줄 때문에 반대쪽 칸이 밀리던 것이 없어졌고, `던전 공용 도안` 은 전문기술 머리글 아래 두 칸씩 놓입니다
- **평판 이름**: `한밤발톱 드루이드` 가 `밤발톱 드루이드` 로 나오던 것을 고쳤습니다

## 1.2.1 (2026-12-06)

- **Boss recipes by level**: clicking a boss now shows only the `Dungeon Recipes` whose skill matches the boss level
  - Forever recipe bands (Blacksmithing, Leatherworking, Tailoring) follow the level of the boss that drops them, not the dungeon (Wowhead Forever drop data)
  - Boss level up to 20 = 80/75, 21-25 = 95/100, 26-34 = 125, 35-45 = 200/190, 46+ = 250/235. A boss spanning two bands gets both
  - Example: in Blackfathom Deeps Ghamoo-ra and Lady Sarevess show 100, Gelihast through Aku'mai show 125. If the dungeon has no recipe of that band, the next lower band (Arugal in Shadowfang Keep: 100)
  - Recipes that only one kind of mob drops no longer show under bosses. The `Dungeon Recipes` row at the bottom of the middle column still lists everything
  - Bosses that drop no recipes (Sneed's Shredder, Arugal's Voidwalker) get none
  - The six crafted leather helms (Brawler's Leather Helm and others) that AtlasLoot puts on several boss tables instead of their patterns count as the same shared drop: they leave the boss loot, their pattern shows under `Dungeon Recipes`, and the helm tooltip gets one `Shared boss drop - <dungeons>` line instead of one line per boss
- **Missing recipes filled in**: bosses of one skill band drop every recipe of that band, but AtlasLoot lists only some of them per dungeon, so each band a dungeon has is filled with the recipes of that band AtlasLoot lists for other dungeons
  (for example Tailoring 75 gowns and 100 leggings in Wailing Caverns, every 125 circlet in Blackfathom Deeps). The dungeon row, the boss lists and the `Shared boss drop - <dungeons>` tooltip line all use the same list
- **Recipe rules**: a `Rules` button on the `Dungeon Recipes` line of the options window explains in text how the recipe lists are built (by rules, not checked boss by boss)
- **Azeroth Commerce Authority**: AtlasLoot Continued 13061 has its own reputation page now, so the page this addon added is gone (the AtlasLoot page shows with its Korean name)
- **Faction name**: the new AtlasLoot page `Durotar Supply and Logistics` is `듀로타 보급 및 병참국` in Korean

## 1.2.0 (2026-12-04)

- **Dungeon Recipes**: a new `Dungeon Recipes` row under `Other` at the bottom of the middle column of each dungeon (AtlasLoot has no such row)
  - Forever recipes that no AtlasLoot dungeon page lists, gathered per dungeon and grouped by profession (17 dungeons)
  - Required skill under each recipe, and the mob that drops it when only one mob does
  - Forever recipe bands that AtlasLoot puts on only one or two boss tables (for example Sneed's three recipes in the Deadmines) are shared drops, so they join this row too, marked `seen from Sneed, Cookie`. All of them bind on pickup
  - Clicking a boss shows the same list under `Loot` as `Dungeon Recipes`. Shared recipes that AtlasLoot puts in that boss's loot move out of the loot and show only here (so they do not look like that boss's own drop)
  - AtlasLoot only uses this data in tooltips. Data: AtlasLoot Continued `source-forever-recipes.lua` and its Forever dungeon pages
- **Tooltip Compact / Default**: the `Korean tooltip source line (On/Off)` option is now `Tooltip: Compact / Default` (`/alk tooltip`, `/alk tooltip default`, `/alk tooltip compact`). If you had turned it off, you get Default
  - Compact (the default): a dungeon recipe's source lines (one per boss, or `Drops in: ...`) become one line, `Shared boss drop - <dungeons>`, also under the profession line of the crafted item's tooltip. On Korean clients the new Forever names are Korean too
  - Default: AtlasLoot's lines as they are
- **Recipes in icon view**: clicking a recipe opens the crafted item and reagents frame, as in AtlasLoot (click again to close). List view keeps the line under the recipe
- **Icon view layout**: crafted-item lines no longer push the other column down, and `Dungeon Recipes` shows profession headers with two recipes per row
- **Faction name**: Nightclaw Druids is now `한밤발톱 드루이드` in Korean (was `밤발톱 드루이드`)

## 1.1.1 (2026-12-02)

- **와우 기본 창 모양**: 창, 칸, 탭, 검색창, 버튼을 게임의 창 템플릿으로 (금테 창, 움푹한 칸, 위쪽 탭, 빨간 버튼). 예전 단순한 모양은 `/alk 스킨` 으로 고를 수 있습니다
- **설정 창**: 창 첫 줄 오른쪽 `설정` 버튼 (또는 `/alk 설정`). 창 모양, 툴팁 출처 줄 한글, 미니맵 버튼, 창 크기, 창 위치를 눌러서 바꿉니다
- **배치**: 첫 줄에 탭(창 왼쪽 끝부터, 줄 높이 조금 늘림)과 `AtlasLoot 원본`·`설정`(오른쪽, 단순 모양은 그 왼쪽에 제목), 둘째 줄 오른쪽에 아이템 검색. 고른 던전의 영어 이름·레벨 줄은 뺐습니다 (목록 레벨과 툴팁에 있음)

## 1.1.1 (2026-12-02)

- **WoW-style window**: the window, columns, tabs, search boxes and buttons use the game's own frame templates. The old flat look is still available with `/alk skin`
- **Options window**: `Options` button on the first row (or `/alk options`) for the window look, Korean tooltip line, minimap button, scale and position
- **Layout**: tabs (from the left edge, slightly taller row) and `AtlasLoot 원본`/`Options` (right; the flat look puts the title next to them) on the first row, item search on the right of the second row. The English name and level line under the title is gone (the list and tooltips already show them)

## 1.1.0 (2026-12-02)

- **아제로스 상업 관리국 (평판)**: 평판 > 기타 진영에 새 페이지 (호드는 듀로타 보급 물류)
  - 보상 5개 (탈것, 애완동물, 휘장, 광고 허가증, 장난감)와 직업 7개의 상인의 호의 도안 316개
  - 아이템 아래에 호의 가격과 요구 숙련도, 도안 아래에 만들어지는 아이템
  - 원본 AtlasLoot Continued 에는 Forever 용 페이지가 없습니다. 데이터: Backorder (Legend)
- **툴팁 출처 줄 한글**: AtlasLoot 이 아이템 툴팁 아래에 붙이는 `던전 - 보스` 줄의 Forever 신규 이름도 한글로
  (예: The Drowned City - Zul'Alai → 가라앉은 도시 - 줄알라이). `/alk 툴팁` 으로 끄고 켭니다
- **열쇠 목록 정리**: 던전 10곳에 똑같이 붙어 있던 열쇠 목록을 던전 목록 맨 아래 `기타 목록 > 열쇠` 한 곳으로 모았습니다 (창 높이 조금 늘어남)
- **아이템 검색**: 혈투의 전장 세 구역이 같이 쓰는 도서 목록은 결과에 한 번만 나옵니다

## 1.1.0 (2026-12-02)

- **Azeroth Commerce Authority (Factions)**: new page under Factions > Secondary factions (Horde: Durotar Supply and Logistics)
  - 5 rewards (mount, pet, tabard, advertising license, toy) and 316 Merchant's Favor recipes for 7 professions
  - Favor price and required skill under each item, and the crafted item under each recipe
  - AtlasLoot Continued has no Forever page for this faction. Data: Backorder (Legend)
- **Korean tooltip source line**: the `Dungeon - Boss` line AtlasLoot adds under item tooltips shows new Forever names in Korean on Korean clients.
  `/alk tooltip` turns it off and on
- **Keys**: the key list that was attached to 10 dungeons now sits in one place, `Other > Keys`, at the bottom of the dungeon list (the window is a little taller)
- **Item search**: the books list shared by the three Dire Maul wings shows only once

## 1.0.1 (2026-11-30)

- 수집품 > 던전 세트에 `던전 세트 2 (Forever)` 추가: Forever 티어 0.5 세트를 직업·역할별로 (예: 성령의 철권). 원본 AtlasLoot 에는 Forever 에서 안 보이는 세트입니다.
- 애드온 목록: 이름에서 `(한글)` 을 빼고, `?` 대신 미니맵 버튼과 같은 아이콘

## 1.0.1 (2026-11-30)

- Collections > Dungeon Sets: new `Dungeon Set 2 (Forever)` row with the Forever Tier 0.5 sets per class and role (e.g. Soulforge Fists). AtlasLoot does not show these sets on Forever.
- Addon list: `(한글)` removed from the name; the `?` icon is now the same book icon as the minimap button

## 1.0.0 – 첫 배포 (2026-11-30)

- AtlasLoot Continued 전리품을 `던전 | 보스 | 전리품` 3단 한 화면으로
- 탭 5개: 던전·공격대 / 전문기술 / 평판 / PvP / 수집품
- 한국어 클라이언트: 던전·보스·분류 이름 전부 한글 (Forever 신규 콘텐츠 포함)
  - 신규 던전 이름은 파티 찾기, 보스 이름은 게임 NPC 이름과 대조
- 그 밖의 클라이언트: 영어 화면, AtlasLoot 원문 이름
- 던전 권장 레벨순 정렬, 신규 표시, 보스 레벨·희귀/정예 표식
- 아이콘/목록 보기, 진영·방어구 종류 전환, 세트 부위 펼치기
- 도안·제작 주문 아래에 결과물 줄 (Shift+클릭 링크)
- 던전·보스 검색, 탭 전체 아이템 이름 검색
- `/alk 검수`: 한글 이름을 게임 이름과 비교

## 1.0.0 – First release (2026-11-30)

- AtlasLoot Continued loot in a compact `Dungeon | Boss | Loot` three-column window
- Five tabs: Dungeons & Raids / Crafting / Factions / PvP / Collections
- Korean client: every dungeon, boss and category name in Korean, including new Forever content
  - New dungeon names checked against the Dungeon Finder, boss names against in-game NPC names
- Other clients: English interface with AtlasLoot's original names
- Dungeons sorted by recommended level, "new" tag, boss level and rare/elite markers
- Icon/list view, faction and armor-type switch, expandable sets
- Crafted item shown under each recipe (Shift+click to link)
- Dungeon/boss search and item name search across the whole tab
- `/alk check`: compare Korean names with the game's names
