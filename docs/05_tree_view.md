# Tree view — test requirements

Source: `crates/app/src/tree_view.rs`, `crates/core/src/tree.rs`. Applies
identically to both the Source and Results panels unless noted.

## Test cases

### TC-TREE-001 — Row rendering per value kind
Priority: P1
Steps: load a fixture with at least one of each kind (object, array, string,
number, bool, null) and inspect the tree.
Expected, per kind:
- Object → `{…} ({N} keys)`, weak/gray color.
- Array → `[…] ({N} items)`, weak/gray color.
- String → debug-quoted (e.g. `"hello"`), green.
- Number → literal text, orange.
- Bool → `true`/`false`, blue.
- Null → `null`, weak/gray.
- Object-entry rows are prefixed `"{key}": ` (debug-quoted key); array-entry
  rows are prefixed `{index}: `.
Automation notes: color assertions need pixel-sampling (read RGB at the
glyph's approximate location) rather than OCR, which doesn't report color.
Exact RGB values are in the source inventory (dark/light variants) — assert
against those, sampled in both themes (pairs with TC-WIN-002).

### TC-TREE-002 — Expand/collapse via the arrow, and via double-click
Priority: P1
Steps:
1. Load a doc with a nested object/array. Confirm only the root is expanded
   initially.
2. Click the expand arrow on a collapsed container row.
3. Click it again to collapse.
4. Double-click anywhere else on a (still collapsed after step 3) container
   row.
Expected: arrow glyph is `▸` collapsed, `▾` expanded; steps 2 and 4 both
toggle expansion; a single click elsewhere on a leaf (non-container) row does
nothing observable.

### TC-TREE-003 — Root-only-expanded is the default after every fresh
load/query
Priority: P2
Steps: load a doc, manually expand a few nested nodes, then run a new query
or load a different/second document.
Expected: the new tree (results, or the newly loaded source) starts with only
its root expanded — prior manual expand state does not carry over to a *new*
document or a *new* query's result tree.

### TC-TREE-004 — Streamed results don't disturb existing expand state
Priority: P3
Steps: run a query that streams many results progressively (large fixture),
manually expand one of the earlier-arriving result rows while more are still
streaming in.
Expected: that row's expanded state survives subsequent rows arriving —
expand state is keyed per-path, not reset by each new item.

### TC-TREE-005 — Virtualized scrolling stays responsive and correct at scale
Priority: P2
Steps: load/query a fixture producing several thousand rows once fully
expanded; scroll to the middle and to the end.
Expected: rows render correctly at every scroll position (no blank gaps,
no duplicated rows); this is primarily a "does it stay usable" smoke check
rather than a pixel-perfect assertion — a reasonable automation approach is
sampling row content via OCR at a few scroll positions and checking it's
plausible (non-empty, correctly indented) rather than asserting exact content
at every row.

### TC-TREE-006 — Highlight-and-scroll on reveal (from Search or Find in
Source)
Priority: P2
Covered primarily by [08_search_and_find_in_source.md](08_search_and_find_in_source.md);
listed here to confirm the *visual* contract specifically: the revealed row
gets a translucent selection-colored background, and the view auto-scrolls
so it's centered in the visible area (not just "somewhere on screen") —
worth a dedicated pixel/position check once a Search or Find-in-Source case
triggers a reveal on a node that starts off-screen.

## Expand All

The last item of a row's right-click menu, in the Source and in the Results tree
(`expand_subtree` in `crates/core/src/tree.rs`; the menu is `sense_row` in `tree_view.rs`).
`suites/tree_view/expand_all.robot`, TC-TREE-007 to 038.

What it does:

- It opens the row and everything inside it, and nothing beside it. It is no toggle: what is open
  stays open. The row's arrow closes all of it, and opens it again as it was.
- It is there only on a row with something in it: not on a text, a number, `true`, `null`, `{}` or
  `[]`, and not on a run of a long list.
- It opens **10,000 rows** at the most, level by level. The row asked for always opens; an object or a
  list inside it that would not fit stays closed, smaller ones after it still open, and the status bar
  says "Expanded up to 10000 rows; the rest is still closed." The note goes with the next Expand All
  that opens everything, the next query and the next document.
