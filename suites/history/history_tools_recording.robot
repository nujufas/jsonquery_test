*** Settings ***
Documentation     What a run of a tool leaves in the history -- see docs/28_history.md: for each of the six its options and what was in
...               its boxes, a file by its path and text as it was typed, once however often it runs; and what leaves nothing. The
...               entries are compared exactly, in history.json (resources/history_file.py, `Tool Run`). The cases are the same
...               with the Tools in their window and docked (resources/history_tools.resource).
Resource          ../../resources/history_tools.resource
Resource          ../../resources/mcp.resource
Force Tags        history    history-tools
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Teardown     Close Jsonquery App

*** Variables ***
${HIDDEN_KEPT}      {"history": {"keep": true}}
# A merge that goes on for minutes and can be stopped: it has a result now and then.
${SLOW_FILTER}      range(900000000) | select(. % 100000 == 7)

*** Test Cases ***
TC-HIS-170 Format Leaves The Text And How It Was To Be Written
    [Documentation]    Each way of writing it is a run of its own: 2 spaces, 4, a tab, minified, sorted, ASCII only.
    [Tags]    p1
    Launch Jsonquery App    settings=${HS_KEPT}
    Use Tool    format
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    {"zeta": 1, "ähre": [2, 3]}
    Run The Page    format
    ${two}=    Tool Run    format    text:{"zeta": 1, "ähre": [2, 3]}
    History File Should Hold    ${two}
    Pick Indent    4 spaces
    Run The Page    format
    ${four}=    Tool Run    format    text:{"zeta": 1, "ähre": [2, 3]}    indent=${4}
    Pick Indent    Tab
    Run The Page    format
    ${tab}=    Tool Run    format    text:{"zeta": 1, "ähre": [2, 3]}    indent=tab
    Pick Indent    Minified
    Click At    ${SORT_KEYS_X}    ${COMMAND_Y}
    Run The Page    format
    ${sorted}=    Tool Run    format    text:{"zeta": 1, "ähre": [2, 3]}    indent=minified    sort_keys=${True}
    Click At    ${ASCII_ONLY_X}    ${COMMAND_Y}
    Run The Page    format
    ${ascii}=    Tool Run    format    text:{"zeta": 1, "ähre": [2, 3]}    indent=minified    sort_keys=${True}    ascii_only=${True}
    History File Should Hold    ${ascii}    ${sorted}    ${tab}    ${four}    ${two}

TC-HIS-171 Diff Leaves Its Two Documents, The Left One First
    [Tags]    p1
    Launch Jsonquery App    settings=${HS_KEPT}
    Use Tool    diff
    Put In Page Box    ${HT_BOX_X}    ${DIFF_BOX_Y}    {"side": "left"}
    Put In Page Box    ${HT_RIGHT_X}    ${DIFF_BOX_Y}    {"side": "right"}
    Run The Page    diff
    ${run}=    Tool Run    diff    text:{"side": "left"}    text:{"side": "right"}
    History File Should Hold    ${run}

TC-HIS-172 Patch Leaves The Document, The Patch And Which Kind It Is
    [Tags]    p1
    Launch Jsonquery App    settings=${HS_KEPT}
    Use Tool    patch
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    {"a": 1}
    Put In Page Box    ${HT_BOX_X}    ${HT_SECOND_Y}    [{"op": "add", "path": "/b", "value": 2}]
    Run The Page    patch
    ${operations}=    Tool Run    patch    text:{"a": 1}    text:[{"op": "add", "path": "/b", "value": 2}]
    History File Should Hold    ${operations}
    Click At    ${KIND_X}    ${COMMAND_Y}
    Sleep    0.4s
    Click At    ${KIND_ITEM_X}    ${KIND_ITEM_Y}[merge]
    Sleep    0.4s
    Put In Page Box    ${HT_BOX_X}    ${HT_SECOND_Y}    {"a": null}
    Run The Page    patch
    ${merge}=    Tool Run    patch    text:{"a": 1}    text:{"a": null}    merge_patch=${True}
    History File Should Hold    ${merge}    ${operations}

