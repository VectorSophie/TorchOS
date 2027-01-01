# 4. Product visions

Six alternatives, each built around one central objective in the WasabiOS sense: a goal concrete enough that every
component either serves it or needs a reason to exist. They share the same foundation (Arch, Btrfs recovery,
`torchd`, the installer), so choosing one does not throw away the technical work. They differ in what TorchOS
*optimizes for* and therefore what gets built next.

Evidence for the references named here is in [03-reference-survey.md](03-reference-survey.md).

## First, the starting ideas, challenged

| Idea | What's strong | What's weak or risky |
|---|---|---|
| A genuinely personal computer | Right ambition | Every OS says it. It needs a mechanism: *what does the machine do differently because it is yours?* |
| A digital workshop | The most productive idea: it implies specific things (benches, tools, scraps, jigs, save points) and a visual metaphor | Excludes "I just want to browse". That's acceptable if deliberate |
| Becomes increasingly yours over time | The only idea with *time* in it. Implies memory, accumulation, history | Accumulation becomes clutter without a way to tidy, prune and see what's there |
| Handcrafted | Matches the Decker/Varvara taste | Only true for the surfaces TorchOS owns. Firefox is not handcrafted. Honest scope: the shell, the tools, the moments |
| Technically rigorous, creatively playful | A real pairing; Decker and Playdate both have it | Risk of a split personality. Proposed rule: **rigour in what the system does, play in how it shows it. Never playful about data loss** |
| Reversibility as an enabler | Correct reframing: save points are what make experiments casual | On its own it's insurance. Nobody chooses an OS for its insurance |
| Worth loving, not merely trusting | A useful test for every decision | Love comes from daily feel, small surprises and the sense that a person made it, not from a feature list |

Assumptions worth questioning before the next campaign:

1. **"TorchOS is for everyone who wants a nice Linux."** That audience is served by Fedora, Mint, CachyOS and
   Omarchy, with far more people behind them. A small, specific audience is a strength for a one-person project.
   The owner is a legitimate first user: a developer/researcher who makes things, works in Korean and English,
   on an ordinary laptop.
2. **"The identity lives in the desktop theme."** Themes are the easiest thing to copy and the first thing users
   change. Identity that survives a theme change lives in behaviour: what the tools do, how the system talks,
   what it remembers.
