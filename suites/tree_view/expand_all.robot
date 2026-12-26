*** Settings ***
Documentation     Expand All, in the right-click menu of a row of a tree -- see
...               docs/05_tree_view.md ("Expand All").
...
...               Two things are read off the screen. The *values*, which are words in
...               colour (OCR reads those; the keys and the counts are a dim grey it
...               does not read well), say what is open. The *number of rows* says that
...               nothing else is: a tree has no gaps, so `Tree Should Have Rows` looks for
...               something drawn at the last row and nothing at the one after it.
...               A row is right-clicked at its empty right half, so that the menu opens over
...               nothing that could be read with it.
Resource          ../../resources/keywords.resource
Library           OperatingSystem
Library           String
Force Tags        tree_view    expand_all
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Setup        Launch Jsonquery App
Test Teardown     Close Jsonquery App

*** Variables ***
${FIXTURES}       ${CURDIR}/../../resources/fixtures
# The first row's middle, and the height of a row. An arrow is 12px in, 16 more to a level.
${ROW_0}          164
${ROW_HEIGHT}     21
${SOURCE_X}       0
${RESULTS_X}      600
# Where a row is right-clicked, from the left of its pane.
${MENU_AT}        330
# Rows when only the root is open: 0 the root, 1 first, 2 second, 3 none, 4 void, 5 word.
# In first: fruit, in, deep, 0, 1, animal, bird (7 rows); in second: fish, in, tree (3).
${ZOO}            {"first":{"fruit":"apple","in":{"deep":[1,{"animal":"zebra"}],"bird":"robin"}},"second":{"fish":"salmon","in":{"tree":"willow"}},"none":{},"void":[],"word":"scalar"}
${LIMIT_NOTE}     rest is still closed
${ON_DISK}        {"limits": {"keep_on_disk_from": "1 KB"}}
${SOURCE_WINDOW}     JsonQuery — Source
${RESULTS_WINDOW}    JsonQuery — Results

*** Keywords ***
Row Y
    [Arguments]    ${row}    ${top}=${ROW_0}
    ${y}=    Evaluate    int(${top}) + int(${ROW_HEIGHT}) * int(${row})
    RETURN    ${y}

Open Menu Of Row
    [Documentation]    Right-clicks the row and returns the region its menu is in. Every row's
    ...    menu has Search..., also that of a run of a long list.
    [Arguments]    ${row}    ${pane}=${SOURCE_X}    ${top}=${ROW_0}
    ${y}=    Row Y    ${row}    ${top}
    ${x}=    Evaluate    int(${pane}) + int(${MENU_AT})
    # As wide and as high as the longest menu, five items and a line.
    @{menu}=    Create List    ${x + 2}    ${y + 4}    130    160
    Wait Until Keyword Succeeds    4x    0.3s    Right Click And See Menu    ${x}    ${y}    ${menu}
    RETURN    ${menu}

Right Click And See Menu
    [Arguments]    ${x}    ${y}    ${menu}
    Right Click At    ${x}    ${y}
    Sleep    0.3s
    Region Should Contain Text    @{menu}    Search

Close Menu
    [Arguments]    ${menu}
    Press Key    escape
    Wait Until Keyword Succeeds    5x    0.3s    Region Should Not Contain Text    @{menu}    Search

Expand All From Row
    [Arguments]    ${row}    ${pane}=${SOURCE_X}    ${top}=${ROW_0}
    ${menu}=    Open Menu Of Row    ${row}    ${pane}    ${top}
    Click Text In Region    @{menu}    Expand All
    Wait Until Keyword Succeeds    8x    0.3s    Region Should Not Contain Text    @{menu}    Search

Row Should Offer No Expand All
    [Arguments]    ${row}    ${pane}=${SOURCE_X}
    ${menu}=    Open Menu Of Row    ${row}    ${pane}
    Region Should Not Contain Text    @{menu}    Expand
    Close Menu    ${menu}

Row Should Be Drawn
    [Arguments]    ${row}    ${pane}    ${top}
    ${drawn}=    Row Is Drawn    ${row}    ${pane}    ${top}
    Should Be True    ${drawn}    msg=There is nothing at row ${row}: the tree has fewer rows