TC-HIS-173 Validate Leaves The Document, The Schema And Whether Formats Are Checked, Valid Or Not
    [Documentation]    A document with problems was validated: that is a run as any other.
    [Tags]    p1
    Launch Jsonquery App    settings=${HS_KEPT}
    Use Tool    validate
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    {"when": "not a date"}
    Put In Page Box    ${HT_BOX_X}    ${HT_SECOND_Y}    {"properties": {"when": {"type": "string", "format": "date"}}}
    Press Main Button
    Page Status Should Match    1 ?problem
    ${checked}=    Tool Run    validate    text:{"when": "not a date"}    text:{"properties": {"when": {"type": "string", "format": "date"}}}
    History File Should Hold    ${checked}
    Click At    ${CHECK_FORMATS_X}    ${COMMAND_Y}
    Press Main Button
    Page Status Should Match    Valid
    ${unchecked}=    Tool Run    validate    text:{"when": "not a date"}    text:{"properties": {"when": {"type": "string", "format": "date"}}}
    ...    check_formats=${False}
    History File Should Hold    ${unchecked}    ${checked}

TC-HIS-174 Create Schema Leaves The Document, The Draft And Its Five Ticks
    [Tags]    p1
    Launch Jsonquery App    settings=${HS_KEPT}
    Use Tool    create
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    {"id": 7}
    Run The Page    create
    ${plain}=    Tool Run    create    text:{"id": 7}
    History File Should Hold    ${plain}
    Click At    ${DRAFT_X}    ${COMMAND_Y}
    Sleep    0.4s
    Click At    ${DRAFT_ITEM_X}    ${DRAFT_ITEM_Y}[6]
    Sleep    0.4s
    FOR    ${option}    IN    patterns    required    closed    enums    bounds
        Click At    ${OPTION_X}[${option}]    ${COMMAND_Y}
        Sleep    0.2s
    END
    Run The Page    create
    ${other}=    Tool Run    create    text:{"id": 7}    draft=Draft 6    patterns=${False}    required=${False}    closed=${True}
    ...    enums=${True}    bounds=${True}
    History File Should Hold    ${other}    ${plain}

TC-HIS-175 Merge Leaves Its Files In Their Order And Its Filter
    [Documentation]    A ready-made filter and one that is typed; the files that were dropped, by their paths.
    [Tags]    p1
    ${dir}=    Make Files    two=[3]    one=[1, 2]
    Launch Jsonquery App    settings=${HS_KEPT}
    Drop Files On Window    400    400    ${dir}/two.json    ${dir}/one.json
    Page Should Be In Front    merge
    Run The Page    merge
    ${appended}=    Tool Run    merge    file:${dir}/two.json    file:${dir}/one.json
    History File Should Hold    ${appended}
    Click At    ${MERGE_AS_X}    ${COMMAND_Y}
    Sleep    0.4s
    Click At    ${MERGE_ITEM_X}    ${MERGE_ITEM_Y}[unique]
    Sleep    0.4s
    Run The Page    merge
    ${unique}=    Tool Run    merge    file:${dir}/two.json    file:${dir}/one.json    filter=add | unique
    Put In Page Box    ${FILTER_BOX_X}    ${FILTER_BOX_Y}    .[1] + .[0]
    Run The Page    merge
    ${typed}=    Tool Run    merge    file:${dir}/two.json    file:${dir}/one.json    filter=.[1] + .[0]
    History File Should Hold    ${typed}    ${unique}    ${appended}

TC-HIS-176 What The Command Line Runs Is Remembered, Its Files By Their Whole Paths
    [Tags]    p1
    ${dir}=    Make Files    old={"a": 1}    new={"a": 2}    rules={"type": "object"}    fix=[]
    ${diff}=    Tool Run    diff    file:${dir}/old.json    file:${dir}/new.json
    ${validate}=    Tool Run    validate    file:${dir}/old.json    file:${dir}/rules.json
    ${patch}=    Tool Run    patch    file:${dir}/old.json    file:${dir}/fix.json
    ${format}=    Tool Run    format    file:${dir}/old.json
    ${create}=    Tool Run    create    file:${dir}/old.json
    ${merge}=    Tool Run    merge    file:${dir}/old.json    file:${dir}/new.json    file:${dir}/rules.json
    Launch From Folder    ${dir}    ${diff}    --diff    old.json    new.json
    Launch From Folder    ${dir}    ${validate}    --validate    old.json    rules.json
    Launch From Folder    ${dir}    ${patch}    --patch    old.json    fix.json
    Launch From Folder    ${dir}    ${format}    --format    old.json
    Launch From Folder    ${dir}    ${create}    --create-schema    old.json
    Launch From Folder    ${dir}    ${merge}    --merge    old.json    new.json    rules.json

