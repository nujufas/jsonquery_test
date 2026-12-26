"""The colours of the app's four themes, as its `theme.rs` has them (Dark and Light: egui's own): what the
cases of suites/themes/ compare the window's pixels with. The text of the app is drawn sharp enough that
some pixel of every letter has the text's own colour."""


def _rgb(text):
    return tuple(int(text[i : i + 2], 16) for i in (0, 2, 4))


def _theme(**colours):
    return {name: _rgb(text) for name, text in colours.items()}


THEMES = {
    "dark": _theme(panel="1b1b1b", field="0a0a0a", button="3c3c3c", ink="b4b4b4", picked="005c80",
                   string="98c379", number="d19a66", literal="61afef", error="dc5050", warning="d29628",
                   jq="1f3755", jmespath="4a3012", json="383838"),
    "dim": _theme(panel="2c2f36", field="202329", button="444953", ink="ced3db", picked="1d6485",
                  string="a5cc88", number="dba877", literal="7cbdf2", error="ec7878", warning="d29628",
                  jq="3a4d69", jmespath="60492e", json="505050"),
    "soft": _theme(panel="e8e5dd", field="f5f3ed", button="d8d4c9", ink="38352e", picked="94c4de",
                   string="3f6a2a", number="8d450b", literal="1c4f9c", error="b22424", warning="8a5700",
                   jq="c9d5e7", jmespath="e7d5bc", json="d2d2d2"),
    "light": _theme(panel="f8f8f8", field="ffffff", button="e6e6e6", ink="3c3c3c", picked="90d1ff",
                    string="50823c", number="aa5a14", literal="1e5ab4", error="dc5050", warning="d29628",
                    jq="dbe8fb", jmespath="fbe7cc", json="e4e4e4"),
}

# From the start of the app: what each click on the button goes to.
THEME_WALK = ["dim", "soft", "light", "soft", "dim", "dark", "dim", "soft"]
