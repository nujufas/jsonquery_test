# History — test requirements

Source: the app's `crates/app/src/history.rs` (what is remembered, the file, the steps of the keys), `history_pane.rs` (the
pane and the clock), `settings.rs` and `settings_window.rs` (`history.keep`, `history.pane`, `history.width`), and `app.rs`,
where a query that ran and a document that loaded are put in it. The user's guide is the app's `docs/history.md`.

The **history** is what the user has run and opened: queries, files and web addresses, the newest first, each once.

- **The clock**, the last of the buttons at the right of the status bar (left of the plug; docked, left of the 🗗), shows the
  pane at the right of the window and hides it. Bright while the pane or its strip is shown, dim while neither is. A new user
  has no pane. The arrow in the pane's header folds it to a strip at the right edge, as the workspace's does at the left, and the
  strip's arrow opens it again.
- **A row** has two lines: what it is (the query on one line, a file's name, the address) with a tag at the right (`jq`, `PT`,
  `JP`, `JM`, `json`, `url`: the workspace's), and what the query ran on, the folder of the file or `Not found`, and how long ago.
  Above the list are a filter, which also looks in the folder and in what a query ran on, and the chips All, Queries, Files,
  Tools.
- **A tool that ran** is a row too, with the tool's short name as its tag (`merge`, `format`, `diff`, `patch`, `validate`,
  `create`): what was in its boxes (a file by its name, pasted text by its beginning; Diff has a "vs" between its two) and how
  its page was set. Opened (a double click, Open, or let go anywhere on the main view) its page is put back as it was, in place of
  what is on it, and **is not run**; Run runs it. A file is read again; one that is gone leaves its box empty, with the reason
  over it. It has no Copy and no Save. Not remembered: a run that failed, a difference that is moved in Diff, what an assistant
  works out without the window. [Auto-run](29_auto_run.md) has cases of its own.
- **A click** picks a row, which is then in full at the foot with Open, Run and Save…; **a double click** opens it — a query goes
  in the box, in its language, and **is not run**; **a right click** has the menu; a row is **carried** to where it belongs as an
  item of the workspace is ([25_workspace.md](25_workspace.md)).
- **Ctrl+Up and Ctrl+Down** in the query box step through the queries, the pane shown or not; after the newest comes what was
  being typed.
- **Remembered**: a query that ran, also one that failed on its items, was cancelled or was overtaken; a file (by its whole
  path) and a web address that loaded. **Not**: a query that cannot be read, what was pasted, piped, merged or made by a tool,
  what an assistant asks without the window (`run_query`; its `set_query`, which puts the query in the window, is). At most 5,000
  queries, 5,000 files and addresses, 5,000 runs of the tools, and
  10 MB of all of it (Settings, *Largest history*): the oldest go first. A text pasted in a tool that alone is over a quarter of
  that is left out (`Typed text, 2.9 KB`), and a query of that size is not listed.
- **Kept until the app closes**, unless *Remember history after closing* is ticked in the pane's ⋮ menu or in Settings: then it
  is also in `history.json` beside `settings.json`, mode 0600. Never in that file: an address with a user, a `?` or a `#`.
  Unticking and *Clear history…* (which asks) delete it. Windows of the app that are open together share it.
- **Room**: only the strip in a window under 900 wide; under 1100 the workspace folds while the history is shown; the pane is at most half
  of the window, and beside the workspace leaves 400 between them.

## How the cases read it

- **`history.json` says what is in the history.** Most cases start the app with the history remembered and compare the file's
  entries, exactly, with what they expect (`History File Should Hold    jq:.[0]    file:/tmp/…/people.json`; the library is
  `resources/history_file.py`). OCR loses a dot of a query now and then, and reads `/tmp` as `/onp`; it is used for what a person
  has to see. `History File Should Go On Holding` waits first: for what must *not* be put in it.
- **The rows of a case are its own**: `Launch With History    jq:.a    file:/x.json` writes the file before the app starts.
- **A double click is two clicks a tenth of a second apart** (`Double Click At`). It sent both at one
  instant before, and 7 of 384 of them reached the app as one click: a copy of the app that wrote down its mouse events showed that the
  second never came to the window (the window manager of the test display takes it). Two clicks as a person makes them: 400 of
  400. How the four events of a double click fall into frames is a test of the app
  (`a_double_click_opens_a_row_however_its_events_fall_into_frames`).