Row Should Not Be Drawn
    [Arguments]    ${row}    ${pane}    ${top}
    ${drawn}=    Row Is Drawn    ${row}    ${pane}    ${top}
    Should Not Be True    ${drawn}    msg=There is something at row ${row}: the tree has more rows

Row Is Drawn
    [Arguments]    ${row}    ${pane}    ${top}
    ${y}=    Row Y    ${row}    ${top}
    ${plain}=    Run Keyword And Return Status
    ...    Region Should Be Plain    ${{int($pane) + 8}}    ${y - 8}    550    16
    RETURN    ${{not $plain}}

Tree Should Have Rows
    [Documentation]    Exactly so many rows, the root counted (up to the 26 that fit).
    [Arguments]    ${count}    ${pane}=${SOURCE_X}    ${top}=${ROW_0}
    Wait Until Keyword Succeeds    6x    0.3s    Row Should Be Drawn    ${{int($count) - 1}}    ${pane}    ${top}
    Wait Until Keyword Succeeds    6x    0.3s    Row Should Not Be Drawn    ${count}    ${pane}    ${top}

Click Arrow Of Row
    [Arguments]    ${row}    ${depth}    ${pane}=${SOURCE_X}
    ${y}=    Row Y    ${row}
    Click At    ${{int($pane) + 12 + 16 * int($depth)}}    ${y}
    Sleep    0.4s

Pane Should Show
    [Arguments]    ${pane}    @{words}
    FOR    ${word}    IN    @{words}
        Wait Until Keyword Succeeds    5x    0.3s
        ...    Region Should Contain Text    ${pane}    156    590    560    ${word}
    END

Pane Should Not Show
    [Arguments]    ${pane}    @{words}
    FOR    ${word}    IN    @{words}
        Region Should Not Contain Text    ${pane}    156    590    560    ${word}
    END

Limit Should Be Noted
    Wait Until Region Contains Text    @{STATUS_BAR}    ${LIMIT_NOTE}    timeout=6

No Limit Should Be Noted
    Region Should Not Contain Text    @{STATUS_BAR}    ${LIMIT_NOTE}
    Region Should Not Contain Text    @{STATUS_BAR}    Expanded up

Load File Kept On Disk
    [Documentation]    Starts the app again with the limit on keeping a file on disk at 1 KB, and
    ...    opens `text` from a file: it is indexed and read as it is looked at, like one of 256 MB.
    [Arguments]    ${text}
    ${dir}=    Make Temp Directory
    Create File    ${dir}/disk.json    ${text}
    Close Jsonquery App
    Launch Jsonquery App    settings=${ON_DISK}
    Load Via Url    ${dir}/disk.json
    Wait Until Region Contains Text    @{STATUS_BAR}    Indexed in    timeout=10

Find In Results
    [Documentation]    Search... from the root row of Results: the first match is shown in the
    ...    middle of the pane, and the dialog closed again.
    [Arguments]    ${text}
    ${menu}=    Open Menu Of Row    0    ${RESULTS_X}
    Click Text In Region    @{menu}    Search
    Wait Until Region Contains Text    @{POPUP_DIALOG_AREA}    Results
    Click At    ${SEARCH_FIND_FIELD_X}    ${SEARCH_FIND_FIELD_Y}
    Sleep    0.2s
    Press Keys    ctrl    a
    Type Text    ${text}
    Sleep    0.3s
    Click At    ${SEARCH_FIND_X}    ${SEARCH_FIND_Y}
    Wait Until Region Matches    @{SEARCH_STATUS_AREA}    [0-9] ?[o0]f    timeout=10
    Click At    ${SEARCH_CANCEL_X}    ${SEARCH_CANCEL_Y}
    Sleep    0.4s

*** Test Cases ***
TC-TREE-007 Expand All Opens Everything Inside A Row, And Nothing Beside It
    [Documentation]    From a closed object: its values, at every depth, through objects and a list;
    ...    the object after it stays closed. The rows are counted: 6, and the 7 in the object.
    [Tags]    p1
    Load Fixture Via Paste    ${ZOO}
    Tree Should Have Rows    6
    Expand All From Row    1
    Pane Should Show    ${SOURCE_X}    apple    zebra    robin    scalar
    Pane Should Not Show    ${SOURCE_X}    salmon    willow
    Tree Should Have Rows    13
    No Limit Should Be Noted

