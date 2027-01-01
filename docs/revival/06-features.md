# 6. Feature hierarchy and original feature ideas

Four tiers. A tier is not started until the one above it works on the Gram. Inside a tier, order follows the
product vision the owner picks ([04-product-visions.md](04-product-visions.md)); the tiers themselves hold for
every vision.

Status: **have** (verified in a VM) · **part** (exists, incomplete or unverified) · **gap** (missing) · **idea**.

## Tier 1. Foundation: it works, every day, on real hardware

Nobody loves an OS that loses Wi-Fi after suspend. This tier is invisible when it works.

| Area | Status | Notes |
|---|---|---|
| Install (UEFI, erase disk, Btrfs) | have | VM only; Gram pending |
| Boot, login (greetd/tuigreet) | have | greeter is a plain TUI: also an identity surface (Tier 3) |
| Updates (`torch update`, signed repo) | have | pre/postflight (space, power, Arch news, `.pacnew`) is a gap |
| Checkpoints and rollback | have | R-B/C/E gaps ([02](02-technical-plan.md)) |
| Snapshot boot from GRUB | have | rollback *from* it is broken (R-B) |
| Suspend/resume, lid, battery, brightness, Wi-Fi, Bluetooth, audio | gap | untested: no hardware yet |
| Admin prompts in GUI apps (polkit agent) | gap | installed, never started |
| Korean input (fcitx5-hangul) and Hangul fonts | part | installed, never exercised; should be a first-class default, not an afterthought |
| Printing, scanning, external displays, hotplug | part / gap | cups installed; nothing tested |
| Firmware updates (fwupd) | part | installed; no UI |
| Backups (not snapshots) | gap | snapshots ≠ backups; no backup story exists |

## Tier 2. Everyday desktop: the things used a hundred times a day

| Area | Status | Notes |
|---|---|---|
| Launcher | part | Wofi, unstyled beyond basics |
| Bar, notifications, OSD | part | Waybar/Mako/SwayOSD; swayosd doesn't render in the VM |
| Window management and workspaces | part | Hyprland dwindle defaults; paradigm is a decision ([05](05-creative-directions.md)) |
| Files | part | Nautilus |
| Screenshots, clipboard history, color picker | have | grim/slurp/satty, cliphist, hyprpicker |
| Settings | gap | no Torch settings surface; Hyprland config is the settings |
| App install (`torch install`) | have (CLI) | no GUI; Flatpak/Wine paths unexercised |
| Lock, idle, power menu | part | hyprlock/hypridle/wlogout, default looks |
| Help and docs, offline | gap | docs live in the repo only |

## Tier 3. Identity: the surfaces TorchOS owns

These are where a recognizable character lives, because TorchOS doesn't own Firefox or LibreOffice. Each one is
small, which is what makes a handcrafted finish feasible for a very small team.

Boot menu (GRUB theme) → greeter → first-boot → desktop (wallpaper, bar, launcher, notifications) → lock screen →
power menu → installer (Calamares QML branding) → recovery UI → `torch` CLI output → system sounds → cursor →
icons of Torch's own tools → the docs' own look.

Rule proposed for this tier: **one source of design tokens** (palette, type, spacing, motion, sound) generates
every surface's config, and the WCAG contrast check in `scripts/verify_palette.py` fails the build.

## Tier 4. Reasons to exist: original features

Ideas, not commitments. Each says what it builds on in today's code, how big it is, and which vision it serves
(V1–V6 in [04](04-product-visions.md)). The strongest candidates are marked ★.

### Built on the recovery machinery that already exists

- ★ **Try mode** (V1). "Reboot into a copy of this system; anything you do there vanishes unless you keep it."
  grub-btrfs already boots a snapshot on a writable overlay that is discarded on the next boot; `torch try`
  makes that deliberate: checkpoint, reboot into it, and on return ask *keep or drop*. Keeping uses the R-B
  rollback. It turns "experiment on your OS" from brave into casual. Size: medium (mostly R-B plus UX).
- ★ **Save points with captions** (V1, V2). Checkpoints get a sentence, an optional screenshot of the desktop at
  that moment, and an age. The list reads like a photo roll, not a table of numbers. Size: small.
- **Diff before rollback, in words** (V2, V4). "Rolling back to Tuesday removes Krita and 3 dependencies, restores
  your old Waybar config, keeps /home." Snapper already computes the file diff; this is a summary over packages
  and Torch-known config. Size: medium.
- **Known-good marks** (V2). After a week without incidents, a checkpoint is marked known-good automatically;
  recovery offers those first. Size: small.

### Memory: the computer remembers how it became yours

- ★ **Almanac** (V2). A readable, local, append-only record of the machine's life: installs, removals, settings
  changes made through Torch, kernel changes, rollbacks, plus notes the owner adds ("tried Niri, went back").
  Plain text (one file per month), greppable, printable. It is the content model the old "ledger" direction
  proposed, refocused on *personal history* rather than auditing. Source data: `torchd` journal + pacman log +
  Torch config diffs. Size: medium.
- ★ **Transplant** (V2, V6). Carry your setup to a new machine: packages (repo/AUR/Flatpak), Torch config
  layers, selected dotfiles, distroboxes, fonts, keybindings. Shown as a plan first, applied through `torchd`,
  recorded in the almanac. Size: large; the plan format can start as `torch almanac export`.
- **Factory diff** (V2, V4). "What have I changed since install?" One command that lists packages added/removed,
  config files that differ from the packaged default, enabled services. Works because Torch's defaults would live
  in package-owned files (direction spec §4.6 layering). Size: medium.

### Comprehension: ask the computer why

