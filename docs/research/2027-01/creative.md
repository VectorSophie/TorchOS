# Creative computing references for TorchOS: whimsical, intimate, handmade environments

Checked 2027-01-01 (UTC). "Own run" means I drove it myself in headless Chromium through Playwright, with screenshots in `shots/`. "Docs" means I read the primary manual or source. "Fetched" means I read a page through a summarizing fetch, so treat its wording as near-verbatim, not exact. Quotes marked **(verified)** were grep-checked against the raw page text. Clones are in `research/clones/`. I did not run any build scripts or native binaries.

---

### Decker: a HyperCard-style multimedia sketchpad where every document is also a toolkit
Source: https://beyondloom.com/decker/, https://github.com/JohnEarnest/Decker (MIT, `LICENSE.txt`). Checked commit `9d8981c` (2026-12-31), `VERSION` 1.73. Manual: `docs/decker.md`. File format: `docs/format.md`.
- **Distinct:** A deck is a stack of cards (default 512×342). Each card holds six widget types: button, field, slider, grid, canvas, and contraption (a user-defined widget). The same file works as a toy, a document, a tool and a program. A deck saved as `.html` is "a self-contained standalone deck" that runs in any browser (`decker.md`, "Web-Decker and Native-Decker").
- **Feel (own run, web build v1.73):** Stark 1-bit black and white, a menu bar in a Chicago-like bitmap font, and hand-drawn arrows in the docs ("start a new deck!"). The subtitle under the logo changed between page loads: "found the secret chicken card yet?", "a program for your computer", "the everything machine". While a menu is open, buttons underneath render with dotted, greyed outlines. The guided tour teaches by example and is personal: the Widgets card is about a specific hen ("Galena is a Sapphire Gem hen… laid over 350 eggs"). It feels like a friend's notebook, not a product.
- **Specifics worth noticing:**
  - *Embodied data model:* "scripts are stateless… only changes to the deck itself will be persistent". All state lives in visible widgets, or in hidden widgets on an out-of-the-way card (`decker.md`, "Scripting").
  - *Listener:* a REPL at the bottom of the window. `me` is bound to whatever is selected or being edited. `selected` holds the current image selection or the selected widgets. Example: `each b k i in selected b.text:i end` renumbers the selected buttons ("The Listener").
  - *Locked decks* hide the editing UI, and locking is "a polite suggestion": ctrl+U+L+D unlocks ("Locked Decks").
  - *Sandbox by default.* File access goes only through user-consented `read[]`/`write[]`. A separately compiled "Danger Zone" exposes `danger.shell[]`, `danger.dir[]` and so on ("The Danger Zone").
  - *Volatile widgets:* derived state is discarded on save, and "Purge Volatiles" resets it.
  - *Drawing:* 28 1-bit patterns, 4 animated patterns (28–31, with a "Show Animation" toggle) and a 16-colour palette (`docs/images/palette.png`). Drag-and-drop is typed: `.csv` becomes a grid, `.hex` a palette, images are dithered, `.wav` opens the audio editor.
  - *Sound:* 8-bit signed 8 kHz mono (`format.md`, SND).
  - F1–F12 select tools. Touch mode switches itself on at the first touch event. There is even an SDL1 shim for the OLPC XO-4.
  - Site statement (fetched): "Decker includes no advertising, telemetry, gamification…" and "Build something that makes you happy."
- **TorchOS could adopt / reinterpret:**
  - The Listener's "`me` is whatever you're pointing at" applied to the desktop: an inspector bound to the focused window.
  - "Locked is a polite suggestion" for TorchOS-own surfaces: every shipped UI has a visible way in.
  - The embodied-data rule for TorchOS-own apps: no hidden state, everything is a file you can open.
  - Volatile versus persistent as a user-visible concept (what a checkpoint keeps and what it drops).
  - A rotating one-line subtitle on the greeter.
- **Inappropriate, and why:**
  - Text is limited to *DeckRoman*, a single-byte subset: "anything else… becomes unknown (�)" (`format.md`, "DeckRoman"; `decker.md` l.606). It cannot show Korean, so it fails as a primary TorchOS UI substrate.
  - The canvas-only rendering exposes no accessibility tree: `grep -c aria-` returns 0 in `js/decker.html` and `js/decker.js`, and there is no `prefers-reduced-motion` handling.
  - The classic-Mac look (512×342, "sosumi" sound name in the tour) is pastiche that TorchOS should not copy.

### WigglyPaint (a Decker deck): tools as physical objects, and lines that breathe
Source: `examples/decks/wigglypaint.deck` in the Decker repo (171 KB, deck v1.7, "by Internet Janitor"; MIT with the repo). Own run, loaded into Web-Decker.
- **Distinct:** A whole drawing app written as a Decker deck. Each stroke is re-jittered every frame, so the drawing "boils" like hand-drawn animation.
- **Feel (own run):** The tools are drawings of real objects: nib pen, pencil, brushes, and markers labelled "pink", "cyan", "yellow". The big scrawled buttons read EXPORT, ALTER, OOPS! (undo) and OBLITERATE! (clear). I drew a spiral and took two screenshots 170 ms apart. 21,304 pixels differed, all inside the stroke's bounding box, so the boil is real and continuous.
- **Specifics:** Verbs have personality ("OOPS!", "OBLITERATE!") while the layout stays conventional: canvas left, tools right, actions bottom.
- **TorchOS could adopt:** Name destructive and undo actions in a warm, plain voice ("Oops" for undo) in TorchOS's own tools. Draw the toolbox as objects in the one playful app (a scrapbook or sketch tool), not in system chrome.
- **Inappropriate:** The boil means constant redraw, which costs power and draws the eye. It must never touch text or system UI.

