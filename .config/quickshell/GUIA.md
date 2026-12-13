# Guía de Quickshell (wasdjy)

Un solo proceso `qs` dibuja toda la interfaz. Está escrito en **QML** y se recarga solo al guardar un `.qml`.

Tiene dos partes, de dos repos distintos, que acaban juntas en `~/.config/quickshell`:

- **Este repo**: fondo de pantalla, OSD, bloqueo, diálogo de polkit y avisos de batería.
- **[wasdjy-bar](https://github.com/artiimor/wasdjy-bar)**: barra, lanzador, paneles y notificaciones.
  `bin/wasdjy-bar-sync` lo clona en `~/.local/share/wasdjy-bar` y copia sus archivos aquí (su `shell.qml`
  pasa a ser `Bar.qml`).

---

## 1. Mapa rápido (¿dónde toco para…?)

| Quiero… | Dónde |
|---|---|
| Colores, fuente, radios | `Theme.qml` (los colores vienen de `~/.config/themes/current/theme.json`) |
| Barra, lanzador, paneles, notificaciones | el clon `~/.local/share/wasdjy-bar`, luego `wasdjy-bar-sync --no-pull` |
| OSD, bloqueo, polkit, fondo | `modules/` |
| Textos / traducciones (solo lo de este repo) | `i18n/es.json` (en el código, en inglés: `I18n.tr("Text")`) |

Lo que venga de la barra no se edita en `~/.config/quickshell`: la próxima sincronización lo pisa.

---

## 2. Qué hay de este repo

```
quickshell/
├── shell.qml        Punto de entrada: decide qué se crea
├── Theme.qml        Singleton: colores y tamaños
├── I18n.qml         Singleton: traducciones (tr) y formato de fecha
├── components/      Slider, TextButton
├── modules/         Wallpaper, Osd, LockScreen + LockSurface, PolkitDialog
├── services/        Battery, Brightness, Idle, Lock, SinkAudio
├── scripts/         backlight-device (y dmenu-qs, wmenu, webapp: rotos, ver docs/BINDS-PERDIDOS.md)
└── i18n/es.json
```

`shell.qml` carga `Bar.qml` con un `LazyLoader` (si la sincronización falló, el resto arranca igual), el fondo,
el OSD, el diálogo de polkit y el bloqueo, y crea los singletons `Idle` y `Battery`, que nadie más usa.
Las notificaciones las sirve la barra: aquí no puede arrancar otro servidor.

## 3. `Theme.qml`

Se usa desde cualquier archivo como `Theme.accent`, `Theme.radius`…

- **Colores:** `bgSolid`, `surface`, `fg`, `muted`, `accent`, `accentDim`, `onAccent`, `frame`, `border`, `red`, `yellow`.
- **Medidas:** `font`, `fontSize` 13, `gap` 8, `radius` 10, `anim` 250 ms.
- **Fondos:** `wallpaper`, `desktopWallpaper`.
- **Utilidades:** `withAlpha(color, a)`, `wheelStep(v, d)`, `focusedScreen`.

La barra tiene su propio tema (`config/Theme.qml`), que lee `ui` del mismo `theme.json`.

## 4. `services/`

| Servicio | Qué hace |
|---|---|
| `SinkAudio` | Volumen, silencio e icono de la salida por defecto, para el OSD |
| `Battery` | Batería (UPower) y avisos al 15 % y 5 % con `notify-send` |
| `Brightness` | Brillo con `brightnessctl`; busca el panel con `scripts/backlight-device` |
| `Idle` | "Cafeína": inhibe hypridle con una ventana 1×1 invisible |
| `Lock` | Bloqueo: verifica la contraseña con PAM |

## 5. Comandos IPC (`qs ipc call <target> <función>`)

| Target | Funciones | Quién lo usa |
|---|---|---|
| `panel` | `toggle <nombre>` (`launcher`, `themes`, `audio`, `wifi`, `bluetooth`, `bright`, `notification`) | binds (Super+Space, Super+T) |
| `theme` | `reload` | `wasdjy-theme` |
| `bartheme` | `reload` | `wasdjy-theme` |
| `brightness` | `up`, `down` | teclas de brillo |
| `lock` | `lock` | hypridle, `loginctl lock-session` |
| `idle` | `toggle`, `get` | a mano |

## 6. Patrones QML

- **Singleton:** `pragma Singleton` + `Singleton { … }`. Nada de llaves en los comentarios antes del `pragma`.
- **`Process`:** ejecuta comandos, a menudo con `StdioCollector` para leer su salida.
- **`FileView`:** lee y vigila ficheros (tema, estados).
- **`IpcHandler`:** expone funciones a `qs ipc call`.
- **`LazyLoader`:** crea el componente solo cuando `active` es true.
- **Textos:** siempre `I18n.tr("English text %1", x)`.
