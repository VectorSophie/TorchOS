# Independent review: PR #6 "R-D: safe GRUB configuration"

Head `08ca20b`, base `289a13e` (worktree `/home/user/torchos-rd-review`, not modified). Reviewed against
`docs/decisions/0003-recovery-integrity.md` R5, §7 (F6/F6b/F7), §7.1, §8 R-D, upstream GRUB 2.16 and grub-btrfs 4.14
sources, and by running the unit tests, clippy, both release builds and small harnesses.

## Verdict: merge after fixes

The core of the PR is right. `regenerate()` never opens the live `grub.cfg`. The candidate's data is committed
before the rename, and the replacement is a single `rename(2)` followed by `syncfs`. I could not find a crash point
that leaves `grub.cfg` missing, empty or partial (table below). The fault-injection code is compiled out of default
builds; I checked that by building and running both binaries. Nothing here makes any crash state worse than
`master`.

The problems are in the parts around that core:
- **Startup repair depends on `grub.cfg.prev`, which most installs never have.** Only `torch kernel add` creates
  the file, so the startup restore and the manual recovery that `docs/recovery.md` documents do not work on a
  default install.
- **The restore hard-links the backup into the live file.** After that, the next in-place writer (a hand-run
  `grub-mkconfig`) destroys both copies.
- **The validator accepts an unbootable default entry.** When a later `root=` or `rootflags=` overrides the checked
  one, the entry passes validation but does not boot.
- **Several docs and evidence statements say more than was verified**, including the "67/67" figure.

Required before merge: findings 1, 2, 3 and the documentation corrections in 9 to 11. Findings 4 to 8 can be
follow-ups. Finding 4 should at least be documented.

## Crash analysis of `regenerate()` (grubcfg.rs:137-177). Confirmed by reading; F6b confirms three of these points in the VM.

