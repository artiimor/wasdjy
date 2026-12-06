# Guía de macshell (wasdjy)

**macshell** es el shell de Quickshell del **Modo Mac**: barra superior estilo macOS, Spotlight, menú de apagado, centro de notificaciones y ventanas de ajustes. Vive en `~/.config/quickshell/macshell/` y se ejecuta como una instancia aparte de `qs`.

Guías relacionadas: `../GUIA.md` (Quickshell en general, con una sección corta sobre macshell), `../../hypr/GUIA.md` (Hyprland) y `../../hypr/GUIA-HYPRBARS.md` (barras de título).

![Modo Mac](capturas/modo-mac.png)

La versión clara (`mac-light`):

![Modo Mac claro](capturas/modo-mac-light.png)

---

## 1. Mapa rápido (¿dónde toco para…?)

| Quiero… | Archivo |
|---|---|
| Añadir o quitar botones de la barra | `shell.qml` (`RowLayout { id: barRow }`) |
| Cambiar los workspaces o el nombre de la app en la barra | `HyprLeft.qml` |
| Cambiar colores, radios, tiempos | `Theme.qml` |
| Añadir un popup de la barra | `shell.qml` (`popLoader` y un `Component`) + un panel nuevo |
| Cambiar el Spotlight (apps, calculadora, archivos) | `Spotlight.qml` |
| Cambiar el menú de apagar | `PowerMenu.qml` |
| Cambiar el centro de notificaciones o las tarjetas | `NotificationCenter.qml`, `Card.qml` |
| Datos del sistema (brillo, wifi, luz nocturna, memoria…) | `Sys.qml` |
| Ajustes de aspecto (tema, fondo, fuente, huecos, contraste) | `AppearanceSettings.qml` |
| Iconos vectoriales | `Glyph.qml` |
| Textos y traducciones | `I18n.qml` + `i18n/<idioma>.json` |

---

## 2. Cuándo se usa y cómo arranca

1. El perfil `mac` o `mac-light` (`~/.local/state/desktop-profile`, lo escribe `wasdjy-config`) activa el Modo Mac.
2. `config/autostart.lua` lanza **dos** instancias: `qs` (shell raíz) y `qs -p ~/.config/quickshell/macshell`.
3. En Modo Mac, el shell raíz arranca **solo lo común**: fondo, dock, lanzador, OSD, polkit, bloqueo, batería e inactividad. La **barra y las notificaciones** las pone macshell. Por eso ningún componente raíz debe registrar el servidor de notificaciones en Modo Mac: se lo quitaría a macshell.
4. Los atajos de Hyprland (`binds.lua`, función `shellCmd`) llaman a macshell por IPC y, si falla, al equivalente normal.

---

## 3. Estructura de carpetas

```
macshell/
├── shell.qml            raíz: estado compartido, IPC, notificaciones, barra, popups
├── Theme.qml            singleton de estilo (copia propia, no es la del shell raíz)
├── I18n.qml + i18n/     traducciones (copia idéntica a la del shell raíz)
├── Sys.qml              singleton de datos del sistema
├── HyprLeft.qml         mitad izquierda de la barra
├── BarButton / CCIcon / ClipIcon / BatteryIcon / Glyph      barra e iconos
├── ControlCenter / WifiPanel / BatteryPanel / SoundPanel
│   DisplayPanel / ClipboardPanel / SystemPanel / TrayMenu   popups de la barra
├── OverlayWindow / Spotlight / PowerMenu                    overlays a pantalla completa
├── NotificationCenter / Card                                notificaciones
├── AppearanceSettings / NetworkSettings                     ventanas de ajustes
└── Tile / Toggle / Switch / Slider / PillButton / MenuRow
    Divider / SectionLabel / PasswordField / StateList       piezas de UI
```

Los scripts auxiliares (`backlight-device`, `nightlight.sh`…) están en `../scripts/`, compartidos con el shell normal.

---

## 4. `shell.qml`: el estado compartido

`ShellRoot` guarda el estado que todo lee:

| Propiedad | Para qué |
|---|---|
| `popupKind` | Popup abierto: `""`, `cc`, `wifi`, `battery`, `clip`, `sound`, `display`, `system` o `tray` |
| `popupItem` | `SystemTrayItem` cuando `popupKind` es `tray` |
| `popupRight` | Distancia del popup al borde derecho (se alinea con el botón) |
| `centerOpen` | Centro de notificaciones abierto |
| `dnd` | No molestar |
| `popups` | Notificaciones mostradas como banners (máximo 4) |

