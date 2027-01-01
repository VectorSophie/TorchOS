# Reference survey: Linux distributions and system-level experience

Checked 2027-01-01 (UTC). Primary sources: shallow git clones in `research/clones/` (Omarchy, CachyOS-Settings, linux-cachyos, cachyos-welcome, chwd, ublue-os/bluefin, AerynOS os-tools, Vanilla-OS/ABRoot, alpine-conf), plus official docs and wikis. Phoronix, the Aeon wiki and the Alpine wiki refused automated fetches (403 or a JS challenge). Claims from those come from search-result snippets and are marked **(2nd-hand)**. **(not rechecked)** means general knowledge that I did not re-verify in this pass. I did not run any downloaded script or binary.

**Correction for `docs/superpowers/specs/2026-11-02-torchos-direction.md` §3.1:** `omasnap` is Omarchy's **screenshot** tool (`bin/omarchy-capture-screenshot` execs it), not a snapshot tool. Snapshots go through `bin/omarchy-snapshot`, which wraps snapper and Omarchy's boot store. `github.com/basecamp/omarchy` and `omacom/omarchy` resolve to the same HEAD.

---

## Required references (deep)

### Omarchy — "omakase" Arch + Hyprland: one person's taste, shipped as a maintained product
Source: github.com/basecamp/omarchy (same HEAD as omacom/omarchy), MIT, commit `088484a` (2027-01-01). The `version` file reads `4.0.0.alpha`, but the manual mentions "machines installed before 4.6" and Phoronix tested "Omarchy 4.5" in Nov 2026, so don't take the version file at face value. Primary text: `manual/*.md` (51 chapters) and `bin/` (793 scripts).
- **Distinct:** It doesn't present itself as a neutral base. "It ships with everything a modern, savvy computer user needs… There's zero bloat here: Just everything I use." It also says it is "not trying to be as familiar as possible. It's trying to be beautiful and _better_" (`manual/01`). Since 2026 the shell is Quickshell (`quickshell` is in `install/omarchy-base.packages`; no waybar), and the config is Hyprland Lua.
- **Feel** (from the manual plus user reports): keyboard-first. Almost everything goes through one menu (`Super+Space`) that mirrors the CLI: `omarchy <noun> <verb>`, where every `bin/omarchy-*` script carries `# omarchy:summary=` and `args`/`examples` metadata. Users praise "the menus", "the dev focused out of the box experience", and that someone else maintains the rice (sources in §1). It is also now heavily agentic: a voice agent "Omi", `omarchy studio theme|game`, and per-provider agent usage meters (`manual/32-ai.md`).
- **Specifics worth noticing:**
  - *Update pipeline* (`manual/47`, `bin/omarchy-update`, `bin/omarchy-migrate`): snapshot → Omarchy release plus every package from the **Omarchy Arch mirror** → pending migrations → AUR. The **stable** channel's mirror "runs one month behind the latest Arch packages". The channels are stable, rc, edge and dev (dev is a git checkout in `~/omarchy`). `omarchy-update-pacman-guard` stops a direct `pacman -Syu` and names a one-transaction bypass (`OMARCHY_ALLOW_DIRECT_PACMAN=1`).
  - *Migrations*: 518 timestamped shell scripts in `migrations/`. A marker file per migration lives in `~/.local/state/omarchy/migrations`. Exit code 75 defers a migration without failing the update. Non-wheel users run only the per-account part.
  - *Snapshots* (`manual/48`, `bin/omarchy-snapshot`): snapper root config with timeline off and `snapper-cleanup.timer` on. Snapshot boot entries come from systemd-boot (new installs, via `omarchy-boot-sync`) or Limine (`limine-snapper-sync`). **A snapshot boots with a temporary overlay**; `omarchy snapshot restore` makes it permanent at the next restart; `restore --cancel` changes your mind; and the old system stays in the boot menu as **"Before restore"**. Every boot entry is labelled with the Omarchy version and date.
  - *Honest limits, documented*: "A snapshot covers the system, not your own files." Because `~/.config` and the **migration markers** live in /home, migrations that ran after the snapshot "stay marked as done" after a restore and won't re-run. This is a real migration-vs-rollback bug, and the manual says so.
  - *Three reset levels* (`manual/44`): reset one config (menu) → `omarchy reinstall configs` → `omarchy reinstall` (packages + configs + channel). Refreshing a config keeps the user's copy as `.bak.<timestamp>`.
  - *Factory reset* (`bin/omarchy-system-factory-reset`): the "Quattro" installer takes an **`@factory` Btrfs snapshot**. Reset swaps `@` for a writable clone of it and, on LUKS installs, re-keys the disk for the next owner. The script lists its own "honest limitations" ("deletion, not forensic erasure").
  - *User extension points*: a menu extension file `~/.config/omarchy/extensions/omarchy-menu.jsonc` keyed by dotted ids, and hooks in `~/.config/omarchy/hooks/<event>.d/` (post-boot, post-update, theme-set, font-set, battery-low…).
  - *Theming* (`manual/39`, `43`): a theme is a folder whose core is `colors.toml`, rendered into configs for the shell, terminals, btop, Chromium, Neovim, Helix, VS Code, Obsidian, Qt, icons and keyboard backlight. Users add their own `*.tpl` templates in `~/.config/omarchy/themed/` using `{{ accent }}` and similar placeholders. **Installed (third-party) themes have code-bearing files stripped**: any `.lua`, terminal configs, `vscode.json`. "Installing someone's theme should change what your desktop looks like, never what it runs." Themes can also carry icons, cursors, a looping or GLSL screensaver, fonts, a ~2 s startup sound, and pixel-art boot and unlock frames (up to 16). The "Vintage Machines" themes (Omarchy 95, Omadore 64, Omiga Workbench, Omac OS 9/X) restyle the whole desktop, including the ASCII-art screensaver and About screen (`manual/42`).
  - *`omarchy rollcall`*: a hardware roll call (Wi-Fi, BT, audio out/in, panel, backlight, touchpad, "renders on the GPU, not the CPU", battery, failed services). Each check passes, fails or skips with a reason, and there's `--json`. It is written so the report can be pasted into an issue without leaking MACs, SSIDs or serials, and it never changes state or needs root.
  - *`omarchy system tiny`*: Hyprland alone with a minimal bar and launcher, for low-RAM or troubleshooting use, available as a boot entry or kernel arg `omarchy.tiny`.
  - *Plans, not yet shipped* (no `omarchy-dots` binary exists): `plans/dots.md` (rev 3) proposes a **bare git repo over $HOME driven only by constrained commands**. It tracks an audited manifest, marks `local` machine-specific files, takes snapshot pairs before and after every migration, refresh or reinstall plus an hourly commit when dirty, and syncs through **squash-published state** (`dots push`/`pull`) rather than shared history. It explicitly rejects chezmoi/yadm/Stow. `plans/backup.md` proposes restic to S3 with a stated threat model.
  - *Testing*: `oligarchy-tests/*.json` are plain-language acceptance tests ("steps" plus a "proof" of success or failure) for an agent driving a VM. `test/computer-bench`; `omarchy dev benchmark cli|theme-switcher` time the CLI and theme-switch paths.
