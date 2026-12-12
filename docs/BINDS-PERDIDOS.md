# Binds perdidos al quitar el lanzador y los menús de Quickshell

Se eliminaron `modules/LauncherWindow.qml` y casi todo `services/Launcher.qml`
(queda solo `binDir`, `lines`, `rows` y `launch`, que usan el Dock y el Welcome).
Backup del Launcher.qml original: está en git (`git log -- .config/quickshell/services/Launcher.qml`).

## Binds eliminados

| Bind | Hacía | Comando que tenía |
|---|---|---|
| Super+Shift+Space | Lanzador de apps (Quickshell) | `qs ipc call launcher apps` |
| Super+Alt+Space | Lanzador de apps, abre flotante | `qs ipc call launcher appsFloat` |
| Super+Ctrl+V | Portapapeles (cliphist) | `qs ipc call launcher clipboard` |
| Super+. | Emojis | `qs ipc call launcher emoji` |
| Super+T | Tema de color | `qs ipc call launcher themes` |
| Super+Shift+T | Config / cambio Mac Mode ↔ Normal Mode | `qs ipc call launcher configs` |
| Super+Ctrl+B | Elegir fondo de pantalla | `qs ipc call launcher backgrounds` |
| Super+/ | Chuleta de atajos | `qs ipc call launcher keys` |
| Super+M (perfil default) | Menú de sistema (update, doctor, estilo, fuente, power…) | `qs ipc call launcher menu` |
| Super+Esc (perfil default) | Menú de apagado | `qs ipc call launcher power` |
| Super+B (perfil default) | Mostrar / ocultar la barra (ya no hacía nada visible) | `qs ipc call bar toggle` |

## Se mantienen

- Super+Space: lanzador de wasdjy-bar.
- Perfil mac: Super+Space (Spotlight), Super+Esc (power), Super+M (Appearance), Super+A.
- Super+Ctrl+Shift+B: siguiente fondo (`wasdjy-background --next`).

## Cómo hacer lo perdido desde terminal

- Tema: `wasdjy-theme --list` y `wasdjy-theme <nombre>`
- Fuente / tamaño: `wasdjy-font`, `wasdjy-font --sizes`
- Gaps: `wasdjy-gaps --list`
- Fondo: `wasdjy-background` (lista), `wasdjy-background <fichero>`, `--next`
- Modo Mac / Normal: `wasdjy-config --list` y `wasdjy-config <opción>`
- Contraste: `wasdjy-contrast cycle`
- Actualizar / diagnóstico: `wasdjy-update`, `wasdjy-doctor`
- Portapapeles: `cliphist list | …` (sigue guardándose, solo falta la interfaz)

## Efectos colaterales (código que quedó huérfano, sin tocar)

- `scripts/dmenu-qs`, `scripts/wmenu`, `scripts/webapp` y `networkmanager-dmenu/config.ini`
  hablaban con el lanzador (`ipc call launcher dmenu`): ya no funcionan.
  Afecta a: botón wifi/bluetooth del asistente Welcome (`Net.wifiMenu`/`bluetoothMenu`)
  y a crear webapps.
- macshell: el botón Bluetooth y «perfiles» (`onOpenProfiles`) usan ese mismo lanzador.
- `services/TopBar.qml`: su IPC `bar` sigue existiendo pero ya nadie lo llama.
- `GUIA.md` / `docs/launcher.md` siguen describiendo el lanzador.
