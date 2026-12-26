*** Settings ***
Documentation     An item carried out of the list of the pane and put down on the window, with the Tools docked in it -- see
...               docs/25_workspace.md. A document is put down on the box of the page that takes JSON (Format's Input, the Left and the
...               Right side of Diff, the Document and the Schema box of Validate, the Document and the Patch box of Patch, Create
...               Schema's Document): the box is outlined, the label beside the pointer says `Open “people” in the Schema box`, and let go
...               it is in that box and in no other, the page staying in front. Put down on the page but off the boxes (or on Merge, which
...               has none) it goes where a double click puts it. A schema and a patch go to the page of their tool whichever box they are
...               put down on, a query to the Json Query tab, and none of them with its sample. A folder is not put down on the window.
...               On the Json Query tab a document is put down on the Source's row, and nowhere else. The mouse is the real one (the left
...               button pressed on a row, the pointer taken to the place over half a second), as in workspace_carry.robot.
Resource          ../../resources/workspace.resource
Resource          ../../resources/docked.resource
Library           OperatingSystem
Force Tags        workspace    docked    put
Suite Setup       Start Test Display
Suite Teardown    Stop Test Display
Test Setup        Launch Docked Workspace For Putting
Test Teardown     Release And Close

*** Variables ***
${DOCKED_AND_OPEN}        {"tools": "docked", "workspace": {"pane": "open"}}
# The rows of FOR_PUTTING: Logs, Errors (shut), logins, Services, orders, update, people, places, scratch.
${ROW_PEOPLE}             6
${ROW_PLACES}             7
${ROW_SCRATCH_PUT}        8
# The boxes of the pages in the window with the pane open (left, top, right, bottom): the title row and the box under it, as the
# window draws them, and the points inside each that a case takes the row to. Every one is a point of the window, with no move.
@{PAGE}                   256    23     1200   777
@{ONE_BOX}                264    54     719    769
@{TOP_BOX}                264    54     719    407
@{BOTTOM_BOX}             264    416    719    769
@{LEFT_SIDE}              272    62     719    761
@{RIGHT_SIDE}             736    62     1184   761
${ONE_X}                  490
${ONE_Y}                  400
${TOP_Y}                  230
${BOTTOM_Y}               590
${LEFT_X}                 495
${RIGHT_X}                960
# Beside the boxes: the page's row of commands, over them.
${COMMANDS_X}             880
${COMMANDS_Y}             30
# What each page's regions say (a box has the file's name in its title and the document under it).
@{PAGE_FIRST_BOX}         262    56     458    344
@{PAGE_SECOND_BOX}        262    410    458    360
@{PAGE_RESULT}            728    56     460    340
@{DIFF_LEFT}              268    62     454    330
@{DIFF_RIGHT}             734    62     454    330
@{MERGE_FILES}            262    110    458    80
${FORMAT_BUTTON_X}        286
# The tabs of Diff's own row.
${DIFF_DOCUMENTS_X}       431
${DIFF_CHANGES_X}         588
${COMMAND_ROW_Y}          34
@{PAGE_STATUS}            36     779    964    20
# The Json Query tab's rows, as the window has them with the row of tabs above: the Source's row, the Query pane, then the rest.
@{SOURCE_ROW}             256    23     1200   47
@{QUERY_PANE}             256    47     1200   149
# The Source's panel, under the Query pane, on the left half of what is left.
@{SOURCE_AREA}            256    149    727    777
${SOURCE_ROW_X}           700
${SOURCE_ROW_Y}           35
${QUERY_AT_X}             700
${QUERY_AT_Y}             100
${SOURCE_PANEL_X}         480
${SOURCE_PANEL_Y}         450
${RESULTS_X}              960
${RESULTS_Y}              450
# The Source panel's own row (title, Tree and Text, Save…), and the panes' buttons that take them out of the window.
${SOURCE_TABS_Y}          165
${SOURCE_TITLE_X}         285
${SOURCE_TEXT_X}          385
${SOURCE_SAVE_X}          670
${SOURCE_POP_X}           712
${RESULTS_POP_X}          1184
${PANELS_POP_Y}           165
@{SOURCE_BODY}            262    180    460    120
# With the Results in a window of their own the Source has all the room under the Query pane.
@{SOURCE_ALONE}           256    149    1200   777
${SOURCE_WINDOW}          JsonQuery — Source
${RESULTS_WINDOW}         JsonQuery — Results
@{SOURCE_WINDOW_BODY}     0      30     470    200

*** Test Cases ***
TC-WSP-348 A Document Put Down On Format's Input Is Outlined, Said And Opened There
    [Documentation]    The box is outlined (and not the whole page), the label says which box it would go in, and let go the document is in
    ...    it, the outline and the label are gone, the page is still Format's and the file has not moved.
    [Tags]    p1
    Show Page With Pane    format
    ${index}=    Workspace Index
    Without Layout Shift    Outline Should Not Be Lit    @{ONE_BOX}
    Carry Onto Page    ${ROW_PEOPLE}    ${ONE_X}    ${ONE_Y}
    Without Layout Shift    Outline Should Be Lit    @{ONE_BOX}
    Without Layout Shift    Carried Label Should Say    ${ONE_X}    ${ONE_Y}    Open .{0,2}people.{0,2} ?in ?the ?Input ?box
    Let Go Off The Page
    Without Layout Shift    Outline Should Not Be Lit    @{ONE_BOX}
    Docked Tab Should Be Selected    format
    Box Should Hold    @{PAGE_FIRST_BOX}    Ana
    Box Should Hold    @{PAGE_FIRST_BOX}    people
    Workspace Files Should Not Have Changed    ${index}

