*** Settings ***
Documentation     The rows of the tools that ran, in the list of the history -- see docs/28_history.md: their two lines and their tag,
...               the row in full at the foot, the chip, the filter, a file that is gone, the menu, and what is kept of them from one
...               start to the next.
Resource          ../../resources/history_tools.resource
Force Tags        history    history-tools
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Teardown     Close Jsonquery App

*** Test Cases ***
TC-HIS-200 A Row Says What The Tool Ran On, How Its Page Was Set, And Which Tool It Was
    [Documentation]    Diff has a "vs" between its two and nothing on its second line; the others a "+".
    [Tags]    p1
    ${runs}=    One Of Each
    Launch With Runs    @{runs.values()}
    Tool Row Should Read    0    merge    old.?json ?\\+ ?new.?json    map
    Tool Row Should Read    1    format    zebra.*apple    4 ?spaces, ?sorted ?keys
    Tool Row Should Read    2    diff    old.?json ?vs ?.{0,2}"?a
    Tool Row Should Read    3    patch    old.?json ?\\+ ?.*null    Merge ?patch
    Tool Row Should Read    4    validate    new.?json ?\\+ ?rules.?json    Formats ?not ?checked
    Tool Row Should Read    5    create    new.?json    Draft ?7

TC-HIS-201 The Second Line Is The Name Of A Ready-Made Filter, And Each Way Of Writing
    [Tags]    p2
    ${append}=    Tool Run    merge    file:/a.json    file:/b.json
    ${unique}=    Tool Run    merge    file:/a.json    file:/b.json    filter=add | unique
    ${deep}=    Tool Run    merge    file:/a.json    file:/b.json    filter=reduce .[] as $file ({}; . * $file)
    ${bundle}=    Tool Run    merge    file:/a.json    file:/b.json    filter=[range(0; length) as $i | {file: $files[$i], data: .[$i]}]
    ${tab}=    Tool Run    format    text:[1]    indent=tab
    ${ascii}=    Tool Run    format    text:[1]    indent=minified    ascii_only=${True}
    ${operations}=    Tool Run    patch    text:[1]    text:[]
    ${newest}=    Tool Run    create    text:[1]
    # (The files are not there, which the second line would say in place of the filter.)
    ${dir}=    Make Files    a=[1]    b=[2]
    @{all}=    Evaluate    [r.replace('/a.json', $dir + '/a.json').replace('/b.json', $dir + '/b.json') for r in [$append, $unique, $deep, $bundle, $tab, $ascii, $operations, $newest]]
    Launch With Runs    @{all}
    Tool Row Should Read    0    merge    a.?json    Append ?arrays
    Tool Row Should Read    1    merge    a.?json    sorted ?and ?de
    Tool Row Should Read    2    merge    a.?json    Deep.?merge
    Tool Row Should Read    3    merge    a.?json    Bundle ?by ?file
    Tool Row Should Read    4    format    1    Tab
    Tool Row Should Read    5    format    1    Minified, ?ASCII
    ${y}=    Entry Y    6
    Region Should Not Contain Text    948    ${{ $y + 1 }}    150    16    patch
    Tool Row Should Read    7    create    1    Draft ?2020.?12

TC-HIS-202 A Long Text Of Many Lines Is Its Beginning On One Line, And The Tag Has Its Room
    [Tags]    p2
    ${text}=    Evaluate    '{\\n' + ',\\n'.join('"member%d": "value %d"' % (i, i) for i in range(300)) + '\\n}'
    ${run}=    Tool Run    validate    text:${text}    text:{"type": "object"}
    Launch With Runs    ${run}    jq:.alpha
    Tool Row Should Read    0    validate    member0.*value
    Entry Should Read    1    alpha

