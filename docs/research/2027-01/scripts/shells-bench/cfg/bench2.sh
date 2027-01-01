#!/bin/bash
# Resident Quickshell launcher: memory and toggle-to-pixels latency. Same headless sway as bench.sh.
set -u
export XDG_RUNTIME_DIR=/tmp/xdg-bench2; rm -rf $XDG_RUNTIME_DIR; mkdir -p -m700 $XDG_RUNTIME_DIR
export WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1
sway -c /cfg/sway.conf > /tmp/sway2.log 2>&1 &
SWAYPID=$!; sleep 3
export WAYLAND_DISPLAY=$(cd $XDG_RUNTIME_DIR && ls wayland-* | grep -v lock | head -1)
export SWAYSOCK=$(ls $XDG_RUNTIME_DIR/sway-ipc.*)
mem() { awk '/^Rss:/{r=$2}/^Pss:/{p=$2}END{printf "rss=%.1fMB pss=%.1fMB", r/1024, p/1024}' /proc/$1/smaps_rollup; }
shot() { grim -g "810,490 300x100" -t ppm - | md5sum; }
for backend in software default; do
  if [ $backend = software ]; then export QT_QUICK_BACKEND=software; else unset QT_QUICK_BACKEND; fi
  qs -p /cfg/qsl/shell.qml > /tmp/qsl.$backend.log 2>&1 &
  QPID=$!; sleep 6
  echo "qs-launcher[$backend] hidden: $(mem $QPID)"
  for i in 1 2 3 4 5 6; do
    H0=$(shot); t0=$(date +%s%N)
    qs -p /cfg/qsl/shell.qml ipc call launcher toggle >/dev/null 2>&1 &
    lat=NA; for k in $(seq 1 500); do [ "$(shot)" != "$H0" ] && { lat=$(( ($(date +%s%N)-t0)/1000000 )); break; }; done
    sleep 1; echo "qs-launcher[$backend] toggle-open run=$i latency_ms=$lat shown: $(mem $QPID)"
    qs -p /cfg/qsl/shell.qml ipc call launcher toggle >/dev/null 2>&1; sleep 1
  done
  # cost of the IPC client itself
  t0=$(date +%s%N); qs -p /cfg/qsl/shell.qml ipc show >/dev/null 2>&1; echo "qs ipc client roundtrip_ms=$(( ($(date +%s%N)-t0)/1000000 ))"
  kill $QPID; sleep 2
done
kill $SWAYPID
