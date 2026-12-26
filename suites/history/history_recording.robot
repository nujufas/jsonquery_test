*** Settings ***
Documentation     What is put in the history and what is not: the queries that ran, in each language, whether or not every item of them
...               succeeded, and the files and web addresses that loaded; not a query that cannot be read, nor what was pasted, piped,
...               merged or made by a tool -- see docs/28_history.md. The history is remembered in these cases, so that history.json
...               says exactly what the app has in it.
Resource          ../../resources/history.resource
Resource          ../../resources/mcp.resource
Resource          ../../resources/tools.resource
Force Tags        history    recording
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Teardown     Stop Server And Close App

*** Test Cases ***
TC-HIS-030 A Query That Runs Is On Top, With Its Language And What It Ran On
    [Documentation]    One of each language: jq, a JSON Pointer, JSONPath and JMESPath (each told by its own text), on people.json.
    [Tags]    p1
    ${file}=    Launch On File
    History File Should Hold    file:${file}
    Run In Box    .[] | .name
    History File Should Hold    jq:.[] | .name    file:${file}
    Run In Box    /0/age
    Run In Box    $[*].name
    Run In Box    [?age > `30`].name
    History File Should Hold    jmespath:[?age > `30`].name    jsonpath:$[*].name    pointer:/0/age    jq:.[] | .name    file:${file}
    ${newest}=    History File Entry    0
    Should Be Equal    ${newest}[on]    people.json
    Should Be True    abs(${newest}[at] / 1000 - __import__('time').time()) < 60    msg=The time is not now: ${newest}[at]
    Entry Should Read    3    name    people[\\s\\S]*(just|min)
    Entry Should Have Tag    0    JM

TC-HIS-031 The Same Query Again Is One Row, Which Goes To The Top
    [Tags]    p1
    ${file}=    Launch On File
    Run In Box    .[0]
    Run In Box    .[1]
    Run In Box    .[0]
    Run What Is In The Box
    History File Should Go On Holding    jq:.[0]    jq:.[1]    file:${file}

TC-HIS-032 The Same Text In Two Languages Is Two Rows
    [Documentation]    `length` is a query of jq and a field of JMESPath: with JMESPath picked in the engine picker it is another row.
    [Tags]    p2
    ${file}=    Launch On File
    Run In Box    length
    Click At    ${HS_ENGINE_X}[jmespath]    38
    Run What Is In The Box
    History File Should Hold    jmespath:length    jq:length    file:${file}

