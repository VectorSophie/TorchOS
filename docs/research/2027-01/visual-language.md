# TorchOS visual-language references

Checked 2027-01-01 (UTC). Sources: repos cloned with `git clone --depth 1` into `research/clones/`, font files from Google Fonts (`google/fonts` raw), Fontsource CDN and Naver's CDN, plus web pages. Fonts were measured with fontTools and rendered with Chromium (Playwright) at device scale 1, 1.25, 1.5 and 2. Tags: **[v]** = verified this session from the primary source or file. **[s]** = secondary source only. **[gk]** = general knowledge, not re-checked here. **[m]** = measured here.

"AA ratio" below is my own metric: the share of inked pixels that are partial grey (20–235) in a device-pixel screenshot. 0.0 means perfectly crisp 1-bit output. Scripts are in `research/scripts/`. Raw numbers are in `shots/*-aa-ratio.json`.

---

## 1. Devices and systems with a strong UI personality

In every case, the charm comes from a few constrained decisions repeated consistently. Decoration is not where it comes from.

| Reference | Source | What is distinctive | TorchOS could take | Avoid |
|---|---|---|---|---|
| **Playdate OS** (Panic) | help.play.date/developer/designing-for-playdate [v] | 400×240 1-bit Sharp Memory LCD at 173 ppi. Panic says the system UI should be "clear, readable, quick to use, and playful where appropriate", with games as "the star of the show". Text guidance: at least 8 px, 10 px for HUD, 12–14 px for dialogue, strokes ≥ 2 px thick, and a "compare against a printed book" size test. A 2×2 checkerboard scrolled by 1 px flashes, so scroll by multiples of 2. Default 30 fps, 20 acceptable for chunky motion. Sound must have visual equivalents. | Physical size rules for pixel type (test on the real Gram panel against a book). "Scroll by pattern period" for any dithered surface. The chrome stays modest and apps are the star. | Treating the crank as the charm. It works because it is hardware; a desktop has no equivalent. |
| **Decker** (John Earnest) | github.com/JohnEarnest/Decker, v1.73, commit 9d8981c 2026-12-31, MIT [v] | Cards in decks, the HyperCard lineage. 28 1-bit patterns plus a 16-colour palette, with patterns 28–31 animated. Three built-in bitmap fonts (`body`, `menu` bold, `mono`) in a 256-glyph "DeckRoman" encoding. Default card 512×342 (classic Mac size). Built-in transitions (Slide, Wipe, BoxIn/Out) default to 30 frames = 0.5 s. The native build scales the window by an integer only: `scale = MIN(disp.x/size.x, disp.y/size.y)` (c/decker.c:3753). Touch mode, a "Fat Bits" zoom, a tool palette, and a Listener REPL. | Patterns as material instead of blur or gradients. Animated patterns as a cheap "busy" state. Integer-only scaling. Cards as the unit of recovery/history UI. Progressive authoring (view, then edit, then script). | Its fonts **cannot render Hangul** (DeckRoman is max 256 glyphs). Its 0.5 s transitions are too slow for OS chrome. The 512×342 nostalgia frame. |
| **Uxn/Varvara, Hundred Rabbits** | git.sr.ht/~rabbits/uxn (assets, e2ba339 2026-10-20), ~rabbits/uxn-utils, github.com/hundredrabbits/Themes (8ac49d6), all MIT [v] | 4-colour system palette with 12-bit colour. Tools are tiny and single-purpose (Left, Noodle, Nasu, Orca). A `.theme` is 6 bytes. The older Electron-era ecosystem uses a **9-slot SVG theme** that *is its own preview image*: you drag it onto the window to install it. | A self-previewing theme file. Role-named colour slots (f_high/f_med/f_low/f_inv, b_*). Small coherent tools sharing one palette and one font. | The uxn font folder mixes original fonts (left8, orca8, specter8, cream, diamond, sapphire…) with conversions of **Apple** (chicago12, geneva, monaco, newyork, palatino, times, venice, losangeles), Atari, BBC Micro, Acorn and MSX system fonts under one repo-level MIT licence. Don't ship them. Many 100r themes also fail contrast (§6). |
| **Teenage Engineering** OP-1 / OP-Z / EP-133 | teenage.engineering/guides/op-1 [s] | Four colour-coded encoders (blue/green/white/orange) whose colours reappear on screen, so the on-screen colour tells you which knob controls what. Each engine has its own small illustrated screen. Manuals are short, diagrammatic and dryly funny [gk]. | **Colour as a mapping, not decoration**: e.g. ember always means "this is reversible / a checkpoint", the same everywhere. Manual pages as illustrated one-screen guides. | Copying TE's grid or type look (its trade dress), and a hardware-only vocabulary. |
| **Nothing OS** | fontsinuse.com (NType 82, Ndot) [s]; community repo marks Ndot "All Rights Reserved" [s] | Dot-matrix display type, monochrome widgets, red as the single accent. | The discipline: one accent, monochrome icons, data shown as dots or segments in widgets. | The Ndot/NType fonts are proprietary. OFL look-alikes exist (DatDot [s]). A dot-matrix brand would also read as "Nothing clone". |
| **Analogue Pocket / AnalogueOS** | analogue.co/pocket; user manual v1.2 [s] | "Original Display Modes" reproduce the DMG/GBC/GBA screens, pixel grid and backlight. They are hard-coded modes, not filters, and switch with a chord (Analogue + ←/→). "Memories" are save states. | Optional "display modes" as a playful, reversible, whole-screen effect (e.g. a 1-bit or amber mode via a Hyprland screen shader). "Memories" is a friendlier name for snapshots. | GPU cost of a full-screen shader on Iris Xe; measure it before promising anything. |
| **Classic Mac OS** (Kare icons, Chicago/Geneva) | [gk]; Kid Pix's Undo Guy was reportedly borrowed from Kare's Cairo font [s] | 32×32 1-bit icons that read as objects with a face. Chicago 12 for menus, Geneva 9 for body. The Happy Mac, the bomb dialog, Sosumi/Quack alert sounds. The personality lives at the *edges* (startup, errors, empty trash). | Personality at edges and idle moments; calm working surfaces. Iconic objects rather than abstract glyphs. | Apple trade dress and the Chicago name/shape. ChicagoFLF is public domain (font name table says "Public Domain", Robin Casady) [v], but it is a vector redraw that never renders crisp (§4). |
| **Mac OS 8/9 Platinum** | Appearance Manager docs (Apple Dev CD, via discmaster) [s]; macintoshrepository "Platinum Sounds" = 68 sounds, 8.5–9.2.2 [s] | **Themes included sound sets**, with separate toggles for window and menu sounds. WindowShade roll-up came with its own sound. | A theme can carry an *optional* sound set. Per-category sound toggles (menus, windows, system events). | Sound on by default; 68 sounds is too many. |
| **BeOS / Haiku icons** | haiku-os.org/development/icon-guidelines [v]; haiku-inc.org/trademarks/haiku_icons [v] | Light from top-left, cast shadows straight to the right, verticals never slanted, a 1 px black silhouette outline at 32×32, no pure RGB colours, highlights desaturated towards pastel. Optimised for 32×32; 16×16 overlays are flat. HVIF files are a few hundred bytes. Licence: **MIT, "mention the origin … in your documentation"**. | A written rule sheet is what makes a set cohesive. Warm, toy-like objects. | Adopting the Haiku look wholesale: it is Haiku's identity. |
| **RISC OS** | [gk] | Icon bar, drag-to-save (you drag the file icon out of the Save box), three-button semantics (Select/Menu/Adjust). | Drag-to-save as a whimsical *and* efficient gesture (drag a checkpoint card to a folder to export it). | Nonstandard mouse semantics. |
| **Amiga Workbench** | [gk]; Omarchy's "Omiga Workbench" theme tagline "Four colors, and you'll like them" [v] | 1.x used 4 colours (blue/white/black/orange); 2.0 used a grey 4-colour bevel scheme. Topaz font. | Proof that a 4-colour desktop is a complete identity. | Already done by Omarchy (see Traps). |
| **Windows 3.1/95, GEOS** | [gk] | Bevels as affordance. Consistent, boring and very learnable. The 95 startup sound (Brian Eno) [gk]. | A bevel or 1 px outline as the *affordance* for "this is pressable", instead of shadows or glass. | Grey nostalgia. |
| **Palm OS, Newton, Light Phone, reMarkable** | [gk] | Palm: "Zen of Palm", counting taps, 160×160. Newton: ink as data. Light Phone / reMarkable: almost no chrome, e-ink with no animation. | Count interactions for the common paths (checkpoint, rollback, install). A "quiet" mode with no animation and monochrome. | Austerity as a brand. The owner wants warmth. |
| **Tamagotchi / Game Boy** | [gk]; DMG palette contrast computed in §6 [m] | 4 shades of one hue. A character living in the system. | A tiny companion only in idle/empty states (e.g. an ember that dims when idle and brightens during a pacman transaction). | A mascot that interrupts. Adjacent DMG shades fail contrast (1.2–2.75:1). |
| **Wii / 3DS / Switch menus** | Nintendo support page: Wii Remote "rumbles slightly" when pointing at the Wii button [s]; design analysis of Wii hover feedback [s] | Hover feedback as a tiny tick of touch plus sound. Each channel tile previews its content. Switch uses short percussive clicks and list-end bumps [gk]. | Feedback that is *tiny, consistent, skippable*: a 1–2 px nudge plus an optional ≤ 50 ms tick on hover/press in the bar. | Constant background music (Wii Shop). |
| **Kid Pix, Mario Paint** | Wikipedia + COMPUTE! May 1992 review [s] | Undo Guy ("Oh no!"), dynamite and firecracker erasers, sounds attached to brush strokes. Mario Paint's undo dog [gk]. | **Make the reversible action the delightful one**. Undo/rollback is where TorchOS's whimsy belongs, and that fits its identity. | Loud or random sounds in a daily-driver OS. |
| **HyperCard** | HyperCard User's Guide (1987, archive.org) and secondary summaries [s] | User levels 1–5: Browsing, Typing, Painting, Authoring, Scripting. Decker keeps the spirit. | "Workbench levels": the chrome reveals edit handles, theme editing and scripting only when you ask. | Hiding basic settings behind levels. |