- In a file that is kept on disk, a list of more than 1000 shows as runs, and the runs stay closed.
  They are not counted as left out, so there is no note.

How the cases read it: the values are words in colour, which OCR reads; how many rows there are is
measured (something drawn at the last row, nothing at the next one), which also catches a row that
opened and should not have. The file on disk is a few KB, with the setting `keep_on_disk_from` at 1 KB.

| ID | Case | Priority |
|---|---|---|
| TC-TREE-007 | Expand All Opens Everything Inside A Row, And Nothing Beside It | P1 |
| TC-TREE-008 | Expand All On The Root Opens The Whole Document | P1 |
| TC-TREE-009 | Expand All On The Root When The Root Is Closed | P2 |
| TC-TREE-010 | Expand All On A List Opens Each Of Its Items | P1 |
| TC-TREE-011 | A Row That Holds Nothing Offers No Expand All | P1 |
| TC-TREE-012 | Expand All Is The Last Item Of The Menu, In Both Trees | P2 |
| TC-TREE-013 | Leaving The Menu Without Choosing Opens Nothing | P3 |
| TC-TREE-014 | Expand All Opens The Rest Of A Row That Is Partly Open | P1 |
| TC-TREE-015 | What Was Open Beside The Row Stays Open | P2 |
| TC-TREE-016 | One Row Closes All Of It, And Opens It Again As It Was | P1 |
| TC-TREE-017 | A Row Inside Can Be Closed On Its Own Afterwards | P2 |
| TC-TREE-018 | Expand All From A Row Deep In The Tree | P2 |
| TC-TREE-019 | Expand All In Results Leaves The Source As It Is | P1 |
| TC-TREE-020 | Expand All On The Root Of Results Opens Every Result | P1 |
| TC-TREE-021 | The Next Query Starts With Its Results Closed | P2 |
| TC-TREE-022 | The Next Document Starts Closed | P2 |
| TC-TREE-023 | Keys That Are Not Plain Names Are Opened Too | P2 |
| TC-TREE-024 | Twenty Levels Open At Once | P2 |
| TC-TREE-025 | Expand All Of NDJSON Opens Every Record | P2 |
| TC-TREE-026 | Expand All In A Scrolled List Opens The Row Under The Pointer, In Its Place | P2 |
| TC-TREE-027 | Expand All Is Kept While The Pane Shows Text | P3 |
| TC-TREE-028 | Up To Ten Thousand Rows Are Opened, And The Status Bar Says What Is Left | P1 |
| TC-TREE-029 | Exactly Ten Thousand Rows Are All Opened, With Nothing To Say | P2 |
| TC-TREE-030 | One Row More Than Ten Thousand Is Over The Limit | P2 |
| TC-TREE-031 | A List Longer Than The Limit Opens, And What Is In It Stays Closed | P2 |
| TC-TREE-032 | A List Too Long For The Limit Does Not Keep The Small Ones Closed | P2 |
| TC-TREE-033 | The Note About The Limit Goes When It Is No Longer True | P2 |
| TC-TREE-034 | A File Kept On Disk Is Opened All The Way Down | P1 |
| TC-TREE-035 | A Long List Of A File Kept On Disk Opens As Its Runs, Which Stay Closed | P1 |
| TC-TREE-036 | A Record In A Run Is Opened On Its Own | P2 |
| TC-TREE-037 | Expand All In The Source And Results Windows | P2 |
| TC-TREE-038 | The Limit Is Noted For The Source Too | P2 |

**Faults planted in the app, each caught by the case meant for it (2026-12-26):** 18 of 18. Only
the first level opened (007, 034); the limit a few rows higher (030) or one lower (028, 029); stopping at the
first thing that does not fit (032); runs taken for a plain list (035); the item offered on what is empty
(011) or on a run (035); a toggle (014); the note kept by a new query (033) or never taken back (033);
nothing said of what was left out (028, 038) or not for the Source (038); the whole document opened
whatever the row (007, 019); the tree not drawn anew (007); a list over the limit not opened itself
(031); the item above Search… (012); a new query's results open as the old ones were (021).

**A fault the cases found:** the note stayed in the status bar after the next query had replaced the
results it was about (TC-TREE-033); so did "Not found in source.". A new query clears both now.
