# Independent and alternative operating systems: reference survey for TorchOS

Checked 2027-01-01. Local clones are in `<session scratch>/research/clones/` and screenshots in `<session scratch>/research/shots/`. Paths such as `boot/config.c` are relative to the project's repository. "Feel" notes give their basis: *booted* means I ran it in a browser emulator (v86 or the Project Oberon JS emulator), *screenshot* means a project-supplied image, *docs* means documentation. Claims marked **(unverified)** come from memory or a search snippet, not from a primary source read in this pass.

TorchOS cannot adopt kernel ideas. The useful lessons are cohesion, taste, how a project states its goal, userspace mechanisms, and what the system is like to use.

---

## Required references

### Scarlet: one Rust kernel, many ABIs, one desktop, composed from bundles
Source: https://github.com/petitstrawberry/Scarlet, MIT, checked `dev` @ 198d60ef45c4 (2027-01-01). The latest release is `distro-v1.0.1` "Akane". The author's blog is ichigo.dev (Japanese).
- **Distinct:** Native, Linux and xv6 programs run on one kernel and share one filesystem, network and desktop. Linux GUI apps run through a Wayland bridge. It includes OCI containers (`scbox`) and a Type-2 hypervisor with a `/dev/kvm` interface. The kernel also builds as a user-mode process on macOS, iOS and Linux (README). It is about 400k lines of Rust under `kernel/` and 250k under `user/` (`wc -l` of `*.rs`, which may include vendored code).
- **Feel (screenshot `indie-src-scarlet-1.0-desktop.png`):** A flat, light and fairly generic desktop: Files, Terminal, Clock, a voxel game (Boxcraft), a video player and a YouTube client. The strongest branded moment is a large red pixel "SCARLET" banner in the terminal. The engineering is more distinctive than the look.
- **Specifics:**
  - Images are composed in `docs/architecture/distro-model.md`. A project (`scarlet.toml`, schema 2) has an `images.nix` built from ordered **layers** (`copy`, `archive`, `image`). Reusable **bundles** (`bundles/base`, `desktop`, `debian`, `full`, …) are ordered layer lists. `flake.lock` pins every input, and the doc claims "Building a revision twice gives the same image bytes" (I did not test this).
  - `docs/desktop/workspace-shell.md` defines Workspace → AppScene → SurfaceTree. One workspace keeps two **retained projections**, DesktopLayout and TabletLayout. "Changing posture selects a projection. It does not destructively rewrite the other projection."
  - The docs record verification with explicit limits. `docs/desktop/characters.md` says: "These checks exercise the host UI; the native cross-build does not demonstrate clipboard delivery…"
  - `docs/release/1.0-scope.md` uses separate immutable tags `kernel-v1.0.0` and `distro-v1.0.0`, and says "Version alignment is bookkeeping".
  - Linux conventions are rebuilt natively: `docs/services/stemd.md` describes a systemd-like service manager with TOML units and `.desktop` loading, plus `logd`. ScarletUI apps also build for winit on host desktops.
  - The docs read as agent-maintained ("with user approval", "The user selected documentation cleanup", handoff docs). This is my inference; the author does not state it.
- **TorchOS could adopt:**
  - Express the archiso profile and package manifests as named **bundles** (base / desktop / workshop / compat), with profiles (reference laptop, VM-test, minimal) and one lock: a pinned Arch Archive date plus repo hashes. That makes ISOs reproducible and lets variants be diffed.
  - Use retained layout projections for docked and undocked Hyprland layouts.
  - Tag the distro and the components (`torch-cli`, `torchd`) separately.
  - Write torch's own small apps so they also run on any Linux desktop.
- **Inappropriate:** Nix as the composition engine would replace the Arch foundation. The multi-ABI and hypervisor breadth dilutes identity: Scarlet is impressive, but it is hard to say what it is *for*.

### ToaruOS: everything is original, one person, since 2011
Source: https://github.com/klange/toaruos (branch `master`; the default branch is an archive notice saying development moved off open hosting), NCSA license, checked 60b5450 (2026-10-25).
- **Distinct:** The kernel (Misaka), compositor (Yutani), language (Kuroko), editor (Bim), libc, dynamic linker and BIOS/EFI bootloader are all first-party: "all of which is original to the project and has no third-party dependencies" (README).
- **Feel:** I booted v2.1 in v86 (`indie-toaruos-v21-desktop.png`, `indie-toaruos-bootloader-toggles.png`) and looked at the 2.3 screenshot (`indie-src-toaruos-2.3-desktop-2026.png`). It has a dark top panel (Applications, window list, weather, volume, date/clock, power), desktop icons and glossy "fancy" decorations. It feels like a complete, warm early-2000s Linux desktop. `sysinfo` prints a pixel "T" logo, and demos (Mandelbrot, Mines, Plasma) ship by default.
- **Specifics:**
  - In `boot/config.c`, every boot toggle carries a two-line plain-language explanation. For example, "Writable root: Migrates the ramdisk from tarball to an in-memory temporary filesystem at boot. Needed for packages." Boot modes are Normal, Configure Video Output, Single-User Graphical Terminal, Headless and Text-Mode Console, and `<e>` edits the command line.
  - The tutorial in `apps/tutorial.c` is honest: "ToaruOS is a hobby project… Some features may be missing, incomplete, or unstable."
  - The panel is configured as a widget list in `base/etc/sample.panel.json`, and the app menu is plain text in `base/etc/panel.menu`.
  - The package manager `msk` checks sources **local first**: `remote_order=cdrom,cdn,fallback` (`base/etc/msk.conf`).
  - Numbered `etc/startup.d/` scripts, a `toastd` notification daemon, and `.trt` help pages read by a Help Browser.
  - The root filesystem layout includes `/src` ("Source files", README).
  - Decorations are PNG spritesheets in `base/usr/share/ttk/fancy/`.
