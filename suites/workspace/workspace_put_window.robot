*** Settings ***
Documentation     An item carried out of the list of the pane and put down on the main window, with the Tools in a window of their own --
...               see docs/25_workspace.md. A document is put down on the Source's row, which is outlined, and it is the Source; over the
...               Query pane and the Results it is put nowhere (the Source's own panel, under the row, takes it as the row does). A web address is the Source's too. A schema or a
...               patch is put down anywhere in the window beside the list (the whole of it is outlined): the Tools window comes forward with
...               the schema in the schema box of Validate, the patch in the patch box of Patch, and not with their samples. A query is put
...               on the Query pane alone, or, if the pane is in a window of its own, anywhere in the main window. A folder is not put down.
...               The mouse is the real one, as in workspace_carry.robot.
Resource          ../../resources/workspace.resource
Resource          ../../resources/tools.resource
Library           OperatingSystem
Force Tags        workspace    put    window-only
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Setup        Launch Workspace App    files=${FOR_PUTTING}
Test Teardown     Release And Close

*** Variables ***
# The rows of FOR_PUTTING: Logs, Errors (shut), logins, Services, orders, update, people, places, scratch.
${ROW_PEOPLE}             6
${ROW_SCRATCH_PUT}        8
${ROW_PLACES_PUT}         7
# The window beside the list, the Source's row at its top, and the Query pane under it (left, top, right, bottom).
@{WINDOW}                 256    0      1200   777
@{SOURCE_ROW}             256    0      1200   24
@{QUERY_PANE}             256    24     1200   126
# The Source's panel, under the Query pane, on the left half of what is left.
@{SOURCE_AREA}            256    126    727    777
@{SOURCE_AREA_NO_QUERY}   256    24     727    777
${SOURCE_ROW_X}           700
${SOURCE_ROW_Y}           12
${SOURCE_PANEL_X}         490
${SOURCE_PANEL_Y}         400
${RESULTS_X}              960
${RESULTS_Y}              400
${QUERY_POP_X}            1184
${QUERY_POP_Y}            39
${QUERY_WINDOW}           JsonQuery — Query
@{QUERY_WINDOW_BOX}       0      24     760    60
# The Source's panel while the Query pane is not in this window: it starts under the row.
@{SOURCE_PANEL_POPPED}    256    30     470    120

*** Test Cases ***
TC-WSP-376 A Document Put Down On The Source's Row Is Outlined There, Said, And Is The Source
    [Documentation]    The row is outlined and the Query pane under it is not, the label says `Open “people” as the Source`, and let go the
    ...    Source has the document (its first row says how many items it has), nothing is outlined and the file has not moved.
    [Tags]    p1
    ${index}=    Workspace Index
    Outline Should Not Be Lit    @{SOURCE_ROW}
    Carry Row To    ${ROW_PEOPLE}    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}
    Outline Should Be Lit    @{SOURCE_ROW}
    Outline Should Not Be Lit    @{QUERY_PANE}
    Carried Label Should Say    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}    Open .{0,2}people.{0,2} ?as ?the ?Source
    Let Go And Look Away
    Outline Should Not Be Lit    @{SOURCE_ROW}
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    2 items    timeout=6
    Query Box Should Be Empty
    Workspace Files Should Not Have Changed    ${index}

TC-WSP-377 A Document Put Down On The Source's Row Replaces The Source, As A Double Click Does
    [Tags]    p2
    Carry Row To    ${ROW_PEOPLE}    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}
    Let Go And Look Away
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    2 items    timeout=6
    Carry Row To    7    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}
    Let Go And Look Away
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    1 items?    timeout=6
    Region Should Not Contain Text    @{WS_SOURCE_PANEL}    Ana

TC-WSP-378 A Document Put Down On The Query Pane Or The Results Is Put Nowhere
    [Documentation]    The Source's row and panel take a document: over these two places nothing is outlined, nothing says it would be the
    ...    Source, and let go there the Source is as it was.
    [Tags]    p1
    FOR    ${x}    ${y}    IN    ${WS_QUERY_X}    ${WS_QUERY_Y}    ${RESULTS_X}    ${RESULTS_Y}
        Carry Row To    ${ROW_PEOPLE}    ${x}    ${y}
        Outline Should Not Be Lit    @{SOURCE_ROW}
        Outline Should Not Be Lit    @{SOURCE_AREA}
        Outline Should Not Be Lit    @{QUERY_PANE}
        Outline Should Not Be Lit    @{WINDOW}
        Carried Label Should Not Say    ${x}    ${y}    as the Source
        Let Go And Look Away
        Source Should Have No Document
    END

