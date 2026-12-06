# floatfin &nbsp; [![bluebuild build badge](https://github.com/floatingskies/floatfin/actions/workflows/build-daily.yml/badge.svg)](https://github.com/floatingskies/floatfin/actions/workflows/build-daily.yml)

<p align="center"><img src="branding/fox.png" alt="Floatfin, the fox" width="320"></p>

My Fedora setup, published in case someone else wants it.

Floatfin is a Fedora Atomic desktop. The whole system is one image, so updates land all at once and a bad one gets rolled back from the boot menu. Underneath it's Bluefin, Bazzite or plain Silverblue, depending on the edition. On top is the stuff I got tired of setting up by hand: a desktop that's already arranged, a terminal that already knows what I want, wallpapers I picked, a boot splash I drew, and a small `soda` command for the bits I keep forgetting.

It's a hobby project. I build it for myself first and try not to break it.

## What's in it

- **Sky Shell** — my GNOME setup: dock, blurred panel, clipboard history, tiling, a workspace bar. Already on, already arranged.
- **A terminal that's ready** — bash, zsh and fish share the same aliases, Starship prompt, zoxide, atuin, fzf, `soda` completions and the fox banner at login.
- **Qt that doesn't look wrong** — Qt 6 apps run on Wayland with Adwaita-style frames and read the same fonts and icons as GTK apps.
- **FUSE, sshfs, NTFS, AppImages** — all there, no extra setup for rootless containers or remote mounts.
- **Ways to get in** — Cockpit on `https://<host>:9090`, ssh when you want it, and the usual diagnostic tools.
- **Work stuff** — VS Code, podman, Docker, distrobox, Homebrew, libvirt, and a pile of Rust CLI tools.
- **Games** — Steam, GameMode, Gamescope, MangoHud, Vulkan.
- **Codecs** — RPM Fusion on the Silverblue, Budgie and MacBook images, so video just plays.
- **A light system** — extra games, media apps, Bluetooth and background services are removed or turned off.
- **Wallpapers** — a set I picked, four of which fade between day and night.
- **A glitchy fox splash** — twelve frames drawn from `branding/fox.png`, played by Plymouth while it boots.
- **My MacBooks** — the latest channel with Broadcom `wl`, the FaceTime HD camera driver, working suspend and no panel flicker on 2012-2017 machines.

## The `soda` command

`soda` on its own opens a menu with a tour, a workbench, the system tools, day-2 recovery and the desktop controls. The useful shortcuts:

```bash
soda sky                    # wallpaper, accent, theme, dock, focus mode
soda sky list               # my presets
soda sky set adventure      # wallpaper + accent + light/dark, together
soda sky wallpaper tree     # any shipped wallpaper, dynamic ones included
soda sky focus on           # silence notifications, move the dock away
soda shell set zsh          # pick bash, zsh or fish as the login shell
soda fuse mount user@host:/srv ~/mnt/host
soda budgie dark            # Budgie theme and icons
soda status                 # image, updates, failed services
soda update                 # stage the next image, then offer a reboot
soda checkup                # what differs from the stock image
```

The presets are `floating` (default), `outset`, `tree`, `adventure`, `firewatch` and `anime`. They only write user settings, so they work on every edition and survive updates.

### The panel

`soda gui` opens the same thing as a window (or "Soda" in the app grid). It calls the CLI for every button, so the terminal stays the real thing; the window is for the parts a terminal is bad at:

- the shipped wallpapers as a grid you can click, with presets, accent colours and light/dark beside it
- update, rollback, signature check and the checkup in one place, with their output visible while they run
- the login shell and the short names as switches
- and two things that exist because a GUI can: replaying the twelve-frame boot splash, and a wallpaper roulette that spins through the set and lands on one.

## Sky Shell

Sky Shell is what I call the GNOME desktop in here. It starts from stock GNOME and adds Dash to Dock, Blur my Shell, Clipboard History, Tiling Shell, Just Perfection, Space Bar, Alphabetical App Grid, Caffeine, Weather or Not and Accent Icons — configured, not just installed. Super+Shift+V opens clipboard history.

Defaults I set: straight to the desktop at login, animations off, numbered workspaces, a small gap between tiled windows, night light from 21:00 to 07:00, and a shorter quick-settings grid for small screens. Everything can still be changed in the extensions' own preferences.

Every build checks that the enabled extensions support the GNOME version in that image, so a Fedora update fails in CI instead of shipping a broken desktop.

## Editions

