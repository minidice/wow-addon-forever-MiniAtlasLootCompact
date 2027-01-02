# Changelog

새 버전은 이 파일 맨 위에 덧붙입니다. (한글 / English)

## 1.2.18 (2027-01-03)

- **던전 전체 보기**: `던전·공격대` 탭에서 던전을 고르면 첫 보스 대신 맨 위의 `전체` 가 열립니다. 모든 보스의 전리품이 보스 이름 아래에 순서대로 이어져 스크롤만 내리면 누가 무엇을 주는지 보입니다. 보스 이름을 누르면 그 보스만 봅니다. 여러 보스가 같이 주는 `던전 공용 도안` 은 맨 아래에 한 번만 나옵니다
- **능력치로 거르기**: `필터` 판에 `능력치 · 레벨` 장이 생겼습니다. 힘, 민첩성, 체력, 치유력, 적중 같은 능력치와 저항을 고르면 그 능력치가 붙은 장비만 남습니다. `모두 포함` 과 `하나 이상` 중에 고르고, 착용 레벨 범위도 넣을 수 있습니다
  - `전체` 와 같이 쓰면 이 던전에 내게 필요한 것이 무엇이고 누가 주는지 한 화면에 나옵니다. 보스 하나를 볼 때와 아이템 검색 결과에도 걸립니다
  - 무작위 옵션 장비는 붙을 수 있는 옵션 중 하나라도 맞으면 나옵니다. 티어 토큰은 바꿔 받는 장비로 봅니다
  - 처음 보는 던전은 아이템 정보를 받는 동안 결과가 조금씩 늘어납니다. 남은 개수가 제목 줄에 나옵니다
- **필터 저장**: 고른 조건을 `+ 지금 필터 저장` 으로 10개까지 저장합니다. 이름은 `내 직업 · 힘+치유력` 처럼 저절로 붙고, 클릭하면 다시 쓰고 오른쪽 클릭하면 지웁니다. `초기화` 는 모든 조건을 끕니다
- 마라우돈 `기타` 목록에서 `겔크의 영혼 <제2대 칸>` 처럼 나오던 다섯 칸의 이름을 `겔크`, `콜크`, `마그라`, `마라우도스`, `벵` 으로 바로잡았습니다. 보석은 영혼이 아니라 본인이 줍니다
- 혈투의 전장 (서쪽) `기타` 에서 `셴드렐라 배급원` 으로 나오던 이름을 게임과 같은 `셴드랄라 배급원` 으로 바로잡았습니다
- **신규 공격대 드랍 다시 확인** (2027-01-03, 와우헤드 기준, 하이잘 일반몹 도안은 wowf.io 기록): `(임시) 보충 드랍` 을 고쳤습니다
  - 지하굴 움브리노스: 가죽 손목 `Destructive Bindings`, 가죽 머리 `Hood of Fractured Halls`, 판금 발 `Dreadbound Sabatons` 를 더했습니다. `추정` 이던 7개는 드랍 기록이 확인되어 표시를 뗐습니다
  - 하이잘 정상 일반몹: `도면: 녹지망치`, `도면: 늘푸른 방패`, `도면: 아제로시움 다리갑옷`, `도안: 세월숲 바지` 를 더했습니다. 지하굴 일반몹도 주는 도안입니다
  - 아직 드랍 기록이 없어 `추정` 으로 더한 것: 니투스의 판금 가슴 `Warplate of Burden`, 소냐 다크할로우의 가죽 어깨 `Doomwarden Spaulders`. 오닉시아의 `왕초보를 위한 용언 완전정복` 두 권 중 한 권(21106)도 `추정` 으로 바꿨습니다

## 1.2.18 (2027-01-03)

- **Whole dungeon at a glance**: picking a dungeon in the `Dungeons` tab now opens `All`, the new first row, instead of the first boss. The loot of every boss follows under its name in boss order, so scrolling shows who drops what. Click a boss name to see only that boss. `Dungeon Recipes`, shared by several bosses, appear once at the bottom
- **Filter by stats**: the `Filter` panel has a new `Stats · Level` page. Pick stats such as Strength, Stamina, Healing or Hit, and resistances, to keep only gear that has them. Choose `Match all` or `Match any`, and set a required level range if you like
  - Together with `All` it shows what a dungeon has for you and who drops it. It also applies to a single boss and to item search results
  - Gear with random stats stays when one of its possible suffixes fits. Tier tokens follow the gear they turn into
  - In a dungeon you have not opened yet, matches fill in while item data loads. The title line shows how many are left
- **Saved filters**: `+ Save this filter` keeps up to 10 filters, named automatically like `My class · Strength+Healing`. Click one to use it, right-click to delete it. `Reset` clears every condition
- Korean client: corrected the names of the five khans in the `Misc` list of Maraudon and of the Shen'dralar Provisioner in Dire Maul West
- **New raid drops checked again** (2027-01-03, against Wowhead; Hyjal trash recipes from wowf.io). Changes to `(Temp) Extra Drops`:
  - Umbrinoth in The Barrow Deeps: added Destructive Bindings, Hood of Fractured Halls and Dreadbound Sabatons. Seven items marked `unconfirmed` now have recorded drops, so the mark is gone
  - Hyjal Summit trash: added Plans: Greenhammer, Plans: Evergreen Shield, Plans: Azerothium Legplates and Pattern: Elderwild Pants, which Barrow Deeps trash drops as well
  - Added as `unconfirmed`, with no recorded drop yet: Warplate of Burden (Nythus) and Doomwarden Spaulders (Sonya Darkhallow). One of the two Draconic for Dummies books under Onyxia (21106) is now `unconfirmed` too

## 1.2.17 (2026-12-28)

