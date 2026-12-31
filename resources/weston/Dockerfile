# A small Wayland desktop for suites/wayland/, where the machine has no `weston` of its own
# (resources/wayland_desktop.py builds this once, as jsonquery-test-weston).
FROM fedora:latest
RUN dnf -y -q install weston && dnf clean all
