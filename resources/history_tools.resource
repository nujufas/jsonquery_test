*** Settings ***
Documentation     A tool that runs and the history that remembers it, for `suites/history/history_tools_*.robot` -- see
...               docs/28_history.md. The same cases are run with the Tools in their window and with the Tools docked (run_docked.sh):
...               a page is then a tab of the main window, 944 wide with the pane beside it, and not a window of 900. What a case
...               clicks on a page is where it is in both but for what is pinned at the right of a pane, and the status bar.
...
...               `Use Tool` goes to a page and `Use Pane` to the pane: from then on the points are the ones of that place.
Resource          history.resource
Resource          tools.resource

*** Variables ***
# Where the Tools are in this run: `window`, or `docked` (run_docked.sh sets it).
${HT_PLACE}               %{JQ_TOOLS_PLACE=window}
# The 🛠 in the toolbar, with the pane open.
${HT_TOOLS_X}             838
# The boxes of the pages: Format's and Create's is the first two's point as well; the second of two that are one over the other.
${HT_BOX_X}               200
${HT_BOX_Y}               190
${HT_SECOND_Y}            500
${HT_RIGHT_X}             650
# What is pinned at the right of a pane: `Open document` over the first box and over the second (its header is lower docked),
# `Use in Validate` of Create Schema, and the arrows between the columns of Diff.
&{HT_WINDOW}              open_document=343    second_header=315    use_in_validate=845    arrow=439
&{HT_DOCKED}              open_document=366    second_header=425    use_in_validate=889    arrow=461
# The six, in the order of their tabs.
@{HT_TOOLS}               merge    format    diff    patch    validate    create
# What the status bar says of a run of each, and only of a run.
&{HT_RAN}                 merge=Merged    format=Formatted    diff=Compared ?in    patch=Patched    validate=Valid|problem    create=Created
# ---- the pane's own ---------------------------------------------------------------------------------------------------
${HS_CHIP_TOOLS_X}        1063
${HS_TOOL_TAG}            ${{ (56, 56, 56) }}

*** Keywords ***
Use Tool
    [Documentation]    The page of a tool, in front.
    [Arguments]    ${tool}    ${button_x}=${HT_TOOLS_X}
    IF    $HT_PLACE == 'docked'
        Show Docked Tab    ${tool}
    ELSE
        ${there}=    Window Exists    ${TOOLS_WINDOW}
        IF    not $there
            Switch To Main Window
            Click At    ${button_x}    ${TOOLS_Y}
            Wait Until Window Exists    ${TOOLS_WINDOW}
        END
        Switch To Window    ${TOOLS_WINDOW}
        Pick Tool    ${tool}
    END

Use Page
    [Documentation]    The page that is in front, whichever that is.
    IF    $HT_PLACE == 'docked'
        Set Layout Shift    0
    ELSE
        Wait Until Window Exists    ${TOOLS_WINDOW}
        Switch To Window    ${TOOLS_WINDOW}
    END

Use Pane
    [Documentation]    The main window with the pane; docked, whatever the tab in front, the pane is a row of tabs lower.
    IF    $HT_PLACE == 'docked'
        Set Layout Shift    ${DY}
    ELSE
        Switch To Main Window
    END
    Look Away

Page Should Be In Front
    [Documentation]    The page of this tool is what is shown: its tab is the marked one.
    [Arguments]    ${tool}
    Use Page
    Wait Until Keyword Succeeds    8x    0.4s    Front Tab Should Be    ${tool}

Front Tab Should Be
    [Arguments]    ${tool}
    IF    $HT_PLACE == 'docked'
        Docked Tab Should Be Selected    ${tool}
    ELSE
        Tab Should Be Selected    ${tool}
    END

Page Status Should Match
    [Documentation]    The status bar, with a page in front, says something that has this in it (a regular expression).
    [Arguments]    ${pattern}
    @{region}=    Page Status Region
    Wait Until Region Matches    @{region}    ${pattern}    timeout=8

Page Status Should Not Match
    [Arguments]    ${pattern}
    @{region}=    Page Status Region
    ${said}=    Read Region Text    @{region}
    Should Not Match Regexp    ${said}    ${pattern}

Page Status Region
    IF    $HT_PLACE == 'docked'    RETURN    ${36}    ${778}    ${900}    ${22}
    RETURN    ${0}    ${558}    ${900}    ${22}