| Tag | Built on | Updates |
| :--- | :--- | :--- |
| `floatfin:gts` | Bluefin GTS | Weekly |
| `floatfin:stable` | Bluefin Stable | Weekly |
| `floatfin:latest` | Bluefin Latest | Daily |
| `floatite:latest` | Bazzite DX GNOME | Daily |
| `floatfin:latency` | Bluefin Latest | Daily |
| `floatfin-silverblue:gts` | Silverblue 43 | Weekly |
| `floatfin-silverblue:latest` (also `stable`) | Silverblue 44 | Daily |
| `floatfin:budgie` | Budgie Atomic 45 | Weekly |
| `floatfin:macbook` | Bluefin DX Latest | Daily |
| `floatfin:budgie-macbook` | Budgie Atomic 45 | Weekly |

GTS is the slow, tested one. Latest gets things sooner. The Silverblue images are my backup plan: same tooling, Sky Shell and codecs on stock Fedora, one release behind and without a Universal Blue base.

The Budgie image is experimental and will probably become my main desktop later. It keeps the branding, the terminal setup, the wallpapers and `soda`, but not Sky Shell — Budgie is its own desktop. Budgie 10.10 is Wayland-only, so it gets Qt Wayland for Konsole/Dolphin/Kate, the GTK portal for file pickers, `budgie-desktop-view`, `gtklock`, and the codecs. Budgie can't render GNOME's slideshow wallpapers, so it ships the static half of each pair and `soda sky` picks that one for you.

### MacBook

`floatfin:macbook` is the Bluefin image on the latest channel, for 2012-2017 MacBooks. It builds Broadcom's `wl` driver during the image build, for that exact kernel (BCM4331/BCM4360/BCM4352; the newer BCM43602/BCM4350 work with the in-kernel driver), plus the FaceTime HD camera akmod when RPM Fusion has one. It uses S3 suspend and turns off panel self-refresh, which is what stops the Haswell and Broadwell panels flickering. `thermald`, `lm_sensors` and `powertop` are in there because those machines run warm.

If you want Budgie on one of these laptops instead, `floatfin:budgie-macbook` is the same hardware work on the Budgie base: same `wl` module, camera akmod, suspend and thermal settings, built weekly like the other Budgie tag.

Two caveats. The `wl` and `facetimehd` modules aren't signed by Fedora, so Secure Boot has to be off, or you sign them and enrol the key with MOK yourself. And the camera needs its own firmware installed separately, so the driver alone doesn't make it work. T2 Macs are out of scope.

## Install

From any Fedora Atomic or Universal Blue system, swap `latest` for the tag you want:

```bash
sudo bootc switch ghcr.io/floatingskies/floatfin:latest --enforce-container-sigpolicy
systemctl reboot
```

Your home folder is untouched.

## Live ISO

Every so often I build ISOs in GitHub Actions (**Build Live ISOs**). They land on the [releases page](https://github.com/floatingskies/floatfin/releases), named after the Fedora release inside them and the day they were built, so there is nothing that expires. A live ISO is bigger than the 2 GB GitHub allows per asset, so it ships in `.part-` files: join them with `cat`, check the checksum, then write the result to a USB stick. Boot it, choose **Install to Disk**. Secure Boot works on the GNOME and Budgie images; the MacBook image needs it off afterwards for `wl`. The MacBook live session has no Broadcom Wi-Fi, so install over wired or USB tethering.

To build one locally:

```bash
./download-iso.sh floatfin gts
```

## Building it yourself

```bash
./build-image.sh recipes/floatfin-gts.yml
cosign verify --key cosign.pub ghcr.io/floatingskies/floatfin:gts
```

`build-image.sh` uses Podman and the [BlueBuild CLI](https://blue-build.org). If you don't have BlueBuild, just let the Actions workflows build it. BlueBuild fetches recipe schemas from `schema.blue-build.org` first, so a flaky connection fails before anything starts; `BB_SKIP_VALIDATION=1` skips that check for a single local build.

## The latency image

`floatfin:latency` is a tag I keep for testing input and frame delay: kernel settings that favour responsiveness, `preempt=full`, `nowatchdog`, the `latency-performance` profile, and zram with lz4 for small machines. `soda latency` runs cyclictest, `systemd-analyze` and the MangoHud setup and writes the results to `~/soda-latency-<timestamp>.log`. I haven't published before-and-after numbers, so treat the claims as unproven until you measure on your own hardware.

The CachyOS kernel, `ananicy-cpp` and the `scx` schedulers aren't in it. They need packaging, Secure Boot answers and real measurements first. See [ROADMAP.md](ROADMAP.md) for what's actually going on.
