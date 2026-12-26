*** Settings ***
Documentation     What is done with a row: a double click, the buttons at the foot and the menu of a right click -- see
...               docs/28_history.md. A query goes in the box and runs only when that is asked for, a file is the Source, a web address is
...               loaded; and a row is copied, saved in the workspace or removed.
Resource          ../../resources/history.resource
Force Tags        history    open
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Teardown     Stop Server And Close App

*** Test Cases ***
TC-HIS-060 A Double Click Puts A Query In The Box And Does Not Run It
    [Tags]    p1
    ${file}=    Launch On File    jq:.[1].name
    Run In Box    .[0].name
    Results Text Should Be    Ada
    Double Click Entry    2
    Box Should Hold    .[1].name
    Region Should Contain Text    @{HS_RESULTS}    Ada
    Region Should Not Contain Text    @{HS_RESULTS}    Linus
    Entry Should Be Picked    2
    History File Should Go On Holding    jq:.[0].name    file:${file}    jq:.[1].name

TC-HIS-061 One Click Only Picks A Query: The Box Is Left As It Is
    [Tags]    p1
    Launch On File    jq:.[1].name
    Put In Box    .mine
    Click Entry    1
    Entry Should Be Picked    1
    Box Should Hold    .mine

TC-HIS-062 Run At The Foot Puts The Query In The Box And Runs It, Which Puts It On Top
    [Tags]    p1
    ${file}=    Launch On File    jq:.[1].name
    Click Entry    1
    Click At Foot    ${HS_RUN_X}
    Results Text Should Be    Linus
    Box Should Hold    .[1].name
    History File Should Hold    jq:.[1].name    file:${file}
    Entry Should Be Picked    0

TC-HIS-063 Open At The Foot Puts The Query In The Box And Leaves The Results
    [Tags]    p2
    Launch On File    jq:.[1].name
    Click Entry    1
    Click At Foot    ${HS_OPEN_X}
    Box Should Hold    .[1].name
    Region Should Not Contain Text    @{HS_RESULTS}    Linus

TC-HIS-064 Open And Run Of The Menu Do As The Buttons Do
    [Tags]    p1
    Launch On File    jq:.[1].name    jq:.[0].name
    Pick From Entry Menu    2    open
    Box Should Hold    .[0].name
    Region Should Not Contain Text    @{HS_RESULTS}    Ada
    Pick From Entry Menu    1    run
    Results Text Should Be    Linus
    Box Should Hold    .[1].name

TC-HIS-065 Run Is Dim While There Is No Document, And Says Why
    [Documentation]    Open puts the query in the box all the same; Run, at the foot and in the menu, does nothing.
    [Tags]    p1
    Launch With History    jq:.alpha
    Click Entry    0
    Click At Foot    ${HS_RUN_X}
    Query Box Should Be Empty
    Pick From Entry Menu    0    run
    Press Key    escape
    Query Box Should Be Empty
    Without Layout Shift    Move Mouse To    ${HS_RUN_X}    ${HS_BUTTONS_Y}
    Wait Until Region Matches    900    700    300    76    Open ?a ?document ?first    timeout=6
    Look Away
    Click At Foot    ${HS_OPEN_X}
    Box Should Hold    .alpha

TC-HIS-066 A Query Is Put Back With Its Language, Whatever Language Is Picked
    [Documentation]    JMESPath is picked for `length`, which its text alone does not say: opened after a jq query, the picker has JMESPath
    ...    again. The query of jq, which the picker is not needed for, is opened with jq.
    [Tags]    p1
    Launch On File    jmespath:length    jq:.[0]
    Engine Should Be Picked    auto
    Double Click Entry    1
    Box Should Hold    length
    Engine Should Be Picked    jmespath
    Double Click Entry    2
    Box Should Hold    .[0]
    ${picked}=    Run Keyword And Return Status    Engine Should Be Picked    jmespath
    Should Not Be True    ${picked}    msg=The jq query would run as JMESPath

