# Guía de Quickshell (wasdjy)

Quickshell (`qs`) dibuja toda la interfaz: barra, lanzador, notificaciones, OSD, bloqueo, fondo de pantalla…
Está escrito en **QML**. Al guardar cualquier `.qml` de esta carpeta, `qs` se recarga solo.

El shell es `shell.qml` + `Bar.qml` + `modules/ components/ services/`.

---

## 1. Mapa rápido (¿dónde toco para…?)

| Quiero… | Archivo |
|---|---|
| Cambiar colores, tamaños, fuente, radios | `Theme.qml` (colores reales vienen de `~/.config/themes/current/theme.json`) |
| Mover/añadir/quitar módulos de la barra | `Bar.qml` |
| Cambiar qué hace un icono de la barra | `modules/Status.qml` (derecha), `modules/Center.qml` (reloj)… |
| Añadir una entrada a un menú del lanzador | `services/Launcher.qml` |
| Cambiar el aspecto del lanzador | `modules/LauncherWindow.qml` |
| Textos / traducciones | `i18n/es.json` (en el código los textos están en inglés: `I18n.tr("Text")`) |
| Un botón/slider reutilizable | `components/` |

### Vista general: la barra

Izquierda (`Workspaces`, `WorkspaceLayout`, botón ⏻ `BarIcon`, `Media`):

![Barra izquierda](capturas/barra-izquierda.png)

Centro (`Center`: reloj y fecha):

![Barra centro](capturas/barra-centro.png)

Derecha (`Status`: wifi, bluetooth, notificaciones, batería; `Tray` si hay iconos):

![Barra derecha](capturas/barra-derecha.png)

---

## 2. Estructura de carpetas

```
quickshell/
├── shell.qml          Punto de entrada: decide qué se crea
├── Theme.qml          Singleton: colores y tamaños
├── I18n.qml           Singleton: traducciones (tr) y formato de fecha
├── Bar.qml            La barra de UNA pantalla (izq / centro / der)
├── components/        Piezas reutilizables (sin lógica de negocio)
├── modules/           Cosas visibles: islas de la barra y ventanas
├── services/          Singletons con datos y lógica (audio, red, batería…)
├── scripts/           Scripts de shell usados por módulos/servicios
└── i18n/es.json       Traducciones
```

**Regla mental:** `services` = datos y lógica (no se ven) → `modules` = lo que se ve y usa los servicios → `components` = ladrillos que usan los módulos → `Theme` = estilo para todos.

---

## 3. Cómo arranca todo (`shell.qml`)

1. Se crea **una `Bar` por pantalla** (`Variants` sobre `Quickshell.screens`), solo si `TopBar.shown` (Super+B la oculta y la destruye).
2. Siempre: `Wallpaper`, `Osd`, `LauncherWindow`, `PolkitDialog`, `LockScreen`.
3. Las notificaciones las sirve wasdjy-bar: aquí no hay servidor.
4. Fuerza la creación de los singletons `Idle` y `Battery` aunque nadie los use (necesitan existir por su IPC y por el aviso de batería baja).

---

## 4. `Theme.qml` (singleton)

Se usa desde cualquier archivo como `Theme.accent`, `Theme.radius`…

- **Colores:** `bgSolid`, `surface`, `fg`, `muted`, `accent`, `accentDim`, `onAccent`, `frame`, `border`, `red`, `yellow`.
- **Medidas:** `font`, `fontSize` 13, `gap` 8, `radius` 10, `anim` 250 ms.
- **Fondos:** `wallpaper`, `desktopWallpaper`.
- **Utilidades:** `withAlpha(color, a)`, `wheelStep(v, d)` (paso de rueda 0–1; el volumen puede pasar de 1), `focusedScreen`.
- **IPC:** `qs ipc call theme reload` → relee `theme.json` y se recolorea todo (lo llama `wasdjy-theme`).

---

## 5. `components/` (ladrillos reutilizables)

