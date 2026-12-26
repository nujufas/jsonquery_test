*** Settings ***
Documentation     The history pane, as the cases of `suites/history/` see it -- see docs/28_history.md. Points and regions are those
...               of the main window, 1200x800, Dark theme, with the pane OPEN (256 px wide, at the right: x 944-1200) and the
...               workspace not shown: the main view is then 944 wide, Source and Results have half of it each, and what the
...               toolbar and the Query row anchor at their right end is 256 px further left. The docked profile (run_docked.sh)
...               moves all of it but the foot of the pane down by the row of tabs, as it does the workspace's.
Library           Collections
Library           OperatingSystem
Library           history_file.py
Resource          workspace.resource
Resource          docked.resource

*** Variables ***
# The settings that show the pane, that keep the history as well, and that show the workspace too.
${HS_OPEN}                {"history": {"pane": "open"}}
${HS_KEPT}                {"history": {"pane": "open", "keep": true}}
${HS_KEPT_HIDDEN}         {"history": {"keep": true}}
${HS_BOTH}                {"history": {"pane": "open", "keep": true}, "workspace": {"pane": "open"}}
# The clock in the status bar (24 wide): the last of the buttons at the right, left of the 🔌; docked, left of the 🗗
# (resources/docked_main.py has that one). What it says on hover is over the bar.
${HS_CLOCK_X}             1059
${HS_CLOCK_Y}             789
@{HS_CLOCK_TIP}           640      716    500    56
# ---- the pane: its header, the line under it, the filter, the chips, the list -------------------------------------
${HS_LEFT}                944
@{HS_TITLE}               950      6      130    22
@{HS_LINE}                948      27     250    14
${HS_MENU_X}              1148
${HS_HIDE_X}              1180
${HS_HEADER_Y}            17
${HS_FILTER_X}            1070
${HS_FILTER_Y}            51
${HS_CHIPS_Y}             73
${HS_CHIP_ALL_X}          961
${HS_CHIP_QUERIES_X}      994
${HS_CHIP_FILES_X}        1031
# A row: two lines, 36 high. A point of it on neither its text nor its tag is between the lines at x 1090.
${HS_LIST_TOP}            86
${HS_ROW_HEIGHT}          36
${HS_ROW_X}               1000
@{HS_LIST}                948      86     250    630
# The strip that the folded pane is, at the right edge (26 wide): its arrow, and the pictured clock under it.
@{HS_STRIP}               1175     2     24     40
${HS_STRIP_X}             1187
${HS_STRIP_Y}             10
# ---- the menu of the three dots, under it ---------------------------------------------------------------------------
${HS_MENU_ITEM_X}         1010
${HS_REMEMBER_Y}          42
${HS_CLEAR_Y}             72
${HS_HIDE_ITEM_Y}         93
# ---- the foot: the picked row in full, or the question before the history is cleared. (It is anchored to the foot of the
# window: the docked profile does not move it, and `Without Layout Shift` is what clicks in it.) -------------------------
@{HS_DETAILS}             948      600    250    177
${HS_BUTTONS_Y}           761
${HS_OPEN_X}              972
${HS_RUN_X}               1016
${HS_SAVE_X}              1063
${HS_CLEAR_YES_X}         970
${HS_CLEAR_NO_X}          1018
${HS_SETTINGS_WINDOW}     JsonQuery — Settings
# ---- the main view beside it ------------------------------------------------------------------------------------------
${HS_QUERY_X}             600
${HS_QUERY_Y}             80
@{HS_STATUS}              36       777    900    23
@{HS_RESULTS}             476      156    464    575
@{HS_SOURCE}              4        156    464    575
${HS_TEXT_TAB_X}          603
${HS_TEXT_TAB_Y}          143
&{HS_ENGINE_X}            jq=746    pointer=780    jsonpath=831    jmespath=888
# The tags (their fill, dark theme), by what they say.
&{HS_TAGS}                jq=${{ (31, 53, 85) }}    JP=${{ (37, 64, 28) }}    JM=${{ (74, 48, 18) }}    PT=${{ (58, 39, 80) }}    json=${{ (56, 56, 56) }}    url=${{ (84, 76, 0) }}

