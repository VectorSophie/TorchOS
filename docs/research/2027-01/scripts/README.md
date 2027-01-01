# Footprint scripts (2027-01)

Installed-size calculations used in [`../../../revival/07-performance.md`](../../../revival/07-performance.md).
Both resolve the dependency closure from an empty pacman database, so the result is what a fresh install pulls
in, before Btrfs compression and without generated files such as initramfs images.

| Script | Run | Output |
|---|---|---|
| `footprint-torchos.sh` | `docker run --rm -v "$PWD":/src:ro archlinux:base-devel bash /src/docs/research/2027-01/scripts/footprint-torchos.sh` from the repo root | `footprint-torchos-2027-01-01.txt` |
| `footprint-desktops.sh` | the same container, no mount needed | `footprint-desktops-2027-01-01.txt` |
| `footprint.py` | `python3 footprint.py <dir with core.db extra.db multilib.db> packages/` (independent cross-check, hard dependencies only) | `footprint-2027-01-01.txt` |

The two methods agree: 669–670 packages, 4.56 GiB installed for the default install.

`shells-bench/` holds the idle-memory and startup benchmark for bars, launchers and notification daemons in
[`../shells-wm.md`](../shells-wm.md) §0: `cfg/bench.sh` and `cfg/bench2.sh` run inside an `archlinux:latest`
container with `cfg/` mounted at `/cfg`, under headless sway. `results-run*.txt` are the raw outputs. They give
only relative ordering (no GPU, no laptop); re-measure on the Gram.