- **TorchOS could adopt:**
  - A boot menu where every option explains itself in two lines: safe graphics, boot an earlier checkpoint, verbose boot, recovery shell.
  - An honest first-run tour.
  - Local-first package resolution (cache and ISO before network).
  - TorchOS's own configs, tools and docs readable on disk (`/usr/share/torch/src` or `torch explain`).
  - Panel and menu as small plain-text lists the user edits.
- **Inappropriate:** Rewriting the libc or toolkit. Also note a bus-factor signal: development has left public hosting.

### WasabiOS: just enough OS to run a toy browser that renders example.com beautifully
Source: https://github.com/hikalium/wasabi, MIT, checked 8e23542 (2024-11-12; quiet since).
- **Distinct:** It has a single concrete end-goal. README goals include "Implement a toy OS with just enough features to run a separate toy web browser binary", "Render https://example.com beautifully with a toy browser", "Support some physical x86_64 machine and QEMU" and "No external crates". The non-goal is "Replace the Linux kernel (of course it's too difficult, at least for now ;)".
- **Feel:** I did not run it. It is a teaching codebase with inline comments for beginners.
- **Specifics:**
  - The goal dictates the component list: xHCI/USB, an AX88179 USB-Ethernet driver for real hardware, TCP/IP, and `dig`/`httpget` apps (`os/src`, `app/`).
  - `e2etest/` boots the EFI image in QEMU with OVMF and asserts user-visible claims through the serial console. Test names are claims: `wasabi_os_is_bootable`, `keyboard_is_working`, `network_is_working`, `app_dig_nx`.
  - `scripts/depcheck.rs` regenerates a module dependency graph (`scripts/dep.svg`). `make commit` runs the pre-commit checks, including spellcheck.
- **TorchOS could adopt:** The forcing-function framing: pick one demonstrable end-to-end outcome and let it decide what gets built. Name VM tests as promises a user would recognise, such as `update_can_be_undone_from_boot_menu`.
- **Inappropriate:** The toy scope and the no-dependencies rule.

### Essence: a desktop designed as one object, with tabs for everything and a theme drawn in its own designer
Source: https://gitlab.com/nakst/essence (the GitHub repo only redirects), MIT, checked 0a70170 (2023-08-11, the last commit, so dormant). It received the 2021 Icculus Microgrant (README).
- **Distinct:**
  - Every window is a **container of tabs**, and the tabs can come from different applications. `desktop/desktop.cpp` has `ContainerWindow` holding `WindowTab`s, and each tab has an `ApplicationInstance`.
  - A hung app's tab swaps to a `notRespondingInstance` so it can be force-quit in place.
  - The theme is data (`res/Theme.dat`) produced from `Theme Source.dat` by a custom visual designer (`util/designer2.cpp`) with layers, per-state styles and planned state-transition timelines.
- **Feel (screenshot `indie-src-essence-tabbed-windows.jpg`; a 2021 video shows real hardware):** Pastel pink tab bands, a saturated gradient wallpaper, and cheerful demo content: 2048, Font Book previewing "Looking for a change of mind.", a Teapot.obj viewer, and a `Noodle.uxn` tab running a Uxn app. It is playful, cohesive and instantly recognisable by its tabs.
- **Specifics:**
  - Apps declare themselves in small INI manifests. `apps/text_editor.ini` has `opens_any_textual_file=1` and `use_single_process=1`.
  - Permissions are per application (`APPLICATION_PERMISSION_*` in `desktop.cpp`). The kernel permissions include `ES_PERMISSION_TAKE_SYSTEM_SNAPSHOT` (`help/Permissions.md`, which is mostly a "TODO" stub).
  - A content-type registry (`help/Content Types.txt`) includes a "uxn rom" type.
  - It has a UI inspector (`desktop/inspector.cpp`).
  - Builds were "configured to run on emulators only" (README).
- **TorchOS could adopt:**
  - Make Hyprland **groups** first-class: a styled, labelled tab band, possibly mixing apps, as a workshop "bench". This could become TorchOS's signature visual.
  - One theme *source* compiled to every target, with states (hover, pressed, inactive) defined once.
  - Per-tool manifests declaring what a tool opens and needs.
  - A consistent "not responding" path offering force-quit in place. Check what Hyprland already provides **(unverified)**.
- **Inappropriate:** A custom toolkit and renderer. The project's dormancy shows the single-maintainer risk.