3. **"Hyprland is the foundation."** Hyprland 0.57 replaced its config language between minor versions; TorchOS
   had to migrate (PR #2). Anything handcrafted that lives in compositor config pays that tax on every release.
   Identity should live in TorchOS-owned programs, with the compositor replaceable.
4. **"Recovery is the thesis."** The 2026-11 direction made "what changed, why, how back" the reason TorchOS
   exists. That work is valuable and stays, but as the floor under everything else, not the headline.
5. **"Whimsy means a cute theme."** Decker's charm is mostly behaviour: the guided tour is itself a deck, there's a
   secret chicken card, everything is editable. Playful *moments* age better than playful *chrome*.

## V1. The Workshop

**Central objective: any experiment can be started in seconds and discarded without a trace, or kept.**

- *For:* people who make things: code, research, music, pixel art, tools. The owner first.
- *A day with it:* You want to try a different compositor. `torch try` reboots into a copy of the system; you
  install Niri, break things, decide it's not for you, reboot, and it's gone. Your research project lives in a
  *bench*: its own folder, its own disposable Debian container for an awkward dependency, its own save points.
  Before a risky refactor you fork the bench (an instant Btrfs snapshot) and throw the fork away an hour later.
- *Signature:* Try mode, benches, save points with captions, scratch space that composts itself, offline docs.
- *Rejects:* the image-based "you can't break it because you can't change it" model (Bluefin, Aeon). Here you can
  change anything, because undo is cheap.
- *Builds on:* grub-btrfs overlay boots, `torchd` rollback (R-A/R-B), Distrobox in `torch install`.
- *Chosen over NixOS* because it asks no configuration language up front; *over Omarchy* because experiments have a
  safety net; *over Bluefin* because the system stays mutable and the AUR is there.
- *Risk:* the benches feature is large. Try mode alone is medium and depends on R-B.

## V2. The Almanac: a computer that remembers how it became yours

**Central objective: every change that makes this machine yours is recorded in a form you can read, undo, and
carry to your next computer.**

- *For:* long-term daily users who customise heavily and dread reinstalling.
- *A day with it:* Two years in, you open the almanac: "March: installed Krita. Tried Niri, went back (note:
  scrolling was nice, but too many windows). Switched to the CachyOS kernel." You buy a new laptop; `torch
  transplant` shows a plan (packages, your config layers, fonts, your three distroboxes) and applies it. The new
  machine's almanac starts with "transplanted from gram, 2027-11-02".
- *Signature:* Almanac, transplant, factory diff, save points, known-good marks, anniversaries (the one whimsical
  touch: "this computer is one year old today").
- *Rejects:* declarative-first configuration. TorchOS records first and lets you *derive* a recipe later; NixOS
  asks you to write the recipe first.
- *Builds on:* the `torchd` journal (R-A), pacman logs, the config layering from the 2026-11 direction.
- *Risk:* it's the least visual vision; it needs a strong design to be loved rather than merely useful.

## V3. The Toybox: a fantasy workstation inside a real one

**Central objective: TorchOS ships its own small set of handmade tools, and a way to make more, that share one
look, one file format and one scripting model.**

- *For:* tinkerers, students, creative coders, anyone who liked HyperCard, PICO-8 or Decker.
- *A day with it:* Next to Firefox and your editor sit a handful of tools that feel like one family: a notepad,
  a pixel sketchpad, a clock and timer, a palette picker, and *Kindling*, a card-stack maker. You make a small
  stack that tracks your reading list, pin it to the desktop as a widget, and send the single file to a friend.
- *Signature:* the stack tool, the desk accessories, a system-wide visual language strong enough to be a style,
  sounds, a secret or two.
- *Rejects:* the idea that a Linux distro can only assemble other people's apps.
- *Builds on:* little in today's code. Decker is MIT-licensed and could ship (themed) on day one, but only as an
  English-only extra: its text encoding cannot show Korean, and its canvas has no screen-reader support. A native
  stack tool with Hangul and accessibility is a long project.
- *Risk:* the largest engineering scope. Most time goes to apps, while the foundation still needs hardware work.

## V4. The Glass Box: ask your computer why

**Central objective: anything you can see on screen can answer what it is, why it's there, what it's doing, and
what changed.**

- *For:* curious people, people arriving from Windows or macOS, anyone who has wondered what
  `xdg-desktop-portal-gtk` is and why it's using memory.
- *A day with it:* The fan spins up. You point at the "weather" glyph in the bar: "busy: `plocate` is
  rebuilding its file index after this morning's update (started 09:02, runs daily, about a minute left)."
  You point at an unfamiliar tray icon: "nm-applet, from package network-manager-applet, installed with the
  system, started by your session; it shows Wi-Fi status."
- *Signature:* Why?, machine weather, plain-language doctor, the almanac as the "what changed" source.
- *Rejects:* hiding the machine for the sake of simplicity (ChromeOS) and dumping raw data for the sake of
  honesty (htop as the only answer).
- *Builds on:* `torch diagnose`, `doctor`, Hyprland IPC, `/proc`, pacman, systemd.
- *Risk:* explanation quality is a long tail of curated knowledge. It's the natural home for the optional local
  model later, which is also its trap.

## V5. Small and Resilient

**Central objective: fast and frugal on the laptop you already own, fully usable offline, and measured on every
release.**

- *For:* owners of modest or older laptops, students, travellers; Hundred Rabbits' resilience ideas applied to an
  ordinary Linux desktop.
- *A day with it:* Cold boot to desktop is quick, idle memory is published and checked in CI, the battery lasts.
  On a plane the docs, the wiki, your package cache and every Torch tool work. A lean default installs in
  minutes; bundles add Wine or LibreOffice when you want them.
- *Signature:* a published resource budget, lean default + bundles, offline docs, battery-first defaults.
- *Rejects:* performance claims without methodology, and bundles of unmeasured tweaks.
- *Builds on:* the measurement plan in [07-performance.md](07-performance.md).
- *Risk:* "light" alone is a weak reason to choose a distro; many minimal ones exist. It works best as a
  discipline inside another vision.

## V6. The Forge: your own OS

**Central objective: anyone can turn their configured machine into their own named, reproducible, installable OS.**

- *For:* people who want their own distro without maintaining one: hobbyists, classrooms, a family ("grandma's
  computer"), the owner's friends.
- *A day with it:* After a year of tuning, `torch forge` builds an ISO of your system with your packages, config
  layers, palette, wallpaper and name, boots it in a VM to check it, and hands it to you. TorchOS itself is simply
  the owner's forge output.
- *Signature:* forge, transplant (same plan format), the test VM as part of the product.
- *Rejects:* "a distro is a thing a team ships to users". Here it is a recipe anyone can fork.
- *Builds on:* `build-iso.sh`, package manifests, the release gate, the VM harness: most of it exists.
- *Risk:* supporting other people's forks; reproducibility is *repeatable*, not bit-for-bit, today.

## How they combine

They aren't exclusive, but only one can be the spine: the thing that decides what gets built first and what the
first screen says.

| | Workshop | Almanac | Toybox | Glass Box | Small | Forge |
|---|---|---|---|---|---|---|
| Builds on existing code | high | high | low | medium | medium | high |
| Engineering size | medium→large | medium | very large | medium | small→medium | large |
| Distinct from other distros | high | high | very high | high | low | high |
| Gives the visual identity a reason | medium | medium | very high | medium | low | low |
| Serves the owner daily | high | high | medium | medium | high | low |

**A proposal to react to, not a decision:** the **Workshop** as the spine ("TorchOS is a workshop computer"),
the **Almanac** as its memory (save points and history are the same machinery), **Small** as a discipline
applied to everything, and a *small* Toybox (a few signature tools, and Decker offered as an English-only extra,
not a new toolkit) as the thing people remember. Forge and the Glass Box wait until the spine exists; both reuse
its parts.

The research supports this pairing from two directions. The distro survey found an unclaimed spot: a mutable Arch
desktop that records, undoes and carries *the user's* changes, with no configuration language. The indie-OS survey
independently recommended "the computer remembers how you made it yours" as the central objective, with
reversibility and readable text as its mechanisms ([03](03-reference-survey.md#the-open-spot)).

The opposite bet is also coherent: **Toybox as the spine**. It gives the strongest identity and the clearest
answer to "why not just install Arch", at the price of a much longer road before it's a daily driver.