TC-WSP-349 A Document Put Down On Format's Input Can Be Formatted
    [Documentation]    What is put down is the document, whole: Format's button formats it and the result has it.
    [Tags]    p1
    Show Page With Pane    format
    Carry Onto Page    ${ROW_PEOPLE}    ${ONE_X}    ${ONE_Y}
    Let Go Off The Page
    Box Should Hold    @{PAGE_FIRST_BOX}    Ana
    Without Layout Shift    Click At    ${FORMAT_BUTTON_X}    ${COMMAND_ROW_Y}
    Without Layout Shift    Wait Until Keyword Succeeds    8x    0.5s
    ...    Region Should Contain Text    @{PAGE_STATUS}    Formatted in
    Without Layout Shift    Region Should Contain Text    @{PAGE_RESULT}    Ana

TC-WSP-350 A Document Put Down On Validate's Document Box Goes In That Box And The Schema Box Is Not Lit
    [Tags]    p1
    Show Page With Pane    validate
    Carry Onto Page    ${ROW_PEOPLE}    ${ONE_X}    ${TOP_Y}
    Without Layout Shift    Outline Should Be Lit    @{TOP_BOX}
    Without Layout Shift    Outline Should Not Be Lit    @{BOTTOM_BOX}
    Without Layout Shift    Carried Label Should Say    ${ONE_X}    ${TOP_Y}    Open .{0,2}people.{0,2} ?in ?the ?Document ?box
    Let Go Off The Page
    Box Should Hold    @{PAGE_FIRST_BOX}    Ana
    Box Should Not Hold    @{PAGE_SECOND_BOX}    Ana
    Docked Tab Should Be Selected    validate

TC-WSP-351 A Document Put Down On Validate's Schema Box Goes In The Schema Box, Which Takes JSON, And Not In The Document Box
    [Documentation]    The first empty box is where a dropped file goes, but here the person said which: the Document box, empty, stays empty.
    [Tags]    p1
    Show Page With Pane    validate
    Carry Onto Page    ${ROW_PEOPLE}    ${ONE_X}    ${BOTTOM_Y}
    Without Layout Shift    Outline Should Be Lit    @{BOTTOM_BOX}
    Without Layout Shift    Outline Should Not Be Lit    @{TOP_BOX}
    Without Layout Shift    Carried Label Should Say    ${ONE_X}    ${BOTTOM_Y}    Open .{0,2}people.{0,2} ?in ?the ?Schema ?box
    Let Go Off The Page
    Box Should Hold    @{PAGE_SECOND_BOX}    Ana
    Box Should Not Hold    @{PAGE_FIRST_BOX}    Ana
    Docked Tab Should Be Selected    validate

TC-WSP-352 A Document Put Down On Patch's Document Box Goes In That Box
    [Tags]    p1
    Show Page With Pane    patch
    Carry Onto Page    ${ROW_PEOPLE}    ${ONE_X}    ${TOP_Y}
    Without Layout Shift    Outline Should Be Lit    @{TOP_BOX}
    Without Layout Shift    Carried Label Should Say    ${ONE_X}    ${TOP_Y}    Open .{0,2}people.{0,2} ?in ?the ?Document ?box
    Let Go Off The Page
    Box Should Hold    @{PAGE_FIRST_BOX}    Ana
    Box Should Not Hold    @{PAGE_SECOND_BOX}    Ana

TC-WSP-353 A Document Put Down On Patch's Patch Box Goes In The Patch Box
    [Documentation]    A patch is JSON: a document that is put down on its box is in it, and the box of the document stays empty.
    [Tags]    p1
    Show Page With Pane    patch
    Carry Onto Page    ${ROW_PEOPLE}    ${ONE_X}    ${BOTTOM_Y}
    Without Layout Shift    Outline Should Be Lit    @{BOTTOM_BOX}
    Without Layout Shift    Outline Should Not Be Lit    @{TOP_BOX}
    Without Layout Shift    Carried Label Should Say    ${ONE_X}    ${BOTTOM_Y}    Open .{0,2}people.{0,2} ?in ?the ?Patch ?box
    Let Go Off The Page
    Box Should Hold    @{PAGE_SECOND_BOX}    Ana
    Box Should Not Hold    @{PAGE_FIRST_BOX}    Ana

TC-WSP-354 A Document Put Down On Create Schema's Document Box Goes In It
    [Tags]    p1
    Show Page With Pane    create
    Carry Onto Page    ${ROW_PEOPLE}    ${ONE_X}    ${ONE_Y}
    Without Layout Shift    Outline Should Be Lit    @{ONE_BOX}
    Without Layout Shift    Carried Label Should Say    ${ONE_X}    ${ONE_Y}    Open .{0,2}people.{0,2} ?in ?the ?Document ?box
    Let Go Off The Page
    Box Should Hold    @{PAGE_FIRST_BOX}    Ana
    Docked Tab Should Be Selected    create

