# Guía de Hyprland (wasdjy)

Hyprland (0.57.x) es el compositor. Su configuración está escrita en **Lua**, no en `hyprland.conf`. Al guardar un `.lua`, recarga con `hyprctl reload` (o Super+Shift+T, que lo hace al cambiar de modo).

Las otras dos guías: `GUIA-HYPRBARS.md` (barra de título de las ventanas) y `../quickshell/macshell/GUIA.md` (barra del Modo Mac). La de Quickshell está en `../quickshell/GUIA.md`.

![Modo Mac](capturas/modo-mac.png)

---

## 1. Mapa rápido (¿dónde toco para…?)

| Quiero… | Archivo |
|---|---|
| Añadir mis propios atajos u opciones | `config/user.lua` (se carga el último; `install.sh` no lo pisa) |
| Cambiar o añadir un atajo | `config/binds.lua` |
| Cambiar apps por defecto (terminal, archivos…) | `config/variables.lua` |
| Distribución de teclado, gestos, ratón | `config/inputs.lua` |
| Pantallas (resolución, escala, posición) | `config/monitors.lua` |
| Bordes, huecos, redondeo, opacidad | `config/decorations.lua` |
| Reglas por aplicación (flotar, tamaño, workspace) | `config/windowrules.lua` |
| Qué arranca con Hyprland | `config/autostart.lua` |
| Variables de entorno | `~/.config/uwsm/env` (las lee `config/environment.lua`) |
| Animaciones | `config/animations.lua` |
| Layout por workspace (tiling / flotante / scrolling) | `config/desktopmode.lua` |
| Bloqueo, suspensión, brillo al inactivar | `hypridle.conf` |
| Luz nocturna | `hyprsunset.conf` |
| Colores del tema | `config/theme.lua` (**generado**, no editar) |

---

## 2. Estructura de carpetas

```
~/.config/hypr/
├── hyprland.lua            punto de entrada: solo hace require() de config/*
├── config/                 un módulo por tema (ver abajo)
├── hyprbars-*.patch        4 parches locales del plugin hyprbars (ver GUIA-HYPRBARS.md)
├── hypridle.conf           inactividad: atenuar, bloquear, apagar pantalla, suspender
├── hyprlock.conf           bloqueo de reserva (el normal es el de Quickshell)
├── hyprlock-colors.conf    colores del anterior (generado por wasdjy-theme)
├── hyprsunset.conf         luz nocturna
├── font.conf               fuente de la barra de título (generado por wasdjy-font)
└── xdph.conf               portal de capturas: token por defecto permitido
```

En el repo viven en `~/.local/share/wasdjy/.config/hypr/`; `install.sh` y `wasdjy-update` los copian a `~/.config/hypr/`.

---

## 3. Cómo arranca todo (`hyprland.lua`)

Es solo una lista de `require`. **El orden importa**:

| Orden | Módulo | Qué hace |
|---|---|---|
| 1 | `profile` | Lee el perfil y deja variables globales (ver §4) |
| 2 | `animations` | Curvas y animaciones |
| 3 | `autostart` | Programas al iniciar |
| 4 | `keyd` | Reasigna Alt/Super con keyd al arrancar |
| 5 | `theme` | Colores `THEME_*` (generado) |
| 6 | `decorations` | Bordes, huecos, redondeo; usa `THEME_*` y `GAPS` |
| 7 | `variables` | Apps por defecto y monitores |
| 8 | `environment` | Variables de entorno |
| 9 | `inputs` | Teclado, ratón, gestos |
| 10 | `binds` | Atajos |
| 11 | `misc` | Swallow, VRR, fondo plano |
| 12 | `monitors` | Pantallas |
| 13 | `windowrules` | Reglas de ventana y de capa |
| 14 | `workspaces` | Reglas de workspace |
| 15 | `desktopmode` | Layout por workspace, snap, y **carga hyprbars** |
| 16 | `user` | Tus cambios, al final para poder pisar lo anterior |

