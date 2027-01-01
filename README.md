# BlackOS

**Your desktop is a black hole.**

BlackOS is a Linux distribution built around one idea: there's no taskbar and no start button. The black hole in the middle of the screen *is* the menu, and your apps, files and open windows orbit around it.

<!-- Add screenshots: drag images into this file while editing it on GitHub -->
<!-- ![BlackOS desktop](screenshots/desktop.png) -->

## Download

**BlackOS 2.0** (1.9 GB ISO): https://github.com/ProdRansom/BlackOS/releases/latest

Put it on a USB drive with [Rufus](https://rufus.ie) or [balenaEtcher](https://etcher.balena.io), boot from it, and click **Install BlackOS**. Or try it first in VirtualBox (4 GB RAM, 25 GB disk).

## Features

- **The black hole menu.** Click the black hole for Files, Settings, Search, Software, Wi-Fi, Volume and Power.
- **Everything orbits.** Apps, anything on your Desktop and open windows circle the black hole. More rings appear as you add more.
- **Drag it in.** Drop any file, folder or app onto the black hole to add it to the orbit.
- **Right-click an orbit.** Open, minimize, close, remove from the desktop or uninstall.
- **Picture previews** for images in the orbit.
- **Opening animation.** Apps get pulled into the black hole and burst out like colliding stars.
- **Its own notifications** in the top-right corner, with buttons that work.
- **Branded throughout.** Boot menu, boot animation, login and lock screen, installer slides.

## What's inside

| Part | What it is |
|---|---|
| `blackos-shell/` | The desktop itself: a C++/Qt Quick program that draws the black hole, runs the orbit and serves notifications. Runs on KDE's KWin window manager, without Plasma. |
| `blackos-iso/` | The recipe that builds the whole OS from Debian 13 "trixie" with live-build, including the Calamares installer and all branding. |

## Build it yourself

On Debian 13, with about 15 GB free:

```bash
git clone https://github.com/ProdRansom/BlackOS.git
cd BlackOS/blackos-iso
chmod +x build.sh config/hooks/normal/* config/includes.chroot/usr/lib/live/config/*
SHELL_SRC=../blackos-shell ./build.sh
```

The ISO appears in `blackos-iso/` when it says `DONE`. The first build takes 30–90 minutes.

To run only the desktop on an existing Debian/KDE system:

```bash
cd blackos-shell
cmake -B build -DCMAKE_INSTALL_PREFIX=/usr && cmake --build build && sudo cmake --install build
```

Then pick **BlackOS** in the session list at the login screen.

## History

- **1.0:** a Plasma desktop widget on a customized Kubuntu ISO.
- **2.0:** the desktop rewritten as its own program, on a Debian base, with its own notification server and an ISO built from a recipe.
- **2.1 (in progress):** fixes from running 2.0 on real hardware: open windows in the orbit, Nvidia black screen and after-sleep glitches, screen sharing (Discord/Vesktop, OBS, browsers), Flatpak apps and Flathub, AppImages, clock sync, Java installs, mouse acceleration off, no giant cursor on fast flicks.

## Credits

- Created by **Caiden** ([@ProdRansom](https://github.com/ProdRansom)).
- Black hole render made in Blender.
- Clock font: RC Rocket by Rocket Creative, used under the SIL Open Font License.
- Built on Debian, the Linux kernel, KDE's KWin and Frameworks, Qt, and Calamares.