TC-HIS-067 A Double Click On A File Opens It As The Source, And It Is The Newest
    [Tags]    p1
    ${dir}=    Make Temp Directory
    Create File    ${dir}/fruit.json    {"fruit": "mango"}
    ${file}=    Launch On File    jq:.fruit    file:${dir}/fruit.json
    Double Click Entry    2
    Wait Until Region Contains Text    @{HS_SOURCE}    mango    timeout=6
    History File Should Hold    file:${dir}/fruit.json    file:${file}    jq:.fruit

TC-HIS-068 Open As Source Of The Menu And The Button Do The Same
    [Tags]    p2
    ${dir}=    Make Temp Directory
    Create File    ${dir}/fruit.json    {"fruit": "mango"}
    Create File    ${dir}/tree.json    {"tree": "larch"}
    Launch With History    file:${dir}/fruit.json    file:${dir}/tree.json
    Pick From Entry Menu    1    open    query=${False}
    Wait Until Region Contains Text    @{HS_SOURCE}    larch    timeout=6
    Click Entry    1
    Click At Foot    ${HS_OPEN_X}
    Wait Until Region Contains Text    @{HS_SOURCE}    mango    timeout=6

TC-HIS-069 A File That Is Gone Is Asked For All The Same: The Status Bar Says Why Not, And The Source Is Kept
    [Tags]    p1
    ${file}=    Launch On File    file:/nowhere/gone.json
    Double Click Entry    1
    Wait Until Region Matches    @{HS_STATUS}    (?i)no ?such ?file|not ?found|gone    timeout=6
    Wait Until Region Contains Text    @{HS_SOURCE}    2 items    timeout=5
    History File Should Go On Holding    file:${file}    file:/nowhere/gone.json

TC-HIS-070 A File That Is Back Again Is Opened, And Its Row Says Its Folder Again
    [Tags]    p2
    ${dir}=    Make Temp Directory
    Launch With History    file:${dir}/later.json
    Entry Should Read    0    later    Not ?found
    Create File    ${dir}/later.json    {"fruit": "mango"}
    Double Click Entry    0
    Wait Until Region Contains Text    @{HS_SOURCE}    mango    timeout=6
    Entry Should Read    0    later    [/~]

TC-HIS-071 A Web Address Is Asked For Only When It Is Opened, By A Double Click, The Button Or The Menu
    [Tags]    p1
    ${served}=    Create Dictionary    one.json={"fruit": "mango"}    two.json={"tree": "larch"}
    ${base}=    Serve These Files    ${served}
    Launch With History    url:${base}/one.json    url:${base}/two.json
    Click Entry    0
    Click Entry    1
    ${asked}=    Fixture Server Requests
    Should Be Empty    ${asked}
    Double Click Entry    0
    Wait Until Region Contains Text    @{HS_SOURCE}    mango    timeout=6
    Pick From Entry Menu    1    open    query=${False}
    Wait Until Region Contains Text    @{HS_SOURCE}    larch    timeout=6
    Click Entry    1
    Click At Foot    ${HS_OPEN_X}
    Wait Until Region Contains Text    @{HS_SOURCE}    mango    timeout=6

TC-HIS-072 The Menu Copies A Query, A Path And An Address In Full
    [Tags]    p1
    Launch With History    jq:.first\n| .second    file:/nowhere/deep/budget.json    url:https://example.org/rates.json?page\=2
    Pick From Entry Menu    0    copy
    Clipboard Should Be    .first\n| .second
    Pick From Entry Menu    1    copy    query=${False}
    Clipboard Should Be    /nowhere/deep/budget.json
    Pick From Entry Menu    2    copy    query=${False}
    Clipboard Should Be    https://example.org/rates.json?page=2