*** Keywords ***
Launch With History
    [Documentation]    The app with these in its history, the first the newest (`jq:.a`, `file:/x.json`, `url:https://…`: see
    ...    history_file.py), remembered in history.json, and the pane open; `named` goes to `Launch Jsonquery App`.
    [Arguments]    @{items}    ${settings}=${HS_KEPT}    &{named}
    ${text}=    History Json    @{items}
    ${files}=    Create Dictionary    history.json=${text}
    Launch Jsonquery App    settings=${settings}    home_files=${files}    &{named}
    # (A case that docks the Tools by itself starts on the Json Query tab, which is a row of tabs lower.)
    IF    '"tools": "docked"' in $settings    Set Layout Shift    ${DY}
    Look Away
    IF    '"pane": "open"' in $settings    History Should Be Shown

Launch On File
    [Documentation]    The same, with a document open: people.json (four people: name, age, team), in a folder of its own.
    ...    The file is the newest entry of the history. Gives its path.
    [Arguments]    @{items}    ${settings}=${HS_KEPT}    &{named}
    ${dir}=    Make Temp Directory
    Create File    ${dir}/people.json    [{"name": "Ada", "age": 36}, {"name": "Linus", "age": 28}]
    ${args}=    Create List    ${dir}/people.json
    Launch With History    @{items}    settings=${settings}    args=${args}    &{named}
    Wait Until Region Matches    @{HS_STATUS}    [Pp]arsed    timeout=8
    RETURN    ${dir}/people.json

History Should Be Shown
    Wait Until Keyword Succeeds    6x    0.5s    Region Should Contain Text    @{HS_TITLE}    History

History Should Not Be Shown
    Wait Until Keyword Succeeds    6x    0.5s    Region Should Not Contain Text    @{HS_TITLE}    History

Click Clock
    Click At    ${HS_CLOCK_X}    ${HS_CLOCK_Y}
    Sleep    0.4s
    Look Away

Look Away
    [Documentation]    The pointer in the middle of the main view: what is under it is lit, or says what it is.
    Move Mouse To    300    620
    Sleep    0.2s

Strip Should Be Shown
    [Documentation]    The pane is folded: at the right edge is a strip with an arrow, and no pane.
    History Should Not Be Shown
    Get Ink Bounds    @{HS_STRIP}    threshold=60

Clock Should Be Bright
    [Documentation]    The pane, or its strip, is shown: the clock is drawn as bright as the other buttons (any channel over 150).
    Wait Until Keyword Succeeds    5x    0.3s    Get Ink Bounds    ${{ int($HS_CLOCK_X) - 7 }}    782    14    14    threshold=150

Clock Should Be Dim
    Wait Until Keyword Succeeds    5x    0.3s    Run Keyword And Expect Error    Nothing as bright as*
    ...    Get Ink Bounds    ${{ int($HS_CLOCK_X) - 7 }}    782    14    14    threshold=150
    Get Ink Bounds    ${{ int($HS_CLOCK_X) - 7 }}    782    14    14    threshold=60

Entry Y
    [Documentation]    The middle of row `row` of the list (0 is the first).
    [Arguments]    ${row}
    ${y}=    Evaluate    int($HS_LIST_TOP) + int($HS_ROW_HEIGHT) * int($row) + 18
    RETURN    ${y}

Entry Should Read
    [Documentation]    The two lines of a row have these in them (regular expressions, as OCR reads them: in the small font it often
    ...    loses a dot, and the folder of a file is where the run keeps its temporary files, so that a case looks for its first / or ~).
    [Arguments]    ${row}    ${first}    ${second}=${EMPTY}
    ${y}=    Entry Y    ${row}
    Wait Until Region Matches    948    ${{ $y - 17 }}    222    20    ${first}    timeout=5
    IF    $second    Wait Until Region Matches    948    ${{ $y + 1 }}    250    16    ${second}    timeout=5

