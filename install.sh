#!/bin/bash
# CYRENIUS Neural Overlay - instalador
# Requiere: Ubuntu/Debian + XFCE + Google Chrome ya instalado.
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="$HOME/.local/share/wallpapers"

echo "=== 1/5: instalando dependencias (xdotool, wmctrl) ==="
sudo apt update
sudo apt install -y xdotool wmctrl

echo "=== 2/5: copiando archivos ==="
mkdir -p "$DEST"
cp "$REPO_DIR/src/cyrenius_wallpaper.html" "$DEST/cyrenius_wallpaper.html"
cp "$REPO_DIR/scripts/start_overlay.sh" "$DEST/start_overlay.sh"
cp "$REPO_DIR/scripts/kill_overlay.sh" "$DEST/kill_overlay.sh"
cp "$REPO_DIR/scripts/autostart_overlay.sh" "$DEST/autostart_overlay.sh"
chmod +x "$DEST/start_overlay.sh" "$DEST/kill_overlay.sh" "$DEST/autostart_overlay.sh"

echo "=== 3/5: registrando atajos de teclado (XFCE) ==="
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary><Alt>e" -n -t string -s "$DEST/start_overlay.sh" 2>/dev/null || \
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary><Alt>e" -s "$DEST/start_overlay.sh"

xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary><Alt>Escape" -n -t string -s "$DEST/kill_overlay.sh" 2>/dev/null || \
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary><Alt>Escape" -s "$DEST/kill_overlay.sh"

echo "=== 4/5: preguntando por autoarranque ==="
read -p "¿Activar el overlay automaticamente al iniciar sesion? (s/n): " AUTOSTART
if [ "$AUTOSTART" = "s" ]; then
  mkdir -p ~/.config/autostart
  cat > ~/.config/autostart/cyrenius-overlay.desktop << EOF
[Desktop Entry]
Type=Application
Name=Cyrenius Neural Overlay
Comment=Overlay animado de red neuronal CYRENIUS
Exec=$DEST/autostart_overlay.sh
OnlyShowIn=XFCE;
X-GNOME-Autostart-enabled=true
EOF
  echo "Autoarranque activado."
else
  echo "Autoarranque NO activado. Usa Ctrl+Alt+E para activarlo manualmente."
fi

echo "=== 5/5: listo ==="
echo "Ctrl+Alt+E   -> activar overlay"
echo "Ctrl+Alt+Esc -> matar overlay (tecla de emergencia)"
echo "Prueba ahora con: $DEST/start_overlay.sh"