---

## 2. Typefaces

"Hangul" = Hangul syllables in the cmap out of 11,172 **[m]**. "Native px" = em size at which one design pixel equals one px, derived from the outline grid **[m]** or from the README.

### 2a. Pixel / bitmap, Latin-only

| Font | Source, version | Licence | Hangul | Native px | Personality / use | Notes |
|---|---|---|---|---|---|---|
| Decker body/menu/mono | JohnEarnest/Decker 1.73 | MIT (repo) [v]; no separate font provenance note in repo | 0 (DeckRoman) | ~12 | Mac-ish, friendly | Internal format only; would need converting to OTB/BDF. |
| Uxn fonts (left8, orca8, specter8, cream…) | ~rabbits/uxn | MIT repo [v] | 0 | 8/12/16 | crafted, tiny | The folder also holds Apple/Atari/BBC/Acorn/MSX conversions. Cherry-pick only original faces, after asking the author. |
| Cozette | the-moonwitch/Cozette, 4808ce9 | MIT [v] | 0 (6,478 listed chars) [m] | 6×13 | dense terminal, huge symbol set | README: the vector build "doesn't look right at any size"; use `.otb`. |
| Spleen | fcambus/spleen, 90c18a9 2026-12-23 | BSD-2-Clause [v] | 0 (1,022 chars) [m] | 5×8 … 32×64 | clean console | BDF/OTB; good for tty/GRUB-sized text. |
| Terminus | Arch `extra/terminus-font` 4.49.1 | GPL-2 / OFL (Arch metadata) [s] | 0 [gk] | 6×12 … 16×32 | neutral console | Already used widely for consoles. |
| Tamzen | sunaku/tamzen-font (Tamsyn 1.11 fork) | Tamsyn licence: "free… use, copy, modify, and distribute" [v] | 0 | 5×9 … 10×20 | soft terminal | Its TTFs rendered 0.0 AA at 1×/2× [m]. |
| ProggyClean | bluescan/proggyfonts | MIT (modifications; original MIT per secondary sources) [s] | 0 | 13 | ImGui/dev tool | Utilitarian. |
| Departure Mono | rektdeckard/departure-mono, font v1.500 | **OFL 1.1** (font), MIT (site) [v] | 0 | **11** (README: "increments of 11px") [v][m] | space-mission terminal, very legible, 0/O distinct | Advance 0.636 em, so it cannot align 2:1 with Hangul [m]. |
| Monocraft | IdreesInc/Monocraft | OFL [v] | 0 | — | Minecraft look | Association with someone else's game brand. |
| Pixel Operator | notabug HarvettFox96 | CC0 1.0 per DaFont changelog [s] | 0 [gk] | 8/16 | neutral pixel sans | Verify at source before packaging. |
| Silkscreen | Google Fonts | OFL [v] | 0 | **8** (125-unit grid) [m] | tiny all-caps labels | Labels only. |
| Micro 5 / Tiny5 / Jersey 10 | Google Fonts | OFL [v] | 0 | 11 / var / ~18.67 [m] | display | Jersey's grid is not an integer number of px. |
| Geist Pixel | vercel/geist-font via Google Fonts, v1.000, added 2026-06-10 | OFL [v] | 0 | **none**: shaped "dot" elements on an ELSH axis, not on an integer grid [m] | Vercel-pixel | **Never renders crisp**: AA 0.53–0.79 at every scale [m]. Display ≥ 32 px only. |
| Pixelify Sans | Google Fonts | OFL [v] | 0 | none (off-grid outlines) [m] | soft pixel-ish | AA 0.50–0.73 at all scales [m]. A pixel *style*, not pixel output. |
| ChicagoFLF | via Omarchy `omac-os-9` | Public domain (name table) [v] | 0 | none (vector) | Mac menu | AA 0.31–0.49 at all scales [m]. |