| Componente | Qué es | Uso típico |
|---|---|---|
| `Drawer` | Fila que se desliza al pasar el ratón (como waybar drawer) | lo usa `Status` |
| `Slider` | Slider 0–1: arrastrar, clic, rueda. Señal `moved(v)` | OSD, mezclador |
| `TextButton` | Botón de texto (`primary` = color acento) | paneles, diálogos |

---

## 6. `services/` (datos y lógica; todos son singletons)

| Servicio | Qué hace | Datos clave |
|---|---|---|
| `Audio` | Salida de audio por defecto (Pipewire) | `volume`, `muted`, `icon`, `bluetooth`, `toggleMute()`, `setVolume()`, `step()` |
| `Battery` | Batería (UPower) + avisos al 15 % y 5 % con `notify-send` | `present`, `percent`, `charging`, `plugged` |
| `Brightness` | Brillo con `brightnessctl`; lee `/sys/class/backlight` (script `backlight-device`) | `available`, `percent`, `icon`, `raise/lower/set` |
| `Idle` | "Cafeína": inhibe hypridle con una ventana 1×1 invisible | `inhibited` (guarda en `$XDG_RUNTIME_DIR/qs-idle-inhibited`) |
| `Lock` | Lógica del bloqueo: verifica contraseña con **PAM** | `locked`, `password`, `checking`, `failed`, `attempts`, `capsLock` |
| `Launcher` | **Cerebro del lanzador**: modos, listas, qué pasa al elegir | `open`, `mode`, `items`, `toggle(mode)` |

### Modos del lanzador (`Launcher.qml`)

| `apps` | `power` | `menu` |
|---|---|---|
| ![apps](capturas/launcher-apps.png) | ![power](capturas/launcher-power.png) | ![menu](capturas/launcher-menu.png) |

`themes` (con pestañas Dark / Light / Font y paleta a la derecha de cada fila):

![themes](capturas/launcher-themes.png)

`keys` (chuleta de atajos) y `emoji`:

![keys](capturas/launcher-keys.png)
![emoji](capturas/launcher-emoji.png)

`apps` · `power` · `clipboard` · `emoji` · `profiles` · `themes` · `backgrounds` · `configs` · `keys` · `menu` · `style` · `themeTypes` · `fontSizes` · `gaps` · `layouts` · `dmenu`.
Cada modo define ancho, título, de dónde salen las filas (`items` o `proc`), pestañas, etc. **Para añadir un menú: añade una entrada en `modes` y su `IpcHandler`.**

---

## 7. `modules/` (lo que se ve)

### Islas de la barra
| Módulo | Función |
|---|---|
| `Workspaces` | Workspaces 1..10 de esta pantalla (id = monitor*10+n). Clic = ir, rueda = siguiente. Los de modo escritorio llevan el número en una cajita |
| `WorkspaceLayout` | Icono informativo del layout (tiling/flotante/scrolling). Super+Alt+D lo cicla |
| `Media` | Música MPRIS: clic pausa, rueda cambia canción. Solo si hay player |
| `Center` | Reloj + fecha; al pasar el ratón sale `Calendar` |
| `Calendar` | Mes (lunes primero); la rueda sobre el reloj cambia de mes |
| `Tray` | Bandeja del sistema; clic abre, clic derecho `TrayMenu` |
| `Status` | Isla derecha: red, bluetooth, notificaciones, batería; al hover se despliega (Drawer) cafeína, audio, brillo |
| `VolumeMixer` | Popup del volumen: salida y cada app |
| `BrightnessMenu` | Popup de brillo + luz nocturna |

### Ventanas / overlays

| Módulo | Función |
|---|---|
| `LauncherWindow` | Ventana del lanzador (la lógica está en `Launcher`). Teclas: ↑↓ / Ctrl+J/K / Tab, Enter, Esc |
| `Osd` | Aviso de volumen / micro / brillo (sustituye swayosd) |
| `Wallpaper` | Fondo en cada pantalla (sustituye hyprpaper) |
| `LockScreen` + `LockSurface` | Bloqueo de sesión Wayland; `LockSurface` dibuja hora, fecha, usuario y campo de contraseña |
| `PolkitDialog` | Pide contraseña para pkexec, montar discos… (sustituye hyprpolkitagent) |

