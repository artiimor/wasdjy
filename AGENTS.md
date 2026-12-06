# AGENTS.md

## El proyecto

**wasdjy**: distro (sobre Arch o CachyOS) de un escritorio Linux (CachyOS/Arch) riceado sobre **Hyprland**. El objetivo es una
configuración bonita, **usable y práctica**: minimalista, sin ruido visual ni opciones de más,
que no sature. Ante la duda, menos.

Piezas principales:

| Ruta | Qué es |
|---|---|
| `.config/hypr/` | Hyprland con config en **Lua** (`hyprland.lua` + `config/*.lua`) y parches locales de hyprbars (`hyprbars-*.patch`) |
| `.config/quickshell/` | Barra, lanzador, notificaciones y bloqueo (QML). `Theme.qml` es el singleton de estilo. `macshell/`: barra y Spotlight del Modo Mac |
| `bin/` | Scripts `wasdjy-theme`, `wasdjy-config`, `wasdjy-background`, `wasdjy-font` (fuente y tamaño de la terminal), `wasdjy-contrast`, `wasdjy-gaps` (huecos entre ventanas), `wasdjy-welcome` (backend del asistente de primer arranque) (Python) y `wasdjy-screenshot` (captura de una zona, Super+Shift+P), `wasdjy-update`, `wasdjy-migrate`, `wasdjy-doctor` (comprueba la instalación y ofrece arreglar paquetes, servicios, migraciones y Quickshell; `--yes` sin preguntar), `wasdjy-refresh` (restaura una app de `~/.config`), `wasdjy-apps` (instalador de apps opcionales con fzf; su lista, en el propio script) (bash), en el `PATH` |
| `lib/` | `themelib.py` (librería común de `bin/`) y sus traducciones `i18n/`; `wasdjy.sh` (`t`, `tl`, `ask`, `step`…, `KEEP`, `copy_tree`, `fix_home`, `aur_install`, `repo_setup` de los scripts bash); `packages.sh` (listas de paquetes de `install.sh`, `wasdjy-doctor` y el metapaquete) |
| `pkg/` | Repo pacman propio `[wasdjy]`: PKGBUILDs que compila la CI (`.github/workflows/packages.yml`) y su clave `wasdjy.gpg` |
| `migrations/` | Migraciones: scripts que se ejecutan una vez por máquina (ver su `README.md`) |
| `.config/themes/` | Temas de color (`<tema>/theme.json`, `current`): solo datos |
| `.config/nvim/` | Neovim por defecto (mini.nvim). Colorscheme `tema`, compartido con LazyVim |
| `.config/nvim-lazyvim/` | LazyVim, se lanza como `lazyvim` |
| `install.sh` | Instalador: repo `[wasdjy]` y paquetes, copia de dotfiles, sistema |
| `system/` | Archivos de `/etc` y `/usr` (greetd, keyd…) |
| `docs/` | Manuales enlazados desde el README (atajos, personalización, instalación…) |
| `iso/` | ISO de instalación: `build.sh` (releng de archiso + `airootfs/`, en Docker o en la CI `.github/workflows/iso.yml`) y el instalador `airootfs/usr/local/bin/wasdjy-install` |

## Detalles técnicos

> Sección viva: actualízala cuando cambie la arquitectura, una versión o un mecanismo.

### Hyprland (0.57.2)
- Config en **Lua**, no en hyprlang. `hyprland.lua` solo hace `require("config.<archivo>")`.
- API: `hl.bind(teclas, fn, { description = … })`, `hl.dispatch(hl.dsp.…)`, `hl.env(k, v)`,
  `hl.get_active_window()`, `hl.exec_cmd(…)`. Copiar el patrón de un archivo vecino.