### 2b. Pixel / bitmap with Hangul

| Font | Source, version | Licence | Hangul [m] | Native px | Personality | Risks |
|---|---|---|---|---|---|---|
| **Galmuri** 7/9/11/14, Mono 7/9/11, 11 Bold/Condensed | quiple/galmuri, dist 2.40.4 (name table 2.404) | **OFL 1.1** (© 2019–2025 Lee Minseo) [v] | 11,172 in every cut [m] (README footnotes about 2,780/4,358 subsets appear outdated) | 8/10/12/15 | Airy, Nintendo-DS-like, friendly; Latin + kana + kanji | **Provenance**: the author's own legal note says Latin-1, kana, kanji, some symbols and 2,355 Hangul syllables in Galmuri14/11/9 are *not* his creations and are DS-derived. He argues bitmap designs are uncopyrightable in the US and Korea. Bold/Condensed are fully original. Proportional 11: O/0 and l/I are nearly indistinguishable [m]. |
| **NeoDunggeunmo** / **Code** | neodgm/neodgm v1.601, webfont cbe9a3c | **OFL 1.1** with RFN [v] | 11,172 [m] | **16** | Chunky, bold, warm DOS/LED-sign nostalgia; strong Korean cultural memory | Based on the public-domain 1990s DOS font 둥근모꼴 by Kim Jungtae [v]. Code: Latin 0.5 em, Hangul 1.0 em, exact 2:1 [m]. |
| **Mulmaru** / Mono | mushsooni/mulmaru, 7b745c5 2026-01-08 | **OFL 1.1** with RFN [v] | 11,172 per README [s]; **not measured** (files only on GitHub Releases, unreachable here) | **12** | "Bold yet smooth": DunGeunMo weight at Galmuri11 size, rounded | Young project (2025). Hangul inspired by the commercial *Yoon px Arcade*, redrawn on a template [v]. |
| Fusion Pixel 8/10/12 (ko) | TakWolf/fusion-pixel-font, 2026.11.10 | OFL 1.1 [v] | 11,172 [m] | 8/10/12 | Pan-CJK patchwork | Its Korean glyphs **come from Galmuri** [v], so the same provenance applies. The author calls it a "temporary transition" font. |
| x12y12px Maru Minya Hangul / x10y12px Denki Chip Hangul | quiple (Fontsource) | OFL [s] | 11,172 / **4,365** [m] | 12 | Condensed, retro | Denki Chip has coverage holes. |
| Limgul / Umdot / Tangba / Suhgung (11–24 px) | MonadABXY | OFL [s][v README] | 11,172 [m] | 12 (… 24) | **Windows-era Korean web nostalgia** | README: shapes "taken from the bitmap glyphs of Gulim / Dotum / Batang / Gungsuh", which are commercial system fonts. Provenance risk; don't ship as default. |
| Bangulmo (+ Kiunmo, Semokkol, Oraksil, Jusaseon…) | foldedpress, 1.101 | OFL 1.1 [v] | 11,172 [m] | none (rounded "droplet" pixels on variable grids) | Playful display: each pixel a droplet | README: titles ≥ 18 pt only. Made with Claude (stated). |
| Unifont | unifoundry.com, **18.0.02 (Nov 2026)** | **GPL-2.0+ with font embedding exception, or OFL 1.1** [v] | 11,172 [m] | 16 | Neutral fallback for everything | Plain, not charming; ideal as a last-resort fallback. |
| Bit Bit | Neople | OFL [s] | **3,883** [m] | off-grid | game UI | Coverage holes. |

**Pixel-font + Hangul findings [m]** (see shots):
- Every grid-aligned font above renders **perfectly crisp (AA 0.0) at device scale 1 and 2** in Chromium. Outlines on an exact grid behave like bitmaps if the size maps to whole device pixels.
- At the native CSS size under **1.25× and 1.5×** the same fonts blur: AA 0.59–0.81 at 1.25×, 0.40–0.58 at 1.5×.
- **Mixing grids**: Departure Mono (11), Galmuri (12) and NeoDGM (16) cannot all be pixel-exact at one font size. A fallback chain across them guarantees one script blurs (see `korean-pairings_serif-mono_*`).

### 2c. Outline faces, Latin