TC-WSP-355 A Document Put Down On Diff's Left Side Goes In The Left Side
    [Tags]    p1
    Show Page With Pane    diff
    Carry Onto Page    ${ROW_PEOPLE}    ${LEFT_X}    ${ONE_Y}
    Without Layout Shift    Outline Should Be Lit    @{LEFT_SIDE}
    Without Layout Shift    Outline Should Not Be Lit    @{RIGHT_SIDE}
    Without Layout Shift    Carried Label Should Say    ${LEFT_X}    ${ONE_Y}    Open .{0,2}people.{0,2} ?in ?the ?Left ?box
    Let Go Off The Page
    Without Layout Shift    Wait Until Region Contains Text    @{DIFF_LEFT}    Ana    timeout=5
    Without Layout Shift    Region Should Not Contain Text    @{DIFF_RIGHT}    Ana

TC-WSP-356 A Document Put Down On Diff's Right Side While The Left Is Empty Goes In The Right Side, Not In The First Empty One
    [Documentation]    A file dropped on the page goes in the first side that is empty; a document put down on a side goes in that side.
    [Tags]    p1
    Show Page With Pane    diff
    Carry Onto Page    ${ROW_PEOPLE}    ${RIGHT_X}    ${ONE_Y}
    Without Layout Shift    Outline Should Be Lit    @{RIGHT_SIDE}
    Without Layout Shift    Outline Should Not Be Lit    @{LEFT_SIDE}
    Without Layout Shift    Carried Label Should Say    ${RIGHT_X}    ${ONE_Y}    Open .{0,2}people.{0,2} ?in ?the ?Right ?box
    Let Go Off The Page
    Without Layout Shift    Wait Until Region Contains Text    @{DIFF_RIGHT}    Ana    timeout=5
    Without Layout Shift    Region Should Not Contain Text    @{DIFF_LEFT}    Ana

TC-WSP-357 Two Documents Put Down On The Two Sides Of Diff Are Where They Were Put, In Either Order
    [Documentation]    The first goes on the right, the second on the left: neither is the other's place, and Diff compares them.
    [Tags]    p2
    Show Page With Pane    diff
    Carry Onto Page    ${ROW_PEOPLE}    ${RIGHT_X}    ${ONE_Y}
    Let Go Off The Page
    Carry Onto Page    ${ROW_PLACES}    ${LEFT_X}    ${ONE_Y}
    Let Go Off The Page
    Without Layout Shift    Wait Until Region Contains Text    @{DIFF_LEFT}    places    timeout=5
    Without Layout Shift    Wait Until Region Contains Text    @{DIFF_RIGHT}    Ana    timeout=5
    Without Layout Shift    Region Should Not Contain Text    @{DIFF_LEFT}    Ana
    Without Layout Shift    Region Should Not Contain Text    @{DIFF_RIGHT}    places

TC-WSP-358 A Document Put Down On A Box That Has One Replaces It
    [Documentation]    As a file opened in a box does: the box has the new document and not the old.
    [Tags]    p1
    Show Page With Pane    format
    Carry Onto Page    ${ROW_PEOPLE}    ${ONE_X}    ${ONE_Y}
    Let Go Off The Page
    Box Should Hold    @{PAGE_FIRST_BOX}    Ana
    Carry Onto Page    ${ROW_PLACES}    ${ONE_X}    ${ONE_Y}
    Let Go Off The Page
    Box Should Hold    @{PAGE_FIRST_BOX}    places
    Box Should Not Hold    @{PAGE_FIRST_BOX}    Ana

TC-WSP-359 A Document Put Down On Merge Is Added To Its List, Once, And The Page Is Outlined
    [Documentation]    Merge works on a list of files, with no box that takes one: the whole page is the place, as a double click on the
    ...    document is, and what is put down twice is in the list once.
    [Tags]    p1
    Show Page With Pane    merge
    Carry Onto Page    ${ROW_PEOPLE}    700    400
    Without Layout Shift    Outline Should Be Lit    @{PAGE}
    Without Layout Shift    Carried Label Should Say    700    400    Add .{0,2}people.{0,2} ?to ?Merge
    Let Go Off The Page
    Without Layout Shift    Wait Until Region Contains Text    @{MERGE_FILES}    Files (1)    timeout=5
    Without Layout Shift    Region Should Contain Text    @{MERGE_FILES}    people
    Carry Onto Page    ${ROW_PEOPLE}    700    400
    Let Go Off The Page
    Without Layout Shift    Region Should Contain Text    @{MERGE_FILES}    Files (1)

TC-WSP-360 A Document Put Down On A Page Off Its Boxes Is Taken By The Page, The Page Outlined
    [Documentation]    Over the row of commands it is not over a box: the page is outlined and the label says where it goes, as a double click
    ...    puts it: Diff's first empty side.
    [Tags]    p2
    Show Page With Pane    diff
    Carry Onto Page    ${ROW_PEOPLE}    ${COMMANDS_X}    ${COMMANDS_Y}
    Without Layout Shift    Outline Should Be Lit    @{PAGE}
    Without Layout Shift    Outline Should Not Be Lit    @{LEFT_SIDE}
    Without Layout Shift    Carried Label Should Say    ${COMMANDS_X}    ${COMMANDS_Y}    Open .{0,2}people.{0,2} ?in ?Diff
    Let Go Off The Page
    Without Layout Shift    Wait Until Region Contains Text    @{DIFF_LEFT}    Ana    timeout=5

