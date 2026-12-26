*** Settings ***
Documentation     The four themes, Dark, Dim, Soft and Light, and the button at the top right that goes through them -- see
...               docs/30_themes.md. The colours are those of resources/themes.py.
Resource          ../../resources/history.resource
Resource          ../../resources/tools.resource
Variables         ../../resources/themes.py
Force Tags        themes
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Teardown     Close Jsonquery App

*** Variables ***
# An empty place of the Results pane, and of the query box.
@{PLAIN_AT}         900    500
@{FIELD_AT}         900    100
@{RESULT_VALUES}    604    170    200    110
@{SOURCE_TOGGLE}    68     133    40     20
@{RUN_BUTTON}       56     31     100    16
@{STATUS_TEXT}      36     777    960    23
@{THEME_TIP}        1070   22     130    48
${SOURCE_WINDOW}    JsonQuery — Source
${TUTORIAL_NAME}    JsonQuery — Tutorial

*** Test Cases ***
TC-THM-001 The Button Goes From Dark To Light And Back, And Round Again
    [Documentation]    Dark, Dim, Soft, Light, Soft, Dim, Dark, Dim, Soft: at either end it turns round.
    [Tags]    p1
    Launch Jsonquery App
    Theme Should Be    dark
    FOR    ${theme}    IN    @{THEME_WALK}
        Click Theme Button
        Theme Should Be    ${theme}
    END

TC-THM-002 Each Theme Is Kept And Is What The App Starts In
    [Documentation]    Dark is what the app starts in the first time: it is not written.
    [Tags]    p1
    Launch Jsonquery App
    FOR    ${theme}    IN    dim    soft    light
        Click Theme Button
        Setting Becomes    theme    ${theme}
        Start Again
        Theme Should Be    ${theme}
    END
    Click Theme Button    times=3
    Theme Should Be    dark
    Setting Becomes    theme    ${None}
    Start Again
    Theme Should Be    dark

TC-THM-003 After A Start The Button Goes On Towards Light
    [Documentation]    Also when the theme was left on the way back to Dark.
    [Tags]    p2
    Launch Jsonquery App    settings={"theme": "light"}
    Click Theme Button    times=2
    Theme Should Be    dim
    Setting Becomes    theme    dim
    Start Again
    Click Theme Button
    Theme Should Be    soft

TC-THM-004 The Name Of A Theme Is Read In Any Case Of Letters, And What Is None Is Dark
    [Tags]    p2
    FOR    ${said}    ${theme}    IN    "DIM"    dim    "Soft"    soft    "midnight"    dark    3    dark
        Launch Jsonquery App    settings={"theme": ${said}}
        Theme Should Be    ${theme}
        Close Jsonquery App
    END

TC-THM-005 The Button Says Which Theme It Is And Which Comes Next
    [Tags]    p2
    Launch Jsonquery App
    ${now}=    Set Variable    dark
    FOR    ${next}    IN    @{THEME_WALK}[:6]
        Move Mouse To    ${THEME_TOGGLE_X}    ${THEME_TOGGLE_Y}
        Wait Until Region Matches    @{THEME_TIP}    (?s)Theme.*${now}.*Click ?for ?${next}    timeout=6
        Click At    ${THEME_TOGGLE_X}    ${THEME_TOGGLE_Y}
        Look Away
        ${now}=    Set Variable    ${next}
    END

TC-THM-006 The Values Of A Document Have The Colours Of The Theme
    [Documentation]    A string, a number and a true, in the results.
    [Tags]    p1
    FOR    ${theme}    IN    @{THEMES}
        Launch In Theme    ${theme}    .name, .age, .active
        FOR    ${kind}    IN    string    number    literal
            Should Have Colour Of    ${theme}    ${kind}    @{RESULT_VALUES}
        END
        Close Jsonquery App
    END

