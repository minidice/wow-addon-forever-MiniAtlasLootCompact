# 즐겨찾기 탭 구현 계획

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans. 이 세션에서 직접 구현하고, 끝나면 따로 검토받는다.

**Goal:** Alt+클릭으로 등록한 아이템을 새 `즐겨찾기` 탭에서 던전별 카드로 보여 준다.

**Architecture:** 저장 · 카드 계산 · 카드 화면은 새 파일 `Favorites.lua` 하나에 둔다. `Core.lua` 는 클릭, 별 표시, 탭 전환만 이어 준다.

**Tech Stack:** WoW Lua 5.1, 테스트는 Python + lupa.

**Spec:** `Docs/superpowers/specs/2026-12-25-favorites-tab-design.md`

## Global Constraints

- 원본 AtlasLoot 은 읽기만 한다. 문구는 `ns.L` 에 한/영 모두. FontString 은 `UI.SetFont` (= `UI.Text`).
- 저장: `MiniAtlasLootCompactCharDB.favorites[itemID]` (SavedVariablesPerCharacter).
- 즐겨찾기 탭은 원본 모듈을 불러오지 않는다. `Data.TABS` 에 넣지 않는다.
- 커밋은 사용자가 요청할 때만.
- 시작 전 기준선: test4, 5, 7, 11 은 설치된 원본 AtlasLoot 데이터가 바뀌어 이미 실패한다. 실패 항목이 늘면 안 된다.

## Review Focus

1. 모듈을 불러오는 중에 다른 탭을 누름 → 예약한 이동은 버린다 (작업 2).
2. 저장값이 깨졌거나(표가 아님) 없는 탭 이름 → 오류 없이 연다 (작업 1).
3. 즐겨찾기 탭에서 전투 종료 · 필터 · 배치 이벤트 → 제목과 숨긴 칸이 그대로 (작업 2).
4. 아이템 이름이 아직 안 온 경우 → 보스 줄은 보이고, 이름이 오면 다시 그린다 (작업 2).
5. 카드가 창보다 길어진 뒤 해제해서 짧아짐 → 스크롤이 범위 안으로 돌아온다 (작업 2).

## 작업 1: 저장, 등록, 별

**Files:** 새 `Favorites.lua`, `Core.lua`, `Labels.lua`, toc, `tests/test.py` (불러올 파일), `tests/test33.py`

**Interfaces (Produces):**
- `Fav.Init()`, `Fav.Has(itemID) -> bool`, `Fav.Count() -> n`
- `Fav.Toggle(itemID, place, rate) -> bool|nil` : place = `{ tab, key, boss, diff }`, 켜졌으면 true
- `Fav.Click(row, d)` : 줄에서 등록/해제 (도안은 만들어지는 아이템)
- `Fav.Mark(row, d)` : 별 다시 그리기. `Fav.Sync(tabKey, contents)` : 이름 · 순서 · 보스 번호 맞추기
- `Fav.FindBoss(list, f) -> boss|nil` : 번호+영어 이름 → npcID → 영어 이름
- Core: `ns.ItemPlace(row) -> place|nil`, `ns.FillItem(cell, d)`, `ns.RefreshItems()`

- [ ] `test33.py` 에 등록 · 해제 · 검색 출처 · 도안 · 토큰 · 세트 · `여러 보스` · 보스 번호 밀림 검사를 쓰고 실패 확인
- [ ] 구현하고 통과 확인

## 작업 2: 탭과 카드

**Files:** `Favorites.lua`, `Core.lua`, `tests/harness.lua` (`HookScript` 를 실제처럼 이어 부르기), `tests/test33.py`

**Interfaces (Produces):**
- `Fav.Cards() -> { { tab, key, place, items = { f... } } ... }`
- `Fav.Columns(창 너비) -> 2..4` : `floor((w - 16) / 328)`
- `Fav.Arrange(cards, n) -> { { col, y, h } ... }` : 순서대로 가장 짧은 열
- `Fav.Show(on)`, `Fav.Refresh()`, `Fav.Open(f, withBoss)`
- Core: `ns.SelectTab(key, after)` : 목록을 채운 뒤 `after()` 한 번, 다른 탭을 고르면 버림

- [ ] 카드 묶음 · 순서 · 열 수 · 흐린 줄 · 이동 · 사라진 칸 · 늦은 콜백 · `c2`/`c3` 숨김 · 다시 열기 · 영어 검사를 쓰고 실패 확인
- [ ] 구현하고 통과 확인

## 작업 3: 전체 확인과 문서

- [ ] `tests/test*.py` 전부 실행: 기준선 네 개 말고는 종료 코드 0, 기준선 실패 항목 수도 그대로
- [ ] 따로 검토받고 고치기
- [ ] `CLAUDE.md` (test33), `CHANGELOG.md`, `Docs/HANDOFF.md`, `Docs/UI_DESIGN.md`, `Docs/DESCRIPTION.md`, README