Entry Should Have Tag
    [Arguments]    ${row}    ${tag}
    ${y}=    Entry Y    ${row}
    Region Should Contain Color    1140    ${{ $y - 14 }}    58    14    @{HS_TAGS}[${tag}]    tolerance=6    msg=Row ${row} has no ${tag} tag

Click Entry
    [Arguments]    ${row}
    ${y}=    Entry Y    ${row}
    Click At    ${HS_ROW_X}    ${y}
    Sleep    0.4s
    Look Away

Double Click Entry
    [Arguments]    ${row}
    ${y}=    Entry Y    ${row}
    Double Click At    ${HS_ROW_X}    ${y}
    Sleep    0.5s
    Look Away

Entry Should Be Picked
    [Arguments]    ${row}
    ${y}=    Entry Y    ${row}
    ${color}=    Get Pixel Color    954    ${y}
    Colors Should Match    ${color}    ${WS_SELECTED_COLOR}    tolerance=8    msg=Row ${row} is not picked: ${color}

Entry Should Not Be Picked
    [Arguments]    ${row}
    ${y}=    Entry Y    ${row}
    ${color}=    Get Pixel Color    954    ${y}
    Colors Should Match    ${color}    ${WS_PLAIN_COLOR}    tolerance=8    msg=Row ${row} looks picked: ${color}

Pick From Entry Menu
    [Documentation]    A right click on a row, and the item of its menu: `open`, `run`, `copy`, `save` or `remove`. The menu opens at
    ...    the pointer, right and down; a query's has the five, a file's or an address's `open`, `copy` and `remove`.
    [Arguments]    ${row}    ${item}    ${query}=${True}
    ${y}=    Entry Y    ${row}
    ${down}=    Evaluate    ({'open': 16, 'run': 37, 'copy': 58, 'save': 79, 'remove': 109} if $query else {'open': 16, 'copy': 37, 'remove': 67})[$item]
    Wait Until Keyword Succeeds    3x    0.4s    Open Entry Menu    ${y}
    Click At    ${{ int($HS_ROW_X) + 45 }}    ${{ $y + $down }}
    Sleep    0.5s
    Look Away

Open Entry Menu
    [Arguments]    ${y}
    Right Click At    ${HS_ROW_X}    ${y}
    Sleep    0.5s
    Region Should Contain Text    ${HS_ROW_X}    ${{ $y + 4 }}    200    130    Remove

Pick From History Menu
    [Documentation]    The menu of the three dots, and `remember` (its tick), `clear` or `hide`.
    [Arguments]    ${item}
    Click At    ${HS_MENU_X}    ${HS_HEADER_Y}
    Sleep    0.5s
    ${y}=    Evaluate    {'remember': int($HS_REMEMBER_Y), 'clear': int($HS_CLEAR_Y), 'hide': int($HS_HIDE_ITEM_Y)}[$item]
    Click At    ${HS_MENU_ITEM_X}    ${y}
    Sleep    0.5s
    Look Away

Click At Foot
    [Documentation]    A click on the row of buttons at the foot of the pane.
    [Arguments]    ${x}
    Without Layout Shift    Click At    ${x}    ${HS_BUTTONS_Y}
    Sleep    0.5s
    Look Away

Foot Of History Should Show
    [Arguments]    @{texts}
    FOR    ${text}    IN    @{texts}
        Wait Until Keyword Succeeds    5x    0.4s    Region Should Contain Text    @{HS_DETAILS}    ${text}
    END

Foot Of History Should Not Show
    [Arguments]    @{texts}
    FOR    ${text}    IN    @{texts}
        Wait Until Keyword Succeeds    5x    0.4s    Region Should Not Contain Text    @{HS_DETAILS}    ${text}
    END

History Should Show
    [Documentation]    These are somewhere in the list.
    [Arguments]    @{texts}
    FOR    ${text}    IN    @{texts}
        Wait Until Keyword Succeeds    5x    0.4s    Region Should Show Text    @{HS_LIST}    ${text}
    END

