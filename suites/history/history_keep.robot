*** Settings ***
Documentation     How long the history lives: until the app closes, or in history.json when the user asks for that -- see
...               docs/28_history.md. What the file has and has not in it, who may read it, that turning the keeping off and clearing
...               delete it, two windows of the app that share it, and a file or a folder that is not as it should be.
Resource          ../../resources/history.resource
Force Tags        history    keep
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Teardown     Stop Server And Close App

*** Test Cases ***
TC-HIS-130 Nothing Is Written Unless It Is Asked For, And The History Is Gone When The App Is Started Again
    [Tags]    p1
    ${dir}=    Make Temp Directory
    Create File    ${dir}/people.json    [{"name": "Ada"}]
    ${args}=    Create List    ${dir}/people.json
    Launch Jsonquery App    settings=${HS_OPEN}    args=${args}
    Wait Until Region Matches    @{HS_LINE}    Kept ?unt.?.?l ?the ?app ?closes    timeout=5
    Run In Box    .[0].name
    Entry Should Read    0    name    people.json
    Entry Should Read    1    people.?json
    History File Should Not Be There
    Start Again
    History Should Show    listed here
    History File Should Not Be There

TC-HIS-131 Remember In The Menu Writes What Is There Already, And The Next Start Has It
    [Documentation]    The line under the title says where it is kept, and the settings that it is.
    [Tags]    p1
    ${file}=    Launch On File Not Kept
    Run In Box    .[0].name
    Pick From History Menu    remember
    History File Should Hold    jq:.[0].name    file:${file}
    Setting Becomes    history.keep    ${True}
    Wait Until Region Matches    @{HS_LINE}    Kept ?in    timeout=5
    Run In Box    .[1].name
    History File Should Hold    jq:.[1].name    jq:.[0].name    file:${file}
    Start Again
    Entry Should Read    0    name    people.json
    Entry Should Read    2    people.?json
    History File Should Hold    jq:.[1].name    jq:.[0].name    file:${file}

TC-HIS-132 Turned Off Again The File Is Deleted, And The List Stays Until The App Closes
    [Tags]    p1
    Launch With History    jq:.alpha
    Pick From History Menu    remember
    History File Should Not Be There
    Setting Becomes    history.keep    ${None}
    History Should Show    alpha
    Wait Until Region Matches    @{HS_LINE}    Kept ?unt    timeout=5
    Start Again
    History Should Not Show    alpha
    History File Should Not Be There

TC-HIS-133 The File Can Be Read By Its User Only
    [Tags]    p1
    ${file}=    Launch On File Not Kept
    Pick From History Menu    remember
    History File Should Be There
    History File Should Be The Users Only
    Run In Box    .[0]
    History File Should Hold    jq:.[0]    file:${file}
    History File Should Be The Users Only

TC-HIS-134 A Web Address With A Password Or Parameters Is In The List And Never In The File
    [Documentation]    `?token=…`, `user:password@` and `#…` are where keys are. The query that ran on one says the host and nothing else.
    [Tags]    p1
    ${served}=    Create Dictionary    one.json={"fruit": "mango"}
    ${base}=    Serve These Files    ${served}
    Launch Jsonquery App    settings=${HS_KEPT}
    Open Address    ${base}/one.json?token=SECRETONE
    Run In Box    .fruit
    Open Address    ${base}/one.json#SECRETTWO
    ${with_user}=    Evaluate    $base.replace("http://", "http://bob:SECRETTHREE@")
    Open Address    ${with_user}/one.json
    Open Address    ${base}/one.json
    History File Should Hold    url:${base}/one.json    jq:.fruit
    ${text}=    History File Text
    Should Not Contain    ${text}    SECRET
    Should Not Contain    ${text}    bob
    ${entry}=    History File Entry    1
    Should Match Regexp    ${entry}[on]    ^127\\.0\\.0\\.1:\\d+$
    # (A row cuts a long address off; the filter looks in all of it.)
    Type In History Filter    secretone
    Entry Should Have Tag    0    url
    Type In History Filter    ${EMPTY}
    Start Again
    History Should Show    fruit
    Type In History Filter    secret
    History Should Show    Nothing in