TC-HIS-203 The Foot Has The Run In Full: The Tool, How It Was Set, And Each Box By Its Name
    [Tags]    p1
    ${runs}=    One Of Each
    Launch With Runs    @{runs.values()}
    Foot Of Row Should Say    0    Merge ?JSON    Filter: ?map    old\\.? ?json    new\\.? ?json
    Foot Of Row Should Say    1    Format ?JSON    4 ?spaces, ?sorted    Input:    zebra
    Foot Of Row Should Say    2    Diff ?JSON    Left:    old\\.? ?json    Right:
    Foot Of Row Should Say    3    Patch ?JSON    Merge ?patch    Document:    Patch:    null
    Foot Of Row Should Say    4    Validate ?Schema    Formats ?not ?checked    Document:    Schema:    rules\\.? ?json
    Foot Of Row Should Say    5    Create ?Schema    Draft ?7    Document:    new\\.? ?json

TC-HIS-204 What Is Not Remembered Of A Run Is Said At The Foot And In Its Row
    [Tags]    p2
    ${run}=    Tool Run    diff    gone:Typed text, 3.0 MB    text:{"b": 2}
    Launch With Runs    ${run}
    Tool Row Should Read    0    diff    Typed ?text, ?3.0 ?MB ?vs
    Foot Of Row Should Say    0    Left: ?Typed ?text    not\\s*remembered    Right:

TC-HIS-205 The Chip Tools Leaves The Tools, And The Others Leave Them Out
    [Tags]    p1
    ${dir}=    Make Files    kept={"a": 1}
    ${format}=    Tool Run    format    text:{"mango": 1}
    ${diff}=    Tool Run    diff    text:{"kiwi": 1}    text:{"kiwi": 2}
    Launch With Runs    ${format}    jq:.alpha    ${diff}    file:${dir}/kept.json
    Click History Chip    tools
    History Should Show    mango    kiwi
    History Should Not Show    alpha    kept
    Click History Chip    queries
    History Should Show    alpha
    History Should Not Show    mango    kiwi    kept
    Click History Chip    files
    History Should Show    kept
    History Should Not Show    mango    kiwi    alpha
    Click History Chip    all
    History Should Show    mango    alpha    kiwi    kept

TC-HIS-206 The Filter Finds A Run By Its Tool, Its Options, A Path And What Was Typed
    [Documentation]    Also what the row has no room for: the end of a long text, a folder.
    [Tags]    p1
    ${dir}=    Make Files    a={"a": 1}
    ${text}=    Evaluate    '{"first": "x", ' + ', '.join('"m%d": 1' % i for i in range(50)) + ', "needle": 1}'
    ${format}=    Tool Run    format    text:${text}    sort_keys=${True}
    ${create}=    Tool Run    create    file:${dir}/a.json    draft=Draft 4
    Launch With Runs    ${format}    ${create}    jq:.alpha
    Type In History Filter    NEEDLE
    Only Row Should Be    format
    Type In History Filter    sorted keys
    Only Row Should Be    format
    Type In History Filter    create schema
    Only Row Should Be    create
    Type In History Filter    ${dir}
    Only Row Should Be    create
    Type In History Filter    no such thing
    History Should Show    Nothing in the history matches

TC-HIS-207 A Run Whose File Is Gone Is Dim And Names It, And Is As It Was When The File Is Back
    [Tags]    p1
    ${dir}=    Make Files    here={"a": 1}    away={"a": 2}
    ${diff}=    Tool Run    diff    file:${dir}/here.json    file:${dir}/away.json
    ${format}=    Tool Run    format    file:${dir}/here.json
    Remove File    ${dir}/away.json
    Launch With Runs    ${diff}    ${format}
    Tool Row Should Read    0    diff    here.?json ?vs ?away    Not ?found: ?away.?json
    Tool Row Should Read    1    format    here.?json    2 ?spaces
    Title Should Be Dim    0
    Title Should Be Bright    1
    Create File    ${dir}/away.json    {"a": 2}
    # (The files are looked for again with the next change of the history.)
    Use Tool    format
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    [1]
    Run The Page    format
    Use Pane
    Title Should Be Bright    1
    Entry Should Read    1    here.?json ?vs ?away
    ${y}=    Entry Y    1
    Region Should Not Contain Text    948    ${{ $y + 1 }}    250    16    Not found