History Should Not Show
    [Arguments]    @{texts}
    FOR    ${text}    IN    @{texts}
        Wait Until Keyword Succeeds    5x    0.4s    Region Should Not Show Text    @{HS_LIST}    ${text}
    END

Type In History Filter
    [Arguments]    ${text}
    Click At    ${HS_FILTER_X}    ${HS_FILTER_Y}
    Sleep    0.2s
    Press Keys    ctrl    a
    Press Key    delete
    IF    $text    Type Text    ${text}
    Sleep    0.4s
    Look Away

Click History Chip
    [Documentation]    `all`, `queries` or `files`.
    [Arguments]    ${chip}
    Click At    ${HS_CHIP_${chip.upper()}_X}    ${HS_CHIPS_Y}
    Sleep    0.4s
    Look Away

Put In Box
    [Documentation]    The query box holds `text` (pasted: typing sends some characters wrong), and has the keyboard.
    [Arguments]    ${text}
    Type In Query Box    ${text}
    Wait Until Keyword Succeeds    3x    0.5s    Box Should Hold    ${text}

Box Should Hold
    [Documentation]    The box holds exactly this: all of it is copied and compared, and the cursor put back at the end of it.
    [Arguments]    ${expected}
    Query Box Should Hold    ${expected}
    Press Keys    ctrl    end
    Sleep    0.1s

Run In Box
    [Documentation]    Puts a query in the box and runs it, and waits for it to end one way or the other.
    [Arguments]    ${text}
    Put In Box    ${text}
    Run What Is In The Box

Run What Is In The Box
    Press Keys    ctrl    enter
    Sleep    0.3s
    Wait Until Region Matches    @{HS_STATUS}    Query ?ran ?in|error    timeout=8

Step
    [Documentation]    Ctrl+Up (`up`) or Ctrl+Down (`down`), so many times.
    [Arguments]    ${key}    ${times}=1
    FOR    ${i}    IN RANGE    ${times}
        Press Keys    ctrl    ${key}
        Sleep    0.25s
    END

Results Text Should Be
    [Documentation]    The Text view of Results has this in it.
    [Arguments]    ${text}
    Click At    ${HS_TEXT_TAB_X}    ${HS_TEXT_TAB_Y}
    Look Away
    Wait Until Region Contains Text    @{HS_RESULTS}    ${text}    timeout=6

Engine Should Be Picked
    [Documentation]    The engine picker has this one chosen; `auto`: none of them.
    [Arguments]    ${engine}
    FOR    ${name}    ${x}    IN    &{HS_ENGINE_X}
        IF    $name == $engine
            Wait Until Keyword Succeeds    4x    0.3s    Region Should Contain Color    ${{ int($x) - 8 }}    31    16    14    0    92    128    tolerance=10    msg=${name} is not picked
        ELSE
            Wait Until Keyword Succeeds    4x    0.3s    Region Should Not Contain Color    ${{ int($x) - 8 }}    31    16    14    0    92    128    tolerance=10    msg=${name} is picked
        END
    END

Start Again
    [Documentation]    The app is closed as a person closes it, and started again as the same user.
    [Arguments]    &{named}
    ${ended}=    Quit Jsonquery App
    Should Be True    ${ended}    The app did not end when its window was closed
    Close Jsonquery App    keep_home=${TRUE}
    Launch Jsonquery App    keep_home=${TRUE}    &{named}

Setting Becomes
    [Documentation]    settings.json says this at the path (it is written a moment after what was done).
    [Arguments]    ${path}    ${expected}
    Wait Until Keyword Succeeds    10x    0.5s    Settings Value Should Be    ${path}    ${expected}

Open History Settings
    Without Layout Shift    Click At    1123    789
    Wait Until Window Exists    ${HS_SETTINGS_WINDOW}    timeout=8
    Move Window    ${HS_SETTINGS_WINDOW}    700    60
    Switch To Window    ${HS_SETTINGS_WINDOW}
    Sleep    0.6s