- **A slow query that can be stopped** has results on the way (`range(900000000) | select(. % 100000 == 7)`): jq is stopped
  between two results, so `[range(8000000)] | add` runs to its end whatever is pressed.
- **A run of a tool is one word as well**: `${run}=    Tool Run    diff    file:/a.json    text:{"b": 1}` is given to the app and
  looked for in its file as a query is, with all of its options.
- **A page is put back to the letter if it runs the same run.** The cases open a run, press the page's own button, and expect the
  history to hold that run once, now the newest: a box, an option or an order that is not as it was is another run.
- **The same cases are run with the Tools in their window and docked** (`resources/history_tools.resource`): `Use Tool` goes to a
  page and `Use Pane` to the pane, wherever they are.
- **The foot of the pane is the window's**: docked, everything above it is a row of tabs lower and the foot is not
  (`Click At Foot`; `docked_main.py` has the clock and the list). The cases that dock the Tools themselves are tagged `docked`.

## Cases

### The pane as it is looked at (`history_pane.robot`)

| ID | Title | Priority |
|---|---|---|
| TC-HIS-001 | The Pane Is Not There Until The Clock Is Clicked, And A Second Click Puts It Away | P1 |
| TC-HIS-002 | The Clock Says What It Is For And What A Click Does | P2 |
| TC-HIS-003 | An Empty History Says What Will Be In It, And How Long It Is Kept | P1 |
| TC-HIS-004 | The Arrow In The Header Folds The Pane To A Strip, The Menu Hides It, And It Comes Back As It Was | P1 |
| TC-HIS-005 | The Pane Is There Again The Next Time The App Is Started, And Not There If It Was Hidden | P1 |
| TC-HIS-006 | Each Sort Of Row Has Its Text And Its Tag | P1 |
| TC-HIS-007 | The Second Line Says What A Query Ran On, Where A File Is And How Long Ago It Was | P1 |
| TC-HIS-008 | The Time Is Told In Minutes, Hours And Days | P2 |
| TC-HIS-009 | A File That Is Not There Any More Says So | P1 |
| TC-HIS-010 | The Rows Are In The Order Of When, The Newest First, Whatever The Order In The File | P2 |
| TC-HIS-011 | The Chips Leave The Queries, Or The Files And Addresses, Or All | P1 |
| TC-HIS-012 | The Filter Leaves What Has Its Text, Small Or Capital Letters, As It Is Typed | P1 |
| TC-HIS-013 | The Filter Looks In The Folder Of A File, In A Whole Query And In What It Ran On | P2 |
| TC-HIS-014 | The Filter And A Chip Work Together, And Nothing Left Is Said | P2 |
| TC-HIS-015 | A Click Picks A Row And Shows It In Full, And Another Row Takes Its Place | P1 |
| TC-HIS-016 | A Picked File Or Address Has Its Whole Path At The Foot And One Button | P2 |
| TC-HIS-017 | A Query Of Many Lines Is One Line In The List And As It Was Written At The Foot | P2 |
| TC-HIS-018 | A Very Long Query Scrolls At The Foot And Leaves The List And The Buttons Their Room | P2 |
| TC-HIS-019 | A Long History Scrolls: The Oldest Row Is Reached With The Wheel And The Foot Stays | P1 |
| TC-HIS-020 | The Pane Is Made Wider By Its Left Edge, Which Is Kept, And Is Never Narrower Than Its Header | P1 |
| TC-HIS-021 | The Pane Is Readable In The Light Theme | P2 |
| TC-HIS-022 | Names And Queries In Other Scripts, And A Query Of Braces And Quotes, Are Shown And Do No Harm | P2 |

### What is remembered and what is not (`history_recording.robot`)

