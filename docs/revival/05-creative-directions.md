# 5. Creative directions

Five directions, each drawn as the same working evening so they can be compared directly. They are **for
discussion**. None is chosen, and no font, palette, shell or framework is locked by them.

Each mockup is a 1280×800 logical screen (rendered at 2×), HTML and CSS only. The sources and renders are in
[`mockups/`](mockups/). The `torch save / back / try` verbs in them are invented for illustration; today's CLI is
`torch snapshot create / rollback`.

**The shared scene.** Tuesday 21:14, workspace 2. A research note, `연구노트.md` ("research notes"), in mixed Korean and
English. A terminal that has just made save point 14, "before trying niri", and is offering to boot a throwaway copy
of the system. The launcher is open with "ni" typed. A notification confirms the save point.

This tests four things at once: how the system talks about reversibility, how Korean sits next to Latin, what the
launcher is, and whether personality survives real work on screen.

## What any direction has to obey

These came out of the research ([03-reference-survey.md](03-reference-survey.md)) and are not stylistic choices:

- **Pixel art only where it can be crisp.** Pixel fonts and icons blur at 1.25× and 1.5× unless they are sized and
  placed in whole device pixels. This was measured: 40–81 % of inked pixels turn grey. Hyprland also rejects
  1.5× on a 2560×1600 panel. So a pixel look means a scale policy: 1.5× on a 1920×1200 Gram, 2× on a 2560×1600 one,
  with the pixel layer laid out in device pixels. App body text stays in outline fonts.
- **Hangul in every face we ship for UI.** Decker's fonts cannot encode Hangul at all. Most small pixel fonts miss
  thousands of syllables. About 12 px is the floor for a pixel face with Hangul.
- **Contrast is checked, not assumed.** Text at least 4.5:1, UI strokes at least 3:1. The brand `#ff4500` on white
  is 3.44:1 and `#ff6a00` is 2.87:1, so neither can be text on a light background. All five mockups were
  measured and fixed (table at the end).
- **No canvas-only UI.** Decker, Uxn and Picotron draw into one framebuffer, which a screen reader cannot read.
  TorchOS's own surfaces must be real toolkit widgets, or at least expose their text.
- **One reduced-motion switch, and sound off by default.** Under reduced motion, slides become crossfades (WCAG
  allows this). Sounds are short, optional, and played by the shell.
- **A retro skin is not an identity.** Omarchy already ships Mac OS 9, Windows 95, Amiga and C64 themes with fonts,
  cursors and startup sounds. TorchOS inherits that theme mechanism, so a look only counts as identity when it
  carries meaning: reversibility, history, the workshop.
- **One colour carries one meaning.** The ember accent means "a save point / reversible" everywhere, and is never
  decoration. This is the one idea all five share.

## Earlier choices, reconsidered

| From the 2026-11 direction spec | Now |
|---|---|
| Editorial typography | Kept only where it earns its place: **Almanac** uses a serif for page titles. Elsewhere it read as a magazine, not a tool |
| Orbital interfaces | Dropped. They cost space and motion, and no reference user asked for them |
| Glass effects | Dropped. They need blur passes (power on Iris Xe), weaken contrast, and are the generic look the brief rejects. Patterns, rules and flat fills replace them |
| Geist fonts | Demoted. Geist Pixel is "pixel style" and never renders crisp; Geist reads as a developer-tool look. Only **Instrument** still uses it, and that is its main weakness |
| The system-change ledger | Kept as an *idea*, redrawn four ways: polaroid cards (Cinder), hanging tags (Workbench), notebook pages (Almanac), a text column (Four Colors), a step sequencer (Instrument) |

## A. Cinder: one-bit, one ember

![Cinder](mockups/a-cinder.png)

**Idea.** A black-and-white desktop in the lineage of Decker and the Playdate, with one ember colour that only
ever means "saved" or "reversible".

**What you'd see.**
- Ink on paper, with a 3 px dot dither as the desktop.
- Windows with striped title bars and hard 2 px shadows, and a menu bar at the top with a pixel flame.
- The launcher is a card in the middle of the screen, with a `? why` key.
- A notification arrives with a red "SAVED" stamp.
- Save points sit in the corner as polaroid cards you can pick up.

**Type.** Galmuri11 throughout the chrome, one face for both Korean and Latin, at integer scale. Galmuri's author says
part of its glyph set derives from the Nintendo DS font. **NeoDunggeunmo** (public-domain origin, full Hangul, OFL)
is the cleaner default and should replace it before anything ships. Outline fonts are used inside apps.

**Moments.**
- *Greeter:* a black screen with your name and a blinking cursor, and the flame below.
- *First boot:* three cards to flip: "this is a save point", "this is how you go back", "this is where your
  changes are written down".
- *Installer:* the same 1-bit chrome, with Calamares themed to match.
- *Recovery boot:* white on black, plain sentences, no stamps and no jokes.