- **하이잘의 수호자 도안 퀘스트**: `평판` 탭 하이잘의 수호자에 `퀘스트 보상` 줄을 넣었습니다. 영약 제조법 4종(연금술), 보조 장비 · 방패 주문식 4종(마법부여), 탄약 설계도 2종(기계공학)을 전문기술마다 하나씩 고르는 퀘스트이고, 주는 곳과 조건(약간 우호적, 60레벨, 숙련도 300)이 함께 나옵니다
- **퀘스트 보상 도안**: `전문기술` 탭의 대장기술, 가죽세공, 연금술, 요리, 재봉술, 기계공학에 `퀘스트 보상 도안` 줄을 넣었습니다. 황제의 판금, 야생 가죽, 그림자매듭 복면처럼 클래식 퀘스트로 받는 도안 59종을 주는 사람마다 묶어서 위치, 퀘스트 이름, 필요 레벨과 함께 보여 줍니다. 내 진영 퀘스트가 먼저 나옵니다
- **필터에서 종류나 부위만 골라도 나옵니다.** `전체 해제` 후 `양손 도끼` 만 켜면 부위 `양손` 도 켜야 해서 아무것도 안 나오던 문제를 고쳤습니다. 던전 화면과 `즐겨찾기` 필터 모두 같습니다

## 1.2.17 (2026-12-28)

- **Guardians of Hyjal recipe quests**: the faction page has a new `Quest Rewards` row for the quests that let you choose one recipe per profession: 4 flasks (Alchemy), 4 off-hand and shield enchants (Enchanting) and 2 ammunition schematics (Engineering), with the quest giver and the requirements (Friendly, level 60, skill 300)
- **Quest reward recipes**: Blacksmithing, Leatherworking, Alchemy, Cooking, Tailoring and Engineering have a new `Quest Reward Recipes` row in the `Crafting` tab. It lists 59 recipes from Classic quests, such as Imperial Plate, Wild Leather and Shadoweave Mask, grouped by quest giver with the location, quest name and required level. Quests of your faction come first
- **Filter: a type or a slot alone is enough.** After `Clear all`, turning on only `2H Axe` showed nothing because the `Two-Hand` slot had to be on as well. Fixed in the loot filter and the `Favorites` filter

## 1.2.16 (2026-12-26)

- **다른 내 캐릭터의 즐겨찾기 보기**: `즐겨찾기` 탭 오른쪽 위의 캐릭터 이름을 누르면 다른 캐릭터나 `모든 캐릭터` 를 고릅니다. 모든 캐릭터에서는 같은 아이템을 한 줄로 모으고 누구 것인지 이름을 붙입니다
  - 다른 캐릭터의 목록은 보기만 하고, Alt+클릭하면 내 즐겨찾기로 복사합니다. 내 즐겨찾기에도 있는 아이템에는 별이 붙습니다
  - 업데이트한 뒤 각 캐릭터로 한 번씩 접속해야 목록에 나옵니다. 이제 없는 캐릭터는 `×` 로 지웁니다
- 게임 창 모양에서 `즐겨찾기` 탭도 다른 탭처럼 화면 전체가 칸 하나로 보입니다. 카드만 움푹 파여 떠 보이던 것을 고쳤습니다
- 게임 언어를 바꾸면 다른 캐릭터의 즐겨찾기에 던전 · 보스 이름이 예전 언어(영어 글꼴에서는 네모)로 남지 않게, 그 탭을 열 때 지금 언어로 맞춥니다

## 1.2.16 (2026-12-26)

- **Favorites of your other characters**: click the character name at the top right of the `Favorites` tab to pick another character or `All characters`, where the same item is one line with the names of its owners
  - Other characters' lists are view-only; Alt+click copies the item to your own favorites. A star marks items you already have there
  - Log in once with each character after updating to list it. Use `×` to remove a character that no longer exists
- With the WoW-style window, the `Favorites` tab is now one framed area like the other tabs instead of separate sunken cards
- After changing the game language, dungeon and boss names in the favorites of your other characters switch to the current language when that tab is opened

## 1.2.15 (2026-12-26)

- **전체 검색**: 아이템 검색창 왼쪽의 `전체 검색` 을 켜면 던전 · 공격대, 전문기술, 평판, PvP, 수집품에서 한 번에 찾습니다. 결과 머리글 앞에 탭 이름이 나오고, 누르면 그 탭의 그 목록으로 갑니다. 켜고 끈 상태는 저장됩니다
  - 처음 찾을 때는 아이템 이름을 받느라 결과가 조금씩 늘어납니다
  - 꺼 둔 채로 찾는 아이템이 없으면 `전체 검색` 을 켜 보라고 알려 줍니다
- **무작위 옵션 표시**: `원숭이의` 처럼 무작위 접미사가 붙는 장비는 이름 뒤에 `(무작위 옵션)` 이 나옵니다 (던전 화면, 검색, 즐겨찾기). 채팅 링크에는 붙지 않습니다
- **원하는 옵션 고르기**: 무작위 옵션 장비를 Alt+클릭으로 즐겨찾기에 넣으면 `원숭이의`(민첩 · 체력) 같은 옵션을 고르는 판이 뜹니다. 그 장비에 실제로 붙는 옵션만 나오고, 여러 개 고르면 `곰의 …`, `늑대의 …` 처럼 한 줄씩 실제 능력치와 함께 나옵니다. 안 골라도 됩니다. 나중에는 `즐겨찾기` 탭에서 오른쪽 클릭으로 바꿉니다

## 1.2.15 (2026-12-26)

- **Search all tabs**: turn on `All tabs` left of the item search box to search Dungeons and Raids, Crafting, Factions, PvP and Collections at once. Each result header starts with its tab; click it to go to that list. The setting is saved
  - The first search fills in gradually while item names load
  - When it is off and nothing matches, the search points you to `All tabs`