| ID | Title | Priority |
|---|---|---|
| TC-HIS-030 | A Query That Runs Is On Top, With Its Language And What It Ran On | P1 |
| TC-HIS-031 | The Same Query Again Is One Row, Which Goes To The Top | P1 |
| TC-HIS-032 | The Same Text In Two Languages Is Two Rows | P2 |
| TC-HIS-033 | A Query That Cannot Be Read Is Not Remembered | P1 |
| TC-HIS-034 | A Query That Fails On Its Items Ran, And Is Remembered | P1 |
| TC-HIS-035 | A Query With No Result Is Remembered | P2 |
| TC-HIS-036 | Nothing But Spaces In The Box, Or No Document, Leaves Nothing | P2 |
| TC-HIS-037 | A Query Is Remembered With Its Lines And Spaces As It Was Written | P2 |
| TC-HIS-038 | A File Named On The Command Line By A Short Path Is Remembered By Its Whole Path | P1 |
| TC-HIS-039 | A File Opened By Its Path In The Source Field Is Remembered Once However Often It Is Opened | P1 |
| TC-HIS-040 | A File That Is Not JSON, Or Not There, Is Not Remembered | P1 |
| TC-HIS-041 | A Web Address That Loads Is Remembered, And One That Does Not Is Not | P1 |
| TC-HIS-042 | Pasted JSON Is Not Remembered, And A Query On It Says Nothing Of What It Ran On | P1 |
| TC-HIS-043 | What Is Piped Into The App Is Not Remembered | P2 |
| TC-HIS-044 | A Query That Another Takes The Place Of Is Remembered Too | P2 |
| TC-HIS-049 | A Query That Is Cancelled Is Remembered, To Be Run Again Or Mended | P2 |
| TC-HIS-045 | No More Than 5,000 Queries And 5,000 Files Are Remembered, The Newest Of Each | P1 |
| TC-HIS-046 | A Long Query Is In The List And In The File As Any Other | P2 |
| TC-HIS-047 | What An Assistant Asks For Itself Is Not Remembered, And What It Puts In The Window And Runs Is | P1 |
| TC-HIS-048 | What A Tool Opens In Its Own Box Is Not The Source, And Is Not Remembered | P2 |

### What is done with a row (`history_open.robot`)

| ID | Title | Priority |
|---|---|---|
| TC-HIS-060 | A Double Click Puts A Query In The Box And Does Not Run It | P1 |
| TC-HIS-061 | One Click Only Picks A Query: The Box Is Left As It Is | P1 |
| TC-HIS-062 | Run At The Foot Puts The Query In The Box And Runs It, Which Puts It On Top | P1 |
| TC-HIS-063 | Open At The Foot Puts The Query In The Box And Leaves The Results | P2 |
| TC-HIS-064 | Open And Run Of The Menu Do As The Buttons Do | P1 |
| TC-HIS-065 | Run Is Dim While There Is No Document, And Says Why | P1 |
| TC-HIS-066 | A Query Is Put Back With Its Language, Whatever Language Is Picked | P1 |
| TC-HIS-067 | A Double Click On A File Opens It As The Source, And It Is The Newest | P1 |
| TC-HIS-068 | Open As Source Of The Menu And The Button Do The Same | P2 |
| TC-HIS-069 | A File That Is Gone Is Asked For All The Same: The Status Bar Says Why Not, And The Source Is Kept | P1 |
| TC-HIS-070 | A File That Is Back Again Is Opened, And Its Row Says Its Folder Again | P2 |
| TC-HIS-071 | A Web Address Is Asked For Only When It Is Opened, By A Double Click, The Button Or The Menu | P1 |
| TC-HIS-072 | The Menu Copies A Query, A Path And An Address In Full | P1 |
| TC-HIS-073 | Remove Takes One Row Out, In The File Too, And It Does Not Come Back | P1 |
| TC-HIS-074 | A File That Is Removed From The History Is Still On The Disk | P1 |
| TC-HIS-075 | Save To Workspace Puts The Query In The Box And Opens The Save Window With It | P1 |
| TC-HIS-076 | Save At The Foot Opens The Same Window, And Escape Saves Nothing | P2 |
| TC-HIS-077 | A Right Click Picks The Row It Is On, And The Menu Is Closed By Escape Without Doing Anything | P2 |
| TC-HIS-078 | What Was In The Box Before A Query Was Opened Is One Ctrl+Down Away | P1 |
| TC-HIS-079 | With A Tool In Front Open Opens A File On Its Page, And A Query On The Json Query Tab | P1 |

### Ctrl+Up and Ctrl+Down (`history_keys.robot`)