TC-WSP-361 A Document Put Down Off The Boxes Of Validate Goes In Its Document Box
    [Tags]    p2
    Show Page With Pane    validate
    Carry Onto Page    ${ROW_PEOPLE}    ${COMMANDS_X}    ${COMMANDS_Y}
    Without Layout Shift    Outline Should Be Lit    @{PAGE}
    Let Go Off The Page
    Box Should Hold    @{PAGE_FIRST_BOX}    Ana
    Box Should Not Hold    @{PAGE_SECOND_BOX}    Ana

TC-WSP-362 Escape While A Document Is Over A Box Puts It Down: Nothing Is Outlined And Nothing Is Opened
    [Tags]    p1
    Show Page With Pane    format
    Carry Onto Page    ${ROW_PEOPLE}    ${ONE_X}    ${ONE_Y}
    Without Layout Shift    Outline Should Be Lit    @{ONE_BOX}
    Press Key    escape
    Sleep    0.6s
    Without Layout Shift    Outline Should Not Be Lit    @{ONE_BOX}
    Let Go Off The Page
    Box Should Not Hold    @{PAGE_FIRST_BOX}    Ana

TC-WSP-363 A Document Taken Over A Box And Back Over A Folder Is Moved As Before
    [Documentation]    The box is one of the places the row passes: over a folder again the folder is lit and the box is not, and the row
    ...    goes into the folder; the box stays empty.
    [Tags]    p1
    Show Page With Pane    format
    Carry Onto Page    ${ROW_PEOPLE}    ${ONE_X}    ${ONE_Y}
    Without Layout Shift    Outline Should Be Lit    @{ONE_BOX}
    ${y}=    Row Y    ${ROW_SERVICES}
    Move Mouse Slowly To    ${WS_ROW_X}    ${y}    duration=0.6
    Without Layout Shift    Outline Should Not Be Lit    @{ONE_BOX}
    Row Should Be Lit    ${ROW_SERVICES}
    Mouse Up
    Sleep    0.8s
    Move Mouse To    600    400
    Workspace File Should Be    Services/people.json    [{"name": "Ana"}, {"name": "Bo"}]
    Workspace File Should Not Exist    people.json
    Box Should Not Hold    @{PAGE_FIRST_BOX}    Ana

TC-WSP-364 A Document Let Go Over The Pane Itself Is Put Nowhere
    [Documentation]    The pane is not the window beside it: let go over its own header nothing is outlined on the page and nothing is opened.
    [Tags]    p2
    Show Page With Pane    format
    ${index}=    Workspace Index
    ${header}=    Evaluate    ${WS_HEADER_Y} + ${DY}
    Carry Onto Page    ${ROW_PEOPLE}    120    ${header}
    Without Layout Shift    Outline Should Not Be Lit    @{ONE_BOX}
    Without Layout Shift    Outline Should Not Be Lit    @{PAGE}
    Let Go Off The Page
    Box Should Not Hold    @{PAGE_FIRST_BOX}    Ana
    Workspace Files Should Not Have Changed    ${index}

TC-WSP-365 A Folder Put Down On A Box Is Put Nowhere
    [Tags]    p2
    Show Page With Pane    format
    ${index}=    Workspace Index
    Carry Onto Page    ${ROW_SERVICES}    ${ONE_X}    ${ONE_Y}
    Without Layout Shift    Outline Should Not Be Lit    @{ONE_BOX}
    Without Layout Shift    Outline Should Not Be Lit    @{PAGE}
    Let Go Off The Page
    Box Should Not Hold    @{PAGE_FIRST_BOX}    orders
    Workspace Files Should Not Have Changed    ${index}

TC-WSP-366 A Schema Put Down On A Box Of Another Page Goes To Validate's Schema Box, Without Its Sample
    [Documentation]    A schema has a page of its own: put down on Format's Input the whole page is outlined (the box is not the place),
    ...    the label says it is the schema, and Validate comes forward with it. orders has a sample (`{}`): the Document box stays
    ...    empty and nothing is checked.
    [Tags]    p1
    Show Page With Pane    format
    Carry Onto Page    ${ROW_ORDERS}    ${ONE_X}    ${ONE_Y}
    Without Layout Shift    Outline Should Be Lit    @{PAGE}
    Without Layout Shift    Outline Should Not Be Lit    @{ONE_BOX}
    Without Layout Shift    Carried Label Should Say    ${ONE_X}    ${ONE_Y}    Use .{0,2}orders.{0,2} ?as ?the ?schema
    Let Go Off The Page
    Docked Tab Should Be Selected    validate
    Box Should Hold    @{PAGE_SECOND_BOX}    required
    Without Layout Shift    Region Should Contain Text    @{PAGE_RESULT}    appears here
    Without Layout Shift    Region Should Not Contain Text    @{PAGE_STATUS}    problem

TC-WSP-367 A Patch Put Down On A Box Of Another Page Goes To Patch's Patch Box, Without Its Sample
    [Documentation]    update has a sample (`{"marker": 7}`), which is not put in the Document box.
    [Tags]    p1
    Show Page With Pane    validate
    Carry Onto Page    ${ROW_UPDATE}    ${ONE_X}    ${TOP_Y}
    Without Layout Shift    Outline Should Be Lit    @{PAGE}
    Without Layout Shift    Carried Label Should Say    ${ONE_X}    ${TOP_Y}    Use .{0,2}update.{0,2} ?as ?the ?patch
    Let Go Off The Page
    Docked Tab Should Be Selected    patch
    Box Should Hold    @{PAGE_SECOND_BOX}    add
    Box Should Not Hold    @{PAGE_FIRST_BOX}    marker

