# On a Wayland desktop — test requirements

Source: the app's `crates/app/src/theme.rs` (`Theme::title_bar`, `apply`) and `third_party/sctk-adwaita` (its `JSONQUERY.md` says
what is changed in it).

On Wayland a desktop may leave the title bar of a window to the app; GNOME does. The app's is drawn by winit, in one of two greys.
In **Dim** and **Soft**, the app's own themes, it is the colour of the window instead:

- **Dim and Soft**: the bar is exactly the window's colour, also of a window that is not in use (its title and buttons are fainter);
  the title is read on it (4.5 to 1 or more).
- **Dark and Light**: GNOME's own greys, `#303030` and `#ebebeb` in the window in use, as before.
- **Every window** of the app, and at once when the button of the theme is clicked.

On X11, Windows and macOS the system draws the bar: the app does not choose its colour there.

## How the cases run

The rest of the suite runs the app on X11, where there is no such bar. `resources/wayland_desktop.py` starts a **Weston**, the
reference compositor, in a window that fills an Xvfb of its own (the run's display + 500), and the app on it, maximized: the bar is
the first 35 points of the screen. The mouse is xdotool's and the picture is read from that Xvfb. The app has no `DISPLAY`, no session
bus and a runtime folder of its own, so that nothing reaches the desktop of whoever runs the suite.

Weston is the machine's (`sudo apt install weston`); without it, one in a container made from `resources/weston/Dockerfile` (once; it
needs Docker and the network). With neither the cases are **skipped**.

An app cannot put a window of its own in front there: the case with two windows switches with Super+Tab.

## Cases (`suites/wayland/title_bar.robot`)

| ID | Title | Priority |
|---|---|---|
| TC-WAY-001 | The Title Bar Is The Colour Of The Window In Dim And In Soft | P1 |
| TC-WAY-002 | In Dark And In Light The Title Bar Is The Grey Of The Desktop's Own Windows | P2 |
| TC-WAY-003 | The Title Bar Follows The Button Of The Theme, There And Back | P1 |
| TC-WAY-004 | The Tools Window Has The Same Bar, Both Follow The Button, And The One Behind Keeps Its Colour | P1 |
| TC-WAY-005 | The Buttons Of The Title Bar Work In A Theme Of The App's Own | P2 |

## Results

2026-12-31: the 5 pass. On the released 0.6.1, whose bar is grey in every theme, TC-WAY-001, 003 and 004 fail.

The whole suite the same day, on the release build of 0.6.2 in 6 lanes: 1662 of 1666. The four others were the cases, not the app, and
pass four times over since: letters typed and an Escape that a busy app reads at one go (TC-AUT-001; the text box drops the letters, in
0.6.1 too; mended since, TC-AC-076), a notice that was gone before it was read (TC-WSP-152), an index read too soon (TC-WSP-153), "result(s)" read as "resulk(s)"
(TC-FMT-026).

On the final build (with the Escape mended), 8 lanes: 1665 of 1668. The three were TC-WAY-003 to 005, after Weston itself had crashed
(a segfault in its libpixman as the window of the case before went; it does so with 0.6.1 too, about one run in ten). A launch that finds
the desktop gone starts it again now, and says so in the log. With the Tools docked (`run_docked.sh`): 1389 of 1392; the three
(TC-HIS-175, 183, 203) needed a short TMPDIR that is no link, and do not any more.

## Not covered here

- What else differs on Wayland: a file cannot be dropped on the window (a gap in winit), and the ⚠ in the status bar that says so.
