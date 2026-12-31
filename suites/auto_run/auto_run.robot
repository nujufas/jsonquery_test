*** Settings ***
Documentation     *Auto-run*, the ⚡ beside Run: the query runs as it is typed -- see docs/29_auto_run.md. Off until it is turned on. A
...               query runs a third of a second after the last key; while what is typed cannot be read the results stay and the
...               status bar says why; and only a query that was left alone for three seconds is put in the history.
Resource          ../../resources/history.resource
Variables         ../../resources/themes.py
Force Tags        auto-run
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Teardown     Close Jsonquery App

*** Variables ***
${PEOPLE}           [{"name": "Ada", "age": 36}, {"name": "Linus", "age": 28}]
${ON}               {"auto_run": true, "history": {"keep": true}}
${OFF}              {"history": {"keep": true}}
# The ⚡, right after Run: its middle, and the inside of the button.
${BOLT_X}           178
${BOLT_Y}           39
@{BOLT}             171    32     14     14
@{RESULTS_TREE}     604    156    590    400
# The status bar without the pane: the whole of it but the buttons at the right.
@{STATUS}           36     777    990    23

*** Test Cases ***
TC-AUT-001 It Is Off Until It Is Turned On: What Is Typed Waits For Run
    [Tags]    p1
    Launch On People    settings=${NONE}
    Auto-run Should Be Off
    Type In The Box    .[0].name
    Sleep    1.5s
    Status Should Not Say A Query Ran
    Press Keys    ctrl    enter
    Results Should Show    Ada

TC-AUT-002 Turned On, What Is In The Box Runs At Once, And It Is Kept For The Next Start
    [Tags]    p1
    Launch On People
    Type In The Box    .[1].name
    Click The Bolt
    Results Should Show    Linus
    Auto-run Should Be On
    Setting Becomes    auto_run    ${True}
    Start Again
    Auto-run Should Be On

TC-AUT-003 A Query Runs As It Is Typed, Without Ctrl+Enter
    [Tags]    p1
    Launch On People    settings=${ON}
    Type In The Box    .[0].name
    Results Should Show    Ada
    Type More    ${SPACE}| length
    Results Should Show    3

TC-AUT-004 While What Is Typed Cannot Be Read The Results Stay And The Reason Is Said, And It Goes On When It Can
    [Tags]    p1
    Launch On People    settings=${ON}
    Type In The Box    .[].name
    Results Should Show    Linus
    Type More    ${SPACE}| (
    Wait Until Region Matches    @{STATUS}    error.*never ?closed    timeout=5
    Region Should Contain Text    @{RESULTS_TREE}    Linus
    Type More    length)
    Results Should Show    5
    Wait Until Keyword Succeeds    5x    0.4s    Region Should Not Contain Text    @{STATUS}    never

TC-AUT-005 Turned Off, Nothing Runs By Itself Any More
    [Tags]    p1
    Launch On People    settings=${ON}
    Type In The Box    .[0].name
    Results Should Show    Ada
    Click The Bolt
    Auto-run Should Be Off
    Type In The Box    .[1].name
    Sleep    1.5s
    Region Should Contain Text    @{RESULTS_TREE}    Ada
    Region Should Not Contain Text    @{RESULTS_TREE}    Linus
    Setting Becomes    auto_run    ${None}

TC-AUT-006 With No Document Nothing Runs, And The Query Runs On The One That Is Opened
    [Tags]    p1
    Launch Jsonquery App    settings=${ON}
    Type In The Box    .[0].name
    Sleep    1s
    Status Should Not Say A Query Ran
    ${dir}=    Make Temp Directory
    Create File    ${dir}/one.json    [{"name": "Grace"}]
    Drop Files On Window    300    400    ${dir}/one.json
    Results Should Show    Grace

TC-AUT-007 Another Document Is Asked The Same Query At Once
    [Tags]    p1
    Launch On People    settings=${ON}
    Type In The Box    .[0].name
    Results Should Show    Ada
    ${dir}=    Make Temp Directory
    Create File    ${dir}/one.json    [{"name": "Grace"}]
    Drop Files On Window    300    400    ${dir}/one.json
    Results Should Show    Grace

TC-AUT-008 Another Language For The Same Text Runs It Again
    [Documentation]    `name` is a member in JMESPath and nothing in jq.
    [Tags]    p1
    Launch On People    settings=${ON}
    Type In The Box    [0].name
    Click At    ${{ 888 + 256 }}    39
    Results Should Show    Ada
    Click At    ${{ 746 + 256 }}    39
    Wait Until Region Matches    @{STATUS}    error|jq    timeout=5