TC-HIS-177 A File That Was Typed Over In Its Box Is Remembered As The Text It Was Made To Be
    [Documentation]    The path would bring back what was not run.
    [Tags]    p1
    ${dir}=    Make Files    doc={"a": 1}
    ${args}=    Create List    --format    ${dir}/doc.json
    Launch Jsonquery App    settings=${HS_KEPT}    args=${args}
    ${file}=    Tool Run    format    file:${dir}/doc.json
    History File Should Hold    ${file}
    Use Page
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    {"a": "typed"}
    Run The Page    format
    ${typed}=    Tool Run    format    text:{"a": "typed"}
    History File Should Hold    ${typed}    ${file}

TC-HIS-178 The Open Document Is Remembered As Its File, In Every Box That Takes It
    [Documentation]    `Open document` over each box; in Validate as the schema.
    [Tags]    p1
    ${file}=    Launch On File
    Use Tool    format
    Press Open Document
    Run The Page    format
    ${format}=    Tool Run    format    file:${file}
    History File Should Hold    ${format}    file:${file}
    Use Tool    validate
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    3
    Press Open Document    second
    Press Main Button
    # (A list is no schema: this did not run.)
    History File Should Go On Holding    ${format}    file:${file}
    Use Tool    patch
    Press Open Document
    Put In Page Box    ${HT_BOX_X}    ${HT_SECOND_Y}    []
    Run The Page    patch
    ${patch}=    Tool Run    patch    file:${file}    text:[]
    History File Should Hold    ${patch}    ${format}    file:${file}

TC-HIS-179 An Open Document That Is No File Is Remembered As Its Text
    [Documentation]    Pasted JSON has no path to be read from again.
    [Tags]    p1
    Launch Jsonquery App    settings=${HS_KEPT}
    Paste In Source    {"pasted":[1,{"b":2}]}
    Use Tool    format
    Press Open Document
    Run The Page    format
    ${text}=    Evaluate    json.dumps({"pasted": [1, {"b": 2}]}, indent=2)    modules=json
    ${run}=    Tool Run    format    text:${text}
    History File Should Hold    ${run}

TC-HIS-180 An Open Document Of Over 1 MB That Is No File Leaves Its Name And Not Its Text
    [Tags]    p2
    Launch Jsonquery App    settings=${HS_KEPT}
    ${big}=    Evaluate    json.dumps(["x" * 100] * 12000)    modules=json
    Paste In Source    ${big}
    Use Tool    format
    Press Open Document
    Run The Page    format
    ${entry}=    History File Entry
    Should Be Equal    ${entry}[tool]    format
    Should Be Equal    ${{ list($entry['inputs'][0]) }}    ${{ ['gone'] }}
    History File Should Be At Most    1000

TC-HIS-181 The Same Run Again Is One Entry, Which Goes To The Top
    [Tags]    p1
    ${dir}=    Make Files    a={"a": 1}
    ${again}=    Tool Run    format    text:{"again": 1}
    ${other}=    Tool Run    create    file:${dir}/a.json
    Launch With Runs    ${other}    jq:.alpha    ${again}
    Use Tool    format
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    {"again": 1}
    Run The Page    format
    History File Should Hold    ${again}    ${other}    jq:.alpha
    Press Main Button
    History File Should Go On Holding    ${again}    ${other}    jq:.alpha

