*** Settings ***
Documentation     The history pane as it is looked at: the clock in the status bar that shows and hides it, its header, its rows (what a
...               query, a file and a web address say, and the tag of each), the chips and the filter, the picked row in full at
...               its foot -- see docs/28_history.md. The rows are those of a history.json that the app is started with.
Resource          ../../resources/history.resource
Force Tags        history    pane
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Teardown     Close Jsonquery App

*** Variables ***
@{ONE_OF_EACH}            jq:.orders | length    pointer:/office/city    jsonpath:$.people[0]    jmespath:people[*].name
...                       file:/nowhere/budget.json    url:https://example.org/rates.json

*** Test Cases ***
TC-HIS-001 The Pane Is Not There Until The Clock Is Clicked, And A Second Click Puts It Away
    [Documentation]    A new user has the window as it always was, with a dim clock at the right of the status bar. The click shows the
    ...    pane (its title at the right of the window) and lights the clock; another hides it and dims the clock.
    [Tags]    p1
    Launch Jsonquery App
    History Should Not Be Shown
    Clock Should Be Dim
    Click Clock
    History Should Be Shown
    Clock Should Be Bright
    Click Clock
    History Should Not Be Shown
    Clock Should Be Dim

TC-HIS-002 The Clock Says What It Is For And What A Click Does
    [Documentation]    Hidden: `Click to show it at the right of the window.`; shown: `Click to hide it.`
    [Tags]    p2
    Launch Jsonquery App
    Move Mouse To    ${HS_CLOCK_X}    ${HS_CLOCK_Y}
    Wait Until Region Matches    @{HS_CLOCK_TIP}    History.*queries ?and ?tools ?you ?ran ?and ?the ?files ?you ?opened    timeout=6
    Wait Until Region Matches    @{HS_CLOCK_TIP}    show ?it ?at ?the ?right    timeout=4
    Click Clock
    Move Mouse To    ${HS_CLOCK_X}    ${HS_CLOCK_Y}
    Wait Until Region Matches    @{HS_CLOCK_TIP}    Click ?to ?hide ?it    timeout=6

TC-HIS-003 An Empty History Says What Will Be In It, And How Long It Is Kept
    [Tags]    p1
    Launch Jsonquery App    settings=${HS_OPEN}
    Look Away
    History Should Be Shown
    Wait Until Region Matches    @{HS_LINE}    Kept ?unt.?.?l ?the ?app ?closes    timeout=5
    History Should Show    queries and tools    listed here
    Foot Of History Should Show    Pick a row

TC-HIS-004 The Arrow In The Header Folds The Pane To A Strip, The Menu Hides It, And It Comes Back As It Was
    [Documentation]    As the workspace's: the strip's own arrow opens the pane again; the clock is bright while either is shown.
    [Tags]    p1
    Launch With History    jq:.alpha
    Click At    ${HS_HIDE_X}    ${HS_HEADER_Y}
    Look Away
    Strip Should Be Shown
    Clock Should Be Bright
    Click At    ${HS_STRIP_X}    ${HS_STRIP_Y}
    Look Away
    History Should Be Shown
    History Should Show    alpha
    Pick From History Menu    hide
    History Should Not Be Shown
    Click Clock
    History Should Show    alpha

TC-HIS-005 The Pane Is There Again The Next Time The App Is Started, And Not There If It Was Hidden
    [Documentation]    The settings say so (`history.pane`); the queries are not kept by that.
    [Tags]    p1
    Launch Jsonquery App
    Click Clock
    History Should Be Shown
    Start Again
    History Should Be Shown
    Settings Value Should Be    history.pane    open
    Click Clock
    History Should Not Be Shown
    Start Again
    History Should Not Be Shown
    Clock Should Be Dim

TC-HIS-006 Each Sort Of Row Has Its Text And Its Tag
    [Documentation]    A query says its text and the language's tag (jq, PT, JP, JM); a file its name and `json`; a web address itself and `url`.
    [Tags]    p1
    Launch With History    @{ONE_OF_EACH}
    Entry Should Read    0    orders.*length
    Entry Should Have Tag    0    jq
    Entry Should Read    1    office/city
    Entry Should Have Tag    1    PT
    Entry Should Read    2    people.0
    Entry Should Have Tag    2    JP
    Entry Should Read    3    people.*name
    Entry Should Have Tag    3    JM
    Entry Should Read    4    budget.?json
    Entry Should Have Tag    4    json
    Entry Should Read    5    example.org/rates
    Entry Should Have Tag    5    url

TC-HIS-007 The Second Line Says What A Query Ran On, Where A File Is And How Long Ago It Was
    [Tags]    p1
    ${dir}=    Make Temp Directory
    Create File    ${dir}/budget.json    {}
    ${text}=    History Json    jq:.a    file:${dir}/budget.json    url:https://example.org/r.json    minutes=7    on=orders.json
    ${files}=    Create Dictionary    history.json=${text}
    Launch Jsonquery App    settings=${HS_KEPT}    home_files=${files}
    Entry Should Read    0    a    orders.json.*7 ?min ?ago
    Entry Should Read    1    budget    [/~].*14 ?min ?ago
    Entry Should Read    2    example    Web ?address.*21 ?min ?ago

