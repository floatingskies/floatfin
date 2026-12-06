# Roadmap

What's done, what I'm poking at, and what's still broken. It's a plan, not a promise — things move when a base image, a package or a test result says so.

## How I decide what goes in

- **Keep the image light.** A new package either replaces something, or is needed by a feature in the README.
- **Nothing ships until it builds.** Every edition has to build, and a service is only enabled after its package is installed.
- **No speed claims without numbers.** If I can't measure it on real hardware, I don't say it's faster.

## Done

### Sky Shell

- Weather or Not is on. It was already installed, so it costs nothing.
- Week numbers in the calendar, night light from 21:00 to 07:00.
- Just Perfection hides the airplane-mode and backlight tiles so the quick settings fit small screens. Both come back from its preferences.
- Every build checks the enabled extensions against the GNOME version in that image, and fails with the extension name if one doesn't match. `soda checkup` runs the same check on a live system.
- `soda sky` handles presets, any shipped wallpaper, accent colours, light/dark, a random look, focus mode and a reset. It only writes user settings, so it works everywhere and survives updates.

### System

- Silverblue keeps Fedora's own update timers; the Universal Blue images use `uupd`.
- Bazzite gets the same desktop defaults and admin sockets as the rest.
- Ctrl+Alt+T opens a terminal on every edition.
- Homebrew comes in on Silverblue through the `ublue-os/packages` COPR.

### Every day tools

- `soda` covers the after-install stuff: `status`, `update`, `verify`, `rebase`, `rollback`.
- `soda checkup` tells you what differs from the stock image: disabled services, missing packages, signing keys, update timers, extension compatibility, shell files, Qt/Wayland, portals, FUSE, Budgie packages, failed units.
- bash, zsh and fish share one setup: environment, guarded aliases, Starship, zoxide, atuin, fzf and `soda` completions. zsh and fish ship on every edition and are in `/etc/shells`; `soda shell set` switches.
- `soda shell aliases off` keeps eza/bat/rg/... installed but drops the short names, per user.

### Soda

- `soda gui` is a GTK 4 / libadwaita panel over the same commands: wallpapers as a clickable grid, presets and accents, login shell and short names as switches, update/rollback/verify/checkup with their output streaming in place. It shells out to `soda` instead of reimplementing anything.
- The panel also has the two things worth a window: replaying the twelve-frame boot splash from the image, and a wallpaper roulette over the shipped set.

### Desktops

- Qt 6 apps run on Wayland with Adwaita-style frames from `qt6-qtwayland-adwaita-decoration`, and read fonts and icons from GSettings instead of a global platform-theme variable.
- `xdg-desktop-portal-gtk` gives Budgie its file picker; the GNOME images keep the GNOME portal.
- FUSE 2 and 3, fuse-overlayfs, sshfs, NTFS-3G and AppImage runtimes ship everywhere. `soda fuse mount` wraps sshfs with reconnect and keepalive options.
- `soda-terminal` is the Ctrl+Alt+T target on every edition (Ptyxis on GNOME, Konsole on Budgie), so it can't point at a missing binary.

### Budgie

- Budgie 10.10 on labwc. The image adds Qt Wayland (Konsole, Dolphin, Kate, Ark, Discover are Qt apps), `gtklock` because Fedora dropped budgie-screensaver, `budgie-desktop-view`, a PDF viewer, Disks, and the GVfs MTP/AFC/SMB backends for phones and network shares.
- Dark panel and terminal defaults live in the gschema override; `soda budgie dark|light|icons` only writes user settings.
- Fedora's automatic update timer stays on for Budgie and Silverblue, since neither base ships `uupd`.

### Codecs

- Silverblue, Budgie and MacBook enable RPM Fusion free and nonfree and install `libavcodec-freeworld`, `gstreamer1-plugins-bad-freeworld`, `gstreamer1-plugins-ugly`, `gstreamer1-plugin-openh264`, `ffmpeg`, `mesa-va-drivers-freeworld` and `libva-intel-media-driver`.
- The freeworld packages replace Fedora's `ffmpeg-free`/`libavcodec-free` stubs in the same transaction, and the build fails if they're missing afterwards.
- No `libdvdcss`: RPM Fusion doesn't ship it. Encrypted DVDs won't play.

### MacBook