### skiftOS: "deep integration and a cohesive aesthetic", "an artistic pursuit"
Source: https://github.com/skift-org/skift (mirror; development moved to codeberg.org/skift/os), LGPL-3.0, checked 143ddbf (2026-12-12).
- **Distinct:** The README states the goal as aesthetic: "Driven by a dissatisfaction with the fragmented user experiences prevalent in contemporary operating systems, SkiftOS strives for deep integration and a cohesive aesthetic. This project is a labor of love—an artistic pursuit rather than a commercial product." Components: Hjert (capability microkernel), Karm / KarmUI (reactive C++ UI), Hideo (desktop), Vaev (browser engine) and the CuteKit build/package tool. They now live in separate repos (`project.json` externs: karm, hideo, vaerk, …).
- **Feel:** I booted an older v86 image (`indie-skift-old-v86-desktop.png`). It shows a photo wallpaper, a frosted translucent terminal, and a top bar with RAM/CPU sparklines and a "skift OS" watermark. The 2023 screenshot (`doc/screenshots/2023-06-06.png`) is dark, Material-style and polished, and close to GNOME or Windows 11. You recognise it by its quality rather than by anything idiosyncratic.
- **Specifics:**
  - `doc/history.md` records the path: a 2014 VB.NET mock OS ("LoozerOS"), a 2019 C kernel, a 2020 C++ rewrite, a 2021 burnout into a separate C microkernel (BRUTAL), and a 2022 "clean slate" restart in C++20.
  - `doc/screenshots/` holds about 45 dated screenshots from 2014 to 2023, so the visual history is in the repo.
  - `doc/ideas.md` is an app wishlist.
  - The philosophy is three words: Modularity, Simplicity, Modernity.
- **TorchOS could adopt:**
  - A dated screenshot archive as the design record. It is cheap and makes taste visible over time.
  - A philosophy short enough to settle arguments.
  - A reactive UI model for torch's small apps, built with an existing Rust toolkit.
- **Inappropriate:** The repeated from-scratch restarts, which TorchOS has already done once (v1 → v2). Also the generic-modern look.

### SerenityOS: "a love letter to '90s user interfaces", "a system by us, for us"
Source: https://github.com/SerenityOS/serenity, BSD-2-Clause, checked 8be1343 (2027-01-01, sparse checkout).
- **Distinct:** The README says: "the goal is a marriage between the aesthetic of late-1990s productivity software and the power-user accessibility of late-2000s *nix. This is a system by us, for us, based on the things we like." It "flatters with sincerity by stealing beautiful ideas from various other systems." The whole stack is in-house. The browser grew into Ladybird, split off in September 2022; Kling stepped back from Serenity in June 2024 (Wikipedia, "Ladybird (web browser)").
- **Feel:** I booted it in v86 (`indie-serenity-default-theme.png`). It has Windows-2000 bevels, a rust/brown striped title bar, pixel icons, a "Serenity" start button and a taskbar tray. It is sincere and fun. The Default theme's accent `#ab6e4a` and title stripes `#6e2209` sit close to the TorchOS ember palette. That matters: a retro TorchOS would read as Serenity-derived.
- **Specifics:**
  - Themes are one INI each (`Base/res/themes/*.ini`): about 80 named colour roles in `[Colors]`, metrics such as `BorderThickness`, `TitleHeight` and `BorderRadius`, and shadow images in `[Paths]`.
  - WindowServer pushes the theme to every client as one shared buffer (`ConnectionFromClient.cpp`: `async_update_system_theme(Gfx::current_system_theme_buffer())`), so a theme switch repaints all apps immediately.
  - A text HIG (`Documentation/HumanInterfaceGuidelines/Text.md`) sets book-title case for buttons and menus, sentence case for labels and messages, and an ellipsis only when the action needs further input.
  - `AI_POLICY.md` says "Do not use AI… They encourage people to take on larger projects than they can handle".
  - The team publishes YouTube devlogs.
- **TorchOS could adopt:**
  - A small declarative theme file of named roles that regenerates GTK, Qt, kitty, waybar, Hyprland, GRUB and greeter themes and hot-reloads them.
  - A one-page text HIG for every torch tool, installer page and notification.
  - The "by us, for us" stance: optimise for the owner's taste, not market breadth.
  - A crash viewer over `systemd-coredump`.
- **Inappropriate:** Its '90s pastiche and its browser-scale ambitions. The AI-policy warning applies directly to an AI-assisted TorchOS: scope grows faster than understanding.

### Haiku: BeOS's single-team coherence, continued; "specifically targets personal computing"
Source: https://www.haiku-os.org, https://github.com/haiku/haiku, MIT, checked docs @ c98ce85 (2027-01-01). R1/beta6 was announced 2026-08-26 (homepage).
- **Distinct:** A personal-computer OS designed as a whole. "Haiku is an open-source operating system that specifically targets personal computing" (homepage).
- **Feel:** I booted it in v86 (`indie-haiku-desktop-deskbar.png`). The yellow window tab, the Deskbar in the top-right, a DeskNotes sticky note and the leaf logo are unmistakable. It is calm, consistent and quick even emulated.
- **Specifics:**
  - **Package states:** packagefs *activates* packages rather than extracting them. Each transaction moves obsolete packages into an old-state directory under `packages/administrative` "with the current date and time encoded in its name". "As a safe mode/recovery option, the boot loader offers the user to select an old installation state" (`docs/develop/packages/Infrastructure.rst`). The user guide's bootloader page calls this "Select boot volume/state" (hold SHIFT, or tap SPACE on UEFI).
  - **Live queries:** indexed attributes, saved queries stored as formulas, results that update "in real-time" (user guide, queries page).
  - Replicants, Stack & Tile and `hey` scripting **(unverified this pass)**.
