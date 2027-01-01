#!/usr/bin/env bash
# Resolve the full dependency closure of each TorchOS package set from an EMPTY pacman db
# and sum download (compressed) and installed sizes. Runs inside archlinux:base-devel; /src = repo (ro).
set -uo pipefail
pacman -Sy --noconfirm --needed expac >/dev/null 2>&1 || { echo "no expac"; exit 2; }
DB=/tmp/emptydb; mkdir -p $DB/local; pacman -Sy --dbpath $DB >/dev/null 2>&1
strip() { sed 's/#.*//' /src/packages/$1.txt | tr -s ' \t' '\n' | grep -v '^$'; }
closure() { pacman -Sp --dbpath $DB --print-format '%n' "$@" 2>/tmp/err | sort -u; }
report() { # label, package names...
  local label=$1; shift
  local pk; pk=$(closure "$@")
  local n; n=$(echo "$pk" | grep -c .)
  # expac -S: %k download size, %m installed size (bytes)
  local sums; sums=$(expac -S '%k %m' $pk 2>/dev/null | awk '{d+=$1; i+=$2} END {printf "%.0f %.0f", d/1048576, i/1048576}')
  printf '%-34s %5s pkgs  download %6s MiB  installed %6s MiB\n' "$label" "$n" ${sums% *} ${sums#* }
  [ -s /tmp/err ] && sed 's/^/    resolver: /' /tmp/err | head -3
  echo "$pk" > /tmp/closure.$label
}
report base            $(strip base)
report base+desktop    $(strip base) $(strip desktop)
report installed-default $(strip base) $(strip desktop) $(strip hardware) qemu-guest-agent spice-vdagent terminus-font
report live-iso-set    $(strip live) $(strip base) $(strip desktop) $(strip hardware) qemu-guest-agent spice-vdagent terminus-font
report +personal       $(strip base) $(strip desktop) $(strip hardware) $(strip personal)
report +development    $(strip base) $(strip desktop) $(strip hardware) $(strip development)
report +creative       $(strip base) $(strip desktop) $(strip hardware) $(strip creative)
report +compatibility  $(strip base) $(strip desktop) $(strip hardware) $(strip compatibility)
report everything      $(strip base) $(strip desktop) $(strip hardware) $(strip personal) $(strip development) $(strip creative) $(strip compatibility)
echo; echo "largest packages in installed-default (installed MiB):"
expac -S '%m %n' $(cat /tmp/closure.installed-default) | sort -rn | head -15 | awk '{printf "  %6.0f  %s\n", $1/1048576, $2}'
echo; echo "single-package closures on top of installed-default (extra installed MiB):"
for p in firefox libreoffice-fresh wine lutris obs-studio docker rust nodejs noto-fonts-cjk linux-lts linux-firmware; do
  extra=$(comm -13 /tmp/closure.installed-default <(closure $(strip base) $(strip desktop) $(strip hardware) qemu-guest-agent spice-vdagent terminus-font $p))
  if [ -z "$extra" ]; then echo "  $p: already in default (own size $(expac -S '%m' $p | head -1 | awk '{printf "%.0f", $1/1048576}') MiB)"; else
  echo "  $p: +$(expac -S '%m' $extra | awk '{s+=$1} END {printf "%.0f", s/1048576}') MiB ($(echo "$extra" | wc -l) pkgs)"; fi
done
echo; echo "versions: $(pacman -Si --dbpath $DB hyprland waybar linux grub snapper calamares 2>/dev/null | awk '/^Name/{n=$3} /^Version/{printf "%s=%s ", n, $3}')"
