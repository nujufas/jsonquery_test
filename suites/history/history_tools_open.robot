*** Settings ***
Documentation     A run of a tool, opened from the history -- see docs/28_history.md. Its page is put back as it was, in place of what is
...               on it, and is not run; Run runs it. That a page was put back to the letter is seen by running it: the run it makes
...               has to be the one that was opened, which then is the newest and still there once.
Resource          ../../resources/history_tools.resource
Force Tags        history    history-tools
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Teardown     Close Jsonquery App

*** Test Cases ***
TC-HIS-220 A Double Click Puts Merge Back With Its Files And Its Filter
    [Tags]    p1
    [Template]    Opened Run Should Be As It Was
    merge

TC-HIS-221 A Double Click Puts Format Back With Its Text And How It Is Written
    [Tags]    p1
    [Template]    Opened Run Should Be As It Was
    format

TC-HIS-222 A Double Click Puts Diff Back With Its File And Its Text, Each In Its Box
    [Tags]    p1
    [Template]    Opened Run Should Be As It Was
    diff

TC-HIS-223 A Double Click Puts Patch Back With Its Kind
    [Tags]    p1
    [Template]    Opened Run Should Be As It Was
    patch

TC-HIS-224 A Double Click Puts Validate Back With Formats Not Checked
    [Tags]    p1
    [Template]    Opened Run Should Be As It Was
    validate

TC-HIS-225 A Double Click Puts Create Schema Back With Its Draft And Its Ticks
    [Tags]    p1
    [Template]    Opened Run Should Be As It Was
    create

TC-HIS-226 Run At The Foot Opens And Runs, In Every Tool
    [Tags]    p1
    ${runs}=    One Of Each
    @{order}=    Create List    @{runs.values()}
    Launch With Runs    @{order}
    FOR    ${tool}    IN    @{HT_TOOLS}
        Use Pane
        ${row}=    Evaluate    $order.index($runs[$tool])
        Click Entry    ${row}
        Click At Foot    ${HS_RUN_X}
        Page Should Be In Front    ${tool}
        Page Status Should Match    ${HT_RAN}[${tool}]
        ${order}=    Evaluate    [$runs[$tool]] + [r for r in $order if r != $runs[$tool]]
        History File Should Hold    @{order}
    END

TC-HIS-227 Open At The Foot And In The Menu Do Not Run, And Run In The Menu Does
    [Tags]    p1
    ${runs}=    One Of Each
    Launch With Runs    ${runs}[format]    ${runs}[patch]    ${runs}[diff]
    Click Entry    1
    Click At Foot    ${HS_OPEN_X}
    Page Should Be In Front    patch
    Page Should Not Have Run    patch
    Use Pane
    Pick From Tool Menu    2    open
    Page Should Be In Front    diff
    Page Should Not Have Run    diff
    History File Should Hold    ${runs}[format]    ${runs}[patch]    ${runs}[diff]
    Use Pane
    Pick From Tool Menu    2    run
    Page Should Be In Front    diff
    Page Status Should Match    ${HT_RAN}[diff]
    History File Should Hold    ${runs}[diff]    ${runs}[format]    ${runs}[patch]

TC-HIS-228 One Click Only Picks A Run: No Page Comes, And The Query Box Is As It Was
    [Tags]    p1
    ${runs}=    One Of Each
    Launch With Runs    ${runs}[format]    ${runs}[diff]
    Put In Box    .mine
    Click Entry    1
    Entry Should Be Picked    1
    IF    $HT_PLACE == 'docked'
        Docked Tab Should Be Selected    json
    ELSE
        ${there}=    Window Exists    ${TOOLS_WINDOW}
        Should Not Be True    ${there}
    END
    Double Click Entry    1
    Page Should Be In Front    diff
    IF    $HT_PLACE == 'docked'    Show Docked Tab    json    ELSE    Switch To Main Window
    Box Should Hold    .mine

TC-HIS-229 What Is On The Page Gives Way, Its Result And Its Options Too
    [Tags]    p1
    ${plain}=    Tool Run    format    text:{"was": 1}
    Launch With Runs    ${plain}
    Use Tool    format
    Put In Page Box    ${HT_BOX_X}    ${HT_BOX_Y}    {"now": 2}
    Pick Indent    Minified
    Click At    ${SORT_KEYS_X}    ${COMMAND_Y}
    Run The Page    format
    ${mine}=    Tool Run    format    text:{"now": 2}    indent=minified    sort_keys=${True}
    History File Should Hold    ${mine}    ${plain}
    Use Pane
    Double Click Entry    1
    Page Should Be In Front    format
    Page Should Not Have Run    format
    Run The Page    format
    History File Should Hold    ${plain}    ${mine}