- **TorchOS could adopt:**
  - Boot-menu checkpoints presented as **named system states**: date plus the human reason from the torchd journal ("before: install linux-cachyos"), not snapper IDs.
  - Saved live searches ("smart folders") via localsearch/plocate in the file manager and launcher.
  - One unmistakable repeated mark, the equivalent of the yellow tab.
  - A visible split between system-managed and "mine" locations.
- **Inappropriate:** BFS and BeAPI semantics.

### Oberon (Project Oberon 2013; ETH Oberon System 3; A2): a whole workstation one person can understand, where text is the command line
Sources:
- https://www.projectoberon.net
- Wirth, *Project Oberon* (2013 ed.), https://people.inf.ethz.ch/wirth/ProjectOberon/PO.System.pdf
- JS emulator https://schierlm.github.io/OberonEmulator/
- A2: https://en.wikipedia.org/wiki/A2_(operating_system)

Copyright is N. Wirth and J. Gutknecht; I did not check the license.
- **Distinct:** "simplicity and clarity enables a single person to know and implement the whole system" (projectoberon.net). From the book: "it is not an academic toy, but rather a versatile workstation system", and "The entire system compiles itself in less than 10 seconds" (preface).
- **Feel:** I booted both emulators (`indie-project-oberon-2013-v5.png`, `indie-eth-oberon-system3-tiled-tool.png`). The display is tiled: a wide user track and a system track holding `System.Log` and `System.Tool`. Every menu is a line of text; title bars are text commands (`System.Close System.Copy System.Grow`). It is quiet, instant and scholarly.
- **Specifics:**
  - Commands are exported procedures `M.P`, "invoked at any time by pointing at its name in any text visible in any viewer on the display, and by clicking the middle mouse button" (§2.2.2).
  - `System.Tool` is an ordinary editable text full of commands. Users edit it into their own menu.
  - The `*` star marker designates a viewer as an operand.
  - On overlapping windows (§2.2.1): "the benefit of a complication is incommensurate with its cost", so viewers are tiled.
  - A2/Bluebottle later replaced the text UI with a zooming UI while keeping click-to-execute text.
- **TorchOS could adopt:**
  - **Tool texts:** a Markdown "Workbench" note where any `torch …` or shell line is clickable to run, with privileged lines routed through torchd confirmation. Users copy, edit and collect these notes, so the menu becomes their own.
  - A fixed system column on a Hyprland workspace (log, status, tool text).
  - The log as a first-class visible viewer.
  - A build-time budget for torch's own code.
- **Inappropriate:** The Oberon language, single-process design and custom hardware.

---

## Expanded references

### Plan 9 / 9front: one mechanism everywhere (files, namespaces, plumbing)
Source: https://9p.io/sys/doc/plumb.html (Pike), https://9p.io/sys/doc/acme/acme.html (Pike, USENIX 1994), https://9front.org. Plan 9 is MIT-licensed since 2021 **(unverified this pass)**.
- **Distinct:** The plumber is "a new mechanism for inter-process communication in Plan 9". Its rules (pattern → action) decide what clicked text means across all programs, and "Acme now uses the plumber to interpret the right button clicks for it." Acme "applies some of the ideas distilled by Oberon"; "any text anywhere in Acme may be a command"; its state is exposed as files under `/mnt/acme`.
- **Feel:** I booted 9front in v86 (`indie-9front-rio-desktop.png`): grey background, a `stats` graph window and a `term%` window, no panel and no decorations. It is austere and fast. Everything is a window you sweep out with the mouse.
- **Adopt:** A **TorchOS plumber**: one user-editable rules file mapping *content* (URLs, `file:line`, commit hashes, package names, snapshot IDs, `torch` error codes) to actions. The terminal, launcher and notifications all call it. `xdg-open` is type-based; the plumber is content-based, which fits a workshop. Also expose torch state as readable files (`/run/torch/…`).
- **Inappropriate:** 9P everywhere and per-process namespaces for desktop apps.

### Genode Sculpt OS: a component OS where the user sees and rewires the running system
Source: https://genode.org/documentation/articles/sculpt-25-04, AGPLv3 (Genode), checked 2027-01-01.
- **Distinct:** "a component-based desktop operating system that puts the user in the position of full control". The Leitzentrale admin UI "can be toggled at any time by pressing F12", and "The components view displays a live graph of the software components and their relationships."
- **Feel (article screenshot `indie-src-sculpt-24.04-leitzentrale-overlay.png`):** A translucent overlay over the running desktop. It shows a wired component graph with per-component RAM and capability meters (e.g. "72.760 MiB / 76.0 MiB"), and an Update panel listing dated system images, each with Install.
- **Specifics:** A config filesystem (intent) is separate from a report filesystem (observed state). "Copying a file to the config root overrides the Sculpt manager's automatic management, and removing it hands control back" (article). Packages come from a depot of trusted providers. Rollback: "you can easily switch back to the previous one."
- **Adopt:**
  - A **control room** overlay on one key, showing services, torchd operations, snapshots, resource use and what changed recently.
  - A config/report split (`/etc/torch` is what I asked for; `/var/lib/torch/reports` is what `torch doctor` observed).
  - The override rule: drop a file into the user layer to take control of a managed config, delete it to give control back. This generalises TorchOS's `local.lua`.