`config/util.lua` no está en la lista: lo importan los demás (`HOME`, `exists()`, `MACSHELL_DIR`, `TERMINAL_CLASSES`).

---

## 4. Perfiles (`config/profile.lua`)

Hay tres perfiles. Se guardan en `~/.local/state/desktop-profile` (lo escribe `wasdjy-config`, atajo Super+Shift+T, y recarga).

| Perfil | Qué es |
|---|---|
| `mac` | Modo Mac oscuro: barra macshell, hyprbars grises de 32 px con botones circulares a la izquierda, todos los workspaces flotantes |
| `mac-light` | Lo mismo en claro (se activa solo con un tema claro) |
| `default` | Modo Normal: barra Quickshell, hyprbars con el color del tema (28 px) con botones a la derecha, layout elegido en el menú |

Modo Normal con ventanas en tiling (las ventanas en tiling no llevan barra de título):

![Modo Normal en tiling](capturas/tiling.png)

Sin fichero de estado: `mac` si existe `quickshell/macshell/shell.qml`, si no `default`. Con `mac` sin macshell instalado se comporta como `default`.

`profile.lua` define **variables globales** que usan el resto de módulos:

| Global | Valor |
|---|---|
| `PROFILE` | `"mac"`, `"mac-light"` o `"default"` |
| `PROFILE_MAC` | `true` en `mac` y `mac-light` (si macshell existe) |
| `PROFILE_LIGHT` | `true` solo en `mac-light` |
| `CONTRAST` / `CONTRAST_UI` | "Aumentar contraste" activo (`1`/`ui` en `~/.local/state/increased-contrast`; `ui` = solo interfaz, bordes marcados solo en ventanas flotantes) |
| `GAPS` | `none`, `small` o `large` (`~/.local/state/gaps`, lo escribe `wasdjy-gaps`) |

Para que un perfil o ajuste cambie algo en `.lua`, el patrón es siempre `if PROFILE_MAC then … end`.

Los ficheros de estado de `~/.local/state/` son el canal entre scripts (`wasdjy-*`), Hyprland y Quickshell: los scripts escriben y hacen `hyprctl reload`.

---

## 5. Variables y apps (`config/variables.lua`)

Globales: `TERMINAL = "ghostty"`, `FILE_MANAGER = "dolphin"`, `EDITOR`, `CALCULATOR`, `NUM_WPM = 10` (workspaces por monitor), `MONITOR1`/`PRIMARY_MONITOR`, y `UWSM` (`true` si la sesión es "Hyprland (uwsm-managed)").

Las apps se lanzan con el prefijo `uwsm-app -- ` para que cada una viva en su propio scope de systemd.

---

## 6. Atajos (`config/binds.lua`)

Modificador principal: **Super**. Se enumeran con descripción (`{ description = "…" }`), y esa descripción es la que muestra la chuleta (Super+/).

**Detalles que conviene saber:**

- **AZERTY:** las teclas de número se ligan por código físico (`code:10`…`code:19`), no por el carácter, con `digitCode()`.
- **Workspaces por monitor:** `wsFor(i)` calcula `monitor.id * 10 + i`. Monitor 0 → 1..10, monitor 1 → 11..20…
- **`focusHere(id)`** trae el workspace al monitor actual aunque viva en otro.
- **`bindDigits(mods, fn, desc)`** crea un atajo por cada tecla 1–0; solo el primero lleva descripción.
- **`shellCmd(mac, own)`**: en Modo Mac llama a macshell (`qs -p …/macshell ipc call <mac>`) y, si falla, al comando normal.
- **`focusDir()`** y **Alt+Tab** suben la ventana (`bring_to_top`) si es flotante.
- **`moveSide()`** en un workspace scrolling intercambia columnas en vez de fusionar ventanas.

**Tabla de atajos principales** (la lista completa en `docs/keybindings.md` del repo):

