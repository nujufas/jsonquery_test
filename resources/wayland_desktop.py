"""A Wayland desktop of the suite's own, for what the app draws only there: the title bar of its windows,
where the desktop leaves it to the app (GNOME does, and so does Weston).

The rest of the suite runs the app on X11, where the window manager draws the title bar. Here a Weston, the
reference compositor, runs in a window that fills an Xvfb of its own: the app talks Wayland to it, and what it
shows is read from the Xvfb, where xdotool moves the mouse too. Nothing of it reaches the desktop of whoever runs
the suite: the socket is in a temporary folder, which is the app's XDG_RUNTIME_DIR, and the app has no DISPLAY and
no session bus.

Weston is the machine's (`apt install weston`), else that of a container made from resources/weston/Dockerfile (the
first time, which needs the network). With neither, `Start Wayland Desktop` skips the suite.
"""

import collections
import json
import os
import shutil
import signal
import subprocess
import tempfile
import time

import pytesseract
from PIL import Image
from robot.api import SkipExecution, logger
from robot.api.deco import keyword, library
from robot.libraries.BuiltIn import BuiltIn

import AppLibrary as app_library

HERE = os.path.dirname(os.path.abspath(__file__))
IMAGE = "jsonquery-test-weston"
WIDTH, HEIGHT = 1280, 900
# How high the title bar is (sctk-adwaita's HEADER_SIZE).
BAR_HEIGHT = 35


