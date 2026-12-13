# 아이템 필터 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 전리품 칸에 필터 버튼과 펼침 판(전체 체크/해제/내 직업 + 부위/방어구/무기/기타 칸)을 넣어 보스 목록과 아이템 검색 결과를 거른다.

**Architecture:** 분류·판정·저장은 새 `Filter.lua`(UI 없음, harness 로 직접 시험). `Core.lua` 는 버튼/판을 그리고 `RebuildItems` 에서 필터가 켜졌으면 `Filter.Apply` 로 거른 목록을 `BuildFlatGrid`(당겨 채우기)로 그린다. 펼친 세트 부위는 `Data.PieceFilter` 로 거른다.

**Tech Stack:** Lua 5.1 (WoW), 테스트는 Python + lupa (`tests/harness.lua`).

**Spec:** `Docs/superpowers/specs/2026-12-09-item-filter-design.md`

## Global Constraints

- 화면 문구는 `ns.L` 에 한/영 둘 다 (`Labels.lua` 위쪽 한국어, `if not ns.KO` 아래 영어).
- FontString 은 `UI.SetFont`, 버튼은 `UI.Button` (스킨 규칙).
- 판정은 classID/subclassID/equipLoc 숫자·토큰으로 (`GetItemInfoInstant` → 없으면 `GetItemInfo` 9/12/13). 정보 없으면 보인다.
- 저장: `MiniAtlasLootCompactDB.filter = { off = { [key]=true }, open = bool }` — 꺼진 칸만 저장.
- 모든 칸이 켜져 있으면 지금과 완전히 같은 화면 (원본 배치).

## Review Focus

1. 정보 없는 아이템이 나중에 와서 걸러져야 할 때 → 0.5초 안에 다시 만든다 (test20: unknown 이 채워진 뒤 RebuildItems).
2. 전부 꺼짐 → 빈 목록 대신 `FILTER_EMPTY` 머리글 한 줄 (test20).
3. 머리글만 남는 묶음(던전 공용 도안 섹션 + 전문기술 소머리글, 검색 `던전 › 보스`) → 통째로 빠짐 (test20).
4. 망토(천 1, INVTYPE_CLOAK) → 천을 꺼도 보임 (test20).
5. 영어 클라이언트 → 판 문구가 영어 (test20 은 L 키 존재만, test8 이 영어 전체를 돈다).

---

### Task 1: Filter.lua — 분류, 판정, 거르기

**Files:** Create `MiniAtlasLootCompact/Filter.lua`; Modify `MiniAtlasLootCompact/MiniAtlasLootCompact.toc` (UI.lua 다음), `tests/test.py:34` (파일 목록에 'Filter' — 'UI' 다음), `MiniAtlasLootCompact/Labels.lua` (문구), `MiniAtlasLootCompact/Data.lua` (`children` 이 `Data.PieceFilter` 를 따름); Test `tests/test20.py`

**Interfaces (Produces):**
- `ns.Filter.GROUPS = { {key="slot", keys={...}}, {key="armor",...}, {key="weapon",...}, {key="other", keys={"other"}} }`
  - slot: head neck shoulder back chest wrist hands waist legs feet finger trinket onehand mainhand offhand twohand ranged
  - armor: cloth leather mail plate shield libram idol totem
  - weapon: axe1 axe2 mace1 mace2 sword1 sword2 polearm staff fist dagger bow crossbow gun thrown wand fishing
- `Filter.Init(t)` (db.filter 테이블), `Filter.IsOn(key)`, `Filter.Set(key, on)`, `Filter.SetAll(on)`, `Filter.SetClass(classFile)`, `Filter.IsActive()`
- `Filter.Classify(itemID) -> slotKey|nil, typeKey|nil, known:boolean` — 모르면 `Filter.unknown[itemID] = true`
- `Filter.Pass(entry) -> boolean`, `Filter.Apply(list) -> newList, hiddenCount`
- `Filter.Label(key)` → `L.FILTER_KEYS[key]`
- `Data.PieceFilter` : nil 또는 `function(entry) -> boolean` (세트 부위 줄 `ofSet` 만 거름)

규칙: 부위 칸·종류 칸 둘 다 통과. 망토·classID 4 subclass 0 은 종류 검사 없음. 방패(INVTYPE_SHIELD)·성물(INVTYPE_RELIC)은 부위 검사 없음. 장비 아님(분류 둘 다 nil) → `other`. 세트 줄 → 부위 중 하나라도 통과(부위 정보 없으면 통과). 제작 주문 줄(itemID 없음) → `other`.
머리글: 레벨 1 = 그 밖, 레벨 2 = `tail` 이고 `section` 아님. 머리글이 오면 대기 중 같은/낮은 레벨 머리글을 버리고, 남은 아이템이 나오면 대기 머리글을 내보낸다.

- [ ] test20 (Filter 부분) 작성 → 실패 확인 → 구현 → 통과 → test.py~test19 회귀 통과 → 커밋

### Task 2: Core.lua — 버튼, 판, 다시 그리기

**Files:** Modify `MiniAtlasLootCompact/Core.lua` (DEFAULTS, RebuildItems, UpdateTitle, BuildFrame c3, 이벤트 OnUpdate, boot); Test `tests/test20.py`

**Interfaces (Produces, 테스트용):** `ns.ToggleFilterPanel()`, `ns.FilterSet(key, on)`, `ns.FilterAll(on)`, `ns.FilterMyClass()` — 모두 저장 후 `RebuildItems(true)` + `UpdateTitle()`.

- 버튼 `L.FILTER` (켜져 있으면 `L.FILTER_ON`), 보기 전환 버튼 왼쪽. 판은 c3 안 TOPLEFT(6,-26)~TOPRIGHT, 열리면 itemList/itemGrid 위쪽 기준점을 판 아래로.
- 판: 첫 줄 `전체 체크`/`전체 해제`/`내 직업`, 다음 그룹마다 이름 + 켜짐 버튼(`SetOn`) 흐름 배치(줄 넘김).
- 제목 뒤 `|cff888888L.FILTER_HIDDEN|r` (숨긴 수 > 0).
- `GET_ITEM_INFO_RECEIVED` 에서 `Filter.unknown[id]` 면 0.5초 뒤 한 번 `RebuildItems(true)`.

- [ ] test20 (UI 부분: 버튼/판 열고 닫기, 보스 목록 거르기·당겨 채우기, 검색 거르기, 제목, 저장 유지) 작성 → 구현 → 전체 테스트 통과 → 커밋

### Task 3: 문서

- [ ] `CLAUDE.md` 테스트 목록에 test20, `Docs/UI_DESIGN.md` 필터 항목, `Docs/HANDOFF.md` 경과 한 줄 → 커밋