| Atajo | Acción |
|---|---|
| Super+Return | Terminal |
| Super+Space | Buscar (Spotlight en Mac) / lanzador |
| Super+W | Cerrar ventana |
| Super+D | Flotante / tiling |
| Super+Alt+D | Ciclo de layout del workspace: tiling → flotante → scrolling |
| Super+H/J/K/L | Foco; con Shift mueve la ventana; con Alt redimensiona (50 px) |
| Super+1…0 | Ir al workspace; con Shift mover ventana; con Shift+Alt mover sin seguir |
| Super+Tab | Cambiar de monitor |
| Super+S / Shift+S | Scratchpad / enviar a él |
| Super+Shift+M | Maximizar |
| Super+M | Menú del sistema (Apariencia en Mac) |
| Super+T / Shift+T | Tema / Modo Mac-Normal |
| Super+A | Notificaciones |
| Super+Esc | Menú de apagado |
| Super+Ctrl+L | Bloquear |
| Super+Shift+P | Captura de zona |
| Super+B | Mostrar/ocultar barra (solo Modo Normal) |
| Super+C / V / X | Copiar / pegar / cortar universal (envía Ctrl+Insert, Shift+Insert, Ctrl+X) |

Teclas multimedia, volumen (`wpctl`) y brillo (`qs ipc call brightness`) usan `locked = true` (funcionan con pantalla bloqueada).

**Teclado físico:** `keyd.lua` y `/etc/keyd/thinkpad.conf` intercambian Alt/Super en el ThinkPad. Si un atajo con Super no llega, es keyd (ver memoria "keyd remap"): hay que mapearlo explícitamente en `config/keyd.lua`.

---

## 7. Modo escritorio (`config/desktopmode.lua`)

El fichero más largo (518 líneas) y el que más cosas hace.

### 7.1 Layout por workspace

Cada workspace es `tiling` (dwindle), `floating` o `scrolling`.

- Perfil `mac`: todos los numerados son flotantes. Los que tienen nombre (p. ej. `gaming`) son tiling.
- Perfil `default`: el layout base elegido en el menú (`DesktopSetDefaultLayout(nombre)`; por defecto tiling).
- Solo se guardan **las excepciones** a la base, una por línea `"<workspace> <layout>"`, en `desktop-exceptions-mac` o `desktop-workspaces-default`.
- Salida pública que leen Quickshell y macshell (dock, números, icono del layout): `desktop-workspaces` (flotantes) y `desktop-scrolling`.

### 7.2 Etiqueta `desktop`

Las ventanas que *nosotros* hacemos flotar llevan la etiqueta `desktop`. Así, al volver a tiling, no se tocan las que flotan por una regla (Dolphin, calculadora…).

### 7.3 Ajuste a pantalla

`fitOnScreen()` mete la ventana en el área útil del monitor (sin barras reservadas y dejando sitio a la barra de título) cada vez que cambia a flotante. Las ventanas nuevas ocupan el 65 % de la pantalla (`OPEN_SIZE`).

### 7.4 Snap tipo macOS

Al soltar una ventana arrastrada con el cursor en el borde:

| Dónde | Efecto |
|---|---|
| Borde izquierdo / derecho | Mitad de pantalla |
| Borde superior | Maximizar |
| Barra de título bajo la barra superior | Se recoloca debajo |

Cómo se detecta: no hay evento "fin de arrastre", así que hay dos vías:
- Con **Super**: se escucha el clic izquierdo sin consumirlo y se compara la posición de pulsar y soltar.
- Con la **barra de título**: hyprbars llama a `hyprctl eval 'DesktopSnap()'` (opción `on_drag_end`, parche local).

Funciones globales (llamables con `hyprctl eval`):

| Función | Para qué |
|---|---|
| `DesktopSnap()` | Aplica el snap al soltar |
| `DesktopUnsnap()` | Al empezar a arrastrar una ventana en mitad de pantalla, recupera su tamaño anterior |
| `DesktopSetDefaultLayout(name)` | Cambia el layout base (menú de Quickshell, solo Modo Normal) |

