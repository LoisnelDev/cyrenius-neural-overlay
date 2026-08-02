# CYRENIUS Neural Overlay

Overlay animado de escritorio para XFCE/Linux: una red neuronal viva (nodos que nacen, se conectan, envían "mensajes" con luz blanca intensa, y mueren para renacer en otra posición), con el logo **CYRENIUS — Security · Nodes · Autonomy** al centro.

No es un wallpaper estático ni requiere `xwinwrap`: es una ventana de Chrome sin decoración, colocada por debajo del panel y del escritorio mediante `xdotool` + `wmctrl` + hints EWMH (`_NET_WM_WINDOW_TYPE_DESKTOP`).

---

## Requisitos

- Linux con entorno **XFCE** (probado en Ubuntu 24.04 "noble")
- **Google Chrome** ya instalado (`google-chrome` en el PATH)
- Conexión a internet solo para instalar dependencias (`xdotool`, `wmctrl`)

---

## Instalación en un equipo nuevo

```bash
git clone https://github.com/LoisnelDev/cyrenius-neural-overlay.git
cd cyrenius-neural-overlay
chmod +x install.sh
./install.sh
```

El instalador:
1. Instala `xdotool` y `wmctrl` vía `apt`.
2. Copia el HTML y los scripts a `~/.local/share/wallpapers/`.
3. Registra dos atajos de teclado en XFCE:
   - **`Ctrl+Alt+E`** → activa el overlay
   - **`Ctrl+Alt+Esc`** → lo mata al instante (tecla de emergencia)
4. Pregunta si quieres que arranque solo al iniciar sesión (opcional).

---

## Uso manual (sin instalador)

```bash
~/.local/share/wallpapers/start_overlay.sh   # activar
~/.local/share/wallpapers/kill_overlay.sh    # matar
```

---

## Estructura del repositorio

```
cyrenius-neural-overlay/
├── install.sh                       ← instalador automático (usar este)
├── src/
│   └── cyrenius_wallpaper.html      ← el overlay (Canvas + JS, autocontenido)
├── scripts/
│   ├── start_overlay.sh             ← lanza y reconfigura la ventana
│   ├── kill_overlay.sh              ← mata el proceso
│   └── autostart_overlay.sh         ← wrapper con espera extra para login
└── docs/
    └── DOCUMENTO-MAESTRO.md         ← historial técnico completo de decisiones
```

---

## Cómo funciona (resumen técnico)

1. `start_overlay.sh` lanza `google-chrome --app=...` apuntando al HTML, en un **perfil de Chrome dedicado** (`~/.local/share/wallpapers/chrome-profile`) para no chocar con tu Chrome normal.
2. Se localiza el `WIN_ID` de la ventana con `xdotool search --name "CYRENIUS"`.
3. Se hace `windowunmap` → se le aplica el hint `_NET_WM_WINDOW_TYPE_DESKTOP` → `windowmap` de nuevo. **Este paso es obligatorio**: xfwm4 solo lee el tipo de ventana al mapearla, no si se aplica con la ventana ya visible.
4. `wmctrl` fuerza el tamaño exacto de pantalla y el estado `below,skip_taskbar,skip_pager`.

**Por qué NO se usa `xwinwrap`:** se probó extensamente (ver `docs/DOCUMENTO-MAESTRO.md`, sección de incidentes) y el binario disponible en los repos de Ubuntu 24.04 tiene combinaciones de flags poco fiables (`-ov` + `-fs` juntos rompe la gestión de foco/stacking; `-ovr` no existe en el fork empaquetado). El método `xdotool`/`wmctrl` es más verboso pero 100% estándar (EWMH) y reproducible.

---

## Personalización

Edita `src/cyrenius_wallpaper.html` directamente (es un solo archivo HTML+JS+CSS, sin build ni dependencias):

| Quieres cambiar... | Busca en el archivo... |
|---|---|
| Cantidad de nodos | `const NODE_COUNT = 130;` |
| Velocidad de movimiento | `this.vx = (Math.random() - 0.5) * 1.1;` (y su par `vy`) |
| Velocidad del ciclo de vida (nacer/morir) | `this.lifeSpeed = 0.0018 + Math.random() * 0.003;` |
| Tamaño del texto CYRENIUS | `ctx.font = '600 74px ...'` |
| Colores (paleta) | función `hslColor()` y los rangos de `hue` en la clase `Node` |

Después de editar, copia el archivo actualizado a `~/.local/share/wallpapers/cyrenius_wallpaper.html` y relanza con `Ctrl+Alt+E`.

---

## Resolución de problemas

**No aparece nada al presionar Ctrl+Alt+E:**
```bash
tail -20 ~/.local/share/wallpapers/overlay.log
```

**Pantalla bloqueada / no puedo acceder al escritorio (no debería pasar con esta versión, pero por si acaso):**
```
Ctrl+Alt+F3        # cambiar a terminal de texto
# iniciar sesión con tu usuario
pkill -9 -f "chrome-profile"
sudo systemctl restart lightdm
```

**Los atajos de teclado no responden:**
```bash
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary><Alt>e"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary><Alt>Escape"
```
Deben devolver las rutas a los scripts. Si no, vuelve a correr `install.sh`.

---

## Licencia / Autor

Proyecto interno de **Cyrenius C.A.** — Loisnel Díaz.