Funciones: `openPopup(kind, button, item)`, `togglePopup(...)`, `closeAll()`, `toggleCenter()`, `clearNotifications()`, `openNetwork()`, `openAppearance()`.

Reglas del estado:
- Abrir un popup cierra el centro de notificaciones y viceversa.
- Abrir el centro vacía los banners (`onCenterOpenChanged`).
- Con el popup `system` abierto, `Sys.statsFast` pasa a `true` (memoria y temperatura se refrescan más a menudo).

---

## 5. La barra y sus ventanas

Cada ventana es una `PanelWindow` de layer-shell con un `namespace` propio (Hyprland puede aplicarles reglas, ver §10).

| Namespace | Qué es |
|---|---|
| `macshell-bar` | La barra (26 px + 12 de margen de tolerancia) |
| `macshell-workspaces` | Píldora con los workspaces, visible solo cuando la barra está oculta |
| `macshell-catcher` | Capa invisible que cubre la pantalla (menos la barra) para cerrar popups al hacer clic fuera |
| `macshell-popup` | Ventana de los popups de la barra |
| `macshell-notify` | Banners de notificación |
| `macshell-center` | Centro de notificaciones (calendario + lista) |
| `macshell-spotlight` | Spotlight |
| `macshell-power` | Menú de apagado |

### Autoocultado

Por defecto la barra se oculta como el Dock. Aparece cuando el ratón reposa **250 ms** en el borde superior y se esconde **400 ms** después de salir. Se queda fija si hay un popup o el centro abierto.

- Oculta, su máscara solo captura una franja de 2 px; el resto deja pasar el ratón.
- Con la barra oculta no reserva espacio (`exclusiveZone = -1`); si está siempre visible, reserva 26 px.
- Se elige en *Ajustes de aspecto* y se guarda en `~/.local/state/macshell-bar` (`auto` o `always`). `Theme.barAutohide` lo lee.
- Capa `Top`: las ventanas a pantalla completa la tapan.

### Contenido de la barra

- **Izquierda:** `HyprLeft`: workspaces 1–5 del monitor y, en negrita, el nombre de la app enfocada.
- **Derecha, de izquierda a derecha:** iconos de la bandeja del sistema (`SystemTray`), *Now Playing* (MPRIS, solo con reproductor: clic = pausa, rueda = canción siguiente/anterior), cafeína (solo mientras está activa), y después: **System**, portapapeles, Bluetooth (clic: `bzmenu`; clic derecho: encender/apagar; solo si hay adaptador), wifi, pantalla (brillo), sonido (clic derecho: silenciar), batería, Centro de control, búsqueda (abre Spotlight) y, al final, fecha y hora (abre el centro de notificaciones).

![Barra, izquierda](capturas/barra-izquierda.png)

![Barra, derecha](capturas/barra-derecha.png)

### `HyprLeft.qml`

- Los ids de workspace son `monitor * 10 + n` (igual que `wsFor` en `binds.lua`).
- Si el workspace es **flotante**, el número va dentro de una cajita redondeada; si es tiling, solo el número. Lo decide leyendo `desktop-workspaces` y `desktop-scrolling` (escritos por `desktopmode.lua`) con `StateList`.
- Los workspaces con nombre (p. ej. `gaming`) se buscan por nombre porque sus ids son negativos.

---

## 6. Popups de la barra

`popWin` muestra el componente que toca según `popupKind` mediante un `Loader`:

| `popupKind` | Componente | Contenido |
|---|---|---|
| `cc` | `ControlCenter` | Wifi, Bluetooth, No molestar, Night Shift, Keep Awake (cafeína), Increase Contrast, brillo, volumen y "Appearance Settings…" |
| `wifi` | `WifiPanel` | Redes; "Network Settings…" abre `NetworkSettings` |
| `battery` | `BatteryPanel` | Estado y tiempo restante, Energy Mode (Low Power / Balanced / Performance) |
| `sound` | `SoundPanel` | Volumen y salida (Output) |
| `display` | `DisplayPanel` | Brillo y Night Shift |
| `clip` | `ClipboardPanel` | Historial (`cliphist`) |
| `system` | `SystemPanel` | Memoria, temperatura, perfil de energía, **Update, Doctor, Install apps**, Welcome, Appearance y apagado |
| `tray` | `TrayMenu` | Menú de un icono de la bandeja |

