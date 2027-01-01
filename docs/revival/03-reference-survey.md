# 3. Reference survey

About a hundred systems, tools and devices, surveyed in six research notes. This page is the summary; the notes
hold the evidence, quotes, commits checked and licences:

| Note | Covers |
|---|---|
| [`creative.md`](../research/2027-01/creative.md) | Decker, Uxn/Varvara, Hundred Rabbits, HyperCard, Picotron, Bitsy, Playdate, Kid Pix, Sugar, Plan 9, permacomputing … (20) |
| [`indie-os.md`](../research/2027-01/indie-os.md) | Scarlet, ToaruOS, WasabiOS, Essence, skiftOS, SerenityOS, Haiku, Oberon, Sculpt, Arcan, RISC OS, KolibriOS … (25) |
| [`distros.md`](../research/2027-01/distros.md) | Omarchy, CachyOS, Bluefin, NixOS, AerynOS, Alpine, Tails, Qubes, Endless … (24) |
| [`shells-wm.md`](../research/2027-01/shells-wm.md) | COSMIC, Niri, Quickshell, yami, Noctalia, river, Wayfire, acme, launchers, greeters … (~40) |
| [`visual-language.md`](../research/2027-01/visual-language.md) | Playdate OS, Teenage Engineering, Nothing OS, classic Mac, Haiku icons; pixel and Korean type; icons; motion; palettes |
| [`performance.md`](../research/2027-01/performance.md) | published baselines and measurement methods (summary in [07](07-performance.md)) |

**How each reference is recorded:**
- its central idea, in its own words where it states one;
- what makes it distinct;
- how it feels to use (run in an emulator or browser where possible);
- specific features;
- what TorchOS could adopt or reinterpret;
- what would be inappropriate for TorchOS, and why.

Claims are marked where they are second-hand or unverified. Screenshots were taken but are **not committed**: they
are other projects' images. larperCord is not among the references.

## The required references

### Creative

| Reference | Central idea | Take | Leave |
|---|---|---|---|
| **Decker** (MIT) | A HyperCard-style deck where every document is also a toolkit | The Listener, where `me` is whatever you point at; all state in visible widgets; "locking is a polite suggestion"; one self-contained HTML file per deck | As a UI substrate: its text encoding **cannot show Korean** (`format.md`, DeckRoman). Its canvas has no accessibility tree and no reduced-motion handling. Its classic-Mac frame is pastiche |
| **Uxn / Varvara** (MIT) | A virtual computer small enough to rebuild in a weekend: "amber for software" | A *t-shirt test* (the recovery model fits on one printed card); a *slow-computer rule* (judge TorchOS on the slowest supported machine); plain data formats | Shipping ROMs as apps: no system clipboard, no input method, tiny bitmap fonts |
| **Hundred Rabbits tools** (MIT/ISC) | Small sharp tools made to feel like one place by tiny shared conventions | One theme file that is its own preview; a per-tool shortcut manifest; a "changed since last save" glyph; empty states that teach | Their contrast: the Theme Benchmark gives full marks at 2:1, and defaults measured 1.34–3.66:1. Site art and text are BY-NC-SA |

### Engineering

| Reference | Central idea | Take | Leave |
|---|---|---|---|
| **Scarlet** (MIT) | One Rust kernel, many ABIs, images composed from bundles | Package sets as named **bundles** plus one lock (a pinned Arch Archive date); separate tags for distro and components | Nix as the engine; breadth that hides what it's *for* |
| **ToaruOS** (NCSA) | Everything original, one person, since 2011 | Boot options that explain themselves in two plain lines; an honest first-run tour ("hobby project… may be missing"); local-first package sources | Rewriting libc or a toolkit. Development has left public hosting (bus factor) |
| **WasabiOS** (MIT) | Just enough OS to render example.com beautifully | One demonstrable outcome decides what gets built. VM tests named as promises: `update_can_be_undone_from_boot_menu` | Toy scope; no-dependencies rule |
| **Essence** (MIT, dormant) | A desktop designed as one object; every window is a set of tabs, even across apps | Hyprland groups as a styled, labelled tab band, a possible signature visual; one theme source with states defined once | A custom toolkit (why it went dormant) |
| **skiftOS** (LGPL) | "An artistic pursuit rather than a commercial product" | A dated screenshot archive as the design record; a three-word philosophy | Its three from-scratch restarts; polish without an idiosyncrasy |
| **SerenityOS** (BSD) | "A love letter to '90s user interfaces… by us, for us" | A theme of ~80 named roles pushed live to every app; a one-page text style guide | '90s pastiche. Its brown-orange default sits **close to the TorchOS palette**, so a retro TorchOS would read as Serenity-derived. Its AI policy warns that agents encourage scope beyond understanding |
| **Haiku** (MIT) | A whole personal-computer OS from one team | **The boot menu offers earlier system states by date.** Map grub-btrfs entries to the torchd journal's reason ("before: install linux-cachyos"), not snapshot numbers. One unmistakable repeated mark (its yellow tab) | BFS/BeAPI specifics; copying its look |
| **Oberon** | One person can know the whole system; any text is a command | **Tool texts:** notes whose `torch …` lines run when clicked, with privileged lines confirmed through `torchd`. A visible log | The language, single-process design, custom hardware |

