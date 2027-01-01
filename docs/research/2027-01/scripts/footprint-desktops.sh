#!/usr/bin/env bash
# Run inside an archlinux:base-devel container (needs network to the Arch mirrors). Output: one line per set.
# Same method as footprint-torchos.sh, for other desktops on an identical minimal base.
set -uo pipefail
pacman -Sy --noconfirm --needed expac >/dev/null 2>&1 || exit 2
DB=/tmp/emptydb; mkdir -p $DB/local; pacman -Sy --dbpath $DB >/dev/null 2>&1
COMMON="base linux linux-firmware mesa vulkan-intel intel-media-driver networkmanager pipewire pipewire-pulse wireplumber sudo"
report() { local label=$1; shift
  local pk; pk=$(pacman -Sp --dbpath $DB --print-format '%n' --noconfirm "$@" 2>/tmp/err | sort -u)
  local n; n=$(echo "$pk" | grep -c .)
  local sums; sums=$(expac -S '%k %m' $pk 2>/dev/null | awk '{d+=$1; i+=$2} END {printf "%.0f %.0f", d/1048576, i/1048576}')
  printf '%-30s %5s pkgs  download %6s MiB  installed %6s MiB\n' "$label" "$n" ${sums% *} ${sums#* }
  [ -s /tmp/err ] && sed 's/^/    resolver: /' /tmp/err | head -2; }
report common-base          $COMMON
report +sway-minimal        $COMMON sway swaybg swayidle swaylock foot waybar wmenu mako
report +hyprland-minimal    $COMMON hyprland hyprpaper hypridle hyprlock kitty waybar wofi mako xdg-desktop-portal-hyprland
report +niri-minimal        $COMMON niri fuzzel alacritty waybar mako swaybg xdg-desktop-portal-gnome
report +cosmic-group        $COMMON $(pacman -Sg --dbpath $DB cosmic | awk '{print $2}')
report +xfce4-group         $COMMON $(pacman -Sg --dbpath $DB xfce4 | awk '{print $2}') lightdm lightdm-gtk-greeter xorg-server
report +gnome-group         $COMMON $(pacman -Sg --dbpath $DB gnome | awk '{print $2}')
report +plasma-meta         $COMMON plasma-meta konsole dolphin
echo "groups: cosmic=$(pacman -Sg --dbpath $DB cosmic | wc -l) xfce4=$(pacman -Sg --dbpath $DB xfce4 | wc -l) gnome=$(pacman -Sg --dbpath $DB gnome | wc -l)"