TC-WSP-368 A Schema Put Down On Validate's Own Document Box Is Still The Schema
    [Documentation]    What is carried is a schema, not a document: over a box that takes JSON it is not put in that box but in the Schema box.
    [Tags]    p2
    Show Page With Pane    validate
    Carry Onto Page    ${ROW_ORDERS}    ${ONE_X}    ${TOP_Y}
    Without Layout Shift    Outline Should Not Be Lit    @{TOP_BOX}
    Let Go Off The Page
    Box Should Hold    @{PAGE_SECOND_BOX}    required
    Box Should Not Hold    @{PAGE_FIRST_BOX}    required

TC-WSP-390 A Document Put Down Where A Box Was, On A Page Of Diff That Has No Box, Goes To The Page
    [Documentation]    Diff's other pages (Changes, Side by side, Patch) draw no box: where the Left side was, the whole page is outlined and the
    ...    document is put where a double click puts it (the first empty side), which the Documents page shows.
    [Tags]    p2
    Show Page With Pane    diff
    Without Layout Shift    Click At    ${DIFF_CHANGES_X}    ${COMMAND_ROW_Y}
    Sleep    0.6s
    Carry Onto Page    ${ROW_PEOPLE}    ${LEFT_X}    ${ONE_Y}
    Without Layout Shift    Outline Should Be Lit    @{PAGE}
    Without Layout Shift    Outline Should Not Be Lit    @{LEFT_SIDE}
    Without Layout Shift    Carried Label Should Say    ${LEFT_X}    ${ONE_Y}    Open .{0,2}people.{0,2} ?in ?Diff
    Let Go Off The Page
    Without Layout Shift    Click At    ${DIFF_DOCUMENTS_X}    ${COMMAND_ROW_Y}
    Without Layout Shift    Wait Until Region Contains Text    @{DIFF_LEFT}    Ana    timeout=5

TC-WSP-369 A Query Put Down On A Box Is Opened As The Query On The Json Query Tab
    [Tags]    p1
    Show Page With Pane    diff
    ${index}=    Workspace Index
    Carry Onto Page    ${ROW_LOGINS}    ${LEFT_X}    ${ONE_Y}
    Without Layout Shift    Outline Should Be Lit    @{PAGE}
    Without Layout Shift    Outline Should Not Be Lit    @{LEFT_SIDE}
    Without Layout Shift    Carried Label Should Say    ${LEFT_X}    ${ONE_Y}    Open .{0,2}[lI|1]ogins.{0,2} ?as ?the ?query
    Let Go Off The Page
    Docked Tab Should Be Selected    json
    Show Docked Tab    json
    Query Box Should Hold    ${LOGINS_TEXT}
    Engine Chip Should Be Selected    jmespath
    Workspace Files Should Not Have Changed    ${index}

TC-WSP-370 A Document Put Down On The Source's Row Is The Source
    [Documentation]    With the Json Query tab in front the Source's row is where a document goes: it is outlined (not the Query pane under it),
    ...    the label says it is the Source, and let go the Source has it.
    [Tags]    p1
    Show Docked Tab    json
    Carry Onto Page    ${ROW_PEOPLE}    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}
    Without Layout Shift    Outline Should Be Lit    @{SOURCE_ROW}
    Without Layout Shift    Outline Should Not Be Lit    @{QUERY_PANE}
    Without Layout Shift    Carried Label Should Say    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}    Open .{0,2}people.{0,2} ?as ?the ?Source
    Let Go Off The Page
    Without Layout Shift    Outline Should Not Be Lit    @{SOURCE_ROW}
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    2 items    timeout=6
    Query Box Should Be Empty

TC-WSP-371 A Document Put Down On The Query Pane Or The Results Is Put Nowhere
    [Documentation]    The Source's row and panel take a document on this tab: over the Query pane and over the Results nothing is outlined, and let go
    ...    there nothing is opened.
    [Tags]    p1
    Show Docked Tab    json
    FOR    ${x}    ${y}    IN    ${QUERY_AT_X}    ${QUERY_AT_Y}    ${RESULTS_X}    ${RESULTS_Y}
        Carry Onto Page    ${ROW_PEOPLE}    ${x}    ${y}
        Without Layout Shift    Outline Should Not Be Lit    @{SOURCE_ROW}
        Without Layout Shift    Outline Should Not Be Lit    @{SOURCE_AREA}
        Without Layout Shift    Outline Should Not Be Lit    @{QUERY_PANE}
        Without Layout Shift    Outline Should Not Be Lit    @{PAGE}
        Without Layout Shift    Carried Label Should Not Say    ${x}    ${y}    as the Source
        Let Go Off The Page
        Source Should Have No Document
    END

TC-WSP-391 A Document Put Down On The Source's Panel Is The Source, The Panel Outlined
    [Documentation]    The big Source panel under the Query pane takes a document as well as the row above it: the panel is outlined (not the row,
    ...    not the Query pane), the label says it is the Source, and let go the Source has it.
    [Tags]    p1
    Show Docked Tab    json
    Carry Onto Page    ${ROW_PEOPLE}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Without Layout Shift    Outline Should Be Lit    @{SOURCE_AREA}
    Without Layout Shift    Outline Should Not Be Lit    @{SOURCE_ROW}
    Without Layout Shift    Outline Should Not Be Lit    @{QUERY_PANE}
    Without Layout Shift    Carried Label Should Say    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}    Open .{0,2}people.{0,2} ?as ?the ?Source
    Let Go Off The Page
    Without Layout Shift    Outline Should Not Be Lit    @{SOURCE_AREA}
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    2 items    timeout=6
    Query Box Should Be Empty

