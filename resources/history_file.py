"""Robot Framework library: the file the app keeps its history in (`history.json`, in the settings folder of the
launch), for the cases of suites/history/ -- see docs/28_history.md.

The file is there only while the history is remembered (`{"history": {"keep": true}}` in the settings). The cases
start the app with one that `History Json` makes, and read it to say exactly what the app has put in its history, which
OCR cannot (a query is read with a letter wrong now and then).

An entry is given and told in one word: its sort, a colon and the rest.

    jq:.a | .b        pointer:/a        jsonpath:$.a        jmespath:a.b
    file:/data/people.json              url:https://example.org/a.json

A tool that ran is made and told by `Tool Run` (the word is `tool:` and the run as JSON, its options all there, and its keys
in the order of the alphabet, so that two that are the same run are the same word):

    ${run}=    Tool Run    format    text:{"b": 1}    indent=${4}    sort_keys=${True}
    ${run}=    Tool Run    diff    file:/a.json    file:/b.json

Nothing here starts the app or clicks anything.
"""

import json
import os
import stat
import time

from robot.api.deco import keyword, library
from robot.libraries.BuiltIn import BuiltIn

ENGINES = ("jq", "pointer", "jsonpath", "jmespath")

# The options of each tool's page as it starts.
TOOL_OPTIONS = {
    "merge": {"filter": "add"},
    "format": {"indent": 2, "sort_keys": False, "ascii_only": False},
    "diff": {},
    "patch": {"merge_patch": False},
    "validate": {"check_formats": True},
    "create": {
        "draft": "Draft 2020-12",
        "required": True,
        "closed": False,
        "patterns": True,
        "enums": False,
        "bounds": False,
    },
}


def _path():
    home = BuiltIn().get_library_instance("AppLibrary").app_home()
    if not home:
        raise AssertionError("No app has been launched: there is no history")
    return os.path.join(home, "history.json")


def _entry(item, at):
    sort, _, rest = str(item).partition(":")
    if sort in ENGINES:
        return {"query": rest, "engine": sort, "at": at}
    if sort in ("file", "url"):
        return {sort: rest, "at": at}
    if sort == "tool":
        return {**json.loads(rest), "at": at}
    raise AssertionError(f"{item!r} begins with none of {', '.join(ENGINES)}, file, url, tool")


def _tool_word(run):
    return "tool:" + json.dumps(run, sort_keys=True, ensure_ascii=False)


def _told(entry):
    if "query" in entry:
        return f"{entry['engine']}:{entry['query']}"
    if "tool" in entry:
        return _tool_word({key: value for key, value in entry.items() if key != "at"})
    return f"file:{entry['file']}" if "file" in entry else f"url:{entry['url']}"


def _read():
    try:
        with open(_path(), encoding="utf-8") as f:
            return json.load(f)
    except FileNotFoundError:
        return None
    except ValueError:  # (not JSON: a case that damaged it)
        return None


def _write(history):
    path = _path()
    beside = path + ".case"
    with open(beside, "w", encoding="utf-8") as f:
        json.dump(history, f)
    os.replace(beside, path)


def _wait(check, timeout):
    deadline = time.time() + float(timeout)
    while True:
        try:
            return check()
        except AssertionError:
            if time.time() > deadline:
                raise
            time.sleep(0.2)


