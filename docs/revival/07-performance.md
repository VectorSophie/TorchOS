# 7. Performance: what we know, how to measure, proposed targets

**Nothing has been measured on the LG Gram, and this session had no KVM.** Every number below says where it came
from: *measured here*, *from the repo's records*, or *published* (with source, date and hardware). Targets are
proposals until the Gram has been measured. The full research note, with every command and citation, is
[`docs/research/2027-01/performance.md`](../research/2027-01/performance.md).

Reference machine: LG Gram, i5-1135G7 (Tiger Lake), Iris Xe, 16 GB. Still unknown: the exact model (14Z90P,
16Z90P or 17Z90P), so the panel (1920×1200 or 2560×1600) and battery size, and whether Windows is still on it.

## 1. Measured in this session

### Disk footprint (installed size, today's Arch repos)

Method: resolve the full dependency closure of each package set from an **empty** pacman database, then add the
installed sizes (`%ISIZE%`, what `pacman -Qi` reports, uncompressed, before Btrfs compression). Two independent
scripts got the same answer (669–670 packages, 4.56 GiB).

| TorchOS set | Packages | Download | Installed |
|---|---|---|---|
| base | 357 | 1,033 MiB | 2,286 MiB |
| **default install** (base + desktop + hardware) | 670 | 1,724 MiB | **4,667 MiB** |
| live ISO set | 689 | — | 4,696 MiB |
| + personal / + development / + creative / + compatibility | | | 5,240 / 6,233 / 5,349 / 6,049 MiB |
| everything | 907 | 2,771 MiB | 8,872 MiB |