---

## 8. `scripts/`

| Script | Qué hace |
|---|---|
| `backlight-device` | Imprime la ruta del panel en `/sys/class/backlight` (prioridad raw > platform > firmware). Vacío en sobremesa |
| `dmenu-qs` | dmenu hecho con Quickshell: opciones por stdin, elección por stdout. Flags `-p` prompt, `-P` contraseña, `-c` centrado. Usa un FIFO y llama a `qs ipc call launcher dmenu` |
| `wmenu` | Enlace a `dmenu-qs` (para `networkmanager_dmenu`, que solo reconoce ciertos lanzadores) |
| `webapp` | Crea/borra webapps (`.desktop` con `--app=URL` + icono). `--remove` para borrar. Pregunta con `dmenu-qs` |

### Código de los scripts

**`scripts/backlight-device`**

```bash
#!/bin/sh
# Backlit panel controlled by services/Brightness.qml: prints its path in /sys/class/backlight, or nothing if
# there is none (desktop). By type raw > platform > firmware, so a dead
# acpi_video0 isn't picked if there is intel_backlight.
for t in raw platform firmware; do
    for d in /sys/class/backlight/*; do
        [ -r "$d/brightness" ] && [ "$(cat "$d/type" 2>/dev/null)" = "$t" ] && { echo "$d"; exit; }
    done
done
```

**`scripts/dmenu-qs`**

```bash
#!/usr/bin/env bash
# dmenu made with Quickshell: reads options from stdin and writes the chosen one to
# stdout (exits with 1 if you cancel). Used by networkmanager_dmenu, bzmenu and webapp.
#
#   printf 'one\ntwo\n' | dmenu-qs -p "Pick"
#   dmenu-qs -P -p "Password" < /dev/null      (hides what you type)
#   dmenu-qs -c -p "URL" < /dev/null             (centered, not under the bar)
#
# networkmanager_dmenu only passes the prompt and the password option to the
# launchers it knows, so it is called through the "wmenu" link in
# this folder, which accepts the same options (-p, -P).

prompt=""
password=false
center=false
while [ $# -gt 0 ]; do
    case "$1" in
        -p | --prompt) prompt="$2"; shift ;;
        -P | --password) password=true ;;
        -c | --center) center=true ;;
    esac
    shift
done

dir=$(mktemp -d "${XDG_RUNTIME_DIR:-/tmp}/qs-dmenu.XXXXXX") || exit 1
trap 'rm -rf "$dir"' EXIT

cat > "$dir/items"
mkfifo "$dir/out"

qs ipc call launcher dmenu "$dir" "$prompt" "$password" "$center" >/dev/null || exit 1

# If Quickshell reloads or restarts while you wait, the new launcher doesn't
# know about this request and nobody would write to the fifo: after 10 min it is
# considered cancelled, so the script isn't left hanging forever
result=$(timeout 600 cat "$dir/out")
[ -n "$result" ] || exit 1
printf '%s\n' "$result"
```

**`scripts/webapp`**