TC-HIS-230 A File Is Read Again: What Is In It Now Is What Is Opened
    [Tags]    p1
    ${dir}=    Make Files    doc={"before": 1}
    ${run}=    Tool Run    format    file:${dir}/doc.json
    Launch With Runs    ${run}
    Create File    ${dir}/doc.json    {"afterwards": 1}
    Double Click Entry    0
    Page Should Be In Front    format
    Wait Until Region Contains Text    12    78    400    16    afterwards    timeout=5
    Run The Page    format
    History File Should Hold    ${run}

TC-HIS-231 A File That Is Gone Leaves Its Box Empty And Says Why, And The Other Box Is As It Was
    [Tags]    p1
    ${dir}=    Make Files    here={"mango": 1}
    ${run}=    Tool Run    diff    file:${dir}/here.json    file:${dir}/away.json
    Launch With Runs    ${run}    jq:.alpha
    Double Click Entry    0
    Page Should Be In Front    diff
    Wait Until Region Contains Text    20    86    400    16    mango    timeout=5
    # (Over the box, cut off by its buttons; on hover all of it, once.)
    ${x}    ${y}    ${width}=    Set Variable If    $HT_PLACE == 'docked'    ${{ (532, 63, 152) }}    ${{ (508, 63, 138) }}
    Wait Until Region Matches    ${x}    ${y}    ${width}    17    Could ?not ?read ?away    timeout=5
    Move Mouse To    ${{ $x + 40 }}    71
    Wait Until Region Matches    ${x}    86    370    24    away.?json: ?No ?such ?file    timeout=5
    Region Should Not Contain Text    ${x}    114    370    26    No such
    Use Pane
    Click Entry    0
    Click At Foot    ${HS_RUN_X}
    Page Should Be In Front    diff
    Page Should Not Have Run    diff
    History File Should Go On Holding    ${run}    jq:.alpha

TC-HIS-232 A Text That Was Not Remembered Is Said In Its Box
    [Tags]    p1
    ${run}=    Tool Run    validate    gone:Typed text, 3.0 MB    text:{"type": "object"}
    Launch With Runs    ${run}
    Double Click Entry    0
    Page Should Be In Front    validate
    ${width}=    Set Variable If    $HT_PLACE == 'docked'    136    116
    Wait Until Region Matches    88    54    ${width}    18    Not ?in ?the ?histor    timeout=5
    Move Mouse To    130    63
    Wait Until Region Matches    88    78    300    24    Typed ?text, ?3.0 ?MB    timeout=5
    Wait Until Region Contains Text    12    ${{ 330 if $HT_PLACE != "docked" else 440 }}    400    18    object    timeout=5

TC-HIS-233 A Text Of Over 1 MB Is Held By Its Box And Runs As It Was
    [Documentation]    Too big for a box to show, and under the quarter of the 10 MB that one entry may take.
    [Tags]    p2
    ${text}=    Evaluate    json.dumps(["x" * 100] * 15000)    modules=json
    ${run}=    Tool Run    format    text:${text}    indent=minified
    Launch With Runs    jq:.alpha    ${run}
    Double Click Entry    1
    Page Should Be In Front    format
    The Page Should Say    used ?as ?it ?is
    Run The Page    format
    History File Should Hold    ${run}    jq:.alpha

TC-HIS-234 A Run Comes To The Front Whatever Page Is, And Again After The Tools Were Closed
    [Documentation]    With the Tools in their window; docked, whatever tab is in front.
    [Tags]    p1
    ${runs}=    One Of Each
    Launch With Runs    ${runs}[create]    ${runs}[merge]
    Use Tool    validate
    Use Pane
    Double Click Entry    0
    Page Should Be In Front    create
    IF    $HT_PLACE == 'docked'
        Show Docked Tab    json
    ELSE
        Close Window    ${TOOLS_WINDOW}
        Wait Until Window Closes    ${TOOLS_WINDOW}
    END
    Use Pane
    Double Click Entry    1
    Page Should Be In Front    merge
    Run The Page    merge
    History File Should Hold    ${runs}[merge]    ${runs}[create]

TC-HIS-235 A Run Carried Onto The Main View Opens In Its Tool, And Says So On The Way
    [Tags]    p1
    ${runs}=    One Of Each
    Launch With Runs    jq:.alpha    ${runs}[diff]
    Carry Run To    1    400    400
    Wait Until Region Matches    300    375    640    90    Open.*in ?Diff ?JSON    timeout=5
    Mouse Up
    Page Should Be In Front    diff
    Page Should Not Have Run    diff
    Run The Page    diff
    History File Should Hold    ${runs}[diff]    jq:.alpha

TC-HIS-236 A Run Let Go On The Pane, Or After Escape, Opens Nothing
    [Tags]    p2
    ${runs}=    One Of Each
    Launch With Runs    jq:.alpha    ${runs}[diff]
    Carry Run To    1    1070    400
    Mouse Up
    No Page Should Have Come
    Carry Run To    1    400    400
    Press Key    escape
    Sleep    0.3s
    Mouse Up
    No Page Should Have Come
    History File Should Go On Holding    jq:.alpha    ${runs}[diff]