### Practical

| Reference | Central idea | Take | Leave |
|---|---|---|---|
| **Omarchy** (MIT) | One person's taste, maintained as a product (Arch + Hyprland) | **Its restore flow:** boot a snapshot, then "make it permanent" at the next restart, leaving "Before restore" in the menu. A stable mirror one month behind Arch. `rollcall` hardware check. `@factory` reset. Themes as folders with code stripped from third-party themes. Plain-language VM acceptance tests | Its migration markers live in `/home`, so a rollback doesn't undo them (a trap TorchOS can still avoid). 793 commands; founder-centred identity; retro skins TorchOS would inherit for free |
| **CachyOS** | Arch rebuilt for speed, with a tuning and toolbox layer | x86-64-v3/v4 repos (the i5-1135G7 should qualify; check); kernel and scheduler choices as opt-ins; Hello's one-click fixes | "Blazingly fast" without numbers; 17 desktops. A forum report describes restore **kept booting the overlay**, which is the gap TorchOS's R-B must close |
| **COSMIC** (GPL) | A company-built Rust desktop with per-workspace tiling | Each workspace chooses tiling or floating; menus that show the shortcut for the action | Its look (rounded cards, frosted glass) is the generic look the brief rejects; it only makes sense whole |
| **Niri** (GPL) | Scrolling columns: "opening a new window never causes existing windows to resize" | Its written design principles nearly verbatim: actions apply immediately; eye candy costs nothing when off; be mindful of invisible state. Its overview and screen-reader announcements. **Hyprland has had a scrolling layout since 0.54**, so trying this needs no compositor switch | Migrating now: TorchOS's config, packages and VM tests are built on Hyprland 0.57. Niri is the serious fallback |
| **Quickshell** (LGPL) | A QML runtime for writing your own shell | The quickest way to prototype an original bar, launcher and OSD with animation | "Light" as a given. Its two largest users left or forked it in 2026 over memory and packaging. In a headless harness its resident launcher opened in 100–320 ms, slower than fuzzel's ~30 ms cold start. One principal maintainer |
| **yami** ([Trendorin/yami](https://github.com/Trendorin/yami), MIT, v4.0.1 2026-12-30) | A complete pixel-art shell drawn in whole pixels, no toolkit | Proof that a handcrafted, whimsical shell can be small (~12.5 MB idle by its own README's measurement); "theme corrosion" transition; desk mode; script-fed bar modules | Its look (copying it would be a recreation); no screen-reader support; bus factor 1; 115k lines in two months. **Identification:** the only project of that name found; please confirm it is the one you meant |

## What the references agree on

1. **One sentence that excludes things.** WasabiOS, Dusk, Oberon and Serenity each have a goal that rules features
   *out*. TorchOS needs its own before the experience work starts ([04](04-product-visions.md)).
2. **Identity comes from a constraint repeated everywhere, not from decoration.** Haiku's yellow tab, Essence's tabs,
   Varvara's four colours, Oberon's text menus. Skift is polished but has no such mark, and reads as generic.
3. **One mechanism used everywhere.** Oberon's commands, Plan 9's plumber, Hundred Rabbits' `.theme`/`.snarf`,
   Sculpt's config and report files. Many features rarely feel like a place.
4. **The same hand from boot loader to desktop.** GRUB, greeter, Calamares, Hyprland, the bar and `torch` output
   need one voice and one theme source.
5. **Honest copy reads as craftsmanship.** ToaruOS's "hobby project", Dusk's TRUST file, Scarlet's verification
   limits. Jokes belong in empty states and release notes, never in errors or recovery.
6. **History you can walk into.** Haiku's dated boot states, Picotron's "Anywhen" paths (`/@/2025-01-01/`), Sugar's
   Journal ("resuming instead of opening"), Kid Pix's "oops". In the friendliest tools, undo has a voice or a face.
7. **Why people pick a distro:**
   - someone they trust maintains a setup they like;
   - undo makes it safe to try things;
   - the same setup on every machine;
   - a tone they like.

   Performance is often the *stated* reason and rarely checked.

## The open spot

The distro survey's positioning map found one unclaimed place, consistent with the indie-OS survey's
recommendation:

> A mutable, compatible Arch desktop whose personality is the **user's**, not the maintainer's. It records every
> change to the system and to your setup, lets you undo either, and lets you carry it to the next machine, with no
> configuration language.

Omarchy ships its author's computer. NixOS makes you write your computer. Image-based distros keep the computer the
vendor's. Omarchy's unshipped `plans/dots.md` shows it is heading toward part of this, so TorchOS would have to win
on coherence and craft, not on being first.

## Ideas worth adopting, ranked across all six notes

These feed [06-features.md](06-features.md). "Fit" says what TorchOS already has that makes the idea cheap.

| # | Idea | From | Fit |
|---|---|---|---|
| 1 | **Named system states in the boot menu**: date + reason + one "what changed" line | Haiku, ToaruOS | snapshots, torchd journal and grub-btrfs hook all exist |
| 2 | **Try, then keep, with a correct next boot**: "make this my system" rolls back, sets the default, reboots once, leaves "Before restore" | Omarchy; CachyOS's failure case | this *is* R-B |
| 3 | **History of your own setup**: every TorchOS-made change to user config has a before and after; restore per file | Omarchy's unshipped plan, Sugar Journal | chezmoi + `local.lua` ownership |
| 4 | **`torch recipe export / apply`**: your machine as a readable text file, applied elsewhere with diff-before-apply | AerynOS `moss state export`, Chimera's world file | `pacman -Qqe`, Flatpak list, chezmoi |
| 5 | **"Edit this" on every TorchOS surface**, with a save point first and one-click revert | Decker unlock, HyperCard levels, Sugar View Source | Snapper, torchd, `local.lua` |
| 6 | **Tool texts**: notes with runnable `torch` lines | Oberon, acme | any text viewer + torchd confirmation |
| 7 | **An "oops" strip**: the last few system changes as revertible cards | Kid Pix, Undodog, Picotron Anywhen | snap-pac pairs + R-A journal |
| 8 | **One theme source** of named roles, contrast-checked, generating every surface, with a self-previewing file | Serenity, Hundred Rabbits, Essence, Omarchy | a generator and reload signals |
| 9 | **"Why is this here?"**: a card about any window or component (package, origin, config, memory, undo) | Smalltalk halo, Decker Listener, Sculpt reports | `hyprctl clients -j`, `pacman -Qo`, `/proc` |
| 10 | **A palette with an object → action grammar**: pick a file, package or save point, then a verb | Quicksilver, Raycast | verbs map one-to-one onto torchd operations |
| 11 | **Scrolling workspace as the laptop default** | Niri, PaperWM | built into Hyprland ≥ 0.54 |
| 12 | **`torch rollcall`**: a read-only, shareable hardware check | Omarchy | needed for the Gram anyway |
| 13 | **Factory baseline and reset**, optionally keeping `/home` | Omarchy, Pop Refresh, Powerwash | cheap on Btrfs |
| 14 | **A delayed, VM-gated stable channel** | Omarchy's mirror, Bluefin's promotion | the VM harness exists |
| 15 | **Plain-language acceptance tests named as promises**, plus screen-reader checks on TorchOS's own GUI | WasabiOS, Omarchy, Bluefin | the VM harness exists |

## Traps seen across the references

- **Rewrite loops.** skiftOS restarted three times; TorchOS has restarted once. Another restart would repeat the
  pattern.
- **Hand-rolling what configuration would do.** It took ToaruOS 15 years; Essence's custom toolkit went dormant.
- **Toolkit churn.** In 2026 alone: Noctalia left Quickshell, Dux forked its Qt runtime, HyprPanel was archived,
  eww stalled, tofi went unmaintained, and Hyprland replaced its config language. Keep compositor IPC in one adapter.
- **Custom renderers silently drop accessibility, input methods and complex text.** yami, Noctalia v5, Decker and
  Uxn all do.
- **Breadth that dilutes identity, made cheap by agents.** Scarlet's hypervisor and YouTube client; yami at 115k
  lines in two months. Serenity's AI policy names the mechanism.
- **Retro pastiche and borrowed identity.** Omarchy already ships OS 9 / 95 / Amiga / C64 themes; Serenity's palette
  is next to TorchOS's; yami owns its pixel look.
- **Whimsy that costs contrast or battery.** Hundred Rabbits' themes; Picotron's and WigglyPaint's constant redraw.
- **Honesty failures.** Poolsuite's stalled progress bar hid an error; "snapshots" marketed as backups.
- **Emulator-only success.** Essence shipped "emulators only". TorchOS is still VM-only and should keep saying so.

## Corrections to earlier TorchOS documents

- `omasnap` is Omarchy's **screenshot** tool. Its snapshots go through `bin/omarchy-snapshot` (direction spec,
  2026-11).
- Hyprland ships a **scrolling layout** (0.54+). A Niri-like workflow doesn't require Niri.
- The brand oranges fail as text on light backgrounds: `#ff4500` is 3.44:1 and `#ff6a00` 2.87:1 on white. A
  text-safe ember on paper is about `#b83a0b`.
- Geist Pixel is a pixel-*style* outline font; it never renders crisp at any scale.
