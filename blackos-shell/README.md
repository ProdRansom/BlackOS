# blackos-shell

The BlackOS desktop: a black hole you click to open the menu, with your apps,
files and open windows orbiting around it. Runs on KDE's window manager (KWin)
with no Plasma desktop.

## Layout
- `main.cpp` – starts the app and loads `qml/Shell.qml`
- `system.cpp/.h` – the bridge from the desktop to Linux (run apps, read output, log out)
- `notifications.cpp/.h` – BlackOS's own notification server (org.freedesktop.Notifications)
- `qml/NotificationPopups.qml` – popup surface above all windows; `NotificationCard.qml` – one popup
- `qml/Shell.qml` – the full-screen background surface (wlr layer shell)
- `qml/Desktop.qml` – the black hole scene, menu, clock, orbit, volume and power panels
- `qml/Orb.qml` – one orbiting icon; `qml/ContextPopup.qml` – right-click menu
- `qml/DesktopFolder.qml` – watches ~/Desktop; `qml/WindowList.qml` – open windows
- `blackos-session` + `blackos.desktop` – the "BlackOS" login session
- `org.blackos.shell.desktop` – lets KWin share the window list with the shell

Assets not in git: `qml/bg.png` (the render) and `qml/fonts/RCRocket-Regular.otf` (SIL OFL).

## Build
    cmake -B build -DCMAKE_INSTALL_PREFIX=/usr && cmake --build build && sudo cmake --install build
