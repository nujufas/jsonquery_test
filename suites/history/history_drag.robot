*** Settings ***
Documentation     A row carried out of the history and put down where it belongs, as an item of the workspace is: the place is outlined
...               while the row is over it, the label beside the pointer says what letting go would do, and let go anywhere else
...               nothing happens -- see docs/28_history.md. The mouse is the real one, as in workspace_carry.robot.
Resource          ../../resources/history.resource
Force Tags        history    drag
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Teardown     Release Stop And Close

*** Variables ***
# The places, with the pane open (left, top, right, bottom): the Query pane, the Source's row and its panel.
@{QUERY_PLACE}            0      24     944    126
@{SOURCE_ROW_PLACE}       0      0      944    24
@{SOURCE_PLACE}           0      126    471    777
${OVER_QUERY_X}           300
${OVER_QUERY_Y}           70
${OVER_SOURCE_X}          100
${OVER_SOURCE_Y}          400
${OVER_RESULTS_X}         520
${OVER_RESULTS_Y}         400
${DOCKED_KEPT}            {"tools": "docked", "history": {"pane": "open", "keep": true}}

*** Test Cases ***
TC-HIS-110 A Query Carried Onto The Query Pane Lights It, Is Said, And Is Put In The Box And Not Run
    [Tags]    p1
    ${file}=    Launch On File    jq:.[1].name
    Put In Box    .typed
    Outline Should Not Be Lit    @{QUERY_PLACE}
    Carry Entry To    1    ${OVER_QUERY_X}    ${OVER_QUERY_Y}
    Outline Should Be Lit    @{QUERY_PLACE}
    Outline Should Not Be Lit    @{SOURCE_PLACE}
    Carried Label Should Say    ${OVER_QUERY_X}    ${OVER_QUERY_Y}    Open .{0,3}.*name.{0,3} ?as ?the ?query
    Let Go
    Outline Should Not Be Lit    @{QUERY_PLACE}
    Box Should Hold    .[1].name
    Region Should Not Contain Text    @{HS_RESULTS}    Linus
    Entry Should Be Picked    1
    History File Should Go On Holding    file:${file}    jq:.[1].name

TC-HIS-111 A File Carried Onto The Source Panel Is Opened, And On The Source's Row As Well
    [Tags]    p1
    ${dir}=    Make Temp Directory
    Create File    ${dir}/fruit.json    {"fruit": "mango"}
    Create File    ${dir}/tree.json    {"tree": "larch"}
    Launch With History    file:${dir}/fruit.json    file:${dir}/tree.json
    Carry Entry To    1    ${OVER_SOURCE_X}    ${OVER_SOURCE_Y}
    Outline Should Be Lit    @{SOURCE_PLACE}
    Outline Should Not Be Lit    @{QUERY_PLACE}
    Carried Label Should Say    ${OVER_SOURCE_X}    ${OVER_SOURCE_Y}    Open .{0,3}tree.?json.{0,3} ?as ?the ?Source
    Let Go
    Wait Until Region Contains Text    @{HS_SOURCE}    larch    timeout=6
    History File Should Hold    file:${dir}/tree.json    file:${dir}/fruit.json
    Carry Entry To    1    300    12
    Outline Should Be Lit    @{SOURCE_ROW_PLACE}
    Let Go
    Wait Until Region Contains Text    @{HS_SOURCE}    mango    timeout=6

TC-HIS-112 A Web Address Is Loaded Where A File Is Opened, And Is Not Asked For Before It Is Let Go
    [Tags]    p1
    ${served}=    Create Dictionary    one.json={"fruit": "mango"}
    ${base}=    Serve These Files    ${served}
    Launch With History    url:${base}/one.json
    Carry Entry To    0    ${OVER_SOURCE_X}    ${OVER_SOURCE_Y}
    Carried Label Should Say    ${OVER_SOURCE_X}    ${OVER_SOURCE_Y}    Load .*from ?the ?web
    ${asked}=    Fixture Server Requests
    Should Be Empty    ${asked}
    Let Go
    Wait Until Region Contains Text    @{HS_SOURCE}    mango    timeout=6

TC-HIS-113 A Query Is Not Put Down On The Source, Nor A File On The Query Pane, Nor Either On The Results
    [Documentation]    Over a place that does not take it nothing is outlined, the label is the name alone, and let go nothing is done.
    [Tags]    p1
    ${dir}=    Make Temp Directory
    Create File    ${dir}/fruit.json    {"fruit": "mango"}
    Launch With History    jq:.alpha    file:${dir}/fruit.json
    Put In Box    .typed
    Carry Entry To    0    ${OVER_SOURCE_X}    ${OVER_SOURCE_Y}
    Nothing Should Be Offered    ${OVER_SOURCE_X}    ${OVER_SOURCE_Y}
    Let Go
    Carry Entry To    0    ${OVER_RESULTS_X}    ${OVER_RESULTS_Y}
    Nothing Should Be Offered    ${OVER_RESULTS_X}    ${OVER_RESULTS_Y}
    Let Go
    Carry Entry To    1    ${OVER_QUERY_X}    ${OVER_QUERY_Y}
    Nothing Should Be Offered    ${OVER_QUERY_X}    ${OVER_QUERY_Y}
    Let Go
    Carry Entry To    1    ${OVER_RESULTS_X}    ${OVER_RESULTS_Y}
    Nothing Should Be Offered    ${OVER_RESULTS_X}    ${OVER_RESULTS_Y}
    Let Go
    Box Should Hold    .typed
    Region Should Not Contain Text    @{HS_SOURCE}    mango
    History File Should Go On Holding    jq:.alpha    file:${dir}/fruit.json

