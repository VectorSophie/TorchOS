# Shells, compositors, window paradigms, launchers — reference survey for TorchOS

Checked 2027-01-01. Shallow clones in `<session scratch>/research/clones/shells-wm/`.
Version facts for Arch packages come from `pacman -Si` in an `archlinux:latest` container on 2027-01-01.
"Unverified" marks claims I could not check against a primary source. No number below is invented: each is
either quoted with its source or measured by me (section 0, with its caveats).

## 0. What I measured (and what it is worth)

Throwaway Arch container, headless sway 1.12 (`WLR_BACKENDS=headless`, pixman renderer, 1920x1080, scale 1),
no GPU, 4 vCPU. Each component started alone, warm-up run discarded, then 3 runs; memory read from
`/proc/<pid>/smaps_rollup` 10 s after start (summed over child processes), CPU ticks over the next 30 s idle.
"Time to map" = launch until the bar's exclusive zone moved a test window (bars), or until pixels in the
screen centre changed (launchers, via `grim` polling; ±20 ms resolution). Equivalent configs: workspaces +
1 Hz clock + tray for every bar; default config for launchers and notification daemons. Scripts and configs:
[`scripts/shells-bench/`](scripts/shells-bench/) (the container mounts `cfg/` at `/cfg`).

Medians of runs 1–3 (warm-up excluded); ranges in brackets. PSS/RSS in MB; CPU = share of one core over 30 s idle.

| Component (Arch version) | Toolkit | PSS | RSS | Idle CPU | Exec → on screen |
|---|---|---|---|---|---|
| mako 1.11.0 (no notification shown) | C, cairo | 3.2 | 9.2 | 0 | — |
| dunst 1.13.2 (idle) | C, cairo | 4.0 | 11.5 | 0 | — |
| fuzzel 1.15.1 (launcher) | C, pixman/fcft | 10.6 | 19.8 | 0 | 32 ms (every run) |
| sway 1.12 itself, headless at start | C, wlroots pixman | 16–18 | 29 | — | — |
| swaync 0.12.7 (idle) | Vala, GTK3 | 29.7 | 40.2 | 0 | — |
| wofi 1.5.3 `--show drun` (open) | C, GTK3 | 34.1 | 56.5 | ~0.15 % | 98 ms (96–128) |
| waybar 0.16.0 bar | C++, GTK3 | 36.6 | 50.1 | 0.1 % | 180 ms (176–718) |
| Quickshell 0.3.2 minimal bar, `QT_QUICK_BACKEND=software` | Qt 6.12 Quick | 55.2 | 66.2 | <0.1 % | 112 ms (91–116) |
| ironbar 0.19.1 bar | Rust, GTK4 | 156.5 | 171.3 | 0.1–0.17 % | 182 ms (168–254) |
| Quickshell 0.3.2 minimal bar, Qt default (fell back to llvmpipe GL) | Qt 6.12 Quick | 158.5 | 169.5 | 0.17 % | 135 ms (135–140) |

Resident Quickshell launcher (my 30-line QML: overlay panel, text field, filtered list of the 8 desktop entries the container had,
toggled by `qs ipc call`; one session, 6 toggles): hidden 55 MB PSS, shown 64–76 MB with the software backend
(93 → 215–235 MB with llvmpipe); hotkey-equivalent → pixels 103–324 ms (software) and 323–1029 ms (llvmpipe),
of which the `qs ipc` client process alone took 44–89 ms.

What this is worth: **relative ordering of CPU-side memory and cold start only.** Without a GPU, GTK4 and
Qt Quick fall back to software paths (or llvmpipe), so real Iris Xe numbers will differ (GL/Vulkan driver
mappings add memory; llvmpipe inflates it). GTK3 (waybar, wofi) and fuzzel draw on the CPU anyway, so their
numbers transfer best. Re-measure on the LG Gram before deciding anything. Run notes: stray idle sway instances
from my smoke tests were alive during the waybar/ironbar/Quickshell-software runs; in the first full pass the
headless sway died after the llvmpipe Quickshell runs, so fuzzel, wofi, mako, swaync, dunst and llvmpipe
Quickshell were re-run in a fresh session (`results-run2.txt`, `results-run3.txt`).

---

## 1. Required references