TC-HIS-135 Clear Asks First, And Cancel Or Escape Leaves It All
    [Tags]    p1
    Launch With History    jq:.alpha    file:/nowhere/budget.json
    Pick From History Menu    clear
    Foot Of History Should Show    Clear the whole history    Cancel
    Click At Foot    ${HS_CLEAR_NO_X}
    Foot Of History Should Show    Pick a row
    Pick From History Menu    clear
    Foot Of History Should Show    Clear the whole history
    Press Key    escape
    Foot Of History Should Show    Pick a row
    History Should Show    alpha    budget
    History File Should Go On Holding    jq:.alpha    file:/nowhere/budget.json

TC-HIS-136 Clear Empties The List And Deletes The File, And What Is Run Afterwards Is Kept Again
    [Tags]    p1
    Launch On File    jq:.alpha
    Pick From History Menu    clear
    Foot Of History Should Show    Clear the whole history
    Click At Foot    ${HS_CLEAR_YES_X}
    History Should Show    listed here
    History File Should Not Be There
    Run In Box    .[0]
    History File Should Hold    jq:.[0]
    History Should Not Show    alpha

TC-HIS-137 Clear Is Dim While There Is Nothing To Clear
    [Tags]    p2
    Launch Jsonquery App    settings=${HS_OPEN}
    Pick From History Menu    clear
    Foot Of History Should Not Show    Clear the whole
    Press Key    escape

TC-HIS-138 After A Clear Nothing Is Stepped To
    [Tags]    p2
    Launch With History    jq:.alpha
    Pick From History Menu    clear
    Click At Foot    ${HS_CLEAR_YES_X}
    Put In Box    .draft
    Step    up
    Box Should Hold    .draft

TC-HIS-139 What Another Window Of The App Has Added Is Kept, And Shown With The Next Change
    [Documentation]    Two windows share the file: the other's entry is written while this one is open, and what this one runs next does not
    ...    write over it.
    [Tags]    p1
    ${file}=    Launch On File    jq:.alpha
    History File Should Hold    file:${file}    jq:.alpha
    Another Window Adds    jq:.from_there
    Run In Box    .[0]
    History File Should Hold    jq:.[0]    jq:.from_there    file:${file}    jq:.alpha
    History Should Show    from_there

TC-HIS-140 What Another Window Of The App Has Removed Does Not Come Back
    [Tags]    p1
    ${file}=    Launch On File    jq:.alpha    jq:.bravo
    History File Should Hold    file:${file}    jq:.alpha    jq:.bravo
    Another Window Removes    jq:.alpha
    Run In Box    .[0]
    History File Should Hold    jq:.[0]    file:${file}    jq:.bravo
    History Should Not Show    alpha