TC-WSP-372 A Query Put Down On The Query Pane Of The Json Query Tab Is Outlined In The Pane Alone
    [Documentation]    The Query pane is the place, not the whole window: the Source's row above it is not outlined, and the query is opened.
    [Tags]    p1
    Show Docked Tab    json
    Carry Onto Page    ${ROW_LOGINS}    ${QUERY_AT_X}    ${QUERY_AT_Y}
    Without Layout Shift    Outline Should Be Lit    @{QUERY_PANE}
    Without Layout Shift    Outline Should Not Be Lit    @{SOURCE_ROW}
    Let Go Off The Page
    Query Box Should Hold    ${LOGINS_TEXT}

TC-WSP-373 A Query Put Down On The Source's Row Is Put Nowhere
    [Tags]    p2
    Show Docked Tab    json
    Carry Onto Page    ${ROW_LOGINS}    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}
    Without Layout Shift    Outline Should Not Be Lit    @{SOURCE_ROW}
    Without Layout Shift    Outline Should Not Be Lit    @{QUERY_PANE}
    Let Go Off The Page
    Query Box Should Be Empty

TC-WSP-374 A Schema Put Down On The Json Query Tab Brings Validate Forward With It
    [Documentation]    Anywhere in the window beside the list: here over the Results.
    [Tags]    p1
    Show Docked Tab    json
    Carry Onto Page    ${ROW_ORDERS}    ${RESULTS_X}    ${RESULTS_Y}
    Without Layout Shift    Outline Should Be Lit    @{PAGE}
    Without Layout Shift    Carried Label Should Say    ${RESULTS_X}    ${RESULTS_Y}    Use .{0,2}orders.{0,2} ?as ?the ?schema
    Let Go Off The Page
    Docked Tab Should Be Selected    validate
    Box Should Hold    @{PAGE_SECOND_BOX}    required

TC-WSP-375 A Query That Has A Sample Is Opened Alone When It Is Put Down: The Source Is Left As It Was
    [Documentation]    failures has a sample (two records); the sample is the other way to open it (a button under the list), and is not what
    ...    is put down.
    [Tags]    p1
    Show Docked Tab    json
    Click Row    ${ROW_ERRORS}
    # Rows: Logs, Errors, failures, logins, Services, orders, update, people, places, scratch.
    Carry Onto Page    2    ${QUERY_AT_X}    ${QUERY_AT_Y}
    Let Go Off The Page
    Query Box Should Hold    ${FAILURES_TEXT}
    Source Should Have No Document
    Region Should Not Contain Text    @{WS_STATUS_LINE}    result(s)

TC-WSP-392 A Document Put Down On The Source's Panel While It Shows Its Text Is The Source, Shown As Text
    [Documentation]    The panel is a place whichever of its Tree and Text views is in front (the toggle is there once it has a document): the
    ...    view is kept, and the text of the second document is in it, not the tree.
    [Tags]    p2
    Show Docked Tab    json
    Carry Onto Page    ${ROW_PEOPLE}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Let Go Off The Page
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    2 items    timeout=6
    Without Layout Shift    Click At    ${SOURCE_TEXT_X}    ${SOURCE_TABS_Y}
    Sleep    0.4s
    Region Should Not Contain Text    @{WS_SOURCE_PANEL}    2 items
    Carry Onto Page    ${ROW_PLACES}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Without Layout Shift    Outline Should Be Lit    @{SOURCE_AREA}
    Let Go Off The Page
    Box Should Hold    @{SOURCE_BODY}    name
    Region Should Not Contain Text    @{WS_SOURCE_PANEL}    items

TC-WSP-393 A Document Put Down On The Title Or A Button Of The Source's Panel Is The Source, Not A Click
    [Documentation]    The row of the panel (its title, Tree and Text, Save…) is part of it: let go on the Save… button the Source has the document
    ...    and no Save window has opened, and on the title the same.
    [Tags]    p2
    Show Docked Tab    json
    FOR    ${x}    ${row}    ${shows}    IN    ${SOURCE_TITLE_X}    ${ROW_PEOPLE}    2 items    ${SOURCE_SAVE_X}    ${ROW_PLACES}    1 items
        Carry Onto Page    ${row}    ${x}    ${SOURCE_TABS_Y}
        Without Layout Shift    Outline Should Be Lit    @{SOURCE_AREA}
        Let Go Off The Page
        Wait Until Region Matches    @{WS_SOURCE_PANEL}    ${shows}    timeout=6
        Run Keyword And Expect Error    *    Wait Until Window Exists    Save    timeout=1
    END