### Uxn / Varvara: a tiny virtual computer one person can rebuild, as "amber for software"
Source: https://wiki.xxiivv.com/site/uxn.html, https://wiki.xxiivv.com/site/varvara.html, https://git.sr.ht/~rabbits/uxn (MIT; README only). Checked `e2ba339` (2026-10-20). Talk transcript: https://100r.co/site/weathering_software_winter.html (26 Nov 2022).
- **Distinct:** A stack VM ("Uxn") plus a device spec ("Varvara") small enough to reimplement. Uxn is "a portability layer and an attempt at crafting a comfortable amber for software" **(verified)**. The emulator list in the README spans SDL2, Win32, the Linux framebuffer, a bootable BIOS floppy, GBA, N64, Nintendo DS, Playdate, 68k Mac and a Nook e-reader.
- **Feel (own run, uxn5 web emulator):** Crisp pixel rendering, four colours per program, menus in the same tiny bitmap font, and an instant start.
- **Specifics:**
  - *Varvara devices:* System, Console, Screen, Audio×4, Controller, Mouse, File×2, Datetime, each with 16 one-byte ports.
  - *Screen:* two layers (the foreground treats colour 0 as transparent) and four colours set through the System r/g/b ports. The screen vector runs at 60 Hz.
  - *File device:* directory listings are tab-separated "for tsv parsers".
  - *Measured ROM sizes* (downloaded 2027-01-01): Left 17,908 B, Potato 16,226 B, Noodle 8,881 B, Nasu 8,776 B.
  - Quotes **(verified)**: "to make fast software, you need slow computers"; "I want my future self to be able to reimplement my entire system at most in a weekend"; "a system that could fit on a t-shirt"; "a way of doing computers that nobody could take away from me".
- **TorchOS could adopt / reinterpret:**
  - A *t-shirt test* for TorchOS-own mechanisms: the recovery model (checkpoint, rollback, journal) should fit on one printed card that ships with the install.
  - A *slow-computer rule:* develop and judge TorchOS-own surfaces on the slowest supported machine.
  - The *portability mindset* for user data: formats plain enough to outlive TorchOS.
- **Inappropriate:** Replacing Linux apps with VM ROMs. Uxn programs cannot use the system clipboard or an IME (Left offers "ctrl+shift+u Unicode input", not Hangul composition), and fonts are tiny bitmaps. It is a philosophy to borrow, not a runtime to ship as the desktop.

### Hundred Rabbits tool ecosystem (Potato, Left, Noodle, Nasu, Orca, Dotgrid, Themes): small sharp tools that share conventions
Source: https://100r.co/site/philosophy.html (site content BY-NC-SA 4.0), https://wiki.xxiivv.com/site/{potato,theme,snarf,manifest}.html, https://git.sr.ht/~rabbits/{left,noodle,nasu,potato,orca}. Left and Noodle are MIT; Nasu and Potato are ISC-style; Orca is MIT; https://github.com/hundredrabbits/Themes is MIT. Checked: left `3a3fb8e` (2026-12-31), noodle `3b44783`, nasu `8a061a3`, potato `b909c57` (2026-09-07), orca `9ec55aa`, Themes `8ac49d6` (2022-11-03).
- **Distinct:** Two people living on a sailboat built every tool they use. Philosophy page: "We build and design our tools to work offline first", "We build simple tools to tackle specific tasks", and "We target 20 years old hardware as to encourage recyclism" **(verified)**. What makes it an *environment* rather than a pile of apps is a set of tiny shared conventions:
  - `.theme`: 6 bytes, four colours, read by every app at start ("Four colors should be more than enough for any interface").
  - `.snarf`: the clipboard is a hidden file in the working directory (the term comes from Plan 9).
  - `manifest`: each app declares a table of its shortcuts and functions, used for key lookup.
  - Electron-era themes are an SVG: a 96×64 swatch image whose element ids name nine roles (`background`, `f_high/med/low/inv`, `b_high/med/low/inv`). "Drag and drop them onto the application window, to install them" (Themes README). About ten apps plus third-party tools honour it.
- **Feel (own run):**
  - *Potato* (a "desktop environment" ROM): a dithered teal desktop, a menu bar ("Potato File Open Select Go") with a clock at the right, and a file icon with a tiny face. The Potato menu offers About, Wallpaper, Theme, Screensaver and Exit. The wallpaper is a hidden `.wallpaper` 1-bit file drawn in Noodle, and the theme is edited in Nasu. The OS is built out of the same tools you use.
  - *Left, Noodle, Nasu* share one grammar: app name first in the menu bar, the current filename shown *in* the menu bar, and a glyph showing save state. Noodle's docs: "The little diamond… black… saved, the red state indicates that the file has unsaved changes"; Nasu uses a star. Left's empty state reads "Empty | 47317 bytes free."
  - *Orca* (web build): a black grid with the full operator legend a–z shown as the empty state, and a status line (`104x41  8/8  120`, "No Input Device").
  - *Dotgrid* (docs): "notice how the available tool icons become lighter, that means you have enough points to use them".