- Utilidades comunes en `config/util.lua` (`HOME`, `MACSHELL_DIR`, `exists`, `TERMINAL_CLASSES`).
- `config/theme.lua` lo **genera** `wasdjy-theme`: no se edita a mano.
- Las variables de entorno solo se definen en `.config/uwsm/env` (y `env.d/gpu`, que genera install.sh si NVIDIA es la gráfica principal, y `env.d/locale`, que escribe `wasdjy-welcome`); `environment.lua` las lee de ahí (uwsm lee `env.d/*` solo).
- `keyd.lua` reajusta keyd en caliente al arrancar (intercambio Alt/Super), solo si existe `/etc/keyd/thinkpad.conf`. Ver su cabecera.

### Perfiles del escritorio
- `default` (Modo normal), `mac` y `mac-light` (Modo Mac). Se guarda en `~/.local/state/desktop-profile`.
- Se cambia con `wasdjy-config mac|default` (Super+Shift+T). Ver la cabecera de `config/profile.lua`.
- Modo Mac usa **macshell**, una config de Quickshell independiente en `.config/quickshell/macshell`
  (se lanza con `qs -p`; no usa `import qs` ni comparte código con la raíz). Iconos del modo:
  `Sur` y `Sur-Transparente` en `.local/share/icons`, que heredan de WhiteSur (`whitesur-icon-theme`, servido por el repo `[wasdjy]`).
- Disposición por workspace (`config/desktopmode.lua`): tiling, floating (modo escritorio, con snap) o scrolling; Super+Alt+D rota, base del Modo normal con `DesktopSetDefaultLayout(name)`.
  `save()` publica las listas `desktop-workspaces` (floating) y `desktop-scrolling` en `~/.local/state` (el resto, tiling); las lee `services/DesktopMode.qml` (`layoutOf(name)`).

### Huecos y tamaño de fuente
- `wasdjy-gaps none|small|large` guarda `~/.local/state/gaps` y hace `hyprctl reload`: `profile.lua` lo lee (`GAPS`) y `decorations.lua` tiene los valores (small por defecto; `user.lua` gana).
- `wasdjy-font --size N` guarda `~/.local/state/font-size`; familia y tamaño van juntos en `ghostty/font.ghostty` (generado). Sin elegir no se escribe `font-size`; un `font-size` en `user.ghostty` gana.

### hyprbars
- Plugin de hyprwm/hyprland-plugins **v0.57.0** con los parches `.config/hypr/hyprbars-*.patch`
  (en orden alfabético). Lo compila la CI en el paquete `wasdjy-hyprbars` para cada versión de Hyprland.
- Se instala en `/usr/lib/wasdjy/hyprbars.so`; `desktopmode.lua` lo carga de ahí o, si no está, de
  `~/.local/lib/hyprland/hyprbars.so` (compilación a mano antigua; la migración `20261128-pacman-repo` la borra).
- Opciones propias de los parches: `on_drag_end`, icono y fondo cuadrado (`hover_bg_color`) al pasar el ratón, `bar_resize_edge` y `col.separator`.
- Para cambiar un parche: árbol limpio (`git archive v0.57.0`), aplicar los anteriores, editar,
  regenerar, comprobar que todos aplican y `make -C hyprbars all` sin warnings. Para probarlo, copiar el `.so`
  a una ruta temporal y `hyprctl plugin unload` del cargado + `hyprctl plugin load <ruta>`. Al subir el parche, la CI
  publica el nuevo `wasdjy-hyprbars`.

- Alto contraste en mac-light (`CONTRAST and PROFILE_LIGHT`): título en negrita a la izquierda
  (`bar_text_weight`, opción del plugin) y botones gris oscuro. En Ghostty (solo modo `on`), `themelib.mac_light()`
  da fondo blanco puro y `gen_ghostty` añade `gtk-custom-css = ghostty/mac-contrast.css` (pestañas) al tema generado;
  por eso `wasdjy-config` regenera las terminales (`refresh_terminals()`) al cambiar de perfil con el contraste puesto.

### Temas de color
- Cada tema es `~/.config/themes/<nombre>/theme.json` (claves `name`, `ui`, `hypr`, `term`, `gtk`,
  `nvim`, `nvimColors`, y `light: true` si es claro). `themes/current` es un symlink al activo.