- **TorchOS could adopt / reinterpret:** the try-then-keep restore with a "Before restore" entry; `rollcall`; snapshot entries labelled with version and date; the delayed stable mirror; the pacman guard; the config-history design (compare it with TorchOS's chezmoi); `@factory`; hooks and menu extension files; stripping code from shared themes; Tiny mode; plain-language VM acceptance tests.
- **Inappropriate for TorchOS, and why:** the package list, the branding and the voice. It is DHH's taste, and TorchOS would be a worse Omarchy. The agent-first turn conflicts with TorchOS's "AI deferred and optional, no implicit authority". The scale (793 scripts, 518 migrations) is a maintenance load one owner can't carry. And it carries a founder-identity controversy (§1).

### CachyOS — Arch rebuilt for speed, plus an unusually complete tuning and toolbox layer
Source: cachyos.org; wiki.cachyos.org; github.com/CachyOS: CachyOS-Settings `df44b52` (2026-12-30, GPL-3.0), linux-cachyos `b98f8d1` (2026-12-26, GPL-3.0), cachyos-welcome `4d050ae` (2026-12-30, GPL-3.0, Rust/GTK), chwd `5ef1c2a` (2026-12-15, GPL-3.0). The cachyos-kernel-manager clone was refused (private or renamed).
- **Distinct:** It is Arch, but every package is rebuilt for **x86-64-v3, v4 or znver4** and installed with matching repos by `cachyos-repo.sh`. It ships its own kernel fork and a default system-tuning package. Tagline: "Performance-First Linux, Built on Arch" / "Blazingly Fast OS". It offers "17+" desktops, a Calamares installer and a CLI installer (homepage).
- **Feel** (docs and forums): "makes installing Arch simpler with reasonable defaults… it just works". Many users report no felt speed difference over Arch or EndeavourOS (§1). Hello, the welcome app, is a one-stop box of fixes and toggles.
- **Specifics worth noticing:**
  - *Kernels* (`linux-cachyos/README.md`): the default `linux-cachyos` is **EEVDF + Clang ThinLTO + AutoFDO + Propeller** on Linux 7.1 with 15 topic branches (bbr3, mglru, preempt-ipi, sched-cluster, drm-fair…). Variants: `-bore`, `-bmq`, `-eevdf`, `-lts` (6.18), `-rt-bore`, `-server`, `-hardened`, `-deckify`, `-rc`; 1000 Hz default; PREEMPT_DYNAMIC. TorchOS's reference laptop (i5-1135G7, Tiger Lake) has AVX-512, so it should qualify for the **x86-64-v4** repos. Verify on the hardware with `/lib/ld-linux-x86-64.so.2 --help`.
  - *System defaults* (`CachyOS-Settings`): `vm.swappiness=100` (raised to 150 once zram is up), `vfs_cache_pressure=50`, `dirty_ratio=10`/`dirty_background_ratio=3`, `page-cluster=0`, `nmi_watchdog=0`; zram-generator `zram-size = ram`, zstd; I/O scheduler udev rules (bfq for HDD, mq-deadline for SATA SSD, none for NVMe); per-slice systemd-oomd defaults; journald capped at 50 MB; `DefaultTimeoutStopSec=10s`; a raised mount rate limit; `ntsync` loaded. Small tools: `game-performance` (wraps a command in `powerprofilesctl launch -p performance` + `systemd-inhibit`), `topmem`, `kerver`, `cachyos-bugreport.sh`, `paste-cachyos`.
  - *sched-ext* (wiki `configuration/sched-ext`): `scx_loader` (D-Bus) + `scxctl start|switch|stop|restore` + SCX Manager GUI; modes Auto/Gaming/PowerSave/LowLatency/Server map to per-scheduler flags; **power profiles can drive the scheduler mode** (needs their patched power-profiles-daemon); config `/etc/scx_loader/config.toml`. The wiki gives **no head-to-head scheduler numbers**.
  - *Hello* (`cachyos-welcome/src`): toggles for psd, systemd-oomd, bpftune, bluetooth, ananicy-cpp and `cachy-update` (tray notifier); one-click fixes (update, remove orphans, rank mirrors, remove db lock, reinstall packages, reset keyrings, clear package cache); launchers for the Package Installer and Kernel Manager.
  - *chwd*: hardware → driver profiles as TOML (`profiles/pci/*/profiles.toml`, `usb/fprint`) matched against PCI/USB IDs.
  - *Snapshots* (wiki `btrfs_snapshots`): snap-pac by default (NUMBER_LIMIT 50/15); `limine-snapper-sync`; Btrfs Assistant. The wiki now says bootloader-based restore is **deprecated in favour of "CachyOS Recovery"**, which boots a snapshot writable for testing, then makes it permanent and regenerates the kernel, initramfs and boot config with sbctl signing (Nov 2026, **2nd-hand** via neoteo.com). Wiki caveat: **"If the snapshot involved a kernel update, you can't roll back to it."**
  - *Recovery UX evidence*: discuss.cachyos.org/t/34579 (Aug 2026). A user's restore "worked" but Limine kept booting the snapshot because it remembers the last entry. "I didn't realize that I was still booting the temporary snapshot/overlay environment." They asked for one "Restore & Reboot" that also sets `@` as the next boot. The maintainers called it a Limine quirk.
  - *Performance evidence*: the AutoFDO blog post (cachyos.org/blog/2411-kernel-autofdo) puts its results only in an imgur album, with no numbers, hardware or run counts in the text. `cachyos-benchmarker` runs 12 workloads (stress-ng, x265, Blender, kernel build…) in about an hour. Independent Phoronix tests **(2nd-hand, site 403)**: CachyOS vs Arch vs Omarchy 4.5 (6 Nov 2026, Strix Halo) gave CachyOS a small geomean lead of roughly 1.8% (via comss.ru), and Omarchy defaults to the *performance* power profile while the others default to *balanced*. An Oct 2026 comparison had CachyOS behind Ubuntu 26.10 and Fedora 45 overall. On the Framework 13 Pro, CachyOS led, and Fedora's deficit traced to **tuned-ppd vs power-profiles-daemon**, not the distro itself.
- **TorchOS could adopt / reinterpret:** zram and I/O-scheduler defaults, once measured on the LG Gram; the `game-performance`-style "performance while this runs" wrapper as a generic `torch run --performance`; chwd-like declarative hardware profiles (TorchOS only needs a handful for Intel iGPU laptops); the Hello "fix buttons" as `torch doctor --fix` entries, each mapped to a torchd op; the v4 repo tier as a measured experiment; and CachyOS's recovery complaints as a test case for TorchOS's own restore flow.
- **Inappropriate for TorchOS, and why:** the "blazingly fast" marketing without published methodology; 17 desktops and many kernels (TorchOS can't support that matrix); gaming-first extras; a second repo tier on the default path before measurement shows a benefit on TorchOS's hardware (the CLAUDE.md locked table keeps CachyOS as an opt-in layer).

---

## Image-based and declarative systems

### Universal Blue: Bluefin / Aurora / Bazzite — Fedora Atomic rebuilt as CI-built OCI images; maintenance as named recipes
Source: universal-blue.org; github.com/ublue-os/bluefin `ff5c140` (2026-12-31, Apache-2.0); docs.bazzite.gg.
- **Distinct:** "the reliability of a Chromebook, but with the flexibility and power of a traditional Linux desktop"; "Install the system once and forget about maintenance". The OS is a signed container image built in CI (bootc); users get a new image, not a package transaction.
- **Feel** (docs and users): appliance-like. Bazzite users cite "can't mess it up" and "roll back and be gaming in ~10 minutes". The cost is that anything off-image is "a major headache" (§1).
- **Specifics** (`system_files/shared/usr/share/ublue-os/just/*.just`): `ujust` recipes with `[group()]` labels: `update`, `changelogs`, `rebase-helper`/`rollback-helper`, `toggle-devmode` (rebase to the `-dx` developer image), `dx-group`, **`check-local-overrides`** (`diff -qr` of `/etc` against the image's `/usr/etc`: *what have I changed?*), **`powerwash`** (double confirmation → `bootc install reset --experimental`), **`check-idle-power-draw`** (`powerstat -a -r`), `benchmark` (1-minute stress-ng), `logs-last-boot`, `device-info`. `THEPATTERN.md`: the projectbluefin fork promotes images testing → **E2E (QEMU + AT-SPI test suite)** → weekly → stable, with digest-pinned bases and keyless cosign. Bazzite can roll back to any build from the last 90 days (README, **2nd-hand**).
- **Adopt:** named, discoverable maintenance verbs; `check-local-overrides` as a TorchOS "what's mine" diff; idle-power and benchmark as first-class commands; promotion gated on VM E2E tests.
- **Inappropriate:** image-based A/B for TorchOS's base (already rejected in the direction spec, §4.3). Fedora base; cloud-native framing.

### NixOS — the whole machine as one declarative file, with generations in the boot menu
Source: nixos.org/manual/nixos/stable (Version 26.11, checked 2027-01-01), MIT.
- **Distinct:** `/etc/nixos/configuration.nix` (or a flake) is the system. `nixos-rebuild switch` builds it and adds a boot entry; `test` activates it "without making it the boot default. So if… the configuration locks up your machine, you can just reboot"; `boot` sets it for the next boot only; **`nixos-rebuild build-vm`** boots the new config in a throwaway QEMU VM.
- **Feel:** users report the same environment on all their machines, "the ease of which I can repair my system when I break it", and "a very clear mental map". The pain is foreign binaries and a steep DSL (§1).
- **Specifics:** per-generation boot entries; `nix-shell -p`/`nix shell` for disposable tool environments; home-manager for dotfiles **(not rechecked)**; specialisations for alternate boot profiles.
- **Adopt:** **`test` semantics** (apply now, revert on reboot) as a torchd mode; a "preview this change in a VM" step for risky changes (TorchOS already has a QEMU harness); disposable tool shells.
- **Inappropriate:** a DSL as the primary interface. It contradicts "Convenience > …" and Arch compatibility.

### GNU Guix System — NixOS's ideas in Scheme, with provenance
Source: guix.gnu.org manual "Invoking guix system" (fetched 2027-01-01), GPL-3.0+.
- **Distinct:** `reconfigure` adds a bootloader entry and, for GRUB, "moves entries for older configurations to a submenu"; `roll-back` = `switch-generation -1`; **`guix system describe`** prints the running generation's kernel, bootloader "as well as provenance information" (channel commits).
- **Feel:** principled and slow-moving; a small, FSF-aligned community **(not rechecked)**.
- **Specifics:** `guix shell --container` for isolated environments, `guix home` for user config, `guix time-machine` to reproduce a past system **(not rechecked in this pass)**.
- **Adopt:** a **"describe" command that answers "what exactly am I running and where did it come from"** (TorchOS version, repo commit, kernel, snapshot lineage).
- **Inappropriate:** the free-software-only policy (TorchOS values compatibility: Proton, Flathub, proprietary firmware) and Scheme.

### AerynOS (ex-Serpent OS) — moss: every transaction composes a fresh /usr from a content-addressed store
Source: github.com/AerynOS/os-tools `edd89c1` (2026-12-17), MPL-2.0; `README.md`, `DESIGN-NOTES.md`, `moss/src/cli/state.rs`, `moss/src/cli.rs`, `moss-filesystem-performance.md`.
- **Distinct:** packages (`.stone`) are deduplicated into a content-addressed store. Each transaction builds a complete new `/usr` in `/.moss/root/staging` with `linkat`, runs triggers in an **ephemeral container copy**, then swaps it in atomically with `renameat2`. Every old state remains addressable.
- **Feel:** early and developer-oriented (docs).
- **Specifics:** `moss state list|activate|get-active|info|verify|export|remove|prune`. **Model mode:** when `/etc/moss/system-model.kdl` exists it is the source of truth, `moss` edits are "temporary until the system-model file is updated", and `moss sync` reverts to it. **`moss state export`** writes `system-model-{hostname}-fstxn-{id}.kdl` from *any* past state. Measured: 231k entries blitted in about 6 s on an i7-6700K with a SATA SSD (hot cache, several filesystems compared, single runs).
- **Adopt:** the idea that any snapshot can be **exported as a recipe** (explicit packages + repos). Model mode's "declared state vs drift" as an optional view, not a mandate. Running pacman hooks against a staged copy is the moss idea; TorchOS's torchd journal could borrow the framing.
- **Inappropriate:** replacing pacman. It is a new package ecosystem.

### Vanilla OS — ABRoot A/B roots from OCI images; Apx for everything else
Source: github.com/Vanilla-OS/ABRoot `fb57a53` (2026-12-22), GPL-3.0; github.com/Vanilla-OS/apx README.
- **Distinct:** "transacting between two root filesystems". Updates are OCI images, and `abroot pkg` generates a **local OCI image of the user's additions** layered on the vendor image. `abroot rollback|status|kargs|rebase|update-initramfs`.
- **Feel:** clean but has churned (v1 → v2 rewrite) **(not rechecked)**.
- **Specifics:** Apx "subsystems", "stacks" and "pkgmanagers" wrap Distrobox so any distro's package manager runs in a managed container.
- **Adopt:** "user additions as a separate layer" is the conceptual model behind a TorchOS recipe (vendor base + your layer).
- **Inappropriate:** A/B partitions and the OCI machinery: too heavy, and they fight pacman and AUR.

### openSUSE Aeon / MicroOS — Btrfs transactional updates, applied at reboot
Source: aeondesktop.github.io (fetched); kubic.opensuse.org transactional-update guide; lists.opensuse.org bug 1172273 "snapper rollback considered harmful" (**2nd-hand** snippets).
- **Distinct:** updates go into a *new* read-write snapshot via `tukit` chroot, which is then set read-only and made the default. "Your running system is not affected until you reboot." Aeon is RC-stage, GNOME only, with Distrobox (Tumbleweed) + Flatpak preconfigured.
- **Specifics:** `transactional-update rollback last` (last known working); `shell`/`--continue` to stack several operations into one snapshot. The openSUSE bug argues that `snapper rollback` is wrong on transactional systems. TorchOS independently found that `snapper rollback` doesn't fit its layout.
- **Adopt:** "apply at next boot" as an *option* for large updates on laptops, and "last known good" as an explicit marker (already planned in TorchOS 0003).
- **Inappropriate:** a read-only root by default. It conflicts with AUR and everyday mutability.

### blendOS — "Arch Linux made declarative, immutable and atomic"
Source: blendos.co (page dated 2025-08-02, v4).
- **Distinct:** `/system.yaml` declares the packages, kernel and desktop. Other distros (Fedora, Debian, Ubuntu, CentOS Stream) and Android apps run in podman containers.
- **Adopt:** little beyond confirming that "declarative Arch" is a niche already being tried.
- **Inappropriate:** a one-maintainer project that has been redesigned several times. A cautionary tale for migration debt.

---

## Small, technical, or unconventional

### Chimera Linux — simplicity through a coherent, non-GNU stack
Source: chimera-linux.org/about.
- **Distinct:** FreeBSD userland, musl + mimalloc, dinit, apk v3, LLVM with ThinLTO + CFI, and its own cports builder. "Being simple is better than being complex, but being complex is better than being complicated."
- **Specifics:** packages avoid pre/post-install scripts and use idempotent triggers, so transactions are "semi-atomic". **"This system can always be reproduced from the world file alone."** Turnstile provides user services and the session bus.
- **Adopt:** the *world file* as the minimal portable system description (pacman's equivalent is `pacman -Qqe` plus repos and services). Also the "no hidden automatic behavior" tenet, as a voice for TorchOS docs.
- **Inappropriate:** its compatibility cost (musl breaks Steam, Electron and proprietary apps).

### Alpine Linux (diskless mode + lbu) — the whole machine's local changes in one tarball
Source: github.com/alpinelinux/alpine-conf `88e9859` (2026-08-03, MIT), `lbu.in`. The wiki was blocked by a JS challenge.
- **Distinct:** in diskless mode the system runs from RAM, and local changes persist only when you commit them **(diskless description not rechecked)**.
- **Specifics:** `lbu commit|diff|include|exclude|list|list-backup|revert|status|package`. `lbu status` shows what changed since the last commit and `lbu diff` shows the content; `revert <REVISION>`.
- **Adopt:** the *explicit commit* gesture and `lbu status`-style "uncommitted changes to your system" as a UI idea. It pairs with config history.
- **Inappropriate:** RAM-only operation for a daily driver.

### distri — research distro proving fast, hook-free package installs
Source: michael.stapelberg.ch/posts/2019-08-17-introducing-distri/ (2019).
- **Distinct:** packages are read-only SquashFS images mounted under `/ro/<pkg>-<version>`, with FUSE "exchange directories" and **no hooks or triggers**, so installs need no fsync or SAT solving. The author says: "I don't recommend anyone use distri for anything but research."
- **Specifics:** the network is "typically" the bottleneck, tested even on a 100 Gbps link. No comparison timings against other package managers are published.
- **Adopt:** the measurement attitude: find where install time actually goes before optimizing. TorchOS's ~3 min of initramfs work per install is a comparable finding.
- **Inappropriate:** everything else (a research-only design).

### GoboLinux — a filesystem you can read
Source: gobolinux.org/at_a_glance.html.
- **Distinct:** `/Programs/<Name>/<Version>` with `/System/Index` symlinks; multiple versions side by side; legacy FHS paths kept but hidden by GoboHide.
- **Adopt:** *legibility* as a value. For TorchOS that means surfaces such as `torch why <file>` (which package, snapshot or config owns it), not re-laying out the filesystem.
- **Inappropriate:** a non-FHS layout (breaks compatibility).

---

## Arch derivatives with personality

### Garuda Linux — themed, gaming-leaning Arch with snapshots from day one
Source: forum.garudalinux.org 2021 release note and reviews (**2nd-hand**).
- **Distinct:** snapshots before updates. After booting a snapshot from GRUB, **Garuda Assistant prompts to restore it** (2021), the same pattern as TorchOS's. "Garuda Rani" now consolidates the Welcome, Gamer and Assistant tools (**2nd-hand**). The flashy "Dr460nized" KDE look **(not rechecked)**.
- **Adopt:** nothing new. It confirms that "snapshot + restore prompt" on its own is not a differentiator in Arch land.
- **Inappropriate:** visual maximalism at the cost of weight.

### EndeavourOS — friendly Arch; community as the product
Source: endeavouros.com.
- **Distinct:** "A terminal-centric Arch-based Linux distribution with a vibrant and friendly community at its core." "Every desktop stays true to its creators, we only patch what is broken." It uses the Arch repos directly.
- **Feel:** users stay for forums where "folks… do not expect you to be an intermediate/expert" (§1).
- **Adopt:** the *tone*: welcoming, upstream-respecting, minimal patching.
- **Inappropriate:** being "just Arch + installer". That space is taken.

### Archcraft (and hobby peers) — one person's craft, themes as the identity
Source: archcraft.io (Aditya Shakya); github.com/NyarchLinux/NyarchLinux.
- **Distinct:** window-manager-centric (Openbox, bspwm…) with preconfigured looks. It claims it "can run on under 800 MB of RAM" **with no methodology**. Funding comes from sponsors, a "Premium" page and paid custom-OS builds. Nyarch ("made for weebs", Arch/GNOME) openly says to "use another enstablished distribution as a daily drive" because it "is not made by a big team of experts".
- **Adopt:** the "made by a person" honesty and a coherent look. Publish the real number with its method.
- **Inappropriate:** unmeasured RAM claims; identity built on theme alone.

### BunsenLabs (CrunchBang lineage) — personality in a minimal Openbox desktop
Source: bunsenlabs.org (Carbon, 2026-02-11, Debian 13).
- **Distinct:** "a community continuation of CrunchBang". Openbox + tint2 + conky + jgmenu. "A hobby Linux distro". "There are no changes to the way the Debian base system is administrated."
- **Adopt:** a distinctive, calm default desk (conky-style live system readouts as part of the look) on top of an untouched base.
- **Inappropriate:** X11/Openbox (TorchOS is Hyprland).

### Regolith — a keyboard desktop layered onto Ubuntu/Debian with packaged "looks"
Source: regolith-desktop.com (v3.5).
- **Distinct:** i3/Sway on `gnome-session`; `regolith-look set <look>`. "Because looks utilize the package manager, you only store theme resources that you're using." A `Super+?` keybinding overlay appears on first login.
- **Adopt:** looks as packages; a first-login keybinding overlay that stays one key away.
- **Inappropriate:** nothing major. It's a desktop layer, not a system.

---

## Consumer and appliance experiences

### elementary OS — one design language and a paid app store
Source: blog.elementary.io/about-appcenter-payments; docs.elementary.io (mostly 2017–2020 material).
- **Distinct:** an HIG applied across its own apps; AppCenter is curated and **pay-what-you-want** ("the suggested price is not a price floor… including $0").
- **Adopt:** owning the surfaces TorchOS ships (launcher, settings, recovery, installer, greeter) with one HIG; a PWYW download as a funding option.
- **Inappropriate:** building a separate app ecosystem.

### Pop!_OS / COSMIC — a hardware vendor writes its own desktop in Rust
Source: system76.com blog (Pop!_OS 24.04 LTS, 2025-12-11); LWN and OMG! Ubuntu (**2nd-hand**).
- **Distinct:** a Rust desktop with tiling built in; COSMIC Store; **"Refresh"** (reinstall the OS while keeping files and settings) planned for COSMIC Settings.
- **Adopt:** **Refresh** as a user-facing concept: TorchOS can do it with Btrfs (new `@` from a factory or current image, keep `@home`).
- **Inappropriate:** writing a desktop. That would take years of staff effort.

### ChromeOS + Crostini — disposable Linux and a one-button reset
Source: support.google.com/chromebook/answer/183084; chromeos.dev/en/linux.
- **Distinct:** Powerwash "erases all user data… including all the files in the Downloads folder" but not cloud files. Linux runs in a container, with "easy backup and restore of your Linux container".
- **Adopt:** a reset whose effects fit in one sentence; a backup-able dev container as a first-class object (`torch box` over Distrobox).
- **Inappropriate:** cloud dependence.

### Tails — amnesic by default; persistence as an explicit list
Source: tails.net/doc/persistent_storage/configure.
- **Distinct:** nothing persists unless you switch on a named feature: Persistent Folder, Network Connections, Additional Software, **Dotfiles** ("All the files in the Dotfiles folder are linked in the Home folder using Linux symbolic links"), GnuPG, SSH…
- **Adopt:** **make "what survives a rollback" a named, toggleable list** in TorchOS's recovery UI (home, Flatpak apps, logs, package cache, network profiles), instead of leaving it as subvolume trivia.
- **Inappropriate:** amnesia as the default.

### Qubes OS — trust domains you can see; disposables as a reflex
Source: doc.qubes-os.org "How to use disposables".
- **Distinct:** disposables are "stateless" qubes deleted when the app closes; "Edit/View in disposable qube"; named disposables. Colored window labels per trust domain **(not rechecked)**.
- **Adopt:** "open this in a throwaway space" as a one-click gesture (an untrusted AppImage or `.exe`, a curl|bash script → an ephemeral container or nspawn). Use color or border to mark non-host windows.
- **Inappropriate:** Xen, and the RAM needed (TorchOS targets a 16 GB laptop and runs test VMs in 2 GB).

### Endless OS — offline-first by design
Source: endlessglobal.com/foundation/access/operating-system (undated; © 2025).
- **Distinct:** "Supports low-bandwidth and fully offline environments"; preloaded content and creative tools (Blender, Godot, GIMP…); OSTree updates.
- **Adopt:** an offline-first check: TorchOS's install, doctor, docs/manual and rollback should all work with no network (the manual can ship locally, as Omarchy's does).
- **Inappropriate:** its education and emerging-markets content strategy.

**Dropped:** Void, Solus, KaOS, Kicksecure, Ubuntu Core and postmarketOS. Each is competent, but none showed a mechanism or experience the references above don't already cover better for TorchOS's brief.

---

## 1. Why people actually pick a distro (community evidence; anecdotal, not representative)

- **Someone else maintains a setup I like.** "Landing on Omarchy means I get to use the same philosophy without being the only one responsible for maintaining it" (dev.to/guilherme44/why-i-traded-my-custom-opinionated-linux-for-omarchy-5i). r/omarchy: "my favorite thing… is the dev focused out of the box experience"; "I really love the menus" (r/omarchy thread 1nln7iw via a mirror). Lemmy: "I love the keyboard oriented approach".
- **Permission to experiment, because undo exists.** Bazzite users: "can't really mess anything up"; "roll back and be gaming in about ten minutes"; reverting the whole OS instead of debugging an NVIDIA sleep bug (Lemmy threads). NixOS: "the ease of which I can repair my system when I break it" is "the main reason to stay" (dev.to/iampavel).
- **The same computer everywhere.** NixOS users: "the exact same shell and programming/CLI environment on all five of my… machines" (news.ycombinator.com/item?id=36260626); one flake for three machines (dev.to/dominikbullo).
- **Easy Arch with sane defaults, plus the *idea* of speed.** CachyOS: "just works", "feels like its own distro"; skeptics: "don't feel any significant performance advantages over Arch/EOS" (discuss.cachyos.org/t/17149; forum.endeavouros.com/t/61836).
- **Community tone.** EndeavourOS: people "do not expect you to be an intermediate/expert" (forum.endeavouros.com/t/79774).
- **Why people leave:** "it's Arch plus someone's dotfiles" and overhyped (HN, feedbagel); security objections (community.frame.work/t/77363); founder politics (Korben, digg); one user rebuilt Omarchy's workflow in COSMIC "in a few minutes" (world.hey.com/ryan.hayden). Immutable distros: "the moment you want your computer to do something a little different, it's a major headache" (Bazzite thread).

**Takeaway:** people choose (a) taste they trust, maintained by someone else; (b) safety to try things; (c) continuity across machines; (d) a tone they like. Performance is a frequent *stated* reason that users rarely verify.

## 2. Positioning map

| Reference | Mutable ↔ image-based | Opinionated ↔ blank slate | Personality |
|---|---|---|---|
| Omarchy | mutable (snapper) | very opinionated (one person's kit) | loud, playful, founder-centred, now agentic |
| CachyOS | mutable | tuned defaults, many choices | "speed", gamer-technical |
| Bluefin/Aurora/Bazzite | image (bootc) | opinionated appliance | friendly dinosaur (Bluefin) / gamer |
| NixOS, Guix | declarative generations | blank slate + DSL | principled, nerdy |
| AerynOS | mutable, full state per transaction | curated | engineering-proud |
| Vanilla OS, blendOS | A/B or atomic image | opinionated | clean, experimental |
| Aeon/MicroOS | transactional snapshots | very opinionated ("get stuff done") | sober |
| Chimera, Alpine | mutable, minimal | blank slate | austere |
| Garuda | mutable (snapper) | opinionated | flashy |
| EndeavourOS | mutable | near blank slate | warm community |
| Archcraft, BunsenLabs, Regolith | mutable | opinionated looks | crafted, personal, quiet |
| elementary, Pop/COSMIC | mutable | opinionated, own HIG | polished, Mac-like / vendor |
| ChromeOS, Endless | image | appliance | consumer |
| Tails, Qubes | amnesic / compartmented | opinionated | security |

**Empty spot TorchOS could own:** *a mutable, compatible Arch desktop whose personality is the owner's, not the maintainer's.* It would record every change to the system **and** to your setup, let you undo either, and let you carry it to the next machine. Everyday use stays imperative (no DSL). Omarchy ships *DHH's* computer. NixOS makes you *write* your computer. Image distros keep your computer *the vendor's*. Nobody ships a computer that visibly **accumulates you**: history, recipe, looks, tools. Omarchy's unshipped `dots` plan and factory reset show it is moving toward part of this spot, so TorchOS has to win on coherence and craft, not on being first. That means a deliberate look, legible state, measured performance on ordinary Intel laptops, and no agent in the critical path.

## 3. Top 12 concrete ideas for TorchOS (ranked)

1. **Try-then-keep recovery with a correct next boot.** Boot a snapshot as a temporary overlay (TorchOS has this). "Make this my system" performs the torchd rollback, **sets the next-boot default to the new `@`**, and reboots in one step; the old system stays in the menu as "Before restore". *Why:* CachyOS users get lost in exactly this gap (t/34579), and Omarchy's flow is the working precedent.
2. **Config history for your own setup.** Record every TorchOS-initiated change to user config with before and after points, plus a periodic commit when dirty, over an audited manifest with a `local` tier. Restore per file. *Why:* system snapshots exclude /home, so "what changed in *my* setup" has no answer anywhere today (Omarchy `plans/dots.md` documents the gap). This is the literal "becomes yours over time" mechanism. Decide whether chezmoi stays the engine or becomes the sync layer.
3. **`torch recipe export|apply`:** a plain-text description of your machine: explicit packages (`pacman -Qqe`), AUR and Flatpak lists, enabled services, kernel choice, looks, the dotfile manifest. It can be exported from any snapshot and applied to a new machine with diff-before-apply. *Why:* `moss state export`, Chimera's world file and NixOS's cross-machine continuity without a DSL.
4. **`torch rollcall`:** a read-only, privacy-safe hardware check (pass/fail/skip with reasons, `--json`, safe to paste publicly). *Why:* Phase 6 (the LG Gram) needs exactly this, and Omarchy's design is mature.
5. **"What's mine" diff:** `torch diff` lists changed `/etc` files against package defaults (`pacman -Qkk`, `.pacnew`), user config against TorchOS defaults, and packages you added. *Why:* Bluefin's `check-local-overrides`, Alpine's `lbu status`, Guix's `describe`. It makes the system legible.
6. **Rollback-aware migrations.** Record migration state on the root subvolume (or per snapshot), so a rollback re-runs what it undid. Route `pacman -Syu` through `torch update` with a documented bypass. *Why:* Omarchy's manual admits its home-stored markers break after a restore, and TorchOS still has time to avoid the trap.
7. **Factory baseline + Refresh.** The installer keeps an `@factory` snapshot. `torch reset` restores it (optionally keeping `@home`), and the effects are stated in one sentence. *Why:* Omarchy Quattro, Pop "Refresh", ChromeOS Powerwash. It is cheap on Btrfs and gives selling or handing on a laptop a clean story.
8. **Delayed, VM-gated stable channel.** Pin stable to a dated Arch Archive snapshot a few weeks old, and promote only after the QEMU install + rollback suite passes. Offer an `edge` opt-in. *Why:* Omarchy's one-month-behind mirror and Bluefin's testing → E2E → weekly promotion turn "what breaks" into something measured.
9. **Looks as folders.** One palette file renders every app config; users add their own templates; shared looks are **stripped of executable content**; optional sound, cursor, screensaver and boot art. *Why:* Omarchy proves the pattern and its security boundary. It is where TorchOS's "handcrafted" identity becomes visible.
10. **Disposable workshop spaces.** `torch try <pkg|file|script>` runs it in an ephemeral container or nspawn overlay of the current root, with "keep it" promoting it into the real system through the normal snapshot path. *Why:* the workshop identity. Nix/Guix shells, Qubes disposables and Crostini show the demand, and TorchOS already has Distrobox in `torch install`.
11. **Tiny / safe session** as a boot entry and a `torch` toggle: compositor plus terminal only. *Why:* recovery without a live USB, low-RAM use, and a clean baseline for idle-power and RAM measurements.
12. **Plain-language acceptance tests against the VM**, each with steps and proof (scripted first, agent-driven optionally), plus AT-SPI checks for TorchOS's own GUI surfaces. *Why:* Omarchy's `oligarchy-tests` and Bluefin's QEMU+AT-SPI suite, and the CLAUDE.md rule that verification must not be self-declared.

## 4. Traps seen

- **Over-promising performance.** CachyOS markets "Blazingly Fast". Its AutoFDO post has no numbers in the text, independent geomean leads are small and workload-dependent, and regressions appear (Phoronix Dec 2026, **2nd-hand**). Archcraft's "<800 MB" has no method. **Default power-profile policy confounds cross-distro benchmarks** (Omarchy's performance-profile default; Fedora's tuned-ppd deficit). TorchOS should publish the method with every number and hold power profiles equal in comparisons.
- **Recovery that is correct but confusing.** Limine's last-entry memory, writable-overlay boots that look like the real system, and "snapshot involved a kernel update, you can't roll back to it" (CachyOS wiki). TorchOS's dense kernel copies into `@` and its journaled rollback should be tested against exactly these cases.
- **Migration debt.** 518 Omarchy migrations; migration markers that ignore rollbacks; `.bak.<timestamp>` litter; a whole `upgrade-to-quattro` path for older installs (and a factory reset unavailable to them). Vanilla OS and blendOS went through major rewrites. Every layout change TorchOS makes now becomes a migration later.
- **Theming that breaks on update.** Hyprland's move to Lua silently ignored old configs (TorchOS already hit this). Shared themes can carry code (Omarchy had to strip it). Per-app theme writers rot. One palette with generated outputs, plus validation on update, limits the damage.
- **Scope creep as identity.** Omarchy's 793 commands and its agent surfaces, and CachyOS's 17 desktops and many kernel/scheduler variants, create support matrices a one-owner project cannot test. Choose fewer surfaces and finish them.
- **Founder-identity risk.** Omarchy's reputation is tied to its founder's public persona (boycott, Framework thread). A "personal computer" identity should centre on the *user's* computer, not the author's persona.
- **The immutability trade-off.** Bazzite and Aeon buy safety by making "do something a little different" hard. TorchOS's value is staying mutable *and* safe. Don't drift into image-based rigidity.
- **Snapshots mistaken for backups.** Everyone documents this caveat (Omarchy, CachyOS). TorchOS should say it in the product, not only the docs, and eventually offer a real backup path (Omarchy's restic plan is a reasonable model).