```bash
#!/usr/bin/env bash
# Creates or removes webapps: a .desktop in ~/.local/share/applications that opens the
# site in its own browser window (--app=URL), with its icon in icons/.
# The questions go through the Quickshell launcher (dmenu-qs, in this folder).
# Called by the launcher's
# "Create webapp" and "Remove webapp" entries.
#
#   webapp            asks for name, URL and icon (URL of an image or the site's own)
#   webapp --remove   pick a webapp and delete it, with its icon

APPS="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
ICONS="$APPS/icons"
menu() { "$(dirname "$0")/dmenu-qs" -c -p "$1"; }
# Translation (see themelib.py): t "Text %1" arg
t() { python3 "$HOME/.local/share/wasdjy/lib/themelib.py" tr "$@"; }
say() { notify-send -a Webapps "$@"; }
fail() { say -u critical "$(t "Could not do it")" "$1"; exit 1; }

# Asks to choose "Yes, $1" versus "No"
confirm() {
	local yes
	yes=$(t "Yes, %1" "$1")
	[ "$(printf '%s\n%s\n' "$(t No)" "$yes" | menu "$(t "Are you sure?")")" = "$yes" ]
}

# Value of a key in a .desktop
field() { sed -n "s/^$2=//p" "$1" | head -n 1; }

# Downloads an image ($1) to $ICONS/$2.<ext> and prints the path; fails if it isn't one
fetch_icon() {
	local tmp ext
	tmp=$(mktemp) || return 1
	if curl -fsL --max-time 10 --max-filesize 5000000 -o "$tmp" -- "$1"; then
		case $(file -b --mime-type "$tmp") in
			image/png) ext=png ;;
			image/svg+xml) ext=svg ;;
			image/jpeg) ext=jpg ;;
			image/x-icon | image/vnd.microsoft.icon) ext=ico ;;
		esac
	fi
	if [ -z "$ext" ]; then
		rm -f "$tmp"
		return 1
	fi
	mkdir -p "$ICONS"
	chmod 644 "$tmp"
	mv "$tmp" "$ICONS/$2.$ext" && printf '%s\n' "$ICONS/$2.$ext"
}

remove() {
	local files=() names=() f choice i
	for f in "$APPS"/*.desktop; do
		grep -q -- '--app=' "$f" 2>/dev/null || continue
		files+=("$f")
		names+=("$(field "$f" Name)")
	done
	[ ${#files[@]} -gt 0 ] || fail "$(t "There are no webapps")"
	choice=$(printf '%s\n' "${names[@]}" | menu "$(t "Remove webapp")") || exit 0
	for i in "${!names[@]}"; do
		[ "${names[$i]}" = "$choice" ] || continue
		confirm "$(t "delete %1" "$choice")" || exit 0
		f=$(field "${files[$i]}" Icon)
		# The icon is only deleted if it's one of ours
		case $f in "$ICONS"/*) rm -f -- "$f" ;; esac
		rm -f -- "${files[$i]}"
		say "$(t "Webapp deleted")" "$choice"
		exit 0
	done
	fail "$(t "There is no webapp “%1”" "$choice")"
}

create() {
	local name url icon slug host browser file arg dirs d
	name=$(menu "$(t "Webapp name")" </dev/null) || exit 0
	name=$(printf '%s' "$name" | tr -d '[:cntrl:]' | sed 's/^ *//; s/ *$//')
	[ -n "$name" ] || fail "$(t "The name is empty")"

	url=$(menu "$(t "URL (e.g. youtube.com)")" </dev/null) || exit 0
	[[ $url =~ ^[[:alpha:]]+:// ]] || url="https://$url"  # no scheme: https:// by default
	[[ $url =~ ^https?://[^/[:space:]]+[^[:space:][:cntrl:]]*$ ]] || fail "$(t "Invalid URL")"
	host=${url#*://}
	host=${host%%[/?#]*}
	host=${host##*@}

	# File name: only [a-z0-9-], so it can't contain / or ..
	slug=$(printf '%s' "$name" | iconv -f utf-8 -t ascii//TRANSLIT 2>/dev/null | tr '[:upper:]' '[:lower:]' |
		sed 's/[^a-z0-9]\+/-/g; s/^-//; s/-$//')
	[ -n "$slug" ] || fail "$(t "The name needs at least one letter or number")"
	file="$APPS/$slug.desktop"
	if [ -e "$file" ]; then
		grep -q -- '--app=' "$file" || fail "$(t "There is already an application called %1" "$slug.desktop")"
		confirm "$(t "replace “%1”" "$(field "$file" Name)")" || exit 0
	fi
	# One with the same name in the system would be hidden by this one
	IFS=: read -ra dirs <<<"${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
	for d in "${dirs[@]}"; do
		[ -e "$d/applications/$slug.desktop" ] && fail "$(t "There is already a system application called %1" "$slug.desktop")"
	done

	# Browser: the one the usual webapps use or, if not, another Chromium
	for browser in brave chromium google-chrome-stable ""; do
		[ -n "$browser" ] && command -v "$browser" >/dev/null && break
	done
	[ -n "$browser" ] || fail "$(t "Brave or Chromium is needed")"

	icon=$(printf '%s\n' "$(t "Automatic (the site's favicon)")" | menu "$(t "Icon URL (png, svg…)")") || exit 0
	[[ $icon =~ ^https?:// ]] || icon=""
	rm -f -- "$ICONS/$slug".{png,svg,jpg,ico}
	icon=$({ [ -n "$icon" ] && fetch_icon "$icon" "$slug"; } ||
		fetch_icon "${url%%://*}://$host/apple-touch-icon.png" "$slug" ||
		fetch_icon "${url%%://*}://$host/favicon.ico" "$slug" || echo web-browser)

	# Exec per the desktop-entry spec: inside quotes
	# \ " ` $ are escaped with \, and then, being a string-type value, each \ is doubled; % becomes %%
	arg=$(printf '%s' "$url" | sed 's/[\\"`$]/\\&/g; s/\\/\\\\/g; s/%/%%/g')
	mkdir -p "$APPS"
	cat >"$file" <<-EOF
		[Desktop Entry]
		Name=${name//\\/\\\\}
		Comment=${name//\\/\\\\}
		Exec=$browser --new-window --ozone-platform=wayland --app="$arg"
		Icon=$icon
		Terminal=false
		Type=Application
		StartupNotify=true
	EOF
	say -i "$icon" "$(t "Webapp created")" "$(t "%1 is now in the launcher" "$name")"
}

case $1 in
	--remove) remove ;;
	"") create ;;
	*) echo "$(t "Usage: %1" "webapp [--remove]")" >&2; exit 2 ;;