| ID | Title | Priority |
|---|---|---|
| TC-HIS-090 | Ctrl+Up Goes Back Query By Query, Ctrl+Down Comes Forward Again, And The Draft Is At The End | P1 |
| TC-HIS-091 | The Keys Work While The Pane Is Not Shown | P1 |
| TC-HIS-092 | The Keys Work With An Empty Box, Which Comes Back Empty | P2 |
| TC-HIS-093 | A Query That Has Just Run Is Not Stepped To Again: The First Step Is The One Before It | P1 |
| TC-HIS-094 | A Query That Is Changed After A Step Is A New Draft | P1 |
| TC-HIS-095 | A Step Does Not Run The Query, And Ctrl+Enter Runs The One That Is Stepped To | P1 |
| TC-HIS-096 | A Step Brings The Language Of The Query, And The Draft Its Own | P1 |
| TC-HIS-097 | The Plain Arrows Move The Cursor In A Query Of More Lines, As They Did | P1 |
| TC-HIS-098 | The Keys Do Nothing While The Keyboard Is Elsewhere | P1 |
| TC-HIS-099 | The Cursor Is At The End Of The Query That Is Stepped To | P2 |
| TC-HIS-100 | A Step With No History Leaves The Box As It Is | P2 |
| TC-HIS-101 | A Step With The List Of Suggestions Open Closes It And Puts The Query In | P2 |
| TC-HIS-102 | The Keys Work In The Query Pane's Own Window | P2 |

### A row put down where it belongs (`history_drag.robot`)

| ID | Title | Priority |
|---|---|---|
| TC-HIS-110 | A Query Carried Onto The Query Pane Lights It, Is Said, And Is Put In The Box And Not Run | P1 |
| TC-HIS-111 | A File Carried Onto The Source Panel Is Opened, And On The Source's Row As Well | P1 |
| TC-HIS-112 | A Web Address Is Loaded Where A File Is Opened, And Is Not Asked For Before It Is Let Go | P1 |
| TC-HIS-113 | A Query Is Not Put Down On The Source, Nor A File On The Query Pane, Nor Either On The Results | P1 |
| TC-HIS-114 | Escape While A Row Is Carried Puts It Down: Letting Go Afterwards Does Nothing | P1 |
| TC-HIS-115 | A Row That Is Carried Away And Back On The List Is Put Down As It Was | P2 |
| TC-HIS-116 | A Long Query Is Its Beginning Beside The Pointer, And Whole In The Box | P2 |
| TC-HIS-117 | A File Is Put In The Box Of A Tool's Page That It Is Let Go On, And In No Other | P1 |
| TC-HIS-118 | A Query Let Go On A Tool's Page Is Opened On The Json Query Tab | P2 |
| TC-HIS-119 | A Press And A Small Move On A Row Is Not A Double Click, And A Carried Row Stays In The List | P2 |

### How long it is kept (`history_keep.robot`)

| ID | Title | Priority |
|---|---|---|
| TC-HIS-130 | Nothing Is Written Unless It Is Asked For, And The History Is Gone When The App Is Started Again | P1 |
| TC-HIS-131 | Remember In The Menu Writes What Is There Already, And The Next Start Has It | P1 |
| TC-HIS-132 | Turned Off Again The File Is Deleted, And The List Stays Until The App Closes | P1 |
| TC-HIS-133 | The File Can Be Read By Its User Only | P1 |
| TC-HIS-134 | A Web Address With A Password Or Parameters Is In The List And Never In The File | P1 |
| TC-HIS-135 | Clear Asks First, And Cancel Or Escape Leaves It All | P1 |
| TC-HIS-136 | Clear Empties The List And Deletes The File, And What Is Run Afterwards Is Kept Again | P1 |
| TC-HIS-137 | Clear Is Dim While There Is Nothing To Clear | P2 |
| TC-HIS-138 | After A Clear Nothing Is Stepped To | P2 |
| TC-HIS-139 | What Another Window Of The App Has Added Is Kept, And Shown With The Next Change | P1 |
| TC-HIS-140 | What Another Window Of The App Has Removed Does Not Come Back | P1 |
| TC-HIS-141 | A File That Is Damaged Is No Trouble: The App Starts, And Writes A New One | P1 |
| TC-HIS-142 | An Entry That Is Not One Is Left Out And The Others Are Read | P2 |
| TC-HIS-143 | A File Left From Before Is Not Read While Keeping Is Off, And Not Touched | P2 |
| TC-HIS-144 | A Folder That Cannot Be Written In Is Said At The Foot, And The List Works On | P1 |
| TC-HIS-145 | Settings Has The Same Tick: It Writes The File, And Deletes It | P1 |
| TC-HIS-146 | Clear In Settings Asks And Clears, With The Pane Shown Or Not | P1 |
| TC-HIS-147 | The Settings And The Pane Agree | P2 |