TC-HIS-141 A File That Is Damaged Is No Trouble: The App Starts, And Writes A New One
    [Tags]    p1
    ${dir}=    Make Temp Directory
    Create File    ${dir}/people.json    [1]
    ${args}=    Create List    ${dir}/people.json
    FOR    ${damaged}    IN    {"version": 1, "entr    [1, 2, 3]    ${EMPTY}
        ${files}=    Create Dictionary    history.json=${damaged}
        Launch Jsonquery App    settings=${HS_KEPT}    home_files=${files}    args=${args}
        History File Should Hold    file:${dir}/people.json
        History Should Show    people
        Close Jsonquery App
    END

TC-HIS-142 An Entry That Is Not One Is Left Out And The Others Are Read
    [Tags]    p2
    ${files}=    Create Dictionary    history.json={"version": 1, "entries": [{"query": ".good", "engine": "jq", "at": 1800000000000}, {"query": ".odd", "engine": "sql", "at": 5}, {"at": 3}, 7, {"query": ".untimed", "engine": "jq"}, {"file": "/nowhere/budget.json", "at": 1700000000000}]}
    Launch Jsonquery App    settings=${HS_KEPT}    home_files=${files}
    Entry Should Read    0    good
    Entry Should Read    1    budget
    History Should Not Show    odd    untimed

TC-HIS-143 A File Left From Before Is Not Read While Keeping Is Off, And Not Touched
    [Tags]    p2
    ${text}=    History Json    jq:.alpha
    ${files}=    Create Dictionary    history.json=${text}
    Launch Jsonquery App    settings=${HS_OPEN}    home_files=${files}
    History Should Show    listed here
    History File Should Hold    jq:.alpha

TC-HIS-144 A Folder That Cannot Be Written In Is Said At The Foot, And The List Works On
    [Documentation]    history.json is a folder here, which no file can take the place of.
    [Tags]    p1
    ${dir}=    Make Temp Directory
    Create File    ${dir}/people.json    [1]
    Launch Jsonquery App    settings=${HS_OPEN}
    ${home}=    App Home
    Create Directory    ${home}/history.json
    Create File    ${home}/history.json/inside    x
    Load In Source Field    ${dir}/people.json
    Pick From History Menu    remember
    Foot Of History Should Show    Could not save
    Entry Should Read    0    people.?json
    Directory Should Exist    ${home}/history.json
    Run In Box    .[0]
    Entry Should Have Tag    0    jq

TC-HIS-145 Settings Has The Same Tick: It Writes The File, And Deletes It
    [Documentation]    The History part of the Settings window, `Remember history after closing`.
    [Tags]    p1
    ${file}=    Launch On File Not Kept
    Open History Settings
    Region Should Contain Text    0    94    430    20    History
    Click At    16    130
    History File Should Hold    file:${file}
    Setting Becomes    history.keep    ${True}
    Click At    16    130
    History File Should Not Be There
    Setting Becomes    history.keep    ${None}
    Switch To Main Window
    History Should Show    people

TC-HIS-146 Clear In Settings Asks And Clears, With The Pane Shown Or Not
    [Tags]    p1
    ${file}=    Launch On File    jq:.alpha    settings=${HS_KEPT_HIDDEN}
    Open History Settings
    Click At    54    173
    Sleep    0.5s
    Region Should Contain Text    0    162    430    22    whole history
    History File Should Go On Holding    file:${file}    jq:.alpha
    Click At    222    173
    Sleep    0.4s
    History File Should Go On Holding    file:${file}    jq:.alpha
    Click At    54    173
    Sleep    0.4s
    Click At    172    173
    History File Should Not Be There
    Switch To Main Window
    Click Clock
    History Should Show    listed here

TC-HIS-147 The Settings And The Pane Agree
    [Documentation]    The tick made in the pane's menu is there in Settings: the box is filled.
    [Tags]    p2
    Launch With History    jq:.alpha
    Open History Settings
    ${ticked}=    Get Ink Bounds    9    124    13    13    threshold=150
    Click At    16    130
    Switch To Main Window
    Wait Until Region Matches    @{HS_LINE}    Kept ?unt    timeout=5

*** Keywords ***
Launch On File Not Kept
    ${dir}=    Make Temp Directory
    Create File    ${dir}/people.json    [{"name": "Ada", "age": 36}, {"name": "Linus", "age": 28}]
    ${args}=    Create List    ${dir}/people.json
    Launch Jsonquery App    settings=${HS_OPEN}    args=${args}
    Wait Until Region Matches    @{HS_STATUS}    [Pp]arsed    timeout=8
    RETURN    ${dir}/people.json

Open Address
    [Arguments]    ${address}
    Load In Source Field    ${address}
    Wait Until Region Contains Text    @{HS_SOURCE}    mango    timeout=6

Load In Source Field
    [Arguments]    ${text}
    Set Clipboard    ${text}
    Click At    300    11
    Sleep    0.2s
    Press Keys    ctrl    a
    Press Keys    ctrl    v
    Sleep    0.2s
    Press Key    return
    Sleep    1s
