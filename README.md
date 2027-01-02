# focus-border

Draws a green border around the focused window on macOS, so you can see which one has focus when several
are side by side.

The border lets clicks through and never takes focus. It needs no macOS permissions.

It is hidden while the focused app is full screen, and stays on in Split View. If you set macOS to keep the
menu bar visible in full screen, the border stays on there too, because such a window looks like a maximized
one.

## Install

Needs macOS 14 or later and the Swift command line tools.

```sh
make install    # builds, copies to ~/Applications and starts it
```

To have it run when you log in, turn on **Start at Login** in its menu.
Or do it from the terminal, with `on` or `off`:

```sh
~/Applications/"Focus Border.app"/Contents/MacOS/focus-border --start-at-login on
```

`make uninstall` quits and removes it. Turn off **Start at Login** first.

## Menu

The menu bar icon is a window with a green border around it.

- **Show Border** turns the border on or off. While it is off, the icon's border is dark green.
- **Thickness** goes from 2 to 10 points.
- **Corners** sets how round the border is. macOS does not tell apps how round a window's corners are, and
  it varies by app, so pick the one that fits most of yours.

The colors are set in `Settings.swift`.

## How it works

- `FocusedWindow` reads the list of on-screen windows, front to back, and picks the first normal window of
  the frontmost app. It uses only window positions, never titles or contents.
- `BorderWindow` is the transparent window that draws the border.
- `MenuBarIcon` draws the menu bar icon.
- `AppDelegate` keeps the border on the focused window and shows the menu. It checks 8 times a second, and
  60 times a second while you switch, move or resize windows.

`make test` runs the tests. The app icon is drawn in `Resources/AppIcon.svg`. After changing it, run
`make icon` to rebuild `AppIcon.icns`.

## License

[MIT](LICENSE)
