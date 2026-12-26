*** Settings ***
Documentation     How much the history may take -- see docs/28_history.md: *Largest history* in the Settings, 10 MB unless it is
...               changed. The file is never bigger than that; the oldest entries go first; and what is pasted in a tool is left out
...               where it alone is more than a quarter of it.
Resource          ../../resources/history_tools.resource
Force Tags        history    history-limit
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Teardown     Close Jsonquery App

*** Variables ***
${SMALL}            {"history": {"pane": "open", "keep": true}, "limits": {"history": "2 KB"}}
# The History part of the Settings window: the row of the size, its Reset, and beside *Clear history…* what is used.
${SIZE_X}           258
${SIZE_Y}           151
${SIZE_RESET_X}     331
@{SIZE_ROW}         0      140    430    22
@{USED}             106    163    170    20

*** Test Cases ***
TC-HIS-250 The Settings Have The Largest History, 10 MB To Begin With, And Say How Much Is Used
    [Tags]    p1
    ${file}=    Launch On File    @{{ ['jq:.query_number_%d' % i for i in range(200)] }}
    # (The app has put the file on top, and with it written all of it.)
    History File Count Should Be    200    1
    Open History Settings
    Wait Until Region Matches    @{SIZE_ROW}    Largest ?history    timeout=5
    Size Box Should Hold    10 MB
    ${bytes}=    History File Size
    Wait Until Region Matches    @{USED}    \\d ?KB ?used    timeout=5
    ${said}=    Read Region Text    @{USED}
    ${used}=    Evaluate    float(re.search(r'([0-9]+[.][0-9]) ?KB', $said).group(1)) * 1024    modules=re
    Should Be True    abs($used - $bytes) < 200    ${said} is said, and the file has ${bytes} bytes

TC-HIS-251 An Empty History Uses Nothing, And The Line Is Not There
    [Tags]    p2
    Launch Jsonquery App    settings=${HS_KEPT}
    Open History Settings
    Wait Until Region Matches    @{SIZE_ROW}    Largest ?history    timeout=5
    Region Should Not Contain Text    @{USED}    used

TC-HIS-252 A Smaller Size Holds At Once: The Oldest Go And The Newest Stay, In The File And In The List
    [Tags]    p1
    @{items}=    Evaluate    ['jq:.query_number_%d' % i for i in range(60)]
    Launch With History    @{items}
    Open History Settings
    Type Size    1 KB
    Setting Becomes    limits.history    1 KB
    History File Should Hold The Newest Of    1024    @{items}
    Wait Until Region Matches    @{USED}    (9\\d\\d|10\\d\\d) ?B|1.0 ?KB    timeout=5
    Switch To Main Window
    Entry Should Read    0    query.?number.?0
    Type In History Filter    number_59
    History Should Show    Nothing in the history matches

TC-HIS-253 The Size Is Kept From One Start To The Next, And Reset Puts 10 MB Back
    [Tags]    p1
    Launch With History    jq:.alpha
    Open History Settings
    Type Size    2 KB
    Setting Becomes    limits.history    2 KB
    Switch To Main Window
    Start Again
    Open History Settings
    Size Box Should Hold    2 KB
    Click At    ${SIZE_RESET_X}    ${SIZE_Y}
    Setting Becomes    limits.history    ${None}
    Size Box Should Hold    10 MB
    History File Should Hold    jq:.alpha

TC-HIS-254 What Is Not A Size, Or Too Small, Is Refused And Takes Nothing Out
    [Tags]    p1
    @{items}=    Evaluate    ['jq:.query_number_%d' % i for i in range(60)]
    FOR    ${typed}    ${said}    IN
    ...    many        number ?and ?a ?unit
    ...    12 B        too ?small
        Launch With History    @{items}
        Open History Settings
        Type Size    ${typed}
        Wait Until Region Matches    0    160    430    26    ${said}    timeout=5
        Setting Becomes    limits.history    ${None}
        History File Should Go On Holding    @{items}
        Close Jsonquery App
    END

TC-HIS-255 Escape In The Box Puts Back What Was There
    [Tags]    p2
    Launch With History    jq:.alpha
    Open History Settings
    Click At    ${SIZE_X}    ${SIZE_Y}
    Press Keys    ctrl    a
    Type Text    3 KB
    Press Key    escape
    Sleep    0.4s
    Size Box Should Hold    10 MB
    Setting Becomes    limits.history    ${None}

TC-HIS-256 The Oldest Go As New Ones Come, And The File Is Never Over Its Size
    [Tags]    p1
    @{items}=    Evaluate    ['jq:.query_number_%d' % i for i in range(60)]
    ${file}=    Launch On File    @{items}    settings=${SMALL}
    @{all}=    Create List    file:${file}    @{items}
    History File Should Hold The Newest Of    2048    @{all}
    FOR    ${i}    IN RANGE    4
        Run In Box    .[0].name_${i}
        Insert Into List    ${all}    0    jq:.[0].name_${i}
        History File Should Hold The Newest Of    2048    @{all}
    END

TC-HIS-257 What Is Pasted In A Tool Counts, And Pushes The Oldest Out
    [Tags]    p1
    @{items}=    Evaluate    ['jq:.query_number_%d' % i for i in range(25)]
    Launch With Runs    @{items}    settings=${SMALL}
    History File Should Hold    @{items}
    ${text}=    Evaluate    '{"text": "' + 'x' * 300 + '"}'
    Use Tool    format
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    ${text}
    Run The Page    format
    ${run}=    Tool Run    format    text:${text}
    History File Should Hold The Newest Of    2048    ${run}    @{items}