TC-THM-007 An Error And A Warning Have The Colours Of The Theme
    [Documentation]    In the status bar: a query that cannot be read, and one that fails on an item.
    [Tags]    p1
    FOR    ${theme}    IN    @{THEMES}
        Launch In Theme    ${theme}    .name | (
        Should Have Colour Of    ${theme}    error    @{STATUS_TEXT}
        Ask    .name, (.age | ascii_upcase)
        Should Have Colour Of    ${theme}    warning    @{STATUS_TEXT}
        Close Jsonquery App
    END

TC-THM-008 The Boxes, The Buttons And What Is Picked Have The Colours Of The Theme
    [Tags]    p1
    FOR    ${theme}    IN    @{THEMES}
        Launch In Theme    ${theme}    .name
        ${field}=    Get Pixel Color    @{FIELD_AT}
        Colors Should Match    ${field}    ${THEMES}[${theme}][field]    tolerance=2    msg=The query box in ${theme} is ${field}
        Should Have Colour Of    ${theme}    button    @{RUN_BUTTON}
        Should Have Colour Of    ${theme}    ink    @{RUN_BUTTON}
        Should Have Colour Of    ${theme}    picked    @{SOURCE_TOGGLE}
        Close Jsonquery App
    END

TC-THM-009 The Tags Of The Workspace And Of The History Have The Colours Of The Theme
    [Tags]    p2    history
    FOR    ${theme}    IN    @{THEMES}
        ${text}=    History Json    jq:.a    jmespath:b    file:/nowhere/c.json
        ${files}=    Create Dictionary    history.json=${text}
        Launch Jsonquery App    settings={"theme": "${theme}", "workspace": {"pane": "open"}, "history": {"pane": "open", "keep": true}}
        ...    home_files=${files}    workspace=${STANDARD}
        Look Away
        Row Should Have Tag Colour    ${ROW_SCRATCH}    @{THEMES}[${theme}][jq]
        Row Should Have Tag Colour    ${ROW_LOGINS}    @{THEMES}[${theme}][jmespath]
        FOR    ${kind}    IN    jq    jmespath    json
            Should Have Colour Of    ${theme}    ${kind}    1140    85    56    120
        END
        Close Jsonquery App
    END

TC-THM-010 What Is Written Is Read In Every Theme
    [Documentation]    By OCR, as a person would: the document, the results, what the status bar says and the rows of the history.
    [Tags]    p1    history
    FOR    ${theme}    IN    @{THEMES}
        Launch With History    jq:.orders    file:/nowhere/budget.json
        ...    settings={"theme": "${theme}", "history": {"pane": "open", "keep": true}}
        Entry Should Read    0    orders
        Entry Should Read    1    budget.?json    Not ?found
        Region Should Contain Text    4    176    300    22    Paste JSON
        Close Jsonquery App
        Launch In Theme    ${theme}    .name | (
        Wait Until Region Matches    @{STATUS_TEXT}    error.*never ?closed    timeout=6
        Ask    .name
        Wait Until Region Contains Text    @{RESULT_VALUES}    Ada    timeout=6
        Close Jsonquery App
    END

TC-THM-011 A Pane In A Window Of Its Own, The Settings And The Tutorial Follow The Button
    [Tags]    p2
    Launch In Theme    dark    .name
    Click At    583    144
    Wait Until Window Exists    ${SOURCE_WINDOW}
    Switch To Main Window
    Open History Settings
    Switch To Main Window
    Press Key    f1
    Wait Until Window Exists    ${TUTORIAL_NAME}
    FOR    ${theme}    IN    dim    soft    light
        Switch To Main Window
        Click Theme Button
        FOR    ${window}    IN    ${SOURCE_WINDOW}    ${HS_SETTINGS_WINDOW}    ${TUTORIAL_NAME}
            Switch To Window    ${window}
            ${w}    ${h}=    Get Window Size
            Wait Until Keyword Succeeds    6x    0.4s    Should Have Colour Of    ${theme}    panel
            ...    ${{ $w - 60 }}    ${{ $h - 40 }}    50    30
        END
    END

TC-THM-012 The Tools Window Follows The Button, And Its Errors Have The Colour Of The Theme
    [Tags]    p2    window-only
    Launch Jsonquery App
    Open Tool    format
    Paste Into Box    200    300    {"a": 1,
    Press Main Button
    FOR    ${theme}    IN    dim    soft    light
        Switch To Main Window
        Click Theme Button
        Switch To Window    ${TOOLS_WINDOW}
        Wait Until Keyword Succeeds    6x    0.4s    Should Have Colour Of    ${theme}    panel    600    480    40    40
        Should Have Colour Of    ${theme}    error    456    60    430    200
    END

*** Keywords ***
Launch In Theme
    [Documentation]    The app in this theme with {"name": "Ada", "age": 36, "active": true} open, and the query run.
    [Arguments]    ${theme}    ${query}
    ${dir}=    Make Temp Directory
    Create File    ${dir}/ada.json    {"name": "Ada", "age": 36, "active": true}
    ${args}=    Create List    ${dir}/ada.json
    Launch Jsonquery App    settings={"theme": "${theme}"}    args=${args}
    Wait Until Region Matches    @{STATUS_TEXT}    [Pp]arsed    timeout=8
    Ask    ${query}

Ask
    [Documentation]    The query is put in the box and run.
    [Arguments]    ${query}
    Click At    600    80
    Press Keys    ctrl    a
    Type Text    ${query}
    Press Keys    ctrl    enter
    Sleep    0.6s
    Look Away

Theme Should Be
    [Arguments]    ${theme}
    Look Away
    ${is}=    Get Pixel Color    @{PLAIN_AT}
    Colors Should Match    ${is}    ${THEMES}[${theme}][panel]    tolerance=2    msg=The window is ${is}, which is not ${theme}

Should Have Colour Of
    [Documentation]    Some pixel of the region has the colour that `what` has in the theme.
    [Arguments]    ${theme}    ${what}    @{region}
    ${r}    ${g}    ${b}=    Set Variable    ${THEMES}[${theme}][${what}]
    Wait Until Keyword Succeeds    5x    0.4s    Region Should Contain Color    @{region}    ${r}    ${g}    ${b}    tolerance=2
    ...    msg=Nothing in ${region} has the colour of ${what} in ${theme}