TC-HIS-237 A Run Is Carried Onto The Page Of Another Tool, And Its Own Comes
    [Tags]    p2    docked
    Launch In Tabs With The Runs Of    format    validate
    Show Docked Tab    validate
    Set Layout Shift    ${DY}
    Carry Run To    0    400    400
    Wait Until Region Matches    300    375    640    90    Open.*in ?Format ?JSON    timeout=5
    Mouse Up
    Without Layout Shift    Docked Tab Should Be Selected    format

TC-HIS-238 The Open Document And The Query Are Left Alone By A Run That Is Opened Or Run
    [Tags]    p1
    ${run}=    Tool Run    format    text:{"other": 1}
    ${file}=    Launch On File    ${run}
    Run In Box    .[0].name
    History File Should Hold    jq:.[0].name    file:${file}    ${run}
    Click Entry    2
    Click At Foot    ${HS_RUN_X}
    Page Should Be In Front    format
    Page Status Should Match    ${HT_RAN}[format]
    IF    $HT_PLACE == 'docked'    Show Docked Tab    json    ELSE    Switch To Main Window
    Results Text Should Be    Ada
    Box Should Hold    .[0].name
    Region Should Contain Text    @{HS_SOURCE}    2 items
    History File Should Hold    ${run}    jq:.[0].name    file:${file}

TC-HIS-239 A Merge With A File That Is Gone Is Opened With Its List, And Does Not Run
    [Tags]    p2
    ${dir}=    Make Files    here=[1]
    ${run}=    Tool Run    merge    file:${dir}/here.json    file:${dir}/away.json
    Launch With Runs    jq:.alpha    ${run}
    Click Entry    1
    Click At Foot    ${HS_RUN_X}
    Page Should Be In Front    merge
    Wait Until Region Matches    8    130    433    60    away    timeout=5
    Page Should Not Have Run    merge
    History File Should Go On Holding    jq:.alpha    ${run}

TC-HIS-240 A Row Is Opened And Run Again And Again Without A Change To What It Is
    [Tags]    p2
    ${runs}=    One Of Each
    Launch With Runs    ${runs}[patch]    ${runs}[create]
    FOR    ${i}    IN RANGE    3
        Use Pane
        Click Entry    1
        Click At Foot    ${HS_RUN_X}
        Page Should Be In Front    ${{ ['create', 'patch'][$i % 2] }}
        Page Status Should Match    ${HT_RAN}[${{ ['create', 'patch'][$i % 2] }}]
    END
    History File Should Hold    ${runs}[create]    ${runs}[patch]

*** Keywords ***
Opened Run Should Be As It Was
    [Documentation]    A double click on the oldest of six runs brings its page, not run; the page's own button then makes the run
    ...    that was opened: it is the newest, and there once.
    [Arguments]    ${tool}
    ${runs}=    One Of Each
    @{others}=    Evaluate    [run for name, run in $runs.items() if name != $tool]
    Launch With Runs    @{others}    ${runs}[${tool}]
    Double Click Entry    5
    Page Should Be In Front    ${tool}
    Page Should Not Have Run    ${tool}
    History File Should Hold    @{others}    ${runs}[${tool}]
    Run The Page    ${tool}
    History File Should Hold    ${runs}[${tool}]    @{others}

The Page Should Say
    [Documentation]    Somewhere on the page, in the text of the app.
    [Arguments]    ${pattern}
    IF    $HT_PLACE == 'docked'
        Wait Until Region Matches    0    46    940    730    ${pattern}    timeout=6
    ELSE
        Wait Until Region Matches    0    46    900    510    ${pattern}    timeout=6
    END

Carry Run To
    [Documentation]    The button pressed on a row and the pointer taken to the point, the button kept down.
    [Arguments]    ${row}    ${x}    ${y}
    ${from}=    Entry Y    ${row}
    Mouse Down At    ${HS_ROW_X}    ${from}
    Move Mouse Slowly To    ${x}    ${y}    duration=0.6
    Sleep    0.3s

No Page Should Have Come
    Sleep    0.6s
    IF    $HT_PLACE == 'docked'
        Docked Tab Should Be Selected    json
    ELSE
        ${there}=    Window Exists    ${TOOLS_WINDOW}
        Should Not Be True    ${there}
    END

Launch In Tabs With The Runs Of
    [Documentation]    The Tools docked by the settings, whatever this run has.
    [Arguments]    @{tools}
    ${runs}=    One Of Each
    @{items}=    Evaluate    [$runs[tool] for tool in $tools]
    Launch With History    @{items}    settings={"tools": "docked", "history": {"pane": "open", "keep": true}}