| Power cut after | `grub.cfg` on disk (any commit state) | `grub.cfg.prev` |
|---|---|---|
| leftover cleanup / `grub-mkconfig -o CAND` (L139-146) | old, untouched | previous `.prev` |
| `syncfs` / validation / reject (L147-163) | old | previous `.prev` |
| `link(LIVE, PREV_TMP)` (L167) | old | previous `.prev` (+ stray tmp) |
| `rename(PREV_TMP, PREV)` (L168) | old | the old live file, **same inode as `grub.cfg`** (see finding 2) |
| `rename(CAND, LIVE)` (L173), not yet committed | old or new, both complete (CAND's data was committed by the L147 `syncfs`) | old live file |
| final `syncfs` (L175) | new | old live file |

- **Crash ordering.** The `.prev` rename is in the same Btrfs transaction as the live rename, or an earlier one. So
  any committed state that has the new `grub.cfg` also has `.prev` = the old file.
- **`syncfs` target.** `syncfs` on `/boot/grub` commits the whole Btrfs filesystem (all subvolumes), which is the
  right filesystem.
- **Existing `.prev`.** It is replaced atomically.
- **Same-inode rename.** The no-op `rename` when `.prev` and `grub.cfg` are already the same inode is handled at L170.
- **The L147 `syncfs` also protects the rename.** The comment says it is there so grub-fstest reads committed
  data, but it is also what guarantees the renamed file is complete. Say so in the comment, so nobody removes it
  as "only for grub-fstest".

## Findings, most severe first

### 1. `grub.cfg.prev` exists only after a `torch kernel add`. On other installs the startup restore never fires, and the documented `grub>` recovery fails (S2). Confirmed by reading.
- **Where:** `grubcfg.rs:166-171` is the only code that creates `PREV`; `grep -rn grub.cfg.prev` finds no other
  writer (the installer, `torch-target-setup` and `torch-target-verify` do not create it). Affected text:
  `docs/recovery.md:33-38` (§6), design `0003:205-208` "As built", and `docs/known-issues.md:29`.
- **Scenario:** a fresh install that never ran `torch kernel add`. The user hand-runs `grub-mkconfig -o
  /boot/grub/grub.cfg` (the exact case §6 describes) and the power is cut in the truncation window (H1d state).
  1. GRUB stops at `grub>`.
  2. §6 says to type `configfile /@/boot/grub/grub.cfg.prev`, but the file does not exist.
  3. If the user boots another way, `startup_check` logs `error: ... there is no usable grub.cfg.prev` and
     restores nothing.
- **Why the test passed:** F7b (`recovery-rd.sh:110`) first runs `regen` "so regeneration made grub.cfg.prev",
  which hides this.
- **Fix:** create `.prev` as a **copy** (not a link; see finding 2) at install time (a `torch-target-setup` step
  after the bootloader job), and at `torchd` startup when `grub.cfg` passes `check()` and `.prev` is missing.
  Otherwise, §6 and the design text must say that `.prev` exists only after the first `torch kernel add`. Add a
  VM case: a fresh overlay with no `.prev`, empty `grub.cfg`, restart `torchd`.

### 2. The startup restore hard-links `.prev` into `grub.cfg`, so the next in-place writer destroys both. Confirmed by running the same syscall sequence.
- **Where:** `grubcfg.rs:195-198` (`hard_link(PREV, PREV_TMP)`, then `rename(PREV_TMP, LIVE)`). The same aliasing
  is left by a power cut between L168 and L173 (the F6b-prev state), until the next `regenerate`.
- **Scenario:**
  1. `grub.cfg` is damaged, and `torchd` restores it from `.prev`. `grub.cfg` and `.prev` are now one inode.
  2. Later, a hand-run `grub-mkconfig` (or grub-btrfsd's fallback; see finding 9) does `cat grub.cfg.new >
     grub.cfg`. The truncating open empties **both** names.
  3. A power cut in that window (the H1 window the design is about) leaves both empty. The next boot is `grub>`,
     `configfile …/grub.cfg.prev` reads an empty file, and `startup_check` reports "no usable grub.cfg.prev".
  4. Even without a power cut, `.prev` silently becomes a copy of the new file, not the previous one.
- **Demonstration** (`<session scratch>/alias-demo`, Python `os.link`/`os.rename`/`O_TRUNC`
  mirroring L195-197):
  ```
  after restore: live size 2700 prev size 2700 same inode: True
  after the truncating open (the H1d state): live size 0 prev size 0
  ```
- **Fix:** restore by writing `.prev`'s bytes into a fresh temporary file, committing it, then renaming it over
  `grub.cfg`. At the start of `regenerate()` and `startup_check()`, if `grub.cfg` and `.prev` share a `dev`/`ino`,
  break the link by copying. The hard link in `regenerate()` itself is fine, because `grub.cfg` becomes a new inode
  one syscall later.

### 3. The validator accepts a default entry that mounts the wrong root when a later `root=`/`rootflags=` overrides the checked one (S1 effect, low likelihood). Validator behaviour confirmed by running; boot effect confirmed by reading kernel and mkinitcpio semantics, not in a VM.
- **Where:** `grubcfg.rs:79-87` use `contains`/`any`. The kernel's `root=`/`rootflags=` handlers and mkinitcpio's
  `parse_cmdline` both take the **last** occurrence.
- **Why it happens:** GRUB 2.16 `10_linux.in:73` *prepends* `rootflags=subvol=@` to `GRUB_CMDLINE_LINUX`, so any
  user `rootflags=` in `/etc/default/grub` comes after it. Example: `GRUB_CMDLINE_LINUX="rootflags=compress=zstd"`,
  a plausible Btrfs tweak.
- **Scenario:** `linux /@/boot/vmlinuz-linux root=UUID=<fs> rw rootflags=subvol=@ … rootflags=compress=zstd`.
  1. `check()` returns `[]`.
  2. mkinitcpio mounts the top-level subvolume (no `subvol=@`).
  3. Boot stops at "/sbin/init does not exist".
  A trailing `root=/dev/sdb2` is likewise accepted.
- **Harness:** `<session scratch>/parsecheck` (a copy of `check`/`default_files`). Cases 2
  and 3 return `[]`.
- **Pre-existing twin:** `torch-target-verify:36-38` (`boots_this_root`) has the same weakness.
- **Fix:** take the last `root=` and the last `rootflags=` token per entry. Require `root=UUID=<fs>`, and require
  `subvol=@` or `subvol=/@` in that last `rootflags`. Add unit tests for both overrides.

### 4. False reject by policy: any extra `linux` entry that does not boot this root blocks `torch kernel add` entirely. Confirmed by running the validator copy; fail-safe.
- **Where:** `grubcfg.rs:30-38` (every `search --fs-uuid` line in the file must name the root filesystem) and
  `70-96` (every entry with a `linux` line must have `root=UUID`, `subvol=@`, an initrd, and files under `/boot`).
- **Scenario:** a memtest86+ entry (`search --fs-uuid --set=root <ESP>`, `linux /memtest86+/memtest.efi`, from
  `40_custom` or a package's grub.d script), an os-prober Linux entry, or any custom entry. `check()` returns 5
  problems (harness case 5).
- **Effect:** every `torch kernel add` installs the package and then fails with "X is installed, but GRUB was not
  updated". Before this PR the same `grub-mkconfig` output was installed.
- **Side note:** `chmod -x 41_snapshots-btrfs`, the usual way to disable a grub.d script, also makes every kernel
  add fail ("does not include the snapshot menu"), and logs an error at every start (`run` returns EACCES).
- **Fix:** apply the strict rules to the default entry and to entries whose kernel is under `/@/boot/` (entries
  that claim to boot this root). Apply the `search` rule only inside those entries and `00_header`. Or at least
  document that `torch kernel add` refuses while such entries exist.

### 5. `regenerate()` keeps whatever is live as `.prev` without checking it. Confirmed by reading; low.
- **Where:** `grubcfg.rs:166-171`.
- **Scenario:** a hand-run `grub-mkconfig` installed a parseable but bad `grub.cfg` (H4-type: it passes
  `script_ok`, so startup does not touch it). The user boots an entry by hand and runs `torch kernel add`. The good
  `.prev` is replaced by the bad file, so the only known-good fallback is gone.
- **Fix:** rotate live into `.prev` only if it passes `script_ok`, ideally `check()`. Otherwise keep the existing
  `.prev`.

### 6. `startup_check` does not clear a stale `grub.cfg.prev.torchd-tmp` before linking. Confirmed by reading; low.
- **Where:** `grubcfg.rs:195`. `regenerate()` removes the file first (L139-141); `startup_check` does not.
- **Scenario:** a power cut between L167 and L168 leaves the temp file. Later, `grub.cfg` gets damaged.
  `hard_link` fails with EEXIST, and the restore fails with "File exists".
- **Fix:** remove `PREV_TMP` first. This goes away if finding 2 is fixed with a write-then-rename copy.

### 7. Messages and reporting. Confirmed by reading; low.
- **Doc comment vs final `syncfs` failure:** `grubcfg.rs:136` says "Err = the live grub.cfg was not changed", but
  the L175 error is returned *after* the rename. `kernel.rs:57-58` then produces "X is installed, but GRUB was not
  updated: the new grub.cfg is installed but could not be committed to disk", which contradicts itself.
- **grub-fstest errors:** `grubcfg.rs:156-157` discards grub-fstest's stderr and always reports "GRUB cannot read
  … completely", even when the real failure is ENOENT, EACCES or a device open error.
- **"Boot menu is unchanged":** the reject messages (L145, L162) say this, but `grub-mkconfig` has already
  rewritten `grub-btrfs.cfg` in place by running `41_snapshots-btrfs`. It is true only for `grub.cfg`.
- **Where startup errors go:** `startup_check` errors ("error: … no usable grub.cfg.prev") go to stdout via
  `println!` (`main.rs:67`). Nothing surfaces them to the user; doctor does not read them (see finding 11).
- **New kernel not checked:** the success message says "pick it under GRUB's Advanced options". Validation never
  checks that an entry for the requested kernel exists, and grub-fstest reads only the default entry's files, not
  the newly installed kernel the user is about to pick.

### 8. Concurrent `41_snapshots-btrfs` runs share fixed file names. Plausible, not reproduced; mostly pre-existing.
- **Upstream facts:**
  - `41_snapshots-btrfs` v4.14 uses fixed names `grub-btrfs.new`, `grub-btrfs.cfg` and `.bkp` (L608-652).
  - `grub-btrfsd` runs it 5 s after a snapshot event (`grub-btrfsd:274-277`).
- **Race 1 (pre-existing):** in `kernel.install`, the snap-pac post-snapshot triggers grub-btrfsd at about +5 s,
  while `regenerate()`'s `grub-mkconfig` runs `41_snapshots-btrfs` right after pacman returns. The two overlap
  when the generator is slow (many snapshots).
- **Race 2 (new):** `startup_check` treats an existing `.bkp` as "interrupted" (`grubcfg.rs:207`). But `.bkp` also
  exists during every normal grub-btrfsd run, so a `torchd` restart at that moment starts a second concurrent run.
- **Possible outcomes:**
  - The snapshot menu goes missing until the next event.
  - Lines from both runs interleave in `.new`. Nested `menuentry` blocks still pass grub-script-check, so the
    interleaved file can be installed. That could make an entry load one snapshot's kernel with another's
    `rootflags`. I have not reproduced that.
- **Fix (follow-up):** serialize with grub-btrfsd, for example by running the generator under a `flock` that a
  grub-btrfsd drop-in also takes. At minimum, do not treat `.bkp` younger than a few seconds as interrupted.

## Documentation and evidence accuracy

### 9. Statements that upstream sources or the code contradict. Confirmed by reading.
- **"Only the installer and kernel.install regenerate grub.cfg":** the verification doc (`…-rd-vm.md:8`) says "No
  pacman hook regenerates grub.cfg; only the installer and torchd's kernel.install do", and the design
  (`0003:206`) and `grubcfg.rs:185` say "only reachable when something else wrote it: an older torchd, a hand-run
  grub-mkconfig". But grub-btrfsd v4.14 `create_grub_menu` (`grub-btrfsd:206-221`) runs
  `grub-mkconfig -o /boot/grub/grub.cfg` **in place** whenever the live `grub.cfg` does not contain
  "snapshots-btrfs", that is, after exactly the damage this PR repairs. It is an automatic, upstream in-place
  writer, and it also feeds finding 2.
- **`docs/recovery.md:33-38`:** see finding 1. Also, `configfile $prefix/grub.cfg.prev` would not depend on `$root`.

### 10. "67/67 targeted VM tests" overstates what the 67 are. Confirmed by counting.
- `recovery-rd.sh` makes **49** R-D assertions (G0 6, F6 4, F6v 5, F6i 4, F6b-validated 7, F6b-prev 6,
  F6b-renamed 7, F7 6, F7b 4).
- The other **18** are `lib.sh:97` "qemu pid …: SSH/VNC listen on loopback only", asserted once per `qemu_run`,
  two boots per case. 49 + 18 = 67, which also matches the first run's 63 + 4.
- Report it as 49 R-D checks plus 18 harness checks.
- The final run used a host-built fault-injection binary (`RD_TORCHD_FI`), with no recorded commit or hash. The
  results TSV is in gitignored `image/vm/evidence`. So "final code" cannot be checked from the repo.

### 11. Status and known-issues text
- `docs/known-issues.md:30`, as edited here, lists **R3 and R7** as known defects. Design §8 assigns both to R-A,
  and the R-A evidence (F5, the journal) covers them. Pre-existing error, re-asserted by this edit.
- Design `0003:209`: "Doctor reports the state." Doctor has no GRUB checks (`torch/src/commands/doctor.rs` only
  checks that `grub-btrfsd.service` is enabled). F7's design expectation "doctor OK" is not asserted. Mark this as
  R-C.
- `0003:208`: "In a snapshot boot regeneration is refused." True for `regenerate()`, but `kernel.install` first
  snapshots and runs `pacman -Syu` into the volatile overlay, then fails at GRUB (pre-existing; R-B scope). The
  sentence reads as if the op is refused.

## Test coverage

- **Not the real `kernel.install` path.** G0 and F6* run `torchd grub-regenerate` via `sudo` from an SSH shell. That
  is not the `kernel.install` op under `torchd.service`'s sandbox (PrivateTmp, capability bounding set), and not
  with a second kernel installed, which is the op's real use case (Advanced submenu with fallback entries and a
  second initramfs name). grub-fstest under the unit is untested. My synthetic two-kernel config with microcode
  and fallback entries passes `check()` (harness case 1), but no real captured multi-kernel `grub.cfg` was
  validated. The verification doc's "runs the code kernel.install runs" is true of the function, not of the op.
- **F7b's main assertion is weak.** `recovery-rd.sh:111-112` compares the restored file with the md5 of the file
  `regen` just produced. It passes only because, with no `mark`, the regenerated file is byte-identical to the
  one it replaced (now `.prev`). It cannot tell "restored from .prev" apart from anything else. The log-line
  assertion is what actually shows the restore. Compare against `md5 $CFG.prev` taken before the damage, and use
  `mark` so old and new differ.
- **Missing cases:** `grub.cfg` non-empty but unparseable, `grub.cfg` missing, `.prev` missing (finding 1),
  aliasing (finding 2). F6b-prev and F6b-renamed do not assert `.prev == OLD` after the cut.
- **Fault `:sync` mode:** `snapshot.rs:216` syncs `TOP_MOUNT` (`/run/torchd/top`), not `/boot`. An
  `after:grub-*:sync` spec would silently not commit `/boot` unless the daemon happens to have the top level
  mounted. The harness avoids this with a shell `sync`; fix the hook, or document that grub points need it.
- **Unit tests:** the 4 new unit tests are meaningful for H4/H5 and wrong-UUID/subvol, but they use a synthetic
  config. Missing:
  - multiple paths on one initrd line;
  - later `root=`/`rootflags=` overrides;
  - a truncated, non-empty fixture (required by design §7);
  - a real captured `grub.cfg` fixture.
  The file-operation sequences (`regenerate`, `startup_check`) have no unit tests because the paths are
  constants. Parametrizing the directory would allow tempdir tests of the same-inode and EEXIST cases.

## Nits
- `pkg/torchos/PKGBUILD` `torch-cli` `depends=(snapper pacman systemd)`: torchd now needs `grub` (`grub-mkconfig`,
  `grub-script-check`, `grub-fstest`) and `grub-btrfs` at runtime.
- `startup_check` re-runs the generator and logs an "error" at every start when `grub-btrfs.cfg` legitimately does
  not exist (no snapshots, or `GRUB_BTRFS_DISABLE=true`: the generator's `print_error` exits **0**,
  `41_snapshots-btrfs:48-53`).
- `startup_check` runs against the running root's `/boot` even when a rollback is pending (that root is about to
  become `@.torchd-*.prev`). Harmless, but its notes describe a file GRUB will not read next boot.
- After a verified rollback, `grub-btrfs.cfg` is the old tree's list (already listed as not covered). One
  `41_snapshots-btrfs` run at startup after `verified` would fix it.
- `default_files` and `check` disagree about which entry is "default" when the first menuentry is on one line
  (harness case 4). Harmless, because `check` rejects it.
- `read_to_string(CAND)` on non-UTF-8 content rejects, and leaves the candidate un-renamed (it is removed on the
  next run).

## Fault-injection compile-out (§7.1): OK
- `grub-regenerate` (`main.rs:31-34`) and the fault hooks are behind `cfg(feature = "fault-injection")`. The
  non-feature `fault()` is empty (`snapshot.rs:227`).
- Release build without the feature: `grep -caF` gives 0 for `TORCHD-FAULT-INJECTION-BUILD`, `grub-validated`,
  `grub-renamed`, `fault-paused`, `/run/torchd/fault`, `PAUSED` and `grub.cfg regenerated`.
- Feature build: marker 2, each grub point 1. (`grub-regenerate` shows 0 in both builds: the short string compare
  is inlined, so grep is not a valid check for it.)
- **Behavioural check:**
  - The release binary, run as `torchd-release grub-regenerate` in a private mount namespace with a tmpfs `/run`,
    ignores the argument and takes the daemon path: `chown: invalid group: 'root:torch-agent' … failed`. So the
    subcommand is absent.
  - The feature binary prints `Error: the running root is not the installed Btrfs root (/dev/vda ext4); GRUB is
    not regenerated here`, rc=1, with no writes (this host's root is ext4).
- `PKGBUILD` `package_torch-cli` still refuses the marker (lines 26-28).

## Commands run and results
```
cd /home/user/torchos-rd-review/torch
export CARGO_TARGET_DIR=<session scratch>/rd-target
cargo test -p torchd --locked                                              # 40 passed; 0 failed
cargo test -p torchd --locked --features fault-injection                   # 40 passed; 0 failed
cargo clippy -p torchd --all-targets --locked -- -D warnings               # clean
cargo clippy -p torchd --all-targets --locked --features fault-injection -- -D warnings   # clean
cargo build --release --locked -p torchd                                   # marker count 0
CARGO_TARGET_DIR=…/rd-target-fi cargo build --release --locked -p torchd --features fault-injection   # marker count 2
unshare -m --propagation private sh -c 'mount -t tmpfs tmpfs /run && ./torchd-release grub-regenerate'  # daemon path, not the subcommand
./torchd-fi grub-regenerate                                                # refuses: root is not Btrfs, rc=1
```
- **Validator harness:** `<session scratch>/parsecheck` (`check`/`default_files` copied
  verbatim from grubcfg.rs:22-111).
  - Realistic two-kernel config: `[]`.
  - Later `rootflags=`: `[]`.
  - Later `root=/dev/sdb2`: `[]`.
  - memtest entry: 5 problems.
- **Aliasing demo:** `<session scratch>/alias-demo`, output above.
- **Upstream sources:**
  - GRUB `grub-2.16` (f10ad08) from gitlab.freedesktop.org/gnu-grub/grub, the source Arch's PKGBUILD builds:
    `grub-mkconfig.in:2` (`set -e`), `283-336` (`.new` at umask 077, script-check, `cat .new > cfg`, no fsync);
    `10_linux.in:73`; `grub-fstest.c` `cmd_cmp` (errors on read failure, mismatch and short file);
    `osdep/linux/hostdisk.c:302` (`BLKFLSBUF`, so reads bypass a stale block-device cache).
  - grub-btrfs `v4.14` (2fcfbe9): `41_snapshots-btrfs:48-53,608-654`; `grub-btrfsd:206-221,274-277`.
  - Arch package versions confirmed from archlinux.org: grub 2:2.16-1, grub-btrfs 4.14-1.
- **Not run:** the VM suites (no `A-installed.qcow2` base or KVM harness here). Their assertion counts and logic
  were checked by reading.
- **Upstream facts in the brief:** the two upstream behaviours it asks about are confirmed. `grub-mkconfig`
  writes `.new`, runs script-check, then `cat .new > grub.cfg` in place without fsync. `41_snapshots-btrfs` does
  `mv` to `.bkp`, builds `.new`, then `cat .new > grub-btrfs.cfg` and removes `.bkp` on success. Two more facts
  that matter: `print_error` exits 0, and grub-btrfsd falls back to an in-place `grub-mkconfig` (finding 9).
