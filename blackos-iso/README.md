# blackos-iso

The recipe for the BlackOS 2.0 ISO (Debian 13 "trixie" + blackos-shell + Calamares installer).

    ./build.sh        # needs ../blackos-shell (or SHELL_SRC=...), 15 GB free, internet

- `config/package-lists/blackos.list.chroot` – every package in BlackOS
- `config/includes.chroot/` – files copied into the system as-is (settings, live-session script)
- `config/hooks/normal/9000-blackos.hook.chroot` – final touches run inside the new system
- `assets/` – makes the logo, boot splash and installer slides from the render; Calamares branding
- `build.sh` – checks everything, builds blackos-shell into the image, brands the boot menu, runs live-build

To free the ~10 GB the build leaves behind after you've copied the ISO:  `sudo lb clean`
