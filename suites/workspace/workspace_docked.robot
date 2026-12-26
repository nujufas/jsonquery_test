*** Settings ***
Documentation     The workspace pane with the Tools docked in the main window as tabs: the pane is under the row of
...               tabs, and its chips stay as the user picked them whatever page is in front; a document opened from
...               it goes to the page in front (workspace_docked_open.robot) -- see docs/25_workspace.md and
...               docs/22_tools_docked.md.
Resource          ../../resources/workspace.resource
Resource          ../../resources/docked.resource
Library           OperatingSystem
Force Tags        workspace    docked
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Setup        Launch Docked Workspace
Test Teardown     Close Jsonquery App

*** Variables ***
# The chips are at y=81 of the pane, which is under the row of tabs (23 high): 104 in the window.
${CHIPS_Y_DOCKED}         104
${DOCKED_AND_OPEN}        {"tools": "docked", "workspace": {"pane": "open"}}
# The page of a tool in the main window with the pane open: the box of the Format page is at the right of the pane (the first
# line of what is in it is at the top left of the box), and the status line of the page is at the foot of the window.
${PAGE_BOX_X}             500
${PAGE_BOX_Y}             400
@{PAGE_BOX_TOP}           264    76     430    24
@{PAGE_STATUS}            36     779    964    20
# The window the pane is in front of, with the page of a tool: where a query carried out of the list could be put down if the
# Query pane were there. The pane's rows are under the row of tabs, as ever, so the library's move of 23 is on while they are used.
${QUERY_PANE_X}           600
${QUERY_PANE_Y}           80

*** Test Cases ***
TC-WSP-210 With The Tools Docked The Pane Is Under The Row Of Tabs
    [Tags]    p1
    Row Of Tabs Should Be There
    Without Layout Shift    Region Should Contain Text    0    31    140    20    Workspace
    Without Layout Shift    New Folder Icon Should Be At    ${WS_NEWFOLDER_ICON_LEFT}    35

TC-WSP-211 The Chips Stay As They Are Whatever Page Comes In Front
    [Documentation]    Only the user picks a chip: Validate, Patch and the Json Query tab coming in front leave All picked, and
    ...    leave a chip the user picked as it is.
    [Tags]    p1
    Without Layout Shift    Chip Should Be Picked    ${WS_CHIP_ALL_X}
    Show Docked Tab    validate
    Without Layout Shift    Chip Should Be Picked    ${WS_CHIP_ALL_X}
    Without Layout Shift    Chip Should Not Be Picked    ${WS_CHIP_SCHEMAS_X}
    Show Docked Tab    patch
    Without Layout Shift    Chip Should Be Picked    ${WS_CHIP_ALL_X}
    Without Layout Shift    Chip Should Not Be Picked    ${WS_CHIP_PATCHES_X}
    Without Layout Shift    Click At    ${WS_CHIP_QUERIES_X}    ${CHIPS_Y_DOCKED}
    Sleep    0.6s
    Show Docked Tab    validate
    Without Layout Shift    Chip Should Be Picked    ${WS_CHIP_QUERIES_X}
    Show Docked Tab    json
    Without Layout Shift    Chip Should Be Picked    ${WS_CHIP_QUERIES_X}

TC-WSP-347 A Schema Opened From The List Brings Validate Forward And Leaves The Chips As They Were
    [Documentation]    A schema goes to Validate's Schema box and its page comes in front; the list is not narrowed to the
    ...    schemas by that.
    [Tags]    p1
    Show Docked Tab    json
    Set Layout Shift    ${DY}
    Double Click Row    ${ROW_ORDERS}
    Docked Tab Should Be Selected    validate
    Without Layout Shift    Chip Should Be Picked    ${WS_CHIP_ALL_X}
    Without Layout Shift    Chip Should Not Be Picked    ${WS_CHIP_SCHEMAS_X}
    List Should Show    scratch    orders

TC-WSP-212 A Chip That Was Picked By Hand Stays While The Same Page Is In Front
    [Tags]    p2
    Show Docked Tab    validate
    Without Layout Shift    Click At    ${WS_CHIP_QUERIES_X}    ${CHIPS_Y_DOCKED}
    Sleep    0.6s
    Without Layout Shift    Chip Should Be Picked    ${WS_CHIP_QUERIES_X}
    Sleep    1.0s
    Without Layout Shift    Chip Should Be Picked    ${WS_CHIP_QUERIES_X}

TC-WSP-279 With The Page Of A Tool In Front The Status Bar Has The Button First And The Text Of The Page After It
    [Documentation]    The Format page says how long it took, in the status bar, as the Json Query tab says its own there: after the
    ...    button, which is where it is with every tab in front.
    [Tags]    p1
    Show Docked Tab    format
    Paste In Page Box    {"b":1,"a":2}
    Press Keys    ctrl    enter
    Wait Until Keyword Succeeds    8x    0.5s    Region Should Contain Text    @{PAGE_STATUS}    Formatted in
    Move Mouse To    600    300
    docked.Icon Should Be At    ${SB_WORKSPACE_X}    ${SB_Y}
    ${left}    ${top}    ${right}    ${bottom}=    Without Layout Shift    Get Ink Bounds    33    779    300    18    threshold=100
    Should Be True    7 <= ${left} <= 11    msg=The text of the page begins ${left} points on from 33, not at 41
    Show Docked Tab    json
    docked.Icon Should Be At    ${SB_WORKSPACE_X}    ${SB_Y}