TC-TREE-008 Expand All On The Root Opens The Whole Document
    [Tags]    p1
    Load Fixture Via Paste    ${ZOO}
    Expand All From Row    0
    Pane Should Show    ${SOURCE_X}    apple    zebra    robin    salmon    willow    scalar
    Tree Should Have Rows    16
    No Limit Should Be Noted

TC-TREE-009 Expand All On The Root When The Root Is Closed
    [Documentation]    A closed root is one row; everything opens from it, the root with it.
    [Tags]    p2
    Load Fixture Via Paste    ${ZOO}
    Click Arrow Of Row    0    0
    Tree Should Have Rows    1
    Expand All From Row    0
    Pane Should Show    ${SOURCE_X}    apple    zebra    willow
    Tree Should Have Rows    16

TC-TREE-010 Expand All On A List Opens Each Of Its Items
    [Tags]    p1
    Load Fixture Via Paste    {"pets":[{"name":"otter"},["badger",["walrus"]],"ferret"],"other":{"name":"hidden"}}
    # 0 the root, 1 pets, 2 other; in pets 0, name, 1, 0, 1, 0, 2.
    Expand All From Row    1
    Pane Should Show    ${SOURCE_X}    otter    badger    walrus    ferret
    Pane Should Not Show    ${SOURCE_X}    hidden
    Tree Should Have Rows    10

TC-TREE-011 A Row That Holds Nothing Offers No Expand All
    [Documentation]    A text, a number, true, null, and an object and a list that are empty: there
    ...    is nothing to open. The menu is the one of a row otherwise (it has Copy JSON Path).
    [Tags]    p1
    Load Fixture Via Paste    {"a":"text","b":42,"c":true,"d":null,"e":{},"f":[],"g":[1]}
    FOR    ${row}    IN RANGE    1    7
        Row Should Offer No Expand All    ${row}
    END
    ${menu}=    Open Menu Of Row    7
    Region Should Contain Text    @{menu}    Copy JSON Path
    Region Should Contain Text    @{menu}    Expand All
    Close Menu    ${menu}

TC-TREE-012 Expand All Is The Last Item Of The Menu, In Both Trees
    [Tags]    p2
    Load Fixture Via Paste    ${ZOO}
    Run Query    .first
    FOR    ${pane}    IN    ${SOURCE_X}    ${RESULTS_X}
        ${menu}=    Open Menu Of Row    1    ${pane}
        ${path}=    Find Text In Region    @{menu}    Copy JSON Path
        ${search}=    Find Text In Region    @{menu}    Search
        ${expand}=    Find Text In Region    @{menu}    Expand All
        Should Be True    ${path}[1] < ${search}[1] < ${expand}[1]
        ...    msg=The items are not in order: ${path}, ${search}, ${expand}
        Close Menu    ${menu}
    END

TC-TREE-013 Leaving The Menu Without Choosing Opens Nothing
    [Tags]    p3
    Load Fixture Via Paste    ${ZOO}
    ${menu}=    Open Menu Of Row    1
    Region Should Contain Text    @{menu}    Expand All
    Close Menu    ${menu}
    Tree Should Have Rows    6
    Pane Should Not Show    ${SOURCE_X}    apple

TC-TREE-014 Expand All Opens The Rest Of A Row That Is Partly Open
    [Documentation]    first, and in inside it, are opened by hand: they stay open (it is no
    ...    toggle) and the list that was still closed opens. Once more changes nothing.
    [Tags]    p1
    Load Fixture Via Paste    ${ZOO}
    Click Arrow Of Row    1    1
    Click Arrow Of Row    3    2
    Tree Should Have Rows    10
    Pane Should Not Show    ${SOURCE_X}    zebra
    Expand All From Row    1
    Pane Should Show    ${SOURCE_X}    apple    zebra    robin
    Tree Should Have Rows    13
    Expand All From Row    1
    Pane Should Show    ${SOURCE_X}    apple    zebra    robin
    Tree Should Have Rows    13

