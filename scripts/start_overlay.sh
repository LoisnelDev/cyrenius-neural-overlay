#!/bin/bash
# CYRENIUS Neural Overlay - script de arranque
# Lanza el overlay como ventana sin decoracion, debajo del panel/escritorio.
LOG=~/.local/share/wallpapers/overlay.log
echo "=== $(date) : iniciando overlay CYRENIUS ===" >> "$LOG"

pkill -9 -f "chrome-profile" 2>/dev/null
sleep 2

google-chrome --user-data-dir="$HOME/.local/share/wallpapers/chrome-profile" --app="file://$HOME/.local/share/wallpapers/cyrenius_wallpaper.html" --window-position=0,0 --window-size=1366,768 --no-first-run >> "$LOG" 2>&1 &

sleep 3

WIN_ID=$(xdotool search --name "CYRENIUS" | head -1)

if [ -n "$WIN_ID" ]; then
  xdotool windowunmap "$WIN_ID"
  sleep 0.3
  xprop -id "$WIN_ID" -f _NET_WM_WINDOW_TYPE 32a -set _NET_WM_WINDOW_TYPE _NET_WM_WINDOW_TYPE_DESKTOP
  sleep 0.3
  xdotool windowmap "$WIN_ID"
  sleep 0.5

  wmctrl -ir "$WIN_ID" -e 0,0,0,1366,768
  wmctrl -ir "$WIN_ID" -b add,below,skip_taskbar,skip_pager

  echo "Ventana $WIN_ID reconfigurada (unmap/remap + below) - OK" >> "$LOG"
else
  echo "ERROR: no se encontro la ventana" >> "$LOG"
fi
