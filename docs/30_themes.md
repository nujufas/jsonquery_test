# Themes — test requirements

Source: the app's `crates/app/src/theme.rs` (the four themes, their colours, the order), `app.rs` (`theme_button`) and
`settings/interface.rs` (`theme`).

The window is in one of four themes: **Dark**, what a new user has, **Dim**, a slightly lighter dark, **Soft**, a slightly darker
light, and **Light**.

- **The button** at the top right (docked, at the right end of the row of tabs) goes to the next: Dark, Dim, Soft, Light, Soft, Dim,
  Dark, and round again. It has the picture of the theme that comes next (🌙 🌓 🔅 ☀), and on hover says which it is and which
  comes.
- **Kept** in `settings.json` as `"dim"`, `"soft"` or `"light"`; Dark is not written. After a start the button goes on towards Light.
  A name is read in any case of letters; what is no theme is Dark, and the Settings say so (TC-SET-016).
- **Every window** of the app is in it, and follows the button.
- A string, a number, a true or false, an error, a warning and the tags of the workspace and the history each have a colour of the
  theme. In Dim and in Soft what is written stands out from what is behind it by 4.5 to 1 or more: a test of the app.

## How the cases read it

- **The colours are compared exactly** (within 2 of 255): `resources/themes.py` has them as `theme.rs` does. In every letter some
  pixel has the text's own colour, so that `Should Have Colour Of` looks for one in the region the text is in.
- `Click Theme Button    times=3` (`keywords.resource`) goes from Dark to Light, and from Light to Dark: for the cases of other
  suites that look at the light theme while the app runs. Others start in it: `settings={"theme": "light"}`.

## Cases (`suites/themes/themes.robot`)

| ID | Title | Priority |
|---|---|---|
| TC-THM-001 | The Button Goes From Dark To Light And Back, And Round Again | P1 |
| TC-THM-002 | Each Theme Is Kept And Is What The App Starts In | P1 |
| TC-THM-003 | After A Start The Button Goes On Towards Light | P2 |
| TC-THM-004 | The Name Of A Theme Is Read In Any Case Of Letters, And What Is None Is Dark | P2 |
| TC-THM-005 | The Button Says Which Theme It Is And Which Comes Next | P2 |
| TC-THM-006 | The Values Of A Document Have The Colours Of The Theme | P1 |
| TC-THM-007 | An Error And A Warning Have The Colours Of The Theme | P1 |
| TC-THM-008 | The Boxes, The Buttons And What Is Picked Have The Colours Of The Theme | P1 |
| TC-THM-009 | The Tags Of The Workspace And Of The History Have The Colours Of The Theme | P2 |
| TC-THM-010 | What Is Written Is Read In Every Theme | P1 |
| TC-THM-011 | A Pane In A Window Of Its Own, The Settings And The Tutorial Follow The Button | P2 |
| TC-THM-012 | The Tools Window Follows The Button, And Its Errors Have The Colour Of The Theme | P2 |

Elsewhere: the ⚡ of Auto-run in each theme (TC-AUT-023), the button in the row of tabs (TC-DOCK-005, 031), the theme at the end of
the app (TC-SET-021), the pane of the workspace in Light (TC-WSP-220 to 237), the tutorial and the Tools (TC-SAT-014, TC-TWIN-016).

## Results

2026-12-27, the debug build. The 12 cases pass with the Tools in their window; docked, the 11 that are not about that window do. 9 faults
planted in the app were each caught: Light going straight to Dark, a theme not used at the start, Soft with the red or the green
of Light, Dim with the tags of Dark, the names on hover swapped, "soft" not written, a name read in small letters only, and the ⚡
never dimmed (TC-AUT-023).

The whole suite: 1643 cases with the Tools in their window and 1382 docked. What failed in the first run was what OCR read: the ⚡
beside "Save…", a hover that is elsewhere when docked, and one letter of a file's name. With those regions put right, each passes.

## Not covered here

- The title bar on a Wayland desktop: [31_wayland.md](31_wayland.md).
- Which picture the button has: small drawings that OCR cannot read. A test of the app goes round by them.
