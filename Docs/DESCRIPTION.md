<!-- CurseForge
Summary: Compact 3-column loot browser for AtlasLoot Continued on WoW Forever. On Korean clients every dungeon, boss and category name is in Korean, including new Forever content. English UI on other clients. Requires AtlasLoot Continued.
Categories: Boss Encounters (main), Professions, Arena
-->

# Mini AtlasLoot Compact

**WoW Forever 용 AtlasLoot Continued 를 한글로, 한 화면에.**

AtlasLoot Continued 의 전리품 데이터를 그대로 읽어서, **모든 던전·보스·분류 이름을 한글로** 바꾸고
`던전 | 보스 | 전리품` 3단 화면에 촘촘하게 보여 주는 애드온입니다.

> 비공식 애드온입니다. AtlasLoot Continued 원작자(Okrah, Lag)와 관계없습니다.
> **[AtlasLoot Continued](https://www.curseforge.com/wow/addons/atlasloot-continued) 가 따로 설치되어 있어야 합니다.**

## 원본과 무엇이 다른가요?

한국어 클라이언트에서 원본 AtlasLoot Continued 를 열면, Forever 에서 새로 생긴 던전과 보스는 번역이 없어 **영어로** 나옵니다.
이 애드온은 그 이름까지 **전부 한글**로 보여 줍니다.

| | AtlasLoot Continued (원본) | Mini AtlasLoot Compact |
| --- | --- | --- |
| Forever 신규 던전 | The Drowned City, Krol'dok Stronghold, Shaper's Terrace … | 가라앉은 도시, 크롤도크 보루, 구체자의 정원 … |
| Forever 신규 보스 | Captain Dreadrise, Deathless Marrow, Min'loth the Serpent … | 대장 드레드라이즈, 죽지 않는 골수 구체, 독사 민로스 … |
| 화면 | 드롭다운으로 모듈·던전을 고르는 방식 | 탭 + 3단 목록. 던전 34곳이 스크롤 없이 한 화면에 |
| 던전 목록 | 레벨 범위 | 권장 레벨순, 내 레벨 기준 색, Forever 신규 던전에 `신규` 표시 |
| 보스 목록 | 이름 | 번호, 레벨, 희귀·정예 표식 |

### 한글 이름은 어디서 왔나요?

- 클래식 던전·보스: AtlasLoot Continued 에 들어 있는 공식 한국어 번역.
- Forever 신규 던전·보스: 게임 안의 이름과 하나씩 맞췄습니다.
  - 던전 이름은 **파티 찾기**에 나오는 이름과 비교했습니다.
  - 보스 이름은 게임이 주는 **NPC 이름**과 비교했습니다. `/alk 검수` 명령으로 누구나 다시 확인할 수 있습니다.
  - 게임에서 확인할 수 없었던 일부 이름(전문기술 분류, 평판 상인 등)은 비공식 번역입니다.
    틀린 이름을 알려 주시면 고치겠습니다.

## 주요 기능

- **탭 5개**: 던전·공격대 / 전문기술 / 평판 / PvP / 수집품. 각 탭은 처음 누를 때 해당 AtlasLoot 모듈을 불러옵니다.
- **던전 공용 도안**: Forever 신규 도안 중 원본 던전 페이지에 없는 것을 던전마다 한 줄로 모아 전문기술별로 보여 줍니다 (요구 숙련도, 떨구는 몹). 보스를 눌러도 전리품 아래에 그 보스 레벨에 맞는 숙련도 도안만 같이 나옵니다 (Forever 묶음 도안은 떨구는 보스 레벨로 숙련도가 갈림). 원본 목록에 빠진 같은 단계 도안도 채워 넣습니다.
- **직업퀘스트 보상**: 아탈학카르 신전에 50레벨 직업 퀘스트 보상을 직업마다 나눠 보여 줍니다 (내 직업이 맨 위)
- **마법사 두루마리**: 그림자송곳니 성채 · 붉은십자군 수도원 도서관 · 스칼로맨스에 던전 무기를 바꾸는 마법사 두루마리와 그 결과물을 보여 줍니다
- **신규 공격대 보충 드랍**: 하이잘 정상 · 지하굴 · 오닉시아의 둥지에서 원본 AtlasLoot 드랍표에 아직 없는 아이템을 `(임시) 보충 드랍` 줄과 보스 전리품 아래에 보여 줍니다 (와우헤드·ForeverDungeonJournal·wowtbc.gg 기록, 원본에 들어온 아이템은 저절로 빠짐)
- **진영·방어구 종류 전환**: 얼라이언스/호드, 사슬/판금 등이 나뉜 표는 전리품 칸 위 버튼으로 바꿉니다.
- **전리품 보기 2가지**: 아이콘 보기(원본과 같은 배치)와 목록 보기. 고른 방식은 저장됩니다.
- **던전 전체 보기**: 던전을 고르면 `전체` 줄이 열려 모든 보스의 전리품이 보스 이름 아래에 순서대로 이어집니다. 이름을 누르면 그 보스만 봅니다.
- **아이템 필터**: 부위 · 방어구 종류 · 무기 종류, 그리고 능력치 · 저항 · 착용 레벨로 전리품과 검색 결과를 거릅니다. `내 직업` 한 번으로 내가 쓸 수 있는 것만 볼 수 있고, 자주 쓰는 조건은 저장합니다. `전체` 와 같이 쓰면 그 던전에서 내게 필요한 것만 남습니다.
- **세트 펼치기**: 수집품의 세트 이름을 누르면 부위가 펼쳐집니다.
- **던전 세트 2 (Forever)**: 수집품 > 던전 세트에 Forever 티어 0.5 세트를 직업·역할별(근접/방어/치유/주문)로 (예: 성령의 철권). 원본은 Forever 에서 이 세트를 보여 주지 않습니다.
- **티어 토큰 → 티어 부위**: 신규 공격대 티어 1 토큰을 누르면 바꿀 수 있는 직업별 티어 부위가 아래에 펼쳐집니다. 원본은 토큰과 세트를 잇지 않습니다
- **전설 탈드라미르**: Forever 첫 전설 치유 지팡이를 수집품 > 전설 아이템과 하이잘 정상에 `전설: 탈드라미르` 줄로 보여 줍니다 (진행 단계, 의식 그릇 6개와 도안 · 희귀 재료, 와우헤드 가이드 기준)
- **오닉시아 머리 보상 · 쿠엘세라**: 오닉시아의 둥지 `기타 목록` 아래 `퀘스트 보상` 줄에 오닉시아의 머리 퀘스트(내 진영)와 보상 셋, 쿠엘세라 벼리기. 혈투의 전장 `도서`의 책을 누르면 책으로 얻는 아이템(쿠엘세라, 직업 보상)
- **다크문 카드**: 수집품 > 월드 이벤트 > 다크문 유랑단 `카드 묶음` 의 묶음을 누르면 완성 카드(푸른 용 등)와 카드 8장, 카드 이름으로 검색
- **합치기 · 교환 아이템**: 장트라제 · 상트라제 같은 재료를 누르면 합친 결과(술트라제)와 나머지 재료, 드랍하는 보스가 펼쳐지고, 결과 이름으로도 검색
- **언더마인 무역상**: 원본 `변색된 언더마인 레알` 칸을 `무법항 <언더마인 무역상>` 으로, 허리띠 · 성물은 직업별 한 줄(내 직업 먼저), 이 상인 물건 툴팁에 파는 곳과 레알 가격
- **던전 드랍 세트**: 수집품 > 던전 세트에 `성장 던전 세트` · `스칼로맨스 세트` · `60 던전 세트` 세 줄. 데피아즈 가죽, 스칼로맨스 네 세트, 검투사 같은 티어 아닌 세트를 드랍 던전과 함께, 원본에 없는 Forever 신규 던전 세트(로데론의 폐허, 달라란, 크롤도크 보루, 알카즈 감옥)도
- **미구현 세트**: 아직 Forever 에 공개되지 않은 세트(클래식 티어 1·2·2.5·3, 안퀴라즈 폐허, 줄구룹)는 수집품 > `미구현 세트` 한 칸에 따로 모았습니다
- **도안 결과물**: 제작 주문과 도안 아이템 바로 아래 줄에 만들어지는 아이템이 나오고, Shift+클릭으로 링크할 수 있습니다.
- **던전·보스 검색**: 보스 이름으로 찾으면 던전 아래에 그 보스 줄이 나오고, 누르면 바로 그 보스로 갑니다.
- **아이템 이름 검색**: 지금 탭 전체에서 아이템을 찾아 `던전 › 보스` 별로 보여 줍니다. `전체 검색` 을 켜면 모든 탭에서 한 번에 찾습니다.
- **즐겨찾기**: 아이템을 Alt+클릭하면 `즐겨찾기` 탭에 던전별 카드(보스 · 드랍률 · 부위)로 모입니다. 캐릭터별로 저장합니다.
- 아이템 툴팁, Shift+클릭 채팅 링크, Ctrl+클릭 미리보기.
- **툴팁 Compact / 기본**: Compact(기본값)는 AtlasLoot 이 아이템 툴팁 아래에 붙이는 출처 줄(`던전 - 보스`)의 Forever 신규 이름도 한글로 바꾸고, 던전 공용 도안은 `보스 공용 - 던전, ...` 한 줄로 보여 줍니다. 기본은 원본 그대로. 원본 설정은 그대로 따릅니다.
- 창 오른쪽 위 `AtlasLoot 원본` 버튼으로 원본 창도 언제든 열 수 있습니다.

## 지원 언어

- **한국어 클라이언트**: 화면 문구와 던전·보스·분류 이름이 모두 한글입니다. 이 애드온의 핵심 기능입니다.
- **그 밖의 클라이언트(영어 등)**: 화면 문구는 영어이고, 이름은 AtlasLoot Continued 가 주는 원문 그대로 나옵니다.
  번역 없이 3단 화면, 검색, 세트 펼치기 같은 기능만 쓰게 됩니다.
- 아이템 이름과 툴팁은 게임이 주는 것이라 항상 **클라이언트 언어**를 따릅니다.

## 명령어

| 명령 | 설명 |
| --- | --- |
| `/alk` (또는 `/아틀라스`) | 창 열기/닫기 |
| `/alk mmb` | 미니맵 버튼 보이기/숨기기 |
| `/alk scale 0.9` | 창 배율 (0.5 ~ 2). 창 오른쪽 아래 모서리 끌기는 기본이 창 가로 · 세로 (설정 `모서리 끌기` 를 `배율` 로 하면 배율. 창 · 칸을 좁히면 신규 표시, 레벨 순으로 빠지고 이름만. 아이콘 보기는 너비에 맞춰 한 줄에 들어가는 만큼. 칸 사이 경계를 끌면 칸 너비. 창 위 `원래 크기` 버튼 = 처음대로) |
| `/alk reset` | 창 위치 초기화 |
| `/alk 검수` | 보스·던전 한글 이름을 게임 이름과 비교 (한국어 클라이언트, 인스턴스 밖) |
| `/alk 툴팁` | 아이템 툴팁 모양 바꾸기 (Compact / 기본) |
| `/alk 스킨` | 창 모양 바꾸기: 와우 기본 창 / 단순한 색 상자 (`/reload` 후 적용) |
| `/alk 설정` | 설정 창 (창 모양, 툴팁, 던전 공용 도안 규칙 보기, 미니맵 버튼, 원본 미니맵 버튼 숨기기, 창 크기·위치). 창의 `설정` 버튼과 같음 |

미니맵 버튼: 왼쪽 클릭 = 창, 오른쪽 클릭 = 설정, Shift + 클릭 = 원본 AtlasLoot 창. 원본 AtlasLoot 의 미니맵 버튼은 기본으로 숨깁니다 (설정 창에서 `보이기`).

## 설치

1. **[AtlasLoot Continued](https://www.curseforge.com/wow/addons/atlasloot-continued)** 를 먼저 설치합니다. 확인한 버전: 3.7.0 (13014), WoW Forever 1.60.1.
2. `MiniAtlasLootCompact` 폴더를 `World of Warcraft\_forever_\Interface\AddOns\` 에 넣습니다.

AtlasLoot 이 크게 업데이트되면 내부 구조가 바뀌어 동작하지 않을 수 있습니다.

## 출처와 라이선스

- 전리품 데이터와 클래식 한글 번역: **AtlasLoot Continued** (Okrah, Lag and contributors), GPL v2.
  이 애드온은 원본 데이터를 게임 안에서 읽기만 하고, 원본 파일은 고치지 않습니다.
- 이 애드온도 **GPL v2** 로 배포합니다.
- World of Warcraft 는 Blizzard Entertainment 의 상표입니다.

---

# Mini AtlasLoot Compact

**AtlasLoot Continued for WoW Forever — fully in Korean, on one screen.**

This addon reads the loot data of AtlasLoot Continued as is, shows **every dungeon, boss and category name in Korean**,
and lays it out in a compact three-column window: `Dungeon | Boss | Loot`.

> Unofficial addon, not affiliated with the AtlasLoot Continued authors (Okrah, Lag).
> **Requires [AtlasLoot Continued](https://www.curseforge.com/wow/addons/atlasloot-continued) to be installed separately.**

## How is it different from the original?

On a Korean client, the original AtlasLoot Continued shows the dungeons and bosses added in Forever **in English**,
because they have no Korean translation yet. This addon shows those names **in Korean as well**.

| | AtlasLoot Continued (original) | Mini AtlasLoot Compact |
| --- | --- | --- |
| New Forever dungeons | The Drowned City, Krol'dok Stronghold, Shaper's Terrace … | 가라앉은 도시, 크롤도크 보루, 구체자의 정원 … |
| New Forever bosses | Captain Dreadrise, Deathless Marrow, Min'loth the Serpent … | 대장 드레드라이즈, 죽지 않는 골수 구체, 독사 민로스 … |
| Layout | Pick module and dungeon from drop-down menus | Tabs + three lists; all 34 dungeons fit without scrolling |
| Dungeon list | Level range | Sorted by recommended level, colored by your level, `신규` (new) tag on Forever dungeons |
| Boss list | Name | Number, level, rare/elite marker |

### Where do the Korean names come from?

- Classic dungeons and bosses: the official Korean translation that ships with AtlasLoot Continued.
- New Forever dungeons and bosses: checked one by one against the names the game itself uses.
  - Dungeon names were compared with the in-game **Dungeon Finder**.
  - Boss names were compared with the **NPC names the game returns**. Anyone can re-run this with `/alk 검수` (or `/alk check`).
  - A few names the game does not expose (profession categories, faction vendors, etc.) are unofficial translations.
    Corrections are welcome.

## Features

- **Five tabs**: Dungeons & Raids / Crafting / Factions / PvP / Collections. Each tab loads its AtlasLoot module on first use.
- **Dungeon Recipes**: Forever recipes that no AtlasLoot dungeon page lists, gathered per dungeon and grouped by profession (required skill, the mob that drops it). Each boss also shows the ones for its level under its loot (Forever recipe skill follows the level of the boss that drops it). Recipes of the same band missing from a dungeon's AtlasLoot list are filled in.
- **Class Quest Rewards**: level 50 class quest rewards in the Temple of Atal'Hakkar, grouped by class (your own class first)
- **Mage Scrolls**: Mage scrolls that change a dungeon weapon, and the weapon it becomes (Shadowfang Keep, Scarlet Monastery Library, Scholomance)
- **Extra raid drops**: for Hyjal Summit, the Barrow Deeps and Onyxia's Lair, items AtlasLoot does not list yet show in a `(Temp) Extra Drops` row and under each boss's loot (Wowhead, ForeverDungeonJournal and wowtbc.gg data; items drop out once AtlasLoot lists them)
- **Faction and armor-type switch**: tables split by Alliance/Horde or mail/plate get buttons above the loot column.
- **Two loot views**: icon view (same layout as the original) and list view. Your choice is saved.
- **Whole dungeon at a glance**: picking a dungeon opens `All`, where the loot of every boss follows under its name in boss order. Click a name to see only that boss.
- **Item filter**: filter loot and search results by slot, armor type, weapon type, stats, resistances and required level. `My class` shows only what your class can use, and you can save the filters you use often. Together with `All` it leaves only what you need from that dungeon.
- **Expandable sets**: click a set in Collections to show its pieces.
- **Dungeon Set 2 (Forever)**: Collections > Dungeon Sets lists the Forever Tier 0.5 sets per class and role (melee/tank/healer/caster), e.g. Soulforge Fists. AtlasLoot does not show these sets on Forever.
- **Tier tokens → tier pieces**: click a new-raid Tier 1 token to see the tier pieces it turns into, by class. AtlasLoot does not link tokens to sets
- **Legendary Taldramir**: Forever's first legendary healing staff in a `Legendary: Taldramir` row under Collections > Legendarys and Hyjal Summit (stages, the six ritual vessels with recipes and rare reagents, from the Wowhead guide)
- **Head of Onyxia rewards, Quel'Serrar**: a `Quest Rewards` row under `Other` in Onyxia's Lair with your faction's Head of Onyxia quest and its three rewards, and The Forging of Quel'Serrar. Click a Dire Maul `Books` book to show what it gives (Quel'Serrar, class rewards)
- **Darkmoon cards**: in Collections > World Events > Darkmoon Faire `Card Decks`, click a deck to show the finished card (Blue Dragon and others) and the eight cards; the cards are searchable by name
- **Items that combine or trade into something**: click a part such as Jang'thraze to show the result (Sul'thraze), the other parts and who drops them; results are searchable by name
- **Undermine Trader**: the original `Tarnished Undermine Real` page is called `Booty Bay <Undermine Trader>`, its belts and relics are in one row by class (your class first), and tooltips of its goods show the vendor and the price in Reals
- **Dungeon drop sets**: three rows on Collections > Dungeon Sets (`Leveling Dungeon Sets`, `Scholomance Sets`, `Level 60 Dungeon Sets`) list non-tier sets such as Defias Leather, the four Scholomance sets and The Gladiator with the dungeon they drop in, plus the new Forever dungeon sets AtlasLoot lacks (Ruins of Lordaeron, City of Dalaran, Krol'dok Stronghold, Alcaz Prison)
- **Unreleased sets**: sets not out on Forever yet (Classic Tier 1, 2, 2.5 and 3, Ruins of Ahn'Qiraj, Zul'Gurub) are kept apart under Collections > `Unreleased Sets`
- **Crafted results**: recipes and recipe items show the item they create on the line below, linkable with Shift+click.
- **Dungeon and boss search**: a matching boss appears under its dungeon; click it to jump there.
- **Item name search**: searches the whole current tab and groups results by `Dungeon › Boss`. Turn on `All tabs` to search every tab at once.
- **Favorites**: Alt+click an item to collect it in the `Favorites` tab, one card per dungeon with boss, drop rate and slot. Saved per character.
- Item tooltips, Shift+click to link in chat, Ctrl+click to preview.
- **Tooltip Compact / Default**: Compact (the default) shows one `Shared boss drop - <dungeons>` source line for dungeon recipes instead of a line per boss, and Korean names for new Forever content on Korean clients. Default leaves AtlasLoot's lines as they are. AtlasLoot's own settings still apply.
- The `AtlasLoot 원본` button (top right) opens the original AtlasLoot window at any time.

## Languages

- **Korean client**: the interface and every dungeon, boss and category name are in Korean. This is the main point of the addon.
- **Any other client (English, etc.)**: the interface is in English and names are shown exactly as AtlasLoot Continued provides them.
  You get the compact three-column layout, searches and expandable sets without any translation.
- Item names and tooltips come from the game, so they always follow the **client language**.

## Commands

| Command | Description |
| --- | --- |
| `/alk` (or `/아틀라스`) | Open/close the window |
| `/alk mmb` | Show/hide the minimap button |
| `/alk scale 0.9` | Window scale (0.5 – 2). Dragging the window's bottom-right corner changes width and height by default (set Options `Corner drag` to `Scale` to scale instead; narrow columns show names only; drag a column edge for column widths; the `Reset size` button at the top puts it all back) |
| `/alk reset` | Reset window position |
| `/alk check` (or `/alk 검수`) | Compare the Korean boss and dungeon names with the game's names (Korean client only, outside instances) |
| `/alk tooltip` (or `/alk 툴팁`) | Switch the tooltip style (Compact / Default) |
| `/alk skin` (or `/alk 스킨`) | Switch the window look: WoW style / flat (after `/reload`) |
| `/alk options` (or `/alk 설정`) | Options window (look, tooltip, Dungeon Recipes rules, minimap button, hiding the original minimap button, scale, position); same as the `Options` button |

Minimap button: left click = window, right click = options, Shift-click = original AtlasLoot window. AtlasLoot's own minimap button is hidden by default (`Show` in the options).

## Installation

1. Install **[AtlasLoot Continued](https://www.curseforge.com/wow/addons/atlasloot-continued)** first. Tested with 3.7.0 (13014) on WoW Forever 1.60.1.
2. Put the `MiniAtlasLootCompact` folder in `World of Warcraft\_forever_\Interface\AddOns\`.

A major AtlasLoot update may change its internals and break this addon.

## Credits and license

- Loot data and classic Korean translations: **AtlasLoot Continued** (Okrah, Lag and contributors), GPL v2.
  This addon only reads the original data in game and never modifies its files.
- This addon is also released under **GPL v2**.
- World of Warcraft is a trademark of Blizzard Entertainment.
