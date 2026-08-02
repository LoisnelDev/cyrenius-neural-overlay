# CYRENIUS NEURAL OVERLAY — DOCUMENTO MAESTRO
### Referencia completa de todo lo realizado — 02-08-2026

> Este documento existe para que puedas empezar una conversación nueva sin perder ningún detalle del trabajo hecho. Pégalo o súbelo al inicio de un chat nuevo y continuamos exactamente donde quedamos.

---

## 1. RESUMEN EJECUTIVO

Se creó un overlay animado de escritorio para XFCE/Linux: una red neuronal viva con nodos que nacen, se conectan, transmiten "mensajes" (luz blanca intensa fija que se apaga lentamente) y mueren para renacer en otra posición, con el logo **CYRENIUS — Security · Nodes · Autonomy** al centro. Controlado por dos atajos de teclado (`Ctrl+Alt+E` activar / `Ctrl+Alt+Esc` matar), sin depender de wallpaper estático.

**Estado:** funcionando y aprobado en el equipo `aries` (Ubuntu 24.04, XFCE). Repositorio preparado para subir a GitHub y ser replicado en otros equipos vía `install.sh`.

---

## 2. INFORMACIÓN TÉCNICA ESENCIAL

| Dato | Valor |
|---|---|
| **Repositorio GitHub** | https://github.com/LoisnelDev/cyrenius-neural-overlay (a crear) |
| **Rama** | `main` |
| **Ruta local de instalación (destino)** | `~/.local/share/wallpapers/` |
| **Archivo principal** | `cyrenius_wallpaper.html` (Canvas + JS, autocontenido) |
| **Perfil de Chrome dedicado** | `~/.local/share/wallpapers/chrome-profile` (evita conflicto con Chrome normal) |
| **Log de diagnóstico** | `~/.local/share/wallpapers/overlay.log` |
| **Atajo activar** | `Ctrl+Alt+E` → `start_overlay.sh` |
| **Atajo matar (emergencia)** | `Ctrl+Alt+Esc` → `kill_overlay.sh` |
| **Autoarranque (opcional)** | `~/.config/autostart/cyrenius-overlay.desktop` → `autostart_overlay.sh` (espera 10s extra) |

### Estructura del repositorio
```
cyrenius-neural-overlay/
├── install.sh
├── README.md
├── src/cyrenius_wallpaper.html
├── scripts/
│   ├── start_overlay.sh
│   ├── kill_overlay.sh
│   └── autostart_overlay.sh
└── docs/DOCUMENTO-MAESTRO.md
```

---

## 3. CÓMO PUBLICAR CAMBIOS — PASO A PASO

1. Edita `src/cyrenius_wallpaper.html` en el repo local.
2. Copia el archivo actualizado al destino real:
   ```bash
   cp src/cyrenius_wallpaper.html ~/.local/share/wallpapers/cyrenius_wallpaper.html
   ```
3. Prueba con `Ctrl+Alt+Esc` (matar) y `Ctrl+Alt+E` (relanzar).
4. Si el cambio queda aprobado, commit + push:
   ```bash
   cd ~/ruta/al/repo/cyrenius-neural-overlay
   git add -A
   git commit -m "descripción del cambio"
   git push origin main
   ```

---

## 4. HISTORIAL DE DECISIONES E INCIDENTES (para no repetir errores)

1. **Versión inicial:** animación simple de nodos con líneas, fondo negro (reemplazo de la idea original de wallpaper con imagen de "Top Gun: Maverick", descartada por derechos de autor).
2. Se agregó identidad de marca: texto "CYRENIUS" + tagline "SECURITY · NODES · AUTONOMY" (tomado directo de cyrenius.net).
3. Mejoras solicitadas y aplicadas: más nodos, colores "sublimes" (deriva continua de tono HSL), mensajes viajando entre nodos con velocidad asimétrica, curvatura Bézier.
4. **Luz blanca fija:** cada nodo se enciende en blanco intenso (fijo, no parpadeante) al enviar/recibir un mensaje, con decaimiento exponencial aleatorio por nodo.
5. Ajuste de proporciones: nodos más pequeños, líneas más gruesas (look más "neuronal", menos "bolas grandes").
6. **Ciclo de vida:** cada nodo nace (fade-in), vive un tiempo aleatorio, muere (fade-out) y renace en otra posición — destruye y crea rutas constantemente. Velocidad de movimiento subida ~3x a petición del usuario.
7. Tamaño del logo CYRENIUS subido de 64px a 74px (más imponente).

