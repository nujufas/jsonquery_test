*** Settings ***
Documentation     The strip that the folded history is, at the right edge as the workspace's is at the left -- see docs/28_history.md; and
...               that a new user sees neither the pane nor the strip: the history is there when its clock is clicked.
Resource          ../../resources/history_tools.resource
Force Tags        history    history-strip
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Teardown     Close Jsonquery App

*** Variables ***
${FOLDED}           {"history": {"pane": "collapsed", "keep": true}}

*** Test Cases ***
TC-HIS-270 A New User Has Neither The Pane Nor The Strip, Nothing Is Kept, And The Clock Is Dim
    [Tags]    p1
    ${dir}=    Make Files    people=[{"name": "Ada"}]
    ${args}=    Create List    ${dir}/people.json
    Launch Jsonquery App    args=${args}
    Look Away
    History Should Not Be Shown
    Strip Should Not Be There
    Clock Should Be Dim
    Run In Box    .[0].name
    History File Should Not Be There
    Strip Should Not Be There

TC-HIS-271 The Strip Is There Again The Next Time The App Is Started, And Its Arrow Opens The Pane
    [Tags]    p1
    Launch With History    jq:.alpha
    Click At    ${HS_HIDE_X}    ${HS_HEADER_Y}
    Setting Becomes    history.pane    collapsed
    Start Again
    Look Away
    Strip Should Be Shown
    Clock Should Be Bright
    Click At    ${HS_STRIP_X}    ${HS_STRIP_Y}
    Look Away
    History Should Be Shown
    History Should Show    alpha
    Setting Becomes    history.pane    open

TC-HIS-272 The Clock Puts The Strip Away, And The Next Click Shows The Pane
    [Tags]    p1
    Launch With History    jq:.alpha    settings=${FOLDED}
    Strip Should Be Shown
    Run Keyword And Expect Error    Nothing as bright as*    Get Ink Bounds    1178    135    14    15    threshold=60
    Click Clock
    Strip Should Not Be There
    Clock Should Be Dim
    Click Clock
    History Should Be Shown
    Clock Should Be Bright

TC-HIS-273 The Strip's Arrow And Its Clock Say What They Are
    [Tags]    p2
    Launch With History    jq:.alpha    settings=${FOLDED}
    Move Mouse To    ${HS_STRIP_X}    ${HS_STRIP_Y}
    Wait Until Region Matches    850    4    350    60    Show ?the ?history    timeout=6
    Move Mouse To    ${HS_STRIP_X}    31
    Wait Until Region Matches    700    20    500    70    History.*queries ?and ?tools ?you ?ran    timeout=6

TC-HIS-274 What Runs While The Pane Is Folded Is In The List When It Is Opened
    [Tags]    p1
    ${file}=    Launch On File    settings=${FOLDED}
    Run In Box    .[0].name
    History File Should Hold    jq:.[0].name    file:${file}
    Strip Should Be Shown
    Click At    ${HS_STRIP_X}    ${HS_STRIP_Y}
    Look Away
    Entry Should Read    0    name    people

TC-HIS-275 The Results Have The Room That The Folded Pane Gives Back
    [Documentation]    Results begins at 474 beside the pane and at about 589 beside the strip.
    [Tags]    p2
    Launch On File
    Region Should Contain Text    475    133    80    20    Results
    Click At    ${HS_HIDE_X}    ${HS_HEADER_Y}
    Look Away
    Wait Until Keyword Succeeds    5x    0.4s    Region Should Contain Text    588    133    80    20    Results

TC-HIS-276 The Two Strips Are One At Each Side, And Each Opens Its Own
    [Tags]    p1
    Launch With History    jq:.alpha    settings={"history": {"pane": "collapsed", "keep": true}, "workspace": {"pane": "collapsed"}}
    Strip Should Be Shown
    Get Ink Bounds    2    2    22    40    threshold=60
    Click At    ${HS_STRIP_X}    ${HS_STRIP_Y}
    Look Away
    History Should Be Shown
    Setting Becomes    workspace.pane    collapsed
    Click At    13    ${HS_STRIP_Y}
    Setting Becomes    workspace.pane    open
    Region Should Contain Text    0    6    200    22    Workspace

TC-HIS-277 The Strip Is Beside The Page Of Every Tool When The Tools Are Docked, And Opens The Pane There
    [Tags]    p1    docked
    Launch With History    jq:.alpha    settings={"tools": "docked", "history": {"pane": "collapsed", "keep": true}}
    FOR    ${tab}    IN    merge    format    diff    patch    validate    create
        Show Docked Tab    ${tab}
        Without Layout Shift    Get Ink Bounds    1176    25    22    40    threshold=60
    END
    Without Layout Shift    Click At    ${HS_STRIP_X}    33
    Without Layout Shift    Wait Until Region Contains Text    950    29    130    22    History    timeout=5
    Docked Tab Should Be Selected    create

*** Keywords ***
Strip Should Not Be There
    [Documentation]    The main view goes to the window's edge: the Results' arrow, which is 26 further left beside the strip, is in
    ...    the corner of its header.
    Wait Until Keyword Succeeds    6x    0.4s    Get Ink Bounds    1178    135    14    15    threshold=60