Put In Page Box
    [Documentation]    What a box of the page holds, pasted.
    [Arguments]    ${x}    ${y}    ${text}
    Paste Into Box    ${x}    ${y}    ${text}

Run The Page
    [Documentation]    The main button of the page, and what the status bar says when it ran.
    [Arguments]    ${tool}
    Press Main Button
    Look Away On Page
    Page Status Should Match    ${HT_RAN}[${tool}]

Pinned
    [Documentation]    Where something that is pinned at the right of a pane is, in this run: see `HT_WINDOW`.
    [Arguments]    ${name}
    ${places}=    Set Variable If    $HT_PLACE == 'docked'    ${HT_DOCKED}    ${HT_WINDOW}
    RETURN    ${places}[${name}]

Press Open Document
    [Documentation]    `Open document` over the first box of the page, or over the second.
    [Arguments]    ${box}=first
    ${x}=    Pinned    open_document
    ${second}=    Pinned    second_header
    Click At    ${x}    ${{ int($HEADER_Y) if $box == 'first' else int($second) }}
    Sleep    0.4s

Look Away On Page
    Move Mouse To    700    ${TAB_Y}
    Sleep    0.2s

Page Should Not Have Run
    [Documentation]    The page is put back and no more: its status says nothing of a result.
    [Arguments]    ${tool}
    Use Page
    Sleep    0.8s
    Page Status Should Not Match    ${HT_RAN}[${tool}]

Make Files
    [Documentation]    A folder of its own with these files (name=text), and its path: a short one,
    ...    whatever TMPDIR is, as the foot of the pane shows it in full and in few lines.
    [Arguments]    &{files}
    ${dir}=    Make Temp Directory    /tmp
    FOR    ${name}    ${text}    IN    &{files}
        Create File    ${dir}/${name}.json    ${text}
    END
    RETURN    ${dir}

One Of Each
    [Documentation]    A run of each tool in the order of the tabs, on two files of a folder of its own and on text, each with
    ...    options that are not the ones its page starts with. All of them can be run.
    ${dir}=    Make Files    old={"a": 1, "z": [1, 2]}    new={"a": 2, "z": [1, 2, 3]}    rules={"type": "object"}
    ${merge}=    Tool Run    merge    file:${dir}/old.json    file:${dir}/new.json    filter=map(.a)
    ${format}=    Tool Run    format    text:{"zebra": 1, "apple": [2, 3]}    indent=${4}    sort_keys=${True}
    ${diff}=    Tool Run    diff    file:${dir}/old.json    text:{"a": 1, "z": 5}
    ${patch}=    Tool Run    patch    file:${dir}/old.json    text:{"z": null}    merge_patch=${True}
    ${validate}=    Tool Run    validate    file:${dir}/new.json    file:${dir}/rules.json    check_formats=${False}
    ${create}=    Tool Run    create    file:${dir}/new.json    draft=Draft 7    required=${False}    closed=${True}
    ...    patterns=${False}    enums=${True}    bounds=${True}
    &{runs}=    Create Dictionary    merge=${merge}    format=${format}    diff=${diff}    patch=${patch}    validate=${validate}    create=${create}
    RETURN    ${runs}

Launch With Runs
    [Documentation]    The app with these runs, or whatever, in its history, and the pane open.
    [Arguments]    @{items}    &{named}
    Launch With History    @{items}    &{named}
    Use Pane

Tool Row Should Read
    [Documentation]    The two lines of a row of a tool, and its tag: the grey one, with the tool's short name.
    [Arguments]    ${row}    ${tag}    ${first}    ${second}=${EMPTY}
    Entry Should Read    ${row}    ${first}    ${second}
    ${y}=    Entry Y    ${row}
    Region Should Contain Color    1140    ${{ $y - 14 }}    58    14    @{HS_TOOL_TAG}    tolerance=6    msg=Row ${row} has no grey tag
    Wait Until Region Matches    1138    ${{ $y - 17 }}    60    20    ${tag}    timeout=5

Pick From Tool Menu
    [Documentation]    A right click on the row of a tool, and `open`, `run` or `remove`.
    [Arguments]    ${row}    ${item}
    ${y}=    Entry Y    ${row}
    ${down}=    Evaluate    {'open': 16, 'run': 37, 'remove': 67}[$item]
    Wait Until Keyword Succeeds    3x    0.4s    Open Entry Menu    ${y}
    Click At    ${{ int($HS_ROW_X) + 45 }}    ${{ $y + $down }}
    Sleep    0.5s
    Look Away