![Popup System](capturas/popup-system.png)

`SystemPanel` lanza `wasdjy-update`, `wasdjy-doctor` y `wasdjy-apps` en una terminal con la señal `runInTerminal(script)`.

**Añadir un popup nuevo:**
1. Crea `MiPanel.qml` (un `ColumnLayout` con `implicitWidth`).
2. Declara su `Component` junto a los demás (`wifiComp`, `clipComp`…) en `shell.qml` y enlázalo en el `Loader`.
3. Añade un `BarButton` que haga `root.togglePopup("mipanel", button)` y el nombre a la lista de `popupKind` y a la de `IpcHandler bar.open`.
4. Si necesita cerrarse, emite `done()` y conéctalo a `root.closeAll()`.

---

## 7. Overlays: `OverlayWindow`, Spotlight y PowerMenu

`OverlayWindow` es la base: ventana a pantalla completa con una **tarjeta centrada** que aparece con fade y escala. Propiedades: `open`, `fadeMs` (140), `scaleMs` (160), `closedScale` (0,97), `dim` (oscurece el escritorio). Señal `shown()` tras cada `show()`. Hacer clic fuera cierra. Los hijos van dentro de `card`.

### Spotlight (`Super+Space`)

![Spotlight](capturas/spotlight.png)

- **Apps** (`DesktopEntries`): puntuación por nombre exacto (100), prefijo (90), inicio de palabra (70) e **iniciales** (`vsc` → Visual Studio Code).
- **Calculadora**: `qalc` evalúa la consulta y muestra el resultado.
- **Archivos**: `fd` en `$HOME`.
- Tarjeta de 680 px de ancho, a un 22 % de la altura de la pantalla; la altura crece con los resultados (máximo 440 px de lista).

### PowerMenu (`Super+Esc`)

Cinco botones redondos: Lock, Sleep, Log Out, Restart, Shut Down. Flechas o Tab para moverse, Enter para elegir, Esc para cerrar. Cierre de sesión: `uwsm stop` si hay uwsm, si no `loginctl terminate-session`. Dim 0,35.

---

## 8. Notificaciones

- `NotificationServer` en `shell.qml` (con `keepOnReload`, acciones, imágenes, hipervínculos y persistencia).
- Cada notificación se marca como `tracked`, se le pone hora (`Theme.stamp`) y se muestra como banner (hasta 4), salvo con el centro abierto o con *No molestar* (las **críticas** siempre salen).
- `NotificationCenter`: panel derecho con calendario y lista, capa `Overlay`, margen superior = altura de la barra + 4.
- `Card`: la tarjeta de cada notificación (usada en banners y en el centro).
- `Theme.popupTimeout`: 5 s.

---

## 9. `Theme.qml`, `Sys.qml` e `I18n.qml`

### Theme (singleton)

No es la del shell raíz: macshell tiene la suya, con estilo macOS.

- **Observa** (`FileView` con `watchChanges`) tres ficheros de `~/.local/state/`, así que cambian sin reiniciar macshell:

  | Fichero | Propiedad | Valores |
  |---|---|---|
  | `desktop-profile` | `light` | `mac-light` → claro |
  | `increased-contrast` | `contrast`, `contrastMode` | `1`, `ui`, `0` |
  | `macshell-bar` / `dock-autohide` | `barAutohide` / `dockAutohide` | `always` o auto |

- **Colores** (`panel`, `overlay`, `window`, `card`, `border`, `text`, `dim`, `accent`, `red`…): cada uno con variante clara y oscura, y más marcados con contraste.
- Medidas: `radius` 16, `width` 360.
- `locale` y fechas siguen `Qt.locale()`.

### Sys (singleton)

Todo el estado del sistema que usan la barra y los popups:

| Área | Fuente |
|---|---|
| Wifi / cable | `Quickshell.Networking` |
| Bluetooth | `Quickshell.Bluetooth` |
| Audio | `Quickshell.Services.Pipewire` |
| Reproductor | MPRIS |
| Batería y perfil de energía | `UPower` y `PowerProfiles` |
| Brillo | `scripts/backlight-device` + `brightnessctl` |
| Luz nocturna | `scripts/nightlight.sh` |
| Cafeína | `qs ipc call idle toggle/get` |
| Memoria y temperatura | un `sh -c` periódico (más rápido con `statsFast`) |