TC-HIS-008 The Time Is Told In Minutes, Hours And Days
    [Tags]    p2
    ${files}=    Create Dictionary    history.json=${{ __import__('json').dumps({"version": 1, "entries": [{"query": q, "engine": "jq", "at": int(__import__('time').time() * 1000) - ago * 60000 - 5000} for q, ago in ((".alpha", 0), (".bravo", 59), (".charlie", 60), (".delta", 1439), (".echo", 1440), (".foxtrot", 2880), (".golf", 144000))]}) }}
    Launch Jsonquery App    settings=${HS_KEPT}    home_files=${files}
    Entry Should Read    0    alpha    just ?now
    Entry Should Read    1    bravo    59 ?min
    Entry Should Read    2    charlie    [1lI] ?h ?ago
    Entry Should Read    3    delta    23 ?h ?ago
    Entry Should Read    4    echo    [1lI] ?day ?ago
    Entry Should Read    5    foxtrot    2 ?days ?ago
    Entry Should Read    6    golf    100 ?days ?ago

TC-HIS-009 A File That Is Not There Any More Says So
    [Documentation]    `Not found` is where the folder would be; the file beside it that is there has its folder.
    [Tags]    p1
    ${dir}=    Make Temp Directory
    Create File    ${dir}/here.json    {}
    Launch With History    file:${dir}/here.json    file:${dir}/moved.json
    Entry Should Read    1    moved    Not ?found
    Entry Should Read    0    here    [/~]

TC-HIS-010 The Rows Are In The Order Of When, The Newest First, Whatever The Order In The File
    [Tags]    p2
    ${files}=    Create Dictionary    history.json={"version": 1, "entries": [{"query": ".oldest", "engine": "jq", "at": 1000}, {"query": ".newest", "engine": "jq", "at": 1800000000000}, {"query": ".middle", "engine": "jq", "at": 1700000000000}]}
    Launch Jsonquery App    settings=${HS_KEPT}    home_files=${files}
    Entry Should Read    0    newest
    Entry Should Read    1    middle
    Entry Should Read    2    oldest

TC-HIS-011 The Chips Leave The Queries, Or The Files And Addresses, Or All
    [Tags]    p1
    Launch With History    jq:.alpha    file:/nowhere/budget.json    jq:.bravo    url:https://example.org/rates.json
    Click History Chip    queries
    History Should Show    alpha    bravo
    History Should Not Show    budget    rates
    Click History Chip    files
    History Should Show    budget    rates
    History Should Not Show    alpha    bravo
    Click History Chip    all
    History Should Show    alpha    budget    bravo    rates

TC-HIS-012 The Filter Leaves What Has Its Text, Small Or Capital Letters, As It Is Typed
    [Tags]    p1
    Launch With History    jq:.alpha    file:/nowhere/budget.json    jq:.bravo    url:https://example.org/rates.json
    Type In History Filter    BUDG
    History Should Show    budget
    History Should Not Show    alpha    bravo    rates
    Type In History Filter    ${EMPTY}
    History Should Show    alpha    budget    bravo    rates
    Close Jsonquery App
    Launch With History    jq:.alpha    jq:.Warehouse
    Type In History Filter    wareh
    Entry Should Read    0    arehouse
    History Should Not Show    alpha

TC-HIS-013 The Filter Looks In The Folder Of A File, In A Whole Query And In What It Ran On
    [Documentation]    None of these is in the title of its row: the folder of a file, what a query ran on.
    [Tags]    p2
    ${files}=    Create Dictionary    history.json={"version": 1, "entries": [{"query": ".alpha", "engine": "jq", "at": 1800000000000, "on": "warehouse.json"}, {"file": "/nowhere/ledgers/budget.json", "at": 1700000000000}, {"query": ".bravo", "engine": "jq", "at": 1600000000000}]}
    Launch Jsonquery App    settings=${HS_KEPT}    home_files=${files}
    Type In History Filter    ledger
    Entry Should Read    0    budget
    History Should Not Show    alpha    bravo
    Type In History Filter    wareh
    Entry Should Read    0    alpha
    History Should Not Show    budget    bravo

TC-HIS-014 The Filter And A Chip Work Together, And Nothing Left Is Said
    [Tags]    p2
    Launch With History    jq:.budget    file:/nowhere/budget.json
    Type In History Filter    budget
    Click History Chip    files
    Entry Should Read    0    budget.?json
    Entry Should Have Tag    0    json
    Click History Chip    queries
    Entry Should Have Tag    0    jq
    Type In History Filter    zebra
    History Should Show    Nothing in the history matches
    Type In History Filter    ${EMPTY}
    History Should Not Show    Nothing in
    Entry Should Have Tag    0    jq