esac
```

`wmenu` es un enlace a `dmenu-qs` (mismo código).

---

## 9. Comandos IPC (`qs ipc call <target> <función>`)

Los atajos de Hyprland usan estos comandos.

| Target | Funciones |
|---|---|
| `launcher` | `apps`, `appsFloat`, `power`, `clipboard`, `emoji`, `profiles`, `themes`, `backgrounds`, `configs`, `keys`, `menu`, `style`, `close`, `dmenu` |
| `bar` | `toggle` (mostrar/ocultar), `background` |
| `brightness` | `up`, `down` |
| `idle` | `toggle`, `get` |
| `lock` | `lock` (sin forma de desbloquear desde fuera, solo contraseña) |
| `theme` | `reload` |

---

## 10. Patrones QML que verás en todo el código

- **Singleton:** `pragma Singleton` + `Singleton { … }` → global (`Audio.volume`).
- **Binding declarativo:** `readonly property x: expresión` se recalcula solo.
- **`Process`:** ejecuta comandos (`command: [...]`), a menudo con `StdioCollector` para leer su salida.
- **`FileView`:** lee/vigila ficheros (tema, estados).
- **`IpcHandler`:** expone funciones a `qs ipc call`.
- **`LazyLoader`:** crea el componente solo cuando `active` es true.
- **`Variants`:** una instancia por elemento (una barra por pantalla).
- **`PanelWindow` / `PopupWindow`:** ventanas layer-shell (barra, overlays) y emergentes.
- **Textos:** siempre `I18n.tr("English text %1", x)`.

## 11. Flujo típico (ejemplo: volumen)

`Pipewire` → `services/Audio` → `modules/Status` (icono + rueda) → clic abre `VolumeMixer` (BarPopup + SliderRow) → cambio dispara `Osd` → todos usan `Theme` y `I18n`.