TC-TREE-015 What Was Open Beside The Row Stays Open
    [Tags]    p2
    Load Fixture Via Paste    ${ZOO}
    Click Arrow Of Row    2    1
    Pane Should Show    ${SOURCE_X}    salmon
    Expand All From Row    1
    Pane Should Show    ${SOURCE_X}    zebra    salmon
    # second's own in was closed, and is still.
    Pane Should Not Show    ${SOURCE_X}    willow
    Tree Should Have Rows    15

TC-TREE-016 One Row Closes All Of It, And Opens It Again As It Was
    [Documentation]    The way back from Expand All is the row's own arrow (or a double click).
    [Tags]    p1
    Load Fixture Via Paste    ${ZOO}
    Expand All From Row    1
    Tree Should Have Rows    13
    Click Arrow Of Row    1    1
    Tree Should Have Rows    6
    Pane Should Not Show    ${SOURCE_X}    apple    zebra
    Double Click At    ${MENU_AT}    185
    Tree Should Have Rows    13
    Pane Should Show    ${SOURCE_X}    apple    zebra    robin

TC-TREE-017 A Row Inside Can Be Closed On Its Own Afterwards
    [Tags]    p2
    Load Fixture Via Paste    ${ZOO}
    Expand All From Row    1
    # Row 3 is first's in: five rows are under it.
    Click Arrow Of Row    3    2
    Tree Should Have Rows    8
    Pane Should Show    ${SOURCE_X}    apple    scalar
    Pane Should Not Show    ${SOURCE_X}    zebra    robin

TC-TREE-018 Expand All From A Row Deep In The Tree
    [Tags]    p2
    Load Fixture Via Paste    ${ZOO}
    Click Arrow Of Row    1    1
    Expand All From Row    3
    Pane Should Show    ${SOURCE_X}    apple    zebra    robin
    Pane Should Not Show    ${SOURCE_X}    salmon
    Tree Should Have Rows    13

TC-TREE-019 Expand All In Results Leaves The Source As It Is
    [Tags]    p1
    Load Fixture Via Paste    ${ZOO}
    Run Query    .first, .second
    Tree Should Have Rows    3    ${RESULTS_X}
    Expand All From Row    1    ${RESULTS_X}
    Pane Should Show    ${RESULTS_X}    apple    zebra    robin
    Pane Should Not Show    ${RESULTS_X}    salmon
    Tree Should Have Rows    10    ${RESULTS_X}
    Tree Should Have Rows    6
    Pane Should Not Show    ${SOURCE_X}    apple

TC-TREE-020 Expand All On The Root Of Results Opens Every Result
    [Tags]    p1
    Load Fixture Via Paste    ${ZOO}
    Run Query    .first, .word, .second
    Expand All From Row    0    ${RESULTS_X}
    Pane Should Show    ${RESULTS_X}    apple    zebra    scalar    salmon    willow
    Tree Should Have Rows    14    ${RESULTS_X}
    Row Should Offer No Expand All    9    ${RESULTS_X}

TC-TREE-021 The Next Query Starts With Its Results Closed
    [Documentation]    What was expanded belongs to the results that were there: the same paths in
    ...    the next ones are not open. The Source keeps what is open in it.
    [Tags]    p2
    Load Fixture Via Paste    ${ZOO}
    Expand All From Row    2
    Run Query    .first
    Expand All From Row    0    ${RESULTS_X}
    Tree Should Have Rows    9    ${RESULTS_X}
    Run Query    .second
    Tree Should Have Rows    2    ${RESULTS_X}
    Pane Should Not Show    ${RESULTS_X}    salmon    willow
    Tree Should Have Rows    9
    Pane Should Show    ${SOURCE_X}    salmon    willow

TC-TREE-022 The Next Document Starts Closed
    [Tags]    p2
    Load Fixture Via Paste    ${ZOO}
    Expand All From Row    0
    Tree Should Have Rows    16
    ${dir}=    Make Temp Directory
    ${next}=    Replace String    ${ZOO}    zebra    panda
    Create File    ${dir}/next.json    ${next}
    Load Via Url    ${dir}/next.json
    Wait Until Pasted Source Is Replaced
    Tree Should Have Rows    6
    Expand All From Row    1
    Pane Should Show    ${SOURCE_X}    panda

