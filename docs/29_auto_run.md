# Auto-run — test requirements

Source: the app's `crates/app/src/auto_run.rs` (when a query runs by itself, and which of them is remembered), `app.rs`
(`run_by_itself`, and the ⚡ in the Query row) and `settings/interface.rs` (`auto_run`).

**Auto-run** is the ⚡ beside *Run*: the query runs as it is typed.

- **Off**, and its icon dimmed, until it is clicked; that is kept in `settings.json` (`"auto_run": true`). Turned on, its icon is as
  bright as the text of a button, and what is in the box runs at once.
- A query runs a third of a second after the last change of its text or its language, and on another document at once. Not without
  a document, and not an empty box.
- While what is typed **cannot be read**, the results stay and the status bar says why.
- One that takes long says so after a quarter of a second, with *Cancel*; typing on takes its place; cancelled, it does not begin
  again.
- **The history** gets a query that ran by itself only when it was left alone for three seconds: not what was typed on the way to
  it. Run and Ctrl+Enter put it there at once. Stepping with Ctrl+Up runs each and leaves their order alone.
- It works in the Query pane's own window, and its icon is there. It has no name but on hover.

## How the cases read it

- **A query is typed, not pasted** (`Type In The Box`): pasted, it would be one change. Escape closes the suggestions and takes
  the keyboard from the box, so that `Type More` clicks in it first.
- The case of the own window leaves the main window alone until the query is in `history.json`: an event of the main window would
  run the query too, and hide that its own window did not.
- **On or off** is told by the brightest pixel of the ⚡: 180 as the text of a button is, or about 95 dimmed (the Dark theme).
- That a query waits for the pause, and does not run at each key, is a test of the app (`auto_run.rs`): it cannot be seen here.

## Cases (`suites/auto_run/auto_run.robot`)

| ID | Title | Priority |
|---|---|---|
| TC-AUT-001 | It Is Off Until It Is Turned On: What Is Typed Waits For Run | P1 |
| TC-AUT-002 | Turned On, What Is In The Box Runs At Once, And It Is Kept For The Next Start | P1 |
| TC-AUT-003 | A Query Runs As It Is Typed, Without Ctrl+Enter | P1 |
| TC-AUT-004 | While What Is Typed Cannot Be Read The Results Stay And The Reason Is Said, And It Goes On When It Can | P1 |
| TC-AUT-005 | Turned Off, Nothing Runs By Itself Any More | P1 |
| TC-AUT-006 | With No Document Nothing Runs, And The Query Runs On The One That Is Opened | P1 |
| TC-AUT-007 | Another Document Is Asked The Same Query At Once | P1 |
| TC-AUT-008 | Another Language For The Same Text Runs It Again | P1 |
| TC-AUT-009 | An Empty Box Runs Nothing And Leaves The Results | P2 |
| TC-AUT-010 | Only A Query That Is Left Alone Is Put In The History, And Not What Was Typed On The Way To It | P1 |
| TC-AUT-011 | A Query That Cannot Be Read Is Not Put In The History However Long It Is Left | P1 |
| TC-AUT-012 | Run And Ctrl+Enter Put The Query In The History At Once | P1 |
| TC-AUT-013 | Stepping Through The History Runs Each Query And Leaves Their Order As It Is | P1 |
| TC-AUT-014 | A Query Opened From The History Pane Runs By Itself | P1 |
| TC-AUT-015 | A Slow Query Says It Is Running And Has Cancel, And What Is Typed Next Takes Its Place | P1 |
| TC-AUT-016 | Cancel Stops A Slow Query, Which Does Not Begin Again By Itself | P1 |
| TC-AUT-017 | It Works In The Query Pane's Own Window, And Its Icon Is There | P1 |
| TC-AUT-018 | Where The Row Is Narrow The Icon Is Still Beside Run, And Works | P2 |
| TC-AUT-019 | It Says What It Does On Hover | P2 |
| TC-AUT-020 | With The Workspace Shown The Icon Is Between Run And The Button That Saves | P2 |
| TC-AUT-021 | A Setting That Is Neither True Nor False Is Read As Off | P2 |
| TC-AUT-022 | A Query Given On The Command Line Runs, With Auto-run And Without | P2 |
| TC-AUT-023 | The Icon Is Dimmed While It Is Off And Bright While It Is On, In Every Theme | P2 |

## Results

2026-12-26, the debug build. The 23 cases pass with the Tools in their window and docked; 11 faults planted in the app were each
caught. A query typed 132 times, on a busy machine, was answered every time within a second and a half.