- ★ **Why?** (V4). Point at anything (a window, a tray icon, a process, a file, a network connection, a running
  service) and get: what it is, which package owns it, when it arrived (almanac), why it is running (autostart,
  systemd unit, socket activation), what it costs (CPU, memory, power estimate). Hyprland IPC gives window →
  PID; the rest is `/proc`, pacman, systemd. Size: medium; the curated plain-language layer is the long tail.
- **Machine weather** (V4, V5). A tiny ambient indicator of what the machine is doing: calm, busy, warm, on
  battery saver, updating, snapshotting. One glyph, not a dashboard. Size: small.
- **Doctor as a conversation with the system, not AI** (V4). `torch doctor` grows a known-failure catalog
  (direction spec III-2) with fixes that are typed `torchd` operations. Size: medium, incremental.

### Workshop: making and experimenting

- ★ **Benches** (V1). A project folder that carries its own disposable environment (distrobox or
  systemd-nspawn), its own notes, and its own checkpoints (a Btrfs subvolume per bench, so "fork this project
  to try something" is an instant snapshot). `torch bench new`, `bench fork`, `bench drop`. Size: large.
- **Scratch** (V1). A place that empties itself: files older than N days go to a visible "compost" before
  deletion; scratch subvolume excluded from snapshots. Size: small.
- **Jigs** (V1, V3). Tiny personal automations (a keybinding, a bar widget, a script) created from a template,
  listed in one place, removable in one step, recorded in the almanac. Size: small.

### Handmade tools (the toybox)

- ★ **Kindling**, a card-stack tool in Decker's spirit (V3): make small personal tools, notes, widgets and
  interactive documents out of cards, fields and buttons, with a small scripting language; a stack can be pinned
  to the desktop as a widget. Decker itself is MIT-licensed and could be *shipped and themed* before anything is
  built, but only as an English-only extra: it cannot show Hangul (its text is a one-byte encoding) and exposes
  nothing to screen readers. Size: shipping Decker is small; building our own, with Korean and accessibility, is
  very large.
- **Desk accessories** (V3). A coherent set of small native tools in one visual language: notepad, clock and
  timer, calculator, color picker/palette, sound recorder, pixel sketchpad. Each tiny, instant, keyboard-first.
  Size: small each; the shared toolkit is the real cost (decision D5).
- **System sounds that are part of the design** (V3). A small sound set (checkpoint taken, rollback done,
  plugged in, screenshot), off or quiet by default, one toggle. Size: small.

### Resilience and offline

- **Offline by default** (V5). ArchWiki offline (`arch-wiki-docs`), Torch docs and man pages in the launcher,
  package cache kept for the last N transactions so a rollback never needs the network. Size: small.
- **Resource budget in CI** (V5). Idle RSS, boot-to-greeter time, package count and install size are measured on
  every release and compared with the previous one (see [07](07-performance.md)). Size: medium.
- **Lean default + bundles** (V5). `torch install @creative`, `@dev`, `@windows`. Measured today: the full
  optional set adds 4.1 GiB to a 4.6 GiB default (installed size). Size: small.

### Your own OS

- **Forge** (V6). Turn your configured machine into your own named, installable ISO: your packages, config
  layers, palette, wallpaper, name, built with the existing `build-iso.sh` path and booted in a VM before it's
  offered. TorchOS itself becomes one forge output. Size: large, but much of the machinery exists.

### Added from the reference survey

Ranked and sourced in [03](03-reference-survey.md#ideas-worth-adopting-ranked-across-all-six-notes). Most are thin
layers over machinery TorchOS already has.

- ★ **Named states in the boot menu** (Haiku). Each snapshot entry shows its date, the torchd journal's reason
  ("before: install linux-cachyos") and one "what changed" line, not a snapper number. Size: small.
- **Keep this one** (Omarchy's restore flow; CachyOS's failure case). From a snapshot boot, one action makes it
  the system, sets the next boot correctly and leaves "Before restore" in the menu. This is R-B with a good
  name. Size: medium (R-B itself).
- **Tool texts** (Oberon, acme). Notes whose `torch …` lines run when clicked; privileged lines still go through
  torchd's confirmation. Users collect their own. Size: small to medium.
- **Edit this** (Decker, HyperCard, Sugar). Every TorchOS-owned surface (bar module, launcher, greeter text) has a
  way in: a save point is taken, then the right file opens at the right line, with one-click revert. Size: medium.
- **Oops strip** (Kid Pix, Picotron's Anywhen). The last few system changes as cards, each revertible, with an
  optional sound. Size: small over the R-A journal.
- **Palette grammar** (Quicksilver). In the launcher, pick an object (file, package, save point), then a verb,
  then an optional target. TorchOS's verbs are its distinct content. Size: medium.
- **`torch rollcall`** (Omarchy). A read-only hardware check that is safe to paste publicly (pass/fail/skip with
  reasons, `--json`). Needed for the Gram anyway. Size: small.
- **Factory reset** (Omarchy, Pop Refresh, ChromeOS Powerwash). The installer keeps an `@factory` snapshot;
  `torch reset` returns to it, optionally keeping `/home`. Size: small to medium.
- **Privacy light** (yami, phones). The bar shows which program is using the mic, camera or screen. Size: small.

## What to leave out

- An app store with ratings and accounts. `torch install` plus a small GUI over its plan is enough.
- A settings app that reimplements GNOME Settings. Own only what Torch owns (appearance, power profile,
  checkpoints, almanac, updates); link out for the rest.
- Widgets-as-dashboard (weather, stocks, news). Contradicts both the restraint and the performance goal.
- AI as a foundation. Kept optional and later, as agreed.