TC-AUT-009 An Empty Box Runs Nothing And Leaves The Results
    [Tags]    p2
    Launch On People    settings=${ON}
    Type In The Box    .[0].name
    Results Should Show    Ada
    Press Keys    ctrl    a
    Press Key    delete
    Sleep    1.2s
    Region Should Contain Text    @{RESULTS_TREE}    Ada
    Region Should Not Contain Text    @{STATUS}    error

TC-AUT-010 Only A Query That Is Left Alone Is Put In The History, And Not What Was Typed On The Way To It
    [Documentation]    Each of the first two ran, as the results show, and was typed on within the three seconds.
    [Tags]    p1    history
    ${file}=    Launch On People    settings=${ON}
    Type In The Box    .[0]
    Results Should Show    2 keys
    Type More    .name
    Results Should Show    Ada
    History File Should Hold    file:${file}
    History File Should Hold    jq:.[0].name    file:${file}    timeout=8
    History File Should Go On Holding    jq:.[0].name    file:${file}

TC-AUT-011 A Query That Cannot Be Read Is Not Put In The History However Long It Is Left
    [Tags]    p1    history
    ${file}=    Launch On People    settings=${ON}
    Type In The Box    .[0] | (
    Wait Until Region Matches    @{STATUS}    never ?closed    timeout=5
    History File Should Go On Holding    file:${file}    seconds=4

TC-AUT-012 Run And Ctrl+Enter Put The Query In The History At Once
    [Tags]    p1    history
    ${file}=    Launch On People    settings=${ON}
    Type In The Box    .[0].age
    Press Keys    ctrl    enter
    History File Should Hold    jq:.[0].age    file:${file}    timeout=1.5

TC-AUT-013 Stepping Through The History Runs Each Query And Leaves Their Order As It Is
    [Tags]    p1    history
    ${text}=    History Json    jq:.[0].name    jq:.[1].name    jq:.[1].age
    ${home}=    Create Dictionary    history.json=${text}
    ${file}=    Launch On People    settings=${ON}    home_files=${home}
    Click At    600    80
    Step    up
    Results Should Show    Ada
    Step    up
    Results Should Show    Linus
    History File Should Go On Holding    file:${file}    jq:.[0].name    jq:.[1].name    jq:.[1].age    seconds=4
    Step    up
    Results Should Show    28
    Step    down    2
    Results Should Show    Ada

TC-AUT-014 A Query Opened From The History Pane Runs By Itself
    [Tags]    p1    history
    ${file}=    Launch On File    jq:.[1].name    settings={"auto_run": true, "history": {"pane": "open", "keep": true}}
    Double Click Entry    1
    Wait Until Region Contains Text    @{HS_RESULTS}    Linus    timeout=6

TC-AUT-015 A Slow Query Says It Is Running And Has Cancel, And What Is Typed Next Takes Its Place
    [Tags]    p1
    Launch On People    settings=${ON}
    Type In The Box    range(900000000) | select(. % 100000 == 7)
    Wait Until Region Contains Text    50    28    180    22    Cancel    timeout=6
    Type In The Box    .[0].name
    Results Should Show    Ada
    Wait Until Region Contains Text    50    28    180    22    Run    timeout=5

TC-AUT-016 Cancel Stops A Slow Query, Which Does Not Begin Again By Itself
    [Tags]    p1
    Launch On People    settings=${ON}
    Type In The Box    range(900000000) | select(. % 100000 == 7)
    Wait Until Region Contains Text    50    28    180    22    Cancel    timeout=6
    Click Text In Region    50    28    180    22    Cancel
    Wait Until Region Contains Text    50    28    180    22    Run    timeout=5
    Sleep    1.5s
    Region Should Not Contain Text    50    28    180    22    Cancel

TC-AUT-017 It Works In The Query Pane's Own Window, And Its Icon Is There
    [Tags]    p1    history
    ${file}=    Launch On People    settings=${ON}
    Click At    1184    38
    Wait Until Window Exists    JsonQuery — Query
    Switch To Window    JsonQuery — Query
    Click At    300    100
    Type Text    .[1].name    interval=0.03
    # (The main window is left alone until it is there: an event of its own would run the query as well.)
    History File Should Hold    jq:.[1].name    file:${file}    timeout=8
    ${x}    ${y}=    Find Text In Region    0    0    250    60    Run
    Get Ink Bounds    ${{ int($BOLT_X) - 7 }}    ${{ int($y) - 7 }}    14    14    threshold=150
    Switch To Main Window
    Wait Until Region Contains Text    604    50    590    200    Linus    timeout=8

TC-AUT-018 Where The Row Is Narrow The Icon Is Still Beside Run, And Works
    [Documentation]    A window of 900 with the history at half of it.
    [Tags]    p2
    Launch On People    settings={"history": {"pane": "open", "keep": true, "width": 450}}
    Resize Window    JsonQuery    900    800
    Sleep    0.6s
    Auto-run Should Be Off
    Click The Bolt
    Setting Becomes    auto_run    ${True}

TC-AUT-019 It Says What It Does On Hover
    [Tags]    p2
    Launch On People
    Move Mouse To    ${BOLT_X}    ${BOLT_Y}
    Wait Until Region Matches    172    54    230    38    (?s)Auto.?run.*runs ?the ?query ?as ?you ?type.*Off.*click ?to ?turn ?on    timeout=6
    Click The Bolt
    Move Mouse To    ${BOLT_X}    ${BOLT_Y}
    Wait Until Region Matches    172    54    230    38    (?s)Auto.?run.*On.*click ?to ?turn ?off    timeout=6

TC-AUT-020 With The Workspace Shown The Icon Is Between Run And The Button That Saves
    [Tags]    p2
    Launch On People    settings={"auto_run": true, "workspace": {"pane": "open"}}
    Get Ink Bounds    ${{ 171 + 256 }}    32    14    14    threshold=150
    ${x}=    Evaluate    $WS_QUERY_SAVE_X
    Get Ink Bounds    ${{ int($x) - 9 }}    30    18    18    threshold=60

TC-AUT-021 A Setting That Is Neither True Nor False Is Read As Off
    [Tags]    p2
    Launch On People    settings={"auto_run": "perhaps"}
    Auto-run Should Be Off
    Type In The Box    .[0].name
    Sleep    1.2s
    Status Should Not Say A Query Ran

TC-AUT-022 A Query Given On The Command Line Runs, With Auto-run And Without
    [Tags]    p2
    FOR    ${settings}    IN    ${ON}    ${OFF}
        ${dir}=    Make Temp Directory
        Create File    ${dir}/people.json    ${PEOPLE}
        ${args}=    Create List    ${dir}/people.json    --query    .[1].name
        Launch Jsonquery App    settings=${settings}    args=${args}
        Results Should Show    Linus
        Close Jsonquery App
    END

TC-AUT-023 The Icon Is Dimmed While It Is Off And Bright While It Is On, In Every Theme
    [Documentation]    On, it has the colour of the text of a button of the theme; off, it has not.
    [Tags]    p2    themes
    FOR    ${theme}    IN    @{THEMES}
        ${ink}=    Set Variable    ${THEMES}[${theme}][ink]
        Launch On People    settings={"theme": "${theme}"}
        Look Away
        Region Should Not Contain Color    @{BOLT}    @{ink}    tolerance=12    msg=Off, the icon is bright in ${theme}
        Click The Bolt
        Wait Until Keyword Succeeds    5x    0.3s    Region Should Contain Color    @{BOLT}    @{ink}    tolerance=3
        Close Jsonquery App
    END

*** Keywords ***
Launch On People
    [Documentation]    The app with two people open: Ada, 36, and Linus, 28. Gives the path.
    [Arguments]    ${settings}=${OFF}    &{named}
    ${dir}=    Make Temp Directory
    Create File    ${dir}/people.json    ${PEOPLE}
    ${args}=    Create List    ${dir}/people.json
    Launch Jsonquery App    settings=${settings}    args=${args}    &{named}
    Wait Until Region Matches    @{STATUS}    [Pp]arsed    timeout=8
    RETURN    ${dir}/people.json

Click The Bolt
    Click At    ${BOLT_X}    ${BOLT_Y}
    Sleep    0.2s
    Look Away

Auto-run Should Be On
    [Documentation]    The ⚡ is as bright as the text of a button (180); off it is dimmed (about 95).
    Wait Until Keyword Succeeds    5x    0.3s    Get Ink Bounds    @{BOLT}    threshold=150

Auto-run Should Be Off
    Look Away
    Run Keyword And Expect Error    Nothing as bright as*    Get Ink Bounds    @{BOLT}    threshold=150
    Get Ink Bounds    @{BOLT}    threshold=80

Type In The Box
    [Documentation]    The box holds this, typed as a person types it (pasted, it would be one change).
    [Arguments]    ${text}
    Click At    600    80
    Press Keys    ctrl    a
    Press Key    delete
    Type Text    ${text}    interval=0.03
    # As a person does: letters and an Escape that a busy app reads at one go are an Escape, and the letters are lost.
    Sleep    0.4s
    Press Key    escape

Type More
    [Documentation]    The same, after what is there. (Escape closes the suggestions, and takes the keyboard from the box.)
    [Arguments]    ${text}
    Click At    600    80
    Press Keys    ctrl    end
    Type Text    ${text}    interval=0.03
    Sleep    0.4s
    Press Key    escape

Results Should Show
    [Arguments]    ${text}
    Wait Until Region Contains Text    @{RESULTS_TREE}    ${text}    timeout=8

Status Should Not Say A Query Ran
    ${said}=    Read Region Text    @{STATUS}
    Should Not Match Regexp    ${said}    (?i)query|result