| Font | Version [m] | Licence [v] | Hangul | Holds up at | Personality | Pairs with / notes |
|---|---|---|---|---|---|---|
| Atkinson Hyperlegible **Next** + **Mono** | 2.001 | OFL | 0 | 12 px+ | Accessibility-first, slightly quirky letterforms | Pretendard / Wanted Sans. Mono advance 0.632 em [m]. |
| Inter | 4.001 (opsz, wght) | OFL | 0 | 11 px+ | Neutral default | Pretendard (its Latin is Inter-based [gk]). Generic. |
| IBM Plex Sans / Mono (+ **Plex Sans KR** 1.001, 11,172) | 3.201 / 2.3 | OFL; Arch `extra/ttf-ibm-plex` 6.4.0 [v] | KR cut | 12 px+ | Technical-humanist, warm | One superfamily covers Latin + Hangul + Mono. |
| iA Writer Mono / Quattro | 2.000 | OFL (Plex-derived) | 0 | 14 px+ | Writerly | Quattro's wide space and period **break Hangul rhythm** in mixed lines (`korean-pairings_ui-sans_dpr1.png`) [m]. |
| Geist / Geist Mono / Geist Serif | 1.800 / 1.701 / 1.003 (GF added 2026-11-03) | OFL | 0 | 12 px+ | Crisp, "developer product" | SUIT / Wanted Sans. **Geist Serif KR** (cmg8431, v0.100, built from Geist Serif + Hahmlet + Noto Serif KR) is an unofficial composite [s]. |
| Monaspace (Neon/Argon/Xenon/Radon/Krypton) | 1.400; Arch `extra/otf-monaspace` [v] | OFL | 0 | 12 px+ | Five mono "voices"; texture healing (contextual width shifts) [gk, not measured] | Advance 0.62 em, not 2:1 with Hangul [m]. |
| Iosevka | not measured | OFL [s] | 0 | 12 px+ | Narrow, endlessly configurable | Its half-em width is what Sarasa Gothic uses for 2:1 CJK [gk]. |
| Recursive | 1.085 (MONO, CASL, wght, slnt, CRSV) | OFL | 0 | 12 px+ | **CASL axis** runs from linear to casual brush | A playful mono/sans from one file. |
| Fraunces | 1.000 (opsz, wght, **SOFT, WONK**) | OFL | 0 | 14 px+ (display) | "Old-style soft serif"; WONK gives leaning, wobbly glyphs | MaruBuri / Hahmlet. |
| Instrument Serif | 1.000 | OFL | 0 | 20 px+ | Condensed editorial | Illegible at 12 px next to Hangul [m]. |
| Space Grotesk | 2.000 | OFL | 0 | 12 px+ | Quirky grotesk | NanumSquare Neo / Orbit. |

### 2d. Outline faces, Korean

| Font | Version [m] | Licence | Hangul [m] | Personality | Notes |
|---|---|---|---|---|---|
| **Pretendard** | 1.309 | OFL [v name table] | 11,172 | Neutral modern Korean UI standard | Default-safe. |
| **SUIT** | 2.040 | OFL [s Fontsource] | 11,172 | Slightly geometric, compact | Good with Geist. |
| **Wanted Sans** | 1.003 | OFL [s] | 11,172 | Open, contemporary | Good with Geist/Inter. |
| IBM Plex Sans KR | 1.001 | OFL [v] | 11,172 | Plex warmth | See Plex. |
| Noto Sans / Serif KR | 2.004 / 2.003 | OFL [v] | 11,172 | Neutral, fallback | Arch `noto-fonts-cjk` [v]. |
| **Gowun Dodum / Batang** | 2.000 | OFL [v] | 11,172 | Soft, handmade-feeling, "crafted" | Best Korean match for a *handcrafted* tone. Batang suits body reading. |
| **MaruBuri** (Naver) | 1.000 | OFL per Sandoll listing and Naver notice [s]; name-table licence field empty [m] | 11,172 | Calm contemporary serif | Fraunces / Instrument display. |
| **Hahmlet** | 1.002 (Google Fonts build) | OFL [v] | **2,788 only** [m] | Sharp, high-contrast display serif | Coverage holes: uncommon syllables fall back. Display only. |
| NanumSquare Neo | 1.000 | OFL [s] | 11,172 | Rounded-square, friendly | Space Grotesk. |
| 42dot Sans / LINE Seed KR / Kakao Small Sans | 1.000 / 1.000 / 2.002 | OFL [s Fontsource] | 11,172 | Brand-corporate | Well made but read as Korean tech brands. |
| D2Coding / Nanum Gothic Coding | 1.4.0 / 2.000 | OFL [s]/[v] | 11,172 | Coding | **Latin 0.5 em / Hangul 1.0 em** (exact 2:1) [m]. |
| Dongle | 2.000 | OFL [v] | 11,172 | Bubbly | **Hangul body is tiny**: needs about 1.5–1.7× size-adjust next to Latin [m]. |
| Orbit | 1.000 | OFL [v] | **2,780** [m] | Retro-futurist | Holes. |
| Sandoll families | — | Commercial / subscription [gk] | — | — | Excluded. |

**Mixed Latin/Hangul findings [m]**: Pretendard, SUIT, Wanted Sans and Plex KR hold together at 12–32 px. Line-height ≈ 1.5–1.6 reads well. Latin monos with 0.6–0.636 em advance (Geist Mono, Plex Mono, Monaspace, Atkinson Mono, Departure) do not give Hangul an exact double cell: terminals force the cell, but GTK text views misalign.

---

## 3. Iconography

