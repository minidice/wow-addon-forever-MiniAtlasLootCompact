# Changelog

새 버전은 이 파일 맨 위에 덧붙입니다. (한글 / English)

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