- **Random stats mark**: gear that drops with a random suffix ("of the Monkey") shows `(Random stats)` after its name in the loot lists, the search and Favorites. Chat links stay unchanged
- **Pick the stats you want**: Alt+click such an item to favorite it and a small panel lets you pick suffixes like "of the Monkey" (Agi · Sta). Only suffixes the item can roll are listed, and each pick gets its own line with its real stats. Picking none is fine; right-click the item in Favorites to change them later

## 1.2.14 (2026-12-25)

- **즐겨찾기**: 아이템을 Alt+클릭하면 새 `즐겨찾기` 탭에 던전별 카드로 모입니다. 목록 보기에서는 줄 끝의 별을 눌러도 됩니다
  - 카드 안에서 보스별 소제목으로 묶이고, 아이템마다 부위 · 종류 · 드랍률이 나옵니다. 화살표가 붙은 보스 소제목을 누르면 그 보스 전리품으로, 카드 제목을 오른쪽 클릭하면 그 던전으로 갑니다
  - 카드 제목을 누르면 접고 펼칩니다. 여러 던전에서 나오는 공용 도안은 보스 아래가 아니라 `던전 공용 도안` 카드에 따로 모입니다
  - 던전 화면처럼 `아이콘` / `목록` 보기를 고를 수 있습니다
  - `필터`: 던전 화면과 같은 칸에 출처(던전 · 공격대 · 전문기술 · 평판 · PvP · 수집품)를 더했습니다. 던전 화면의 필터와는 따로 저장됩니다
  - 검색 결과, 전문기술 · 평판 · PvP · 수집품 탭에서도 등록됩니다. 도안은 만들어지는 아이템이 등록됩니다
  - 캐릭터별로 저장합니다. 이 탭에서 해제한 아이템은 탭을 떠날 때까지 흐리게 남아 다시 Alt+클릭하면 되살아납니다
- **아이템 검색이 이미 받은 아이템을 못 찾던 문제**를 고쳤습니다. 검색이 이름을 한 번 물어본 아이템은 도착 알림이 없으면 계속 "받는 중" 으로 남아, 던전 화면에 보이는 아이템도 검색에 안 나올 수 있었습니다
  - 이름을 받는 중에는 "찾는 아이템이 없습니다" 대신 아직 받는 중이라고 알려 줍니다. 한국어 클라이언트에 나오던 "영어로 찾습니다" 안내는 뺐습니다
- **지하굴 추정 드랍 14개**: 원본 AtlasLoot 에 아직 없는 움브리노스 장비 12개(왼쪽 · 오른쪽 엄니, 장창 등)와 소냐 다크할로우 장비 2개를 `(임시) 보충 드랍` 에 더했습니다. 다른 애드온들이 올렸지만 확실하지 않아 아이템마다 `추정` 이라고 적습니다

## 1.2.14 (2026-12-25)

- **Favorites**: Alt+click an item to collect it in the new `Favorites` tab, one card per dungeon. In list view the star at the end of the line works too
  - Items are grouped under their boss in each card, with slot, type and drop rate. Click a boss title (with the arrow) for that boss's loot, or right-click a card title for the dungeon
  - Click a card title to fold it. Recipes shared by several dungeons go in their own `Dungeon Recipes` card instead of under a boss
  - `Icons` / `List` view, as in the loot list
  - `Filter`: the same choices as the loot list plus the source (dungeons, raids, crafting, factions, PvP, collections). It is saved separately from the loot filter
  - Works in search results and in the Crafting, Factions, PvP and Collections tabs. A recipe adds the item it makes
  - Saved per character. An item removed in this tab stays faint until you leave the tab, and Alt+click brings it back
- **Fixed: item search missed items the client already had.** Once a name had been requested, the search waited for an arrival event that might never come, so an item visible in the loot list could be missing from the results
  - While names are loading the search says so instead of "No matching items"
- **14 unconfirmed Barrow Deeps drops**: 12 items of Umbrinoth (both tusks, the polearm and more) and 2 of Sonya Darkhallow that AtlasLoot does not list yet are in `(Temp) Extra Drops`. Other addons list them without solid proof, so each one says `unconfirmed`

## 1.2.13 (2026-12-22)

- **합치기 · 교환 아이템**: 재료를 누르면 합치거나 교환해서 얻는 아이템과 나머지 재료(드랍하는 던전 · 보스, 개수)가 아래에 펼쳐집니다. 얻는 아이템 이름으로 검색해도 나옵니다
  - 줄파락의 `보호의 장트라제` + `굴절의 상트라제` → `질풍의 술트라제`
  - `고급 방어구제작` I · II · III 상 · 하권 → 마력 깃든 토륨 흉갑 · 다리보호구 · 투구 도면 (합친 책을 혈투의 전장 도서관에 냅니다)
  - 지하굴 보스 다섯의 `타락한 … 파편` → `타락한 보석` → `감시관의 브로치`
  - 울다만 `그니키브 메달` + `티솔의 자루` → `잃어버린 역사의 지팡이`, 검은바위 첨탑 보석 셋 + `가공하지 않은 승천의 인장` → `승천의 인장`. 수집품 `열쇠` 에서는 완성품을 눌러 재료를 볼 수 있습니다
  - 연속 퀘스트를 시작하는 `빛나는 조각`(통곡의 동굴), `부서진 목걸이`(울다만, 내 진영 보상)
  - 혈투의 전장 고서 6종 · 성서 3종 → 영약 · 영석과 필요한 재료, `전문 검투사의 징표` 12개 → 최고검투사의 징표
  - 재료와 결과를 잇는 표가 우리 애드온에 티어 토큰 · 혈투의 전장 직업 책 · 다크문 카드만 있어서, 술트라제 같은 결과 아이템이 화면에도 검색에도 나오지 않았습니다