| Set | Source | Licence [verified?] | Style / grid | Ship in an MIT distro? |
|---|---|---|---|---|
| **pixelarticons** | halfmage/pixelarticons, c9ecc2d 2026-10-06 | **MIT** [v]; 1,036 free icons; Pro (5,497 total) is paid | 24×24, pure `<path>`, `currentColor`, no AA | Yes. Use only the free set from the repo. README: "sharpest at multiples of 24". |
| HackerNoon Pixel Icon Library | hackernoon/pixel-icon-library | Icons **CC BY 4.0**, other repo files MIT [v] | 24 px grid, PNG 12/16/24/48 | Yes, with attribution. |
| **Kenney 1-Bit Pack** | kenney.nl/assets/1-bit-pack | **CC0** [s: itch.io, OpenGameArt] | 16×16 tiles, 1,000+ objects/characters | Yes, no obligations. A source of whimsical objects (torches, keys, chests, tools). |
| **Haiku icons** (HVIF) | haiku repo `data/artwork/icons` | **MIT**; "mention the origin … in your documentation" [v] | Vector, isometric-ish, top-left light | Yes, with a credit line. |
| **Colloid** icon theme | vinceliuice/Colloid-icon-theme | **GPL-3.0** [v] | Modern rounded, full XDG theme | Yes as a separate package, but modified copies must stay GPL-3.0. Don't merge it into a single "Torch icons" blend with other licences. |
| **MingCute** | mingcute-design/mingcute-icons and Richard9394/MingCute | **Apache-2.0** [v both] | 24 px rounded line/fill | Yes; ship LICENSE (and NOTICE if present). |
| **Solar** | 480-Design/Solar-Icon-Set, 4401716 2025-06-23 | **No LICENSE in repo; README states none** [v]. Iconify metadata: CC BY 4.0, author 480 Design, pointing to the Figma Community file [v]. Figma: free Community files are "published under CC BY 4.0" by default [s help.figma.com] | 24 px, six styles, 100 % corner smoothing | Probably yes, with attribution, on the Figma-default basis. Record that reasoning. It is the weakest provenance of the three. |
| Phosphor / Tabler / Lucide | repos | MIT / MIT / ISC [v] | 24 px line | Yes. Long-tail fallback. |
| Chicago95 | grassmunk/Chicago95 | not verified | Win95 | Trade-dress pastiche; skip. |

---

## 4. Pixel art vs outline at fractional scale: evidence

**Protocol.** `wp_fractional_scale_v1` sends the scale as **n/120**, so 1.25 = 150/120 and 1.5 = 180/120 exactly. Clients render a buffer of surface × scale, keep `wl_surface` buffer scale at 1, and use `wp_viewporter` [v wayland.app]. Supported by Hyprland 0.57.2, Sway 1.11, KWin 6.7, Mutter 51, niri and others [v].

**Hyprland** (hyprland-wiki 8ba6949, 2026-12-26) [v]: "A valid scale must divide your resolution cleanly (without decimals)", otherwise you get an "Invalid scale" warning. Xwayland "physically cannot scale by fractional amounts"; `xwayland.force_zero_scaling = true` removes the blur but leaves those apps unscaled. For the Gram panels [m]:

| Panel | ppi | Valid scales (exact n/120, integer logical size) |
|---|---|---|
| 14″ 1920×1200 | 161.7 | 1, 1.0667, 1.2, **1.25**, 1.333, **1.5**, 1.6, 1.667, 1.875, **2** |
| 16″ 2560×1600 | 188.7 | 1, 1.0667, **1.25**, 1.333, 1.6, 1.667, **2** (**1.5 is invalid**: 1706.67 px wide) |

**GTK 4.** GTK 4.14's new renderers handle fractional scales in device pixels, where the old renderer "handles 125% by rendering at 200% and relying on the compositor to scale things down". Font antialiasing is always greyscale. With hinting, glyphs snap to integer device pixels in y only; otherwise subpixel positioning is used. `gtk-hint-font-metrics` rounds in *application* pixels, which is wrong for fractional scales [v blog.gtk.org 2024-03-07]. **Qt 6.5+** uses `wp_fractional_scale_v1` per window, but bug reports say QScreen still reports integer scale [s].

**Measured in Chromium [m]** (`shots/galmuri11-fractional-scale-zoom.png`, `pixelfonts-hangul_*`, `align-test_*`, `pixelarticons-fractional-scale-zoom.png`):

| Case | AA ratio |
|---|---|
| Galmuri11 at 12 css px, scale 1 / 2 | 0.0 / 0.0 |
| Galmuri11 at 12 css px, scale 1.25 / 1.5 | 0.79 / 0.56 |
| Galmuri11 sized to 24 *device* px: 16 css at 1.5 | **0.0** |
| Same at 1.25 (19.2 css) in normal flow | 0.48 (line boxes land on fractional device px) |
| Same at 1.25, absolutely positioned on device-px boundaries | 0.0–0.28 |
| pixelarticons 24 css at 1.25 / 1.5 | 0.46 / 0.12 |
| pixelarticons 24 css at 1.25 with `shape-rendering: crispEdges` | 0.0, but **uneven stroke widths** (1 vs 2 device px) |
| pixelarticons 32 css (48 device px) at 1.5 | 0.0 |
| Geist Pixel / Pixelify Sans / ChicagoFLF | never below 0.31 at any scale |

**What real projects do**: Decker scales by integers only (source [v]). Cozette ships hi-DPI 2× bitmaps and tells you not to use its vector build [v]. Departure Mono, Galmuri, Limgul and Mulmaru all say to use the native size or integer multiples [v].

**Rules that follow for TorchOS:**
1. The pixel layer (bar, menus, OSD, lock screen, installer chrome, pixel icons) must be laid out in **device pixels**. Size = design px × k, with k an integer number of *device* px per design px, and integer device-px line boxes and origins.
2. **Prefer 1.5× on 1920×1200 and 2× on 2560×1600**: both give exactly 2 or 3 device px per design px with good logical sizes (1280×800 logical). At 1.25×, a 12 px pixel font is either 0.8× (1 device px per design px) or 1.6× (2 device px per design px) of its nominal size. There is no crisp middle.
3. Body text in apps (GTK/Qt/browser) stays in **outline fonts**. Toolkits lay out in logical px, and a user's text-scaling factor (e.g. 1.15) would break any pixel grid anyway.
4. Never use `crispEdges` / nearest-neighbour as the fractional-scale fix. It trades blur for uneven pixels.
5. A compositor-level "render the pixel layer at 2× then downsample" approach reintroduces blur. It is only acceptable for non-text art.

---

## 5. Motion and sound as personality

