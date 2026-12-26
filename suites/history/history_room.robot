*** Settings ***
Documentation     The room the pane takes: beside the workspace at the other side, in a window that is narrow, with the panes of the main
...               view in windows of their own and with the Tools docked -- see docs/28_history.md.
Resource          ../../resources/history.resource
Resource          ../../resources/mcp.resource
Force Tags        history    room
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Teardown     Close Jsonquery App

*** Variables ***
# The clock is as far from the right edge of the window whatever its width (docked, the 🗗 is right of it too).
${CLOCK_FROM_RIGHT}       ${{ 1200 - int($HS_CLOCK_X) }}

*** Test Cases ***
TC-HIS-160 The Workspace And The History Are Both There, One At Each Side
    [Tags]    p1
    Launch With History    jq:.alpha    settings=${HS_BOTH}    workspace=${STANDARD}
    Pane Should Be Open
    History Should Be Shown
    List Should Show    logins
    Entry Should Read    0    alpha
    Double Click Entry    0
    Box Should Hold    .alpha
    Double Click Row    ${ROW_LOGINS}
    Box Should Hold    ${LOGINS_TEXT}

TC-HIS-161 In A Window Narrower Than 1100 The Workspace Folds While The History Is Shown, And Comes Back
    [Tags]    p1
    Launch With History    jq:.alpha    settings=${HS_BOTH}    workspace=${STANDARD}
    Resize Window    JsonQuery    1000    800
    Sleep    0.6s
    Region Should Not Contain Text    0    8    300    20    Workspace
    Wait Until Keyword Succeeds    5x    0.5s    Region Should Contain Text    750    6    130    22    History
    Click At    ${{ 1000 - $CLOCK_FROM_RIGHT }}    789
    Sleep    0.6s
    Pane Should Be Open
    Region Should Not Contain Text    750    6    130    22    History
    Click At    ${{ 1000 - $CLOCK_FROM_RIGHT }}    789
    Sleep    0.6s
    Region Should Not Contain Text    0    8    300    20    Workspace
    Resize Window    JsonQuery    1200    800
    Sleep    0.6s
    Pane Should Be Open
    History Should Be Shown

TC-HIS-162 In A Window Narrower Than 900 The Pane Is Its Strip, Which Says Why, And It Is Back With The Room
    [Tags]    p1
    Launch With History    jq:.alpha
    Resize Window    JsonQuery    880    800
    Sleep    0.6s
    Region Should Not Contain Text    560    6    320    22    History
    Move Mouse To    ${{ 880 - 1200 + int($HS_STRIP_X) }}    ${HS_STRIP_Y}
    Wait Until Region Matches    400    4    480    60    window ?wider ?to ?show ?the ?history    timeout=6
    Click At    ${{ 880 - 1200 + int($HS_STRIP_X) }}    ${HS_STRIP_Y}
    Sleep    0.4s
    Region Should Not Contain Text    560    6    320    22    History
    Resize Window    JsonQuery    1200    800
    Sleep    0.6s
    History Should Be Shown
    Entry Should Read    0    alpha

TC-HIS-163 Source And Results Keep Their Shares Of What Is Left When The Pane Opens And Closes
    [Documentation]    Results begins in the middle of the main view: at 602 without the pane and at 474 with it.
    [Tags]    p1
    Launch On File    settings=${HS_KEPT_HIDDEN}
    Region Should Contain Text    604    133    80    20    Results
    Click Clock
    Wait Until Keyword Succeeds    5x    0.4s    Region Should Contain Text    475    133    80    20    Results
    Click Clock
    Wait Until Keyword Succeeds    5x    0.4s    Region Should Contain Text    604    133    80    20    Results

TC-HIS-164 The Query Pane In A Window Of Its Own Gets The Query That Is Opened
    [Tags]    p2
    Launch With History    jq:.alpha
    Click At    ${{ 1184 - 256 }}    38
    Wait Until Window Exists    JsonQuery — Query
    Double Click Entry    0
    Switch To Window    JsonQuery — Query
    Click At    300    100
    Sleep    0.3s
    Press Keys    ctrl    a
    Press Keys    ctrl    c
    Clipboard Should Be    .alpha

TC-HIS-165 With The Tools Docked The Pane Is Beside Every Page, With The Same Rows
    [Tags]    p1    docked
    Launch With History    jq:.alpha    settings={"tools": "docked", "history": {"pane": "open", "keep": true}}
    FOR    ${tab}    IN    merge    format    diff    patch    validate    create
        Show Docked Tab    ${tab}
        Without Layout Shift    Wait Until Region Contains Text    950    29    130    22    History    timeout=5
        Without Layout Shift    Region Should Show Text    948    109    250    40    alpha
    END

TC-HIS-166 The Clock Shows And Hides The Pane In Front Of A Tool's Page
    [Tags]    p2    docked
    Launch With History    jq:.alpha    settings={"tools": "docked", "history": {"pane": "open", "keep": true}}
    Show Docked Tab    format
    Without Layout Shift    Click At    1030    789
    Sleep    0.5s
    Without Layout Shift    Region Should Not Contain Text    950    29    130    22    History
    Without Layout Shift    Click At    1030    789
    Sleep    0.5s
    Without Layout Shift    Region Should Contain Text    950    29    130    22    History
    Docked Tab Should Be Selected    format

TC-HIS-167 The Build Without The MCP Server Has The Clock In The Plug's Place
    [Tags]    p2    undocked-only
    Launch Jsonquery App    build=nomcp
    Click At    1095    789
    History Should Be Shown

TC-HIS-168 The Pane Can Be Dragged To Half Of The Window, And Beside The Workspace As Far As Leaves 400 Between Them
    [Documentation]    To x 600; and, the workspace being 256 wide, to x 656.
    [Tags]    p2
    Launch With History    jq:.alpha
    Mouse Down At    ${HS_LEFT}    400
    Move Mouse Slowly To    100    400
    Mouse Up
    Look Away
    Sleep    0.5s
    Region Should Contain Text    604    6    130    22    History
    Close Jsonquery App
    Launch With History    jq:.alpha    settings=${HS_BOTH}
    Mouse Down At    ${HS_LEFT}    400
    Move Mouse Slowly To    300    400
    Mouse Up
    Look Away
    Sleep    0.5s
    Region Should Contain Text    660    6    130    22    History
    Region Should Contain Text    256    133    70    20    Source
    Pane Should Be Open
