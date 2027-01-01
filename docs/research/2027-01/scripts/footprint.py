#!/usr/bin/env python3
"""Installed-size footprint of TorchOS manifests, resolved against Arch sync DBs.

Usage: footprint.py DBDIR MANIFESTDIR
Sums %ISIZE% (what pacman -Qi reports as Installed Size) over the dependency closure
(hard depends only, no optdepends). Packages not found (AUR / torchos repo) are listed.
"""
import re, sys, tarfile, os

dbdir, mdir = sys.argv[1], sys.argv[2]
pkgs, provides = {}, {}
for repo in ("core", "extra", "multilib"):
    with tarfile.open(os.path.join(dbdir, repo + ".db")) as t:
        for m in t.getmembers():
            if not m.name.endswith("/desc"):
                continue
            txt = t.extractfile(m).read().decode()
            f, cur = {}, None
            for line in txt.splitlines():
                if line.startswith("%") and line.endswith("%"):
                    cur = line.strip("%"); f[cur] = []
                elif line and cur:
                    f[cur].append(line)
            name = f["NAME"][0]
            if name in pkgs:
                continue  # first repo wins (core before extra), like pacman
            p = dict(repo=repo, isize=int(f.get("ISIZE", ["0"])[0]),
                     depends=f.get("DEPENDS", []), provides=f.get("PROVIDES", []))
            pkgs[name] = p
            for pr in p["provides"]:
                provides.setdefault(re.split(r"[<>=]", pr)[0], []).append(name)

def strip(d):
    return re.split(r"[<>=]", d)[0]

def resolve(dep, chosen):
    n = strip(dep)
    if n in pkgs:
        return n
    cands = provides.get(n, [])
    for c in cands:          # prefer a provider that is already selected
        if c in chosen:
            return c
    return cands[0] if cands else None

def read_manifest(name):
    out = []
    for line in open(os.path.join(mdir, name + ".txt")):
        out += line.split("#")[0].split()
    return out

def closure(roots, chosen=None):
    chosen = set() if chosen is None else set(chosen)
    missing, stack = [], list(roots)
    while stack:
        d = stack.pop()
        n = resolve(d, chosen)
        if n is None:
            missing.append(d); continue
        if n in chosen:
            continue
        chosen.add(n)
        stack += pkgs[n]["depends"]
    return chosen, missing

def size(s):
    return sum(pkgs[n]["isize"] for n in s)

GiB = 1024 ** 3
default_roots = []
for m in ("base", "desktop", "hardware"):
    default_roots += read_manifest(m)
base_set, miss = closure(default_roots)
print(f"default install (base+desktop+hardware, deps resolved): {len(base_set)} pkgs, "
      f"{size(base_set)/GiB:.2f} GiB installed size; unresolved: {sorted(set(miss))}")
for m in ("base", "desktop", "hardware"):
    s, _ = closure(read_manifest(m))
    print(f"  {m:12s} alone (with deps): {len(s):4d} pkgs {size(s)/GiB:6.2f} GiB")
for m in ("live", "personal", "development", "creative", "compatibility"):
    s, miss = closure(read_manifest(m), base_set)
    add = s - base_set
    print(f"  +{m:12s} adds {len(add):4d} pkgs {size(add)/GiB:6.2f} GiB; unresolved: {sorted(set(miss))}")
allopt = []
for m in ("personal", "development", "creative", "compatibility"):
    allopt += read_manifest(m)
s, _ = closure(allopt, base_set)
print(f"default + all optional sets: {len(s)} pkgs {size(s)/GiB:.2f} GiB")
print("largest 25 packages in the default install (MiB):")
for n in sorted(base_set, key=lambda n: -pkgs[n]["isize"])[:25]:
    print(f"  {pkgs[n]['isize']/2**20:8.1f}  {n}")
# what does dropping one kernel / firmware split buy?
for n in ("linux-lts", "linux", "linux-firmware", "noto-fonts-cjk", "firefox"):
    if n in base_set:
        print(f"  share of {n}: {pkgs[n]['isize']/2**20:.0f} MiB")
print("category sums in default install (MiB):")
cats = {"linux-firmware-*": lambda n: n.startswith("linux-firmware"),
        "fonts (noto*/ttf-*/otf-*)": lambda n: n.startswith(("noto-fonts", "ttf-", "otf-")),
        "kernels (linux, linux-lts)": lambda n: n in ("linux", "linux-lts"),
        "qt5-*": lambda n: n.startswith("qt5-"), "qt6-*": lambda n: n.startswith("qt6-"),
        "llvm-libs+mesa+vulkan": lambda n: n in ("llvm-libs", "mesa", "vulkan-intel", "vulkan-radeon", "lib32-mesa")}
for k, fn in cats.items():
    print(f"  {k:30s} {sum(pkgs[n]['isize'] for n in base_set if fn(n))/2**20:8.0f}")