- **Specifics:** Potato's window control is d-pad shaped: "B+Up expand, B+Down tab, B+Right open, B+Left close". XXIIVV dates things in its own Arvelie calendar (26 fourteen-day months A–Z, e.g. `02E07`). A personal calendar as a form of voice.
- **TorchOS could adopt:**
  - One theme file that is its own preview and can be dropped onto any TorchOS surface, generating configs for Hyprland, waybar, GTK, the terminal and the launcher.
  - A save-state glyph in the bar for the whole system, meaning "changed since the last checkpoint".
  - A shortcut manifest per TorchOS tool that feeds one generated keybinding overlay.
  - The empty state as a legend (Orca) instead of a blank page.
  - Tool icons that show whether they can act right now (Dotgrid).
- **Inappropriate:**
  - The Theme Benchmark (`scripts/benchmark.js` l.27–41) gives full marks to any colour pair at ≥2:1 contrast. My run showed "perfect 65/65" with 2.09:1 and 3.00:1 pairs, well under WCAG's 4.5:1 for text.
  - I measured the defaults in my screenshots. Left's secondary text #887777 on #eeeeee is 3.66:1 and its accent #44aa99 is 2.43:1. Noodle and Nasu's mint #aaeebb on white is 1.34:1. Potato's labels on teal are about 2.3:1.
  - Copy/paste only via `.snarf` ("It is not possible to copy text from another document to paste directly into Left").
  - Site prose and art are BY-NC-SA, so borrow ideas, not assets.

### HyperCard: the gentle slope, encoded as user levels
Source: https://en.wikipedia.org/wiki/HyperCard (release 11 Aug 1987, Bill Atkinson; HyperTalk by Dan Winkler). User levels come from secondary sources (snow.edu course notes, START magazine 1990) that point to the *HyperCard User's Guide* 1987/88 (PDFs on vintageapple.org, not read in full). Proprietary, discontinued.
- **Distinct:** Five user levels chosen on the Home stack's preferences card: Browsing, Typing, Painting, Authoring, Scripting. Power unlocks stepwise. Claris shipped a low-level Home stack that users could override by typing `magic` in the message box (Wikipedia footnote).
- **Feel:** Not run. Known through Decker, which reproduces it closely.
- **TorchOS could adopt:** Treat levels as *reveal*, not permission. The same bar or launcher shows "edit this" affordances only once the user asks, and nothing is locked.
- **Inappropriate:** Gating by skill level patronises the owner of a personal machine.

### Picotron (and PICO-8): a "fantasy workstation" with a cosy toy OS and built-in time travel
Source: https://www.lexaloffle.com/picotron.php, manual https://www.lexaloffle.com/dl/docs/picotron_manual.html (v0.3.0e), https://www.lexaloffle.com/pico-8.php. Proprietary ($19.99 / $14.99).
- **Distinct:** "It has a toy operating system designed to be a cosy creative space, but runs on top of Windows, MacOS or Linux" (manual). 480×270, 64 colours, Lua 5.4, and "every tool in Picotron is written in userland and can be replaced". PICO-8: 128×128, 16 colours, 32k carts, and the SPLORE cart browser.
- **Feel (official screenshots, not run, proprietary):** A warm peach or pink desktop with dotted wallpaper, chunky outlined pixel icons with filename labels, and a row of workspace icons top-right (code, sprite, map, sfx, music). System Settings lists Theme (aqua, biz, candy…) and Wallpaper (pattern, robot, skellytown, triplane). A multi-file "stack" icon shows for `todo.txt`.
- **Specifics:**
  - **Anywhen:** every file save inside Picotron records a delta. Append `/@/` to any path to browse by day and time: `ls /desktop/mycart.p64/@` lists dates, and `edit /desktop/todo.txt/@/2025-01-01/00:00:00.txt` opens a past version. `open /desktop/@` browses the folder's history. Logs are stored per month outside the drive, and you can delete whole months.
  - *Tooltray:* run any windowed program, drag it into the pull-down tray, and it relaunches at every boot.
  - Wallpapers and screensavers are ordinary carts placed in `/appdata/system/{wallpapers,screensavers}`.
  - New shell commands are `.lua` files dropped in `/appdata/system/util`.
  - Carts are 256k `.p64.png`: the program travels inside a picture.
- **TorchOS could adopt:**
  - Anywhen-style *paths* for files, backed by Btrfs snapshots (`torch when ~/notes/todo.md`, and "Versions" in the file manager).
  - A pinned tray for small windows, done as a Hyprland special workspace.
  - Shareable PNG "postcards" that carry a whole desktop look.
  - The rule that TorchOS's own tools are replaceable userland, just config files.
- **Inappropriate:** The emulated, fixed-resolution desktop. TorchOS must stay native and at native resolution.