### The room it takes (`history_room.robot`)

| ID | Title | Priority |
|---|---|---|
| TC-HIS-160 | The Workspace And The History Are Both There, One At Each Side | P1 |
| TC-HIS-161 | In A Window Narrower Than 1100 The Workspace Folds While The History Is Shown, And Comes Back | P1 |
| TC-HIS-162 | In A Window Narrower Than 900 The Pane Is Its Strip, Which Says Why, And It Is Back With The Room | P1 |
| TC-HIS-163 | Source And Results Keep Their Shares Of What Is Left When The Pane Opens And Closes | P1 |
| TC-HIS-164 | The Query Pane In A Window Of Its Own Gets The Query That Is Opened | P2 |
| TC-HIS-165 | With The Tools Docked The Pane Is Beside Every Page, With The Same Rows | P1 |
| TC-HIS-166 | The Clock Shows And Hides The Pane In Front Of A Tool's Page | P2 |
| TC-HIS-167 | The Build Without The MCP Server Has The Clock In The Plug's Place | P2 |
| TC-HIS-168 | The Pane Can Be Dragged To Half Of The Window, And Beside The Workspace As Far As Leaves 400 Between Them | P2 |

### What a run of a tool leaves (`history_tools_recording.robot`)

| ID | Title | Priority |
|---|---|---|
| TC-HIS-170 | Format Leaves The Text And How It Was To Be Written | P1 |
| TC-HIS-171 | Diff Leaves Its Two Documents, The Left One First | P1 |
| TC-HIS-172 | Patch Leaves The Document, The Patch And Which Kind It Is | P1 |
| TC-HIS-173 | Validate Leaves The Document, The Schema And Whether Formats Are Checked, Valid Or Not | P1 |
| TC-HIS-174 | Create Schema Leaves The Document, The Draft And Its Five Ticks | P1 |
| TC-HIS-175 | Merge Leaves Its Files In Their Order And Its Filter | P1 |
| TC-HIS-176 | What The Command Line Runs Is Remembered, Its Files By Their Whole Paths | P1 |
| TC-HIS-177 | A File That Was Typed Over In Its Box Is Remembered As The Text It Was Made To Be | P1 |
| TC-HIS-178 | The Open Document Is Remembered As Its File, In Every Box That Takes It | P1 |
| TC-HIS-179 | An Open Document That Is No File Is Remembered As Its Text | P1 |
| TC-HIS-180 | An Open Document Of Over 1 MB That Is No File Leaves Its Name And Not Its Text | P2 |
| TC-HIS-181 | The Same Run Again Is One Entry, Which Goes To The Top | P1 |
| TC-HIS-182 | A Run That Could Not Be Made Is Not Remembered, In Any Tool | P1 |
| TC-HIS-183 | A Run That Is Cancelled Is Remembered, To Be Made Again Or Mended | P2 |
| TC-HIS-184 | A Difference That Is Moved Is A Step Of A Comparison And Not Another Run, And Compare Afterwards Is One | P1 |
| TC-HIS-185 | Swap And Compare Is Another Run, The Other Way Round | P2 |
| TC-HIS-186 | A Schema That Was Created And Is Used In Validate Is Remembered As A Validation, With Its Text | P1 |
| TC-HIS-187 | A Tool That Runs While The Pane Is Hidden Is Remembered And Listed When The Pane Is Shown | P1 |
| TC-HIS-188 | With Nothing Kept A Run Is In The List Until The App Closes, And In No File | P1 |
| TC-HIS-189 | A Text Is Remembered To The Letter: Its Lines, Its Spaces And Other Scripts | P1 |
| TC-HIS-190 | What An Assistant Shows On A Tool's Page Is Remembered, And What It Works Out For Itself Is Not | P1 |
| TC-HIS-191 | A Tool Is Not Among What Ctrl+Up Goes Through | P2 |