- `wasdjy-theme` genera los colores de cada programa (lista completa en su cabecera). Los archivos
  generados empiezan por "Generado por wasdjy-theme": se cambia el `theme.json` y `wasdjy-theme --reapply`.
- Distro **wasdjy**, estructura tipo Omarchy: el repo vive en `~/.local/share/wasdjy` (install.sh lo enlaza si
  se clonó en otro sitio) y `bin/` va al `PATH` desde `uwsm/env` y `.profile`. Hyprland y Quickshell llaman a
  `~/.local/share/wasdjy/bin/wasdjy-*` con ruta absoluta. `~/.config/themes/*-set` son symlinks temporales de
  compatibilidad (`compat_links` en install.sh).
- Los scripts importan `themelib.py` de `../lib` (por `realpath`, funciona vía symlink) y se cargan entre sí
  con `load_script("wasdjy-…")` desde `BIN`; ponen `sys.dont_write_bytecode = True` antes, para no dejar
  `__pycache__`.

### Actualizar y migraciones
- `wasdjy-update` (también en el lanzador): `git pull --ff-only` del repo, muestra el `git log`, ofrece
  `sudo pacman -Syu` (sin snapshot propio: snap-pac ya hace uno) y, si el repo cambió o queda una migración pendiente (`wasdjy-migrate --pending`: falló la vez anterior), `install.sh --update`
  (solo pasos 3 y 4, sin preguntar ni `sudo -v`). El paso 4 ya recarga Hyprland y Quickshell.
  Su cuerpo va en `main()`: el pull puede reescribir el propio script mientras bash lo lee.
- `install.sh` (paso 3, antes de copiar) llama a `wasdjy-migrate`: en instalación nueva (sin `monitors.lua`)
  `--mark-all`; si no, ejecuta las pendientes de `migrations/` y si una falla se para.
  Aplicadas en `~/.local/state/wasdjy/migrations`.
- `install.sh` y los scripts bash de `bin/` comparten `lib/wasdjy.sh`; `wasdjy-refresh` usa su `copy_tree` (respeta `KEEP` salvo con `--all`) y `wasdjy-doctor` su `repo_setup` y, sin el repo, su `aur_install`.
- Paquetes: repo pacman firmado `[wasdjy]` (release `repo` de GitHub, al final de `/etc/pacman.conf`, clave `pkg/wasdjy.gpg`).
  `repo_setup` (`lib/wasdjy.sh`, idempotente) lo añade; lo usan `install.sh` (paso 1), `wasdjy-doctor` y las migraciones.
  `wasdjy-desktop` es el metapaquete (listas de `lib/packages.sh`, `APPS` como opcionales); `wasdjy-cursor`,
  `wasdjy-plymouth` y `wasdjy-hyprbars` sustituyen lo que antes se descargaba o compilaba a mano. Un paquete nuevo
  del escritorio va a `lib/packages.sh` (y al metapaquete) con una migración. Sin repo, `install.sh` cae a
  `pacman_install` + AUR (sin los `wasdjy-*`).

### Quickshell
- `shell.qml` es la raíz; `Theme.qml` es el singleton con colores, perfil (`profileReady`, `mac`)
  y helpers (`withAlpha`). Los módulos usan `import qs`.
- La barra y las notificaciones propias solo se crean con `Theme.profileReady && !Theme.mac`:
  si aparecen antes en Modo Mac, le roban el servidor de notificaciones a macshell.
- Datos compartidos en `services/` (Audio, Player, Battery, Net…). Las órdenes a Hyprland van por
  `Hypr.dispatch("hl.dsp.…")`, no con `hyprctl` a mano.
- Menú de sistema: modo `menu` de `services/Launcher.qml` (Update, Doctor, Install apps, Style, Layout, Welcome, Power; Super+M y botón ⏻ de
  `modules/Status.qml`). En Modo Mac, el popup "System" de la barra (`macshell/SystemPanel.qml`).