TC-WSP-394 The Edges Of The Source's Panel Take A Document And The Points Just Outside Them Do Not
    [Documentation]    Just inside each corner and edge of the panel its outline is lit; just outside (the Results, the splitter, the Query pane
    ...    above) it is not, and the row is not either.
    [Tags]    p2
    Show Docked Tab    json
    FOR    ${x}    ${y}    IN    260    153    722    772    260    772    722    153    490    153    490    772
        Carry Onto Page    ${ROW_PEOPLE}    ${x}    ${y}
        Without Layout Shift    Outline Should Be Lit    @{SOURCE_AREA}
        Press Key    escape
        Let Go Off The Page
    END
    FOR    ${x}    ${y}    IN    732    400    490    144    1000    700
        Carry Onto Page    ${ROW_PEOPLE}    ${x}    ${y}
        Without Layout Shift    Outline Should Not Be Lit    @{SOURCE_AREA}
        Without Layout Shift    Outline Should Not Be Lit    @{SOURCE_ROW}
        Press Key    escape
        Let Go Off The Page
    END
    Source Should Have No Document

TC-WSP-395 A Second Document Put Down On The Source's Panel Replaces The First
    [Tags]    p1
    Show Docked Tab    json
    Carry Onto Page    ${ROW_PEOPLE}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Let Go Off The Page
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    2 items    timeout=6
    Carry Onto Page    ${ROW_PLACES}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Let Go Off The Page
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    1 items    timeout=6
    Region Should Not Contain Text    @{WS_SOURCE_PANEL}    2 items

TC-WSP-396 The Outline Follows The Pointer From The Panel To The Results, The Row And Back, And Opens Where It Is Let Go
    [Documentation]    Carried over the panel the panel is lit; over the Results nothing; over the row the row; back over the panel the panel
    ...    again, and let go there the Source has the document.
    [Tags]    p1
    Show Docked Tab    json
    Carry Onto Page    ${ROW_PEOPLE}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Without Layout Shift    Outline Should Be Lit    @{SOURCE_AREA}
    Without Layout Shift    Move Mouse Slowly To    ${RESULTS_X}    ${RESULTS_Y}    duration=0.5
    Sleep    0.3s
    Without Layout Shift    Outline Should Not Be Lit    @{SOURCE_AREA}
    Without Layout Shift    Outline Should Not Be Lit    @{SOURCE_ROW}
    Without Layout Shift    Move Mouse Slowly To    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}    duration=0.5
    Sleep    0.3s
    Without Layout Shift    Outline Should Be Lit    @{SOURCE_ROW}
    Without Layout Shift    Outline Should Not Be Lit    @{SOURCE_AREA}
    Without Layout Shift    Move Mouse Slowly To    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}    duration=0.5
    Sleep    0.3s
    Without Layout Shift    Outline Should Be Lit    @{SOURCE_AREA}
    Without Layout Shift    Outline Should Not Be Lit    @{SOURCE_ROW}
    Let Go Off The Page
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    2 items    timeout=6

TC-WSP-397 A Document Taken Quickly To The Source's Panel And Let Go At Once Is The Source
    [Documentation]    A short, fast drag, as a hand makes it: the pointer goes over a tenth of a second and the button is let go as it arrives.
    [Tags]    p1
    Show Docked Tab    json
    ${y1}=    Row Y    ${ROW_PEOPLE}
    Mouse Down At    ${WS_ROW_X}    ${y1}
    Without Layout Shift    Move Mouse Slowly To    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}    duration=0.1
    Mouse Up
    Sleep    0.8s
    Move Mouse To    130    560
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    2 items    timeout=6

TC-WSP-398 A Query Put Down On The Source's Panel Is Put Nowhere
    [Documentation]    A query has its place, the Query pane: over the Source's panel nothing is outlined and let go the box and the Source are as they were.
    [Tags]    p1
    Show Docked Tab    json
    Carry Onto Page    ${ROW_LOGINS}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Without Layout Shift    Outline Should Not Be Lit    @{SOURCE_AREA}
    Without Layout Shift    Outline Should Not Be Lit    @{QUERY_PANE}
    Let Go Off The Page
    Source Should Have No Document
    Query Box Should Be Empty

TC-WSP-399 A Schema Put Down On The Source's Panel Brings Validate Forward With It
    [Documentation]    A schema is put down anywhere beside the list, so the whole window is outlined and not the panel alone.
    [Tags]    p1
    Show Docked Tab    json
    Carry Onto Page    ${ROW_ORDERS}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Without Layout Shift    Outline Should Be Lit    @{PAGE}
    Let Go Off The Page
    Docked Tab Should Be Selected    validate
    Box Should Hold    @{PAGE_SECOND_BOX}    required

TC-WSP-400 A Folder Put Down On The Source's Panel Is Put Nowhere
    [Tags]    p2
    ${index}=    Workspace Index
    Show Docked Tab    json
    Carry Onto Page    3    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Without Layout Shift    Outline Should Not Be Lit    @{SOURCE_AREA}
    Let Go Off The Page
    Source Should Have No Document
    Workspace Files Should Not Have Changed    ${index}

TC-WSP-401 Escape While A Document Is Over The Source's Panel Opens Nothing
    [Tags]    p1
    Show Docked Tab    json
    Carry Onto Page    ${ROW_PEOPLE}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Without Layout Shift    Outline Should Be Lit    @{SOURCE_AREA}
    Press Key    escape
    Sleep    0.6s
    Without Layout Shift    Outline Should Not Be Lit    @{SOURCE_AREA}
    Let Go Off The Page
    Source Should Have No Document

