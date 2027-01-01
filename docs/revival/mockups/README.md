# Creative-direction mockups

Static HTML/CSS drawings of the five directions in [`../05-creative-directions.md`](../05-creative-directions.md).
They are drawings, not code for TorchOS. Throw them away once a direction is chosen.

| File | Direction |
|---|---|
| `a-cinder.*` | Cinder: one-bit, one ember |
| `b-workbench.*` | Workbench: pegboard and label tape |
| `c-almanac.*` | Almanac: a field notebook |
| `d-fourcolor.*` | Four Colors: text is the interface |
| `e-instrument.*` | Instrument: a device faceplate |

The PNGs are 1280×800 logical px rendered at 2×. To re-render, put the fonts below in a `fonts/` folder next to
the HTML, then run:

```bash
NODE_PATH=$(npm root -g) node render.js 2 "$PWD"/a-cinder.html
```

This needs Playwright and Chromium. A scale of `1` writes `*@1x.png`.

The fonts are not committed, to keep the repository small. All of them are SIL OFL 1.1:

| Font | Used in | Project |
|---|---|---|
| Galmuri11, Galmuri11 Bold, GalmuriMono11 | Cinder, Four Colors | Galmuri (quiple). Part of its glyph set derives from the Nintendo DS font, by its author's own note; see 05 |
| Departure Mono | Workbench | Departure Mono (Helena Zhang) |
| Pretendard | Workbench, Instrument | Pretendard (orioncactus) |
| IBM Plex Sans KR, IBM Plex Mono | Workbench, Almanac | IBM Plex |
| Gowun Batang | Almanac | Gowun Batang (Google Fonts) |
| Geist, Geist Mono, Geist Pixel | Instrument | Geist (Vercel) |

Without the fonts the pages still open, but in fallback fonts.