TC-HIS-258 A Text Of More Than A Quarter Of The Size Is Left Out And Named By How Long It Was, And Pushes Nothing Out
    [Documentation]    Of 2 KB: 600 characters. The file beside it is still remembered.
    [Tags]    p1
    ${dir}=    Make Files    small={"a": 1}
    ${args}=    Create List    --diff    ${dir}/small.json    ${dir}/small.json
    @{items}=    Evaluate    ['jq:.query_number_%d' % i for i in range(20)]
    ${text}=    Evaluate    '{"text": "' + 'x' * 588 + '"}'
    Launch With Runs    @{items}    settings=${SMALL}    args=${args}
    ${same}=    Tool Run    diff    file:${dir}/small.json    file:${dir}/small.json
    History File Should Hold    ${same}    @{items}
    Use Tool    diff
    Pick Diff View    documents
    Put In Page Box    ${HT_RIGHT_X}    ${DIFF_BOX_Y}    ${text}
    Run The Page    diff
    ${run}=    Tool Run    diff    file:${dir}/small.json    gone:Typed text, 600 B
    History File Should Hold    ${run}    ${same}    @{items}
    Use Pane
    Tool Row Should Read    0    diff    small.?json ?vs ?Typed ?text, ?600 ?B

TC-HIS-259 A Query Of More Than A Quarter Of The Size Is Not Listed, And Runs
    [Tags]    p2
    ${file}=    Launch On File    jq:.alpha    settings=${SMALL}
    ${long}=    Evaluate    '.[0].name' + ' | .' * 200
    Run In Box    ${long}
    Results Text Should Be    Ada
    History File Should Go On Holding    file:${file}    jq:.alpha
    Run In Box    .[1].name
    History File Should Hold    jq:.[1].name    file:${file}    jq:.alpha

TC-HIS-260 A Size Made Smaller By Hand While The App Was Closed Holds When It Starts
    [Tags]    p1
    @{items}=    Evaluate    ['jq:.query_number_%d' % i for i in range(60)]
    Launch With History    @{items}    settings=${SMALL}
    History File Should Hold The Newest Of    2048    @{items}

TC-HIS-261 A History That Is Not Kept In A File Has The Same Size
    [Tags]    p2
    ${file}=    Launch On File    settings={"history": {"pane": "open"}, "limits": {"history": "1 KB"}}
    FOR    ${i}    IN RANGE    14
        Run In Box    .[0].a_rather_long_name_of_a_member_that_is_not_there_${i}
    END
    Type In History Filter    there_13
    Entry Should Read    0    rather.?long.?name
    Type In History Filter    there_0
    History Should Show    Nothing in the history matches
    # (Kept from now on, what was in the list is what the file has.)
    Pick From History Menu    remember
    History File Should Be At Most    1024

TC-HIS-262 The Line Of The Pane Says On Hover Where It Is Kept And How Much Of The Size Is Taken, Once
    [Tags]    p2
    Launch With History    @{{ ['jq:.query_number_%d' % i for i in range(60)] }}
    Move Mouse To    1000    34
    Wait Until Region Matches    760    36    440    60    KB ?of ?10 ?MB    timeout=6
    ${said}=    Read Region Text    760    36    440    60
    Should Be Equal As Integers    ${{ $said.replace(' ', '').lower().count('keptin') }}    1    msg=${said}

TC-HIS-263 The Size Says What It Is For On Hover
    [Documentation]    That the oldest go first and that what is pasted in a tool counts.
    [Tags]    p2
    Launch Jsonquery App    settings=${HS_KEPT}
    Open History Settings
    Move Mouse To    50    ${SIZE_Y}
    Sleep    1.2s
    ${said}=    Read Screen Under Settings
    Should Match Regexp    ${said}    oldest ?entries ?go ?first
    Should Match Regexp    ${said}    quarter

TC-HIS-264 Restore Defaults Puts The Largest History Back With The Other Sizes
    [Tags]    p2
    Launch With History    jq:.alpha    settings=${SMALL}
    Open History Settings
    Size Box Should Hold    2 KB
    Click At    370    18
    Setting Becomes    limits.history    ${None}
    Size Box Should Hold    10 MB

TC-HIS-265 A Clear Uses Nothing Again
    [Tags]    p2
    Launch With History    jq:.alpha
    Open History Settings
    Wait Until Region Matches    @{USED}    used    timeout=5
    Click At    54    173
    Sleep    0.4s
    Click At    172    173
    History File Should Not Be There
    Wait Until Keyword Succeeds    6x    0.4s    Region Should Not Contain Text    @{USED}    used

*** Keywords ***
Type Size
    [Arguments]    ${text}
    Click At    ${SIZE_X}    ${SIZE_Y}
    Sleep    0.2s
    Press Keys    ctrl    a
    Set Clipboard    ${text}
    Press Keys    ctrl    v
    Press Key    enter
    Move Mouse To    420    240
    Sleep    0.4s

Size Box Should Hold
    [Documentation]    The box, copied and compared.
    [Arguments]    ${expected}
    Wait Until Keyword Succeeds    5x    0.4s    Copied Size Should Be    ${expected}

Copied Size Should Be
    [Arguments]    ${expected}
    Set Clipboard    nothing was copied
    Click At    ${SIZE_X}    ${SIZE_Y}
    Sleep    0.2s
    Press Keys    ctrl    a
    Press Keys    ctrl    c
    Sleep    0.3s
    ${text}=    Get Clipboard
    Press Key    escape
    Should Be Equal    ${text}    ${expected}

Read Screen Under Settings
    [Documentation]    What the tooltip says: it is drawn over the Settings window and past it.
    ${text}=    Read Region Text    0    0    430    250
    RETURN    ${text}