### The rows of the tools (`history_tools_rows.robot`)

| ID | Title | Priority |
|---|---|---|
| TC-HIS-200 | A Row Says What The Tool Ran On, How Its Page Was Set, And Which Tool It Was | P1 |
| TC-HIS-201 | The Second Line Is The Name Of A Ready-Made Filter, And Each Way Of Writing | P2 |
| TC-HIS-202 | A Long Text Of Many Lines Is Its Beginning On One Line, And The Tag Has Its Room | P2 |
| TC-HIS-203 | The Foot Has The Run In Full: The Tool, How It Was Set, And Each Box By Its Name | P1 |
| TC-HIS-204 | What Is Not Remembered Of A Run Is Said At The Foot And In Its Row | P2 |
| TC-HIS-205 | The Chip Tools Leaves The Tools, And The Others Leave Them Out | P1 |
| TC-HIS-206 | The Filter Finds A Run By Its Tool, Its Options, A Path And What Was Typed | P1 |
| TC-HIS-207 | A Run Whose File Is Gone Is Dim And Names It, And Is As It Was When The File Is Back | P1 |
| TC-HIS-208 | The Menu Of A Run Has Open, Run And Remove, And No Copy And No Save | P1 |
| TC-HIS-209 | The Foot Of A Run Has Open And Run, And No Save | P2 |
| TC-HIS-210 | Remove Takes One Run Out And Leaves The Others And Its Files | P1 |
| TC-HIS-211 | Clear Takes The Runs Out With The Rest | P1 |
| TC-HIS-212 | The Runs Are There Again The Next Time The App Is Started, And Can Be Opened | P1 |
| TC-HIS-213 | A Run That The File Has Wrong Is Left Out, One Without Options Is As The Page Starts, And The Rest Is Read | P1 |
| TC-HIS-214 | A Run Of Another Window Of The App Is Kept, And Shown With The Next Change | P2 |
| TC-HIS-215 | The Tools Have 5,000 Of Their Own Beside The Queries And The Files | P2 |
| TC-HIS-216 | The Rows Of The Tools Are Readable In The Light Theme | P2 |

### A run opened again (`history_tools_open.robot`)

| ID | Title | Priority |
|---|---|---|
| TC-HIS-220 | A Double Click Puts Merge Back With Its Files And Its Filter | P1 |
| TC-HIS-221 | A Double Click Puts Format Back With Its Text And How It Is Written | P1 |
| TC-HIS-222 | A Double Click Puts Diff Back With Its File And Its Text, Each In Its Box | P1 |
| TC-HIS-223 | A Double Click Puts Patch Back With Its Kind | P1 |
| TC-HIS-224 | A Double Click Puts Validate Back With Formats Not Checked | P1 |
| TC-HIS-225 | A Double Click Puts Create Schema Back With Its Draft And Its Ticks | P1 |
| TC-HIS-226 | Run At The Foot Opens And Runs, In Every Tool | P1 |
| TC-HIS-227 | Open At The Foot And In The Menu Do Not Run, And Run In The Menu Does | P1 |
| TC-HIS-228 | One Click Only Picks A Run: No Page Comes, And The Query Box Is As It Was | P1 |
| TC-HIS-229 | What Is On The Page Gives Way, Its Result And Its Options Too | P1 |
| TC-HIS-230 | A File Is Read Again: What Is In It Now Is What Is Opened | P1 |
| TC-HIS-231 | A File That Is Gone Leaves Its Box Empty And Says Why, And The Other Box Is As It Was | P1 |
| TC-HIS-232 | A Text That Was Not Remembered Is Said In Its Box | P1 |
| TC-HIS-233 | A Text Of Over 1 MB Is Held By Its Box And Runs As It Was | P2 |
| TC-HIS-234 | A Run Comes To The Front Whatever Page Is, And Again After The Tools Were Closed | P1 |
| TC-HIS-235 | A Run Carried Onto The Main View Opens In Its Tool, And Says So On The Way | P1 |
| TC-HIS-236 | A Run Let Go On The Pane, Or After Escape, Opens Nothing | P2 |
| TC-HIS-237 | A Run Is Carried Onto The Page Of Another Tool, And Its Own Comes | P2 |
| TC-HIS-238 | The Open Document And The Query Are Left Alone By A Run That Is Opened Or Run | P1 |
| TC-HIS-239 | A Merge With A File That Is Gone Is Opened With Its List, And Does Not Run | P2 |
| TC-HIS-240 | A Row Is Opened And Run Again And Again Without A Change To What It Is | P2 |