TC-WSP-280 With The Page Of A Tool In Front A Query File Dropped On The Window Is The Page's And Not The Query Box's
    [Documentation]    The page has its own boxes, which take the files dropped on the window; the query box, which is behind it, does
    ...    not. (The name of the file is the same as for the Json Query tab: .jq.)
    [Tags]    p1
    Show Docked Tab    format
    ${folder}=    Make Temp Directory
    Create File    ${folder}${/}platypus.jq    .platypus_count
    Drop Files On Window    600    400    ${folder}${/}platypus.jq
    Wait Until Keyword Succeeds    8x    0.5s    Without Layout Shift    Region Should Contain Text    @{PAGE_BOX_TOP}    platypus
    Show Docked Tab    json
    Query Box Should Be Empty

TC-WSP-281 With The Page Of A Tool In Front A Query Carried Out Of The List Is Opened On The Page, Which Brings The Query Tab Forward
    [Documentation]    The Query pane is the Json Query tab's, and a query belongs there: put down on the page of a tool, the whole page is
    ...    outlined, the label says it would be opened as the query, and let go the Json Query tab is shown with the query in its box.
    [Tags]    p1
    Show Docked Tab    format
    Set Layout Shift    ${DY}
    ${index}=    Workspace Index
    Carry Row To    ${ROW_LOGINS}    ${QUERY_PANE_X}    ${QUERY_PANE_Y}
    Without Layout Shift    Outline Should Be Lit    256    23    1200    777
    ${at}=    Evaluate    ${QUERY_PANE_Y} + ${DY}
    Without Layout Shift    Carried Label Should Say    ${QUERY_PANE_X}    ${at}    Open .{0,2}[lI|1]ogins.{0,2} ?as ?the ?query
    Mouse Up
    Sleep    0.8s
    Move Mouse To    600    400
    Docked Tab Should Be Selected    json
    Show Docked Tab    json
    Query Box Should Hold    ${LOGINS_TEXT}
    Workspace Files Should Not Have Changed    ${index}

TC-WSP-282 A Query Opened From The List While The Page Of A Tool Is In Front Brings The Json Query Tab Forward
    [Documentation]    The Query pane is the Json Query tab's: a double click on a query shows that tab and puts the query in its
    ...    box, in its language.
    [Tags]    p1
    Show Docked Tab    format
    Set Layout Shift    ${DY}
    Double Click Row    ${ROW_LOGINS}
    Docked Tab Should Be Selected    json
    Query Box Should Hold    ${LOGINS_TEXT}
    Engine Chip Should Be Selected    jmespath

TC-WSP-336 With The Tools Docked The URLs Chip Is Where It Is Under The Row Of Tabs And Narrows The List
    [Documentation]    The sixth chip is at the same x as in the window with the Tools in a window of their own, and picked it has the web addresses only.
    [Tags]    p2
    Close Jsonquery App
    Launch Jsonquery App    settings=${DOCKED_AND_OPEN}    workspace=${WITH_URLS}
    Sleep    0.8s
    Without Layout Shift    Chip Should Be Picked    ${WS_CHIP_ALL_X}
    Without Layout Shift    Chip Should Not Be Picked    ${WS_CHIP_URLS_X}
    Without Layout Shift    Click At    ${WS_CHIP_URLS_X}    ${CHIPS_Y_DOCKED}
    Sleep    0.6s
    Without Layout Shift    Chip Should Be Picked    ${WS_CHIP_URLS_X}
    Without Layout Shift    Chip Should Not Be Picked    ${WS_CHIP_ALL_X}
    List Should Show    rates    weather
    List Should Not Show    scratch    orders    data

TC-WSP-337 A Web Address Opened From The List While The Page Of A Tool Is In Front Brings The Json Query Tab Forward And Loads It
    [Documentation]    The Query pane is the Json Query tab's: a double click on a web address shows that tab and loads the address as the Source (as a
    ...    query is put in the box, TC-WSP-282): the server it names is asked once, for the path of the address.
    [Tags]    p1
    [Teardown]    Stop Server And Close App
    Close Jsonquery App
    ${base}=    Serve These Files    ${SERVED}
    ${text}=    Shortcut Text    ${base}/valid.json
    ${files}=    Evaluate    {**$STANDARD, "Sources/feed.url": $text}
    Launch Jsonquery App    settings=${DOCKED_AND_OPEN}    workspace=${files}
    Sleep    0.8s
    Show Docked Tab    format
    Set Layout Shift    ${DY}
    Double Click Row    ${ROW_RATES}
    Docked Tab Should Be Selected    json
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    3 items    timeout=8
    Source Field Should Hold    ${base}/valid.json
    Fixture Server Should Have Been Asked For    /valid.json

*** Keywords ***
Paste In Page Box
    [Documentation]    The box of the page that is in front holds `text` (pasted).
    [Arguments]    ${text}
    Set Clipboard    ${text}
    Without Layout Shift    Click At    ${PAGE_BOX_X}    ${PAGE_BOX_Y}
    Sleep    0.2s
    Press Keys    ctrl    a
    Press Keys    ctrl    v
    Sleep    0.3s

Launch Docked Workspace
    Launch Jsonquery App    settings=${DOCKED_AND_OPEN}    workspace=${STANDARD}
    Sleep    0.8s

Chip Should Be Picked
    [Arguments]    ${x}
    ${left}=    Evaluate    int(${x}) - 18
    Region Should Contain Color    ${left}    ${{ ${CHIPS_Y_DOCKED} - 8 }}    36    16    0    92    128    tolerance=10
    ...    msg=The chip at ${x} is not picked

Chip Should Not Be Picked
    [Arguments]    ${x}
    ${left}=    Evaluate    int(${x}) - 18
    Region Should Not Contain Color    ${left}    ${{ ${CHIPS_Y_DOCKED} - 8 }}    36    16    0    92    128    tolerance=10
    ...    msg=The chip at ${x} is picked