TC-HIS-033 A Query That Cannot Be Read Is Not Remembered
    [Tags]    p1
    ${file}=    Launch On File
    Run In Box    .[0]
    Run In Box    .[ | (
    History File Should Go On Holding    jq:.[0]    file:${file}
    Run In Box    .[1]
    History File Should Hold    jq:.[1]    jq:.[0]    file:${file}

TC-HIS-034 A Query That Fails On Its Items Ran, And Is Remembered
    [Documentation]    `.[] | .name | keys` can be read, and fails for every name (a string has no keys).
    [Tags]    p1
    ${file}=    Launch On File
    Run In Box    .[] | .name | keys
    History File Should Hold    jq:.[] | .name | keys    file:${file}

TC-HIS-035 A Query With No Result Is Remembered
    [Tags]    p2
    ${file}=    Launch On File
    Run In Box    .[] | select(.age > 900)
    History File Should Hold    jq:.[] | select(.age > 900)    file:${file}

TC-HIS-036 Nothing But Spaces In The Box, Or No Document, Leaves Nothing
    [Tags]    p2
    ${file}=    Launch On File
    Put In Box    ${SPACE * 3}
    Press Keys    ctrl    enter
    History File Should Go On Holding    file:${file}
    Close Jsonquery App
    Launch With History    jq:.old
    Put In Box    .new
    Press Keys    ctrl    enter
    History File Should Go On Holding    jq:.old

TC-HIS-037 A Query Is Remembered With Its Lines And Spaces As It Was Written
    [Tags]    p2
    ${file}=    Launch On File
    Run In Box    .[]${SPACE * 3}|\n${SPACE * 2}.name
    History File Should Hold    jq:.[]${SPACE * 3}|\n${SPACE * 2}.name    file:${file}

TC-HIS-038 A File Named On The Command Line By A Short Path Is Remembered By Its Whole Path
    [Tags]    p1
    ${dir}=    Make Temp Directory
    Create File    ${dir}/orders.json    [1, 2]
    ${args}=    Create List    ./orders.json
    Launch Jsonquery App    settings=${HS_KEPT}    args=${args}    cwd=${dir}
    History File Should Be There
    ${entry}=    History File Entry    0
    Should Be Equal    ${{ __import__('os').path.realpath($entry['file']) }}    ${{ __import__('os').path.realpath($dir + '/orders.json') }}
    Should Not Contain    ${entry}[file]    /./
    Entry Should Read    0    orders.json

TC-HIS-039 A File Opened By Its Path In The Source Field Is Remembered Once However Often It Is Opened
    [Tags]    p1
    ${file}=    Launch On File
    Run In Box    .[0]
    History File Should Hold    jq:.[0]    file:${file}
    Load Path In Source Field    ${file}
    History File Should Hold    file:${file}    jq:.[0]

TC-HIS-040 A File That Is Not JSON, Or Not There, Is Not Remembered
    [Tags]    p1
    ${file}=    Launch On File
    ${dir}=    Make Temp Directory
    Create File    ${dir}/broken.json    [1, 2
    Load Path In Source Field    ${dir}/broken.json
    Load Path In Source Field    ${dir}/none.json
    History File Should Go On Holding    file:${file}

TC-HIS-041 A Web Address That Loads Is Remembered, And One That Does Not Is Not
    [Tags]    p1
    ${served}=    Create Dictionary    valid.json={"rate": 7}
    ${base}=    Serve These Files    ${served}
    Launch Jsonquery App    settings=${HS_KEPT}
    Load Path In Source Field    ${base}/valid.json
    History File Should Hold    url:${base}/valid.json
    Load Path In Source Field    ${base}/nothing.json
    History File Should Go On Holding    url:${base}/valid.json
    Run In Box    .rate
    ${newest}=    History File Entry    0
    Should Match Regexp    ${newest}[on]    ^127\\.0\\.0\\.1:\\d+$

TC-HIS-042 Pasted JSON Is Not Remembered, And A Query On It Says Nothing Of What It Ran On
    [Tags]    p1
    Launch Jsonquery App    settings=${HS_KEPT}
    Set Clipboard    [{"name": "Zoe"}]
    Click At    230    400
    Press Keys    ctrl    v
    Wait Until Region Matches    @{HS_STATUS}    [Pp]arsed    timeout=6
    Run In Box    .[0].name
    History File Should Hold    jq:.[0].name
    ${entry}=    History File Entry    0
    Should Not Contain    ${entry}    on
    ${text}=    History File Text
    Should Not Contain    ${text}    Zoe

TC-HIS-043 What Is Piped Into The App Is Not Remembered
    [Tags]    p2
    Launch Jsonquery App    settings=${HS_KEPT}    args=${{ ['-'] }}    stdin_text=[{"name": "Zoe"}]
    Wait Until Region Matches    @{HS_STATUS}    [Pp]arsed    timeout=6
    Run In Box    .[0]
    History File Should Go On Holding    jq:.[0]

TC-HIS-044 A Query That Another Takes The Place Of Is Remembered Too
    [Documentation]    The first is slow (a result now and then from some hundred millions of numbers: jq is stopped between two results). Ctrl+Enter waits for it; Run in the pane takes its place at once.
    [Tags]    p2
    ${file}=    Launch On File    jq:.[1].name
    Put In Box    range(900000000) | select(. % 100000 == 7)
    Press Keys    ctrl    enter
    Sleep    0.3s
    Click Entry    1
    Click At Foot    ${HS_RUN_X}
    Results Text Should Be    Linus
    History File Should Hold    jq:.[1].name    jq:range(900000000) | select(. % 100000 == 7)    file:${file}    timeout=15

TC-HIS-049 A Query That Is Cancelled Is Remembered, To Be Run Again Or Mended
    [Documentation]    While it runs, Cancel is where Run is.
    [Tags]    p2
    ${file}=    Launch On File
    Put In Box    range(900000000) | select(. % 100000 == 7)
    Press Keys    ctrl    enter
    Sleep    0.4s
    Click At    100    39
    History File Should Hold    jq:range(900000000) | select(. % 100000 == 7)    file:${file}    timeout=6
    Wait Until Region Matches    @{HS_STATUS}    (?i)cancel|stopp    timeout=6

TC-HIS-045 No More Than 5,000 Queries And 5,000 Files Are Remembered, The Newest Of Each
    [Documentation]    The history starts with as many as it holds: another query drops the oldest query and no file.
    [Tags]    p1
    ${items}=    Evaluate    [f"jq:.q{i}" for i in range(5000)] + [f"file:/nowhere/{i}.json" for i in range(4999)]
    ${file}=    Launch On File    @{items}
    History File Count Should Be    5000    5000
    Run In Box    .[0]
    ${text}=    Wait Until Keyword Succeeds    10x    0.5s    History Text With    ".[0]"
    History File Count Should Be    5000    5000
    Should Not Contain    ${text}    ".q4999"
    Should Contain    ${text}    ".q4998"
    Should Contain    ${text}    /nowhere/4998.json
    ${dir}=    Make Temp Directory
    Create File    ${dir}/another.json    []
    Load Path In Source Field    ${dir}/another.json
    ${text}=    Wait Until Keyword Succeeds    10x    0.5s    History Text With    another.json
    History File Count Should Be    5000    5000
    Should Not Contain    ${text}    /nowhere/4998.json
    Should Contain    ${text}    ".q4998"

TC-HIS-046 A Long Query Is In The List And In The File As Any Other
    [Documentation]    24 KB of it.
    [Tags]    p2
    ${file}=    Launch On File
    ${long}=    Evaluate    ".[0] | .name" + " | ." * 6000
    Run In Box    ${long}
    Entry Should Read    0    name
    Entry Should Have Tag    0    jq
    History File Should Hold    jq:${long}    file:${file}    timeout=6

TC-HIS-047 What An Assistant Asks For Itself Is Not Remembered, And What It Puts In The Window And Runs Is
    [Documentation]    `run_query` leaves the window as it is; `set_query` puts the query in the box and runs it.
    [Tags]    p1
    ${dir}=    Make Temp Directory
    Create File    ${dir}/people.json    [{"name": "Ada"}]
    ${args}=    Create List    ${dir}/people.json
    Launch Mcp App Serving    settings=${HS_KEPT}    args=${args}
    History File Should Hold    file:${dir}/people.json
    Mcp Tool Should Succeed    run_query    {"query": ".[].name"}
    History File Should Go On Holding    file:${dir}/people.json
    Mcp Tool Should Succeed    set_query    {"query": ".[0].name"}
    History File Should Hold    jq:.[0].name    file:${dir}/people.json

TC-HIS-048 What A Tool Opens In Its Own Box Is Not The Source, And Is Not Remembered
    [Documentation]    A file that is put on Format's page is read by the page; the Source is as it was.
    [Tags]    p2    docked
    ${dir}=    Make Temp Directory
    Create File    ${dir}/other.json    {"o": 1}
    ${file}=    Launch On File    file:${dir}/other.json    settings={"tools": "docked", "history": {"pane": "open", "keep": true}}
    History File Should Hold    file:${file}    file:${dir}/other.json
    Show Docked Tab    format
    Without Layout Shift    Double Click At    ${HS_ROW_X}    ${{ 86 + 23 + 36 + 18 }}
    Without Layout Shift    Wait Until Region Contains Text    8    56    458    344    other    timeout=6
    History File Should Go On Holding    file:${file}    file:${dir}/other.json

*** Keywords ***
Load Path In Source Field
    [Documentation]    A path or an address pasted in the Source field, and Enter.
    [Arguments]    ${path}
    Set Clipboard    ${path}
    Click At    300    11
    Sleep    0.2s
    Press Keys    ctrl    a
    Press Keys    ctrl    v
    Sleep    0.2s
    Press Key    return
    Sleep    1s

History Text With
    [Arguments]    ${part}
    ${text}=    History File Text
    Should Contain    ${text}    ${part}
    RETURN    ${text}