- Asistente de primer arranque (`modules/WelcomeWindow.qml` + `services/Welcome.qml`; tema y modo, idioma y teclado, red, atajos; issue #11): sale mientras no exista `~/.local/state/wasdjy/welcome`
  (instalación nueva; la migración `20261129-welcome` lo crea en las existentes). Datos y escritura con `wasdjy-welcome`.
  Se reabre con *Welcome* del menú de sistema, el popup System de macshell o `qs ipc call welcome open`.
- Recarga sola al guardar. Se avisa con `qs ipc call theme reload`.
- Añadir un `component X:` en línea a un archivo ya cargado rompe la recarga en caliente
  ("X is not a type") hasta reiniciar qs: mejor un archivo aparte.
- En un singleton, nada de llaves `{}` en los comentarios antes de `pragma Singleton`, o no se aplica.

### Neovim
- `nvim` (mini.nvim, `vim.pack`) es el editor por defecto; LazyVim va aparte con
  `NVIM_APPNAME=nvim-lazyvim`.
- Los dos usan el colorscheme `tema` (`nvim/colors/tema.lua`, mini.hues desde el `theme.json`).
  LazyVim lo carga por ruta absoluta y tiene un fallback (campo `nvim` del tema o catppuccin).
- `wasdjy-theme` recarga los nvim abiertos por su socket con `MiniThemeReload()`.

### Idiomas
- Los textos visibles se escriben en inglés y se traducen con `i18n/<idioma>.json` (JSON plano
  inglés → traducción, marcadores `%1`, `%2`…). Idioma: LC_ALL > LC_MESSAGES > LANG.
- Quickshell: `I18n.tr()` en `I18n.qml` (raíz y macshell, dos copias idénticas, cada una con su `i18n/`).
  Scripts: `tr()` de `themelib.py` y, en bash, `themelib.py tr "Text %1" arg` (`lib/i18n/`; `t`, y `tl` para varios textos de una vez).
  Las descripciones de los binds van en inglés y las traduce el Launcher.
- Fechas: nombres y formato de `Qt.locale()` (LC_TIME); `I18n.dateFormat()` saca el formato sin año del del locale.
- No se traduce lo que lee otro programa (títulos de ventana de las reglas, claves de `--list`, `class` del JSON).

### Sistema
- `system/etc`: greetd (ReGreet, con el tema GTK, iconos WhiteSur-dark y cursor macOS del escritorio; la migración `20261129-branding` cambia solo las líneas `[GTK]`), keyd, `pacman.d/hooks/wasdjy-os-release.hook`, `tmpfiles.d/wasdjy-memory.conf` (THP en `madvise`: con `always` cada programa Qt engorda decenas de MB) y `modprobe.d/wasdjy-ttm.conf` (pool TTM de la GPU a 128 MB; `ttm` se carga en el initramfs, así que solo vale `modprobe.d` + regenerarlo, no tmpfiles ni sysfs en caliente). `system/usr/lib/wasdjy/os-release`: genera `/etc/os-release` ("wasdjy (based on CachyOS)") desde el del sistema base, conservando `ID`/`ID_LIKE`/`LOGO`; en CachyOS parte de `/etc/os-release` (su `os-release.hook` lo re-marca antes que el nuestro, por orden alfabético), en Arch de `/usr/lib/os-release`. Lo usan `os_release_setup` (`lib/wasdjy.sh`: install.sh paso 6 y la migración) y el hook. `system/usr/share`: fondo del greeter y Plymouth `sobrio` (lo empaqueta `wasdjy-plymouth`).
- Lo instala `install.sh` (paso 6) con copia de seguridad en `~/.local/state/wasdjy/backup/<fecha>`; Plymouth con `pacman -S wasdjy-plymouth` + `plymouth-set-default-theme`.

### ISO de instalación (issue #13)
- `iso/build.sh` copia el perfil `releng` de archiso, le pone encima `iso/airootfs`, cambia nombre y permisos en `profiledef.sh`, añade `wasdjy-install` al `.zlogin` de root (solo tty1) y una entrada `nomodeset` (systemd-boot y syslinux). Sin root/archiso se reejecuta en un contenedor `archlinux` privilegiado.
- `wasdjy-install` (bash; textos en inglés, el live no tiene el repo para traducir) pregunta y genera `config.json`/`creds.json` de **archinstall** (el de la ISO; el formato cambia entre versiones: al subir de versión, comprobarlo con su `examples/` y `lib/models/`), y lo lanza con `--silent` (solo quita sus menús) en segundo plano. Preguntas con `gum` (lo añade `build.sh`); sin `set -e`: cada paso comprueba su resultado y todo fallo, Esc o el final acaba en `menu` (nunca en la shell). `follow` redibuja cada segundo el paso, la fase (última línea INFO de `install.log` de archinstall, o el último `==>` de install.sh), lo escrito en `/mnt` y la cola de la salida. Disco: `default_layout` con particiones en MiB calculadas a mano (deben ir alineadas y dejar el GPT de respaldo). Snapper se configura después a mano: archinstall 4.5 ignora `btrfs_options` en un JSON (compara el nombre `"@"`, str, con `Path("@")`).
- El escritorio va **después** de archinstall, no en `custom_commands` (los ejecuta en un pty que nadie lee: una pregunta lo cuelga sin que se vea): `arch-chroot` + clona el repo e `install.sh --yes` como el usuario con sudo sin contraseña temporal, con stdin en `/dev/null` y la salida en `/var/log/wasdjy-install.log` del sistema nuevo, seguida en pantalla. Por eso `install.sh --yes` no puede preguntar nada ni fallar por no haber sesión/udev/dbus (`systemctl enable --now` en chroot solo habilita).

## Cómo se aplica al equipo

- El sistema vivo es una **copia**, no symlinks: `install.sh` copia `.config` a `~/.config`.
- Todo cambio se hace **en el sistema (`~/...`) y en el repo**, y ambos quedan idénticos.
  Primero en vivo, se comprueba, y luego al repo.
- Todo cambio que afecte a instalaciones existentes y que copiar los archivos no arregla (renombrar o
  mover archivos, un paquete nuevo, un setting que no se reaplica copiando) lleva una **migración** en
  `migrations/` (convención en su `README.md`).
- No tocar los archivos locales por máquina (`KEEP` en `lib/wasdjy.sh`):
  `hypr/config/{monitors,variables,inputs}.lua` y `themes/current`. No meter lógica compartida en ellos.
  Lo mismo con los de usuario, plantillas que se cargan al final: `hypr/config/user.lua`, `ghostty/user.ghostty` y `nvim/lua/user.lua`.
- `hyprbars.so` está cargado por Hyprland: nunca sobrescribirlo en su sitio (pacman ya instala a un nombre temporal y renombra).
- No cambiar el tema, el perfil ni las ventanas del usuario para probar. Usar un `HOME` temporal.
- No hacer commit ni push sin que lo pida el usuario, salvo el caso de abajo.
- **Cambios hechos a mano por el usuario**: si dice qué ha cambiado en `~/.config` (o `~/.local`) y que lo suba,
  se copia ese archivo al repo con la misma ruta (`~/.config/x` → `.config/x`), se comprueba que no lleve datos
  personales (paso de seguridad del revisor) y se hace commit + push, sin más preguntas. Solo se copia lo que el
  usuario indica; no se busca qué más difiere entre `~` y el repo (casi todo son archivos generados).
- **Pocos commits**: un cambio o funcionalidad entera va en un solo commit, con todo lo suyo
  (código, `install.sh`, README, docs, tests). Nada de trocearlo en commits pequeños por
  archivo, paso o arreglo; los retoques de algo aún sin subir se suman a su commit.

## Reglas de código

1. **Nunca repetir código.** Si algo aparece dos veces, va a una función o módulo común
   (`config/util.lua`, `themelib.py`, `Theme.qml`, `lua/tema/`). Antes de escribir, buscar si ya existe.
2. **Lo más simple posible.** Sin abstracciones, opciones ni capas que nadie ha pedido.
   Menos líneas y menos archivos antes que más flexibilidad.
3. Seguir el estilo del archivo que se toca. Los comentarios van en inglés.
4. Un cambio de refactor no cambia el comportamiento, y se demuestra comparando antes y después.

## Flujo de agentes

### Orquestador (la sesión principal)
- Entiende la petición y la divide en tareas independientes.
- **Antes de implementar nada**, analiza la viabilidad del cambio en rendimiento del sistema y
  se lo dice al usuario: coste en CPU, RAM, GPU y batería, procesos o timers nuevos, polling,
  efecto en el arranque y la fluidez (animaciones, blur, recargas). Da un veredicto (sin impacto,
  asumible o caro) y, si hay una alternativa más ligera, la propone. Espera su visto bueno.
- Crea **un agente coder por tarea**, en paralelo, con conjuntos de archivos **disjuntos**.
  Si dos tareas tocan el mismo archivo, se juntan en una.
- A cada coder le da: el objetivo, los archivos que puede tocar y cómo verificar.
- No escribe código por su cuenta salvo arreglos de una línea. Resume los resultados al usuario.
- Al terminar todos los coders, lanza **un agente revisor**, que hace también la revisión de
  seguridad. Siempre antes de dar nada por terminado y antes de un commit o push.

### Coder
- Solo toca los archivos que le han asignado.
- Aplica las reglas de código y el flujo sistema → repo.
- Verifica su cambio (ver abajo) e informa: qué cambió, cómo lo comprobó y qué hay que probar a mano.

### Revisor
- Revisa **todo** lo generado: bugs, regresiones, código repetido, complejidad innecesaria.
- Comprueba que el sistema y el repo son idénticos y que no quedan archivos sueltos en `git status`.
- Arregla lo pequeño y claro (en los dos sitios) y reporta lo demás.
- Se encarga de hacer las pruebas de funcionamiento, no solo revisa el código. Solo las hace una vez ha revisado el código para minimizar errores.
- Al final revisa la seguridad (abajo).
- Si puede probar algo él mismo (ejecutar, recargar, leer logs, comprobar estado), lo prueba en
  vez de pedírselo al usuario. A la lista de pruebas manuales solo va lo que de verdad no puede
  probar (ver la pantalla, pulsar teclas, reiniciar).
- Da un veredicto: listo o no listo, con una lista corta de pruebas manuales. Si la seguridad
  no está limpia, no está listo.

#### Seguridad (último paso del revisor)
- El repo es **público** y no puede salir nada personal.
- Revisa el diff (`git diff`, `git diff --cached`) y los archivos nuevos sin seguimiento,
  incluidos los arreglos que haya hecho él mismo.
- Busca: rutas con el usuario (`/home/<usuario>` en vez de `@HOME@` o `$HOME`), nombres de
  usuario o de máquina, correos, tokens, claves, contraseñas, IPs, MACs, SSIDs, nombres de repos
  privados, historial o logs pegados, y capturas o imágenes con datos visibles.
- El correo de los commits es el público del perfil de GitHub: no es una fuga.
- `.config/claude-api-key.txt` es una broma, no una clave: se ignora, no es una fuga.
- Los hallazgos de seguridad no los arregla: los reporta con archivo y línea (limpio o no
  limpio). Si no está limpio, no se hace commit hasta corregirlo.

## Verificación

- Hyprland: `hyprctl reload` y `hyprctl configerrors` vacío.
- Neovim: `nvim --headless +qa` y `NVIM_APPNAME=nvim-lazyvim nvim --headless +qa` sin errores.
- Scripts: `bash -n install.sh`, `python3 -m py_compile` sin dejar `__pycache__`.
- Quickshell: recarga sola al guardar; revisar su log en busca de errores QML.
- Paridad: `diff`/`cmp` de cada archivo tocado entre `~` y el repo.