### 4.1 Incidentes de despliegue como fondo de escritorio (importante — no repetir)

- **Intento 1 — `xwinwrap` con `-ov -fs --kiosk`:** causó **pantalla negra total tras reiniciar sesión**, sin acceso al escritorio. Causa: `--kiosk` de Chrome + combinación de flags no soportada bloqueó toda interacción. Recuperado vía TTY (`Ctrl+Alt+F3`) + `pkill` + `systemctl restart lightdm`.
- **Intento 2 — `xwinwrap -ovr -fs`:** el binario compilado (fork `ujjwal96/xwinwrap`) **no tiene el flag `-ovr`** — falla con "Usage:". Se descarta xwinwrap definitivamente.
- **Intento 3 — `google-chrome` simple + `xdotool`/`wmctrl` con `_NET_WM_WINDOW_TYPE_DESKTOP` aplicado con la ventana ya visible:** no tuvo efecto — xfwm4 solo lee ese hint al mapear la ventana.
- **Intento 4 (correcto) — unmap → aplicar hint → remap:** funcionó. **Este es el método vigente en `start_overlay.sh`.**
- **Error de proceso:** al renombrar archivos de "wallpaper" a "overlay", se reescribió el script eliminando por error la lógica de unmap/remap, causando una regresión (volvió a verse con barra de título / sin funcionar como capa inferior). **Lección: al renombrar/refactorizar, verificar diff contra la versión funcional antes de simplificar lógica "que ya no parece necesaria".**
- Se restauró la versión funcional exacta, solo con los nombres corregidos. Aprobado por el usuario.

### 4.2 Por qué NO autoarranque agresivo (ya resuelto, pero como referencia)

El primer intento de autoarranque con `xwinwrap --kiosk` dejó el sistema sin acceso al escritorio dos veces seguidas. La versión actual (sin `xwinwrap`, sin `--kiosk`) es mucho más segura porque no involucra grabs exclusivos de teclado. Aun así, el autoarranque se implementó con:
- Espera adicional de 10s (`autostart_overlay.sh`) para dar tiempo a que xfdesktop/panel estén listos.
- El atajo `Ctrl+Alt+Esc` sigue activo siempre, independiente del autoarranque, como red de seguridad.

---

## 5. PENDIENTES / MEJORAS FUTURAS (ninguna urgente)

1. Considerar detectar resolución de pantalla automáticamente (`xrandr`) en vez de tener `1366x768` hardcodeado en los scripts — útil si se instala en un equipo con otra resolución.
2. Evaluar si vale la pena un "modo pausa" (tecla adicional) que congele la animación sin cerrar el proceso, para ahorrar CPU/batería en laptop.
3. Documentar consumo de recursos (CPU/RAM) del proceso Chrome dedicado, para saber si es viable dejarlo corriendo todo el día en equipos más limitados.

---

## 6. ESTILO Y FLUJO DE TRABAJO ESTABLECIDO

- Loisnel prueba en su propio equipo y comparte capturas de pantalla cuando algo no se ve o comporta como se espera — Claude analiza la imagen y corrige.
- Ante fallos repetidos, Claude debe **investigar la causa raíz documentada** (flags de herramientas, comportamiento de xfwm4) antes de proponer un nuevo intento, en vez de iterar a ciegas.
- Antes de refactorizar/renombrar código que ya funciona, verificar que ninguna lógica funcional se pierda en el proceso.
- Respuestas cortas, directas, sin relleno.

---

**Fin del documento. Con esto, cualquier chat nuevo tiene el contexto completo para continuar sin perder nada.**
