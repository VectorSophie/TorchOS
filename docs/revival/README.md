# TorchOS revival: investigation (2027-01)

The first stage after the hiatus: what is true today, what is left to finish, what TorchOS could become, and what
needs your decision before the next implementation campaign. Nothing here changes code or locks a direction.

| # | Document | In one line |
|---|---|---|
| 1 | [Status](01-status.md) | Your summary checks out. A clean build from master works only with a workaround; PR #6 needs four fixes before merge |
| 2 | [Technical plan](02-technical-plan.md) | T0 baseline and CI → T1 finish recovery (R-B, R-C, R-E, PR #6) → T2 release 0.3 → T3 the LG Gram |
| 3 | [Reference survey](03-reference-survey.md) | ~100 references; the open spot is a desktop that remembers how *you* made it yours |
| 4 | [Product visions](04-product-visions.md) | Six visions, one combination proposed for reaction |
| 5 | [Creative directions](05-creative-directions.md) | Five directions drawn as the same evening ([mockups](mockups/)) |
| 6 | [Features](06-features.md) | A feature hierarchy and original ideas, marked by vision |
| 7 | [Performance](07-performance.md) | Measured footprint and build time; methods and proposed targets; nothing measured on the Gram yet |

The research notes behind 3 and 7 are in [`docs/research/2027-01/`](../research/2027-01/), together with the
independent PR #6 review.

## What was verified this session, and how

Verified in a cloud container (4 CPUs, Docker, **no KVM**) on `master` at `289a13e`:
- Rust tests, and clippy (one new lint on the current toolchain).
- Python unit tests, the container scenarios (26/26) and the release-integrity scenario (44/44).
- Hyprland 0.57.2 config validation and manifest resolution.
- A from-scratch package build, test-key signing and a dev ISO build. The build only passed once AUR signature
  checks were skipped for one package (release blocker 1 in [01](01-status.md#5-release-blockers)).
- The resulting ISO was booted in **software emulation**, not KVM:
  - Outcome: the system reached `running` with no failed units, and Hyprland, Waybar, mako and the installer
    started in the live session.
  - The installer's window stayed black under emulation. Earlier KVM runs rendered it, so this needs a recheck.
  - Timings and memory under emulation mean nothing.
  - No polkit agent was running, as predicted from the config.

Not verified here: anything needing KVM (the install, rollback and fault-injection VM suites), and anything on real
hardware.

## Decisions to discuss

Most important first. Each has my recommendation; none is made.

### Product

- **D1. Who is TorchOS for, first?**
  - Recommendation: you, a developer and researcher working in Korean and English on an ordinary Intel laptop,
    and people like you.
  - Not "everyone": the references that feel like a place all started as one person's computer
    ([04](04-product-visions.md)).
- **D2. The central objective.**
  - Proposed: *"the computer remembers how you made it yours"*: every change recorded, reversible and
    carryable, in readable words.
  - The Workshop's "try anything" is the everyday mechanism. Two research notes arrived at this independently.
  - The alternative bet is the Toybox as the spine.
- **D3. Which creative directions to develop further?**
  - Recommendation: one pixel direction (Cinder or Four Colors) against one outline direction (Almanac or
    Workbench).
  - Draw the greeter, first boot, installer and recovery for both before choosing.
  - Drop Instrument except its faceplate notification and save-point sequencer.
- **D7. Pixel type in the chrome, or only in "moments"?**
  - If pixels: a scale policy (1.5× on a 1920×1200 Gram, 2× on 2560×1600) and a device-pixel layout for the chrome.
  - Also a font: NeoDunggeunmo (public-domain origin) rather than Galmuri, whose author notes a subset derives from
    the Nintendo DS font.
- **D8. Ship Decker?**
  - Recommendation: as an optional English-only extra at most. It can't show Korean and isn't screen-reader
    accessible.
  - The Decker *ideas* (visible state, "edit this", a Listener-like inspector) belong in TorchOS's own tools.
- **D16. Interface language.**
  - English-first with complete Korean, or bilingual from the start?
  - This affects copy, fonts and test strings now.

### Shell and system

- **D5. Shell toolkit.**
  - Recommendation: keep Waybar + a fast launcher + mako as the measured floor.
  - Prototype the chosen direction's bar and launcher in a branch (Quickshell is quickest to sketch in).
  - Measure both on the Gram before committing.
  - Don't write a custom renderer: every one surveyed dropped accessibility and input methods.
- **D6. Compositor.**
  - Recommendation: stay on Hyprland 0.57, and try its built-in scrolling layout as the laptop default.
  - Niri remains the fallback if Hyprland's config churn continues.
- **D9. Default footprint.** The default install is 4.6 GiB, heavier than GNOME or Plasma on disk. Candidates, each
  with a measurement before and after:
  - the 232 MiB nerd-font package;
  - two kernels;
  - ~430 MB of fallback initramfs;
  - NVIDIA firmware on an Intel target;
  - the 5 s visible GRUB menu.

### Engineering process

- **D10. PR #6.** Apply findings 1–4 from the independent review on the same branch, re-run the VM suite with a
  recorded binary hash, then merge. *Needs your KVM machine.*
- **D11. Branch cleanup.** Delete the five merged branches and `v2-reboot`? They are only refs; history stays in
  master.
- **D12. CI.**
  - Add GitHub Actions for everything that runs without KVM (T0.2).
  - Probe whether runners expose `/dev/kvm` for nightly VM tests.
- **D13. Commit attribution.**
  - The commit convention from your other projects (an `Assisted-by:` trailer, no session links) has not been adopted in TorchOS.
  - 56 of TorchOS's 65 non-merge commits would fail its checker.
  - Adopt it from now on, or keep the current trailers?
- **D14. When to do plan-bound authorization** (polkit for the *confirmation*). Recommendation: design it before
  any GUI or agent calls `torchd` without a person at a terminal, not before.

### Hardware and measurement

- **D4. Where to install on the Gram:** the internal disk, or an external SSD first to keep the current OS?
- **D15. Measurement conditions.**
  - Install GNOME, Plasma, Sway and Niri as comparison sessions (in a snapshot, rolled back afterwards)?
  - Turn off Secure Boot once for Intel's S0ix test?
  - Which exact Gram model and battery, and is Windows still on it for a same-machine baseline?

## What happens next

On your answers to D1–D3 and D10–D13, the first campaign is [02](02-technical-plan.md) T0 and T1. It needs your KVM
machine for T1 and your signing key for T2. The experience work starts only after D2, D3, D5 and D7 are settled.
