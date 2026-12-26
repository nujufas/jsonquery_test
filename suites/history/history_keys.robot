*** Settings ***
Documentation     Ctrl+Up and Ctrl+Down in the query box: the query that ran before, and the one after it -- see docs/28_history.md. After
...               the newest comes what was in the box when the walk began.
Resource          ../../resources/history.resource
Force Tags        history    keys
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Teardown     Close Jsonquery App

*** Variables ***
@{THREE}                  jq:.third    file:/nowhere/budget.json    jq:.second    jq:.first

*** Test Cases ***
TC-HIS-090 Ctrl+Up Goes Back Query By Query, Ctrl+Down Comes Forward Again, And The Draft Is At The End
    [Documentation]    Files are not stepped to. The oldest and the draft are ends: a step past them changes nothing.
    [Tags]    p1
    Launch With History    @{THREE}
    Put In Box    .draft
    Step    up
    Box Should Hold    .third
    Step    up
    Box Should Hold    .second
    Step    up
    Box Should Hold    .first
    Step    up    3
    Box Should Hold    .first
    Step    down
    Box Should Hold    .second
    Step    down
    Box Should Hold    .third
    Step    down
    Box Should Hold    .draft
    Step    down    2
    Box Should Hold    .draft

TC-HIS-091 The Keys Work While The Pane Is Not Shown
    [Tags]    p1
    Launch With History    @{THREE}    settings=${HS_KEPT_HIDDEN}
    Put In Box    .draft
    Step    up    2
    Box Should Hold    .second
    History Should Not Be Shown

TC-HIS-092 The Keys Work With An Empty Box, Which Comes Back Empty
    [Tags]    p2
    Launch With History    @{THREE}
    Click At    ${HS_QUERY_X}    ${HS_QUERY_Y}
    Step    up
    Box Should Hold    .third
    Step    down
    Query Box Should Be Empty

TC-HIS-093 A Query That Has Just Run Is Not Stepped To Again: The First Step Is The One Before It
    [Tags]    p1
    Launch On File
    Run In Box    .[0]
    Run In Box    .[1]
    Step    up
    Box Should Hold    .[0]
    Step    down
    Box Should Hold    .[1]

TC-HIS-094 A Query That Is Changed After A Step Is A New Draft
    [Documentation]    The walk begins again from the newest, and what was typed comes back after it.
    [Tags]    p1
    Launch With History    @{THREE}
    Put In Box    .draft
    Step    up    2
    Box Should Hold    .second
    Type Text    x
    Box Should Hold    .secondx
    Step    up
    Box Should Hold    .third
    Step    down
    Box Should Hold    .secondx

TC-HIS-095 A Step Does Not Run The Query, And Ctrl+Enter Runs The One That Is Stepped To
    [Tags]    p1
    ${file}=    Launch On File    jq:.[1].name    jq:.[0].name
    Click At    ${HS_QUERY_X}    ${HS_QUERY_Y}
    Step    up    2
    Box Should Hold    .[0].name
    Region Should Not Contain Text    @{HS_RESULTS}    Ada
    History File Should Go On Holding    file:${file}    jq:.[1].name    jq:.[0].name
    Run What Is In The Box
    Results Text Should Be    Ada
    History File Should Hold    jq:.[0].name    file:${file}    jq:.[1].name

TC-HIS-096 A Step Brings The Language Of The Query, And The Draft Its Own
    [Tags]    p1
    Launch With History    jmespath:length    jq:.first
    Put In Box    .draft
    Engine Should Be Picked    auto
    Step    up
    Box Should Hold    length
    Engine Should Be Picked    jmespath
    Step    up
    Box Should Hold    .first
    Engine Should Be Picked    auto
    Step    down    2
    Box Should Hold    .draft
    Engine Should Be Picked    auto

TC-HIS-097 The Plain Arrows Move The Cursor In A Query Of More Lines, As They Did
    [Tags]    p1
    Launch With History    @{THREE}
    Put In Box    .one\n| .two
    Press Key    up
    Type Text    x
    ${box}=    Read Box
    Should Match Regexp    ${box}    ^\\.o?n?e?x.*\n\\| \\.two$    msg=The arrow did not go to the line above: ${box}

TC-HIS-098 The Keys Do Nothing While The Keyboard Is Elsewhere
    [Documentation]    In the filter of the pane, and in the Source field.
    [Tags]    p1
    Launch With History    @{THREE}
    Put In Box    .draft
    Click At    ${HS_FILTER_X}    ${HS_FILTER_Y}
    Step    up    2
    Click At    300    11
    Step    up    2
    Box Should Hold    .draft

TC-HIS-099 The Cursor Is At The End Of The Query That Is Stepped To
    [Tags]    p2
    Launch With History    @{THREE}
    Click At    ${HS_QUERY_X}    ${HS_QUERY_Y}
    Step    up
    Type Text    y
    Box Should Hold    .thirdy

TC-HIS-100 A Step With No History Leaves The Box As It Is
    [Tags]    p2
    Launch Jsonquery App    settings=${HS_OPEN}
    Put In Box    .draft
    Step    up    2
    Step    down
    Box Should Hold    .draft

TC-HIS-101 A Step With The List Of Suggestions Open Closes It And Puts The Query In
    [Documentation]    Typing `.n` opens the list of the names of the document; the plain arrows walk it, and Ctrl+Up does not.
    [Tags]    p2
    Launch On File    jq:.[1].name
    Click At    ${HS_QUERY_X}    ${HS_QUERY_Y}
    Type Text    .[].n
    Sleep    0.6s
    Step    up
    Box Should Hold    .[1].name
    Step    down
    Box Should Hold    .[].n

TC-HIS-102 The Keys Work In The Query Pane's Own Window
    [Tags]    p2
    Launch With History    @{THREE}
    Click At    ${{ 1184 - 256 }}    38
    Wait Until Window Exists    JsonQuery — Query
    Switch To Window    JsonQuery — Query
    Click At    300    100
    Sleep    0.3s
    Step    up    2
    Press Keys    ctrl    a
    Press Keys    ctrl    c
    Clipboard Should Be    .second

*** Keywords ***
Read Box
    Set Clipboard    nothing was copied
    Press Keys    ctrl    a
    Press Keys    ctrl    c
    Sleep    0.4s
    ${text}=    Get Clipboard
    RETURN    ${text}