TC-HIS-208 The Menu Of A Run Has Open, Run And Remove, And No Copy And No Save
    [Tags]    p1
    ${run}=    Tool Run    format    text:{"a": 1}
    Launch With Runs    ${run}
    ${y}=    Entry Y    0
    Open Entry Menu    ${y}
    @{menu}=    Create List    ${{ int($HS_ROW_X) + 2 }}    ${{ $y + 4 }}    165    85
    Region Should Contain Text    @{menu}    Open
    Region Should Contain Text    @{menu}    Run
    Region Should Not Contain Text    @{menu}    Copy
    Region Should Not Contain Text    @{menu}    Save
    Press Key    escape
    History File Should Go On Holding    ${run}

TC-HIS-209 The Foot Of A Run Has Open And Run, And No Save
    [Tags]    p2
    ${run}=    Tool Run    format    text:{"a": 1}
    Launch With Runs    ${run}    jq:.alpha
    Click Entry    1
    Without Layout Shift    Region Should Contain Text    948    750    250    24    Save
    Click Entry    0
    Without Layout Shift    Region Should Contain Text    948    750    250    24    Run
    Without Layout Shift    Region Should Not Contain Text    948    750    250    24    Save

TC-HIS-210 Remove Takes One Run Out And Leaves The Others And Its Files
    [Tags]    p1
    ${runs}=    One Of Each
    Launch With Runs    @{runs.values()}
    Pick From Tool Menu    2    remove
    History File Should Hold    ${runs}[merge]    ${runs}[format]    ${runs}[patch]    ${runs}[validate]    ${runs}[create]
    Tool Row Should Read    2    patch    old.?json
    ${path}=    Evaluate    json.loads($runs["diff"][5:])["inputs"][0]["file"]    modules=json
    File Should Exist    ${path}
    Click At    ${HS_CLOCK_X}    ${HS_CLOCK_Y}
    History File Should Go On Holding    ${runs}[merge]    ${runs}[format]    ${runs}[patch]    ${runs}[validate]    ${runs}[create]

TC-HIS-211 Clear Takes The Runs Out With The Rest
    [Tags]    p1
    ${runs}=    One Of Each
    Launch With Runs    @{runs.values()}    jq:.alpha
    Pick From History Menu    clear
    Click At Foot    ${HS_CLEAR_YES_X}
    History File Should Not Be There
    History Should Show    listed here

TC-HIS-212 The Runs Are There Again The Next Time The App Is Started, And Can Be Opened
    [Tags]    p1
    Launch Jsonquery App    settings=${HS_KEPT}
    Use Tool    format
    Pick Indent    4 spaces
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    {"kept": 1}
    Run The Page    format
    ${run}=    Tool Run    format    text:{"kept": 1}    indent=${4}
    History File Should Hold    ${run}
    Use Pane
    Start Again
    Use Pane
    Tool Row Should Read    0    format    kept    4 ?spaces
    Double Click Entry    0
    Page Should Be In Front    format
    Run The Page    format
    History File Should Hold    ${run}

TC-HIS-213 A Run That The File Has Wrong Is Left Out, One Without Options Is As The Page Starts, And The Rest Is Read
    [Tags]    p1
    ${good}=    Tool Run    diff    text:[1]    text:[2]
    ${wrong}=    Evaluate    ['tool:' + json.dumps(e) for e in [{"tool": "sql", "options": {}, "inputs": [{"text": "1"}]}, {"tool": "diff", "options": {}}, {"tool": "format", "options": {}, "inputs": [7]}, {"tool": "merge", "options": {}, "inputs": []}, {"tool": 3, "inputs": []}]]    modules=json
    ${bare}=    Evaluate    'tool:' + json.dumps({"tool": "format", "options": {"indent": 77, "sort_keys": "yes"}, "inputs": [{"text": "[5]"}]})    modules=json
    Launch With Runs    @{wrong}    ${good}    ${bare}    jq:.alpha
    Tool Row Should Read    0    diff    1.*vs.*2
    Tool Row Should Read    1    format    5    2 ?spaces
    Entry Should Read    2    alpha
    Pick From Entry Menu    2    remove
    ${plain}=    Tool Run    format    text:[5]
    History File Should Hold    ${good}    ${plain}