TC-HIS-073 Remove Takes One Row Out, In The File Too, And It Does Not Come Back
    [Tags]    p1
    Launch With History    jq:.alpha    jq:.bravo    file:/nowhere/budget.json
    Pick From Entry Menu    1    remove
    History Should Not Show    bravo
    History File Should Hold    jq:.alpha    file:/nowhere/budget.json
    Foot Of History Should Show    Pick a row
    Pick From Entry Menu    1    remove    query=${False}
    History File Should Hold    jq:.alpha
    Start Again
    History Should Show    alpha
    History Should Not Show    bravo    budget

TC-HIS-074 A File That Is Removed From The History Is Still On The Disk
    [Tags]    p1
    ${file}=    Launch On File
    Pick From Entry Menu    0    remove    query=${False}
    History File Should Hold
    File Should Exist    ${file}
    Region Should Contain Text    @{HS_SOURCE}    2 items

TC-HIS-075 Save To Workspace Puts The Query In The Box And Opens The Save Window With It
    [Documentation]    Both the menu's and the button's; saved, the workspace has the file with the query's text.
    [Tags]    p1
    Launch With History    jq:.alpha | .bravo
    Pick From Entry Menu    0    save
    Set Form Kind    save
    Form Should Be Open    Save
    Type Name In Form    kept query
    Press Key    return
    Wait Until Workspace File Exists    kept query.jq
    Workspace File Should Be    kept query.jq    .alpha | .bravo
    Box Should Hold    .alpha | .bravo

TC-HIS-076 Save At The Foot Opens The Same Window, And Escape Saves Nothing
    [Tags]    p2
    Launch With History    jq:.alpha
    Click Entry    0
    Click At Foot    ${HS_SAVE_X}
    Set Form Kind    save
    Form Should Be Open    Save
    Press Key    escape
    Sleep    0.5s
    Form Should Not Be Open    Save
    ${files}=    Workspace Files
    Should Be Empty    ${files}
    History File Should Go On Holding    jq:.alpha

TC-HIS-077 A Right Click Picks The Row It Is On, And The Menu Is Closed By Escape Without Doing Anything
    [Tags]    p2
    Launch With History    jq:.alpha    jq:.bravo
    ${y}=    Entry Y    1
    Open Entry Menu    ${y}
    Press Key    escape
    Sleep    0.4s
    Look Away
    Entry Should Be Picked    1
    Foot Of History Should Show    bravo
    History File Should Go On Holding    jq:.alpha    jq:.bravo
    Query Box Should Be Empty

TC-HIS-078 What Was In The Box Before A Query Was Opened Is One Ctrl+Down Away
    [Tags]    p1
    Launch With History    jq:.alpha    jq:.bravo
    Put In Box    .typed and not run
    Double Click Entry    0
    Box Should Hold    .alpha
    Step    down
    Box Should Hold    .typed and not run

TC-HIS-079 With A Tool In Front Open Opens A File On Its Page, And A Query On The Json Query Tab
    [Documentation]    The button says so: `Open in Format JSON`.
    [Tags]    p1    docked
    ${dir}=    Make Temp Directory
    Create File    ${dir}/fruit.json    {"fruit": "mango"}
    Launch With History    file:${dir}/fruit.json    jq:.alpha    settings={"tools": "docked", "history": {"pane": "open", "keep": true}}
    Show Docked Tab    format
    Without Layout Shift    Click At    ${HS_ROW_X}    ${{ 86 + 23 + 18 }}
    Look Away
    Foot Of History Should Show    Open in Format
    Click At Foot    ${HS_OPEN_X}
    Without Layout Shift    Wait Until Region Contains Text    8    56    458    344    mango    timeout=6
    Docked Tab Should Be Selected    format
    Without Layout Shift    Double Click At    ${HS_ROW_X}    ${{ 86 + 23 + 36 + 18 }}
    Sleep    0.6s
    Docked Tab Should Be Selected    json
    Set Layout Shift    23
    Box Should Hold    .alpha