### I18n

Textos siempre `I18n.tr("English text %1", x)`; traducción en `i18n/<idioma>.json`. Es una **copia idéntica** de la del shell raíz (cada una con su `i18n/`): si cambias una, cambia la otra. No se traduce lo que lee otro programa (por ejemplo el título `Appearance` de la ventana, que usa una regla de Hyprland).

---

## 10. Ventanas de ajustes y reglas de Hyprland

`AppearanceSettings` (título `Appearance`) y `NetworkSettings` (título `Network`) son `FloatingWindow`: ventanas normales que Hyprland maneja con reglas de `windowrules.lua`.

| Ventana | Regla |
|---|---|
| `Appearance` | flotante, 720×560, centrada |
| `Network` | flotante, 560×660, centrada |

![Ventana Appearance](capturas/appearance.png)

Se abren con `LazyLoader` (`netLoader`, `appearanceLoader`) y, si ya estaban abiertas en otro workspace, se **recrean** para que aparezcan donde estás. `AppearanceSettings` cambia el modo (Mac/Normal), tema, fondo, fuente y tamaño, huecos y contraste llamando a los scripts `wasdjy-*` de `~/.local/share/wasdjy/bin`.

Reglas de **capa** relacionadas: `macshell-popup`, `macshell-center`, `macshell-spotlight` y `macshell-power` van sin animación de fade (`windowrules.lua`), porque Hyprland no dibujaba lo que había debajo mientras la capa se desvanecía y parpadeaba la barra de título de hyprbars.

---

## 11. Comandos IPC

Se llaman con `qs -p ~/.config/quickshell/macshell ipc call <target> <función>`.

| Target | Funciones |
|---|---|
| `center` | `toggle`, `open`, `close`, `clear` |
| `bar` | `open <kind>` (`cc`, `wifi`, `battery`, `clip`, `sound`, `display`, `system`; `tray` no se admite), `close` |
| `spotlight` | `toggle`, `open`, `close`, `search <texto>` |
| `power` | `toggle`, `open`, `close` |
| `network` | `open`, `close` |
| `appearance` | `open`, `close` |

Los atajos que las usan: Super+Space (`spotlight toggle`), Super+Esc (`power toggle`), Super+A (`center toggle`) y Super+M (`appearance open`).

Sin `-p`, `qs ipc call` se dirige a la instancia raíz (por eso los comandos de macshell llevan `-p`).

---

## 12. Patrones y trucos

- **Singleton compartido:** `Theme.light`, `Sys.volume`, etc. Cualquier archivo los lee sin importar nada.
- **`StateList`:** lee un fichero de `~/.local/state/` como lista de líneas y se actualiza solo (`lines`).
- **`LazyLoader`:** las ventanas pesadas (Network, Appearance) solo existen mientras se usan.
- **`Process` + `StdioCollector`:** ejecutar un comando y leer su salida.
- **`Glyph`:** iconos vectoriales dibujados en QML (`name: "pause"`, `color`…), sin fuentes ni imágenes.
- **Máscara de entrada:** la barra oculta usa `mask: Region { item: … }` para que solo una franja capture el ratón.
- **Textos:** siempre `I18n.tr(...)`, en inglés.
- Al guardar un `.qml`, `qs` recarga solo.

---

## 13. Si algo falla

| Síntoma | Qué mirar |
|---|---|
| No aparece la barra | `pgrep -af macshell`; ¿perfil `mac`? `cat ~/.local/state/desktop-profile`; lanzar a mano `qs -p ~/.config/quickshell/macshell` y leer los errores |
| No salen notificaciones | Otro servidor de notificaciones registrado antes (el shell raíz o `mako`/`swaync`): macshell debe ser el único |
| La barra no se oculta o no reserva sitio | `~/.local/state/macshell-bar` (`always` reserva 26 px) |
| Spotlight no calcula | Falta `qalc` (paquete `libqalculate`) |
| Spotlight no encuentra archivos | Falta `fd` |
| El atajo abre la versión normal y no la de macshell | macshell no está corriendo: `shellCmd()` cae al comando normal si el IPC falla |
| Una traducción no aparece | Está en una sola de las dos copias de `i18n/` |
| Colores claros u oscuros mal | `Theme.light` depende solo de `desktop-profile`; comprueba que dice `mac-light` |