### How much it may take (`history_limit.robot`)

| ID | Title | Priority |
|---|---|---|
| TC-HIS-250 | The Settings Have The Largest History, 10 MB To Begin With, And Say How Much Is Used | P1 |
| TC-HIS-251 | An Empty History Uses Nothing, And The Line Is Not There | P2 |
| TC-HIS-252 | A Smaller Size Holds At Once: The Oldest Go And The Newest Stay, In The File And In The List | P1 |
| TC-HIS-253 | The Size Is Kept From One Start To The Next, And Reset Puts 10 MB Back | P1 |
| TC-HIS-254 | What Is Not A Size, Or Too Small, Is Refused And Takes Nothing Out | P1 |
| TC-HIS-255 | Escape In The Box Puts Back What Was There | P2 |
| TC-HIS-256 | The Oldest Go As New Ones Come, And The File Is Never Over Its Size | P1 |
| TC-HIS-257 | What Is Pasted In A Tool Counts, And Pushes The Oldest Out | P1 |
| TC-HIS-258 | A Text Of More Than A Quarter Of The Size Is Left Out And Named By How Long It Was, And Pushes Nothing Out | P1 |
| TC-HIS-259 | A Query Of More Than A Quarter Of The Size Is Not Listed, And Runs | P2 |
| TC-HIS-260 | A Size Made Smaller By Hand While The App Was Closed Holds When It Starts | P1 |
| TC-HIS-261 | A History That Is Not Kept In A File Has The Same Size | P2 |
| TC-HIS-262 | The Line Of The Pane Says On Hover Where It Is Kept And How Much Of The Size Is Taken, Once | P2 |
| TC-HIS-263 | The Size Says What It Is For On Hover | P2 |
| TC-HIS-264 | Restore Defaults Puts The Largest History Back With The Other Sizes | P2 |
| TC-HIS-265 | A Clear Uses Nothing Again | P2 |

### The strip, and a new user (`history_strip.robot`)

| ID | Title | Priority |
|---|---|---|
| TC-HIS-270 | A New User Has Neither The Pane Nor The Strip, Nothing Is Kept, And The Clock Is Dim | P1 |
| TC-HIS-271 | The Strip Is There Again The Next Time The App Is Started, And Its Arrow Opens The Pane | P1 |
| TC-HIS-272 | The Clock Puts The Strip Away, And The Next Click Shows The Pane | P1 |
| TC-HIS-273 | The Strip's Arrow And Its Clock Say What They Are | P2 |
| TC-HIS-274 | What Runs While The Pane Is Folded Is In The List When It Is Opened | P1 |
| TC-HIS-275 | The Results Have The Room That The Folded Pane Gives Back | P2 |
| TC-HIS-276 | The Two Strips Are One At Each Side, And Each Opens Its Own | P1 |
| TC-HIS-277 | The Strip Is Beside The Page Of Every Tool When The Tools Are Docked, And Opens The Pane There | P1 |

## Results

2026-12-26, the debug build. The 196 cases pass with the Tools in their window, and with the Tools docked all but TC-HIS-167, which
is for the window only. 33 faults planted in the first part (TC-HIS-001 to 168) and 36 in the tools, the size and the strip were
each caught. The cases found one fault of the app, mended: the reason over a box whose file is gone was shown twice on hover
(TC-HIS-231).

## Not covered here

- `Option` and an arrow on a Mac, and the file's place on Windows and macOS: unit tests of the app.
- Two real windows of the app at once: the cases write the file as the other window would (`Another Window Adds`).
- A file on a disk that answers slowly (it is looked for on a thread of its own).
- *Show in main window* of Validate, which runs a pointer that is not the user's and is not remembered: a test of the app.