Mientras se arrastra, un temporizador (cada 16 ms, máximo 30 s) impide que el cursor suba a la barra superior.

### 7.5 Subir ventana al hacer clic

`raise()` sube las flotantes al pulsar. Con `follow_mouse = 1` pasar el ratón enfoca pero no sube. Las maximizadas se "desmaximizan y maximizan" para que las flotantes abiertas encima no queden detrás.

### 7.6 Minimizar

Mueve la ventana al workspace especial `special:minimized` sin seguirla; se recupera desde el dock.

### 7.7 Eventos (`hl.on`)

`workspace.created_early` (aplica layout), `window.open` (flota si el workspace es de escritorio), `window.move_to_workspace` (se adapta al destino), `window.update_state` (ajusta a pantalla), `window.close` (limpia el snap).

### 7.8 Carga de hyprbars

Al final del fichero: se carga el plugin y se configuran barra y botones por perfil. Todo eso está explicado en `GUIA-HYPRBARS.md`.

---

## 8. Reglas de ventana (`config/windowrules.lua`)

API: `hl.window_rule({ match = {…}, <efecto> = … })`. Los criterios `class`, `title`, `initial_title`, `xwayland`, `float`… son regex; `negative:` los invierte.

| Bloque | Qué hace |
|---|---|
| Genérica | Las flotantes recuerdan su tamaño (`persistent_size`) |
| Picture-in-Picture | Flotante, relación de aspecto fija, 25 % de pantalla, anclada |
| Juegos | Steam, gamescope y `content = game` van al workspace `gaming`, a pantalla completa y sin decoración |
| Apps | Calculadora, Dolphin (flota a 50×55 % cerca del cursor), lanzadores… |
| Opacidad | Firefox, terminales y reproductores en `1.0 override` |
| Utilidades flotantes | pavucontrol, blueman, nm-connection-editor, winetricks… |
| Ventanas de Quickshell | `Network` (560×660) y `Appearance` (720×560) centradas; coinciden por **título**, por eso no se traduce |
| Modales | Diálogos de abrir/guardar, portales, autenticación |
| `suppress-maximize-events` | Ignora las peticiones de maximizar de las apps |
| `fix-xwayland-drags` | Evita ventanas fantasma de XWayland |
| Regla de capa | Los menús macshell (`macshell-popup/center/spotlight/power`) sin animación de fade, porque parpadeaba la barra de título de hyprbars |

---

## 9. Aspecto (`config/decorations.lua`, `misc.lua`, `animations.lua`)

- **Borde:** 2 px, 4 px de redondeo (`rounding_power = 2`), degradado a 45° con `THEME_BORDER`, `resize_on_border` con 10 px extra de agarre.
- **Huecos** (`GAPS`): `none` 0/0, `small` 8/9 (por defecto), `large` 14/18.
- **Siempre:** ventanas opacas (opacidad 1), la inactiva se distingue oscureciéndola un 10 % (`dim_inactive`), **sin blur** (cuesta GPU y batería).
- **Modo Mac:** sin sombra ni dim de inactiva.
- **Contraste:** con `CONTRAST`, el borde pasa al color de texto del tema (activo) y al 60 % (inactivo). Con `CONTRAST_UI`, solo en ventanas flotantes.
- **Animaciones:** ventanas con *popin 90 %*, workspace especial deslizando arriba/abajo, **workspaces sin animación**, giro de borde desactivado.
- **`misc.lua`:** `enable_swallow` (el terminal se esconde al abrir una app desde él), VRR en modo 3, `direct_scanout = 2`, sin logo ni splash de Hyprland, `background_color` plano del tema, `allow_session_lock_restore` (si el bloqueo se cierra, se puede relanzar).

---

## 10. Entrada (`config/inputs.lua`)