TC-HIS-015 A Click Picks A Row And Shows It In Full, And Another Row Takes Its Place
    [Documentation]    The row is filled with the colour of a selection; the text, which the row cuts off, is whole at the foot with the
    ...    buttons: Open, Run and Save… for a query.
    [Tags]    p1
    Launch With History    jq:.warehouse.shelves[] | select(.count > 100) | .lastword    jq:.bravo
    Entry Should Not Be Picked    0
    Click Entry    0
    Entry Should Be Picked    0
    Foot Of History Should Show    lastword    Open    Run    Save
    History Should Not Show    lastword
    Click Entry    1
    Entry Should Be Picked    1
    Entry Should Not Be Picked    0
    Foot Of History Should Show    bravo
    Foot Of History Should Not Show    lastword

TC-HIS-016 A Picked File Or Address Has Its Whole Path At The Foot And One Button
    [Tags]    p2
    Launch With History    file:/nowhere/very/deep/folder/budget.json    url:https://example.org/rates.json
    Click Entry    0
    Foot Of History Should Show    deep    Open as Source
    Foot Of History Should Not Show    Run    Save
    Click Entry    1
    Foot Of History Should Show    rates.json    Load from the web
    Foot Of History Should Not Show    Run    Save

TC-HIS-017 A Query Of Many Lines Is One Line In The List And As It Was Written At The Foot
    [Tags]    p2
    Launch With History    jq:.first\n| .second\n| .third    jq:.bravo
    Entry Should Read    0    first.*second.*third
    Entry Should Read    1    bravo
    Click Entry    0
    ${x1}    ${y1}=    Find Text In Region    @{HS_DETAILS}    first
    ${x2}    ${y2}=    Find Text In Region    @{HS_DETAILS}    third
    Should Be True    ${y2} > ${y1} + 15    msg=The query is on one line at the foot: ${y1}, ${y2}

TC-HIS-018 A Very Long Query Scrolls At The Foot And Leaves The List And The Buttons Their Room
    [Tags]    p2
    ${long}=    Evaluate    "jq:" + " | ".join(f".step{i}" for i in range(400))
    Launch With History    ${long}    jq:.bravo
    Entry Should Read    1    bravo
    Click Entry    0
    Foot Of History Should Show    step3    Open    Run
    Entry Should Read    1    bravo

TC-HIS-019 A Long History Scrolls: The Oldest Row Is Reached With The Wheel And The Foot Stays
    [Tags]    p1
    ${items}=    Evaluate    [f"jq:.number{i:03}" for i in range(60)]
    Launch With History    @{items}
    History Should Show    umber000
    History Should Not Show    umber059
    Scroll At    ${HS_ROW_X}    300    -60
    # (The last row is at the very end of the list, under the region of `History Should Show`.)
    Without Layout Shift    Wait Until Region Contains Text    948    712    215    24    umber059    timeout=6
    History Should Not Show    umber000
    Foot Of History Should Show    Pick a row

TC-HIS-020 The Pane Is Made Wider By Its Left Edge, Which Is Kept, And Is Never Narrower Than Its Header
    [Tags]    p1
    Launch With History    jq:.alpha
    Mouse Down At    ${HS_LEFT}    400
    Move Mouse Slowly To    844    400
    Mouse Up
    Look Away
    Wait Until Keyword Succeeds    5x    0.5s    Region Should Contain Text    848    6    130    22    History
    Start Again
    Wait Until Keyword Succeeds    5x    0.5s    Region Should Contain Text    848    6    130    22    History
    ${width}=    Settings Value    history.width
    Should Be True    350 <= ${width} <= 362    msg=The width that is kept is ${width}
    Mouse Down At    ${{ 1200 - int($width) }}    400
    Move Mouse Slowly To    1190    400
    Mouse Up
    Look Away
    # (208 wide, the least there is: from x 992.)
    Wait Until Keyword Succeeds    5x    0.5s    Region Should Contain Text    996    6    120    22    History

TC-HIS-021 The Pane Is Readable In The Light Theme
    [Tags]    p2
    Launch With History    @{ONE_OF_EACH}    settings={"theme": "light", "history": {"pane": "open", "keep": true}}
    Entry Should Read    0    orders.*length
    Entry Should Read    4    budget.?json    Not ?found
    ${color}=    Get Pixel Color    951    600
    Should Be True    min($color) > 200    msg=The list is not light: ${color}
    Click Entry    0
    Foot Of History Should Show    orders    Open

TC-HIS-022 Names And Queries In Other Scripts, And A Query Of Braces And Quotes, Are Shown And Do No Harm
    [Tags]    p2
    Launch With History    jq:.["ключ"] | "日本語 \\(.x)"    file:/nowhere/größe.json    jq:{"a": [1, 2, {"b": "%s %d {0}"}]}    jq:.plain
    Entry Should Read    1    e.json
    Entry Should Read    3    plain
    Click Entry    0
    Click At Foot    ${HS_OPEN_X}
    Box Should Hold    .["ключ"] | "日本語 \\(.x)"
