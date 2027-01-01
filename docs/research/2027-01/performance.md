# TorchOS performance: baselines, methodology, proposed targets

Research note, 2027-01-01. **Nothing here was measured on the LG Gram.** Every TorchOS number is from the repo's own
VM verification records or from a calculation I ran against today's Arch repo metadata (method given). Every other
number is from a cited source, with its date, hardware and method. Where a number is my estimate, it says so.
Targets in §6 are proposals until the Gram is measured.

Versions in Arch today (sync DBs, `extra.db` Last-Modified 2027-01-01 14:49 UTC): `linux` 7.3.11, `linux-lts`
6.18.71, `hyprland` 0.57.2, `mesa` 26.3.3, `intel-media-driver` 26.3.5, `power-profiles-daemon` 0.30,
`snapper` 0.13.2, `snap-pac` 3.0.1, `grub-btrfs` 4.14, `turbostat`/`perf`/`cpupower` 7.4.

---

## 1. Baselines

### 1.1 Idle RAM after login

There is **no controlled, current, same-method comparison** of GNOME/Plasma/XFCE/Sway/Hyprland/Niri/COSMIC/LXQt.
What exists:

| Source (date) | Hardware / setup | Method | Numbers | Comparability |
|---|---|---|---|---|
| [Fedora Magazine, "Fedora Desktops – Memory Footprints"](https://fedoramagazine.org/fedora-desktops-memory-footprints/) (2019-12-04) | KVM VM, 1 vCPU, 4 GB, Fedora 31 default installs | `free -m` "used" 5 min after login, 3 terminals open, single run | LXDE 318 MB, LXQt 391, XFCE 448, MATE 465, GNOME 612, Cinnamon 624, Plasma 733 (akonadi running) | Best-documented method, but 7 years old, X11 era, VM, 4 GB |
| The Linux Experiment, via [EndeavourOS forum](https://forum.endeavouros.com/t/linux-des-resource-usage-compared/70060) (2025-04-10; [video](https://tilvids.com/w/1UNhiUTd7sNnwQvBHC3P5k)) | Slimbook Evo 14 (Ryzen 7 8845HS), Fedora 42 beta + each DE | Tool and conditions not stated | XFCE 1360 MiB, LXQt 1370, Budgie 1450, Cinnamon 1890, COSMIC 1970, GNOME 2100, Plasma 2670 | Method unknown; forum users report much lower on Arch. Rank order only |
| [Botmonster, COSMIC 1.0 month review](https://botmonster.com/self-hosting/cosmic-desktop-1-0-daily-driving-system76-rust-de/) (2026-06-23) | ThinkPad P14s Gen 5 (Ryzen 7 PRO 8840HS, 32 GB), kernel 6.12, Mesa 25.0, fresh installs | "Idle RAM after login, no apps", tool not named | COSMIC ~880 MB, GNOME 50 ~1.35 GB (GNOME includes at-spi/orca-preload, ~120 MB) | Newest paired number; single run, tool unknown |
| [Starry Hope, Omarchy on 4 GB](https://www.starryhope.com/minipcs/omarchy-4gb-ram-windows-memory-shortage/) (2026-12-09) | GMKtec G2 (Intel N100, 12 GB), Omarchy 4.5 | 5 min after fresh start, terminal open, tool not named | 2.55 GB used; Omarchy shell ~345 MB, Hyprland ~150 MB | Closest architecture to TorchOS (Hyprland + Omarchy-style session) |
| [The Register](https://www.theregister.com/2025/12/22/popos_2404_cosmic_epoch_1/) (2025-12-22) | Pop!_OS 24.04, COSMIC Epoch 1 | `htop` | 1.6 GB at idle (search snippet; article not read in full) | Anecdotal |
| [moddedbear, "Trying Hyprland"](https://moddedbear.com/trying-hyprland/) (2023-04-03) | Not stated | Not stated | Hyprland "just below 200M", "about double Sway's" | Anecdote; Hyprland 2023 |

Nothing found for Niri with a number. Conclusion: TorchOS must measure GNOME/Plasma/Sway/Niri itself on the Gram
under one protocol (§3.3); published figures only give rough ordering (XFCE/LXQt < COSMIC < GNOME < Plasma).

### 1.2 Idle power and battery life

| Source (date) | Hardware / OS | Method | Numbers |
|---|---|---|---|
| [Notebookcheck, LG Gram 14Z90P review](https://www.notebookcheck.net/LG-Gram-14Z90P-in-review-Superior-endurance-and-finally-more-performance.541046.0.html) (2021-05-21) | Gram 14Z90P-G.AA79G, **i7-1165G7**, 72 Wh, 1920×1200 IPS 60 Hz, Windows 10 | Whole-laptop draw at the adapter; standard NBC battery scripts | Idle 2.5 / 5.3 / 9.5 W (min/avg/max); standby 0.55 W. Runtimes: Wi-Fi browsing 14 h 14 min; Big Buck Bunny H.264 1080p 19 h 9 min; idle (no WLAN, min brightness) 48 h 45 min; load 3 h 39 min |
| Same review, comparison table | Gram 14Z90N (i7-1065G7); Asus ExpertBook B9 (i7-1165G7); Yoga Slim 7i Carbon (i7-1165G7) | Same | Idle min/avg/max: 2.6/5.9/8.0; 3.4/4.9/5.9; 4.3/7.1/9.8 W |
| Derived from the row above (my arithmetic, not NBC's) | 72 Wh ÷ runtime | Assumes full usable capacity | Wi-Fi browsing ≈ 5.1 W average; H.264 playback ≈ 3.8 W average (Windows) |
| [Framework "Linux battery life tuning" wiki post](https://community.frame.work/t/tracking-linux-battery-life-tuning/6665/1.md) (created 2021-09-13) | Framework 13, 11th gen (i5-1135G7 named for the Wi-Fi test), Linux 5.13–5.14 era | Battery discharge; conditions listed | 2.5 W with `powertop --auto-tune` + `PCIE_ASPM_ON_BAT=powersupersave` + lowest brightness; 3–4 W without ASPM; kernel 5.13 ~0.5 W below 5.12; Wi-Fi powersave saved 1.0–1.5 W (Atheros card) |
| [Framework "Issues with power usage"](https://community.frame.work/t/issues-with-power-usage/12261.md) (2021-12-14 → 2022-01-18) | Framework 11th gen, Arch, `linux-zen` 5.15.7 | `powertop` + battery drain | 7–8 W idle untuned; ~5 W after switching to stock `linux` (reached C8) |
| [Phoronix, Tiger Lake on Linux 5.10](https://www.phoronix.com/news/Intel-Tiger-Lake-Linux-5.10) / [XPS 13 9310 review](https://www.phoronix.com/review/intel-tigerlake-linux) (2020) | Dell XPS 13 9310, i7-1165G7 | RAPL package power | ~19–21 W average during benchmarks, 46 W peak; idle RAPL ~0.5 W lower on 5.10 (HOBL) — no absolute idle figure |
| [Botmonster](https://botmonster.com/self-hosting/cosmic-desktop-1-0-daily-driving-system76-rust-de/) (2026-06-23) | P14s Gen 5 (AMD), 50 % brightness | Method not stated | Idle: COSMIC ~4.1 W, GNOME 50 ~4.6 W |
| [Dedoimedo, Plasma 6.4 Wayland vs X11](https://dedoimedo.com/computers/plasma-6-4-performance-wayland-x11-power-cpu-kernel.html) (2025-07-04) | AMD iGPU laptop (model unclear) | `powertop` discharge, 3×5 samples of 20 s | Wayland 6.05–6.09 W, X11 5.67–5.87 W |
| Phoronix via [forum](https://www.phoronix.com/forums/forum/linux-graphics-x-org-drivers/wayland-display-server/1298046-gnome-s-wayland-session-shows-potential-for-better-battery-life-than-with-x-org?p=1298056) (~2022) | ThinkPad T14s Gen 2 **AMD** 5850U, Ubuntu 21.10 | Mixed workload | GNOME Wayland ~3 W below X.Org |
| [The Linux Experiment](https://forum.endeavouros.com/t/linux-des-resource-usage-compared/70060) (2025) | Ryzen 8845HS | Firefox video loop | ~12 %/h for GNOME, Plasma, COSMIC, LXQt, XFCE; ~18 %/h Cinnamon, Budgie |

No controlled per-compositor power comparison (Hyprland vs Sway vs Niri) on Tiger Lake exists; the only
Hyprland-specific reports I found are NVIDIA-hybrid battery complaints and anecdotes. LG's own claim for the
i5 14Z90P is 17–18.5 h ([Notebookcheck spec page](https://www.notebookcheck.net/LG-Gram-14Z90P-G-AP55G.570836.0.html)),
a manufacturer number. **Which Gram model the owner has, and its battery (`energy_full_design`), is unknown** —
14Z90P is 72 Wh; the 16"/17" models differ.

Standby reference: Microsoft's [Modern Standby Duration Test](https://learn.microsoft.com/en-us/windows-hardware/test/hlk/testref/36463e42-7d6e-408e-933f-dbf56ea41e65)
(page updated 2022-05-18) recommends draining **≤ 5 % of design capacity over 16 h** idle standby. For 72 Wh that
is 3.6 Wh / 16 h ≈ 0.23 W average (my arithmetic). For contrast, an i7-1165G7 laptop whose s2idle did not reach
low power lost ~10 % battery per hour ([Launchpad 1906102](https://bugs.launchpad.net/bugs/1906102), 2020-11).

### 1.3 Boot time

| Source (date) | Hardware | firmware / loader / kernel / initrd / userspace = total |
|---|---|---|
| [EndeavourOS "Slow startup"](https://forum.endeavouros.com/t/slow-startup/39247.md) (2023-04-03) | i7-1165G7 laptop | 6.55 / 6.90 / 5.53 / — / 15.33 = 34.3 s — a **pathological** case (4.5 s NVMe device wait, 4.4 s modules-load, firewalld); resolved itself |
| [Fedora 44 boot optimisation thread](https://discussion.fedoraproject.org/t/my-fedora-44-boot-optimization-experience-39s-to-23s-on-a-thinkbook-16-2025/205551) (2026-10-20) | ThinkBook 16+ 2025, Core Ultra 9 285H, GNOME | before 6.97 / 14.96 / 0.59 / 4.14 / 12.23 = 38.9 s; after 7.27 / 2.91 / 0.54 / 4.62 / 7.47 = 22.8 s (PXE off in BIOS, NFS client off, GRUB `gfxterm`); `NetworkManager-wait-online` 3.3–6.2 s |
| [openSUSE Kubic "2.5 seconds"](https://kubic.opensuse.org/blog/2020-02-04-quickboot) (2020-02-04) | KVM VM, textmode server | 26 s → 2.4 s (NetworkManager instead of wicked, no Plymouth, no initrd, RAID6 benchmark off); single runs; not a desktop |
| [Phoronix 11-distro boot comparison](https://www.phoronix.com/review/11-linux-boot) (2017) | one desktop, Linux 4.14 | Method worth copying: third boot's `systemd-analyze` time via PTS |

Takeaways: on laptops **firmware + loader** (outside the distro's userspace) are often 7–20 s, and userspace
dominates what the distro controls. Arch's `linux` config has `# CONFIG_RAID6_PQ_BENCHMARK is not set`
(checked in [config.x86_64](https://gitlab.archlinux.org/archlinux/packaging/packages/linux/-/raw/main/config.x86_64)
today), so the Kubic RAID6 saving does not apply. TorchOS ships `GRUB_TIMEOUT: 5` with a visible menu
(`image/calamares/etc/calamares/modules/grubcfg.conf`), which adds ~5 s to "loader" on every boot.

### 1.4 Latency: input, launcher, login

| Source (date) | Setup | Numbers |
|---|---|---|
| [mort, "Wayland input latency"](https://mort.coffee/home/wayland-input-latency/) (2025-01-26) | 240 fps phone camera, 145 Hz monitor, Ryzen 5950X/RX 7900XT, Fedora 41 GNOME 47, 16 flicks each | Cursor motion-to-photon: X11 16.7 ms avg, Wayland 23.2 ms avg (+~1 refresh) |
| [Marco Nett click2photon](https://marco-nett.de/blog/measuring-input-latency-on-linux-x11-vs-wayland-vrr-dxvk/), summarised by [It's FOSS](https://itsfoss.com/news/x11-vs-wayland-input-latency/) (2026-07-16) | Light-sensor + USB click injector, RTX 4070S, 500 Hz OLED, CachyOS, 300 clicks/config | Medians 4.21–4.93 ms across X11/Wayland/VRR; XWayland +3.13 ms over native Wayland |
| [mstoeckl/latencytool](https://github.com/mstoeckl/latencytool) | USB camera feedback loop, 60 Hz laptop panel | X11 no compositor ~25–30 ms, kwin_wayland ~45 ms, sway ~47 ms round trip (author's figures) |
| [tofi README](https://github.com/philj56/tofi) | Launch → Sway reports window on screen, mean of 10 | Tuned, Ryzen 5600U, dmenu/dos themes: 4.0–6.7 ms on AC, 6.0–12.3 ms on battery (2.6–8.1 ms with `--late-keyboard-init`); fullscreen 13–28 ms. Untuned "not really any faster than its alternatives". Fontconfig lookup with ~10 000 fonts cost ~120 ms on battery |

No published wofi, Waybar, or "greeter → usable Hyprland desktop" timings were found. Fonts matter for TorchOS:
the default set installs 648 MiB of fonts (§1.5), and wofi renders through Pango/fontconfig.

### 1.5 TorchOS's own numbers so far

From the repo (all VM, test-key builds):

| What | Value | Where |
|---|---|---|
| ISO build (mkarchiso in a container) | 683 s dev, 645 s RC | `docs/verification/2026-11-04-install-correctness-vm.md` (native Linux host, 8 CPUs, 7.4 GiB) |
| Calamares erase-disk install | 166 s (176 s run 1); ~5 min under WSL2, ~18 min when Windows was short of RAM | same file; `docs/handoff.md` §3 |
| `torch-target-setup` / `torch-target-verify` | ~53 s / ~3 s during install; verify on installed system 2.4 s cold, 1.6 s warm | same file |
| Boot to `graphical.target` | ~1 min 45 s under WSL2 nested virt + software GL (not a performance number) | `docs/handoff.md` §3 |
| Initramfs | default image ~14 MB, **fallback ~215 MB** (kernel "freed 219 632 K initrd") | install-correctness verification |

New calculation (this note): installed size (`%ISIZE%`, what `pacman -Qi` reports, uncompressed, before Btrfs
compression) of the manifests' dependency closure, resolved against today's Arch sync DBs. Script:
[`scripts/footprint.py`](scripts/footprint.py), output
[`scripts/footprint-2027-01-01.txt`](scripts/footprint-2027-01-01.txt). Hard depends only; provider choice
approximates pacman's; excludes torch-* packages, generated files (initramfs, caches, pacman DB) and the package cache.

| Set | Packages | Installed size |
|---|---|---|
| Default install (base + desktop + hardware) | 669 | **4.56 GiB** |
| + personal / development / creative / compatibility | +53 / +59 / +51 / +89 | +0.56 / +1.53 / +0.67 / +1.35 GiB |
| Everything | 909 | 8.67 GiB |

Largest in the default set: firefox 308 MiB, noto-fonts-cjk 299, **ttf-jetbrains-mono-nerd 232**, linux-lts 156,
linux 152, llvm-libs 148, qt6-declarative 136. By category: fonts 648 MiB, linux-firmware-* 385 MiB, two kernels
308 MiB (+ ~460 MB of initramfs in `/boot`, mostly the two fallback images), qt6 226 MiB, qt5 108 MiB.

---

## 2. Tiger Lake / Iris Xe notes

**Driver: stay on i915.** Mainline `xe_pci.c` `tgl_desc` has `.require_force_probe = true` (checked in
[torvalds/linux master](https://github.com/torvalds/linux/blob/master/drivers/gpu/drm/xe/xe_pci.c), which is 7.4
today). The Xe merge plan says support for these platforms "will be forever experimental and dependent on the usage
of force_probe" ([docs.kernel.org 6.6](https://docs.kernel.org/6.6/gpu/rfc/xe.html)). nixos-hardware removed Xe
as a TGL default in Jan 2025 ([issue 1278](https://github.com/NixOS/nixos-hardware/issues/1278)). Matches
TorchOS's locked decision.

**GuC/HuC: off by default on TGL.** `uc_expand_default_options()` in
[`intel_uc.c`](https://github.com/torvalds/linux/blob/master/drivers/gpu/drm/i915/gt/uc/intel_uc.c) sets
`enable_guc = 0` for `IS_TIGERLAKE` ("Don't enable GuC/HuC on older Gen12 platforms"). HuC is needed for
low-power *encode* bitrate control, not decode ([intel/media-driver README](https://github.com/intel/media-driver)).
So video decode is unaffected; `i915.enable_guc=2` (HuC load) is only worth an experiment if screen recording /
encode matters.

**PSR/PSR2.** `enable_psr`, `enable_fbc`, `enable_dc`, `enable_panel_replay` all default to "per-chip/auto"
([`intel_display_params.c`](https://github.com/torvalds/linux/blob/master/drivers/gpu/drm/i915/display/intel_display_params.c)).
History on TGL: PSR caused short freezes on the XPS 13 9310 ([drm/intel#3496](https://gitlab.freedesktop.org/drm/intel/-/issues/3496));
PSR2 selective fetch was disabled for all TGL steppings in 2022 after severe flicker on the X1 Carbon Gen 9
([patch](https://lore.kernel.org/all/20220207213923.3605-1-lyude@redhat.com/T/)). In today's `intel_psr.c` I found
no TGL-specific selective-fetch exclusion (`HAS_PSR2_SEL_FETCH` is `DISPLAY_VER >= 12`), so current behaviour on the
Gram's panel must be read, not assumed: `/sys/kernel/debug/dri/0/i915_edp_psr_status`. PSR matters for power: the
Framework guide reports TGL reaches C8 with PSR off and C9/C10 with it on. **Do not ship `i915.enable_psr=0`
pre-emptively;** keep it as a documented fix if the Gram flickers or freezes.

**Video decode.** `intel-media-driver` (iHD) covers TGL, with HEVC/VP9 and AV1 (Gen12+) decode
([media-driver README](https://github.com/intel/media-driver), [AV1 since 20.3](https://github.com/intel/media-driver/releases/tag/intel-media-20.3.0)).
Firefox uses VA-API by default on Intel/AMD ([Fedora wiki](https://fedoraproject.org/wiki/Firefox_Hardware_acceleration)).
One old test measured ~1 W saved by VA-API during browser playback ([Linux Magazine](https://www.linux-magazine.com/Online/Features/Firefox-VA-API-Integration/(offset)/3)).
TorchOS also installs `libva-intel-driver` (legacy i965), which I believe does not cover Gen12; `vainfo` will show
which driver loads.

**C-states and S0ix.** turbostat reports `Pkg%pc2…pc10`, `CPU%LPI` and `SYS%LPI`; in the
[turbostat source](https://github.com/torvalds/linux/blob/master/tools/power/x86/turbostat/turbostat.c) these read
`/sys/devices/system/cpu/cpuidle/low_power_idle_{cpu,system}_residency_us` (fallback
`/sys/kernel/debug/pmc_core/slp_s0_residency_usec`). TGL introduced S0ix sub-states S0i2.0–S0i3.4
(`pmc_core/substate_residencies`, [patch](https://lkml.iu.edu/hypermail/linux/kernel/2002.0/02551.html)). Intel's
[S0ixSelftestTool](https://github.com/intel/S0ixSelftestTool) checks runtime PC10 (`-r on|off`) and s2idle S0ix
(`-s`); it needs Secure Boot off. TGL is an S0ix (s2idle) platform; a Canonical kernel engineer doubted TGL supports
S3 at all ([Launchpad 1906102](https://bugs.launchpad.net/bugs/1906102)). Check `/sys/power/mem_sleep` on the Gram. Framework users needed `nvme.noacpi=1` to reach PC10 after suspend — a
board-specific workaround, not something to copy without a measurement.

**thermald.** Gained TGL support in 2.4.1 ([Launchpad 1908471](https://bugs.launchpad.net/intel/+bug/1908471));
Phoronix argued it matters on TGL laptops ([review title](https://www.phoronix.com/review/intel-thermald-tgl); page
returned 403, not read). TorchOS does not install it. A/B candidate (sustained performance, skin temperature).

**Power daemons.** PPD 0.30 is TorchOS's choice. On the Gram there is **no ACPI `platform_profile`**: the
[`lg-laptop` driver](https://github.com/torvalds/linux/blob/master/drivers/platform/x86/lg-laptop.c) exposes
`fan_mode` (Optimal/Silent/Performance), `reader_mode`, `fn_lock`, and a battery limit
(`/sys/class/power_supply/CMB0/charge_control_end_threshold`, 80 or 100, **reset to 100 at boot**,
[docs](https://github.com/torvalds/linux/blob/master/Documentation/admin-guide/laptops/lg-laptop.rst)), but no
platform profile. So PPD will drive only intel_pstate EPP there. TLP claims an advantage at idle and gives no numbers
([TLP FAQ](https://linrunner.de/tlp/faq/ppd.html), updated 2026-12-29). Fedora 44's tuned-ppd cost ~19 % geomean on
Panther Lake until switched to PPD ([Phoronix](https://www.phoronix.com/review/fedora-pantherlake-thermald-tuned),
[summary](https://www.comss.ru/page.php?id=21569)). Keep PPD; test TLP only as a measured experiment. The [Hyprland
wiki performance page](https://wiki.hyprland.org/configuring/performance) notes aggressive TLP GPU minimum-frequency
defaults can cause stutter on Intel iGPUs.

**Kernel configs (checked today).** `linux`: `CONFIG_HZ=1000`, `PREEMPT_DYNAMIC`, `SCHED_CLASS_EXT=y`.
`linux-lts`: `CONFIG_HZ=300`, `PREEMPT_VOLUNTARY`. **Both have `CONFIG_ZSWAP_DEFAULT_ON=y`**, and TorchOS enables
zram swap without disabling zswap (no `zswap` anywhere in the repo). zswap then caches in front of zram; Arch's own
infrastructure disables zswap when it uses zram
([archlinux/infrastructure!458](https://gitlab.archlinux.org/archlinux/infrastructure/-/merge_requests/458)).
Verify with `cat /sys/module/zswap/parameters/enabled`; likely fix is `zswap.enabled=0`. Low effort, but measure
under memory pressure before claiming a benefit.

**Hyprland knobs** ([config options](https://wiki.hypr.land/configuring/core/config-options/), updated 2026-12-19):

| Option | Default | TorchOS | Note |
|---|---|---|---|
| `misc:vfr` | true | default | "Heavily recommended to leave enabled to conserve resources" |
| `debug:overlay` | false | — | "Disable VFR for accurate results" — so it cannot measure idle behaviour |
| `render:direct_scanout` | 0 | default | 2 = auto for content-type "game"; known black-screen bugs ([#14843](https://github.com/hyprwm/Hyprland/discussions/14843)) |
| `decoration:blur:enabled` / `shadow:enabled` | true / true | not overridden (`hyprland.lua` sets only rounding) | Wiki calls them "fancy but battery hungry". A/B candidate |
| `animations:enabled` | true | true | A/B for frame pacing, not power |
| `misc:render_unfocused_fps` | 15 | default | |
| `render:new_render_scheduling` | false | default | "triple buffering when needed, improves FPS on underpowered devices" — test on Iris Xe |
| `misc:vrr` | 0 | default | Gram panel is 60 Hz; irrelevant |

Known watch-list items from `docs/research/distro-hyprland-intel.md`: i915 lid-suspend panel wedge on
Hyprland/aquamarine, and GPU render activity tied to cursor movement.

---

## 3. Methodology (commands)

### 3.0 Rules for every measurement

Borrowed from the owner's VCTS evaluation conventions (a private repository): keep raw output with command, environment and commit; write the
threshold **before** measuring; "not measured" is not zero; compare against another system only in a matching
configuration.

Record per run (a `torch bench env` could print this): date, commit, kernel, Mesa, Hyprland, BIOS version
(`/sys/class/dmi/id/bios_version`), microcode, PPD profile, AC/battery, battery %, backlight raw value
(`brightnessctl g`), Wi-Fi AP and BT state, refresh rate, ambient temperature, uptime.

Standard idle state: fresh boot, log in, **wait 5 min** (Fedora Magazine's settle time), no user apps, hypridle
inhibited so the screen stays on, screen content static, Wi-Fi connected to the same AP, BT off (or on, consistently),
on battery for ≥ 10 min before power readings, battery between 90 % and 30 %. Report median and min/max (or IQR) of
N runs; N ≥ 5 for timings, ≥ 3 for power windows. Warm = immediately repeated; cold = after reboot, or after
`sync; echo 3 > /proc/sys/vm/drop_caches` (state which).

### 3.1 Boot

```sh
systemd-analyze                         # firmware/loader only appear if the loader implements the Boot Loader Interface
systemd-analyze blame | head -20
systemd-analyze critical-chain graphical.target
systemd-analyze plot > boot.svg
journalctl -b -o short-monotonic | grep -m1 'Reached target.*Graphical'
```
N = 10 cold boots (power off, not reboot, for firmware numbers). Report GRUB timeout separately: either set
`GRUB_TIMEOUT=0`/hidden for the measurement runs or subtract it. If `(firmware)`/`(loader)` are missing, time
power-button → GRUB → greeter with a phone camera (240 fps slow-mo is plenty).

### 3.2 Greeter → usable desktop

Define "usable" = Waybar mapped **and** a terminal opened by keybind accepts input. Both clocks below are
CLOCK_MONOTONIC (journal `short-monotonic` uses it too):

1. t0: `journalctl -b -o short-monotonic | grep 'pam_unix(greetd:session): session opened'`.
2. A probe autostarted first in `hl.on("hyprland.start")` connects to
   `$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock` and logs `time.monotonic()` for each event;
   `openlayer>>waybar` is t1 (events per the [IPC page](https://wiki.hypr.land/ipc/)).
3. The probe injects the terminal keybind with `ydotool` (needs `ydotoold` with `/dev/uinput` access; input goes
   through libinput like a real key) and
   waits for `openwindow>>…,kitty,…` = t2.

Report t1−t0 and t2−t0, N = 10 cold logins. Caveat: "mapped" is the compositor accepting the first buffer; scanout is
≥ 1 refresh later. Validate a few runs with the camera.

### 3.3 Idle RAM

System level, 5 min after login:
```sh
awk '/MemTotal|MemAvailable|Shmem:|Slab|SwapTotal|SwapFree/' /proc/meminfo   # "used" = MemTotal - MemAvailable
zramctl; cat /sys/module/zswap/parameters/enabled
```
Per process, PSS (smem and ps_mem are **not** in the official repos; read the kernel directly, root for other users):
```sh
for p in /proc/[0-9]*; do
  [ -r $p/smaps_rollup ] && awk -v c="$(cat $p/comm)" '/^Pss:/{print $2, c}' $p/smaps_rollup
done 2>/dev/null | awk '{s[$2]+=$1} END {for (k in s) printf "%8.1f MiB  %s\n", s[k]/1024, k}' | sort -rn | head -30
```
Also record i915 GEM usage (`/sys/kernel/debug/dri/0/i915_gem_objects`, root); iGPU buffers live in system RAM
(`Shmem`). Comparison runs: install GNOME, Plasma, Sway and Niri side by side on the same Gram (or use their live
ISOs, noting live sessions use more RAM — Fedora Magazine's author observed this) and run the identical script.

### 3.4 Idle CPU and wakeups
```sh
pidstat -u -w 60 1            # sysstat: per-process %CPU and context switches over 60 s
powertop --time=60 --csv=idle.csv   # wakeups/s per process and device (estimates; not a power meter)
turbostat --quiet --show Busy%,Bzy_MHz,PkgWatt,GFXWatt,CorWatt,Pkg%pc2,Pkg%pc6,Pkg%pc8,Pkg%pc10,CPU%LPI,SYS%LPI,GFX%rc6 \
          --interval 10 --num_iterations 30
intel_gpu_top -o gpu.txt -s 1000     # intel-gpu-tools: RC6 %, render/video engine busy
```
With VFR on and a static screen, Hyprland should produce no frames; any periodic CPU is a timer or poll to explain
(Waybar's clock, network module intervals, `cliphist` watchers, `torch-welcome`).

### 3.5 Power, C-states, display
```sh
turbostat --quiet --Summary --show PkgWatt,GFXWatt,Pkg%pc8,Pkg%pc10,SYS%LPI sleep 300   # package only (RAPL)
cat /sys/class/power_supply/CMB0/{energy_now,power_now,energy_full,energy_full_design}   # µWh / µW; name from lg-laptop docs
cat /sys/kernel/debug/dri/0/i915_edp_psr_status /sys/kernel/debug/dri/0/i915_fbc_status /sys/kernel/debug/dri/0/i915_dmc_info
./s0ix-selftest-tool.sh -r on      # Intel tool: runtime PC10 with screen on
```
System power = ΔE/Δt from `energy_now` over ≥ 10 min windows (more reliable than instantaneous `power_now`; if the
battery exposes `charge_now`/`current_now` instead, multiply by `voltage_now`).
RAPL excludes panel, SSD, Wi-Fi and board; report both. Powertop's per-device watts are estimates.

### 3.6 Battery rundown

Model on ChromeOS `power_LoadTest` (hourly iterations of browsing/video until empty, battery only;
[autotest](https://chromium.googlesource.com/chromiumos/third_party/autotest/+/master/client/site_tests/power_LoadTest))
and Notebookcheck's Wi-Fi test (browser loads changing pages at 150 nits;
[example](https://www.notebookcheck.net/Office-laptops-2026-compared-this-should-be-the-standard-battery-life-today.1322802.0.html)).
Without a luminance meter, fix a backlight raw value and record it. Three loads: (a) static idle desktop,
(b) scripted Firefox page loop every 30 s, (c) 1080p H.264 and VP9 local playback in mpv/Firefox with VA-API
confirmed in `intel_gpu_top` (Video engine busy). Log `energy_now` every 60 s; stop at 10 %; report average W and
extrapolated hours from `energy_full`. One full run per config; use 1–2 h partial runs for A/B (ChromeOS warns short
runs are not valid battery-life estimates).

Suspend: 20 cycles (lid + idle) and one overnight s2idle; read `SYS%LPI` / `slp_s0_residency_usec` before and after,
and `energy_now` drop; compute % of design capacity per 16 h.

### 3.7 Launcher and app latency

Key → launcher mapped: `ydotool key` for SUPER+D, then wait for `openlayer>>wofi` on socket2 (wofi is a
layer-shell surface). 30 runs warm, 10 cold (drop caches). Repeat with `fc-list | wc -l` recorded, and once with a
minimal font set, to test the tofi font-lookup finding. App start: `hyprctl dispatch exec kitty` → `openwindow`
event; same for nautilus and firefox. End-to-end check: 240 fps camera on keyboard + screen, 16+ samples (mort's
method). CLIs: `hyperfine --warmup 3 --runs 20 'torch status' 'torch doctor'` and `--prepare 'sync; echo 3 >
/proc/sys/vm/drop_caches'` for cold. Startup breakdown when something is slow: `strace -f -r -e trace=openat,connect`
or `perf trace`.

### 3.8 Frame pacing

- `weston-presentation-shm` (shipped in Arch's `weston` package) under Hyprland: requests presentation-time
  feedback per frame; look at the distribution of presented intervals (check `--help` for the modes).
- Scripted animation workload: loop `hyprctl dispatch` workspace switches and window open/close for 60 s while a
  presentation-feedback client records timestamps; metric = share of frame intervals > 1.5 × refresh period.
- `debug:overlay` with `vfr=false` for compositor frame-time only (not idle).
- `intel_gpu_top` for render busy and frequency; MangoHud only for client (app/game) frame times.
- Compare battery vs AC and PPD power-saver vs balanced: the Intel iGPU's frequency floor is where stutter appears.

### 3.9 Disk footprint
```sh
pacman -Qi | awk -F': ' '/^Installed Size/{split($2,a," "); u=a[2]; m=(u=="GiB")?1024:(u=="MiB")?1:(u=="KiB")?1/1024:1/1048576; s+=a[1]*m} END{printf "%.0f MiB\n", s}'
compsize -x /                      # on-disk vs uncompressed for @ (zstd:1)
btrfs filesystem usage /
du -sh /boot /var/cache/pacman/pkg /var/log; ls -l /boot/initramfs-*
```
The installed-size calculation in §1.5 can run in CI against the manifests to catch growth before an ISO exists.

### 3.10 Snapshot and update overhead

- Per transaction A/B (VM for counts, Gram NVMe for time): `time pacman -S --noconfirm <pkg>` vs
  `time SNAP_PAC_SKIP=y pacman -S …` ([snap-pac config](https://barnettphd.com/snap-pac/configuration.html)),
  N = 10 each, same package, reinstall.
- grub-btrfs regeneration: `time /etc/grub.d/41_snapshots-btrfs > /dev/null` at 2, 10, 20 snapshots;
  `journalctl -u grub-btrfsd` shows each triggered run.
- Full update duration (`torch update`) split into download / transaction / hooks (mkinitcpio, snapshots, grub):
  `pacman` log timestamps plus `journalctl -u torchd`.
- Space per retained snapshot without quotas: `btrfs filesystem du -s /.snapshots/*/snapshot` (Exclusive column;
  slow, walks extents), before and after an update and after `snapper cleanup number`.

### 3.11 Build and install time
`hyperfine --runs 3 --prepare 'cargo clean' 'cargo build --release'` for `torch/`; ISO build with a pre-filled
pacman cache (separates download from build) and with an empty one; install time from Calamares log timestamps
(`torch-target-setup` already logs steps). Record host CPU/RAM/disk — these are host-relative CI metrics.

---

## 4. VM vs real hardware

| Metric | KVM VM | TCG (no KVM, e.g. this cloud session) | Notes |
|---|---|---|---|
| Functional behaviour, unit ordering, service failures | Yes | Yes, slowly | |
| Boot: `blame`/`critical-chain` regressions | Relative, same host/config | No | OVMF ≠ real firmware; virtio-blk ≠ NVMe |
| Boot/login absolute times | No | No | WSL nested: 1 min 45 s — meaningless for the Gram |
| Per-process PSS of non-GPU processes | Roughly transferable | Roughly | Same binaries and config |
| System "used" RAM, compositor RSS | No | No | llvmpipe/virtio-gpu vs i915; kernel drivers differ |
| Idle CPU / wakeups | Catches polling bugs; compositor CPU inflated by software GL | Only polling bugs | |
| Power, RAPL, C-states, PSR, S0ix, suspend drain, battery | **No** | No | QEMU's virtual RAPL MSRs only apportion host package energy by vCPU time ([QEMU RAPL spec](https://qemu.readthedocs.io/en/master/specs/rapl-msr.html)) |
| Input/launcher latency, frame pacing | No | No | Virtual display, VNC, software GL |
| Disk footprint, compression ratio | **Yes** | Yes | Identical packages |
| Snapshot counts, space, grub-btrfs correctness | Yes | Yes | |
| Snapshot/update timing | Indicative only | No | qcow2 + host page cache distort commit/fsync cost |
| Build/install time | As a fixed-host CI trend | No | |

---

## 5. Snapshot overhead: what is known

- **No published measurement of snap-pac's per-transaction cost** was found. Mechanism: a pre and a post
  `snapper create` per pacman transaction ([snap-pac](https://barnettphd.com/snap-pac/examples.html)); on TorchOS each
  snapshot also wakes `grub-btrfsd`, which reruns `41_snapshots-btrfs` on every change in `/.snapshots`
  ([grub-btrfsd(8)](https://man.archlinux.org/man/grub-btrfsd.8.en)), so one transaction costs two snapshots and about
  two menu regenerations. `torch kernel add` adds its own important checkpoint first (`torchd/src/ops/kernel.rs`).
- **Btrfs snapshot creation** itself is cheap but implies a transaction commit with delalloc flush. A linux-btrfs
  thread (2021, summarised by search; lore returned 403 so I did not read it) reported a few ms for the first
  snapshot under an fio load, with Qu Wenruo putting the real snapshot overhead at ~0.02 s, and much longer times as
  snapshot count grew into the hundreds under that write load. Treat as indicative.
- **Quotas**: the btrfs docs say qgroups "can slow down transaction commits and lead to unacceptable latencies,
  especially in cases where snapshots scale up" ([Qgroups](https://btrfs.readthedocs.io/en/latest/Qgroups.html)).
  Simple quotas (kernel 6.7+, [Oracle](https://blogs.oracle.com/linux/btrfs-qgroup-quota-vs-simple-quota)) avoid the
  global accounting but do not report shared vs exclusive, so they cannot answer "how much does this snapshot cost".
  openSUSE 16.0 users report hourly qgroup rescans slowing systems
  ([forum](https://forums.opensuse.org/t/after-updating-to-opensuse-16-0-snapper-triggers-an-hourly-btrfs-qgroup-rescan-that-severly-slows-down-my-system/195669)).
  TorchOS keeps quotas off (`0003-recovery-integrity.md`); that is consistent with the evidence. The cost is that
  Snapper's `SPACE_LIMIT` cleanup is unavailable and space per snapshot must be computed (`btrfs filesystem du`).
- **Cleanup I/O**: openSUSE's [Snapper FAQ](https://en.opensuse.org/openSUSE:Snapper_FAQ) warns daily cleanup of
  empty pre/post pairs can cause high I/O. TorchOS bounds counts (`NUMBER_LIMIT=10`, `NUMBER_LIMIT_IMPORTANT=6`).
- **grub-btrfs at scale**: default `GRUB_BTRFS_LIMIT=50` ([grub-btrfs(8)](https://man.archlinux.org/man/grub-btrfs.8.en));
  a Manjaro report of 200+ duplicated blocks slowing GRUB ([forum](https://forum.manjaro.org/t/bug-grub-creates-many-duplicate-comments-in-grub-cfg-when-running-update-grub/139102)).
  TorchOS's ≤ 16 snapshots should be small; measure it.
- **Hidden update cost**: every kernel update rebuilds four initramfs images (two kernels × default + fallback);
  the fallback images are ~215 MB each. This is probably a larger share of update time and of `/boot` + snapshot
  space than snap-pac itself — a hypothesis to measure, not a finding.

---

## 6. Proposed targets (proposals until measured on the Gram)

"Primary" targets are relative: TorchOS vs other desktops on **the same Gram, same protocol**. Absolute numbers are
provisional and derived as stated.

| Metric | What comparable systems measured | Proposed TorchOS target | How measured |
|---|---|---|---|
| Idle RAM, system used (5 min after login, 16 GB) | COSMIC ~880 MB, GNOME 50 ~1.35 GB (2026, P14s); Omarchy 4.5 2.55 GB with terminal (2026, N100); Fedora 31 VM: XFCE 448 MB, GNOME 612 MB (2019) | Primary: below GNOME and Plasma on the Gram. Provisional: ≤ 1.0 GB (COSMIC-class) | §3.3 `MemTotal − MemAvailable`, N = 5 boots |
| Idle RAM, TorchOS session processes (PSS) | Omarchy: shell ~345 MB + Hyprland ~150 MB | ≤ 350 MB total for Hyprland + Waybar + mako + swayosd + hypridle + hyprpaper + portals + polkit agent + fcitx5 + torch-welcome (estimate: Omarchy's figure minus its heavier shell) | §3.3 PSS script |
| Idle CPU, static screen | Not published for Hyprland on TGL | Session processes ≤ 0.5 % of one core averaged over 5 min; no process waking > 10×/s without a written reason (engineering estimate, not from data) | §3.4 `pidstat`, `powertop` |
| Runtime package C-state, screen on | Framework TGL: PSR on → C9/C10; PSR off → C8 | Intel `s0ix-selftest-tool -r on` reports PC10 reached; report Pkg%pc10 | §3.5 |
| Idle system power, screen on, Wi-Fi on | Gram 14Z90P i7 Windows 10: 2.5–9.5 W, avg 5.3 W (adapter); Framework TGL Linux: 2.5 W tuned/lowest brightness, 3–4 W without ASPM, 7–8 W untuned | Primary: ≤ Windows on the same Gram if Windows is still available. Provisional: ≤ 4 W at a fixed mid brightness, default install, no manual tuning | §3.5 ΔE/Δt, 3 × 10 min |
| Battery: web loop | NBC 14Z90P Windows: 14 h 14 min on 72 Wh (≈ 5.1 W derived) | ≥ 12 h on 72 Wh (≤ 6 W average), i.e. within ~85 % of Windows; scale to actual `energy_full_design` | §3.6 (b) |
| Battery: local video | NBC: 19 h 9 min H.264 (≈ 3.8 W derived) | VA-API active (Video engine busy, CPU Busy% low) and ≤ 5 W average | §3.6 (c) |
| Suspend (s2idle) | Microsoft: ≤ 5 % of design capacity per 16 h | ≤ 5 %/16 h and S0ix residency reported non-zero for most of the sleep; 20/20 resume cycles clean | §3.6 suspend |
| Boot, kernel + initrd + userspace to `graphical.target` | Fedora 44 GNOME tuned: 12.6 s (0.5 + 4.6 + 7.5) on Core Ultra; pathological TGL case 21 s | ≤ 8 s (estimate: no GNOME, no wait-online in the critical chain); firmware and GRUB reported separately; GRUB menu timeout is a product decision (currently 5 s) | §3.1, N = 10 |
| Greeter → Waybar mapped / → terminal usable | None published | ≤ 1.5 s / ≤ 2.5 s cold (estimate; set properly after the first measurement) | §3.2, N = 10 |
| Launcher key → mapped | tofi tuned 6–12 ms on battery (5600U, dmenu/dos); untuned launchers "not faster" | Warm p95 ≤ 50 ms, cold ≤ 150 ms for wofi (or any replacement) on battery/balanced (estimate: 3 frames at 60 Hz warm) | §3.7, 30 warm + 10 cold |
| App start (kitty, nautilus, firefox) | None comparable | No regression vs TorchOS's first baseline; investigate any distro-caused delay (portal, fontconfig, D-Bus activation) | §3.7 |
| Frame pacing (60 Hz, scripted animations) | None for Hyprland on Iris Xe | ≥ 99 % of frame intervals ≤ 1.5 × 16.7 ms on battery/balanced (engineering target) | §3.8 |
| Disk footprint, default install | This note: 4.56 GiB installed size (669 pkgs) + ~0.5 GB initramfs | Don't grow without a reason; report `compsize` on-disk. Levers to decide, not to apply silently: fallback initramfs (~430 MB), nerd-font package (232 MiB), two kernels | §3.9 + CI calculation |
| snap-pac + grub-btrfs added time per transaction | Not published | Measure first; provisional ≤ 2 s added on NVMe with ≤ 16 snapshots (estimate from ms-level snapshot + commit + script cost) | §3.10 A/B |
| Space per retained pre/post pair | Not published | Reported per pair; total snapshot exclusive space visible to `torch doctor` | §3.10 |
| ISO build / install | 645–683 s build (8-CPU host); 166 s install (KVM) | Build ≤ 15 min with warm cache on the owner's machine; install ≤ 5 min on the Gram NVMe | §3.11 |

---

## 7. Open questions

1. **Which Gram exactly** (14Z90P / 16Z90P / 17Z90P), panel, and battery `energy_full_design`? Is Windows still on
   it (for a same-hardware baseline), or can it be booted from an external drive once?
2. Do we measure GNOME/Plasma/Sway/Niri on the Gram as comparison sessions (installed side by side in a snapshot we
   roll back afterwards)? Recommended; otherwise "lighter than X" claims have no evidence.
3. Product choices that move numbers: GRUB menu timeout (5 s visible today); keeping fallback initramfs images;
   keeping both `linux` and `linux-lts`; blur/shadow defaults; `ttf-jetbrains-mono-nerd` vs a smaller font package.
4. Apply `zswap.enabled=0` with zram? Evidence says yes in principle; needs a pressure test first.
5. Is a luminance meter available? Without one, brightness is a raw backlight value and cross-device comparisons
   to Notebookcheck's 150 nits stay approximate.
6. Persist the LG battery care limit (80 %) — it resets at boot. A feature decision, not a performance one.
7. Is thermald worth adding on this laptop, and is TLP worth an A/B against PPD? Both are measurements to schedule.
8. Secure Boot must be off to run Intel's S0ixSelftestTool; acceptable for a measurement session?
9. Does the owner want a camera-validated latency number at all, or is compositor-side (socket2) timing enough?
10. A `torch bench` subcommand (env capture + the scripts above, raw logs under `docs/hardware/<machine>/`) would make
    these repeatable; worth scoping with the §7.2 checklist in the direction spec.

Sources I could not read in full (403/blocked): ArchWiki (bot wall), Phoronix thermald review, lore.kernel.org
snapshot thread, The Register COSMIC article. Claims from them are marked as summaries or titles.