- Teclado: `us`, variante `altgr-intl` (AltGr+a = á, AltGr+n = ñ), `caps:none`. Bloq Mayús → Ctrl lo hace keyd.
- Ratón: `accel_profile = "flat"`.
- Cursor: `enable_hyprcursor = false` para que se respete `XCURSOR_THEME=macOS`.
- Gestos del trackpad: 4 dedos horizontal = cambiar de workspace; 3 dedos abajo = cerrar, arriba = pantalla completa, izquierda = flotar.

---

## 11. Entorno y arranque

- **`environment.lua`:** lee las líneas `export K=V` de `~/.config/uwsm/env`, `env.d/gpu` (lo genera `install.sh` según la GPU) y `env.d/locale` (lo genera `wasdjy-welcome`). Así la sesión sin uwsm queda igual que con uwsm. Expande `$HOME`, `$PATH` y elimina entradas repetidas de `PATH` en cada recarga.
- **`autostart.lua`** (evento `hyprland.start`): `qs` (barra normal, fondo, lanzador, OSD, bloqueo, polkit), `hypridle`, `qs -p macshell` (solo Modo Mac), `hyprsunset`, y el historial del portapapeles (`wl-paste … | cliphist store`). Con uwsm no ejecuta `dbus-update-activation-environment`.

---

## 12. Servicios del escritorio

### hypridle (`hypridle.conf`)

| Tiempo | Acción |
|---|---|
| 150 s | Brillo al 10 % (`brightnessctl -c backlight`) |
| 300 s | Bloquear (`loginctl lock-session` → lo recoge Quickshell) |
| 330 s | Apagar pantalla (DPMS) |
| 900 s | Suspender |

Antes de dormir bloquea. `lock_cmd` intenta `qs ipc call lock lock`, y si no, `hyprlock`.

### hyprsunset (`hyprsunset.conf`)

Colores normales desde las 7:00; 4000 K desde las 21:00. El botón de la barra lo controla con `scripts/nightlight.sh`.

### hyprlock

Solo respaldo si Quickshell no está. Sus colores salen de `hyprlock-colors.conf`.

---

## 13. Comandos útiles

```bash
hyprctl reload                       # recarga la config (tras editar un .lua)
hyprctl dispatch 'hl.dsp.window.close()'   # ejecutar una acción
hyprctl eval 'DesktopSnap()'         # ejecutar Lua (funciones globales)
hyprctl clients                      # ventanas abiertas (class, title…)
hyprctl monitors                     # pantallas y su nombre
hyprctl workspaces                   # workspaces y su layout
hyprctl activewindow                 # datos de la ventana enfocada (para escribir reglas)
hyprctl configerrors                 # errores de la config
```

Desde un script o QML, los dispatchers van con `hl.dsp.*` (`Hypr.dispatch("hl.dsp.…")` en Quickshell), no con la sintaxis antigua `hyprctl dispatch workspace 2`.

---

## 14. Si algo falla

| Síntoma | Qué mirar |
|---|---|
| Sin barras de título | `hyprctl configerrors`; `pacman -Q wasdjy-hyprbars`; "version mismatch" → `sudo pacman -Syu` (ver `GUIA-HYPRBARS.md`) |
| Un atajo con Super no responde | keyd se traga Super: añadir mapeo explícito en `config/keyd.lua` |
| Un atajo hace otra cosa en Modo Mac | Mira `shellCmd()` en `binds.lua`: el comando de macshell tiene prioridad |
| Los colores no cambian | `config/theme.lua` es generado: usa `wasdjy-theme`, no lo edites |
| Una ventana flota y no debería (o al revés) | `desktopmode.lua`: mira el layout del workspace con `hyprctl workspaces` y las reglas de `windowrules.lua` |
| Tras editar, no cambia nada | `hyprctl reload`; si hay un error de Lua, `hyprctl configerrors` |
| Cambio que se pierde al actualizar | `install.sh` pisa los `.lua` salvo `user.lua`, `monitors.lua`, `variables.lua` e `inputs.lua`; pon lo tuyo en `user.lua` |