TC-WSP-379 Escape While A Document Is Over The Source's Row Opens Nothing
    [Tags]    p1
    Carry Row To    ${ROW_PEOPLE}    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}
    Outline Should Be Lit    @{SOURCE_ROW}
    Press Key    escape
    Sleep    0.6s
    Outline Should Not Be Lit    @{SOURCE_ROW}
    Let Go And Look Away
    Source Should Have No Document

TC-WSP-380 A Query Put Down On The Source's Row Or On The Results Is Put Nowhere
    [Documentation]    The place of a query is the Query pane, which is in the window: the row above it and the Results beside the Source
    ...    are not, and the box stays empty.
    [Tags]    p1
    FOR    ${x}    ${y}    IN    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}    ${RESULTS_X}    ${RESULTS_Y}
        Carry Row To    ${ROW_LOGINS}    ${x}    ${y}
        Outline Should Not Be Lit    @{SOURCE_ROW}
        Outline Should Not Be Lit    @{WINDOW}
        Carried Label Should Not Say    ${x}    ${y}    as the query
        Let Go And Look Away
        Query Box Should Be Empty
    END

TC-WSP-381 A Schema Put Down Anywhere On The Window Is Outlined All Over And Opens In Validate, Without Its Sample
    [Documentation]    Over the Results, here: the whole window beside the list is outlined, the label says it is the schema, and the Tools
    ...    window comes forward on Validate with the schema in its schema box. orders has a sample (`{}`): the document box is
    ...    empty, nothing is checked, and the Source of the main window is as it was.
    [Tags]    p1
    ${index}=    Workspace Index
    Carry Row To    ${ROW_ORDERS}    ${RESULTS_X}    ${RESULTS_Y}
    Outline Should Be Lit    @{WINDOW}
    Carried Label Should Say    ${RESULTS_X}    ${RESULTS_Y}    Use .{0,2}orders.{0,2} ?as ?the ?schema
    Mouse Up
    Sleep    0.8s
    Wait Until Window Exists    ${TOOLS_WINDOW}    timeout=8
    Switch To Window    ${TOOLS_WINDOW}
    Wait Until Keyword Succeeds    6x    0.5s    Region Should Contain Text    @{SECOND_BOX}    required
    Tab Should Be Selected    validate
    Region Should Not Contain Text    @{FIRST_BOX}    {}
    Status Should Not Read    problem
    Switch To Main Window
    Move Mouse To    600    400
    Outline Should Not Be Lit    @{WINDOW}
    Source Should Have No Document
    Workspace Files Should Not Have Changed    ${index}

TC-WSP-382 A Schema Put Down On The Source's Row Goes To Validate Too, The Row Not Being Its Place
    [Tags]    p2
    Carry Row To    ${ROW_ORDERS}    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}
    Outline Should Be Lit    @{WINDOW}
    Carried Label Should Not Say    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}    as the Source
    Mouse Up
    Sleep    0.8s
    Wait Until Window Exists    ${TOOLS_WINDOW}    timeout=8
    Switch To Window    ${TOOLS_WINDOW}
    Wait Until Keyword Succeeds    6x    0.5s    Region Should Contain Text    @{SECOND_BOX}    required
    Switch To Main Window
    Move Mouse To    600    400
    Source Should Have No Document

TC-WSP-383 A Patch Put Down On The Source Goes To Patch's Patch Box, Without Its Sample
    [Documentation]    update has a sample (`{"marker": 7}`), which is not put in the Document box.
    [Tags]    p1
    Carry Row To    ${ROW_UPDATE}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Outline Should Be Lit    @{WINDOW}
    Carried Label Should Say    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}    Use .{0,2}update.{0,2} ?as ?the ?patch
    Mouse Up
    Sleep    0.8s
    Wait Until Window Exists    ${TOOLS_WINDOW}    timeout=8
    Switch To Window    ${TOOLS_WINDOW}
    Wait Until Keyword Succeeds    6x    0.5s    Tab Should Be Selected    patch
    Wait Until Keyword Succeeds    6x    0.5s    Region Should Contain Text    @{SECOND_BOX}    add
    Region Should Not Contain Text    @{FIRST_BOX}    marker
    Switch To Main Window