**Motion and sound.** Pixel elements move in 2–4 stepped frames. The card flips over when you go back. An optional
shutter tick for a save point, and the same sound reversed for a rollback.

**Strengths.** The most recognisable direction and the cheapest to render (no blur, no gradients). It puts its charm
exactly where TorchOS is different: save points.

**Risks.**
- It is close to classic-Mac pastiche, and Omarchy already ships an OS 9 theme. **yami** (MIT, late 2026) is a
  complete pixel-art shell with its own whimsical identity. The stamp and cards must carry Cinder; copying either
  look would be a recreation.
- The 1-bit dither behind text lowers contrast, so no text goes on patterns.
- It only works at 1×, 1.5× or 2× with a device-pixel layout.

## B. Workbench: pegboard and label tape

![Workbench](mockups/b-workbench.png)

**Idea.** The desktop is a workshop wall. Tools hang on it, labels are printed on tape, and save points are tags you
hang on hooks.

**What you'd see.**
- Plywood and pegboard behind everything.
- A dark tool rail on the left, with workspaces as hooks, a battery gauge and the clock.
- Each window carries a label-tape tab. The focused window gets an ember outline.
- The launcher is a **label maker**: you type onto tape, and matching tools hang below it.
- Notes are stuck on with masking tape. Save points hang as paper tags.

**Type.**
- Pretendard or IBM Plex Sans KR for the interface.
- Departure Mono, uppercase, for tape labels (Latin only). File names on tape keep their case.
- Plex Mono in terminals.
- No pixel-scale constraint, because the pixel font is only used large.

**Moments.**
- *Greeter:* an empty bench with one hook for each user.
- *First boot:* "pick your tools", where bundles (creative, development, compatibility) come as trays you hang on
  the wall.
- *Installer:* a cutting mat with a ruler, partition sizes measured along it.
- *Recovery:* the bench seen from above, with "what was on the wall on Monday".

**Motion and sound.** Tags swing once when they're hung, then go still. Optional sounds: a tape-printer chatter and
a peg click.

**Strengths.** It matches the Workshop vision literally. It is warm without being retro, and bundles and tools get
a physical metaphor.

**Risks.**
- Skeuomorphism ages, and plywood textures cost memory.
- Masking tape and rotated notes must stay static.
- The look is busy; a plain variant is needed for long sessions.

## C. Almanac: a field notebook

![Almanac](mockups/c-almanac.png)

**Idea.** Your computer is a notebook that writes itself. Each window is a page in one strip that scrolls sideways,
as in Niri. Save points are pages you can turn back to, and the system leaves notes in the margin.

**What you'd see.**
- A running head with the date in Korean: "1월 5일 화요일 · 저녁 9시 14분" ("Tuesday, 5 January, 9:14 pm").
- Ruled pages on paper.
- The launcher is an **index** with dotted leaders.
- The notification is a red-pencil margin note: "You tried Niri twice last year. Both times you came back after a
  day."
- A hand annotation: "↑ you can always turn back to this page".
- A timeline, "This week in the almanac", along the bottom.

**Type.** Gowun Batang (a Korean serif) for page titles, IBM Plex Sans KR for body text, Plex Mono. Red pencil
`#c2402a` is 4.87:1 on the page. The secondary pencil grey was darkened to 5.08:1 after measuring.

**Moments.**
- *Greeter:* the notebook's cover with your name written on it.
- *First boot:* page 1 reads "this notebook belongs to …".
- *Installer:* you choose the paper, and the disk layout is described as sections of the book.
- *Recovery:* the contents page, listing every save point as a dated entry with its caption and what changed.

**Motion and sound.** Pages slide sideways, which becomes a crossfade under reduced motion. An optional pencil
scratch when a note is written.

**Strengths.** The most *readable* direction, and the one that makes "becomes yours over time" visible, because
the history is the interface. Korean is first-class.

**Risks.**
- The horizontal strip needs a scrolling layout. Hyprland has had one built in since 0.54, set per workspace, so
  this doesn't force a move to Niri. The strip does need an overview, or windows off-screen become invisible state.
- Paper and serif can feel slow for terminal-heavy work.
- The system's own "voice" in the margin must never nag, joke when things fail, or guess wrongly.

## D. Four Colors: text is the interface

![Four Colors](mockups/d-fourcolor.png)

**Idea.** From Varvara, acme and Oberon: the whole system is drawn with four colours, and **any text can be a
command**.

**What you'd see.**
- Columns of windows. Each has an inverted *tag line* of words you click: `Put Undo Look Save`, `Try Save Back Why`.
- `machine.txt` is a plain note whose boxed lines (`torch doctor`, `torch back 14`) run when clicked. The output
  opens beside the note.
- `why waybar` explains a component: where it came from, what starts it, that its config is "yours, changed 3×",
  and how to undo that.
- The launcher is a command line: a path opens, a package name offers to install, and "why …" explains.
- A palette panel shows the whole system as four swatches (ember, paper, moss, 1-bit high-contrast).