TC-TREE-023 Keys That Are Not Plain Names Are Opened Too
    [Documentation]    A dot, a space, a quote, a slash, a bracket, nothing at all, a number, and
    ...    letters that are not Latin: a path is made of the keys, and each has to be found again.
    [Tags]    p2
    Load Fixture Via Paste    {"a.b":{"":{"x y":{"\\"q\\"":{"c/d":{"[0]":{"7":{"жук":{"last":"otter"}}}}}}}},"a":{"b":{"no":"hidden"}}}
    Expand All From Row    1
    Pane Should Show    ${SOURCE_X}    otter
    Pane Should Not Show    ${SOURCE_X}    hidden
    # The root, nine keys one in the other, and a.
    Tree Should Have Rows    11

TC-TREE-024 Twenty Levels Open At Once
    [Tags]    p2
    ${deep}=    Evaluate    '[' * 20 + '"panda"' + ']' * 20
    Load Fixture Via Paste    ${deep}
    Expand All From Row    0
    Pane Should Show    ${SOURCE_X}    panda
    Tree Should Have Rows    21

TC-TREE-025 Expand All Of NDJSON Opens Every Record
    [Tags]    p2
    ${dir}=    Make Temp Directory
    Create File    ${dir}/log.ndjson    {"pet":"otter","in":{"toy":"marble"}}\n{"pet":"walrus"}\n{"pet":"ferret"}\n
    Load Via Url    ${dir}/log.ndjson
    Wait Until Region Contains Text    @{STATUS_BAR}    Parsed in    timeout=10
    Expand All From Row    0
    Pane Should Show    ${SOURCE_X}    otter    marble    walrus    ferret
    Tree Should Have Rows    9

TC-TREE-026 Expand All In A Scrolled List Opens The Row Under The Pointer, In Its Place
    [Documentation]    200 records, scrolled some way down: the one right-clicked opens, the only
    ...    one, and what is above it stays where it is on the screen (the same pixels, so OCR
    ...    makes the same of them).
    [Tags]    p2
    ${json}=    Evaluate    json.dumps([{"pet": "otter"} for _ in range(200)])    modules=json
    Load Fixture Via Paste    ${json}
    Scroll At    300    400    -20
    Sleep    0.6s
    ${before}=    Read Region Text    0    156    300    230
    Expand All From Row    0    top=400
    Region Should Contain Text    0    405    590    40    otter
    Pane Should Not Show    ${SOURCE_X}    otter\notter
    ${after}=    Read Region Text    0    156    300    230
    Should Be Equal    ${after}    ${before}
    Region Should Not Contain Text    0    440    590    280    otter

TC-TREE-027 Expand All Is Kept While The Pane Shows Text
    [Tags]    p3
    Load Fixture Via Paste    ${ZOO}
    Expand All From Row    1
    Click At    130    142
    Sleep    0.4s
    Pane Should Show    ${SOURCE_X}    willow
    Click At    88    142
    Sleep    0.4s
    Tree Should Have Rows    13

TC-TREE-028 Up To Ten Thousand Rows Are Opened, And The Status Bar Says What Is Left
    [Documentation]    3000 records of 4 fields, from the row of the list: its 3000 rows, and 4 for
    ...    each record opened, make 10,000 with the 1750th, which says 4749 (they count from 3000,
    ...    which OCR reads better). The one after it is closed.
    [Tags]    p1
    Load Fixture Via Paste    [1]
    Run Query    [range(3000)|{a:"no \\(.+3000)",b:1,c:2,d:3}]
    Expand All From Row    1    ${RESULTS_X}
    Limit Should Be Noted
    Pane Should Show    ${RESULTS_X}    no 3000    no 3001    no 3002
    # The one before the last: a match is opened to be shown, and its row, lit, is read badly.
    Find In Results    no 4748
    Pane Should Show    ${RESULTS_X}    no 4747    no 4749
    Pane Should Not Show    ${RESULTS_X}    no 4750    no 4751