TC-WSP-384 A Schema Put Down Again Replaces The Schema In Validate
    [Documentation]    Put down twice, the schema is in the box once: the page does not grow a second copy.
    [Tags]    p3
    Carry Row To    ${ROW_ORDERS}    ${RESULTS_X}    ${RESULTS_Y}
    Mouse Up
    Sleep    0.8s
    Wait Until Window Exists    ${TOOLS_WINDOW}    timeout=8
    Switch To Main Window
    Move Mouse To    600    400
    Carry Row To    ${ROW_ORDERS}    ${RESULTS_X}    ${RESULTS_Y}
    Mouse Up
    Sleep    0.8s
    Switch To Window    ${TOOLS_WINDOW}
    Wait Until Keyword Succeeds    6x    0.5s    Region Should Contain Text    @{SECOND_BOX}    required
    Tab Should Be Selected    validate
    Switch To Main Window

TC-WSP-385 A Folder Put Down On The Window Is Put Nowhere
    [Tags]    p2
    ${index}=    Workspace Index
    FOR    ${x}    ${y}    IN    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}    ${RESULTS_X}    ${RESULTS_Y}
        Carry Row To    ${ROW_SERVICES}    ${x}    ${y}
        Outline Should Not Be Lit    @{SOURCE_ROW}
        Outline Should Not Be Lit    @{WINDOW}
        Let Go And Look Away
    END
    Workspace Files Should Not Have Changed    ${index}
    Run Keyword And Expect Error    *    Wait Until Window Exists    ${TOOLS_WINDOW}    timeout=2

TC-WSP-386 A Document Put Down On The Source's Row Is The Source While The Query Pane Is In A Window Of Its Own
    [Documentation]    The Source's row stays in the main window when the Query pane is popped out: it is outlined and takes the document.
    [Tags]    p2
    Click At    ${QUERY_POP_X}    ${QUERY_POP_Y}
    Wait Until Window Exists    ${QUERY_WINDOW}
    Switch To Main Window
    Carry Row To    ${ROW_PEOPLE}    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}
    Outline Should Be Lit    @{SOURCE_ROW}
    Let Go And Look Away
    Wait Until Region Matches    @{SOURCE_PANEL_POPPED}    2 items    timeout=6

TC-WSP-387 A Web Address Put Down On The Source's Row Is Loaded As The Source
    [Documentation]    As the button under the list loads it: the server is asked once for the path of the address, and the Source is the
    ...    document that answers (three items).
    [Tags]    p1
    [Teardown]    Run Keywords    Stop Fixture Server    AND    Release And Close
    Close Jsonquery App
    ${base}=    Launch With Web Addresses    ${SERVED}    ${{ {"Sources/feed.url": "/valid.json"} }}
    # Rows: 0 Logs ... 5 update, 6 Sources, 7 feed, 8 scratch.
    Carry Row To    ${ROW_RATES}    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}
    Outline Should Be Lit    @{SOURCE_ROW}
    Carried Label Should Say    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}    Load .{0,2}feed.{0,2} ?from ?the ?web
    Fixture Server Should Have Been Asked For
    Let Go And Look Away
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    3 items    timeout=8
    Source Field Should Hold    ${base}/valid.json
    Fixture Server Should Have Been Asked For    /valid.json

TC-WSP-388 A Web Address Put Down On The Results Loads Nothing
    [Tags]    p2
    [Teardown]    Run Keywords    Stop Fixture Server    AND    Release And Close
    Close Jsonquery App
    ${base}=    Launch With Web Addresses    ${SERVED}    ${{ {"Sources/feed.url": "/valid.json"} }}
    Carry Row To    ${ROW_RATES}    ${RESULTS_X}    ${RESULTS_Y}
    Outline Should Not Be Lit    @{SOURCE_ROW}
    Outline Should Not Be Lit    @{WINDOW}
    Let Go And Look Away
    Source Field Should Be Empty
    Fixture Server Should Have Been Asked For

