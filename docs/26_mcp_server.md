# The MCP server — test requirements

Source: the app's cargo feature `mcp`, a default one — `crates/mcp` (the protocol, the HTTP server, the tools' list,
`jsonquery-mcp`) and `crates/app/src/app/mcp.rs` with `app/mcp/` (the 🔌 and its panel, `mcp.json`, what the tools do
in the app, the line that starts `jsonquery-mcp`). What a person reads of it is the app's `docs/mcp.md`, the README
("For AI assistants", "Without the MCP server") and `PRIVACY.md` ("The MCP server").

Every build of the app but those with **_nomcp** in their name (made with `--no-default-features`, a GitHub release
download only) has a [Model Context Protocol](https://modelcontextprotocol.io) server that an AI assistant can use:

- a **button** at the right of the status bar, a plug with "AI", just left of the ⚙ whether the Tools are docked or
  not (the 🗗 of the docked Tools, the ⚠ of a Wayland desktop and the clock of the history come left of it), so that the ⓘ, 🌐 and ⚙ are where
  they are in the build without MCP; **green while an assistant works with the app** (a call runs, or the last one
  ended less than a minute ago) and grey otherwise, the server on or not, with a spinner left of all the buttons (of the
  clock of the [history](28_history.md) too) while a call is answered;
- one click opens a **panel** above it that keeps one size and the same rows whatever happens (Start and Stop are in
  the same place): Start/Stop, the address (`http://127.0.0.1:<port>/mcp`, the port editable while stopped, 7457 at
  first), **Allow** (Read, the default; Edit) and **Always allow** (greyed out with Read), **Answers** (the most an
  answer holds: 4, 8, 16, 24, 64 or 200 KB, 24 at first, with about how many tokens that is), **Add to** buttons that
  copy what adds the server to Claude Code, Claude Desktop, VS Code, QuickAI (the same `mcpServers` entry as Claude
  Desktop's, for its MCP servers), Jinson (the same entry again, for its Settings, Extensions) or any other assistant
  (JSON) — the small ⓘ inside the last three opens a page instead of copying: QuickAI's site, Jinson's site,
  JsonQuery's own guide to its MCP server —, **Start it with JsonQuery**, who is connected, how many calls and the
  last five (a refused one in red), and **New token**;
- with Edit, a **question** over the main window before anything is deleted or replaced, written outside the
  workspace, or fetched from the web — Allow, Always allow (which ticks the panel's box), Don't allow, Escape — unless
  Always allow is ticked;
- the tools that only read work **out of sight**, on any document (the open one, the results, a file, a workspace item,
  JSON given, or `"last"`: what the assistant's last query or tool of the Tools made), and every answer is a page of
  at most the size the user set;
- what a model gives is taken **as it means it**: the JSON itself or its text where a document goes, a JSON file's full
  path, an argument by another name, `workspace_save` without a kind (the name's ending or the content says it), and a
  call that still cannot be done ends with a call of that tool that works;
- a value **too big for a page** -- a large document asked for whole: `read_value` with no pointer, `run_query` with
  `.`, `format_json`, the results the user sees, a workspace item, what a tool makes -- is given as a **snippet** of it
  (an array its first items, an object its small members whole and a share of the room for each big one, a long
  string its start; what is left out is `$omitted` or `$more` in its place, with its pointer), and the answer says so
  in its member **`snippet`**, in the same words in every tool: that the value is large and how large, the arrays in it
  with how many items each has and how many are given, and `next`, a call that reads on (`sample_snippet` for a
  workspace item's sample); `get_state`, `open_document` and `document_info` say of a document too big for a page that
  it is `large`, and the instructions of the handshake tell the model never to ask for all of one;
- the server listens on 127.0.0.1 only, answers only with its token, refuses web pages and other hosts, and keeps its
  port, token, access and start-with-app in `mcp.json` beside `settings.json`, mode 600;
- **`jsonquery-mcp`**, a program beside the app, is what Claude Desktop, QuickAI and Jinson start: it answers the handshake
  and the list of tools by itself and takes each call to the app, with the token of `mcp.json`;
- the build without the server (`_nomcp`) has no button and writes no `mcp.json` (TC-MCP-038).

## How the cases work

- **The build.** `run.sh` builds the app and `jsonquery-mcp` (`cargo build -p jsonquery_gui -p jsonquery-mcp`), and
  `run_parallel.sh` freezes the two together (the app looks for the program beside itself). Every case of the suite
  starts the app with its server; `home_files=` puts an `mcp.json` in the launch's settings folder first. The build
  without the server (`_nomcp`, `--no-default-features`) is built into `target/nomcp` too when the run takes
  `suites/mcp/` in, and frozen by `run_parallel.sh`: `Launch Jsonquery App  build=nomcp` starts it
  (`JQ_TEST_NOMCP_BINARY`) for TC-MCP-038; the rest of it is the app's own tests (`cargo test -p jsonquery_gui
  --no-default-features`). To run other cases on it, give its binary in `JQ_TEST_BINARY` and leave `suites/mcp/` out.
- **A port of its own.** `Launch Mcp App` gives every app an `mcp.json` with a port nothing listens on (`Free Port`), so
  that the lanes of a run, and the JsonQuery of whoever runs the suite, never meet on 7457. TC-MCP-004 starts without
  one, to see the defaults, and starts nothing.
- **An assistant.** `resources/mcp_client.py` talks to the server as an assistant does — `initialize`, `tools/list`,
  `tools/call` over HTTP with the token of `mcp.json` — and runs `jsonquery-mcp` as Claude Desktop does, one JSON-RPC
  message to a line on its stdin (`Bridge Exchange`, `Bridge Tool Call`). What the window shows is read as in the other
  suites; what the assistant was told is checked from its answer.
- **The panel's points are fixed** (`resources/mcp.resource`): it hangs from the status bar and keeps its size, which the
  app's layout test `the_plug_comes_last_in_the_status_bar_and_opens_the_mcp_panel` holds it to. The docked profile
  moves the main window's points by the row of tabs, which does not move the panel, so the suites are tagged
  `undocked-only`; TC-MCP-031 docks the app itself and reads the plug and the panel 29 pixels further left.
- **A snippet and its notice** (`mcp_large.robot`). The workspace of each app holds a crowd of 5000 people (about
  320 KB, more than a page of 24 KB) as a list and inside an object, the object's sample, a file too big for a page that
  is not JSON, and a list whose last item alone is too big. `Snippet Notice Should Be` checks what every notice says
  (`in`, "Large:", "holds a snippet of it, not all of it", "Do not ask for all of it"); `Follow Next` makes the call the
  notice's `next` names, as a model would, and the case checks that it reads on where the snippet stopped.
- **Its lines are read by OCR**, the weak ones too ("Not running", "No calls yet"): at this size they read well. A
  button under the pointer is lit and its label is not read, so the keywords take the pointer off Start and Stop
  before they read the title row. `workspace_list` is read as "workspace list". The sizes of the Answers row are read
  by their fill (the chosen one is the selection's blue), not by OCR, which reads "24 KB" as "24KB"; its "≈ 6,000
  tokens" comes back as "6 000" at times (`Tokens Should Say` takes both).
- **The rows above Answers moved up by one** when the row came (2026-11-12): the title, the address and Allow are 24
  pixels higher than before, and the panel is 332 high; the rows from "Add to" down did not move.
- **The question** is found by its buttons' fill (`Question Buttons`, `resources/mcp_client.py`): OCR does not read
  their small labels on the dimmed window. It is as tall as what it asks, so the buttons are looked for, not at a fixed
  point, and its text is read above them. A call that asks waits for the answer: it is made on a thread of its own
  (`Start Mcp Call`), answered, then waited for. A call that must ask nothing is made with `timeout=10`, which a
  question would outlast.

## Cases

`suites/mcp/mcp_panel.robot` (the 🔌 and the panel), `mcp_calls.robot` (an assistant's calls, seen in the window),
`mcp_bridge.robot` (`jsonquery-mcp`), `mcp_edit.robot` (what Edit changes of what is kept, and the questions),
`mcp_tools.robot` (the Tools as tools, out of sight, `"last"`, `document_info`, pages), `mcp_friendly.robot` (what a
model gives, taken as it means it), `mcp_large.robot` (a document too big for a page: the snippet, and the notice that
says so).

| ID | Title | Priority |
|---|---|---|
| TC-MCP-070 | jsonquery-mcp Answers The Handshake And Lists The Tools While The App Is Closed | P1 |
| TC-MCP-071 | A Call Before The Server Was Ever Set Up Says How To Set It Up | P1 |
| TC-MCP-072 | A Call While The App Is Closed Says That JsonQuery Is Not Running | P1 |
| TC-MCP-073 | A Call Through jsonquery-mcp Reaches The Running App, Which Shows It And Names The Assistant | P1 |
| TC-MCP-074 | jsonquery-mcp Follows A New Token And A New Port By Itself | P2 |
| TC-MCP-075 | jsonquery-mcp Says What It Is When Run By Hand | P3 |
| TC-MCP-076 | Through jsonquery-mcp An Answer Is Kept To The Size Of Page The User Set | P2 |
| TC-MCP-077 | A Call Through jsonquery-mcp Turns The Button Green | P2 |
| TC-MCP-040 | get_state Says What The Window Shows: The Document, The Query And Its Results | P1 |
| TC-MCP-041 | run_query Answers The Assistant And Changes Nothing In The Window | P1 |
| TC-MCP-042 | set_query Puts The Query In The Box And Runs It, And get_results Gives What The Window Shows | P1 |
| TC-MCP-043 | set_query In JSONPath Picks JSONPath In The Window | P2 |
| TC-MCP-044 | open_document Opens A File As The Source, And The Window Shows It | P1 |
| TC-MCP-045 | open_document With JSON Text Shows It As The Source | P2 |
| TC-MCP-046 | open_document Refuses A Web Address And A Relative Path, And The Window Keeps Its Document | P2 |
| TC-MCP-047 | reveal Opens The Source Tree Down To A Value | P1 |
| TC-MCP-048 | workspace_list Gives The Saved Queries, And workspace_open Opens One In The Query Box | P1 |
| TC-MCP-049 | workspace_open Never Loads A Web Address, And workspace_read Gives It | P1 |
| TC-MCP-050 | A Call That Shows Something Works While The Window Is Minimized | P1 |
| TC-MCP-051 | The User's Own Query Runs While The Assistant's Long Query Runs | P2 |
| TC-MCP-052 | search Finds A Value With Its Pointer | P2 |
| TC-MCP-053 | describe Gives The Shape Of The Document Without Its Data | P2 |
| TC-MCP-054 | query_help Gives The App's Lessons And Where Its jq Differs From jq | P3 |
| TC-MCP-055 | Read Refuses Every Call That Would Change The Window, And The Panel Lists Them In Red | P1 |
| TC-MCP-056 | A Long Answer Comes A Page At A Time | P3 |
| TC-MCP-080 | Deleting From The Workspace Is Asked First, And Don't Allow Keeps The Item | P1 |
| TC-MCP-081 | Allow Deletes It: A Folder With What Is In It | P1 |
| TC-MCP-082 | Escape Is Don't Allow | P2 |
| TC-MCP-083 | Always Allow In The Question Does It, Ticks The Panel's Box, And Nothing Is Asked After | P1 |
| TC-MCP-084 | With Always Allow Ticked Nothing Is Asked, And Unticking It Brings The Questions Back | P2 |
| TC-MCP-085 | A New Item Is Saved Without A Question, And Replacing One Is Asked First | P1 |
| TC-MCP-086 | Folders Are Made, And Items Moved And Renamed, Without A Question | P2 |
| TC-MCP-087 | A File Is Saved After The User Allows It, As Indented As Asked, And Replaced Only With replace | P1 |
| TC-MCP-088 | A Web Address Is Loaded As The Source Only When The User Allows It | P1 |
| TC-MCP-089 | A Page Of The Tools Is Shown With The Assistant's Values In Its Boxes, Run | P1 |
| TC-MCP-090 | With Read Nothing Is Written, Moved, Deleted, Fetched Or Shown, And Nothing Is Asked | P1 |
| TC-MCP-091 | While A Question Waits The Panel Says So | P2 |
| TC-MCP-110 | The Tools Take The JSON Itself, Or Its Text, As What They Work On | P1 |
| TC-MCP-111 | workspace_save Saves The JSON Itself, And Knows What An Item Is From Its Name Or What It Holds | P1 |
| TC-MCP-112 | Arguments By The Names A Model Gives Them Are Taken, And Arguments Sent As JSON Text | P1 |
| TC-MCP-113 | A Call That Cannot Be Done Says Why, And Ends With A Call Of That Tool That Works | P1 |
| TC-MCP-114 | Through jsonquery-mcp, As QuickAI Calls, The JSON Itself Is Taken Too | P2 |
| TC-MCP-115 | A JSON File's Full Path Is Read As The File, With Edit | P2 |
| TC-MCP-116 | A Large Array Asked For Whole Gives A Page, Says It Is A Snippet, And Says How To Read On | P1 |
| TC-MCP-117 | run_query "." Of A Large Document Gives It Cut Down, Kept As last To Read On | P1 |
| TC-MCP-118 | format_json Of A Large Document Gives A Snippet Of It Formatted, Which Is JSON | P1 |
| TC-MCP-119 | open_document And get_state Say A Document Is Large, And A Small One Is Not | P1 |
| TC-MCP-120 | With Answers Of 4 KB The Snippet And Its Notice Keep To The Page, And Are JSON | P1 |
| TC-MCP-121 | A Workspace Document Too Big For A Page Is A Snippet, Read On By Its Path | P2 |
| TC-MCP-122 | What Fits In A Page Is Given Whole, And Nothing Is Said | P2 |
| TC-MCP-123 | Through jsonquery-mcp, As QuickAI Calls, A Large Document Read Whole Says It Is A Snippet | P2 |
| TC-MCP-124 | The Results The User Sees, Too Big For A Page, Say So, And Are Read On In results | P1 |
| TC-MCP-125 | What A Tool Makes Too Big For A Page Is A Snippet Read On In last, And A Schema That Fits Is Whole | P1 |
| TC-MCP-126 | A Workspace Item And Its Sample, Both Too Big, Each Say So, And The Sample Is Read On By Its Own Path | P2 |
| TC-MCP-127 | A Workspace File Too Big For A Page That Is Not JSON Is Said To Be So, And The Call Goes Well | P2 |
| TC-MCP-128 | A Last Item Too Big For A Page Is Cut Down, And No Page Is Said To Follow It | P2 |
| TC-MCP-129 | The Handshake Tells The Assistant Not To Ask For All Of A Large Document, And How A Snippet Is Said | P2 |
| TC-MCP-001 | The MCP Button Is Beside The Settings Button At The Right Of The Status Bar | P1 |
| TC-MCP-002 | Hovering The Plug Says What It Is For And That A Click Sets It Up | P1 |
| TC-MCP-003 | A Click On The Plug Opens Its Panel And A Click Elsewhere Closes It | P1 |
| TC-MCP-004 | The Panel Of A First Start: Off, On Port 7457, Read, Answers Of 24 KB, And Nothing Written | P1 |
| TC-MCP-005 | Start Makes The Server Answer On Its Address And Writes mcp.json For Its Owner, The Button Still Grey | P1 |
| TC-MCP-006 | Stop Stops The Server, Greys The Button At Once And Says Not Running | P1 |
| TC-MCP-007 | Hovering The Plug While The Server Runs Gives Its Address | P2 |
| TC-MCP-008 | The Port Is Changed While The Server Is Stopped, Kept, And Listened On | P1 |
| TC-MCP-009 | What Is Not A Port Is Not Taken | P2 |
| TC-MCP-010 | A Port Another Program Holds Is Said In Red, And The Plug Stays Grey | P1 |
| TC-MCP-011 | Read, The Default, Lets The Assistant Look But Not Change What The Window Shows | P1 |
| TC-MCP-012 | Edit, Chosen While The Server Runs, Works From The Next Call And Is Kept | P1 |
| TC-MCP-013 | Going Back To Read Refuses The Next Call That Would Show | P2 |
| TC-MCP-014 | Claude Code's Button Copies The Command That Adds The Server, With Its Token | P1 |
| TC-MCP-015 | VS Code's And JSON's Buttons Copy Entries Of Type http With The Address And The Token | P1 |
| TC-MCP-016 | Claude Desktop's, QuickAI's And Jinson's Buttons Copy What Starts jsonquery-mcp, With No Token | P1 |
| TC-MCP-017 | What Claude Code's Command Holds Reaches The Server | P2 |
| TC-MCP-018 | Copied Is Said At The End Of The Last Row For A Few Seconds, And Nothing Moves | P2 |
| TC-MCP-019 | Without jsonquery-mcp Beside The App, Claude Desktop, QuickAI And Jinson Are Greyed Out And Say Why | P1 |
| TC-MCP-020 | Start It With JsonQuery Is Kept, And The Next Start Of The App Starts The Server | P1 |
| TC-MCP-021 | Without It, The Next Start Leaves The Server Off, Even If It Ran When The App Was Closed | P1 |
| TC-MCP-022 | The Panel Names The Assistant That Connected And Counts Its Calls | P1 |
| TC-MCP-023 | The Last Calls Are Listed Newest First, A Refused One In Red | P1 |
| TC-MCP-024 | Only The Last Five Calls Are Listed, All Of Them Counted | P3 |
| TC-MCP-025 | New Token: The Old One Is Refused, The New One Taken, And The Server Goes On | P1 |
| TC-MCP-026 | The Token Is Kept Between Starts Of The App | P2 |
| TC-MCP-027 | A Request Without The Token, From A Web Page Or For Another Host Is Refused | P1 |
| TC-MCP-028 | A Spinner Turns Left Of The Buttons While An Assistant's Call Runs, And Moves None Of Them | P2 |
| TC-MCP-029 | Closing The App Stops The Server | P2 |
| TC-MCP-030 | An mcp.json That Cannot Be Used Is Said In The Panel, And The Defaults Stand In | P2 |
| TC-MCP-031 | With The Tools Docked The Button Stays Beside The Settings Button, The Undock Button Left Of It | P2 |
| TC-MCP-032 | Answers: A Size Chosen Is Said In Tokens, Kept, And Used From The Next Call | P1 |
| TC-MCP-033 | Always Allow Is Greyed Out With Read, Is Ticked With Edit, And Is Kept | P1 |
| TC-MCP-034 | An Assistant's Call Turns The Button Green, Not The Server Or The Handshake | P1 |
| TC-MCP-035 | Hovering The Green Button Says That An Assistant Is Working With The App | P2 |
| TC-MCP-036 | A Minute After The Last Call The Button Is Grey Again, And The Next Call Turns It Green | P3 |
| TC-MCP-037 | QuickAI's Button Says Where Its Entry Goes And Where QuickAI Is | P2 |
| TC-MCP-038 | The Build Without MCP Has No MCP Button, And The Others Are Where They Always Are | P1 |
| TC-MCP-039 | Jinson's Button Says Where Its Entry Goes And Where Jinson Is | P2 |
| TC-MCP-130 | The Buttons Are In Two Rows, Jinson Between QuickAI And JSON, All In The Panel | P2 |
| TC-MCP-131 | Jinson, With The Program Its Entry Names, Reaches The App, Which Names It | P1 |
| TC-MCP-132 | Jinson's Entry Goes On Working After New Token And After The App Was Started Again | P2 |
| TC-MCP-133 | The ⓘ In QuickAI, Jinson And JSON Opens Its Page, And Copies Nothing | P1 |
| TC-MCP-134 | The Rest Of Those Buttons Copies, Up To The ⓘ, And Opens Nothing | P1 |
| TC-MCP-135 | The ⓘ Works In A Button That Is Greyed Out | P2 |
| TC-MCP-136 | Claude Code, Claude Desktop And VS Code Have No ⓘ: Their Right Ends Copy Too | P2 |
| TC-MCP-100 | format_json Gives The Document Formatted, And The Window Keeps What It Shows | P2 |
| TC-MCP-101 | diff_documents Gives The Differences By Pointer, And Its Patch, Kept As last, Turns The Left Into The Right | P1 |
| TC-MCP-102 | merge_documents Appends Or Merges Deep, And Keeps The Merge As last | P2 |
| TC-MCP-103 | validate_json Says What Is Wrong And Where, A Page At A Time | P1 |
| TC-MCP-104 | create_schema Describes The Document, And The Schema Kept As last Checks It | P2 |
| TC-MCP-105 | document_info Says What The Open Document Is, Without Its Data | P1 |
| TC-MCP-106 | A File Is Read Out Of Sight, And The Window Keeps Its Own Document | P1 |
| TC-MCP-107 | What run_query Gives Is Kept As last: Queried Again, And Saved Without Passing Through The Answer | P1 |
| TC-MCP-108 | With Answers Of 4 KB Every Long Answer Is A Page Of 4 KB At Most, And Its Pages Give All Of It | P1 |
| TC-MCP-109 | What A Model Reads Of The Tools Before It Does Anything Is Short | P3 |

## What these cases do not reach

What the answers say in detail — the shapes `describe` gives and the levels it drops to fit a page, every tool's
errors, the protocol versions and the 2026-07-28 probe, cancelling, a document kept on disk, batches, the 16 MB that
`run_query` keeps as `"last"` at most, the 10 seconds `document_info` counts for — is the Rust tests' (`crates/mcp`,
`crates/app/src/app/mcp/tests.rs`), and so are the panel's own layout and `mcp.json`'s rules. A question that is not
answered is taken back after two minutes (three seconds in the Rust tests, which check it); the window flashing in the
task bar when a question comes is the window manager's, and not looked at. The Python and TypeScript SDKs of MCP and a real
model (QuickAI's) were used against the real app by hand on 2026-11-11, not in this suite.

## What the runs found

Three faults of the app, all fixed (each with a Rust test that fails without the fix):

- **The panel named nobody for Claude Desktop or QuickAI.** `jsonquery-mcp` answered the handshake itself, so the app
  never learnt who was calling: the panel said "No assistant has connected yet" beside "1 call" (found writing
  TC-MCP-073). The program now hands the assistant's own handshake to the app before each call.
- **The port box took every port it passed through.** Typing 70000 left the port at 7000 (each keystroke that made a
  port was taken). It is taken whole now, when the box is left or Start is clicked (TC-MCP-009).
- **Stop was 3 pixels lower than Start.** The port's box is taller than the address that takes its place, and the panel
  grows upwards; the row keeps one height now (the calibration pictures, and the layout test, which compares the rows
  with the pointer off the 🔌: egui draws a hovered button a pixel bigger, and the panel hangs from it).

And in the cases themselves: Robot turns `NONE` into Python's `None` for an argument whose default is `None` (a request
"without the token" sent the token; `send_token=${False}` now); the app names `jsonquery-mcp` by its own path with the
links resolved (`std::env::current_exe`), so `Bridge Path` resolves them too; a failed case whose teardown did not close
its app left two apps on the display for the next case (the teardowns are the suite's own now).

The last runs (2026-11-11, the debug build, three lanes): 54 of 54 against the build of the phase that has them; against
the build that adds Full, 53 of 54 — TC-MCP-001, the first case of its lane, looked at the status bar before the first app on
a new display had drawn its icons (it passed 3 of 3 alone, and waits for the ⓘ now).

**2026-11-12, the second round** (Read and Edit with Always allow, the Answers row, the questions, the tools of
Edit, out of sight, `"last"`, `document_info`, pages): the cases found no fault of the app. Probing the window before
the round found one: a drop-down for the size of an answer closed the whole panel (egui keeps one popup open, and the
drop-down's list took the panel's place), so the Answers row is a row of sizes. In the cases themselves: OCR reads
"≈ 6,000 tokens" as "6 000" at times, `workspace_delete` as "workspace delete" or "workspace _delete", "It" as "lt"; a
click on the question's button closes the panel, as any click outside it does (TC-MCP-091 opens it again); a Robot
variable table does not take `\"` in an inline Python value (`&{WORKSPACE}` is a dictionary of plain items); and in
`Evaluate`, a module is not seen inside a generator (`__import__("json")`).

Twelve faults were planted in the app, one at a time (the box Always allow usable with Read; Always allow of the
question not kept; Escape not refusing; a size of page kept but not used until a restart; nothing asked; the tally
counting the top only; a file read as the open document; the page the user set not given to the tools; `run_query`
keeping nothing; the tokens said wrong; `show_in_tool` showing nothing; a new item asked about): each made its case fail,
for its own reason.

The runs of 2026-11-12 (the debug build, five lanes, one to a suite file): 79 of 79.

**2026-11-13: the server in every build, its button beside the ⚙, green while an assistant works, what a model gives.**
Twelve cases are new (TC-MCP-034 to 038, 077, 110 to 115) and ten changed (TC-MCP-001, 005, 006, 010, 016, 019, 020,
025, 028, 031). Found while they were written: the button's ink is 1083-1100 (the plug, then "AI"), docked the 🗗 is at
1059 and nothing at 1030; a handshake alone leaves the button grey (it is the call of a tool that is work); OCR reads the
I of "QuickAI's" as an l. Eighteen faults planted one at a time (green while the server runs; never grey again; QuickAI's
old line and old tooltip; the button drawn last again; documents always to the Source; Validate's and Patch's other box;
Diff always left; Merge given nothing; the button's and the menu's label; the chips following the page; inputs strict
again; `kind` needed again; no other names of arguments; no example after an error; a file's path taken as text): all
killed, after the button drawn last had got through TC-MCP-031 at first (it clicked the 🗗, which undocked the Tools and
let the plug's click work): the case now tells the two apart by an assistant's call before it clicks anything. Runs: the
91 cases of `suites/mcp/`, 91 of 91 on a clean build; the whole suite, see the matrix.