### Bitsy: a deliberately tiny world-maker whose constraints are the charm
Source: https://github.com/le-doux/bitsy (read-only archive; moved to https://codeberg.org/adamledoux/bitsy), MIT. Checked `ee412fa` (2026-07-22).
- **Distinct:** 8×8 tiles on a 16×16 room, giving a 128×128 world (`tilesize = 8; mapsize = 16` in `editor/script/generated/resources.js`). Dialogue text effects `{wvy}`, `{shk}` and `{rbw}` (wavy, shaky, rainbow) are markup, not code.
- **Feel:** Not run; read from source.
- **Specifics:** Fonts are plain-text `.bitsyfont` files. `dev/resources/bitsyfont/unicode_asian.bitsyfont` is 18×18 with 19,168 glyphs, but only **2,350 Hangul syllables** (the KS X 1001 set, not all 11,172). I counted them.
- **TorchOS could adopt:** Expressive text as markup in TorchOS's own messages, used sparingly ("rollback {wvy}complete{/wvy}" is probably too much). Human-readable font and asset formats.
- **Inappropriate:** Partial Hangul coverage shows up as missing glyphs (tofu) in ordinary Korean text.

### Playdate OS and Pulp: a whimsical device OS with hard-nosed legibility rules
Source: https://play.date/pulp/ (fetched), https://help.play.date/developer/designing-for-playdate (fetched). Proprietary.
- **Distinct:** Pulp is "a click-and-place game maker" in the browser, inspired by Bitsy. The design guide gives *numbers* for 1-bit legibility.
- **Feel:** Not run.
- **Specifics (from the guide):**
  - Dialogue text at least 12 px, preferably 14 px. HUD text down to 10 px; anything else at least 8 px.
  - Font strokes "at least 2 pixels thick".
  - Legibility test: "hold up your Playdate against a printed book."
  - Clean up computer dithering by hand.
  - When scrolling 2×2 checker patterns, "Always scroll by a multiple of 2 pixels" to avoid flashing.
  - Turn-based games can lower the refresh rate to save battery.
  - The fallback font (Asheville 14) "is specifically meant to communicate to you that something has gone wrong": an error signalled by typography.
  - Launcher cards animate through selection, launch and loading, and chain into the first screen.
- **TorchOS could adopt:**
  - These legibility numbers as gates for any bitmap or dithered surface TorchOS owns.
  - An idle-aware refresh policy for TorchOS widgets.
  - A deliberately odd fallback glyph or font, so missing translations and glyphs are noticed in testing.
  - Chained transitions (greeter, then desktop) that also hide nothing.
- **Inappropriate:** The crank, the fixed 400×240 screen and the card metaphor are device-specific.

### Kid Pix (public-domain 1.0, via the JS reimplementation) and Mario Paint: tools that make noises and jokes
Source: https://kidpix.app, https://github.com/vikrum/kidpix (GPL-3.0; README: "In 1989 Kid Pix 1.0 was released into the public domain"). Checked `99c67f3` (2025-04-03). Mario Paint from https://www.mariowiki.com/Undodog (via search).
- **Distinct:** Every tool has its own sound *and* sub-variants, some absurd.
- **Feel (own run of the JS version):** A wall of pattern swatches, a vivid 1990s palette, and tool icons as objects (pencil, line, box, oval, brush, electric mixer, bucket, eraser, "A", stamp, moving truck, face). The splash card ends "This copy of JSKIDPIX belongs to… YOU!". The README's guide is "there's no guide—have fun!"
- **Specifics (from the `snd/` and `js/tools/` trees):**
  - Sounds come in start, *during* and end phases (`kidpix-tool-line-start/during/end.wav`). The move tool is a truck with `truckin`, `truck-skid` and other sounds.
  - Eraser variants include doorbell, fade-away, hidden-pictures, letters and white-circles, plus a TNT eraser.
  - Undo (button or ctrl+z) plays a spoken "oops" (`js/init/kiddopaint.js` l.228–231, 409–411). Mario Paint's undo is a character, Undodog.
- **TorchOS could adopt:** Undo and rollback as a *friendly, named, audible* act ("oops"), not an alarming recovery procedure. Three-phase sounds for long operations (snapshot start, progress, done) so you can *hear* an install finish while looking elsewhere.
- **Inappropriate:** Sounds on every click. Hidden modifier features with no docs. The children's register as the system voice.

### Electric Zine Maker (Nathalie Lawhead): breaking things is a feature
Source: https://alienmelon.itch.io/electric-zine-maker (Cloudflare blocked my headless browser) and https://www.nathalielawhead.com/candybox/?p=4200, both via search summaries only. Free beta; licence unverified.
- **Distinct:** A print-ready zine maker with "weird and silly tools" (ASCII, glitch, perlin-noise paint). According to the search summary, each tool can be used "totally broken" or controlled.
- **Feel:** Not seen. Reviewers compare it to Kid Pix and Kai's Power Goo.
- **TorchOS could adopt:** A *controlled vs. wild* toggle for one playful tool, such as the wallpaper generator.
- **Inappropriate:** Glitch aesthetics near status or recovery UI.

### Mu and "freewheeling apps" (Kartik Agaram): software sized for one person to change
Source: https://github.com/akkartik/mu (GPLv2), checked `28131f8` (2026-04-01). https://akkartik.name/freewheeling/ and https://akkartik.name/lines.html (fetched).
- **Distinct:** Mu is "a human-scale computer": "Mu is designed for _you_, to run one computer" (README). Its goals: "All design decisions comprehensible to a single individual" and "Clear error messages over expressive syntax". The freewheeling list: prefer software "with thousands rather than millions of users", "that seldom requires updates", "that _you_ can modify".
- **Feel:** Not run. lines.love is about 40 KB of LÖVE, and the .love file *is* the full source.
- **Specifics:**
  - lines.love is a plain-text editor with inline drawings stored as readable text (fenced `lines` blocks with JSON coordinates), so a drawing degrades into legible text.
  - Hold the mouse to draw; press `o` mid-stroke to turn the line into a circle.
  - ctrl-h gives context help over a drawing. Infinite undo, autosave.
  - Mu treats tests as documentation: "If something doesn't make sense, try changing it and see what tests break."