TC-HIS-114 Escape While A Row Is Carried Puts It Down: Letting Go Afterwards Does Nothing
    [Tags]    p1
    Launch With History    jq:.alpha
    Put In Box    .typed
    Carry Entry To    0    ${OVER_QUERY_X}    ${OVER_QUERY_Y}
    Outline Should Be Lit    @{QUERY_PLACE}
    Press Key    escape
    Sleep    0.5s
    Outline Should Not Be Lit    @{QUERY_PLACE}
    Let Go
    Box Should Hold    .typed

TC-HIS-115 A Row That Is Carried Away And Back On The List Is Put Down As It Was
    [Documentation]    The list is in the order of when: nothing is moved in it.
    [Tags]    p2
    Launch With History    jq:.alpha    jq:.bravo
    Put In Box    .typed
    Carry Entry To    0    ${OVER_QUERY_X}    ${OVER_QUERY_Y}
    Move Mouse Slowly To    1080    300    duration=0.6
    Outline Should Not Be Lit    @{QUERY_PLACE}
    Let Go
    Box Should Hold    .typed
    History File Should Go On Holding    jq:.alpha    jq:.bravo

TC-HIS-116 A Long Query Is Its Beginning Beside The Pointer, And Whole In The Box
    [Tags]    p2
    ${query}=    Set Variable    .warehouse.shelves[] | select(.count > 100) | .products[] | .lastword
    Launch With History    jq:${query}
    Carry Entry To    0    100    ${OVER_QUERY_Y}
    Carried Label Should Say    100    ${OVER_QUERY_Y}    warehouse
    Region Should Not Contain Text    100    76    700    60    lastword
    Let Go
    Box Should Hold    ${query}

TC-HIS-117 A File Is Put In The Box Of A Tool's Page That It Is Let Go On, And In No Other
    [Documentation]    Validate Schema has two boxes. Over the lower one the label says `Open “rules.json” in the Schema box`.
    [Tags]    p1    docked
    ${dir}=    Make Temp Directory
    Create File    ${dir}/rules.json    {"title": "mango"}
    Launch With History    file:${dir}/rules.json    jq:.alpha    settings=${DOCKED_KEPT}
    Show Docked Tab    validate
    Without Layout Shift    Carry Entry On Page    0    200    590
    Without Layout Shift    Carried Label Should Say    200    590    Open .{0,3}rules.?json.{0,3} ?in ?the ?Schema ?box
    Without Layout Shift    Outline Should Be Lit    8    416    463    769
    Without Layout Shift    Outline Should Not Be Lit    8    54    463    407
    Let Go
    Without Layout Shift    Wait Until Region Contains Text    8    410    455    358    mango    timeout=6
    Without Layout Shift    Region Should Not Contain Text    8    56    455    340    mango
    Docked Tab Should Be Selected    validate

TC-HIS-118 A Query Let Go On A Tool's Page Is Opened On The Json Query Tab
    [Tags]    p2    docked
    Launch With History    jq:.alpha    settings=${DOCKED_KEPT}
    Show Docked Tab    format
    Without Layout Shift    Carry Entry On Page    0    200    400
    Without Layout Shift    Carried Label Should Say    200    400    Open .*as ?the ?query
    Let Go
    Docked Tab Should Be Selected    json
    Set Layout Shift    23
    Box Should Hold    .alpha

TC-HIS-119 A Press And A Small Move On A Row Is Not A Double Click, And A Carried Row Stays In The List
    [Tags]    p2
    Launch With History    jq:.alpha    jq:.bravo
    Carry Entry To    0    ${OVER_RESULTS_X}    ${OVER_RESULTS_Y}
    # (Dimmed while it is carried, and there.)
    ${ink}=    Get Ink Bounds    954    88    100    16    threshold=60
    Entry Should Read    1    bravo
    Let Go
    Entry Should Read    0    alpha
    Query Box Should Be Empty

*** Keywords ***
Carry Entry To
    [Documentation]    The button pressed on a row and the pointer taken to the point over half a second, the button kept down.
    [Arguments]    ${row}    ${x}    ${y}
    ${from}=    Entry Y    ${row}
    Mouse Down At    ${HS_ROW_X}    ${from}
    Move Mouse Slowly To    ${x}    ${y}    duration=0.6
    Sleep    0.2s

Carry Entry On Page
    [Documentation]    The same in front of a tool's page, whose points are the window's: the list is a row of tabs lower.
    [Arguments]    ${row}    ${x}    ${y}
    ${from}=    Entry Y    ${row}
    Mouse Down At    ${HS_ROW_X}    ${{ $from + 23 }}
    Move Mouse Slowly To    ${x}    ${y}    duration=0.6
    Sleep    0.2s

Let Go
    Mouse Up
    Sleep    0.8s
    Look Away

Nothing Should Be Offered
    [Arguments]    ${x}    ${y}
    Outline Should Not Be Lit    @{QUERY_PLACE}
    Outline Should Not Be Lit    @{SOURCE_PLACE}
    Carried Label Should Not Say    ${x}    ${y}    Open
    Carried Label Should Not Say    ${x}    ${y}    query

Release Stop And Close
    Run Keyword And Ignore Error    Mouse Up
    Stop Server And Close App
