"""Apply ArchMerOS-style window sizes to the focused Xfce WezTerm."""

import sys
import time

import gi

gi.require_version("Gdk", "3.0")
gi.require_version("GdkX11", "3.0")
gi.require_version("Wnck", "3.0")
from gi.repository import Gdk, GdkX11, GLib, Wnck


def shrink(window):
    display = Gdk.Display.get_default()
    client = GdkX11.X11Window.foreign_new_for_display(display, window.get_xid())
    monitor = display.get_monitor_at_window(client)
    workarea = monitor.get_workarea()
    scale = monitor.get_scale_factor()
    available_width = workarea.width * scale
    available_height = workarea.height * scale
    _, _, width, height = window.get_geometry()

    if window.is_fullscreen() or window.is_maximized():
        proportions = (96, 92)
    elif width * 100 >= available_width * 85 and height * 100 >= available_height * 85:
        proportions = (72, 76)
    else:
        proportions = (42, 52)

    if window.is_fullscreen():
        window.set_fullscreen(False)
    if window.is_maximized():
        window.unmaximize()

    # Wait for Xfwm to clear maximized/fullscreen state before requesting size.
    context = GLib.MainContext.default()
    deadline = time.monotonic() + 2
    while window.is_fullscreen() or window.is_maximized():
        if time.monotonic() >= deadline:
            raise SystemExit("WezTerm: Xfwm did not restore the window")
        while context.iteration(False):
            pass
        time.sleep(0.02)

    new_width = available_width * proportions[0] // 100
    new_height = available_height * proportions[1] // 100
    window.set_geometry(
        Wnck.WindowGravity.STATIC,
        Wnck.WindowMoveResizeMask.X
        | Wnck.WindowMoveResizeMask.Y
        | Wnck.WindowMoveResizeMask.WIDTH
        | Wnck.WindowMoveResizeMask.HEIGHT,
        workarea.x * scale + (available_width - new_width) // 2,
        workarea.y * scale + (available_height - new_height) // 2,
        new_width,
        new_height,
    )
    display.sync()


def main():
    screen = Wnck.Screen.get_default()
    screen.force_update()
    window = screen.get_active_window()
    if window is None or window.get_pid() != int(sys.argv[1]):
        return
    shrink(window)


if __name__ == "__main__":
    main()