- **Inappropriate:** The capability microkernel and the non-Unix environment.

### Arcan: a one-developer display engine built around resilience and scriptability
Source: https://arcan-fe.com/about/, https://github.com/letoram/arcan/wiki/Shmif. I did not check the license.
- **Distinct:** "a robust and portable multimedia engine" with a Lua scripting interface. Durden is a Lua-scripted desktop; Cat9 is a shell that "sidesteps terminal protocols entirely"; A12 is a network protocol for a "fully networked desktop". SHMIF gives clients a fallback connection point "to be able to resume a connection later, should the server crash" (wiki).
- **Adopt:** Treat compositor-crash survival as a requirement to measure. Qt 6.6 added compositor handoff recovery (OSNews, https://www.osnews.com/story/137042/); check what Hyprland apps survive. Restore workspace layout after a crash. The Cat9 idea of command output as objects suits torch's JSON-emitting CLI.
- **Inappropriate:** Replacing Wayland or Hyprland.

### Theseus and Redox (brief)
- **Theseus** (https://github.com/theseus-os/Theseus, MIT) aims for "easier and more arbitrary live evolution and runtime flexibility". **Adopt:** a rule that no torch update needs a logout unless it touches the kernel or compositor.
- **Redox** (Wikipedia; MIT; 0.9.0 on 2024-09-09) has ported COSMIC's terminal, file manager and editor since May 2024. **Lesson:** even a from-scratch OS borrows a mainstream app suite. That supports TorchOS's split: own the shell, the recovery path and the small tools; borrow the apps.

### KolibriOS: speed and smallness as personality
Source: https://kolibrios.org/en/, GPLv2. Kernel and drivers are "written entirely in FASM assembly". It "boots in less than few seconds from power-on to working GUI" and needs "an i586 processor, and 12 MB of RAM".
- **Feel:** I booted it in v86 (`indie-kolibrios-desktop.png`): pixel-art icons in uppercase pixel labels, a dithered monochrome treehouse-planet wallpaper on a starfield, and many small games. It is charming and instant.
- **Adopt:** Make speed visible as character, with small, instant native utilities and a coherent pixel-art icon set for torch's own tools. **Inappropriate:** Assembly, and hardware support breadth.

### RISC OS: an application is a folder you can see
Source: RISC OS Open wiki (Application Resource Files), https://en.wikipedia.org/wiki/Application_directory. Apache-2.0 since 2018 **(unverified)**.
- **Specifics:** `!App` directories contain `!Run`, `!Boot` (run when the Filer first sees the app), `!Sprites` (icons) and `!Help`. Drag-to-save and the icon bar **(unverified this pass)**.
- **Adopt:** User-made tools as **self-describing folders** in `~/Tools/<name>/` (run script, icon, help, manifest), picked up by the launcher live. Copy the folder to share it; delete it to uninstall.

### AmigaOS / AROS: every app is scriptable, and names are logical
Source: https://en.wikipedia.org/wiki/ARexx. ARexx shipped with AmigaOS 2.0 in 1990; "An ARexx script can execute commands and functions in multiple applications." (The AROS site returned 403.)
- **Adopt:** One user-facing scripting surface across TorchOS's own tools. TorchOS already has Hyprland's Lua and torch's JSON CLI, so expose torch tools as Lua functions in the user's config. Amiga-style logical names (`Projects:`) map onto XDG dirs and Btrfs subvolumes **(idea, untested)**.

### NeXTSTEP / OpenStep / GNUstep: Services
Source: https://en.wikipedia.org/wiki/Services_menu. It "originated in the NeXTSTEP operating system" and was carried into macOS and GNUstep. Services "accept input from the user selection, process it, and optionally put the result back in the clipboard". Its known failure is that it "tends to clog up with dozens of entries quickly".
- **Adopt:** **Actions on selection:** select text anywhere, press one key, and the launcher offers a short, curated list from small declarative action files. It pairs with the plumber. Keep the list short by default to avoid the clutter failure.

### Smalltalk-80 (Ingalls): personal mastery as a design test
Source: Ingalls, "Design Principles Behind Smalltalk", BYTE, Aug 1981: "If a system is to serve the creative spirit, it must be entirely comprehensible to a single individual." "A system should be built with a minimum set of unchangeable parts".
- **Adopt:** Use the quote as a size test for the TorchOS-owned layer (torch, torchd, configs, shell glue): can the owner read it in a weekend? **Inappropriate:** Image-based persistence.

### Dusk OS / Collapse OS: purpose-driven constraints, and "operators" rather than users
Source: https://git.sr.ht/~vdupras/duskos, CC0, checked ac1cc5e (2026-12-31).
- **Distinct:** "Its primary purpose is to be maximally useful during the first stage of civilizational collapse" (README). "Dusk doesn't have users, but operators… what we traditionally call UI… has to be called OI" (`fs/doc/design/oi.txt`). The editor edits "live text documents that hold the tools through which you build ad-hoc tools".
- **Specifics:**
  - A planned Dashboard uses a "LEAP key style" quasimode: it "shows up as long as the key is pressed and disappears when it's de-pressed" (`oi.txt`).
  - The `TRUST` file explains, step by step, how to audit the build for data-exfiltration risk before running it.
  - Its C compiler is under 45 KB of code against tcc's 1400 KB (`fs/doc/design/simple.txt`).
- **Adopt:**
  - A **hold-to-peek** status and control view: a Hyprland bind on press and release shows the overlay only while the key is held.
  - A human "verify this ISO in five minutes" page wrapping `verify-release.sh`.
  - Tool texts (see Oberon).
- **Inappropriate:** Unsigned distribution, and Forth.

### TempleOS: total cohesion from total personal control (cautionary, with respect)
Source: https://en.wikipedia.org/wiki/TempleOS. One developer, Terry A. Davis, wrote over 100,000 lines. It runs 640×480 with 16 colours, a single address space in ring 0, no networking, and the JIT-compiled HolyC serves as both language and shell. The DolDoc hypertext format with embedded sprites is **(unverified this pass)**.
- **Lesson:** Radical constraint produced a system with one voice, where every document, program and shell line shared one language. But a vision that answers only to one person's needs (no networking, no protection) cannot become anyone else's computer. TorchOS's "personal" should mean *personalisable by its user*, not *only its author's*.

### Sortix: a one-developer OS with real release engineering
Source: https://sortix.org, ISC **(license unverified)**. It is "a new self-hosting modern POSIX operating system" by Jonas 'Sortie' Termansen and contributors. An interactive installer, `tix upgrade`, an `autoupgrade` daemon, preconfigured automatic installs, and infrastructure that runs on Sortix. It says plainly that it is "not secure against attacks from local users".
- **Adopt:** Dogfood the build and publish pipeline on TorchOS itself. Publish an explicit "what TorchOS does not protect against" statement next to the threat model.

### Astral and Managarm: hobby kernels converge on Linux userspace
Sources: https://github.com/Mathewnd/Astral (MIT): "X.org, wine, fvwm3, gcc, bash, quake, vim and more"; current goals are an installer and being "Fully self hosting". https://github.com/managarm/managarm: "Pragmatic microkernel-based OS with fully asynchronous I/O", "good compatibility with Linux at the user space level", and it runs Weston and KDE Plasma 6.
- **Lesson:** Usability pulls kernel projects toward the Linux app ecosystem. TorchOS starts where they are heading, so its differentiation has to live above the kernel and package layer.

### Historic solo desktops: SkyOS and Syllable
Sources: Wikipedia, "SkyOS" and "Syllable Desktop".
- SkyOS (closed source, 1996–2009, US$30 paid beta): "Kernel and device drivers updates were solely worked on by Szeleney."
- Syllable forked AtheOS in 2002 after its sole developer went inactive; its last release was 0.6.7 in April 2012.
- **Lesson:** Bus factor and the hardware treadmill kill solo desktops. Linux removes the driver treadmill; TorchOS's own layer must still be reproducible by someone other than its author and agent.

---

## 1. Patterns: what makes a small OS feel cohesive and recognisable

1. **One sentence of intent that excludes things.** Serenity (late-'90s UI plus 2000s *nix power), WasabiOS (render example.com), Dusk (the first stage of collapse) and Oberon (one person can know the whole system). Each sentence rules features out as well as in.
2. **One signature visual element, repeated everywhere.** Haiku's yellow tab, Essence's tab bands, Serenity's striped title bars and bevels, KolibriOS's pixel icons, Oberon's text menus. Skift is polished but has no such mark, so it reads as generic-modern.
3. **One mechanism used everywhere, rather than many features.** Oberon commands, Plan 9 files and the plumber, ARexx ports, Haiku attributes and states, Sculpt's config and report filesystems.
4. **The same hand from boot loader to desktop.** ToaruOS's bootloader menu and desktop share a voice. Serenity and Haiku theme everything. For TorchOS, GRUB, greetd, Calamares, Plymouth, Hyprland, waybar and torch output must share one design system and one copy voice.
5. **Honest copy.** ToaruOS's "hobby project" tutorial, Dusk's TRUST file, Sortix's security disclaimer, Scarlet's verification limits, Essence's "emulators only". Honesty reads as craftsmanship.
6. **Playful demos ship by default.** Mandelbrot, Mines, 2048, Teapot, Boxcraft, KolibriOS games. They signal delight and double as rendering and performance smoke tests.
7. **Named subsystems with a naming scheme.** Misaka, Yutani and Kuroko; Karm, Hideo and Hjert; Scarlet's "Akane". The names give the project a personality beyond the logo.
8. **Visible history.** Skift's dated screenshots, Serenity's devlog videos, Scarlet's blog and dated verification notes.
9. **System state presented as something you can inspect.** Sculpt's component graph, Oberon's `System.Log` viewer, 9front `stats`, skift's panel sparklines.

## 2. Central objectives

**How each project states its driving goal (verbatim where quoted):**

| Project | Stated goal |
|---|---|
| WasabiOS | "just enough features to run a separate toy web browser binary"; "Render https://example.com beautifully" |
| SerenityOS | "a love letter to '90s user interfaces"; "a system by us, for us, based on the things we like" |
| skiftOS | "deep integration and a cohesive aesthetic"; "an artistic pursuit rather than a commercial product" |
| ToaruOS | "complete, independent … original to the project and has no third-party dependencies" |
| Scarlet | "one kernel, from full desktop to unikernel, on hardware or on another OS" |
| Haiku | "specifically targets personal computing" |
| Project Oberon | "a single person to know and implement the whole system" |
| Sculpt | "puts the user in the position of full control" |
| Dusk OS | "maximally useful during the first stage of civilizational collapse" |
| KolibriOS | "tiny yet incredibly powerful and fast" |
| Sortix | "a new self-hosting modern POSIX operating system" |
| Smalltalk | "entirely comprehensible to a single individual" |
| Essence | no single stated goal; the README is a feature list |

**Candidate central objectives for TorchOS.** Each forces concrete decisions.

**A. "Nothing you try can cost you your computer."** Reversibility becomes a licence to experiment: the workshop.
- Every mutating path (pacman, AUR, Flatpak, dotfiles, kernel, firmware settings we control) goes through torchd with a pre-checkpoint and a human reason.
- Boot-menu states carry names and "what changed".
- A "try" mode for experiments (a distrobox or overlay scratch system).
- Time-to-recover on the reference laptop is the headline metric.
- The installer must create the recoverable layout, or refuse.
- The risk: on its own, this reads as a safety feature, not a reason to love the OS.

**B. "You can understand all of TorchOS's own layer."** Smalltalk and Oberon personal mastery.
- A line budget for torch-owned code, tracked in CI.
- One config language, either Lua (already Hyprland's) or TOML.
- `torch explain <path|unit|key>` gives provenance for every managed file.
- Source and docs on disk.
- No new daemon without removing one.
- Everything torch prints is documented in one place.

**C. "The computer remembers how you made it yours."** Portable, replayable personalisation.
- Every customisation (packages, dotfiles, theme, keybinds, tool texts) is captured as a diffable record.
- `torch export` and `torch replay` restore it onto a fresh install, tested in the VM loop.
- A workshop logbook (torchd journal plus user notes) you can read years later.
- The installer offers "restore my setup".

**D. "Instant on ordinary hardware."** KolibriOS and Haiku speed as personality.
- Published budgets on the LG Gram: boot-to-desktop, launcher keypress-to-paint, idle RAM, battery.
- Minimal default services.
- Native small tools instead of Electron.
- Perf regressions fail CI.
- Aesthetic choices are limited by frame cost (blur and animation budgets).

**E. "Text is the interface to everything."** Oberon, acme and plumber.
- A plumber daemon and rules file.
- Tool-text notes with runnable lines.
- Actions-on-selection.
- The launcher doubles as a command line.
- Every torch command has stable, human-readable and JSON output.
- This is the most *distinctive* objective, but the least convenient for non-technical users.

**Recommended pairing to discuss: C as the objective, A and E as its mechanisms.** The computer becomes increasingly yours because every change is recorded, reversible and replayable, and the record is readable text. This is my recommendation, not a decision.

## 3. Top 12 concrete ideas for TorchOS (ranked)

1. **Named system states in the boot menu** (Haiku states, ToaruOS explained toggles, Sculpt image list). Each grub-btrfs entry shows a date plus the torchd journal reason, and one "what changed" line. This transfers directly: TorchOS already has the snapshots, the journal and the grub-btrfs hook.
2. **Tool texts / Workbench notes** (Oberon `System.Tool`, Dusk OI, acme). A Markdown note where command lines are clickable, with privileged lines confirmed via torchd. Any text viewer or terminal can implement it; it needs no kernel.
3. **A plumber** (Plan 9). One rules file mapping content patterns to actions, used by the terminal, launcher and notifications. It is a user daemon plus a `wl-paste`/URL handler; `xdg-open` stays the fallback.
4. **One theme source compiled to every surface, live** (Serenity INI roles, Essence designer). A `theme.toml` of roles and metrics generates GTK, Qt, kitty, waybar, Hyprland, GRUB, greeter and Calamares, then reloads each. These are file generators plus reload signals, all existing Linux mechanisms.
5. **Control room overlay, hold-to-peek** (Sculpt Leitzentrale, Dusk LEAP dashboard). Services, torchd operations, snapshots, resource meters and recent changes while a key is held. It is a layer-shell surface with Hyprland press/release binds.
6. **Config/report split with a clean override rule** (Sculpt). Intent lives in `/etc/torch` and `~/.config/torch`; observations live in a reports directory. A user file overrides a managed one, and deleting it hands control back. This is plain files and systemd paths.
7. **Bundles and profiles with one lock for the ISO** (Scarlet). base, desktop, workshop and compat bundles, a pinned Arch Archive date plus repo hashes, and a diffable manifest between releases. archiso already takes package lists; this adds structure and pinning.
8. **Actions on selection** (NeXT Services, ARexx). Select, press a key, get a curated action list from small declarative files. It uses the primary selection, `wl-paste` and the launcher.
9. **A text HIG and an honest first-run tour** (Serenity `Text.md`, ToaruOS tutorial). One page of copy rules and a short tour that says what TorchOS is not yet. This is documentation and one small app.
10. **User tools as self-describing folders** (RISC OS `!App`, Essence INI manifests). `~/Tools/<name>/` holds run, icon, help and a manifest, and the launcher watches the directory. This is plain directories plus inotify.
11. **Promise-named end-to-end tests plus dated, limit-stating verification notes** (WasabiOS `e2etest`, Scarlet docs). The VM harness already exists; rename the tests and report them as user promises.
12. **A "verify this ISO yourself" page** (Dusk `TRUST`, Sortix disclaimer). Five minutes with `verify-release.sh`, plus a plain "what TorchOS does not protect against". It is documentation over existing scripts.

Honourable mentions:
- Essence-style cross-app tab groups as the signature visual.
- Crash-viewer over coredumps (Serenity CrashReporter).
- Compositor-crash layout restore (Arcan).
- A dated screenshot archive (skift).
- Default playful demos that double as render tests.

## 4. Traps seen in these projects

- **Rewrite loops.** skift restarted three times (C, then C++, then BRUTAL in C, then C++20 from a clean slate), and burnout is named in its history. TorchOS already rebooted once (v1 → v2). Another restart would repeat the pattern.
- **Hand-rolling everything.** It took ToaruOS 15 years. Essence's custom toolkit and designer went dormant in 2023, and `Permissions.md` is still "TODO". For TorchOS the equivalent trap is writing a custom toolkit, compositor or installer when configuration would do.
- **Bus factor.** SkyOS died on drivers one person maintained. Syllable began because AtheOS's sole developer vanished. ToaruOS left public hosting. TorchOS's layer is maintained by one owner plus agents: keep it small and reproducible from the repo alone.
- **Breadth that dilutes identity.** Scarlet has a hypervisor, containers, unikernels, a YouTube client and a voxel game. Serenity's browser outgrew the OS and left as Ladybird. TorchOS's version: AI, gaming, a compat layer zoo and a custom shell all at once.
- **Polish without idiosyncrasy.** skift 2023 looks like GNOME or Windows 11. Quality alone is not identity.
- **Borrowed identity.** Serenity's look is openly borrowed from the '90s, and its brown-orange default is near the TorchOS palette. Copying Decker, Serenity or Haiku styling would make TorchOS read as a tribute act.
- **A purely personal vision.** TempleOS: no networking and no protection, by design. Dusk's unsigned distribution. "Personal" must not mean "unusable by anyone but the author".
- **AI-accelerated scope.** Serenity's policy: LLMs "encourage people to take on larger projects than they can handle". The 2025–26 wave of AI-built hobby OSes (e.g. VibeOS, per search results) is hard to tell apart. Agent velocity makes scope creep cheap; the central objective has to say no.
- **Emulator-only success.** Essence shipped "configured to run on emulators only". TorchOS is likewise verified only in VMs, with real hardware still outstanding. Reports should keep saying so until that changes.
- **Docs larger than the experience.** Scarlet's docs are enormous and many are contracts. Documentation can become the product instead of the computer.

## 5. Screenshots saved

All are in `<session scratch>/research/shots/`:
- `indie-toaruos-bootloader-toggles.png`: ToaruOS 2.1 bootloader in v86, with boot modes plus checkbox toggles (booted).
- `indie-toaruos-v21-desktop.png`: ToaruOS 2.1 desktop in v86 with its top panel (booted).
- `indie-src-toaruos-2.3-desktop-2026.png`: ToaruOS 2.3 with apps, sysinfo, bim and Mines (project screenshot, klange.dev).
- `indie-serenity-default-theme.png`: SerenityOS in v86, Default theme with the brown striped title bar and taskbar (booted).
- `indie-haiku-desktop-deskbar.png`: Haiku in v86 with the yellow tab, Deskbar and DeskNotes (booted).
- `indie-project-oberon-2013-v5.png`: Project Oberon 2013 (V5) in the JS emulator, with tiled System.Log and System.Tool (booted).
- `indie-eth-oberon-system3-tiled-tool.png`: ETH Oberon (PC Native 2003) in v86, with the System.Tool command text (booted).
- `indie-9front-rio-desktop.png`: 9front rio in v86 with `stats` and `term%` (booted).
- `indie-kolibrios-desktop.png`: KolibriOS in v86, with pixel icons and the dithered wallpaper (booted).
- `indie-skift-old-v86-desktop.png`: an older skiftOS build in v86 with a translucent terminal (booted; not current skift).
- `indie-src-essence-tabbed-windows.jpg`: Essence with cross-app tab bands (project screenshot, nakst.gitlab.io).
- `indie-src-scarlet-1.0-desktop.png`: Scarlet 1.0 "Akane" desktop (repo `docs/assets/screenshots/`).
- `indie-src-sculpt-24.04-leitzentrale-overlay.png`: Sculpt OS Leitzentrale with the component graph and update image list (genode.org article image).

Not covered: the OSDev.org forum showcase thread returned HTTP 403, so OSDev/r/osdev showcase patterns are not surveyed directly. WasabiOS, Theseus, Redox, RISC OS, AROS and Sortix were not run.