Not counted: about 460 MB of initramfs in `/boot`, mostly the two **fallback** images (~215 MB each, from the
repo's install records).

Largest packages in the default install: firefox 308 MiB, noto-fonts-cjk 299, **ttf-jetbrains-mono-nerd 232**,
linux-lts 156, linux 152, llvm-libs 148, qt6-declarative 136, noto-fonts 107, **linux-firmware-nvidia 104** (on an
Intel-only target), linux-firmware-intel 97, kitty 82. By kind: fonts 648 MiB, firmware 385 MiB, two kernels
308 MiB.

The same method on other desktops. Each is added to one common base: base, linux, linux-firmware, Mesa, Intel
Vulkan/VA-API, NetworkManager, PipeWire and sudo, 241 packages, 1,507 MiB.

| + desktop | Installed total |
|---|---|
| XFCE (group + LightDM + Xorg) | 1,852 MiB |
| Sway, minimal (sway, foot, waybar, wmenu, mako) | 1,958 MiB |
| Hyprland, minimal (hyprland, hypr* tools, kitty, waybar, wofi, mako, portal) | 2,227 MiB |
| Niri, minimal (niri, fuzzel, alacritty, waybar, mako, GNOME portal) | 2,497 MiB |
| COSMIC (group) | 3,383 MiB |
| GNOME (group, 58 packages) | 3,848 MiB |
| Plasma (`plasma-meta`, konsole, dolphin) | 4,124 MiB |
| **TorchOS default** | **4,667 MiB** (own base, two kernels) |

The sets are not equivalent: TorchOS's includes Firefox, two kernels and CJK fonts; GNOME's group includes apps but
no browser; Niri's total is mostly the GNOME portal's libraries. The point stands anyway: **TorchOS's default is
heavier on disk than GNOME or Plasma**, and most of the difference is choices (a nerd-font package, two kernels,
fallback initramfs, NVIDIA firmware), not the desktop. Whether to change any of these is a decision (README, D9).

### Build time

Sandbox container (4 CPUs, no KVM, warm Rust cache). Package build from an empty package cache: **402 s** total:

| Step | Time |
|---|---|
| TorchOS's own packages (Rust + configs) | ~90 s |
| calamares (AUR, C++) | ~160 s |
| waybar (pinned, built from source) | 139 s — avoidable, see T0.4 |
| wlogout (AUR) | ~7 s |

The repo's own records: ISO build 645–683 s on the owner's 8-CPU Linux host, Calamares install 166 s in KVM. The ISO
stage of this session's build is recorded in [01-status.md](01-status.md#2-build-and-test-baseline-re-run-this-session).

### Shell components, idle (relative ordering only)

An Arch container running headless sway (software rendering, no GPU, 4 vCPU). Each component ran alone; a warm-up
run was discarded; values are medians of three runs. Memory is PSS 10 s after start, summed over child processes.
Method, raw results and caveats: [`shells-wm.md` §0](../research/2027-01/shells-wm.md) and
[`scripts/shells-bench/`](../research/2027-01/scripts/shells-bench/).

| Component | PSS | Launch to on screen |
|---|---|---|
| mako | 3.2 MB | — |
| dunst | 4.0 MB | — |
| fuzzel | 10.6 MB | 32 ms |
| swaync | 30 MB | — |
| wofi (today's launcher) | 34 MB | ~98 ms |
| waybar (today's bar) | 37 MB | ~180 ms |
| Quickshell minimal bar, Qt software renderer | 55 MB | ~110 ms |
| ironbar (GTK4) | 157 MB | — |
| Quickshell minimal bar, llvmpipe GL | 159 MB | — |

A Quickshell launcher that stays resident and is shown over IPC took 103–324 ms to appear with Qt's software renderer: slower than fuzzel starting
cold. Without a GPU these numbers only rank the components; Iris Xe with real GL can change the Qt rows a lot. This
is the measured floor that D5's prototype has to be compared against on the Gram.

## 2. Published baselines (for orientation only)

No source measures the desktops under one method on current software. What exists:

| Metric | Best available figures | Comparable? |
|---|---|---|
| Idle RAM after login | COSMIC ~880 MB, GNOME 50 ~1.35 GB (Botmonster, 2026, ThinkPad P14s Gen 5 AMD). Omarchy 4.5: 2.55 GB with a terminal open; its shell ~345 MB, Hyprland ~150 MB (Starry Hope, 2026-12, N100). Fedora 31 in a VM: XFCE 448 MB, GNOME 612 MB, Plasma 733 MB (Fedora Magazine, 2019, best-documented method) | Rank order only |
| Idle power | Gram 14Z90P (i7-1165G7, 72 Wh, Windows 10): idle 2.5 / 5.3 / 9.5 W min/avg/max at the adapter; 14 h 14 min of Wi-Fi browsing, about 5.1 W average (Notebookcheck 2021; the average is our arithmetic). Framework 13 11th-gen on Linux: 2.5 W tuned at lowest brightness, 3–4 W without PCIe ASPM, 7–8 W untuned (forum reports) | Same CPU family; different OS, model and brightness |
| Boot | Fedora 44 GNOME, tuned: 0.5 s kernel + 4.6 s initrd + 7.5 s userspace (Core Ultra, 2026). Firmware + loader is often 7–20 s on laptops and outside the distro's control | Method only |
| Launcher latency | tofi, tuned: 6–12 ms on battery (Ryzen 5600U). A font cache of ~10,000 fonts cost ~120 ms on battery | Method, and a warning about fonts |
| Snapshot cost | No published figure for snap-pac's per-transaction cost. Btrfs quotas are documented to slow commits; TorchOS keeps them off | — |

## 3. Tiger Lake facts that shape the plan (checked in today's kernel source)

- **Stay on i915.** Xe only binds Tiger Lake when forced; upstream calls that "forever experimental". Matches the
  locked decision.
- GuC/HuC are off by default on Tiger Lake; this only affects video *encode*, not decode.
- Panel self-refresh (PSR) is "auto". Older Tiger Lake laptops flickered with PSR2; today's code has no Tiger Lake
  exclusion, so the Gram's panel must be read (`i915_edp_psr_status`), not assumed. PSR decides whether the
  package reaches its deepest idle states.
- The `lg-laptop` driver exposes fan mode and an 80 % battery limit (which resets at boot), but **no platform
  profile**, so power-profiles-daemon can only change the CPU's energy preference here.
- Both Arch kernels enable **zswap** by default, and TorchOS adds zram without disabling it; zswap then caches in
  front of zram. Likely fix: `zswap.enabled=0`, after a memory-pressure test.
- Hyprland's defaults keep variable frame rate on (good) and blur and shadows on (power cost, worth an A/B).
  TorchOS overrides neither.

## 4. How to measure

Rules for every run (adopted from the owner's evaluation conventions, see §6):
- Set the threshold before measuring.
- Keep the raw logs next to the result.
- Report N, median and spread.
- Hold the power profile, brightness, Wi-Fi state and kernel equal across compared sessions.
- "Unknown" is never counted as zero or as a pass.

| Metric | Method (commands in the research note) | Runs |
|---|---|---|
| Boot | `systemd-analyze`, `blame`, `critical-chain`; firmware and GRUB reported separately | 10 boots |
| Greeter → desktop | journal timestamps plus Hyprland socket events (`openlayer` for the bar, `openwindow` for a terminal) | 10 |
| Idle RAM | `MemTotal − MemAvailable` 5 min after login; per-process PSS from `/proc/*/smaps_rollup` | 5 boots |
| Idle CPU, wakeups | `pidstat`, `powertop` over 5 min with a static screen | 3 |
| Power, C-states | battery energy counter ΔE/Δt; `turbostat` (Pkg%pc10); Intel's S0ix self-test | 3 × 10 min |
| Battery | web loop and local-video loop, fixed brightness | 1 full rundown each |
| Suspend | drain over 16 h; S0ix residency; 20 resume cycles | — |
| Launcher, app start | key injected with `ydotool`, time to the window-mapped event | 30 warm + 10 cold |
| Frame pacing | `weston-presentation-shm` (presentation-time feedback) | — |
| Disk | the closure calculation above in CI, plus `compsize` on the installed disk | each release |
| Snapshot overhead | the same transactions with and without snap-pac (`SNAP_PAC_SKIP=y`); `btrfs filesystem du` per pair | 20 transactions |

**Comparison sessions.** To say "lighter than X" TorchOS must run GNOME, Plasma, Sway and Niri on the same Gram
under the same protocol. They can be installed into a snapshot and rolled back afterwards, a nice use of TorchOS's
own recovery. Published numbers are not enough for a claim.

## 5. VM vs hardware

| Carries over from a VM | Regression signal only, same host | Meaningless in a VM |
|---|---|---|
| Disk footprint, snapshot counts and space, grub-btrfs correctness, service failures | Boot ordering (`blame`), per-process PSS of non-GPU processes, build and install time | Power, C-states, PSR, suspend, battery, input and launcher latency, frame pacing, compositor memory (software GL) |

QEMU's virtual power counters only split the host's energy by vCPU time. A VM power number is not a number.

## 6. Reusing the owner's evaluation conventions

From the owner's own measurement conventions (kept in a private repository):

- **One record per measurement:** what was measured, how, on what machine, when, the raw log, and a pass/fail
  against a threshold set beforehand. Measure from outside the process being measured.
- **Fail closed:** a missing tool or unreachable mirror fails the run instead of reporting "skipped" (T0.3).
- **Fake tools on `PATH`:** test `torch doctor`, `torch diagnose` and `rollcall`-style checks offline, with a
  `schema_version` in their JSON.
- The owner's UI toolkit and CI runner were considered and not reused: neither yet covers Wayland layer-shell,
  screen readers, or KVM-based ISO testing.

## 7. Proposed targets (proposals, not claims)

The main targets are **relative**: TorchOS against other desktops on the same Gram. The absolute figures are
provisional starting points, to be reset after the first measurement.

| Metric | Proposed target |
|---|---|
| Idle RAM, whole system, 5 min after login | below GNOME and Plasma on the Gram; provisionally ≤ 1.0 GB |
| TorchOS session processes (PSS) | ≤ 350 MB for compositor, bar, notifications, OSD, idle, wallpaper, portals, polkit agent, input method |
| Idle CPU, static screen | session ≤ 0.5 % of one core over 5 min; nothing wakes > 10×/s without a written reason |
| Idle power, screen on, Wi-Fi on, fixed brightness | ≤ Windows on the same Gram if available; provisionally ≤ 4 W, no manual tuning |
| Battery, web loop | ≥ 12 h on 72 Wh (scale to the real battery) |
| Local video | hardware decode active; ≤ 5 W average |
| Suspend | ≤ 5 % of capacity per 16 h (Microsoft's standby guideline); 20/20 clean resumes |
| Kernel + initrd + userspace to desktop target | ≤ 8 s; GRUB's 5 s visible menu is a product decision |
| Greeter → bar / → usable terminal | ≤ 1.5 s / ≤ 2.5 s cold (placeholder until measured) |
| Launcher key → visible | p95 ≤ 50 ms warm, ≤ 150 ms cold, on battery |
| Frame pacing at 60 Hz | ≥ 99 % of frames within 1.5 × 16.7 ms during scripted animations |
| Disk, default install | no growth without a stated reason; report on-disk size after compression |
| Added time per package transaction from snapshots | measure first; provisionally ≤ 2 s on NVMe |

What is **not** proposed: tuning anything before the first hardware measurement. The candidates (zswap, blur,
TLP vs power-profiles-daemon, thermald, fallback initramfs, the GRUB timeout) are A/B experiments, each with a
before and an after.