- **AtlasLoot 13158 (2026-12-22) 에 맞춤**
  - 지하굴의 새 보스 `Umbrinoth` 를 `움브리노스` 로 보여 줍니다 (게임 한글 이름이 확인되지 않은 비공식 번역)
  - 언더마인 무역상이 이제 팔지 않는 물건(영약 제조법 5종, 화산 심장부 재료 3종, 유물 2종, 문장 4종 등 17개)의 툴팁에 파는 곳 줄이 남던 것을 고쳤습니다. 원본 페이지에서 빠져도 우리 예비 가격표를 다시 찾아봤기 때문입니다. 새 보급품 상자를 더했습니다
  - 하이잘 정상의 `(임시) 보충 드랍` 은 원본이 거의 다 올려 1개만 남았습니다

## 1.2.13 (2026-12-22)

- **Items that combine or trade into something**: click a part to show what it becomes and the other parts (dungeon and boss, or how many). The result can also be found by name in search
  - Jang'thraze the Protector + Sang'thraze the Deflector (Zul'Farrak) → Sul'thraze the Lasher
  - Top and Bottom Half of Advanced Armorsmithing I, II and III → plans for the Enchanted Thorium Breastplate, Leggings and Helm (return the combined book to the Dire Maul library)
  - The five Corrupted Shards of Barrow Deeps → Corrupted Gemstone → Brooch of the Wardens
  - Gni'kiv Medallion + The Shaft of Tsol (Uldaman) → Staff of Prehistoria; the three Blackrock Spire gemstones + Unadorned Seal of Ascension → Seal of Ascension. In Collections > Keys, click the finished item to see its parts
  - Items that start a quest chain: Glowing Shard (Wailing Caverns) and Shattered Necklace (Uldaman, the reward of your faction)
  - The nine Librams in the Dire Maul book list → their Arcanums and the materials needed; 12 Arena Master trinkets → Arena Grand Master
  - The addon only linked tier tokens, Dire Maul class books and Darkmoon decks, so results such as Sul'thraze were in neither the window nor search
- **Matched to AtlasLoot 13158 (2026-12-22)**
  - Barrow Deeps: the new boss Umbrinoth has a Korean name (unofficial) on Korean clients
  - Item tooltips no longer name the Undermine Trader for 17 items it does not sell now (five flask recipes, three Molten Core materials, two relics, four emblems and others). The addon fell back to its own price list even when the AtlasLoot page no longer had the item. The new supply crate is added
  - Hyjal Summit: AtlasLoot now lists nearly every drop, so `(Temp) Extra Drops` is down to one item

## 1.2.12 (2026-12-17)

- **다크문 카드**: 수집품 > 월드 이벤트 > `다크문 유랑단` 의 카드 묶음을 누르면 완성 카드와 카드 8장(에이스 ~ 8)이 아래에 펼쳐집니다 (원본 AtlasLoot 처럼)
  - 야수 → 다크문 카드: 푸른 용, 전쟁군주 → 영웅심, 정령 → 소용돌이, 차원문 → 뒤틀린 황천
  - 이 연결이 빠져 있어서 다크문 카드가 화면에도 검색에도 나오지 않았습니다. 이제 카드 이름으로도 찾을 수 있습니다
  - 카드 묶음이 든 줄 이름을 원본의 `클래식` 대신 `카드 묶음` 으로 보여 줍니다
- **창 크기 조절**: 창 오른쪽 아래 모서리를 끌어 창을 줄이고 키웁니다. 끄는 동안 창 왼쪽 위 모서리는 제자리이고, 더블클릭하면 처음대로 돌아갑니다
  - 설정 창 `모서리 끌기` 에서 방식을 고릅니다. `창 크기`(기본)는 글자 · 아이콘 크기는 그대로 두고 창 가로 · 세로만 (첫 줄 탭 · 버튼이 겹치지 않는 너비 × 480 ~ 화면 크기), `배율`은 창 전체를 비율대로 (0.5 ~ 화면에 맞는 크기, 설정 창 `창 배율` · `/alk scale` 과 같은 값)
  - 칸 사이 경계(목록 | 보스, 보스 | 전리품)를 끌면 칸 너비가 바뀝니다. 전리품 칸은 남는 너비를 다 씁니다. 경계를 더블클릭하면 원래 너비로
  - 창을 줄이면 덜 중요한 것부터 줄어듭니다. 먼저 목록 칸이 줄면서 `신규` 표시, 레벨 순으로 빠져 던전 이름만 남고, 다음 보스 칸이 줄면서 번호 · 레벨이 빠집니다. 그다음에 전리품 칸이 줄어듭니다
  - 칸 경계를 끌어 좁혀도 같습니다. 빠진 레벨 · 번호는 마우스를 올리면 툴팁에 그대로 나옵니다
  - 아이콘 보기는 전리품 칸 너비에 맞춰 한 줄에 아이콘을 들어가는 만큼(1개부터) 놓습니다. 두 개일 때는 원본 배치 그대로이고, 그 밖에는 원본을 읽는 순서(왼쪽 칸 위에서 아래, 다음 오른쪽 칸)대로 위에서 아래로 채웁니다
  - 전리품 칸이 좁으면 목록 보기는 부위 · 종류 · 드랍 확률을 빼고 아이템 이름만 보입니다. 난이도 버튼이 제목 줄에 안 들어가면 그 아래 한 줄로 내립니다
  - 창이 좁으면 첫 줄 오른쪽 버튼을 짧게(`초기화`, `원본`) 줄여서 창을 더 좁힐 수 있습니다
  - 창 위 `AtlasLoot 원본` 버튼 왼쪽에 작은 `원래 크기` 버튼: 누르면 배율 1, 창 크기 · 칸 너비를 처음대로
  - 설정 창의 `창 크기` 는 `창 배율` 로 이름을 바꿨습니다
- **언더마인 무역상**: 수집품 > 월드 이벤트의 원본 `변색된 언더마인 레알` 칸을 파는 곳 이름 `무법항 <언더마인 무역상>` 으로 바꿨습니다
  - `허리띠` · `성물` 두 줄을 `직업별 허리띠 · 성물` 한 줄로 모았습니다. 직업마다 머리글 아래 그 직업이 쓸 수 있는 것만, 내 직업이 맨 위입니다 (마술사의 허리끈은 마법사 · 사제 · 흑마법사에 다 나옵니다)
  - 이 상인 물건의 아이템 툴팁에 `무법항 <언더마인 무역상>` 과 레알 가격 한 줄을 붙입니다. 원본 AtlasLoot 은 상인 창을 한 번 열기 전까지 이 물건들에 출처 줄을 넣지 않습니다

## 1.2.12 (2026-12-17)

- **Darkmoon cards**: in Collections > World Events > `Darkmoon Faire`, click a deck to show the finished card and the eight cards (Ace to Eight) under it (as in the original AtlasLoot)
  - Beasts → Darkmoon Card: Blue Dragon, Warlords → Heroism, Elementals → Maelstrom, Portals → Twisting Nether
  - The link was missing, so the Darkmoon cards were in neither the window nor search. You can now search for them by name
  - The row that holds the decks is called `Card Decks` instead of the original `Classic`
- **Window resizing**: drag the window's bottom-right corner to make it smaller or bigger. The top-left corner stays where it is while you drag; double-click the corner to go back
  - Choose how it works in Options > `Corner drag`: `Size` (default) keeps text and icons as they are and changes only the width and height (from where the top row's tabs and buttons would overlap × 480 up to the screen size); `Scale` scales the whole window (0.5 up to what fits the screen, the same value as `Window scale` in the options and `/alk scale`)
  - Drag the edge between two columns (list | bosses, bosses | loot) to change their width. The loot column takes the rest. Double-click an edge for the default widths
  - A smaller window gives up the least useful things first: the list column narrows and drops the `New` mark, then the level, leaving just dungeon names; then the boss column narrows and drops numbers and levels; only then does the loot column shrink
  - Narrowing a column by its edge works the same way. The dropped levels and numbers are still in the tooltip
  - The icon view puts as many icons in a row as fit the loot column (one or more). With two it keeps the original layout; otherwise it fills top to bottom in the original reading order (left column, then right column)
  - In a narrow loot column the list view shows item names only, without slot, type and drop chance. Difficulty buttons that do not fit the title line move to a line under it
  - In a narrow window the top-right buttons get short labels (`Reset`, `AL`), so the window can be made narrower
  - A small `Reset size` button left of `AtlasLoot` at the top: scale 1 and the default window size and column widths
- **Undermine Trader**: the original `Tarnished Undermine Real` page in Collections > World Events is now named after the vendor, `Booty Bay <Undermine Trader>`
  - The `Belts` and `Relics` rows are merged into one `Belts & Relics by Class` row: a heading per class with what that class can use, your class first (Magician's Cord shows under Mage, Priest and Warlock)
  - Item tooltips of this vendor's goods get a `Booty Bay <Undermine Trader>` line with the price in Reals. The original AtlasLoot adds no source line to them until you have opened the vendor once

## 1.2.11 (2026-12-16)

- **혈투의 전장 `도서` 연결 수정**: 원본 AtlasLoot 처럼 책을 누르면 그 책으로 얻는 아이템이 아래에 펼쳐집니다. 이 연결이 빠져 있어서 책으로만 얻는 아이템이 화면에도 검색에도 나오지 않았습니다
  - `포로르의 용 사냥 개론` → 쿠엘세라
  - 직업 책 아홉 권 → 그 직업 보상
  - 펼쳐지는 아이템은 검색에서도 찾을 수 있습니다
- **오닉시아의 둥지 `퀘스트 보상`**: `쿠엘세라 벼리기` (책 → 혈투의 전장 라이드로스 → 보상 쿠엘세라)를 더했습니다. 오닉시아에서 칼날을 벼리는 퀘스트라 여기에도 둡니다. 진영과 상관없이 나옵니다

## 1.2.11 (2026-12-16)

- **Fixed the Dire Maul `Books` links**: as in the original AtlasLoot, clicking a book now shows what it gives under it. The link was missing, so items you only get from a book were in neither the window nor search
  - `Foror's Compendium of Dragon Slaying` → Quel'Serrar
  - The nine class books → their class reward
  - These items now turn up in search too
- **Onyxia's Lair `Quest Rewards`**: added `The Forging of Quel'Serrar` (the book → Lydros in Dire Maul → Quel'Serrar). The blade is forged at Onyxia, so it is listed here too, for both factions

## 1.2.10 (2026-12-14)

- **수집품 `미구현 세트`**: 아직 Forever 에 공개되지 않은 세트를 `세트` 묶음 맨 아래 한 칸에 모았습니다
  - 클래식 티어 1(화산 심장부) · 티어 2(검은날개 둥지) · 티어 2.5(안퀴라즈 사원) · 티어 3(낙스라마스), 안퀴라즈 폐허 세트, 줄구룹 세트, 줄구룹 제작 세트
  - 따로 있던 `줄구룹 세트` · `안퀴라즈 세트` 칸과 `기타 세트` 에 섞여 있던 줄구룹 제작 세트 다섯 개를 이 안으로 옮겼습니다. 안퀴라즈 사원(40인) 세트는 티어 2.5 와 같은 세트라 한 줄로 합쳤습니다
  - `티어 세트` · `던전 세트` 는 그대로입니다
- **미니맵 버튼을 하나로**: 원본 AtlasLoot 의 미니맵 버튼을 숨깁니다 (기본 켜짐). 설정 창의 `AtlasLoot 원본 미니맵 버튼` 줄에서 `보이기` 로 되돌릴 수 있습니다
  - 화면에서만 숨기고 원본 AtlasLoot 의 설정은 바꾸지 않습니다
  - 이 애드온의 미니맵 버튼을 이미 꺼 둔 경우에는 원본 버튼을 그대로 둡니다
- **미니맵 버튼 클릭**: 왼쪽 클릭 = 창, 오른쪽 클릭 = 설정, Shift + 클릭 = AtlasLoot 원본 창 (전에는 오른쪽 클릭이 원본 창)

## 1.2.10 (2026-12-14)

- **`Unreleased Sets` in Collections**: sets that are not out on Forever yet now share one entry at the bottom of the `Sets` group
  - Classic Tier 1 (Molten Core), Tier 2 (Blackwing Lair), Tier 2.5 (Temple of Ahn'Qiraj), Tier 3 (Naxxramas), Ruins of Ahn'Qiraj, Zul'Gurub and crafted Zul'Gurub sets
  - The separate `Zul'Gurub Sets` and `Ahn'Qiraj Sets` entries and the five crafted Zul'Gurub sets from `Misc Sets` moved in here. The Temple of Ahn'Qiraj (40-player) sets are the Tier 2.5 sets, so they are one row
  - `Tier Sets` and `Dungeon Sets` are unchanged
- **One minimap button**: the original AtlasLoot minimap button is now hidden (on by default). Bring it back with `Show` in the `Original AtlasLoot minimap button` row of the options
  - It is only hidden on screen; AtlasLoot's own settings are not changed
  - If you had already turned off this addon's minimap button, the original one stays
- **Minimap button clicks**: left click = window, right click = options, Shift-click = original AtlasLoot window (right click used to open the original window)

## 1.2.9 (2026-12-13)

- **Mini AtlasLoot Compact Quest Plugin 지원**: 던전 화면에 `보스` · `퀘스트` 탭을 더하는 별도 플러그인이 이 창에 붙을 수 있게 했습니다 (플러그인이 없으면 달라지는 것 없음)

## 1.2.9 (2026-12-13)

- **Support for Mini AtlasLoot Compact Quest Plugin**: a separate plugin that adds `Bosses` and `Quests` tabs to the dungeon page can now attach to this window (nothing changes without the plugin)

## 1.2.8 (2026-12-13)

- **오닉시아의 둥지 `퀘스트 보상`**: `기타 목록` 아래 `퀘스트 보상` 줄에 오닉시아의 머리 퀘스트와 보상 셋(오닉시아 피 부적 · 용사냥꾼의 인장 · 오닉시아 이빨 펜던트, 하나 선택)을 보여 줍니다
  - 내 진영 퀘스트만 나옵니다 (얼라이언스: `얼라이언스의 승리`, 스톰윈드 볼바르 / 호드: `호드의 승리`, 오그리마 스랄)
  - 원본 AtlasLoot 은 던전에만 퀘스트 보상 줄을 만들고 공격대에는 없습니다. 원본이 이 보상을 올리면 이 줄은 사라집니다

## 1.2.8 (2026-12-13)

- **Onyxia's Lair `Quest Rewards`**: a `Quest Rewards` row under `Other` shows the Head of Onyxia quest and its three rewards (Onyxia Blood Talisman, Dragonslayer's Signet, Onyxia Tooth Pendant, choose one)
  - Only your faction's quest (Alliance: `Victory for the Alliance`, Bolvar in Stormwind / Horde: `Victory for the Horde`, Thrall in Orgrimmar)
  - AtlasLoot makes quest reward rows for dungeons only, not raids. The row goes away once AtlasLoot lists these rewards

## 1.2.7 (2026-12-12)

- **전설 `탈드라미르 - 속삭이는 나무`**: Forever 첫 전설(사제 · 주술사 · 드루이드 치유 지팡이)을 `전설: 탈드라미르` 줄로 두 곳에 넣었습니다 (원본 AtlasLoot 13094 에는 없음)
  - 수집품 > 전설 아이템, 던전 탭 하이잘 정상의 `기타 목록` 아래
  - 진행 단계(니투스 드랍 `세계수의 뒤틀린 가지` → 세계수의 씨앗 → `세계수의 가지` → 놀드랏실의 희망 → 야생왕 처치 후 탈드라미르), 의식 그릇 6개와 그 도안 · 희귀 재료
  - 시작 지팡이(266151)는 하이잘 정상 꿈결속자 니투스의 `(임시) 보충 드랍` 에도 넣었습니다
  - 와우헤드 Forever 가이드(데이터마이닝, 일부 단계 미확인) 기준입니다. 원본이 탈드라미르를 올리면 이 줄은 사라집니다
- **원본 AtlasLoot 13094 다시 확인**: 원본 13094 (12월 12일 저녁) 가 지하굴을 다 채워서 지하굴 `(임시) 보충 드랍` 줄은 사라졌습니다 (남은 보충 아이템 31개, 하이잘 정상 · 오닉시아의 둥지). 와우헤드를 다시 비교해 아나라 칠윈드 어깨(279487)를 더했습니다

## 1.2.7 (2026-12-12)

- **Legendary `Taldramir, the Whispering Wood`**: Forever's first legendary (a Priest, Shaman and Druid healing staff) in a `Legendary: Taldramir` row in two places (not in AtlasLoot 13094)
  - Collections > Legendarys, and under `Other` in Hyjal Summit on the dungeon tab
  - Stages (Nythus drop `Twisted Bough of the World Tree` → Seed of the World Tree → `Bough of the World Tree` → Nordrassil's Hope → Taldramir after The Wild King), the six ritual vessels with their recipes and rare reagents
  - The starting staff (266151) is also in Nythus the Dreambound's `(Temp) Extra Drops`
  - Based on the Wowhead Forever guide (datamined, some steps unconfirmed). The row goes away once AtlasLoot lists Taldramir
- **AtlasLoot 13094 checked again**: AtlasLoot 13094 (December 12, evening) lists all of the Barrow Deeps, so its `(Temp) Extra Drops` row is gone (31 extra items left, Hyjal Summit and Onyxia's Lair). A new Wowhead check added Anara Chillwind's shoulders (279487)

## 1.2.6 (2026-12-12)

- **티어 토큰 → 직업별 티어 부위**: 신규 공격대의 티어 1 토큰(`Corrupted ... of the Warden/Sentinel/Harbinger`)을 누르면 그 아래에 바꿀 수 있는 티어 부위가 직업 · 역할과 함께 펼쳐집니다 (다시 누르면 접힘, 목록 보기 · 아이콘 보기 모두)
  - 원본 AtlasLoot 13089 는 토큰과 티어 세트(수집품 > 티어 세트 > 티어 1 세트)를 따로 보여 주고 둘을 잇지 않습니다. 부위는 원본 세트 표에서 읽습니다
  - 계열: Warden = 사냥꾼 · 마법사 · 드루이드, Sentinel = 성기사 · 도적 · 사제, Harbinger = 전사 · 주술사 · 흑마법사. 토큰 하나에 세트 부위 6개
  - 아이템 이름 검색에서 티어 부위 이름으로 찾으면 그 토큰을 떨구는 보스 아래에 나옵니다 (예: 마법사 머리 → 오닉시아)
  - 토큰 교환은 퀘스트입니다 (예: 가슴 토큰 → Loren Ravenlock 의 `Heart of Flesh, Heart of Stone`)
- **신규 공격대 `(임시) 보충 드랍` 에 새 드랍 13개**: 원본 AtlasLoot 13089 와 와우헤드 Forever · ForeverDungeonJournal 3.0.7 · wowtbc.gg 를 다시 비교해서, 원본에도 보충 줄에도 없던 드랍을 더했습니다
  - 하이잘 정상: 실베스트리스 더스크송 2개, 부패의 고대정령 1개, 장로 민데렐 3개, 귀신 들린 카스리스 1개, 잃어버린 시간의 대대 1개, 가시 의회 2개
  - 지하굴: 슬픔의 샘 2개, 일반몹 1개 (도면: SAF-T Ultra Precision Scope)
  - 보충 줄에 있던 271개 중 212개는 원본 13089 에 들어가서 저절로 빠졌습니다 (반달라 · 늙은 암울잠복자 · 야생왕은 이제 보충 몫 없음)

## 1.2.6 (2026-12-12)

- **Tier tokens → tier pieces by class**: clicking a new-raid Tier 1 token (`Corrupted ... of the Warden/Sentinel/Harbinger`) opens the tier pieces it turns into below it, with class and role (click again to close; list and icon view)
  - AtlasLoot 13089 shows the tokens and the tier sets (Collections > Tier Sets > Tier 1 Sets) apart without linking them. The pieces are read from AtlasLoot's set table
  - Groups: Warden = Hunter, Mage, Druid; Sentinel = Paladin, Rogue, Priest; Harbinger = Warrior, Shaman, Warlock. Six set pieces per token
  - Searching item names for a tier piece finds it under the boss that drops its token (e.g. the mage head under Onyxia)
  - Tokens are turned in through quests (e.g. the chest token: Loren Ravenlock's `Heart of Flesh, Heart of Stone`)
- **13 new drops in the new raids' `(Temp) Extra Drops`**: compared AtlasLoot 13089 again with Wowhead Forever, ForeverDungeonJournal 3.0.7 and wowtbc.gg and added the drops neither AtlasLoot nor the extra rows had
  - Hyjal Summit: Sylvestris Dusksong 2, Ancient of Decay 1, Elder Minderel 3, Kathris the Haunted 1, Time-Lost Battalion 1, Council of Thorns 2
  - Barrow Deeps: Well of Sorrow 2, trash 1 (Schematic: SAF-T Ultra Precision Scope)
  - 212 of the 271 extra items are now in AtlasLoot 13089 and dropped out on their own (Bandalar, Old Gloomlurker and The Wild King have no extra share left)

## 1.2.5 (2026-12-11)

- **신규 공격대 `(임시) 보충 드랍`**: 원본 AtlasLoot 13085 가 하이잘 정상 · 지하굴 · 오닉시아의 둥지 드랍표를 채웠습니다. 그래서 보스마다 붙였던 `(임시) 보스` 줄은 원본 보스 줄로 바뀌고, 원본에 아직 없는 아이템만 공격대마다 `(임시) 보충 드랍` 한 줄로 모았습니다
  - 보스를 누르면 원본 전리품 아래에 그 보스 몫이 `(임시) 보충 드랍` 머리글로 한 번 더 나옵니다 (야생왕처럼 원본에 아직 드랍이 없는 보스 포함)
  - 와우헤드 Forever(12월 11일 처치 기록), ForeverDungeonJournal 3.0.5, wowtbc.gg 공격대 전리품 표를 합친 목록입니다
  - 원본이 그 아이템을 올리면 보충 줄에서 저절로 빠지고, 다 올리면 줄이 사라집니다. 옛 AtlasLoot(`준비 중`)에서는 모든 보스가 이 줄에 나옵니다
- 신규 공격대 보스 21명과 `Hyjal Summit` 한글 이름 (비공식, ForeverDungeonJournal 한글판 이름)
- 전문기술 재봉 `Stormcloth Set` 한글 이름 `폭풍매듭 세트` (원본 AtlasLoot 13085 에 새로 생긴 세트)
- **던전 드랍 세트 줄**: 수집품 > 던전 세트에 티어가 아닌 던전 드랍 세트를 세 줄로 모았습니다 (원본은 `기타 세트` 에 방어구 종류별로 섞어 둠). 세트 이름 뒤에 드랍 던전이 붙습니다
  - `성장 던전 세트`: 데피아즈 가죽(죽음의 폐광), 독사의 은총(통곡의 동굴), 붉은십자군 사슬(붉은십자군 수도원)과 Forever 신규 던전 세트 4개, 레벨 순
    - 부패치유사의 의복(로데론의 폐허, 천 22~24), 보랏빛 마술사의 예복(달라란, 천 32~35), 크롤도크 전투 장비(크롤도크 보루, 판금 45~46), 데피아즈단 집행자의 의복(알카즈 감옥, 가죽 53~55)
    - 원본 AtlasLoot 세트 표에 없어서 부위를 따로 적었습니다 (와우헤드 Forever 세트 목록). 한글 이름은 비공식
  - `스칼로맨스 세트`: 천 · 가죽 · 사슬 · 판금 4개
  - `60 던전 세트`: 집배원(스트라솔름), 무쇠매듭 전투복(60 던전 여러 곳), 검투사(검은바위 나락), 거미의 입맞춤 · 달렌드의 무기(검은바위 첨탑)

## 1.2.5 (2026-12-11)

- **`(Temp) Extra Drops` for the new raids**: AtlasLoot 13085 now has loot tables for Hyjal Summit, the Barrow Deeps and Onyxia's Lair, so the per-boss `(Temp) boss` rows give way to AtlasLoot's own boss rows. Items AtlasLoot does not list yet are gathered in one `(Temp) Extra Drops` row per raid
  - Clicking a boss also shows that boss's share under its AtlasLoot loot, headed `(Temp) Extra Drops` (also for bosses AtlasLoot has no loot for yet, such as The Wild King)
  - Merged from Wowhead Forever (kills up to December 11), ForeverDungeonJournal 3.0.5 and the wowtbc.gg raid loot tables
  - Items drop out of the row by themselves once AtlasLoot lists them, and the row goes away when nothing is left. With an older AtlasLoot (`Coming Soon`) every boss is in this row
- Korean names for the 21 new raid bosses and `Hyjal Summit` (unofficial, from ForeverDungeonJournal's Korean names)
- Korean name for the Tailoring `Stormcloth Set` (new in AtlasLoot 13085)
- **Dungeon drop set rows**: Collections > Dungeon Sets gathers the non-tier dungeon drop sets in three rows (AtlasLoot mixes them into `Misc Sets` by armor type). Each set name ends with the dungeon it drops in
  - `Leveling Dungeon Sets`: Defias Leather (Deadmines), Embrace of the Viper (Wailing Caverns), Chain of the Scarlet Crusade (Scarlet Monastery) and the four new Forever dungeon sets, in level order
    - Ruins of Lordaeron cloth (22-24), City of Dalaran cloth (32-35), Krol'dok Stronghold plate (45-46), Alcaz Prison leather (53-55). AtlasLoot's set table lacks them, so their pieces are listed here (Wowhead Forever item sets)
  - `Scholomance Sets`: the cloth, leather, mail and plate sets
  - `Level 60 Dungeon Sets`: The Postmaster (Stratholme), Ironweave Battlesuit (several level 60 dungeons), The Gladiator (Blackrock Depths), Spider's Kiss and Dal'Rend's Arms (Blackrock Spire)

## 1.2.4 (2026-12-10)

- **아이템 필터**: 전리품 칸 오른쪽 위 `필터` 버튼을 누르면 칸 위쪽에 필터 판이 열립니다
  - `전체 체크` / `전체 해제` / `내 직업` (내 직업이 입고 쓸 수 있는 방어구·무기 종류만)
  - 부위(머리, 어깨, 한손, 양손 등), 방어구(천·가죽·사슬·판금·방패·성물), 무기(도검·지팡이·활 등), 기타(장비 아님)
  - 보스 전리품과 `아이템 이름 검색` 결과에 함께 적용되고, 고른 칸은 저장됩니다
  - 필터가 켜져 있으면 아이콘 보기는 빈칸 없이 당겨서 보여 주고, 버튼과 제목 줄에 숨긴 개수가 나옵니다
- **신규 공격대 임시 드랍표**: 12월 10일 열린 하이잘 정상 · 지하굴 · 오닉시아의 둥지에 보스마다 `(임시) 보스` 줄을 붙였습니다 (원본 AtlasLoot 은 아직 `준비 중`)
  - 첫날 와우헤드 처치 기록과 ForeverDungeonJournal 3.0.5 를 합친 목록이라 빠진 아이템이 많습니다. 티어 토큰 / 장비 / 기타 순
  - 원본 AtlasLoot 에 드랍표가 들어오면 임시 줄은 저절로 사라집니다
  - `Barrow Deeps` 한글 이름을 `지하굴` 로 바꿨습니다 (예전 비공식 번역 `묘지 심연`)

## 1.2.4 (2026-12-10)

- **Item filter**: the `Filter` button at the top right of the loot column opens a filter panel above the list
  - `Select all` / `Clear all` / `My class` (only the armor and weapon types your class can use)
  - Slot (head, shoulder, one-hand, two-hand...), armor (cloth, leather, mail, plate, shield, relics), weapon (swords, staves, bows...), other (not gear)
  - Applies to boss loot and to `Search items` results; your choice is saved
  - While it is on, the icon view packs the remaining items without gaps, and the button and title line show how many are hidden
- **Temporary loot for the new raids**: Hyjal Summit, the Barrow Deeps and Onyxia's Lair (opened December 9/10) get a `(Temp) boss` row per boss (AtlasLoot still shows `Coming Soon`)
  - Built from first-day Wowhead kill data and ForeverDungeonJournal 3.0.5, so many items are still missing. Tier tokens / gear / other
  - The temporary rows go away by themselves once AtlasLoot adds real loot tables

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
