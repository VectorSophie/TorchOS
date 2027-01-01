# 2. Technical completion plan

Goal of the first campaign: **finish what was left half-done, make the baseline trustworthy, and get TorchOS onto
the LG Gram.** No redesign in this campaign; the experience work starts after the decisions in
[README.md](README.md#decisions-to-discuss).

Ordering rule: anything that makes later evidence trustworthy (CI, review, recovery) comes before anything that
produces evidence (hardware runs, benchmarks).

## T0. Baseline (about 1 day, no VM needed)

| # | Work | Done when |
|---|---|---|
| T0.1 | `rust-toolchain.toml` pinning the toolchain; fix the one clippy lint (`doctor.rs:245`) | clippy `-D warnings` passes on the pinned version |
| T0.2 | First CI (GitHub Actions, SHA-pinned actions, least privilege): `cargo fmt/clippy/test` (both feature sets), Python units, shellcheck, `check-manifests.sh`, `image/tests/run.sh` in Docker | Green on master; **shown red** on a known-bad commit (e.g. revert a `torch-target-setup` fix) |
| T0.3 | `run.sh`: a failed stage names itself in the summary; a missing shellcheck or an unreachable mirror fails instead of skipping | CI log says which stage failed |
| T0.4 | Remove the obsolete waybar pin (`[extra]` has 0.16.0-3) | package build no longer compiles waybar (measured here: 139 s of a 402 s package build) |
| T0.7 | **Clean-build fix:** commit reviewed upstream PGP keys for AUR sources (`wlogout`'s key is on no public keyserver) and import them from the repo instead of a keyserver | `build-packages.sh` passes from an empty cache, with signature checks on |
| T0.5 | Probe whether GitHub runners expose `/dev/kvm` to this repo | One workflow run; decides whether VM tests can run in CI (T1.6) |
| T0.6 | Delete merged branches (5) and `v2-reboot` | owner OK (they're only refs; history stays in master) |

## T1. Recovery integrity, finished (needs a KVM host: owner's Linux machine or WSL2)

Design is approved (`docs/decisions/0003-recovery-integrity.md`); these are implementations of it.

| # | Work | Severity it closes | Done when |
|---|---|---|---|
| T1.1 | PR #6 (R-D): apply the review fixes ([01-status.md §4](01-status.md#4-pr-6-independent-review)), re-run `recovery-rd.sh` | R5 (S1) | owner merges |
| T1.2 | R-B: rollback from a booted snapshot | R1 (S2): doctor currently tells people in trouble to run a command that fails | F10 passes; `docs/recovery.md` §5 correct |
| T1.3 | R-C: doctor reports pending/verified/not-applied rollbacks, previous roots, leftover temporaries; optional pacman hook | R8 (S2) | F12–F14 doctor output checked |
| T1.4 | R-E: retention and space (cleanup algorithm on checkpoints, previous-root pruning after a verified boot, free-space gate) | R4, R6 (S3) | F8, F9; a 30-day Arch-archive replay stays in bounds |
| T1.5 | Session polkit agent autostart (`polkit-gnome` is installed, never started) | everyday defect: GUI apps asking for admin rights get no prompt | Disks/NetworkManager prompt appears in Hyprland |
| T1.6 | If T0.5 says yes: the fault-injection VM cases in CI, nightly | regression protection for R-A/R-D | one nightly run green |

Deferred to its own design (not this campaign): plan-bound authorization (polkit for the *confirmation*, not just
authentication) and caller-derived tiers. Today `torchd` hands the confirming token to the client that asked, and
`package.install`/`system.upgrade`/`snapshot.create` auto-approve. That's acceptable while every caller is a person
at a terminal; it must change before any non-interactive client (a GUI that acts without a prompt, or an agent).

## T2. Release 0.3 (owner's machine: the production key lives only there)

1. Bump `pkgver` (production serves `*-0.2.0-1`; the gate refuses to replace a live filename with new bytes).
2. Tag; build packages from a clean checkout of the tag; sign with the production key; `verify-release.sh repo`.
3. `publish-repo.sh` dry run, then `--publish`.
4. Release ISO without `DEV_SSH_PUBKEY`; `verify-release.sh iso`; QEMU smoke test; record the checksum.
5. Walk `docs/recovery.md` and the install guide as a reader, not the author (the owner or someone else).

## T3. First real machine: the LG Gram

1. Install from the 0.3 ISO to the Gram's internal disk, or an external SSD first if the owner wants to keep the
   current OS (decision D4).
2. Hardware checklist (direction spec §7.2): suspend/resume ×20, Wi-Fi, Bluetooth, audio, brightness, keyboard
   backlight, Iris Xe rendering, VA-API decode, external display, Korean input, battery at idle.
3. First measurement pass from [07-performance.md](07-performance.md): idle memory, idle power, boot and login
   time, against the same machine running its current OS where possible.
4. Each failure becomes a known issue with a reproduction, not a silent omission.
5. Config checks found by reading, to confirm on the Gram before changing anything: zswap is on by default in both
   Arch kernels and sits in front of TorchOS's zram (`/sys/module/zswap/parameters/enabled`); `libva-intel-driver`
   (legacy i965) is installed but doesn't drive Gen12 (`vainfo` shows which driver loads); the LG battery-care
   limit resets to 100 % at every boot.

## Release blockers for a first public 0.3

In order: T0.7 (a clean build must pass), T1.1 (S1), T1.2, T1.5, T2 (production-key build + release ISO), and T3
steps 1–2 on at least the Gram.
R-C and R-E can follow in 0.3.x: they degrade slowly (S2/S3) rather than strand a user. LUKS, dual boot and Secure
Boot stay explicitly unsupported in 0.3 (the installer already refuses what it can detect).