TC-TREE-029 Exactly Ten Thousand Rows Are All Opened, With Nothing To Say
    [Documentation]    2000 records of 4 fields: 2000 and 8000 rows. The last one is open.
    [Tags]    p2
    Load Fixture Via Paste    [1]
    Run Query    [range(2000)|{a:"no \\(.+3000)",b:1,c:2,d:3}]
    Expand All From Row    1    ${RESULTS_X}
    Pane Should Show    ${RESULTS_X}    no 3000    no 3001
    No Limit Should Be Noted
    # Scrolled to the very end: past the last record there is no other.
    FOR    ${i}    IN RANGE    3
        Scroll At    900    400    -5000
        Sleep    0.5s
    END
    Pane Should Show    ${RESULTS_X}    no 4998    no 4999

TC-TREE-030 One Row More Than Ten Thousand Is Over The Limit
    [Tags]    p2
    Load Fixture Via Paste    [1]
    Run Query    [range(2000)|{a:"no \\(.+3000)",b:1,c:2,d:3}]+[[5]]
    Expand All From Row    1    ${RESULTS_X}
    Limit Should Be Noted

TC-TREE-031 A List Longer Than The Limit Opens, And What Is In It Stays Closed
    [Documentation]    Of 12,000 records the list itself opens, as its arrow would do; there is no
    ...    room for a record. 12,000 numbers are only rows, and nothing is left closed.
    [Tags]    p2
    Load Fixture Via Paste    [1]
    Run Query    [range(12000)|{a:"otter"}]
    Expand All From Row    1    ${RESULTS_X}
    Limit Should Be Noted
    Row Should Be Drawn    20    ${RESULTS_X}    ${ROW_0}
    Pane Should Not Show    ${RESULTS_X}    otter
    Run Query    [range(12000)]
    Expand All From Row    1    ${RESULTS_X}
    Row Should Be Drawn    20    ${RESULTS_X}    ${ROW_0}
    No Limit Should Be Noted

TC-TREE-032 A List Too Long For The Limit Does Not Keep The Small Ones Closed
    [Documentation]    The list stays closed, which is said, and what comes after it opens.
    [Tags]    p2
    Load Fixture Via Paste    [1]
    Run Query    {long:[range(12000)],small:{pet:"walrus",in:{toy:"marble"}}}
    Expand All From Row    1    ${RESULTS_X}
    Limit Should Be Noted
    Pane Should Show    ${RESULTS_X}    walrus    marble
    # The root, the result, long, small, pet, in, toy.
    Tree Should Have Rows    7    ${RESULTS_X}

TC-TREE-033 The Note About The Limit Goes When It Is No Longer True
    [Documentation]    With the next Expand All that opens everything, and with the next query,
    ...    whose results it says nothing of.
    [Tags]    p2
    Load Fixture Via Paste    ${ZOO}
    Run Query    [range(12000)|{a:1}]
    Expand All From Row    1    ${RESULTS_X}
    Limit Should Be Noted
    Expand All From Row    1
    Pane Should Show    ${SOURCE_X}    zebra
    No Limit Should Be Noted
    Expand All From Row    1    ${RESULTS_X}
    Limit Should Be Noted
    Run Query    .word
    Pane Should Show    ${RESULTS_X}    scalar
    No Limit Should Be Noted

TC-TREE-034 A File Kept On Disk Is Opened All The Way Down
    [Documentation]    What is under the row is read from the file (as of 256 MB; here the setting
    ...    is at 1 KB).
    [Tags]    p1
    ${pad}=    Evaluate    'x' * 2000
    ${text}=    Replace String    ${ZOO}    scalar    ${pad}
    Load File Kept On Disk    ${text}
    Tree Should Have Rows    6
    Expand All From Row    1
    Pane Should Show    ${SOURCE_X}    apple    zebra    robin
    Pane Should Not Show    ${SOURCE_X}    salmon
    Tree Should Have Rows    13
    Expand All From Row    0
    Pane Should Show    ${SOURCE_X}    salmon    willow
    Tree Should Have Rows    16