@library(scope="GLOBAL", auto_keywords=False)
class history_file:
    @keyword("History Json")
    def history_json(self, *items, minutes=1, on=None):
        """The text of a history.json with these entries, the first the newest: it is `minutes` old, and each of the
        others `minutes` older than the one before it. `on`: what every query ran on."""
        now = int(time.time() * 1000)
        entries = [_entry(item, now - int((i + 1) * float(minutes) * 60_000)) for i, item in enumerate(items)]
        if on:
            for entry in entries:
                if "query" in entry:
                    entry["on"] = on
        return json.dumps({"version": 1, "entries": entries})

    @keyword("Tool Run")
    def tool_run(self, tool, *inputs, **options):
        """A run of a tool, in the one word the other keywords take: `file:PATH`, `text:TEXT` or `gone:NAME` for each of
        its boxes (Merge: its files), in their order, and the options that are not as the page starts with them."""
        known = TOOL_OPTIONS[tool]
        for name in options:
            if name not in known:
                raise AssertionError(f"{tool} has no option {name!r}: it has {', '.join(known) or 'none'}")
        held = []
        for box in inputs:
            sort, _, rest = str(box).partition(":")
            if sort not in ("file", "text", "gone"):
                raise AssertionError(f"{box!r} begins with none of file, text, gone")
            held.append({sort: rest})
        return _tool_word({"tool": tool, "options": {**known, **options}, "inputs": held})

    @keyword("History File Should Hold")
    def history_file_should_hold(self, *items, timeout=6):
        """The app has kept exactly these, the newest first (waited for)."""

        def check():
            history = _read()
            told = None if history is None else [_told(e) for e in history["entries"]]
            if told != [str(item) for item in items]:
                raise AssertionError(f"history.json holds {told}, not {list(items)}")

        _wait(check, timeout)

    @keyword("History File Should Hold The Newest Of")
    def history_file_should_hold_the_newest_of(self, limit, *items, timeout=6):
        """Of these, the newest first, as many as `limit` bytes have room for and no more: the file is no bigger than
        that, the ones it has are the first of them, and the next would not have fitted (100 bytes are allowed for what
        is around the entries)."""

        def check():
            history = _read()
            told = [] if history is None else [_told(e) for e in history["entries"]]
            wanted, size = [str(item) for item in items], self.history_file_size()
            if not told or told != wanted[: len(told)]:
                raise AssertionError(f"history.json holds {told[:3]}… ({len(told)}), not the newest of {wanted[:3]}…")
            if size > int(limit):
                raise AssertionError(f"history.json has {size} bytes, over {limit}")
            if len(told) == len(wanted):
                raise AssertionError(f"history.json has all {len(told)} of them: {size} bytes")
            following = len(json.dumps(_entry(wanted[len(told)], int(time.time() * 1000)), ensure_ascii=False).encode())
            if size + following + 100 < int(limit):
                raise AssertionError(f"history.json has {size} bytes of {limit}: there was room for one of {following} more")

        _wait(check, timeout)

    @keyword("History File Should Go On Holding")
    def history_file_should_go_on_holding(self, *items, seconds=1.5):
        """The same, now and for as long as this: for what is not to be put in it."""
        time.sleep(float(seconds))
        self.history_file_should_hold(*items, timeout=0)

    @keyword("History File Count Should Be")
    def history_file_count_should_be(self, queries, sources, tools=0, timeout=6):
        def check():
            entries = (_read() or {"entries": []})["entries"]
            asked = sum("query" in e for e in entries)
            ran = sum("tool" in e for e in entries)
            have = (asked, len(entries) - asked - ran, ran)
            if have != (int(queries), int(sources), int(tools)):
                raise AssertionError(
                    f"{have[0]} queries, {have[1]} files and {have[2]} tools, not {queries}, {sources} and {tools}"
                )

        _wait(check, timeout)

    @keyword("History File Entry")
    def history_file_entry(self, index=0):
        """The entry itself (a dictionary), the newest being 0."""
        return _wait(lambda: self._at(int(index)), 6)

    @staticmethod
    def _at(index):
        history = _read()
        if history is None or len(history["entries"]) <= index:
            raise AssertionError(f"history.json has no entry {index}: {history}")
        return history["entries"][index]

    @keyword("History File Text")
    def history_file_text(self):
        with open(_path(), encoding="utf-8") as f:
            return f.read()

    @keyword("History File Size")
    def history_file_size(self):
        """In bytes; 0 if there is none."""
        try:
            return os.path.getsize(_path())
        except FileNotFoundError:
            return 0

    @keyword("History File Should Be At Most")
    def history_file_should_be_at_most(self, size, timeout=6):
        """No more than so many bytes (waited for), and with entries in it."""

        def check():
            now = self.history_file_size()
            if not 0 < now <= int(size):
                raise AssertionError(f"history.json has {now} bytes, not 1 to {size}")

        _wait(check, timeout)

    @keyword("History File Should Be There")
    def history_file_should_be_there(self, timeout=6):
        def check():
            if not os.path.isfile(_path()):
                raise AssertionError("There is no history.json")

        _wait(check, timeout)

    @keyword("History File Should Not Be There")
    def history_file_should_not_be_there(self, timeout=6):
        """There is none, nor what a write that did not end leaves beside it."""

        def check():
            folder = os.path.dirname(_path())
            left = [name for name in os.listdir(folder) if name.startswith("history")]
            if left:
                raise AssertionError(f"The settings folder has {left}")

        _wait(check, timeout)

    @keyword("History File Should Be The Users Only")
    def history_file_should_be_the_users_only(self):
        mode = stat.S_IMODE(os.stat(_path()).st_mode)
        if mode != 0o600:
            raise AssertionError(f"history.json has the mode {mode:o}, not 600")

    @keyword("Another Window Adds")
    def another_window_adds(self, item):
        """What another window of the app does as a query runs in it: reads the file, puts the entry on top and writes."""
        history = _read() or {"version": 1, "entries": []}
        told = [e for e in history["entries"] if _told(e) != str(item)]
        history["entries"] = [_entry(item, int(time.time() * 1000)), *told]
        _write(history)

    @keyword("Another Window Removes")
    def another_window_removes(self, item):
        history = _read()
        left = [e for e in history["entries"] if _told(e) != str(item)]
        if len(left) == len(history["entries"]):
            raise AssertionError(f"There is no {item!r} to remove: {[_told(e) for e in left]}")
        history["entries"] = left
        _write(history)