**Examples**
- **Decker** [v]: transitions are small Lil functions with `tween` from 0 to 1 that must finish within a quota. The default is 30 frames (0.5 s), and animated patterns (28–31) cycle. Cheap and characterful, but too slow for chrome.
- **Playdate** [v]: 30 fps default, 20 fps acceptable for chunky animation. Lower the refresh rate to save battery when nothing moves. Chained launcher→game transition animations are encouraged.
- **Omarchy shell** (Quickshell, 088484a 2027-01-01) [v]: `Style.duration(ms)` returns **0** when Hyprland's `animations:enabled` is false, so every shell animation collapses at once. There is a single ease-out curve `[0.23, 1.0, 0.32, 1.0]` ("starts at once and settles without a bounce"). Themes may ship `startup.ogg` of about 2 s; **it is off by default** and plays at 25 % volume for at most 2.5 s [v].
- **Mac OS 8** sound sets; Wii hover rumble; Kid Pix sounds attached to tools (§1).
- macOS genie and Dock bounce [gk]: memorable but a vestibular trigger, and the bounce is attention-stealing.

**Accessibility rules [v W3C]**
- WCAG 2.3.3 (AAA): "Motion animation triggered by interaction can be disabled" unless essential. **"Motion animation does not include changes of color, blurring, or opacity"**, so under reduced motion replace slides and zooms with crossfades or instant swaps. Vestibular reactions include "dizziness, nausea and headaches".
- WCAG 2.2.2 (A): anything moving automatically for more than 5 s alongside other content must be pausable. This covers animated patterns and ambient embers.
- WCAG 2.3.1 (A): no more than 3 flashes per second. Playdate shows that scrolling a dither by 1 px *creates* flashing [v].
- WCAG 1.4.2 (A): audio playing automatically for more than 3 s needs pause or volume control. Keep the startup sound under 3 s *and* off by default.
- **Reduced-motion signal**: xdg-desktop-portal 1.21 (Jan 2026) added a `reduced-motion` key under `org.freedesktop.appearance` [s Phoronix/LWN; exact type not verified]. GNOME's control-center MR replaces "enable animations" with "reduced motion" [s]. Drive portal, GTK (`gtk-enable-animations`), Hyprland (`animations:enabled`), the Quickshell shell and Firefox/Chromium `prefers-reduced-motion` from **one** TorchOS setting.
- **Sound plumbing**: GTK 4 has `gtk-enable-event-sounds` (default TRUE) but "GTK itself does not support event sounds": a libcanberra module is needed, and libcanberra/GSound are effectively unmaintained [s docs.gtk.org, GNOME Discourse]. TorchOS sounds should be played by the shell (pw-play, as Omarchy does), not by the toolkit.

**Motion budget proposal (to verify on Iris Xe)**: chrome transitions ≤ 150 ms, stepped at 2–4 frames for pixel elements (like sprite animation, no easing blur), no parallax, no scale-from-zero. Reduced motion means crossfade ≤ 100 ms or instant.

---

## 6. Palettes and theme mechanics

**Theme formats**
- **Varvara `.theme`** [v wiki.xxiivv.com/site/theme.html]: 6 bytes = three big-endian shorts (R, G, B). Each short holds one nibble per colour, giving 4 colours at 12-bit depth. The example `0a6f 05cf 0caf` gives #000, #a5c, #6ca, #fff (my derivation from the page's table). Apps read it with `@load-theme`; there is no live reload.
- **Hundred Rabbits SVG themes** [v]: 9 slots (`background`, `f_high`, `f_med`, `f_low`, `f_inv`, `b_high`, `b_med`, `b_low`, `b_inv`). Rule: "each foreground color should be readable on every background color" except the inv pair. The file is a 96×64 swatch image and is installed by dragging it onto the app.
- **Omarchy** (088484a) [v]: `themes/<name>/` holds `colors.toml` *or* a `theme.toml`, which is unpacked into colors, Hyprland gaps and rounding, titlebar SVGs, bar and desktop icon layout, plus `fonts/` (with LICENSE), `cursors/*.svg.tpl`, `icons/`, `splash/`, `screensaver/`, `startup.ogg` and `preview.png`. Per-app configs are generated from `default/themed/*.tpl`. User overrides live in `~/.config/omarchy/themes/<name>/`, and themes installed from git are filtered.

**Contrast (WCAG 2.x relative luminance, computed) [m]**

| Palette / pair | Ratio | Verdict |
|---|---|---|
| Brand `#ff4500` on white / on black / on `#2b0a00` | 3.44 / 6.10 / 5.33 | UI-only / AA / AA |
| Brand `#ff6a00` on white / on `#2b0a00` | 2.87 / 6.38 | fail / AA |
| `#ff4500` vs `#ff6a00` | 1.20 | indistinguishable as a pair |
| Darkest same-hue ember that reaches 4.5:1 on white | `#db3b00` | — |
| Varvara example: B `#a5c` on white; C `#6ca` on white | 4.30; 1.95 | UI-only; fail |
| Game Boy DMG adjacent shades | 1.20–2.75 | fail; only dark on light pairs pass (5.0–6.0) |
| Decker 16: of 16 colours, readable as text (≥ 4.5) on white | 8 | orange/pink/blue/green/mid-grey sit at 2.95–3.68 |
| PICO-8: colours ≥ 4.5 on `#000` / on `#fff1e8` | 11 / 5 | — |
| Catppuccin Mocha text / overlay0 (comments) | 11.34 / 3.36 | — |
| Catppuccin Latte overlay0 | 2.30 | fail |
| Gruvbox dark fg / gray | 10.75 / 4.02 | — |
| Solarized dark base0 / base01 | 4.75 / 2.79 | — |
| Solarized light base00 on base3 | 4.13 | fail for body text |
| Nord comment `#4c566a` on `#2e3440` | 1.69 | fail |
| **Hundred Rabbits themes (41)** | f_med ≥ 4.5 in 26; f_low ≥ 3 in 18; f_low ≥ 4.5 in only 10 | whimsy often costs contrast |

**Candidate TorchOS palettes (computed, `shots/palette-candidates-contrast.png`)**. Each defines *which pairs are allowed* instead of requiring every pair to pass:
- **Ember-4 light**: paper `#f3ede2`, ink `#1b1512`, ember `#b83a0b`, ash `#857a70`. Ink/paper 15.5 (AAA), ember/paper 4.94 (AA text), ash/paper 3.59 (UI and disabled only).
- **Ember-4 dark**: char `#1c120d`, bone `#efe6d8`, ember `#ff6a1a`, ash `#8c7b6c`. Bone 14.87, ember 6.42, ash 4.52: all three pass AA as text.
- **1-bit + ember** (Decker-like): black/white at 21:1. `#ff4500` only on black (6.10) or as non-text on white (3.44).
- Amber phosphor and a cool "night ink" variant were also computed (`scripts/palettes.py`).