TC-HIS-214 A Run Of Another Window Of The App Is Kept, And Shown With The Next Change
    [Tags]    p2
    ${mine}=    Tool Run    format    text:{"mine": 1}
    ${theirs}=    Tool Run    diff    text:{"theirs": 1}    text:{"theirs": 2}
    Launch With Runs    jq:.alpha
    Another Window Adds    ${theirs}
    Use Tool    format
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    {"mine": 1}
    Run The Page    format
    History File Should Hold    ${mine}    ${theirs}    jq:.alpha
    Use Pane
    Tool Row Should Read    1    diff    theirs

TC-HIS-215 The Tools Have 5,000 Of Their Own Beside The Queries And The Files
    [Tags]    p2
    @{items}=    Evaluate    ['tool:' + json.dumps({"tool": "format", "options": {}, "inputs": [{"text": "[%d]" % i}]}) for i in range(5003)] + ['jq:.q%d' % i for i in range(5001)] + ['file:/f%d.json' % i for i in range(5002)]    modules=json
    Launch With Runs    @{items}
    Use Tool    format
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    {"one": "more"}
    Run The Page    format
    History File Count Should Be    5000    5000    tools=5000
    ${entry}=    History File Entry
    Should Be Equal    ${entry}[inputs][0][text]    {"one": "more"}
    ${last}=    History File Entry    4999
    Should Be Equal    ${last}[inputs][0][text]    [4998]

TC-HIS-216 The Rows Of The Tools Are Readable In The Light Theme
    [Tags]    p2
    ${runs}=    One Of Each
    Launch With Runs    @{runs.values()}    settings={"theme": "light", "history": {"pane": "open", "keep": true}}
    Entry Should Read    0    old.{0,2}json ?\\+ ?new.{0,2}json    map
    Entry Should Read    1    zebra    4 ?spaces
    ${y}=    Entry Y    0
    Wait Until Region Matches    1138    ${{ $y - 17 }}    60    20    merge    timeout=5
    Entry Should Read    4    new.?json ?\\+ ?rules    Formats ?not ?checked

*** Keywords ***
Foot Of Row Should Say
    [Arguments]    ${row}    @{patterns}
    Click Entry    ${row}
    FOR    ${pattern}    IN    @{patterns}
        Without Layout Shift    Wait Until Region Matches    @{HS_DETAILS}    ${pattern}    timeout=5
    END

Only Row Should Be
    [Documentation]    One row is left in the list, and its tag is this.
    [Arguments]    ${tag}
    ${y}=    Entry Y    0
    Wait Until Region Matches    1138    ${{ $y - 17 }}    60    20    ${tag}    timeout=5
    ${next}=    Entry Y    1
    Run Keyword And Expect Error    Nothing as bright as*
    ...    Get Ink Bounds    950    ${{ $next - 17 }}    240    34    threshold=90

Title Should Be Dim
    [Arguments]    ${row}
    ${y}=    Entry Y    ${row}
    Wait Until Keyword Succeeds    8x    0.4s    Run Keyword And Expect Error    Nothing as bright as*
    ...    Get Ink Bounds    950    ${{ $y - 16 }}    150    18    threshold=125

Title Should Be Bright
    [Arguments]    ${row}
    ${y}=    Entry Y    ${row}
    Wait Until Keyword Succeeds    8x    0.4s    Get Ink Bounds    950    ${{ $y - 16 }}    150    18    threshold=125