@library(scope="GLOBAL")
class wayland_desktop:
    def __init__(self):
        self._display = None
        self._procs = []
        self._container = None
        self._dir = None
        self._app = None
        self._home = None
        self._shots = 0

    # -- the desktop (once per suite) -------------------------------------------------------

    @keyword("Start Wayland Desktop")
    def start_wayland_desktop(self):
        """Starts the Xvfb and the Weston in it, and waits until an app can connect."""
        # Beside the run's own display, so that two lanes never meet: :99 has :599.
        number = int(app_library.XVFB_DISPLAY.lstrip(":").split(".")[0]) + 500
        self._display = f":{number}"
        weston = self._weston_command(number)
        # Not under TMPDIR: the path of a socket may not be longer than 107 characters.
        self._dir = tempfile.mkdtemp(prefix="jq-wl-", dir="/tmp")
        os.chmod(self._dir, 0o700)
        shutil.copy(os.path.join(HERE, "weston", "weston.ini"), self._dir)
        self._start(
            ["Xvfb", self._display, "-screen", "0", f"{WIDTH}x{HEIGHT}x24", "-nolisten", "tcp", "-ac"]
        )
        self._wait(lambda: os.path.exists(f"/tmp/.X11-unix/X{number}"), "the Xvfb")
        log = open(os.path.join(self._dir, "weston.log"), "w")
        env = {**os.environ, "DISPLAY": self._display, "XDG_RUNTIME_DIR": self._dir}
        env.pop("WAYLAND_DISPLAY", None)
        self._start([part.replace("{dir}", self._dir) for part in weston], env=env, stdout=log, stderr=log)
        try:
            self._wait(lambda: os.path.exists(os.path.join(self._dir, "wl-test")), "Weston", 30)
        except AssertionError as error:
            with open(os.path.join(self._dir, "weston.log")) as f:
                raise AssertionError(f"{error}: {f.read()[-1500:]}")
        time.sleep(1)

    def _weston_command(self, number):
        options = [
            "--backend=x11", "--renderer=pixman", f"--width={WIDTH}", f"--height={HEIGHT}", "--socket=wl-test",
        ]
        if shutil.which("weston"):
            return ["weston", *options, "--config={dir}/weston.ini"]
        docker = shutil.which("docker")
        if not docker or subprocess.run([docker, "info"], capture_output=True).returncode:
            raise SkipExecution("There is no Weston here (apt install weston), and no Docker to run one in")
        if subprocess.run([docker, "image", "inspect", IMAGE], capture_output=True).returncode:
            logger.console(f"\nMaking the container {IMAGE} (once)...")
            made = subprocess.run(
                [docker, "build", "-t", IMAGE, os.path.join(HERE, "weston")], capture_output=True, text=True
            )
            if made.returncode:
                raise SkipExecution(f"The container with Weston could not be made: {made.stderr[-500:]}")
        self._container = f"jq-weston-{number}"
        # (Weston shows its picture in the Xvfb through shared memory: --ipc host.)
        return [
            docker, "run", "--rm", "--name", self._container, "--network", "none", "--ipc", "host",
            "-u", f"{os.getuid()}:{os.getgid()}", "-v", "/tmp/.X11-unix:/tmp/.X11-unix", "-v", "{dir}:/run/wl",
            "-e", "XDG_RUNTIME_DIR=/run/wl", "-e", f"DISPLAY=:{number}", "-e", "HOME=/tmp",
            IMAGE, "weston", *options, "--config=/run/wl/weston.ini",
        ]

    def _start(self, command, **options):
        options.setdefault("stdout", subprocess.DEVNULL)
        options.setdefault("stderr", subprocess.DEVNULL)
        proc = subprocess.Popen(command, **options)
        self._procs.append(proc)
        return proc

    @staticmethod
    def _wait(done, what, timeout=10):
        deadline = time.time() + timeout
        while not done():
            if time.time() > deadline:
                raise AssertionError(f"{what} did not come up within {timeout} s")
            time.sleep(0.1)

    @keyword("Stop Wayland Desktop")
    def stop_wayland_desktop(self):
        self.close_app_on_wayland()
        if self._container:
            subprocess.run(["docker", "stop", "-t", "1", self._container], capture_output=True)
            self._container = None
        for proc in reversed(self._procs):
            proc.terminate()
            try:
                proc.wait(timeout=5)
            except subprocess.TimeoutExpired:
                proc.kill()
        self._procs = []
        if self._dir:
            shutil.rmtree(self._dir, ignore_errors=True)
            self._dir = None

    # -- the app (once per case) --------------------------------------------------------------

    @keyword("Launch App On Wayland")
    def launch_app_on_wayland(self, theme="dark"):
        """Starts the app, maximized (so that its title bar is the top of the screen), in `theme`.

        Weston's software renderer now and then crashes as the window of the case before goes
        (a segfault in libpixman, whichever app it was): the desktop is then started again."""
        for _ in range(3):
            self._launch_app(theme)
            if self._procs[-1].poll() is None:
                return
            logger.warn("Weston crashed: starting the desktop and the app again")
            self.stop_wayland_desktop()
            self.start_wayland_desktop()
        raise AssertionError("Weston crashed three times over")

    def _launch_app(self, theme):
        library = BuiltIn().get_library_instance("AppLibrary")
        self._home = library._make_app_home()
        settings = {"theme": theme, "window": {"maximized": True}}
        with open(os.path.join(self._home, "settings.json"), "w") as f:
            json.dump(settings, f)
        browser = library._stand_in_browser()
        browser.reset()
        env = {
            **os.environ,
            "JSONQUERY_HOME": self._home,
            "XDG_RUNTIME_DIR": self._dir,
            "WAYLAND_DISPLAY": "wl-test",
            "LIBGL_ALWAYS_SOFTWARE": "1",
            "BROWSER": browser.command,
            "PATH": browser.bin,
        }
        for name in ("DISPLAY", "WAYLAND_SOCKET", "DBUS_SESSION_BUS_ADDRESS", "JQ_TOOLS_PLACE"):
            env.pop(name, None)
        self._app = subprocess.Popen(
            [app_library.BINARY_PATH], env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL
        )
        # The desktop is a brown that no theme has.
        self._wait(lambda: self._colour(600, 600) != (0x80, 0x40, 0x20), "the app's window", 20)
        time.sleep(1)

    @keyword("Close App On Wayland")
    def close_app_on_wayland(self):
        if self._app is not None and self._app.poll() is None:
            self._app.send_signal(signal.SIGTERM)
            try:
                self._app.wait(timeout=5)
            except subprocess.TimeoutExpired:
                self._app.kill()
        self._app = None
        if self._home:
            shutil.rmtree(self._home, ignore_errors=True)
            self._home = None

    @keyword("App On Wayland Should Have Ended")
    def app_should_have_ended(self, timeout=8):
        try:
            code = self._app.wait(timeout=float(timeout))
        except subprocess.TimeoutExpired:
            raise AssertionError(f"The app was still running after {timeout} s")
        if code:
            raise AssertionError(f"The app ended with {code}")

    # -- the mouse -----------------------------------------------------------------------------

    def _xdotool(self, *args):
        subprocess.run(
            ["xdotool", *[str(a) for a in args]], env={**os.environ, "DISPLAY": self._display}, check=True
        )

    @keyword("Click On Wayland")
    def click_on_wayland(self, x, y):
        self._xdotool("mousemove", x, y)
        time.sleep(0.3)
        self._xdotool("click", 1)
        time.sleep(0.2)
        # Off what was clicked: a tooltip would cover what is looked at.
        self._xdotool("mousemove", 640, 890)
        time.sleep(0.8)

    @keyword("Drag On Wayland")
    def drag_on_wayland(self, x, y, to_x, to_y):
        x, y, to_x, to_y = (int(v) for v in (x, y, to_x, to_y))
        self._xdotool("mousemove", x, y)
        time.sleep(0.3)
        self._xdotool("mousedown", 1)
        for step in range(1, 11):
            self._xdotool("mousemove", x + (to_x - x) * step // 10, y + (to_y - y) * step // 10)
            time.sleep(0.05)
        self._xdotool("mouseup", 1)
        self._xdotool("mousemove", 640, 890)
        time.sleep(0.8)

    @keyword("Switch Window On Wayland")
    def switch_window_on_wayland(self):
        """Super+Tab, the desktop's own way: an app cannot put a window of its own in front."""
        self._xdotool("keydown", "super")
        time.sleep(0.2)
        self._xdotool("key", "Tab")
        time.sleep(0.4)
        self._xdotool("keyup", "super")
        time.sleep(1)

    # -- what is on the screen -----------------------------------------------------------------

    def _picture(self):
        path = os.path.join(self._dir, "shot.png")
        subprocess.run(
            ["import", "-window", "root", path], env={**os.environ, "DISPLAY": self._display}, check=True
        )
        with Image.open(path) as picture:
            return picture.convert("RGB")

    def _colour(self, x, y):
        return self._picture().getpixel((int(x), int(y)))

    @keyword("Wayland Screenshot")
    def wayland_screenshot(self, label="screen"):
        """Puts a picture of the desktop into the log."""
        self._shots += 1
        folder = BuiltIn().get_variable_value("${OUTPUT DIR}")
        name = f"wayland-{self._shots:03}-{label}.png"
        self._picture().save(os.path.join(folder, name))
        logger.info(f'<img src="{name}" width="900">', html=True)

    @keyword("Colours In Wayland Region")
    def colours_in_region(self, x, y, width, height):
        """The colours of a region, `rrggbb`, the most frequent first."""
        x, y, width, height = (int(v) for v in (x, y, width, height))
        region = self._picture().crop((x, y, x + width, y + height))
        counts = collections.Counter(region.getdata())
        return ["%02x%02x%02x" % colour for colour, _ in counts.most_common()]

    @keyword("Contrast In Wayland Region")
    def contrast_in_region(self, x, y, width, height):
        """How much what is written in a region stands out from what is behind it (the most
        frequent colour), as the WCAG has it: 1 to 21, and 4.5 is enough to read it."""

        def lightness(colour):
            parts = [int(colour[i : i + 2], 16) / 255 for i in (0, 2, 4)]
            parts = [p / 12.92 if p <= 0.04045 else ((p + 0.055) / 1.055) ** 2.4 for p in parts]
            return 0.2126 * parts[0] + 0.7152 * parts[1] + 0.0722 * parts[2]

        behind, *others = [lightness(c) for c in self.colours_in_region(x, y, width, height)]
        return max([(max(o, behind) + 0.05) / (min(o, behind) + 0.05) for o in others], default=1.0)

    @keyword("Find Window Title On Wayland")
    def find_window_title(self, text, timeout=8):
        """Where the last word of `text` is in a title bar under the top one (a window that is
        not maximized): the x and the y of its middle."""
        word = text.split()[-1]
        deadline = time.time() + float(timeout)
        while time.time() < deadline:
            picture = self._picture()
            below = picture.crop((0, BAR_HEIGHT + 30, WIDTH, HEIGHT)).resize((WIDTH * 2, (HEIGHT - BAR_HEIGHT - 30) * 2))
            data = pytesseract.image_to_data(below, config="--psm 11", output_type=pytesseract.Output.DICT)
            for i, found in enumerate(data["text"]):
                if found.strip() == word:
                    return (
                        (data["left"][i] + data["width"][i] // 2) // 2,
                        (data["top"][i] + data["height"][i] // 2) // 2 + BAR_HEIGHT + 30,
                    )
            time.sleep(0.5)
        raise AssertionError(f"No window titled {text!r} was found")