---

## Candidate type systems for TorchOS

Each row gives UI text / display / mono, with Hangul for each role. Sizes are *device-px-exact* for pixel faces.

| # | Name | UI text | Display | Mono | Licences | Personality | Risks |
|---|---|---|---|---|---|---|---|
| **A** | **Ember Pixel** (pixel chrome, outline body) | Chrome: **Galmuri11** (Latin + Hangul in one face) at 24 device px. App body: **Pretendard** | **NeoDunggeunmo** at 32/48 device px (both scripts) | **NeoDunggeunmo Code** in chrome/tty; **D2Coding** for dense code (both 2:1) | All OFL 1.1 | Handmade, game-console warm, Korean-native | Galmuri provenance note (DS-derived subset). Pixel sizes only at integer device multiples. 1.25× is bad. Two pixel grids (12 and 16) must never share a line. |
| **B** | **DOS Warmth** (one pixel family) | Chrome: **NeoDunggeunmo** (16 grid). Body: **IBM Plex Sans + Plex Sans KR** | NeoDunggeunmo at 2×/3× | NeoDunggeunmo Code / IBM Plex Mono + D2Coding | OFL; Plex in Arch `extra` | Bold, nostalgic, confident; strongest Korean identity | 16 px grid gives large chrome (32 device px at 2×). Latin is a bit blunt for long labels. |
| **C** | **Hyperlegible Workshop** (accessibility-led, whimsy in display only) | **Atkinson Hyperlegible Next + Wanted Sans** (or Pretendard) | **Fraunces** (SOFT/WONK axes for whimsy) + **Gowun Batang** (crafted Korean serif) | **Atkinson Hyperlegible Mono + D2Coding** | All OFL | Readable first, playful headings; no pixel risk | Hangul needs a size-adjust check against Atkinson. Whimsy depends on display type and motion, not chrome. |
| **D** | **Geist, revised** (the previous pass, kept honest) | **Geist + SUIT** | **Geist Serif + MaruBuri** (Geist Serif KR v0.100 is unofficial, watch it) | **Geist Mono + D2Coding** | OFL; MaruBuri per Naver notice | Precise, contemporary | Reads as a "Vercel/dev-tool" look, the generic aesthetic the owner dislikes. Geist Pixel is *not* crisp; use it at ≥ 32 px only. |
| **E** | **Plex Workbench** (one superfamily) | **IBM Plex Sans + Plex Sans KR** | Plex Sans Condensed / bold caps; pixel accents in **Departure Mono at 22/33 device px** (Latin-only labels) | **IBM Plex Mono + D2Coding** | OFL | Engineer's notebook, quietly friendly | Less whimsical. Departure (11 grid) must not share a line with Hangul pixel faces. |
| **F** | **Toybox** (most playful, prototype only) | **Recursive** (CASL = 1) + **Gowun Dodum** | **Bangulmo** (droplet pixels, Hangul+Latin) at ≥ 24 px | Recursive MONO + D2Coding | OFL | Cartoonish, soft | Casual Latin in dense settings pages tires the eye. Bangulmo is display-only. |

My recommendation to prototype first: **A vs C**, the two poles. They answer the owner's real question: do pixels belong in the chrome, or only in moments?

## Candidate icon approaches

1. **Pixel-native set.** **pixelarticons** (MIT) for controls, plus a **TorchOS-drawn** 16/32 px 1-bit/2-bit object set (checkpoint, rollback, workshop, ember), plus **Kenney 1-Bit** (CC0) for whimsical objects and empty states. Licences: MIT + CC0 + own. Render 24-grid icons at 48 device px (1.5× → 32 css; 2× → 24 css). Risk: app icons from third parties stay full-colour; frame them on a 1-bit "plate" so they sit in the system.
2. **Haiku-lineage objects + plain controls.** Haiku HVIF icons (MIT, credit origin) as a style reference and a partial source for objects, plus MingCute (Apache-2.0) or Tabler (MIT) for controls. Warm 3D toys. Risk: Haiku's identity, and gaps in app coverage.
3. **Previous pass (Colloid + MingCute + Solar).** GPL-3.0 + Apache-2.0 + CC BY 4.0 (Figma default). Full XDG coverage immediately. Risk: the generic rounded modern look the owner dislikes, three attribution regimes, and Solar's missing repo licence.
4. **Kare method, from scratch.** Draw ~40 TorchOS icons at 32×32 1-bit with a 16×16 small variant. Use Lucide (ISC) as the long-tail fallback, recoloured to one ink. Licences: own + ISC. Highest charm, highest effort; needs a written rule sheet like Haiku's.

## Top 12 concrete visual / motion / sound ideas (ranked)