- **TorchOS could adopt:**
  - TorchOS-own apps small enough to ship as their source, with "open my source" in their menu.
  - Notes that can hold tiny sketches stored as text.
  - Well-named tests as the user-facing explanation of what a `torch` command guarantees.
- **Inappropriate:** Mu's own stack (32-bit x86, no networking) is not a foundation. The lesson is scale and legibility.

### Squeak / Etoys / Cuis (Morphic): every visible thing can be grabbed and inspected
Source: mailing-list and tutorial sources via search (e.g. https://mvolkmann.github.io/blog/smalltalk/41-morphic/, squeak-dev archives). Handle colours are partially verified only. Squeak is MIT/Apache.
- **Distinct:** Option-click (Squeak) or cmd-click (Cuis) on *any* on-screen object opens a **halo** of handles around it: resize, rotate, duplicate, debug/inspect, help. Repeating the click walks outward through nested objects.
- **Feel:** Not run.
- **TorchOS could adopt:** A desktop halo. Super+Alt+click any window to get a small ring or card for that window: app and package name, where it came from (repo, Flathub, AUR, AppImage), its config paths, "edit config (checkpoint first)", "undo last change to this app", "why is it slow" (CPU and memory). This is buildable with `hyprctl clients -j`, `/proc/<pid>`, `pacman -Qo` and `flatpak info`.
- **Inappropriate:** Direct mutation of live objects. On Linux the "object" is another vendor's app. Inspect and route to its config; don't poke its internals.

### Glamorous Toolkit: moldable development, with a custom view for each question
Source: https://gtoolkit.com (fetched), MIT.
- **Distinct:** "Start with a specific question. If there is no relevant tool, build one." Objects carry multiple *contextual views*, and tools appear when their context is present. The page stresses "deterministic answers" over AI summaries.
- **Feel:** Not run.
- **TorchOS could adopt:** `torch` objects (a snapshot, a package, a unit, a window) each get two or three tailored views instead of one generic dump. A snapshot's views: what changed, which packages moved, and which boots used it.
- **Inappropriate:** A Pharo-image research IDE is not a desktop.

### Folk Computer (and Dynamicland): programs on paper, a shared room-sized database
Source: https://folk.computer, https://github.com/FolkComputer/folk (Apache-2.0). Checked `5f4bc01` (2026-12-30). README: "pre-alpha".
- **Distinct:** A projector, camera and printer turn physical pages into programs. Programs communicate through a reactive fact database:
  - `Claim $this is cool`
  - `When /x/ is cool & /x/ is a person with /n/ legs { Wish $this is labelled "…" }`
  
  (README, "Wish and Claim").
- **Feel:** Not run (needs dedicated hardware).
- **TorchOS could adopt:** The *claim/when/wish* shape for TorchOS's own automation: small rules over system facts ("When battery < 20% & on-battery, wish the wallpaper is still"). It is readable, composable and reversible because rules are just statements.
- **Inappropriate:** The projector hardware. The Tcl runtime is not needed to borrow the rule shape.

### Ink & Switch: malleable software, local-first, Potluck and Embark
Source: https://www.inkandswitch.com/essay/malleable-software/ (Litt, Horowitz, van Hardenberg, Matthews, June 2025; fetched).
- **Distinct:** Defines malleable software as "a software ecosystem where anyone can adapt their tools to their needs with minimal friction". Patterns: a gentle slope from user to creator, tools over apps, shared data across tools, composable UIs, and communal creation. Potluck: plain-text notes gain behaviour (scaling recipes, timers) through pattern highlighters. Embark: an outline with embedded maps and calendars that share context.
- **Feel:** Essay only.
- **TorchOS could adopt:** Potluck's trick on plain files. TorchOS's notes or launcher recognise patterns in the user's own text (a duration becomes a timer, `pkg:foo` becomes an install link, a date becomes a reminder) without importing the note into a database.
- **Inappropriate:** Sync infrastructure and collaborative CRDT stacks. They are out of scope for a single-user daily driver.

### Sugar (OLPC): the Journal replaces "Open", and a View Source key
Source: https://wiki.sugarlabs.org/go/Design_Team/Human_Interface_Guidelines (fetched, revision 59549; written in 2006, "only partly implemented"). GPL.
- **Distinct:** No saving. Auto-journaling "amounts to maintaining an automatic incremental backup". The design "replaces the act of opening with the act of resuming a previous activity instance". Entries carry who, when and tags. "Keep" copies the current state as a separate entry. A physical View Source key "peels away the activity layer, allowing children to view the underlying source code".
- **Feel:** Not run.
- **TorchOS could adopt:**
  - A *machine journal*: the snapshot timeline read as a diary ("Tuesday: installed OBS; edited Hyprland bindings; checkpoint before kernel swap"), with user notes and tags on entries, and "resume" meaning boot or restore.
  - A View Source key binding for TorchOS-own surfaces.
- **Inappropriate:** Replacing the file manager with the Journal. TorchOS runs ordinary apps that expect files.

### 9front / Plan 9: text is the interface, and the project has a voice
Source: http://9front.org (raw text fetched). Licence not checked.
- **Distinct:**
  - acme and rio: any word on screen can be executed or "plumbed" (opened by pattern).
  - 9front's *voice* is consistent and dry. Homepage: "THE PLAN FELL OFF", "latest release: THIS WAS SUPPOSED TO BE FUN", "Only six remote holes in the default install, in a heck of a long time!", "Ages: 5 & Up".
- **Feel:** Website only.
- **TorchOS could adopt:**
  - Release names and a dry voice confined to release notes, website and `torch --version`.
  - Plumbing: clicking `snapshot 142` or `linux-cachyos` in any TorchOS output opens the right inspector.
- **Inappropriate:** In-group irony in install, error or recovery text. The joke lands on a website, not on someone whose machine won't boot.

### Dusk OS / Collapse OS / Permacomputing: small enough to carry, "more documentation than code"
Source: http://duskos.org (CC0), http://collapseos.org, https://permacomputing.net/Principles/ (edited 2025-06-12). Raw text fetched.
- **Distinct:** Dusk OS:
  - "less than 6000" lines for a booted i386 system with a C compiler, assembler and editor.
  - "Has more documentation than code."
  - "Designed to run smoothly on 30 years old machines."
  - "contains no LLM-generated code."
  
  Permacomputing principles include "Observe First", "Not Doing" and "Expose The Seams" ("Seamlessness in software obfuscates inner-workings and is a myth").
- **Feel:** Not run.
- **TorchOS could adopt:** "Expose the seams": when `torchd` does privileged work, the bar names it. Keep the recovery path's docs at least as long as its code.
- **Inappropriate:** Collapse-readiness as identity. It's a different user.

### Windows 93 and Poolsuite: retro web desktops as jokes (brief)
Source: https://www.windows93.net (own run, boot text "Version: 3.2.2"), https://poolsuite.net (own run). Both proprietary.
- **Distinct / Feel (own run):**
  - Windows 93 shows a green boot log, then a pixel parody of the Windows flag with a smiley. The desktop did not load within 20 s headless.
  - Poolsuite shows a splash, "PFM Leisure Enhancer Version 3.0.2", with a fake progress bar reading "Applying Vacation-SPF-30.. 30%". It stalled at 30% when its API call failed, so the joke bar hid a real error.
- **TorchOS could adopt:** Only the idea that a status line can have a voice.
- **Inappropriate:** Brand parody (the "recreation of an existing OS" trap), heavy JavaScript, and fake progress. Every TorchOS progress bar must report real work.

---

## 1. Patterns across this group
- **A small, closed palette and one bitmap font, applied everywhere the author controls.** Decker (patterns plus 16 colours), Varvara (4 colours), PICO-8 (16) and Picotron (64). Coherence comes from the constraint, not from decoration.
- **The tools that make things are the same tools that make the environment.** Potato's wallpaper is drawn in Noodle and its theme edited in Nasu. Picotron's editors are userland. Decker's manual is a deck. Nothing is "system-only".
- **Visible, editable state; no hidden magic.** Decker's embodied data model, Sugar's View Source, Smalltalk halos, Mu's "comprehensible to a single individual", and permacomputing's "expose the seams".
- **History you can walk into.** Picotron's Anywhen paths, Sugar's Journal, Kid Pix's "oops" and Mario Paint's Undodog. Undo has a face or a voice, not a modal warning.
- **Conventions shared across tools instead of a big framework.** `.theme`, `.snarf`, the manifest, the 9-role theme SVG. Each is tiny, and together they make separate apps feel like one place.
- **Personal authorship shows.** The named hen on the Decker tour, XXIIVV's own calendar, "This copy… belongs to YOU!", 9front's release names. The charm comes from a specific person's taste, not a brand system.
- **Each thing is a portable artifact you can share.** A deck as one HTML file, a Picotron cart as a PNG, a Uxn ROM under 20 KB, a theme as an SVG you drag onto a window.
- **Playful verbs, conventional layout.** WigglyPaint and Kid Pix joke in labels and sounds, but canvas, tools and actions sit where you expect them.

## 2. Top 12 concrete ideas for TorchOS (ranked)
1. **"Edit this" on every TorchOS-owned surface, with an automatic checkpoint.** Right-click a bar module, launcher or greeter element, choose "Edit this…": a checkpoint is taken, then `local.lua` or the module's config opens at the right line, and a one-click revert is offered. (Decker unlock, HyperCard levels, Sugar View Source.)
   *Fit:* uses existing Snapper, `torchd`, chezmoi and `local.lua`, with no new daemon. Reversibility becomes the reason to experiment.
2. **An "Oops" strip: the last N system changes as cards, each revertible.** Package operations, `torch` config changes and kernel swaps appear in one strip (Super+Z or a bar glyph), with a short, optional "oops" sound on revert. (Kid Pix, Undodog, Anywhen.)
   *Fit:* a thin UI over the existing snap-pac pairs, `snapper list` and the R-A rollback journal.
3. **A machine journal: `torch journal` plus a small window that reads snapshots as a diary.** Human-worded entries ("Installed obs-studio", "Checkpoint before CachyOS kernel"), user notes and tags on any entry, and the same wording in the grub-btrfs boot menu. (Sugar Journal.)
   *Fit:* Snapper descriptions and userdata already carry this. It makes "becomes increasingly yours" literal: a readable history.
4. **Desktop postcard: export and import your whole look as one PNG.** `torch look export` saves a screenshot with the chezmoi-managed look (theme, Hyprland Lua, waybar, wallpaper) embedded in a PNG chunk. Dropping a postcard onto the desktop shows a diff before applying (the locked chezmoi rule), then checkpoints. (Picotron `.p64.png`, Decker single-file decks.)
   *Fit:* "portability of personal configurations" as one shareable, offline object.
5. **One theme file that is its own preview, enforced by a real contrast gate.** A 9-role SVG swatch (Hundred Rabbits roles). `torch theme check` requires ≥4.5:1 for text roles and ≥3:1 for UI strokes, then generates Hyprland, waybar, GTK, terminal and launcher configs. Drag a swatch onto the bar to apply.
   *Fit:* a small generator. It fixes the original benchmark's ≥2:1 leniency and themes third-party apps through their own configs.
6. **Inspect-anything halo: Super+Alt+click any window for a card about it.** Shows app, package and origin (repo, Flathub, AUR, AppImage), config paths, memory and CPU, "open config (checkpoint first)", and "undo last change to this app". (Smalltalk halo, Decker Listener's `me`, GT contextual views.)
   *Fit:* all local, fast data (`hyprctl clients -j`, `/proc`, `pacman -Qo`, `flatpak info`). It makes `torch install`'s many sources legible.
7. **A system "unsaved" glyph in the bar: changed since the last checkpoint.** One small mark, like Noodle's diamond or Nasu's star, that fills when packages or tracked configs changed after the last checkpoint. Click it to checkpoint with a name.
   *Fit:* cheap to derive from the pacman log and `chezmoi status`, with no full `snapper status` diff. It builds the checkpoint habit without nagging.
8. **Shared tiny conventions for TorchOS's own tools.** The same theme file, a TOML shortcut manifest per tool, and one generated keybinding overlay (Super+/) built from all manifests plus `bindings.lua`. (Varvara `.theme`, manifest, snarf.)
   *Fit:* consistency without a toolkit, and help that matches the real bindings.
9. **Tinker sessions.** `torch tinker 30m` checkpoints, marks the session in the bar, and at the end asks "keep or roll back?" with a diff. It auto-reverts at next boot unless kept. (Decker volatility; permacomputing "observe first".)
   *Fit:* reuses the rollback state machine.
10. **A sound pack with start, during and end phases for long operations.** Snapshot taken, install progress tick, done, rollback complete. One folder of small OGGs, played with `pw-play`, off by default on battery, and with a silent visual equivalent. (Kid Pix three-phase sounds.)
    *Fit:* negligible CPU, no daemon.
11. **Pixel identity only where TorchOS owns the pixels, at integer scale and with full Hangul.** Greeter, boot menu, recovery screen, launcher header and icons use a 1-bit pattern set and a bitmap font with full Hangul (Galmuri11 at 12 px or Galmuri14 at 15 px, OFL; Galmuri7 lacks syllables). Body text falls back to a vector font at non-integer scales. Playdate's numbers (≥12 px dialogue, ≥2 px strokes) are the gate.
    *Fit:* cheap rendering and a recognisable identity, with Firefox and LibreOffice left alone.
12. **Pinned tray for small windows.** Drag any small window (clock, scratch notes, pomodoro, Decker) into a Hyprland special workspace that comes back at login. (Picotron tooltray.)
    *Fit:* configuration only, no custom shell.

Honourable mentions:
- The greeter subtitle rotates from a user-editable file, as on Decker's title card.
- The wallpaper is regrown once a day from the existing deterministic `scripts/branding/generate_wallpaper.py`, seeded by hostname and date. It stays static in between, so it costs nothing.
- Potluck-style pattern recognition in the launcher.
- Folk-style `When … wish …` rules for small automations.
- Ship Decker as an optional "scrapbook" app (MIT, SDL2, Linux-native), clearly labelled English-only.

## 3. Traps
- **Contrast (measured):**
  - Hundred Rabbits' theme benchmark scores ≥2:1 as full marks (`benchmark.js` l.27–41).
  - Defaults I measured: Left's secondary text 3.66:1, its accent 2.43:1, Noodle and Nasu's mint 1.34:1, Potato's labels about 2.3:1.
  - Dithered patterns behind text lower the effective contrast further.
  - The rule: text roles ≥4.5:1, UI strokes ≥3:1, no text on patterns.
- **Screen readers:** Decker, Uxn and Picotron draw everything into one canvas or framebuffer. Web-Decker has zero ARIA attributes. TorchOS-own apps must use GTK4 or Qt widgets (AT-SPI) or at least expose text. Don't build the launcher or greeter as a raw canvas.
- **Keyboard:**
  - Potato is d-pad-first.
  - Noodle, Nasu and WigglyPaint are mouse- or drag-first.
  - Kid Pix hides features behind undocumented modifiers ("no guide—have fun!").
  - Every TorchOS action needs a keyboard path and must appear in the generated shortcut overlay.
- **Motion and flashing:**
  - WigglyPaint's boil redraws every frame (I measured 21k changed pixels in 170 ms).
  - Decker's animated patterns 28–31 have only an in-app toggle, and its own manual warns photosensitive users before the pinwheel example.
  - Playdate warns that scrolling 2×2 dithers at odd offsets flashes.
  - TorchOS must honour one reduce-motion switch, wired to Hyprland `animations:enabled` and GTK `gtk-enable-animations`. Never animate text.
- **i18n (Korean):**
  - Decker's DeckRoman cannot encode Hangul.
  - Bitsy's Asian font has 2,350 of 11,172 syllables.
  - Galmuri7 has 4,358 syllables. 8 px Latin pixel fonts cannot carry Hangul, so about 12 px is the floor.
  - Bitmap fonts blur at fractional scaling (1.25×, 1.5×).
  - VM apps lack IME: Left has only "Unicode input", with no Hangul composition.
  - Any TorchOS text field must go through a toolkit with Wayland text-input and fcitx5 support. Test with real Korean strings (long syllable runs, mixed Korean and English) before freezing a font.
  - Korean copy for jokes and release names needs its own writer, not a translation.
- **Performance and battery:**
  - Live wallpapers and screensavers (Picotron, Potato) and boiling lines keep the compositor busy. On Iris Xe that means GPU wakeups on battery.
  - Picotron itself runs a VM at 8M instructions per second per process.
  - Windows 93 didn't finish booting in 20 s headless. That's not a benchmark, but heavy web-desktop art is not a model.
  - Prefer static, daily-regenerated art and idle-aware widgets.
- **Honesty:** Poolsuite's fake progress bar hid a real failure. Jokes in error or recovery paths (9front-style irony) hurt exactly when users are stressed. Keep the voice in release notes, empty states and the greeter, and keep recovery text literal.
- **Pastiche and licensing:**
  - The classic-Mac flavour (Decker's 512×342, "sosumi") and Windows parody are recreations of someone else's identity.
  - Hundred Rabbits site content is BY-NC-SA.
  - Kid Pix assets trace to a 1989 public-domain release, but the JS port is GPL-3.0.
  - Borrow mechanisms, not assets.
- **Constraint fetish:** "Four colors should be more than enough for any interface" works for TorchOS-own tools. An OS-wide 4-colour theme breaks photo, video and browser content. Constrain only owned surfaces.
- **Isolation:** VM-based tools (Uxn `.snarf`) don't share the system clipboard, drag-and-drop or file pickers. Charm that breaks copy/paste is a regression.

## 4. Screenshots saved (`<session scratch>/research/shots/`)
- `decker-tour-first.png`: Web-Decker v1.73 title card, 1-bit, "found the secret chicken card yet?" subtitle.
- `decker-tool-menu.png`: Tool menu; buttons go dotted while a menu is open.
- `decker-file-menu.png`: File menu; subtitle "the everything machine".
- `decker-tour-card2.png`, `decker-tour-card5.png`, `decker-tour-card8.png`: tour cards (Cards; Widgets, about a hen named Galena; Inside Actions with hand-drawn arrows).
- `decker-guis.png`: the "5GUIs" example deck (7GUIs adaptation).
- `decker-doc-wings.png`: manual figure, Decker with left and right toolbars, brushes and 1-bit patterns, a dithered chicken photo.
- `decker-doc-palette.png`: manual figure, 28 patterns, 4 animated slots and 16 colours with indices.
- `decker-doc-listener.png`: manual figure, the Listener REPL (input left, results right-aligned).
- `decker-wigglypaint.png`: WigglyPaint title card (deck loaded into Web-Decker).
- `decker-wigglypaint-drawn-a.png`, `decker-wigglypaint-drawn-b.png`: my spiral stroke, two frames 170 ms apart (the boil). Tools drawn as pens and markers; OOPS!, OBLITERATE!, EXPORT, ALTER.
- `uxn-left.png`: Left text editor in uxn5, empty state "Empty | 47317 bytes free.", diamond save glyph.
- `uxn-noodle.png`: Noodle 1-bit illustration tool, mint/black/white theme, filename in menu bar.
- `uxn-nasu.png`: Nasu sprite editor, four-colour UI.
- `uxn-potato.png`: Potato desktop, dithered teal, face-icon file, clock in menu bar.
- `uxn-potato-menu.png`: Potato menu (About, Wallpaper, Theme, Screensaver, Exit).
- `orca-web.png`: Orca web build, empty grid showing the full operator legend and status line.
- `hr-theme-benchmark.png`: Hundred Rabbits Theme Benchmark scoring "perfect 65/65" with 2.09 and 3.00 contrast pairs.
- `picotron-desktop2.png`: official Lexaloffle image, Picotron desktop with System Settings (Theme and Wallpaper lists). Not my run.
- `picotron-fantasy-desktop.png`: official Lexaloffle GIF frame, pink dotted desktop, file-stack icon, workspace icons. Not my run.
- `kidpix-js.png`: jskidpix start screen, tool column, pattern swatches, "belongs to… YOU!" card.
- `windows93-boot.png`, `windows93-start.png`: Windows 93 boot log and logo. `poolsuite-home.png`: Poolsuite splash stalled at 30%.

Scripts used: `research/scripts/{shot,decker,decker2,decker4,decker5,uxn,uxn2,w93,ezm}.js`. ROMs: `research/roms/`. Raw page text: `research/pages/`.