TC-TREE-035 A Long List Of A File Kept On Disk Opens As Its Runs, Which Stay Closed
    [Documentation]    2500 records are three runs of up to a thousand. Everything beside the list
    ...    opens. A run is no value: its menu has neither Copy nor Expand All.
    [Tags]    p1
    ${text}=    Evaluate    json.dumps({"long": [{"pet": "walrus", "in": {"toy": "marble"}}] * 2500, "small": {"in": {"pet": "otter"}}})    modules=json
    Load File Kept On Disk    ${text}
    Expand All From Row    0
    Pane Should Show    ${SOURCE_X}    otter
    Pane Should Not Show    ${SOURCE_X}    walrus
    # The root, long, its three runs, small, in, pet.
    Tree Should Have Rows    8
    No Limit Should Be Noted
    ${menu}=    Open Menu Of Row    2
    Region Should Not Contain Text    @{menu}    Copy
    Region Should Not Contain Text    @{menu}    Expand
    Close Menu    ${menu}
    # Opened by its arrow, a run shows its records, and they are closed too.
    Click Arrow Of Row    2    2
    Row Should Be Drawn    20    ${SOURCE_X}    ${ROW_0}
    Pane Should Not Show    ${SOURCE_X}    walrus

TC-TREE-036 A Record In A Run Is Opened On Its Own
    [Tags]    p2
    ${text}=    Evaluate    json.dumps([{"pet": "walrus %d" % (i + 3000), "in": {"toy": "marble"}} for i in range(2500)])    modules=json
    Load File Kept On Disk    ${text}
    # The first run, opened by its arrow; row 2 is the first record.
    Click Arrow Of Row    1    1
    Expand All From Row    2
    Pane Should Show    ${SOURCE_X}    walrus 3000    marble
    Pane Should Not Show    ${SOURCE_X}    walrus 3001
    # And from the root: the run that is open stays so, with its record.
    Expand All From Row    0
    Pane Should Show    ${SOURCE_X}    walrus 3000    marble
    Pane Should Not Show    ${SOURCE_X}    walrus 3001

TC-TREE-037 Expand All In The Source And Results Windows
    [Documentation]    A pane in a window of its own has the same menu, and docked again it shows
    ...    what was opened there.
    [Tags]    p2
    Load Fixture Via Paste    ${ZOO}
    Run Query    .second
    Click At    583    144
    Wait Until Window Exists    ${SOURCE_WINDOW}
    Switch To Window    ${SOURCE_WINDOW}
    Screenshot Window
    Expand All From Row    1    top=61
    Region Should Contain Text    0    52    590    400    zebra
    Region Should Not Contain Text    0    52    590    400    salmon
    Close Window    ${SOURCE_WINDOW}
    Switch To Main Window
    Wait Until Window Closes    ${SOURCE_WINDOW}
    Tree Should Have Rows    13
    Click At    1184    144
    Wait Until Window Exists    ${RESULTS_WINDOW}
    Switch To Window    ${RESULTS_WINDOW}
    Screenshot Window
    Expand All From Row    0    top=38
    Region Should Contain Text    0    30    590    400    willow
    Close Window    ${RESULTS_WINDOW}
    Switch To Main Window
    Wait Until Window Closes    ${RESULTS_WINDOW}
    Tree Should Have Rows    5    ${RESULTS_X}

TC-TREE-038 The Limit Is Noted For The Source Too
    [Documentation]    12,000 records from a file: the list opens, its records stay closed, the status
    ...    bar says so, and a new document takes the note away.
    [Tags]    p2
    ${dir}=    Make Temp Directory
    ${text}=    Evaluate    json.dumps([{"pet": "otter"}] * 12000)    modules=json
    Create File    ${dir}/many.json    ${text}
    Create File    ${dir}/next.json    ["ferret"]
    Load Via Url    ${dir}/many.json
    Wait Until Region Contains Text    @{STATUS_BAR}    Parsed in    timeout=10
    Expand All From Row    0
    Limit Should Be Noted
    Pane Should Not Show    ${SOURCE_X}    otter
    Load Via Url    ${dir}/next.json
    Pane Should Show    ${SOURCE_X}    ferret
    No Limit Should Be Noted