### COSMIC — a company-built Rust desktop with per-workspace tiling and its own toolkit
Source: https://github.com/pop-os/cosmic-epoch (8653f82, 2026-11-24), https://github.com/pop-os/cosmic-comp (GPL-3.0, b90ed7e, 2026-12-28); Arch `cosmic-comp 1:1.12.0`; LWN review https://lwn.net/Articles/1050268/ (2025-12-17); System76 https://system76.com/blog/post/cosmic-de-first-seven-months (2026-07-16)
- Distinct: a whole DE (~30 components: compositor, panel, applets, launcher, files, settings, greeter, store) on one Rust stack (smithay compositor, libcosmic on iced). Each workspace is *either* tiling or floating; single windows can float on tiling workspaces; windows can be stacked (tabs).
- Feel: familiar (top panel + dock, macOS-like by default), discoverable tiling: the title-bar right-click menu shows each shortcut. LWN found tiling "cramped" on a laptop and switched COSMIC's compositor to niri; Alt-Tab list with Ctrl+1..0 felt "a bit weird". A window floated on a tiling workspace is re-tiled when moved to another workspace (LWN).
- Specifics: settings are RON files; theme editor; frosted glass and Qt theme generation added in 2026; screen reader toggle offered in initial setup with Super+Alt+S (System76 post).
- Cost/maintenance: no trustworthy idle-RAM measurement of COSMIC 1.x found (one pre-1.0 Fedora 42 beta forum test put whole-system idle at 1,970 MiB vs GNOME 2,100 / Plasma 2,670 — https://forum.endeavouros.com/t/linux-des-resource-usage-compared/70060, methodology informal). Company-funded, many contributors, fast releases: low bus-factor risk, but the shell only makes sense as a whole DE.
- TorchOS could adopt: per-workspace layout choice (Hyprland 0.54+ has this too); "shortcut shown in the menu that performs the action" as a learnability rule; iced/libcosmic as a Rust toolkit candidate (ashell shows it works for a standalone bar).
- Inappropriate: adopting COSMIC wholesale replaces TorchOS's desktop with System76's identity; the visual language (rounded cards, frosted glass, soft accents) is exactly the generic look the owner wants to avoid.

### Niri — scrollable tiling with a written design philosophy
Source: https://github.com/niri-wm/niri (GPL-3.0, e311cec, 2027-01-01; Arch `niri 26.12`), docs in `docs/wiki/` (esp. `Development:-Design-Principles.md`, `Accessibility.md`, `Overview.md`)
- Distinct: windows are columns on an infinite horizontal strip per monitor; "Opening a new window never causes existing windows to resize"; dynamic vertical workspaces with one empty at the bottom; monitor-disconnect state is remembered and reset deliberately ("be mindful of invisible state").
- Feel: calm. The focused window never moves on its own; a quick terminal opens beside the browser instead of halving it. Overview (25.05+) zooms out every workspace; keyboard shortcuts stay live in it; hot corner and 4-finger swipe; drag-and-drop across workspaces by hovering. Alt-Tab with previews (25.11+). Tabs inside columns. Built-in screenshot UI; "block out from screencast" window rule.
- Specifics worth noticing: principles in its own docs — "Actions should apply immediately" (input goes to the target before the animation ends); "When disabled, eye-candy features should not affect the performance" (not in the render tree at all); animations may be custom GLSL shaders; KDL config with live reload and `include` (25.11+); Orca support via AccessKit + `org.freedesktop.a11y.KeyboardMonitor` (25.08+), announces workspace switches, Alt-Tab titles, config errors, and a hotkey overlay; 26.12 adds pointer locator and keyboard focus cycling through layer-shell panels (Ctrl+Alt+Tab). Not a full desktop: README points to a shell (Noctalia, Dux).
- Cost/maintenance: no controlled memory comparison found (search turned up only anecdotes; an "idle 120 MB Hyprland / 150 MB Sway" table at dasroot.net has no method and is not trustworthy). README: "I've seen someone use it fine on an Eee PC 900 from 2008". Moved to the `niri-wm` GitHub org at 26.04 for shared triage; still led by YaLTeR: moderate bus factor, steady releases (YY.MM), ~92k lines of Rust in `src/`. One user report of crashes after resume (FreeBSD forum, 2026-08) — anecdotal.
- TorchOS could adopt: the design principles almost verbatim as shell rules; scrolling as the laptop default (Hyprland 0.54+ has a built-in scrolling layout, so this needs no compositor switch); the overview semantics; accessibility announcements as a baseline.
- Inappropriate: switching compositor now. TorchOS's Lua config, torch-config package and VM tests are built around Hyprland 0.57; niri is a serious *fallback* candidate (Rust, principled, accessible), not a migration to start without a spec.

### Quickshell — QML toolkit for building your own shell
Source: https://git.outfoxxed.me/quickshell/quickshell, mirror https://github.com/quickshell-mirror/quickshell (LGPL-3.0, 9b0f339, 2026-10-21; Arch `quickshell 0.3.2`, Qt 6.12.1), https://quickshell.org/
- Distinct: not a shell but a runtime. QML files with live reload and LSP; modules for layer-shell panels, session lock, screencopy (incl. Vulkan), Hyprland/i3/sway IPC (Hyprland module speaks the Lua config since 0.3.0), generic `ext-workspace` window manager interface, PipeWire (with peak levels), MPRIS, notifications server, UPower/power-profiles, polkit agent, greetd, PAM, StatusNotifier tray, Bluetooth, NetworkManager, idle inhibit/notify, background blur (`src/`, `changelog/v0.3.0.md`).
- Feel: whatever you draw. QML gives real layout, animation and state binding, which is why the big "rices" (Caelestia, end-4 illogical-impulse, and the new `shell/` on Omarchy's master branch, commit `088484a`) chose it. *(Editor's note: Omarchy's `version` file reads `4.0.0.alpha`, but releases 4.5 and 4.6 have shipped; see `distros.md`.)*
- Specifics: everything runs in one resident process, so a launcher or panel "opens" by toggling visibility over IPC; lazy `Loader`s are the documented way to control memory (Quickshell FAQ). Omarchy's master-branch tests enforce panel budgets: first open ≤400 ms, reopen ≤150 ms, scaled to machine speed (`test/shell.d/panel-open-budgets-test.sh`, Omarchy 088484a, 2027-01-01, `version` = 4.0.0.alpha, in the sibling clone `research/clones/omarchy`).
- Cost (measured, section 0): a minimal QML bar ≈ 55 MB PSS with Qt's software renderer (159 MB when Qt fell back to llvmpipe GL), on screen in ~0.1 s; a resident QML launcher ≈ 55 MB PSS hidden and 64–76 MB shown with Qt's software backend, 93 → ~225 MB when Qt fell back to llvmpipe; toggle-to-pixels 100–320 ms (software) including a ~45–90 ms `qs ipc call` client start — *slower than a cold fuzzel start* (≈30 ms) in the same harness. Published: Dux (ex-DankMaterialShell) measured its Quickshell-based 2.1 at 372 MiB idle and 3.27 s startup, then 224 MiB and ~1 s on its own fork `dux-qt-runtime` (https://linuxiac.com/dux-desktop-2-2-drops-quickshell/, 2026-12-17, vendor benchmark); Noctalia left Qt entirely after ~300 MB per monitor (project blog, reported by https://byteiota.com/noctalia-5-wayland-desktop-shell-stable-cpp-rewrite/). Maintenance: one principal maintainer (outfoxxed); last mirror commit 2026-10-21; Qt minor updates force rebuilds (Noctalia cited this as a packaging burden).
- TorchOS could adopt: it is the fastest way to prototype an original look with animation and keyboard flow; Qt Quick has an AT-SPI bridge (`Accessible` attached properties) so accessibility is possible if authored deliberately.
- Inappropriate: treating "Quickshell is light" as given. Two of the most popular Quickshell shells both moved off stock Quickshell in 2026 for memory and packaging reasons. Prototype, but measure on Iris Xe with GL before committing.

### yami — a pixel-art shell drawn in whole pixels, no toolkit
Source: https://github.com/Trendorin/yami (MIT, 9d7bef5, 2026-12-30, v4.0.1); review https://www.starryhope.com/linux/yami-mandara-inua-desktop-shells/ (Nov 2026). **Identification:** I am fairly confident this is the "Yami" the owner means: a recent Linux desktop shell (repo created 2026-11-03 per the review) reviewed alongside Mandara and inua, and the only project by that name in shell/compositor searches (GitHub, review sites). No other candidate found; searches for "yami" with hyprland/niri/quickshell/dotfiles/window manager returned nothing else.
- Distinct: a complete shell (bar, dock, launcher with clipboard/math/units, notifications, lock screen, control center, widgets, settings, polkit agent) plus modules (files, image viewer, player, screenshots with markup, screen recorder, greeter, KDE-Connect-compatible phone link), all software-rendered in Rust into shared memory via layer-shell with `smithay-client-toolkit`; its own drawing/UI crate `yami-px` (~10k lines, MIT); 115k lines of Rust in total. Dark graphite, one accent colour, Tiny5 pixel font on an 8 px grid, nine palettes ("blood", "ash", "sakura"…).
- Feel: playful and coherent: "theme corrosion" (a new palette eats the old one pixel by pixel from the pointer), Bayer-dither window/panel dissolves matched by niri shaders, a dock that waves, a turntable music widget, seasonal easter eggs (snow on the dock at New Year). Also genuinely useful: "desk mode" toggles niri between tiling and floating windows with title bars and edge snapping; a file "shelf" where you drop a file on the bar and pick a conversion; a privacy light for mic/camera/screen; a stream "curtain" that hides your windows from a recording; settings search that lands on the row; a 15-second auto-revert after changing displays; backups and `yami export|import` of the whole setup.
- Specifics: JSON/JSONC config with `conf.d` drop-ins and one `style.json` for all modules; any script printing text/JSON becomes a bar module; pixel art icons redrawn 16x16 in palette; renders at the output's real (fractional) scale and upscales pixels nearest-neighbour; "eye candy off" options (instant close). Opt-in restyling of 24 third-party apps, each "cleanly reversible". Runs best on niri (and ships a patched `yami-niri`), also Hyprland via one line in `hyprland.lua`.
- Cost: README measurements (1920x1080, PSS): shell idle 12.5 MB (RSS 16), settings open 18 MB, screenshot 32 → 16 MB; file manager window 11 MB vs Dolphin 69 MB; whole stack ~30–37 MB PSS. The review measured ~17 MB main process + ~6 MB helper. Not reproduced by me. Maintenance risk: **high** — one named author (Trendorin; contributor count not checked), releases from 2.5.1 (early Nov 2026, per the review) to 4.0.1 (by 2026-12-30), a fork of the compositor, a curl installer that rewrites compositor configs (with `--dry-run` and uninstall).
- Accessibility: none for screen readers: no AT-SPI or AccessKit anywhere in the source (it only uses niri's a11y KeyboardMonitor for shortcuts). Text is a pixel font by default (a readable sans is the default for *apps*).
- TorchOS could adopt / reinterpret: proof that a handcrafted, whimsical shell can be small (≈15 MB) when it owns its pixels; specific ideas (corrosion transition, desk mode, shelf, privacy light, curtain, auto-revert, script modules); its measurement table format; MIT licence allows studying or borrowing `yami-px`.
- Inappropriate: adopting yami itself (someone else's identity, niri-first, bus factor 1, huge scope); copying its pixel look (that would be a recreation of its aesthetic); a custom toolkit without accessibility.

---

## 2. Shells and bars

### Noctalia v5 (+ Umbriel) — a shell that left Quickshell and wrote down its scope
Source: https://github.com/noctalia-dev/noctalia (MIT, 232ae07, 2026-12-31, v5.8.0), `SCOPE.md`, `ARCHITECTURE.md`, `MAINTAINERS.md`; https://github.com/noctalia-dev/umbriel (MIT, 89aa49b)
- Distinct: v4 was Quickshell; v5 (stable 2026-09) is C++ on Wayland + OpenGL ES, "no Qt, no GTK, no web views", TOML config with hot reload, IPC, Luau plugins (trusted, no sandbox). Sibling compositor Umbriel (C++23, wlroots) offers scrolling/dwindle/master/stacking per workspace.
- Specifics worth noticing: `SCOPE.md` is the best scope document in this survey: out of scope are window management, dotfile management, replacing apps, "Feature parity with another shell as the motivation", and config languages other than TOML; every request is judged by "Who maintains it in a year?". Release artifacts must be signed by maintainers listed in `MAINTAINERS.md` (two people).
- Cost: "~6x less memory per monitor" than v4's ~300 MB (project claim via byteiota, 2026-09-04; not reproduced). No accessibility code found (grep for AT-SPI/AccessKit: none).
- TorchOS could adopt: a SCOPE.md of its own for the shell; the signed-maintainer rule matches TorchOS's release-integrity work.
- Inappropriate: its look (Material-ish rounded panels) and its breadth.

### Dux (formerly DankMaterialShell) — Quickshell + Go backend, now on a forked Qt runtime
Source: https://github.com/AvengeMedia/DankMaterialShell (MIT); https://linuxiac.com/dux-desktop-2-2-drops-quickshell/ (2026-12-17)
- Distinct: QML shell plus a Go daemon/CLI (`dms ipc call audio setvolume 50`), plugin registry with a lock file pinning plugin commits (`plugins.lock.json`), wallpaper-derived Material colours (matugen).
- Cost: 372 → 224 MiB idle, GPU memory 398 → 259 MiB, startup 3.27 s → ~1 s after replacing Quickshell with `dux-qt-runtime` (vendor numbers, method not stated).
- Adopt: the plugin lock file (reproducible setups) and the IPC-first CLI. Inappropriate: Material You wallpaper theming — the current default "rice" look.

### Caelestia and end-4 illogical-impulse — the showcase Quickshell rices
Source: https://github.com/caelestia-dots/shell (GPL-3.0, ~2,800 commits); https://github.com/end-4/dots-hyprland (~6,300 commits). Checked 2027-01-01 via GitHub pages.
- Distinct: Caelestia: "A fluid, morphing shell" for Hyprland (its tagline; I did not inspect how the morphing works). illogical-impulse: Material 3 colours, window overview with live previews, AI sidebar (Gemini/Ollama), screen translation.
- Cost: no published numbers. Maintenance: single-author dotfile projects that track Hyprland closely (end-4 ships a "Pre-Hyprland Luaification" release for old versions).
- Adopt: morphing transitions where a panel visibly grows from the element that opened it (spatial continuity). Inappropriate: AI sidebar by default; dense dashboard widgets; the glass/gradient style the owner dislikes.

### Mandara — a GPU (GPUI/wgpu) Rust shell with an exemplary measurement method
Source: https://github.com/theHamdiz/mandara (GPL-3.0-or-later, 7edf18f, 2027-01-01), `docs/performance.md`
- Distinct: "Looks" change bar, widgets, fonts, roundness together; runs on many compositors; launcher prefixes (`=` calc, `:` emoji, `@` windows, `#` clipboard); optional local-model agent.
- Specifics: the performance doc counts PSS over *every* process, samples every 2–4 ms from launch, reports "highest" and "settled" per operation, discards runs where the kernel swapped the shell out, and states a target (≤100 MiB through every ordinary operation) that it admits it does not yet meet. Settled ≈ 92–107 MiB at 3840x2160 on an RX 9070 XT; a 4K video wallpaper peaks at 332 MiB.
- Adopt: this measurement protocol for TorchOS's shell budget. Inappropriate: the breadth (religious-text panels, agents); the review saw ~182 MB for the main process at idle (probably RSS, against the project's own ~94 MiB PSS settled).

### inua — a "quiet" Go + GTK4 shell for Hyprland
Source: https://github.com/lyricat/inua (Apache-2.0, 22d03c7)
- Distinct: pure Go (no cgo) via puregotk; "Layouts are markup" (Blueprint files + CSS colour tokens; Go only fills state); "The compositor is the truth" for windows/workspaces. Bundles Mail, Files, password app, games, a terminal built for coding agents.
- Cost: ~220 MB idle, 357 MB after use (review; not reproduced). Adopt: markup-only layouts with state bound from code. Inappropriate: macOS-glass look; app sprawl.

### AGS / Astal — GJS/TypeScript shells over Vala/C service libraries
Source: https://github.com/Aylur/astal (LGPL-2.1, 3f6cb32, 2027-01-01), https://github.com/Aylur/ags (GPL-3.0, bbee2f1, 2026-04-09)
- Distinct: Astal is a set of GObject libraries (hyprland, river, mpris, network, notifd, tray, wireplumber, battery, bluetooth, greet, auth, apps…) usable from any GObject-introspection language; AGS scaffolds GTK apps in TypeScript/JSX (Gnim) on GJS.
- Cautionary tale: HyprPanel (MIT, built on AGS) is "Soon To Be Archived"; its author moved to Wayle (Rust, GTK4, Relm4), citing installation pain, dependency breakage, and "GJS (even with TypeScript) just isn't a good systems language" (`hyprpanel/README.md`).
- Adopt: Astal's service-library split (services separate from UI) is a good architecture even if TorchOS writes its own. Inappropriate: a JavaScript runtime resident in the shell of a performance-minded OS.

### eww — Lisp-ish widget config over GTK3
Source: https://github.com/elkowar/eww (MIT, 48f5aa8, 2026-07-17)
- Distinct: widgets and polling variables described in `yuck` (s-expressions), GTK3 + gtk-layer-shell. Iconic in r/unixporn.
- Maintenance: author says he is busy with another project (yolk); GTK3 only. Inappropriate as a foundation: GTK3 is in maintenance, no fractional scaling.

### ironbar — GTK4 Rust bar
Source: https://github.com/JakeStanger/ironbar (MIT, e2ba413, 2026-12-21; Arch 0.19.1)
- Distinct: config in JSON/TOML/YAML/Corn, GTK4 CSS, modules include launcher, tray, notifications button, custom widgets, IPC.
- Cost (measured): ≈157 MB PSS for a three-module bar, on screen in ~0.18 s — by far the heaviest bar in my harness (GTK4 without a GPU; re-check on Iris Xe, where GTK4 uses GL and the number will differ). Maintenance: mostly one author, steady.
- Adopt: nothing specific beyond confirming GTK4 cost. Inappropriate: memory.

### ashell — iced bar "ready to go"
Source: https://github.com/MalpenZibo/ashell (GPL-3.0, 33a3d6f, 2026-12-22, v0.12.1)
- Distinct: iced via its own `iced_layershell` fork; auto-detects compositor (Hyprland, niri, Mango, Wayfire…); system menu with Wi-Fi/Bluetooth/VPN/power; "islands" or solid bar; hot-reloaded TOML.
- Adopt: evidence that iced works for a layer-shell bar; candidate codebase to read for a native Rust prototype. Inappropriate: no accessibility code found.

### Waybar + Wofi + mako (the current TorchOS baseline)
Source: Arch `waybar 0.16.0`, `wofi 1.5.3`, `mako 1.11.0`
- Measured: waybar ≈37 MB PSS (50 MB RSS), ~0.1 % of a core with a 1 Hz clock, on screen ~0.18 s after exec; wofi ≈34 MB PSS and ~0.1 s to pixels; mako ≈3 MB PSS idle. Waybar (GTK3) activated the AT-SPI registry when it started in my harness, so GTK's accessibility path is live.
- Feel: functional, CSS-themable, but three programs with three styling systems; layout freedom limited to boxes of modules.
- Adopt: keep as the measured floor every alternative must beat on something that matters.

---

## 3. Compositors and window managers

### Hyprland 0.57 (current) — dwindle/master/scrolling/monocle, Lua layouts, wobbly windows
Source: https://hypr.land/news/update54 (2026-02-27), /update55 (2026-05-09), 0.57 coverage https://phoronix.com/news/Hyprland-0.57; https://github.com/hyprwm/hyprland-plugins (BSD-3, dcef540, 2026-12-23)
- Distinct: 0.54 moved `hyprscrolling` into core, added `monocle`, per-workspace/per-monitor layouts, claimed "50% to 500%" performance gains "especially notable on iGPUs" (vendor claim). 0.55: Lua config and a Layout API "to define your own layouts directly in the config". 0.57: hyprlang removed, wobbly windows, workspace-only screen sharing.
- Specifics: the official plugin repo now holds only borders-plus-plus, csgo-vulkan-fix, hyprbars, hyprfocus (the overview plugin hyprexpo is no longer in it), so an overview on Hyprland must be drawn by the shell.
- Adopt: scrolling layout on laptop workspaces; a custom Lua layout is now cheap to experiment with (e.g., a "two-column + scratch" TorchOS layout). Inappropriate: relying on plugins (they break every release and are pinned by `hyprpm`).

### river 0.4+ — compositor and window manager in separate processes
Source: https://isaacfreund.com/blog/river-window-management/ (2026-03-15); Arch `river 0.5.2`; repo on codeberg (clone blocked from this sandbox, not inspected)
- Distinct: `river-window-management-v1` (stable) lets a normal Wayland client own all policy (layout, focus, keybindings); river does rendering and frame-perfect atomic "manage"/"render" sequences; a WM crash does not end the session; WMs can be hot-swapped; a garbage-collected WM is fine because it is not in the frame path. 15 WMs exist (CoW, reka, tarazed, rhine…).
- TorchOS could adopt: this is the cleanest route to a *TorchOS-authored* window manager without owning a compositor — a future option if Hyprland churn becomes unbearable. Inappropriate now: no blur/wobbly/shaders yet (author: maybe "in a year or two").

### Pinnacle — AwesomeWM-style, configured in Lua or Rust
Source: https://github.com/pinnacle-comp/pinnacle (GPL-3.0, 12d0241, 2026-06-27)
- Distinct: tags (a window can be on several), customizable layouts, config as a Lua or Rust program talking gRPC to the compositor (tonic in `Cargo.toml`), plus its own widget system (Snowcap). Adopt: tags as an idea. Inappropriate: small project, last commit six months ago.

### PaperWM and Karousel — scrolling tiling inside GNOME and KDE
Source: https://github.com/paperwm/PaperWM (GPL-3.0, 2d460db, 2026-10-13; GNOME 47–51); https://github.com/peterfajdiga/karousel (GPL-3.0, fdf36bd, 2026-12-28)
- Distinct: PaperWM ("inspired by paper notebooks") predates niri and inspired it; Karousel is a KWin script (no multi-monitor, no activities). Both show scrolling can live on top of a mainstream desktop. Adopt: PaperWM's "scratch" layer for floating windows. Inappropriate: extension APIs break with each GNOME/KWin release.

### Wayfire — the plugin compositor with wobbly windows and a cube
Source: https://github.com/WayfireWM/wayfire (MIT, bc42878, 2026-12-27; Arch 0.11.0), `plugins/` (animate, blur, cube, decor, grid, scale, tile, vswitch, wobbly…)
- Distinct: 3D-desktop-era delight (wobbly, cube, fire/zap close animations, expo) on wlroots, plus a simple-tiling plugin. Adopt: proof that playful motion can be a *plugin you can turn off*. Inappropriate: small core team, the effects read as 2008 nostalgia unless restrained.

### miracle-wm — i3-like on Mir, WebAssembly plugins
Source: https://github.com/miracle-wm-org/miracle-wm (GPL-3.0, aaffcfc, 2026-12-31)
- Distinct: WASM plugins override window management; i3/sway-compatible IPC; accessibility features listed in README (magnifier, slow keys, sticky keys). Adopt: sandboxed (WASM) extension as an alternative to trusted scripts. Inappropriate: small user base.

### labwc — Openbox for Wayland, with a written scope
Source: https://github.com/labwc/labwc (GPL-2.0, faa6b3e, 2026-12-29, 0.20.4); https://github.com/labwc/labwc-scope
- Distinct: stacking WM, Openbox themes/menus, XML config, deliberately small scope. Adopt: proof a floating desktop can be light; its scope repo. Inappropriate: look is plain by design.

### Sway / i3 — the plain baseline
Source: Arch `sway 1.12`; https://swaywm.org
- Distinct: manual tree tiling with splits, tabbed and stacked containers, scratchpad; i3 IPC that most bars and tools speak. Measured: headless sway ≈ 16–24 MB PSS at start in my harness (pixman, idle). Forum users call it the most stable (FreeBSD forum, anecdotal). Adopt: tabbed/stacked containers and scratchpad as named concepts. Inappropriate: no eye candy at all; TorchOS wants personality.

### KDE Plasma — Activities, KRunner, Overview
Source: https://develop.kde.org/docs/plasma/krunner/ and https://userbase.kde.org/Plasma/Activities (not re-fetched this session)
- Distinct: KRunner is a plugin-based runner (D-Bus runners in any language) — apps, files, units, calculator, windows, settings; Activities are contexts with their own files/widgets (rarely used in practice, per Scott Jenson's Akademy 2026 talk: most people can't manage virtual desktops — https://lwn.net/SubscriberLink/1095425/62d3ef7aa7c889a3/). Adopt: the D-Bus runner interface for a launcher backend. Inappropriate: Activities as a headline feature.

### GNOME Shell — overview and search providers; the Mosaic idea
Source: https://developer.gnome.org/documentation/tutorials/search-provider.html (not re-fetched); Tobias Bernard "Rethinking Window Management" https://blogs.gnome.org/tbernard/2023/07/
- Distinct: one Super key gives overview + search; apps contribute results via `org.gnome.Shell.SearchProvider2`. Mosaic (2023 concept, not shipped) mixes tiling and floating by placing new windows where they fit. Adopt: search providers as a protocol apps can implement. Inappropriate: extension churn; the overview is heavy for frequent use.

### Arcan / Durden / Pipeworld — the unconventional engine
Source: https://github.com/letoram/durden (BSD-3, 0bd81a8, 2025-08-10); https://chiselapp.com/user/letoram/repository/durden/index; https://github.com/letoram/pipeworld (BSD-3, last commit 2023-02-05); Arcan 0.7.1 post (2025-12-27, via aggregator)
- Distinct: in Durden "All actions … are mapped into a huge virtual filesystem tree": keybindings, menus and buttons are paths (`/global/open/terminal`), scriptable over a control socket that can be mounted as a filesystem; programs must be registered before they can be launched; a fallback helper rebinds keys after a crash or unknown keyboard. Pipeworld is a zoomable dataflow desktop mixing shell pipes with spreadsheet-like cells.
- Adopt: **actions as paths** (one namespace for binds, palette, CLI, docs, tests); keyboard recovery mode. Inappropriate: the Arcan engine itself (one principal author, niche, releases slow).

### Plan 9 rio and acme — text as the interface
Source: Pike, "Acme: A User Interface for Programmers" https://9p.io/sys/doc/acme/acme.html; Pike, "Plumbing and Other Utilities" https://9p.io/sys/doc/plumb.html (plumbing paper not re-fetched)
- Distinct: any text is a command (middle click executes, right click "looks"/opens, chords cut/paste); windows tile in columns "to avoid asking the user to place and arrange them"; programs drive the UI through a file server; the plumber routes clicked text (a path, a URL, `file.c:42`) to the right tool by rules.
- Adopt: plumbing rules for the launcher/shelf ("this looks like a path with a line number → open in editor at that line"); tags (the editable command line at the top of each window). Inappropriate: mouse chords as a default — they assume a three-button mouse and hurt touchpad users.

### Oberon — viewers in tracks, commands as `Module.Procedure` text
Source: Wirth & Gutknecht, Project Oberon (2013 ed.) https://people.inf.ethz.ch/wirth/ProjectOberon/ (not re-fetched)
- Distinct: the screen is split into a user track and a system track of non-overlapping viewers; any `Module.Command` text anywhere can be clicked to run. Adopt: "tool texts" — a user-editable note of commands that are clickable (a TorchOS scratch file of favourite actions). Inappropriate: the layout as a primary paradigm.

### Concept desktops: Mercury OS, Desktop Neo, and commercial reference points
Source: Jason Yuan, "Introducing Mercury OS" (2019) https://uxdesign.cc/introducing-mercury-os-f4de45a04289; Lennart Ziburski, Desktop Neo (2016) https://medium.com/@ziburski/window-management-is-outdated-7f6718d04629; macOS Stage Manager/Exposé and Windows 11 Snap Layouts (vendor docs, not re-fetched)
- Distinct: Mercury replaces apps/windows with *modules* assembled by intent, *flows* and *spaces*, and "Locus", a command bar mixing CLI, natural language and GUI discoverability. Desktop Neo: panes side by side, scrolled, no overlap (a niri precursor). Stage Manager groups windows into sets at the edge; Snap Layouts show zone choices on hovering the maximise button. Jenson (Akademy 2026): a "stash area" where dragging to the edge shrinks a window to a widget, and a canvas-like persistent clipboard.
- Adopt: Locus's grammar (without the NLP dependency); snap-zone picker for mouse users; the persistent visual clipboard. Inappropriate: speculative concepts as a spec — none of them shipped.

---

## 4. Launchers, notifications, lock and login

### fuzzel and tofi — launchers that are on screen in one frame
Source: fuzzel https://codeberg.org/dnkl/fuzzel (MIT; Arch 1.15.1; clone blocked here); tofi https://github.com/philj56/tofi (MIT, 1eb6137, last commit 2024-12-30)
- Measured: fuzzel ≈10.6 MB PSS and 32 ms from exec to pixels, every run (section 0). tofi's README documents why: Pango/fontconfig lookup took ~120 ms with ~10,000 fonts; passing a font *file* drops it below 1 ms; a dmenu-style ribbon draws in ~1 ms vs ~20 ms fullscreen at 2880x1800; measured launch-to-on-screen 4.0–28.1 ms on a Ryzen 5 5600U.
- Adopt: tofi's performance notes as design rules (font by file path, small first frame, late keyboard init trade-off). Inappropriate: tofi itself is unmaintained for two years.

### Walker + Elephant, anyrun, Vicinae — provider-based palettes
Source: https://github.com/abenz1267/walker (GPL-3.0, a515085, 2026-10-08, 2.17.2; GTK4 + separate `elephant` provider service); https://github.com/anyrun-org/anyrun (GPL-3.0, a319ebc; GTK4, Rust dylib plugins, "krunner-like"); https://github.com/vicinaehq/vicinae (GPL-3.0, 136e989; Qt 6/QML server, Raycast-compatible React/TypeScript extensions, script commands, AI chat, dictation)
- Distinct: prefix-routed providers (`=` calc, `/` files, `:` clipboard, `.` symbols; walker adds Arch package install and todo). Vicinae brings the Raycast ecosystem to Linux.
- Adopt: a provider protocol separate from the UI (walker/elephant) so the palette UI can be replaced. Inappropriate: a Node runtime for extensions (Vicinae) and default AI chat.

### Raycast, Alfred, Spotlight, Albert — the commercial bar
Source: https://www.raycast.com, https://www.alfredapp.com (not re-fetched)
- Distinct: fast global palette, extension stores, snippets, clipboard history, window management commands. Adopt: the *expectation* set: one hotkey, instant, everything searchable. Inappropriate: cloud accounts and stores.

### Quicksilver and Kupfer — object → action → (object)
Source: https://qsapp.com/manual/getting-started/concepts-and-terminology/ (Quicksilver, Apache-2.0, 2.6.0 2026-04-19 per Wikipedia); Kupfer https://github.com/kupferlauncher/kupfer (Arch `kupfer 329`; Debian marks it orphaned)
- Distinct: Quicksilver (Jitkoff, 2003) has two or three panes: an object, an action, and an optional argument ("file → move to → folder"); Kupfer does the same on GTK/Python. Historically the most expressive keyboard launcher design; most modern palettes lost the grammar.
- Adopt: the grammar, restricted to TorchOS objects (apps, files, packages, windows, snapshots, devices). Inappropriate: Kupfer's stack (GTK3/Python, orphaned in Debian).

### Notifications: mako, SwayNotificationCenter, dunst
Source: Arch `mako 1.11.0`, `swaync 0.12.7` (https://github.com/ErikReider/SwayNotificationCenter, GPL-3.0, 25044b7), `dunst 1.13.2`
- Measured idle PSS: mako ≈3.2 MB, dunst ≈4.0 MB, swaync ≈30 MB. mako is popups only (history via `makoctl`); swaync adds a GTK control centre with widgets (DND, MPRIS, volume) but warns it is only tested with Adwaita; dunst has rules and scripting.
- Adopt: mako's model (tiny daemon, criteria-based rules) or fold notifications into the shell process if the shell is resident anyway. Inappropriate: swaync's control-centre look is the generic dashboard.

### Lock and login: hyprlock, gtklock, tuigreet, ReGreet, nwg-hello
Source: Arch `hyprlock 0.9.8`, `gtklock 5.0.1`, `greetd-regreet 0.5.0` (https://github.com/rharish101/ReGreet, GTK4 + Relm4, 23607ad, 2026-12-31), `nwg-hello 0.5.1`; TorchOS currently uses greetd + tuigreet
- Distinct: hyprlock is GPU-drawn and configured like Hyprland; gtklock is a small GTK lock with modules; ReGreet and nwg-hello are GTK greeters that run inside a kiosk compositor (cage/sway/Hyprland). yami's pattern is notable: the greeter reuses the lock screen's face, and if it fails, greetd's text login takes that boot "so the machine always lets you in".
- Adopt: **one visual identity from boot menu to greeter to lock screen**, with a guaranteed text fallback (TorchOS already has tuigreet). Inappropriate: a greeter that depends on the full shell stack.

---

## 5. Workspace / window paradigms compared

| Paradigm | Implemented by | Strengths | Costs | Fit: one 1920x1080 or 2560x1600 laptop screen |
|---|---|---|---|---|
| Dwindle / BSP auto-tiling | Hyprland dwindle (TorchOS now), COSMIC auto-tile, Umbriel | zero placement effort | every new window resizes the others; cramped beyond 3 windows (LWN on COSMIC) | fair at 2560x1600 with ≤3 windows; poor at 1080p |
| Master-stack | Hyprland master, dwm, river layouts, Pinnacle | one predictable main window | stack windows become slivers | good for "editor + 2 helpers" |
| Scrolling columns | niri, Hyprland scrolling (0.54+), PaperWM, Karousel, Umbriel | opening never resizes; spatial memory; each window keeps a usable width | off-screen windows are invisible state; needs an overview and good indicators | **best fit** in reviews for small screens; cheap to try in current Hyprland |
| Floating + snap zones | Windows 11 Snap Layouts, labwc, COSMIC floating, yami desk mode | familiar, mouse/touchpad friendly | manual arranging, overlap, hunting | good for mouse sessions and newcomers |
| Stacked / tabbed | sway/i3 containers, niri tabs, COSMIC stacks, Hyprland groups, Durden | every window full size, one key apart | hidden content; tab bars cost space | excellent at 1080p |
| Monocle / one-at-a-time | Hyprland monocle, Stage Manager (partly) | focus, full screen | needs fast switching (Alt-Tab, palette) | excellent for writing/reading |
| Zoomable canvas / overview | niri overview, GNOME overview, Exposé, Pipeworld | see everything, drag between workspaces | GPU/animation; a navigation mode, not a work mode | essential companion to scrolling |
| Rooms / activities / spaces | KDE Activities, Stage Manager sets, Mercury spaces | separates projects | invisible state; users rarely maintain them | optional, only if they are automatic |
| Tags (multi-membership) | dwm, awesome, Pinnacle, river WMs | one window in several contexts | confusing to non-experts | niche |
| Text-as-command / addressable actions | acme, Oberon, Durden menu paths | everything scriptable and discoverable | learning curve if exposed raw | as the *underlying* action model, surfaced through the palette |

## 6. Shell toolkit options for TorchOS

| Option | Memory (evidence) | Start / open latency | Fractional scaling | Accessibility | Theming control | Maintenance |
|---|---|---|---|---|---|---|
| Restyled Waybar + fuzzel/Wofi + mako (status quo) | waybar 37 MB, fuzzel 11 MB, mako 3 MB PSS (my harness) | fuzzel ~30 ms cold; waybar ~0.18 s warm | GTK3 renders at integer scale and the compositor downsamples; fuzzel has `wp_fractional_scale_v1` since 1.10.0 (its CHANGELOG) | GTK3 AT-SPI live (observed) | CSS per program, boxy layouts, three styling systems | widely packaged, active, low risk |
| Quickshell / QML | minimal bar 55 MB (software Qt) / 159 MB (llvmpipe) PSS; Dux 372 MiB full shell, Noctalia v4 ~300 MB/monitor (claims) | resident toggle 0.1–0.3 s here incl. IPC client; Omarchy budgets 400/150 ms | Qt 6 on Wayland supports fractional scale (unverified on Iris Xe) | Qt AT-SPI bridge; must be authored | total | one principal maintainer; Qt rebuild churn; two big users forked/left |
| AGS / Astal (GTK4 + GJS) | not measured; GJS runtime resident | not measured | GTK4 native fractional | GTK4 AT-SPI | high (CSS + code) | HyprPanel archived, citing GJS; AGS quiet since 2026-04 |
| Native Rust + GTK4-layer-shell | ironbar ~157 MB PSS in my harness (GTK4 without GPU) | 0.17–0.25 s here | native | GTK4 AT-SPI | CSS, limited custom drawing | GTK is stable; we own the code |
| Native Rust + iced (ashell, COSMIC) | not measured | not measured | yes | AccessKit work in COSMIC; none in ashell | high, custom widgets | iced churn; COSMIC fork |
| Native Rust + sctk + own renderer (yami, Noctalia-style) | yami 12.5 MB PSS (its README) | fast (unmeasured) | must implement (yami does nearest-neighbour) | **none unless built** (AccessKit possible) | absolute | we own everything: text shaping, IME, input, a11y |
| eww | not measured | not measured | no (GTK3) | GTK3 | high | author busy elsewhere |

**Recommendation (to prototype, not to decide):**
1. Keep the restyled Waybar + fuzzel + mako set as the measured floor; re-measure it on the LG Gram first.
2. Prototype **one Quickshell shell surface set** (bar + launcher + notifications + OSD) in a branch: it is the quickest way to find out what TorchOS's look *is*.
3. In parallel, a **thin native Rust surface** for one signature piece (the launcher/palette, the most latency-sensitive surface) on sctk + a small renderer or GTK4-layer-shell, with AccessKit/AT-SPI planned from day one.
Measure on Iris Xe at 1920x1080 and 2560x1600: PSS summed over all shell processes and helpers (idle, peak and settled per surface, Mandara's protocol), GPU memory, idle CPU wakeups per second and 1 h idle battery drain, cold start to first frame and hotkey-to-pixels for the launcher (compositor map event, not visual guess), frame pacing during panel animations, crispness screenshots at 1.0/1.25/1.5/2.0, Orca reading the bar and launcher, keyboard-only completion of 10 everyday tasks, lines of shell code, and what breaks on a Qt/GTK/Hyprland upgrade.

## 7. Top 12 interaction ideas for TorchOS (ranked)

1. **Scrolling workspace as the laptop default, dwindle on demand.**
   Why: "opening a window never resizes others" is the single biggest comfort win on one small screen, and Hyprland 0.54+ already ships it per workspace.
2. **One palette, instant, with prefixes** (apps, windows, `=` math/units, `/` files, clipboard, settings, `torch` verbs).
   Why: every modern shell converged here; TorchOS's distinct content is its own verbs (snapshot, install, rollback, kernel).
3. **Object → action grammar inside the palette** (Quicksilver): pick a file/app/package/snapshot, then a verb, then an optional target.
   Why: keyboard-expressive, rare today, and maps one-to-one onto `torchd` operation classes.
4. **Every action is an addressable path** (Durden, acme): `/window/float`, `/system/snapshot/create`; keys, palette, CLI, help overlay and tests all read one table.
   Why: one source of truth makes the system learnable, scriptable and testable.
5. **Overview that zooms out, with input live immediately** (niri rules) and a hot corner/gesture.
   Why: scrolling needs a map; on Hyprland the shell must draw it, so it is a real design task.
6. **Desk mode** (yami, COSMIC): one key flips a workspace to floating windows with title bars and snap-zone preview.
   Why: mouse/touchpad sessions and newcomers get a familiar desktop without a second DE.
7. **Reversible settings everywhere**: changes apply live, with a visible "keep / revert in 15 s" for risky ones (displays, input), and shell config diffed through chezmoi.
   Why: recoverability as an everyday feeling, not only a boot-menu feature.
8. **Motion with character that costs nothing when off**: one signature transition (e.g., palette changes spreading from the pointer; panels growing out of the element that opened them), a reduced-motion switch, and niri's rule that disabled effects leave the render tree.
   Why: personality without a performance or accessibility tax.
9. **Privacy light and screencast curtain**: the bar shows which program uses mic, camera or screen; one key hides windows from a recording.
   Why: trust you can see; both are small.
10. **Shelf**: drop a file on the bar to hold it, convert it, strip metadata, or hand it to a verb.
    Why: a tactile, handcrafted interaction that connects drag-and-drop to the object grammar.
11. **Generated hotkey sheet** (niri `Super+Shift+/`), also spoken to screen readers, drawn from the same action table.
    Why: keyboard-first systems fail when the keys cannot be discovered.
12. **One face from boot to lock**: GRUB theme, greeter and lock screen share the TorchOS identity, with a guaranteed text fallback.
    Why: the first and last things seen each day carry the identity; the fallback keeps the machine always reachable.

## 8. Traps

- **Toolkit churn is the main maintenance risk.** 2026 alone: Noctalia left Quickshell for C++/GLES, Dux forked the Qt runtime, HyprPanel was archived blaming GJS, eww stalled, tofi went unmaintained, Hyprland replaced its config language and dropped most official plugins. Keep the shell compositor-agnostic where protocols exist (layer-shell, ext-workspace, foreign-toplevel, session-lock) and isolate compositor IPC in one adapter.
- **"Lightweight" is a claim until measured on the target GPU.** Published idle numbers range from ~13 MB (yami) to ~370 MiB (Dux 2.1) for similar feature lists. Count every process and the GPU, report peak and settled, and do it on Iris Xe, not in a VM (my own headless numbers are only a relative ordering).
- **Custom renderers silently drop accessibility, IME and complex text.** yami and Noctalia v5 have no screen-reader support in their source. If TorchOS draws its own pixels, AccessKit/AT-SPI, input methods and fallback fonts must be in the plan from the start.
- **Pixel aesthetics versus fractional scaling.** Nearest-neighbour pixel art at 1.25x gives uneven pixels; an 8 px pixel font is hard to read for long. Test at the Gram's real scale before choosing any pixel or bitmap identity, and keep a readable text face for body text.
- **Resident shells are not automatically faster.** In my harness a resident Quickshell launcher toggled in 100–320 ms, slower than fuzzel's ~30 ms cold start; the IPC client start alone was 45–90 ms. Bind hotkeys to something that does not spawn a heavy client.
- **Invisible state.** Scrolling strips, stashes, activities and overviews all hide windows; niri's rule is to keep only short-lived remembered state and make it visible.
- **The rice aesthetic is the new default.** Wallpaper-derived Material You colours, glass islands and control-centre dashboards (DMS, Caelestia, end-4, COSMIC frosted glass, swaync) are now the generic look; TorchOS's identity has to come from somewhere else.
- **Scope creep in shells.** inua bundles Mail and games, Mandara bundles religious texts and an agent, yami is 115k lines of Rust and shipped 2.5.1 → 4.0.1 in under two months. Write a SCOPE.md (Noctalia's is the model) before the first widget.
- **Installers that rewrite user configs.** yami, inua and DMS ship curl installers that edit compositor configs; TorchOS already has chezmoi with mandatory diff and `local.lua` ownership: keep that boundary.
- **Default AI features.** end-4's AI sidebar, Vicinae's AI chat, Mandara's agent and inua's agent terminal all conflict with TorchOS's rule that AI is later, optional and without implicit authority.
- **Copying a look.** yami's pixel style and Omarchy's themes are someone's identity; borrow mechanisms and principles, not their appearance.