TC-WSP-402 A Document Put Down On The Source's Panel Is Not Moved Or Changed In The Workspace
    [Tags]    p1
    ${index}=    Workspace Index
    Show Docked Tab    json
    Carry Onto Page    ${ROW_PEOPLE}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Let Go Off The Page
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    2 items    timeout=6
    Workspace Files Should Not Have Changed    ${index}

TC-WSP-403 With The Results In A Window Of Their Own The Source's Panel Is All The Room, And All Of It Takes A Document
    [Tags]    p2
    Show Docked Tab    json
    Without Layout Shift    Click At    ${RESULTS_POP_X}    ${PANELS_POP_Y}
    Wait Until Window Exists    ${RESULTS_WINDOW}
    Switch To Main Window
    Carry Onto Page    ${ROW_PEOPLE}    1100    ${SOURCE_PANEL_Y}
    Without Layout Shift    Outline Should Be Lit    @{SOURCE_ALONE}
    Let Go Off The Page
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    2 items    timeout=6

TC-WSP-404 With The Source In A Window Of Its Own Only The Row Takes A Document, And The Source's Window Has It
    [Documentation]    The panel is not in the main window: where it was is the Results, which take nothing. The row stays, is outlined, and the
    ...    document is the Source, in the window that holds it.
    [Tags]    p2
    Show Docked Tab    json
    Without Layout Shift    Click At    ${SOURCE_POP_X}    ${PANELS_POP_Y}
    Wait Until Window Exists    ${SOURCE_WINDOW}
    Switch To Main Window
    Carry Onto Page    ${ROW_PEOPLE}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Without Layout Shift    Outline Should Not Be Lit    @{SOURCE_ROW}
    Without Layout Shift    Outline Should Not Be Lit    @{PAGE}
    Let Go Off The Page
    Without Layout Shift    Move Mouse Slowly To    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}    duration=0.2
    Carry Onto Page    ${ROW_PEOPLE}    ${SOURCE_ROW_X}    ${SOURCE_ROW_Y}
    Without Layout Shift    Outline Should Be Lit    @{SOURCE_ROW}
    Let Go Off The Page
    Switch To Window    ${SOURCE_WINDOW}
    Wait Until Keyword Succeeds    6x    0.5s    Region Should Contain Text    @{SOURCE_WINDOW_BODY}    2 items
    Switch To Main Window

TC-WSP-405 A Web Address Put Down On The Source's Panel Is Loaded As The Source
    [Documentation]    As on the row: the label says it loads from the web, the panel is outlined, the server is asked for the address once and the
    ...    Source field holds it.
    [Tags]    p1
    [Teardown]    Run Keywords    Stop Fixture Server    AND    Release And Close
    Close Jsonquery App
    ${base}=    Serve These Files    ${SERVED}
    ${address}=    Shortcut Text    ${base}/valid.json
    ${files}=    Evaluate    {**$FOR_PUTTING, "Sources/feed.url": $address}
    Launch Jsonquery App    settings=${DOCKED_AND_OPEN}    workspace=${files}
    Sleep    0.8s
    Show Docked Tab    json
    Carry Onto Page    ${ROW_RATES}    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}
    Without Layout Shift    Outline Should Be Lit    @{SOURCE_AREA}
    Without Layout Shift    Carried Label Should Say    ${SOURCE_PANEL_X}    ${SOURCE_PANEL_Y}    Load .{0,2}feed.{0,2} ?from ?the ?web
    Fixture Server Should Have Been Asked For
    Let Go Off The Page
    Wait Until Region Matches    @{WS_SOURCE_PANEL}    3 items    timeout=8
    Source Field Should Hold    ${base}/valid.json
    Fixture Server Should Have Been Asked For    /valid.json

*** Keywords ***
Launch Docked Workspace For Putting
    Launch Jsonquery App    settings=${DOCKED_AND_OPEN}    workspace=${FOR_PUTTING}
    Sleep    0.8s

Show Page With Pane
    [Documentation]    The page of a tool in front, the pane's rows (which are under the row of tabs) where a click finds them.
    [Arguments]    ${tab}
    Show Docked Tab    ${tab}
    Set Layout Shift    ${DY}

Carry Onto Page
    [Documentation]    The left button pressed on row `row` of the list and the pointer taken to a point of the window over half a second, the
    ...    button kept down. The row is where the list has it, the point where the window has it (the page has no move).
    [Arguments]    ${row}    ${x}    ${y}
    ${y1}=    Row Y    ${row}
    Mouse Down At    ${WS_ROW_X}    ${y1}
    Without Layout Shift    Move Mouse Slowly To    ${x}    ${y}    duration=0.6

Let Go Off The Page
    [Documentation]    The button is let go where the pointer is, and the pointer taken off to the empty part of the list, away from every box
    ...    (a box that the pointer rests on has a border of its own, which OCR reads round).
    Mouse Up
    Sleep    0.8s
    Move Mouse To    130    560

Box Should Hold
    [Documentation]    The region of a page (the window's points: left, top, width, height) has the text, waited for.
    [Arguments]    ${left}    ${top}    ${width}    ${height}    ${text}
    Without Layout Shift    Wait Until Keyword Succeeds    6x    0.5s
    ...    Region Should Contain Text    ${left}    ${top}    ${width}    ${height}    ${text}

Box Should Not Hold
    [Arguments]    ${left}    ${top}    ${width}    ${height}    ${text}
    Without Layout Shift    Region Should Not Contain Text    ${left}    ${top}    ${width}    ${height}    ${text}