1. **Device-pixel "pixel layer" plus scale policy.** The chrome renders pixel type and icons at exact device multiples, and the installer picks 1.5× on 1920×1200 and 2× on 2560×1600 (both valid in Hyprland). This is the precondition for any pixel identity (§4 evidence).
2. **Reversibility is where the delight lives** (the Kid Pix lesson). Checkpoint = a shutter "tick" and a card dropping into a deck. Rollback = the same card flipping back, with the checkpoint chime *played backwards*. Everywhere else stays quiet.
3. **Checkpoints as cards** (Decker/HyperCard). The recovery UI is a deck: each card has the date, a one-line caption and a tiny 1-bit glyph of what changed (package, config, kernel). Cards can be dragged out to export, as in RISC OS drag-to-save.
4. **Patterns instead of glass.** Panels, selections and disabled states use Decker-style 1-bit patterns and 1 px outlines or bevels. Busy = a slowly marching pattern (≤ 2 steps/s, period-aligned so it never flashes), static under reduced motion. This is cheap on Iris Xe: no blur passes.
5. **A 4-colour role palette with enforced pairs** (Ember-4 light/dark): ink/bg ≥ 7, ember/bg ≥ 4.5, ash/bg ≥ 3 for UI only. A validator rejects themes that break the pairs, fixing what 100r's themes show goes wrong.
6. **A self-previewing theme "cartridge".** One file or folder holds palette, fonts with licences, cursor, pattern set, optional sound set and `preview.png`. The file doubles as its own swatch (100r idea). Installing = dropping it on the desktop; it is reversible like everything else.
7. **Colour as mapping** (the TE lesson). Ember is reserved for "reversible / checkpoint" meaning, never for decoration. Used that way, users learn it in a day.
8. **Hangul-native chrome.** The pixel face has Hangul built in (Galmuri/NeoDGM), so Korean never falls back to a mismatched outline font inside the bar or menus. Korean copy uses 해요체 with the same short tone.
9. **Stepped motion.** Pixel elements animate in 2–4 discrete frames within ≤ 150 ms (sprite-like). Outline UI uses one ease-out curve. A single reduced-motion switch turns everything into ≤ 100 ms crossfades (allowed by WCAG 2.3.3).
10. **An optional sound set, off by default** (Mac OS 8). ≤ 50 ms ticks in one pentatonic key, per-category toggles (menus / windows / system), and a startup sound < 3 s (WCAG 1.4.2). Played by the shell via PipeWire, not by the toolkit.
11. **An ambient ember companion.** A 16×16 ember in the bar glows during package transactions, pulses once on checkpoint, and dims when idle. It is the only "character", it never speaks in errors, and it pauses after 5 s (WCAG 2.2.2).
12. **Display modes as a toy** (Analogue Pocket). Optional whole-screen 1-bit / amber / e-ink shader modes toggled by a chord. Ship only if Iris Xe frame-time and battery measurements show a negligible cost.

## Traps

- **Retro pastiche is not an identity, and Omarchy already ships it.** As of 2027-01-01, Omarchy has "Vintage Machines" themes (Omac OS 9, Omarchy 95, Omiga Workbench, Omadore 64, Omac OS X) with fonts, cursors, titlebars, desktop icons, startup sounds and jokey copy ("Bombs today: 0", "Eject?") [v; `shots/omarchy-*`]. TorchOS forks Omarchy's architecture, so it gets these almost for free. It needs a *reason* (reversibility, cards, workshop), not another skin.
- **Fake pixel fonts**: Geist Pixel, Pixelify Sans, ChicagoFLF and Cozette's vector build are never crisp [m]. They are display faces only.
- **Fractional scale**: 1.25× blurs every pixel asset at nominal size. 1.5× is *invalid* on 2560×1600 in Hyprland. XWayland apps blur at any fractional scale.
- **Mixed pixel grids** (11/12/16) in one fallback chain: one script always blurs.
- **Provenance**: Galmuri (and Fusion Pixel's Hangul) contains a DS-derived subset by the author's own statement. Limgul/Umdot/Tangba/Suhgung are traced from commercial Korean bitmaps. The uxn font folder contains Apple/Atari/BBC/MSX conversions. Nothing's Ndot is all-rights-reserved. Monocraft carries the Minecraft association. Get an owner decision on Galmuri before making it the default; NeoDunggeunmo (public-domain origin) is the cleaner default.
- **Coverage holes**: Hahmlet (Google Fonts build) 2,788, Orbit 2,780, Bit Bit 3,883, Denki Chip 4,365 syllables. Names and user text will hit missing syllables.
- **Latin/Hangul metric mismatches**: Dongle's tiny Hangul, Instrument Serif's small size at 12 px, iA Quattro's wide spacing, and 0.6 em Latin monos vs 1.0 em Hangul.
- **Low-contrast whimsy**: `#ff4500` on white (3.44) and `#ff6a00` on white (2.87) fail as text. DMG-style adjacent shades fail. 15 of 41 Hundred Rabbits themes fail 4.5:1 for `f_med`.
- **Flashing dithers**: a 1 px-scrolled checkerboard flashes (Playdate). Animated patterns must be period-aligned and pausable.
- **Sound by default**: keep every sound off until enabled. GTK 4 event sounds depend on an unmaintained libcanberra path.
- **Icon licence soup**: mixing GPL-3 (Colloid), Apache-2 (MingCute) and CC BY (Solar, HackerNoon) into one theme creates attribution and derivative-work obligations. Solar has no repo licence (it relies on Figma's CC BY default). pixelarticons Pro icons are paid, so use only the repo's free set.
- **Decker fonts cannot do Hangul**, and Decker's 0.5 s default transitions are storytelling speed, not OS speed.

## Screenshots and specimens saved (`<session scratch>/research/shots/`)

- `pixelfonts-hangul_native_dpr1.png`, `…_dpr1p25.png`, `…_dpr1p5.png`, `…_dpr2.png`: 17 pixel fonts (11 with Hangul) at native CSS size under each device scale.
- `pixelfonts-hangul_snap_dpr1p25.png`, `…_snap_dpr1p5.png`: the same fonts sized to integer device pixels.
- `pixelfonts-aa-ratio.json`: AA ratio per font × scale.
- `galmuri11-fractional-scale-zoom.png`: Galmuri11 Hangul + Latin in device pixels, 4× zoom, at 1 / 1.25 / 1.5 / 2 and snapped sizes. The clearest single piece of evidence.
- `align-test_dpr*.png`, `align-test-aa-ratio.json`: device-aligned vs offset placement, Latin pixel fonts and "fake pixel" fonts.
- `pixelarticons-fractional-scale-zoom.png`: 24-grid icons at each scale, with and without `crispEdges`.
- `korean-pairings_ui-sans_dpr1.png` / `…_dpr1p5.png`: 11 Latin + Hangul sans pairings at 12/14/16/24/32 px.
- `korean-pairings_serif-mono_dpr1.png` / `…_dpr1p5.png`: 12 serif, display and mono pairings, including the pixel-mono grid mismatch.
- `palette-candidates-contrast.png`: candidate TorchOS palettes plus Varvara/DMG with computed ratios, set in Galmuri11 at 2×.
- `omarchy-omac-os-9-theme-preview.png`, `omarchy-omiga-workbench-theme-preview.png`: Omarchy's retro themes (MIT repo images), kept as the "already done" reference.

Scripts (re-runnable): `research/scripts/{coverage.py, pixgrid.py, pixel_specimen.py, align_test.py, crop_compare.py, icon_test.py, ko_specimen.py, contrast.py, palettes.py, swatches.py}`.