TC-HIS-182 A Run That Could Not Be Made Is Not Remembered, In Any Tool
    [Documentation]    A document with a mistake, a filter that cannot be read, a patch whose test fails, a schema that is none.
    [Tags]    p1
    ${dir}=    Make Files    a={"a": 1}    b=[2]
    Launch With Runs    jq:.alpha
    Use Tool    format
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    {"a": 1,, }
    Press Main Button
    Use Tool    diff
    Put In Page Box    ${HT_BOX_X}    ${DIFF_BOX_Y}    {"a": 1}
    Put In Page Box    ${HT_RIGHT_X}    ${DIFF_BOX_Y}    {"a":
    Press Main Button
    Use Tool    patch
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    {"a": 1}
    Put In Page Box    ${HT_BOX_X}    ${HT_SECOND_Y}    [{"op": "test", "path": "/a", "value": 2}]
    Press Main Button
    Use Tool    validate
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    {"a": 1}
    Put In Page Box    ${HT_BOX_X}    ${HT_SECOND_Y}    {"type": "no such type"}
    Press Main Button
    Use Tool    create
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    [1, 2
    Press Main Button
    History File Should Go On Holding    jq:.alpha
    Close Jsonquery App
    ${args}=    Create List    --merge    ${dir}/a.json    ${dir}/b.json
    # (An object and a list cannot be added.)
    Launch Jsonquery App    settings=${HS_KEPT}    args=${args}
    Page Should Be In Front    merge
    History File Should Not Be There

TC-HIS-183 A Run That Is Cancelled Is Remembered, To Be Made Again Or Mended
    [Tags]    p2
    ${dir}=    Make Files    a=[1]    b=[2]
    Launch Jsonquery App    settings=${HS_KEPT}
    Drop Files On Window    400    400    ${dir}/a.json    ${dir}/b.json
    Page Should Be In Front    merge
    Put In Page Box    ${FILTER_BOX_X}    ${FILTER_BOX_Y}    ${SLOW_FILTER}
    Press Main Button
    Wait Until Region Contains Text    0    23    150    22    Cancel    timeout=5
    History File Should Not Be There
    Click Text In Region    0    23    150    22    Cancel
    ${run}=    Tool Run    merge    file:${dir}/a.json    file:${dir}/b.json    filter=${SLOW_FILTER}
    History File Should Hold    ${run}

TC-HIS-184 A Difference That Is Moved Is A Step Of A Comparison And Not Another Run, And Compare Afterwards Is One
    [Tags]    p1
    # (Two are moved: the second from a document that the first has changed.)
    ${dir}=    Make Files    old={"a": 1, "b": 5, "c": 1}    new={"a": 2, "b": 5, "c": 2}
    ${args}=    Create List    --diff    ${dir}/old.json    ${dir}/new.json
    Launch Jsonquery App    settings=${HS_KEPT}    args=${args}
    ${files}=    Tool Run    diff    file:${dir}/old.json    file:${dir}/new.json
    History File Should Hold    ${files}
    Use Page
    Page Status Should Match    2 ?changed
    ${arrow}=    Pinned    arrow
    ${row}=    Sbs Row Y    1
    Click At    ${arrow}    ${row}
    Look Away On Page
    Page Status Should Match    1 ?changed
    ${row}=    Sbs Row Y    3
    Click At    ${arrow}    ${row}
    Look Away On Page
    Page Status Should Match    [Nn]o ?diff|[Ii]dentical|[Ss]ame
    History File Should Go On Holding    ${files}
    Press Main Button
    Wait Until Keyword Succeeds    8x    0.5s    Newest Entry Should Have Inputs    text    file
    History File Count Should Be    0    0    tools=2

TC-HIS-185 Swap And Compare Is Another Run, The Other Way Round
    [Tags]    p2
    ${dir}=    Make Files    old={"a": 1}    new={"a": 2}
    ${args}=    Create List    --diff    ${dir}/old.json    ${dir}/new.json
    Launch Jsonquery App    settings=${HS_KEPT}    args=${args}
    ${files}=    Tool Run    diff    file:${dir}/old.json    file:${dir}/new.json
    History File Should Hold    ${files}
    Use Page
    Click At    ${SWAP_X}    ${COMMAND_Y}
    Sleep    0.4s
    Run The Page    diff
    ${swapped}=    Tool Run    diff    file:${dir}/new.json    file:${dir}/old.json
    History File Should Hold    ${swapped}    ${files}

TC-HIS-186 A Schema That Was Created And Is Used In Validate Is Remembered As A Validation, With Its Text
    [Tags]    p1
    ${dir}=    Make Files    doc={"id": 7}
    ${args}=    Create List    --create-schema    ${dir}/doc.json
    Launch Jsonquery App    settings=${HS_KEPT}    args=${args}
    ${create}=    Tool Run    create    file:${dir}/doc.json
    History File Should Hold    ${create}
    Use Page
    ${x}=    Pinned    use_in_validate
    Click At    ${x}    ${HEADER_Y}
    Page Should Be In Front    validate
    Press Main Button
    Page Status Should Match    Valid
    Wait Until Keyword Succeeds    8x    0.5s    Newest Entry Should Be Of    validate
    ${entry}=    History File Entry
    Should Be Equal    ${entry}[inputs][0]    ${{ {'file': $dir + '/doc.json'} }}
    ${schema}=    Evaluate    json.loads($entry["inputs"][1]["text"])    modules=json
    Should Be Equal    ${schema}[properties]    ${{ {'id': {'type': 'integer'}} }}

TC-HIS-187 A Tool That Runs While The Pane Is Hidden Is Remembered And Listed When The Pane Is Shown
    [Tags]    p1
    Launch Jsonquery App    settings=${HIDDEN_KEPT}
    Use Tool    format    button_x=${TOOLS_X}
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    {"hidden": 1}
    Run The Page    format
    ${run}=    Tool Run    format    text:{"hidden": 1}
    History File Should Hold    ${run}
    IF    $HT_PLACE == 'docked'    Show Docked Tab    json    ELSE    Switch To Main Window
    Click Clock
    Tool Row Should Read    0    format    hidden    2 ?spaces

TC-HIS-188 With Nothing Kept A Run Is In The List Until The App Closes, And In No File
    [Tags]    p1
    Launch Jsonquery App    settings=${HS_OPEN}
    Use Tool    format
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    {"passing": 1}
    Run The Page    format
    Use Pane
    Tool Row Should Read    0    format    passing
    History File Should Not Be There
    Start Again
    History Should Show    listed here

TC-HIS-189 A Text Is Remembered To The Letter: Its Lines, Its Spaces And Other Scripts
    [Tags]    p1
    Launch Jsonquery App    settings=${HS_KEPT}
    ${text}=    Evaluate    '{\\n\\t"имя"\\x20:\\x20\\x20"Åsa \\\\"quoted\\\\" \\\\\\\\ 名前 🦔",\\n\\n\\x20\\x20"n": 1e3 }\\n'
    Use Tool    format
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    ${text}
    Run The Page    format
    ${entry}=    History File Entry
    Should Be Equal    ${entry}[inputs][0][text]    ${text}

TC-HIS-190 What An Assistant Shows On A Tool's Page Is Remembered, And What It Works Out For Itself Is Not
    [Tags]    p1
    Launch Mcp App Serving    settings=${HS_KEPT}
    Mcp Tool Should Succeed    format_json    {"input": {"json": {"quiet": 1}}}
    Sleep    1s
    History File Should Not Be There
    Mcp Tool Should Succeed    show_in_tool    {"tool": "format", "inputs": [{"json": {"shown": 1}}], "options": {"indent": "4"}}
    ${entry}=    History File Entry
    Should Be Equal    ${entry}[tool]    format
    Should Be Equal    ${entry}[options][indent]    ${4}
    ${shown}=    Evaluate    json.loads($entry["inputs"][0]["text"])    modules=json
    Should Be Equal    ${shown}    ${{ {'shown': 1} }}

TC-HIS-191 A Tool Is Not Among What Ctrl+Up Goes Through
    [Tags]    p2
    ${run}=    Tool Run    format    text:{"a": 1}
    Launch With History    ${run}    jq:.first    ${run.replace('"a"', '"b"')}    jq:.second
    Click At    ${HS_QUERY_X}    ${HS_QUERY_Y}
    Step    up
    Box Should Hold    .first
    Step    up
    Box Should Hold    .second

*** Keywords ***
Launch From Folder
    [Documentation]    The app started in `dir` with this command line leaves exactly this run.
    [Arguments]    ${dir}    ${run}    @{line}
    Launch Jsonquery App    settings=${HS_KEPT}    args=${line}    cwd=${dir}
    History File Should Hold    ${run}
    Close Jsonquery App

Paste In Source
    [Arguments]    ${text}
    Set Clipboard    ${text}
    Click At    200    400
    Sleep    0.2s
    Press Keys    ctrl    v
    Wait Until Region Matches    @{HS_STATUS}    [Pp]arsed    timeout=10

Newest Entry Should Be Of
    [Arguments]    ${tool}
    ${entry}=    History File Entry
    Should Be Equal    ${entry}[tool]    ${tool}

Newest Entry Should Have Inputs
    [Documentation]    What each box of the newest run is remembered as: `file`, `text` or `gone`.
    [Arguments]    @{sorts}
    ${entry}=    History File Entry
    Should Be Equal    ${{ [list(i)[0] for i in $entry['inputs']] }}    ${sorts}
