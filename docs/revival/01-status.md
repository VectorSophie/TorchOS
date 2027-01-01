# 1. Repository and technical status (2027-01-01)

Checked in a fresh cloud session against `origin/master` at `289a13e` (2026-11-09). Nothing here was taken from
the handoff without a check, except where marked *(from docs, not re-run)*.

## Your summary, checked

| Claim | Status |
|---|---|
| Installable Arch-based distribution: Hyprland, Btrfs, Snapper, GRUB, Calamares | **True**, VM only. Verified in QEMU/OVMF in 2026-09 and 2026-11 *(from docs, not re-run: no KVM here)* |
| Rust `torch` CLI and `torchd` broker | **True.** ~3,200 lines of Rust (`torch` 1,100, `torchd` 1,950, `torch-welcome` 190) |
| Package install, snapshots, rollback, optional CachyOS kernel | **True** in the VM. Flatpak install, Wine (`.exe`) and `.rpm` paths were never exercised |
| PRs #1–#5 merged | **True.** #1, #2 on 2026-11-06; #3 on 2026-11-08; #4, #5 on 2026-11-09 |
| PR #6 (R-D, safe GRUB config) awaiting independent review | **True.** Open, mergeable against current master, zero reviews or comments. An independent review was run this session: [section 4](#4-pr-6-independent-review) |
| R-A done; R-B, R-C, R-E outstanding | **True.** No branches or commits exist for R-B, R-C or R-E |
| R-D: 67/67 targeted VM tests | Claimed in the PR and its evidence file; not re-runnable here (no KVM) |
| Production release and hardware verification outstanding | **True.** No production-key build since 2026-09-28; nothing has run on real hardware |

Nothing was lost or left uncommitted. The working tree was clean; there are no stashes. Last activity was
2026-11-09, so the hiatus is about seven weeks.

## Branches

| Branch | State |
|---|---|
| `master` | `289a13e`, PRs #1–#5 merged |
| `feat/recovery-integrity-rd` | PR #6, one commit `08ca20b` on top of master |
| `feat/torchos-install-correctness`, `fix/torchos-hyprland-lua`, `fix/torchos-release-integrity`, `feat/recovery-integrity-ra`, `docs/recovery-integrity-design` | merged; safe to delete |
| `v2-reboot` | 2026-08-24, superseded by master |
| `claude/eager-cerf-t4hhvp` | this session's branch |

## 2. Build and test baseline (re-run this session)

Environment: Ubuntu 24.04 cloud container, 4 CPUs, 15 GiB, Docker, **no KVM**. Rust 1.100.1.

| Check | Result |
|---|---|
| `cargo test -p torch -p torchd` | **pass**: 10 + 36 tests |
| `cargo test -p torchd --features fault-injection` | **pass**: 36 |
| `cargo clippy -p torch -p torchd --all-targets -D warnings` | **fails on Rust 1.100**: one new lint (`cloned_ref_to_slice_refs`) in a test, `torch/src/commands/doctor.rs:245`. Not a bug; toolchain drift, because the repo pins no toolchain |
| `bash -n` on all scripts; `shellcheck -S warning` on the gated scripts | pass |
| Python unit tests (`image/tests/test_*.py`) | pass, 36 |
| `image/tests/run.sh` container scenarios | **26/26 pass** |
| Hyprland `--verify-config` on the shipped Lua config | pass on Hyprland **0.57.2-6** (installed and live) |
| Release-integrity scenario (publish gate, release-ISO check) | **44/44 pass** |
| `scripts/check-manifests.sh` | pass: every manifest entry resolves in today's Arch repos |
| Package build → test-key signing → dev ISO, from an empty package cache | **passes only with a workaround.** The AUR `wlogout` build fails: its PGP key is on no public keyserver (release blocker 1, §5). With signature checks skipped for AUR sources (checksums still verified): packages 402 s, signing 1 s, ISO 235 s; ISO 3.0 GiB |
| Boot of that dev ISO (UEFI, **software emulation**, no KVM) | system `running`, no failed units; Hyprland (software rendering), Waybar, mako, the welcome app and Calamares start in the live session. Calamares maps full-screen but its contents stayed black for the few minutes observed; earlier KVM runs rendered it, so recheck on KVM before calling this a defect. No polkit agent is running (§5, blocker 4). Times and memory under emulation are not meaningful |

Two things the run exposed, neither a repository defect:

- **`image/tests/run.sh` exits 1 without saying which stage failed** when the container can't reach the Arch mirrors
  (here: this sandbox's TLS proxy). It printed `cannot install hyprland` and carried on. And when shellcheck is
  missing it prints "skipped" and still passes. Both should be fatal and named in CI.
- **The waybar pin is obsolete.** Arch `[extra]` now ships `waybar 0.16.0-3`. `packages/arch-pinned.txt` says to
  remove the line once that happens. Removing it also drops a from-source C++ build from every package build.

Current upstream versions the system would install today: `linux 7.3.11`, `hyprland 0.57.2`, `waybar 0.16.0`,
`grub 2.16`, `snapper 0.13.2`.

## 3. What has never been verified

- Anything on real hardware: boot, suspend/resume, Wi-Fi, audio, brightness, battery, Iris Xe rendering.
- A production-key build. The key exists only on the owner's Windows/WSL machine.
- Flatpak install, Wine, `.rpm`, LUKS, BIOS, dual boot, Secure Boot (the installer refuses the ones it can detect).
- Korean input (fcitx5-hangul is installed; never exercised).
- Any performance number. See [07-performance.md](07-performance.md).

## 4. PR #6 independent review

A separate reviewer read PR #6 against design 0003, the GRUB 2.16 and grub-btrfs 4.14 sources, and ran the tests,
clippy, both release builds and small syscall harnesses. It did not see the PR's own conclusions first. I then
re-read findings 1 and 2 in the code myself.

**Verdict: merge after fixes.** The core is right. `regenerate()` never opens the live `grub.cfg`; the candidate is
committed before a single `rename(2)` replaces it. No crash point leaves `grub.cfg` missing, empty or partial.
Fault injection is compiled out of default builds (checked by building both). `cargo test -p torchd --locked`:
40/40 with and without the feature; clippy clean on the PR branch.

Must fix before merge:

1. **`grub.cfg.prev` only exists after a `torch kernel add`** (`grubcfg.rs:166-171` is its only writer). On a
   default install the startup restore never fires, and the `configfile …/grub.cfg.prev` recovery in
   `docs/recovery.md` §6 points at a file that isn't there. The F7b VM case hides this because it runs a
   regeneration first. *Confirmed by reading.*
2. **The startup restore hard-links the backup into the live file** (`grubcfg.rs:195-198`), so both names share
   one inode. The next in-place writer (a hand-run `grub-mkconfig`, or grub-btrfsd's fallback path) truncates both.
   The same shared-inode state also follows a crash between the two renames. Fix: copy, then rename; never leave
   the two names on one inode. *Confirmed by reading; the reviewer reproduced it with the same syscalls.*
3. **The validator accepts a default entry that won't boot.** It checks that `rootflags=subvol=@` is present, but
   GRUB's `10_linux` puts that flag *before* `GRUB_CMDLINE_LINUX`, so a user's `rootflags=compress=zstd` overrides
   it and the kernel mounts the top level (`grubcfg.rs:79-87`; `torch-target-verify` has the same gap). *Confirmed
   by reading; not reproduced in a VM.*
4. **Docs say more than was verified:**
   - "67/67" counts 18 loopback-only harness checks; the R-D cases number 49.
   - grub-btrfsd 4.14 also runs `grub-mkconfig` in place (its lines 206-221), which the design doesn't mention.
   - `known-issues.md` still lists R3/R7 as open.
   - The design says `torch doctor` reports the state, which isn't implemented.
   - The final VM run used a host-built binary with no recorded hash.

Follow-ups, not blockers:
- Unrelated `linux` entries (memtest, os-prober) make every kernel add fail safe.
- `.prev` is overwritten without validation.
- A stale `grub.cfg.prev.torchd-tmp` makes the next run fail with "File exists".
- The new kernel itself is never checked.
- Concurrent `41_snapshots-btrfs` runs.

Test gaps:
- The VM cases call `torchd grub-regenerate` over SSH, not the `kernel.install` operation.
- No case covers a missing `.prev`, an unparseable non-empty `grub.cfg`, or the shared inode.
- The `:sync` fault syncs the wrong filesystem.

Full review: [`docs/research/2027-01/pr6-review.md`](../research/2027-01/pr6-review.md).

## 5. Release blockers

In order. Details and the rest of the plan: [02-technical-plan.md](02-technical-plan.md).

1. **A clean build fails.** On a machine with no cached packages, the AUR `wlogout` build stops: its PGP key
   (`F4FDB18A…6D2F`) is on neither keyserver.ubuntu.com nor keys.openpgp.org. Earlier builds passed only because the
   built package was cached. The sandbox build here used `--skippgpcheck` for AUR packages to get past it (checksums
   still verified). That workaround must not ship. Fix: keep reviewed upstream keys in the repo and import them from
   there.
2. **PR #6 findings 1-4** fixed and re-reviewed, then merged.
3. **R-B: rollback from a snapshot boot.** Today the natural recovery path (boot an older snapshot from the menu, then
   "keep this one") is not the state machine R-A made safe.
4. **No polkit agent is started.** `polkit-gnome` is installed but nothing launches it, so any GUI action that asks
   for a password fails silently.
5. **A production-signed release from the final tree**, built on the owner's machine, checked with
   `verify-release.sh`.
6. **One install on the LG Gram**, with the hardware checklist filled in.

Not blockers for a first release, but they must be stated on the download page: VM-only verification so far,
no LUKS, no dual boot, no Secure Boot, English-first UI.