- Built on Bluefin DX latest, the same base as `floatfin:latest`. Broadcom's `wl` is built from RPM Fusion's `akmod-wl` during the image build for the exact kernel, and the compiler/kernel-devel/akmod toolchain is removed afterwards.
- `mem_sleep_default=deep` for real S3 suspend, `thermald` enabled, `lm_sensors` and `powertop` installed.
- Covers the BCM4331/BCM4360/BCM4352 cards that need `wl`; BCM43602/BCM4350 use the in-kernel `brcmfmac`. The module is unsigned, so Secure Boot has to be off or the key enrolled in MOK.
- `floatfin:budgie-macbook` carries the same hardware work on the Budgie base, built weekly, for anyone who wants Budgie on these machines.

### Gaming

- GOverlay and ProtonUp-Qt install as Flatpaks on first boot.
- `gamemode`, `gamescope` and 32-bit `mangohud` track the Fedora release, and `soda gaming` prints the Steam launch options.
- I looked at Lutris and Bottles and left both out: they're big, they change often, and Steam's Proton already does most of it.

### Latency image

- `floatfin:latency` carries the `latency-performance` tuned profile, `preempt=full`, `split_lock_detect=off`, `nowatchdog`, `amd_pstate=active`, and zram with lz4.
- `soda latency` records scheduling latency with cyclictest, boot time with `systemd-analyze`, and the MangoHud setup, into `~/soda-latency-<timestamp>.log`.

## Next

### Sky Shell

- Go through the extension list on every GNOME release and drop whatever GNOME now does itself. If stock GNOME gains clipboard history, Clipboard History goes.
- Sky Shell, wallpaper, font and branding changes should land with the next scheduled build. Nobody should have to do anything.

### Lower latency

- Try the CachyOS kernel from the `bieszczaders/kernel-cachyos` COPR. It has to install through `kernel-install` and survive updates and rollbacks.
- Only ever ship it in `floatfin:latency` first, so a bad boot can't reach the main images.
- Write down the Secure Boot story: COPR kernels aren't signed by Fedora, so people need a MOK key or Secure Boot off.
- Check kernel modules and 32-bit graphics libraries before promoting a kernel.
- Try `scx_lavd` for gaming and `scx_bpfland` for desktop, per session, not baked into the image.
- Look at `ananicy-cpp`. It isn't packaged in Fedora 44 and I haven't added a third-party scheduler repo.

### Gaming tools

- LACT for GPU clocks, fans and power limits.
- Protontricks for per-game Windows dependencies.
- Faugus Launcher and Heroic as Flatpaks.

### Fedora 45

Budgie moved to Fedora Atomic 45; the MacBook edition now rides Bluefin latest instead of a fixed Fedora release. The rest is waiting on the bases:

- Move `floatfin:latest` to the 45 Bluefin builds, `floatite` to the matching Bazzite release, and Silverblue to 45. GTS stays a release behind.
- Re-check every enabled extension against GNOME 51 on extensions.gnome.org before moving.
- Re-check the package names that have changed before: `cockpit-ws`, `mangohud.i686`, the `negativo17` gaming packages, the `ublue-*` COPRs.
- Rebuild the live ISO, boot it, and test Secure Boot, the installer, the Plymouth watermark and the wallpaper picker.
- Re-run the signing flow and check `cosign verify --key cosign.pub` against a fresh image.

## Known gaps

- The MacBook `wl` module is unsigned. Secure Boot off, or sign and enrol it.
- The FaceTime HD camera needs the out-of-tree `facetimehd` driver and its own firmware. Not something I can ship.
- Universal Blue's Onyx and silverblue-main images are still on Fedora 41, which is why Budgie and Silverblue build on the Fedora Atomic quay.io bases. Revisit when there's a 45-based Budgie image.
- RPM Fusion codecs switch the non-free repo away from negativo17 on Silverblue and Budgie. The VLC and gaming packages installed earlier stay, but the two repo families don't mix afterwards.
- The latency tag still has no before-and-after numbers. The harness ships; the measurements have to come from the same machine running both images.
- The CachyOS kernel, `ananicy-cpp` and the `scx` schedulers aren't in. Packaging, Secure Boot guidance and measurements first.
- Nothing checks that a service exists before the build enables it. A small pre-flight check would catch that sooner.
- ISO artifacts expire after 7 days, so the download page depends on a recent successful build.