TC-WSP-389 A Query Is Put Down Anywhere In The Window When The Query Pane Is In A Window Of Its Own
    [Documentation]    The pane is not in the main window, so the window is the place; the query goes in the box of the pane's window. The Source's row
    ...    is the place of a document, not of a query, and here the whole window is outlined for the query.
    [Tags]    p2
    Click At    ${QUERY_POP_X}    ${QUERY_POP_Y}
    Wait Until Window Exists    ${QUERY_WINDOW}
    Switch To Main Window
    Carry Row To    ${ROW_LOGINS}    ${RESULTS_X}    ${RESULTS_Y}
    Outline Should Be Lit    @{WINDOW}
    Carried Label Should Say    ${RESULTS_X}    ${RESULTS_Y}    Open .{0,2}[lI|1]ogins.{0,2} ?as ?the ?query
    Let Go And Look Away
    Switch To Window    ${QUERY_WINDOW}
    Wait Until Keyword Succeeds    6x    0.5s    Region Should Contain Text    @{QUERY_WINDOW_BOX}    ok    flatten_tints=${True}
    Switch To Main Window

TC-WSP-406 A Document Put Down On The Source's Panel Is Outlined There, Said, And Is The Source
    [Documentation]    The panel under the Query pane is a place like the row: it is outlined (not the row, not the Query pane), the label says it is the
    ...    Source, and let go the Source has the document.
    [Tags]    p1
    ${index}=    Workspace Index
    Carry Row To    ${ROW_PEOPLE}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Outline Should Be Lit    @{SOURCE_AREA}
    Outline Should Not Be Lit    @{SOURCE_ROW}
    Outline Should Not Be Lit    @{QUERY_PANE}
    Carried Label Should Say    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}    Open .{0,2}people.{0,2} ?as ?the ?Source
    Let Go And Look Away
    Outline Should Not Be Lit    @{SOURCE_AREA}
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    2 items    timeout=6
    Query Box Should Be Empty
    Workspace Files Should Not Have Changed    ${index}

TC-WSP-407 A Second Document Put Down On The Source's Panel Replaces The First
    [Tags]    p2
    Carry Row To    ${ROW_PEOPLE}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Let Go And Look Away
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    2 items    timeout=6
    Carry Row To    ${ROW_PLACES_PUT}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Let Go And Look Away
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    1 items    timeout=6
    Region Should Not Contain Text    @{WS_SOURCE_PANEL}    2 items

TC-WSP-408 Escape While A Document Is Over The Source's Panel Opens Nothing
    [Tags]    p1
    Carry Row To    ${ROW_PEOPLE}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Outline Should Be Lit    @{SOURCE_AREA}
    Press Key    escape
    Sleep    0.6s
    Outline Should Not Be Lit    @{SOURCE_AREA}
    Let Go And Look Away
    Source Should Have No Document

TC-WSP-409 A Query Put Down On The Source's Panel Is Put Nowhere
    [Tags]    p2
    Carry Row To    ${ROW_LOGINS}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Outline Should Not Be Lit    @{SOURCE_AREA}
    Outline Should Not Be Lit    @{QUERY_PANE}
    Let Go And Look Away
    Source Should Have No Document
    Query Box Should Be Empty

TC-WSP-410 A Document Put Down On The Source's Panel Is The Source While The Query Pane Is In A Window Of Its Own
    [Documentation]    The panel then starts under the row and is outlined from there.
    [Tags]    p2
    Click At    ${QUERY_POP_X}    ${QUERY_POP_Y}
    Wait Until Window Exists    ${QUERY_WINDOW}
    Switch To Main Window
    Carry Row To    ${ROW_PEOPLE}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Outline Should Be Lit    @{SOURCE_AREA_NO_QUERY}
    Let Go And Look Away
    Wait Until Region Matches    @{SOURCE_PANEL_POPPED}    2 items    timeout=6

TC-WSP-411 A Web Address Put Down On The Source's Panel Is Loaded As The Source
    [Tags]    p1
    [Teardown]    Run Keywords    Stop Fixture Server    AND    Release And Close
    Close Jsonquery App
    ${base}=    Launch With Web Addresses    ${SERVED}    ${{ {"Sources/feed.url": "/valid.json"} }}
    Carry Row To    ${ROW_RATES}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Outline Should Be Lit    @{SOURCE_AREA}
    Carried Label Should Say    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}    Load .{0,2}feed.{0,2} ?from ?the ?web
    Let Go And Look Away
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    3 items    timeout=8
    Source Field Should Hold    ${base}/valid.json