**Type.** GalmuriMono11, whose Hangul is exactly twice the width of its Latin, which keeps mixed Korean and English
text aligned. Galmuri's provenance caveat applies here too. NeoDunggeunmo Code and D2Coding are the alternatives.

**Moments.**
- *Greeter:* one line, `name: _`.
- *First boot:* opens `welcome.txt`, whose commands you click to set things up.
- *Installer:* a text form, fully keyboard-driven.
- *Recovery:* the almanac column as a plain list, with `back 12` next to each entry.

**Motion and sound.** None by default. Only the flash in the status line.

**Strengths.** The most distinctive *paradigm*, the lightest to run, and the easiest to theme (four values). It
fits the Glass Box vision ("ask why") better than any other.

**Risks.**
- It is the least convenient for someone who has never used acme.
- A four-colour rule cannot apply to photos, browsers or video. Only TorchOS-owned surfaces use it.
- Middle-click-to-run is a learned skill.

## E. Instrument: a device faceplate

![Instrument](mockups/e-instrument.png)

**Idea.** The computer as a well-made instrument. A faceplate strip holds a clock display, square workspace keys, a
message display and meters. Windows are numbered modules, and save points are steps on a sequencer.

**What you'd see.**
- A light grey case with a dot grid.
- Windows as modules 01, 02, 03 in a master-and-stack layout.
- Notifications appear in the **faceplate display**, not as floating toasts: "14 · saved · before trying niri ·
  undo: torch back 14".
- The launcher is a keypad: results are numbered 1–4 and picked by number.
- Save points run along the bottom as a 16-step sequencer: filled dots are yours, dashed ones automatic.

**Type.** Geist for the interface, Geist Mono for labels, Geist Pixel for the displays, Pretendard for Korean.

**Moments.**
- *Greeter:* the faceplate alone, with a blinking display.
- *First boot:* a "calibration" sequence of five keypresses.
- *Recovery:* the sequencer on its own, where you step back to any lit step.

**Motion and sound.** Crisp 100 ms state changes, no easing. Optional key clicks.

**Strengths.** Very legible, and a good home for status: meters and displays instead of icons.

**Risks, and why it's last.**
- It is the closest to another company's trade dress (Teenage Engineering's grid and type) and to the
  generic developer-tool look of Geist.
- Geist Pixel never renders crisp.
- It says the least about TorchOS's own ideas.

It is included to show where the earlier Geist-based pass leads. The *faceplate notification* and the *sequencer of
save points* are worth keeping, whatever is chosen.

## Look and paradigm are separable

Each mockup pairs a **look** with a **way of working**. Both can be mixed:

| Paradigm | Shown in | Could also wear |
|---|---|---|
| Free windows plus cards (today's Hyprland floating/tiling mix) | Cinder | Workbench, Instrument |
| Tools on a wall, tiling with labelled tabs | Workbench | Cinder |
| One horizontal strip of pages (Niri-like) | Almanac | Four Colors (columns), Cinder |
| Columns plus clickable text (acme-like) | Four Colors | Cinder, Almanac |
| Master-and-stack modules plus a faceplate | Instrument | Workbench |

**The parts worth keeping whichever way it goes:**
- Ember always means "save point / reversible".
- Save points appear as objects you can see and pick up (cards, tags, pages, steps).
- `why <thing>` is answered in words.
- Notifications about the system say what changed and how to undo it.
- The launcher finds history ("tried twice in 2026") as well as apps.

## Contrast, measured

Computed with the WCAG 2 formula from each mockup's CSS:

| Pair | Before | After fix |
|---|---|---|
| Cinder ink / paper | 18.08 | — |
| Cinder ember as text | 3.87 | 5.51 (`#b83a0b`; the brighter ember stays for fills) |
| Workbench graphite / panel | 14.20 | — |
| Workbench ember as text | 3.84 | 5.15 (`#b83a0b`) |
| Almanac ink / page | 13.29 | — |
| Almanac red pencil | 4.87 | — |
| Almanac pencil grey | 3.47 | 5.08 (`#6f6a5c`) |
| Four Colors fg / bg, accent 1, accent 2, dimmed | 14.47, 6.37, 8.05, 5.87 | — |
| Instrument ink / panel, muted | 16.72, 4.90 | — |
| Instrument white on orange keys | 3.37 | 5.42 (ink on orange) |

## What I'd do next (for discussion)

1. Pick **two** directions to develop, ideally one pixel (Cinder or Four Colors) and one outline (Almanac or
   Workbench). This answers the real open question: do pixels belong in the chrome, or only in moments?
2. For each, draw the four moments (greeter, first boot, installer, recovery boot) and a real settings screen,
   because a desktop with one window hides most problems.
3. Then build a throwaway spike of the winner's bar and launcher on the real stack, and measure it on the Gram
   before committing to a shell toolkit (D5).
