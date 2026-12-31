*** Settings ***
Documentation     The title bar the app draws itself on a Wayland desktop that leaves it to the app, as GNOME does -- see
...               docs/31_wayland.md. Everything else of the suite runs on X11, where the window manager draws it.
...               The desktop is a Weston of the suite's own (resources/wayland_desktop.py); where there is none, the
...               cases are skipped.
Library           ../../resources/AppLibrary.py
Library           ../../resources/wayland_desktop.py
Variables         ../../resources/themes.py
Force Tags        wayland    undocked-only
Suite Setup       Start Wayland Desktop
Suite Teardown    Stop Wayland Desktop
Test Teardown     Run Keywords    Wayland Screenshot    ${TEST STATUS}    AND    Close App On Wayland

*** Variables ***
# The window is maximized: its title bar is the first 35 points of the screen (1280 x 900). A part of it with nothing
# in it, the title, and the close button; the 🛠 and the button of the theme, in the row under it; and an
# empty place of the Results pane.
@{BAR}                20      4      400    28
@{TITLE}              590     6      100    24
${CLOSE_X}            1261
${BAR_Y}              17
${TOOLS_X}            1174
${THEME_X}            1262
${ROW_Y}              47
@{WINDOW}             900     600    100    40
# GNOME's own greys, which the bar has in Dark and in Light.
&{GREY}               dark=303030    light=ebebeb

*** Test Cases ***
TC-WAY-001 The Title Bar Is The Colour Of The Window In Dim And In Soft
    [Documentation]    Exactly, over the whole bar: the two are one. The title is written in a colour that is read on it.
    [Tags]    p1
    [Template]    The Bar Should Be The Window's In
    dim
    soft

TC-WAY-002 In Dark And In Light The Title Bar Is The Grey Of The Desktop's Own Windows
    [Tags]    p2
    [Template]    The Bar Should Be Grey In
    dark
    light

TC-WAY-003 The Title Bar Follows The Button Of The Theme, There And Back
    [Documentation]    At once, with nothing else done to the window: Dark, Dim, Soft, Light, and back to Dark.
    [Tags]    p1
    Launch App On Wayland    dark
    FOR    ${theme}    IN    dim    soft    light    soft    dim    dark
        Click On Wayland    ${THEME_X}    ${ROW_Y}
        Window Should Be In    ${theme}
        Bar Should Be In    ${theme}
    END

TC-WAY-004 The Tools Window Has The Same Bar, Both Follow The Button, And The One Behind Keeps Its Colour
    [Documentation]    The bar of the window that is not in use is the window's colour too: only its title and its
    ...    buttons are fainter. The Tools window is moved by its bar, off the button of the theme.
    [Tags]    p1
    Launch App On Wayland    dim
    Click On Wayland    ${TOOLS_X}    ${ROW_Y}
    ${x}    ${y}=    Find Window Title On Wayland    JsonQuery — Tools
    Drag On Wayland    ${x}    ${y}    760    250
    ${x}    ${y}=    Find Window Title On Wayland    JsonQuery — Tools
    Should Be True    abs(${x} - 760) < 30 and abs(${y} - 250) < 20    msg=the Tools window was not moved: ${x}, ${y}
    Bar Of The Window In Front Should Be In    dim    ${x}    ${y}
    Bar Should Be In    dim
    Click On Wayland    ${THEME_X}    ${ROW_Y}
    Window Should Be In    soft
    Bar Should Be In    soft
    # The main window was clicked, and came to the front.
    Switch Window On Wayland
    ${x}    ${y}=    Find Window Title On Wayland    JsonQuery — Tools
    Bar Of The Window In Front Should Be In    soft    ${x}    ${y}
    Bar Should Be In    soft

TC-WAY-005 The Buttons Of The Title Bar Work In A Theme Of The App's Own
    [Documentation]    The close button ends the app.
    [Tags]    p2
    Launch App On Wayland    soft
    Click On Wayland    ${CLOSE_X}    ${BAR_Y}
    App On Wayland Should Have Ended

*** Keywords ***
The Bar Should Be The Window's In
    [Arguments]    ${theme}
    Launch App On Wayland    ${theme}
    Window Should Be In    ${theme}
    Bar Should Be In    ${theme}
    Title Should Be Readable
    [Teardown]    Close App On Wayland

The Bar Should Be Grey In
    [Arguments]    ${theme}
    Launch App On Wayland    ${theme}
    Window Should Be In    ${theme}
    Bar Should Be In    ${theme}
    [Teardown]    Close App On Wayland

Colour Of Bar In
    [Arguments]    ${theme}
    ${own}=    Evaluate    '%02x%02x%02x' % $THEMES[$theme]['panel']
    ${colour}=    Evaluate    $GREY.get($theme, $own)
    RETURN    ${colour}

Bar Should Be In
    [Documentation]    The bar at the top of the screen, all of it that is empty.
    [Arguments]    ${theme}
    ${colour}=    Colour Of Bar In    ${theme}
    ${colours}=    Colours In Wayland Region    @{BAR}
    Should Be Equal    ${colours}    ${{ [$colour] }}

Bar Of The Window In Front Should Be In
    [Documentation]    Left of its title, which is at x, y.
    [Arguments]    ${theme}    ${x}    ${y}
    ${colour}=    Colour Of Bar In    ${theme}
    ${colours}=    Colours In Wayland Region    ${x - 300}    ${y - 8}    150    16
    Should Be Equal    ${colours}    ${{ [$colour] }}

Window Should Be In
    [Arguments]    ${theme}
    ${colour}=    Evaluate    '%02x%02x%02x' % $THEMES[$theme]['panel']
    ${colours}=    Colours In Wayland Region    @{WINDOW}
    Should Be Equal    ${colours}    ${{ [$colour] }}

Title Should Be Readable
    [Documentation]    Some pixel of it stands out from the bar by 4.5 to 1 or more, once the
    ...    window is the one in use: until then its title is fainter.
    Wait Until Keyword Succeeds    5s    0.5s    Title Should Stand Out

Title Should Stand Out
    ${contrast}=    Contrast In Wayland Region    @{TITLE}
    Should Be True    ${contrast} >= 4.5
