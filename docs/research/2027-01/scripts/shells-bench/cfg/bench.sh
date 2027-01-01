#!/bin/bash
# Runs inside the throwaway Arch container as user 'bench'. Headless sway (pixman) is the host compositor.
set -u
export XDG_RUNTIME_DIR=/tmp/xdg-bench; rm -rf $XDG_RUNTIME_DIR; mkdir -p -m700 $XDG_RUNTIME_DIR
export WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1
export XDG_CONFIG_HOME=/home/bench/.config
RUNS=${RUNS:-3}
sway -c /cfg/sway.conf > /tmp/sway.log 2>&1 &
SWAYPID=$!
sleep 3
export WAYLAND_DISPLAY=$(cd $XDG_RUNTIME_DIR && ls wayland-* | grep -v lock | head -1)
export SWAYSOCK=$(ls $XDG_RUNTIME_DIR/sway-ipc.*)
swaymsg 'output HEADLESS-1 resolution 1920x1080' >/dev/null
foot -e sleep 100000 >/dev/null 2>&1 &
sleep 2
ypos() { swaymsg -t get_tree | jq '[.. | objects | select(.app_id? == "foot") | .rect.y][0]'; }
mem() { awk '/^Rss:/{r=$2}/^Pss:/{p=$2}/^Private_Clean:/{pc=$2}/^Private_Dirty:/{pd=$2}END{printf "%d %d %d", r/1024*10, p/1024*10, (pc+pd)/1024*10}' /proc/$1/smaps_rollup; }
cpu() { awk '{print $14+$15}' /proc/$1/stat; }
# sum over the process and its descendants
tree() { echo $1; for c in $(cat /proc/$1/task/*/children 2>/dev/null); do tree $c; done; }
measure() { # name, probe(yes/no), cmd...
  local name=$1 probe=$2; shift 2
  local cmd=("$@")
  if [ -n "${ONLY:-}" ] && ! echo " $ONLY " | grep -q " $name "; then return; fi
  for i in $(seq 0 $RUNS); do
    local y0=$(ypos); H0=$(grim -g "810,490 300x100" -t ppm - | md5sum); local t0=$(date +%s%N)
    "${cmd[@]}" > /tmp/$name.$i.log 2>&1 &
    local pid=$!
    local ttm=NA
    if [ "$probe" = shot ]; then
      for k in $(seq 1 1000); do h=$(grim -g "810,490 300x100" -t ppm - | md5sum); if [ "$h" != "$H0" ]; then ttm=$(( ($(date +%s%N)-t0)/1000000 )); break; fi; done
    fi
    if [ "$probe" = yes ]; then
      for k in $(seq 1 1000); do y=$(ypos); if [ "$y" != "$y0" ]; then ttm=$(( ($(date +%s%N)-t0)/1000000 )); break; fi; sleep 0.005; done
    fi
    sleep ${SETTLE:-10}
    local R=0 P=0 U=0 C0=0
    for p in $(tree $pid); do [ -r /proc/$p/smaps_rollup ] || continue; read r_ p_ u_ < <(mem $p 2>/dev/null); [ -n "${u_:-}" ] || continue; R=$((R+r_)); P=$((P+p_)); U=$((U+u_)); C0=$((C0+$(cpu $p 2>/dev/null || echo 0))); done
    sleep ${WINDOW:-30}
    local C1=0; for p in $(tree $pid); do c_=$(cpu $p 2>/dev/null) || continue; C1=$((C1+${c_:-0})); done
    local n=$(tree $pid | wc -l)
    # i=0 is a warm-up run, reported but marked
    alive=$(kill -0 $SWAYPID 2>/dev/null && echo yes || echo no)
    echo "sway_alive=$alive $name run=$i procs=$n rss_MBx10=$R pss_MBx10=$P uss_MBx10=$U cpu_ticks_30s=$((C1-C0)) time_to_map_ms=$ttm"
    for p in $(tree $pid | tac); do kill $p 2>/dev/null; done; sleep 2; kill -9 $pid 2>/dev/null; sleep 1
  done
}
echo "sway_pss: $(mem $SWAYPID)"
measure waybar yes waybar -c /cfg/waybar-config.jsonc -s /cfg/waybar-style.css
measure ironbar yes env IRONBAR_CONFIG=/cfg/ironbar.json ironbar
QT_QUICK_BACKEND=software measure quickshell-sw yes env QT_QUICK_BACKEND=software qs -p /cfg/qs/shell.qml
measure fuzzel shot fuzzel
measure wofi shot wofi --show drun
measure mako no mako
measure swaync no swaync
measure dunst no dunst
measure quickshell-default yes qs -p /cfg/qs/shell.qml
kill $SWAYPID
