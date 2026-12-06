# Guía de hyprbars (wasdjy)

**hyprbars** es el plugin de Hyprland que dibuja la barra de título de cada ventana flotante (botones de cerrar, minimizar y maximizar, y el título). Es el de `hyprwm/hyprland-plugins` con **4 parches locales**, empaquetado como `wasdjy-hyprbars`.

Guías relacionadas: `GUIA.md` (Hyprland), `../quickshell/GUIA.md` y `../quickshell/macshell/GUIA.md`.

---

## 1. Mapa rápido (¿dónde toco para…?)

| Quiero… | Dónde |
|---|---|
| Cambiar colores, altura o fuente de la barra | `config/desktopmode.lua`, bloque `hl.config({ plugin = { hyprbars = {…} } })` |
| Cambiar o añadir botones | `config/desktopmode.lua`, llamadas a `hl.plugin.hyprbars.add_button` |
| Cambiar la fuente en Modo Normal | `wasdjy-font` (escribe `hypr/font.conf`) |
| Quitar la barra a una ventana | `hl.window_rule({ match = {…}, ["hyprbars:no_bar"] = true })` |
| Modificar el plugin (C++) | un `hyprbars-*.patch` de esta carpeta |
| Reconstruir el plugin | `pkg/wasdjy-hyprbars/PKGBUILD` (lo hace la CI) |

---

## 2. Cómo se carga

En `config/desktopmode.lua`, al final:

1. Busca `/usr/lib/wasdjy/hyprbars.so` (el paquete). Si no existe, `~/.local/lib/hyprland/hyprbars.so` (compilación manual antigua).
2. `hl.plugin.load(HYPRBARS)` si existe alguno.
3. `if hl.plugin.hyprbars then …` configura y añade botones. Sin el plugin no hay barras, pero no hay error.
4. Regla final: `match = { float = false }` → `hyprbars:no_bar`. **Solo las ventanas flotantes llevan barra**, estén o no en un workspace de modo escritorio.

Un plugin solo carga en la **misma versión de Hyprland** con la que se compiló. Si aparece *"version mismatch"*: `sudo pacman -Syu` (la CI publica el paquete nuevo con cada versión de Hyprland).

---

## 3. Opciones (`plugin:hyprbars:*`)

Se pasan en `hl.config({ plugin = { hyprbars = { … } } })`. Valores según el perfil:

| Opción | `mac` / `mac-light` | `default` |
|---|---|---|
| `bar_height` | 32 | 28 |
| `bar_color` | `#2d2d2d` / `#ececec` (claro) | `THEME_BG` (fondo del tema) |
| `col.text` | `#e1e1e1` / `#1d1d1f` (claro) | `THEME_FG` (texto del tema) |
| `bar_text_font` | Noto Sans | la de `hypr/font.conf` (JetBrainsMono Nerd Font Propo por defecto) |
| `bar_text_size` | 10 | 11 |
| `bar_padding` | 16 | 10 |
| `bar_button_padding` | 10 | 8 |
| `bar_buttons_alignment` | `left` | `right` |
| `icon_on_hover` | `true` | `false` |
| `inactive_button_color` | gris tenue | transparente |

Iguales en todos los perfiles:

| Opción | Valor | Para qué |
|---|---|---|
| `bar_part_of_window` | `true` | La barra cuenta como parte de la ventana (redondeo y borde) |
| `bar_precedence_over_border` | `true` | La barra se dibuja sobre el borde |
| `bar_resize_edge` | 6 | Franja superior que redimensiona (parche, ver §5) |
| `on_double_click` | maximizar | Doble clic en la barra |
| `on_drag_end` | `hyprctl eval 'DesktopSnap()'` | Snap al soltar (parche) |
| `on_drag_start_eval` | `DesktopUnsnap()` | Recuperar tamaño al empezar a arrastrar (parche) |

### Con "Aumentar contraste" (`CONTRAST`)

- Texto en negro puro (claro) o blanco puro (oscuro).
- `col.separator`: una línea del color del texto al 45 % (`73` en hexadecimal) entre la barra y la ventana. Sin contraste es transparente (`00000000`).
- En `mac-light` con contraste (`LIGHT_CONTRAST`): título en **negrita** (`bar_text_weight = 700`) y **alineado a la izquierda**, con botones gris oscuro.

---

## 4. Botones

`hl.plugin.hyprbars.add_button({ … })`. Orden: los botones alineados a la izquierda se añaden de izquierda a derecha, los de la derecha de derecha a izquierda.

Acciones (`config/desktopmode.lua`):

| Botón | Acción |
|---|---|
| Cerrar | `hyprctl dispatch 'hl.dsp.window.close()'` |
| Minimizar | mueve la ventana a `special:minimized` sin seguirla (se recupera desde el dock) |
| Maximizar | `fullscreen({ mode = "maximized", action = "toggle" })` |

Iconos: glifos de Nerd Font (`󰅖` cerrar, `󰍴` minimizar, `󰝣` maximizar).

### Modo Mac

![Barra de título en Modo Mac](capturas/hyprbars-mac.png)

![Calculadora con su barra](capturas/hyprbars-mac-calc.png)

Tres círculos de 16 px a la izquierda, en este orden: cerrar, minimizar, maximizar. En reposo están **vacíos** (`icon = " "`); al pasar el ratón por el grupo aparece el símbolo (`hover_icon`). Todos del mismo gris (`bg_color`), más tenue en ventanas sin foco.

### Modo Normal

Solo el glifo (sin círculo), 24 px, a la derecha: cerrar, maximizar, minimizar (de derecha a izquierda). Color del título. Al pasar por encima se dibuja un cuadrado translúcido detrás (`hover_bg_color`).

---

## 5. Los 4 parches locales (`hyprbars-*.patch`)

Se aplican en **orden alfabético** sobre `hyprwm/hyprland-plugins` (etiqueta `v<versión de Hyprland>`, o `v<mayor.menor>.0` si esa versión no tiene etiqueta). Tocan `hyprbars/barDeco.cpp`, `barDeco.hpp`, `globals.hpp` y `main.cpp`.

| Parche | Qué añade | Quién lo usa |
|---|---|---|
| `hyprbars-hover-icon.patch` | `hover_icon` en `add_button`: icono distinto mientras el cursor está sobre el grupo de botones | Modo Mac (círculos que muestran el símbolo al pasar) |
| `hyprbars-on-drag-end.patch` | Opciones `on_drag_end` (comando al soltar tras arrastrar por la barra) y `on_drag_start_eval` (Lua **síncrono** antes de coger la ventana) | Snap tipo macOS de `desktopmode.lua` |
| `hyprbars-resize-top-edge.patch` | Opción `bar_resize_edge`: la franja superior de la barra, lo que sobresale por encima (`border_size` + `extend_border_grab_area`) y los lados de la barra redimensionan como los demás bordes. Muestra el cursor de redimensionar, ignora otros botones del ratón mientras se redimensiona y limpia el estado si se suelta sobre una capa top/overlay | Redimensionar desde arriba |
| `hyprbars-separator.patch` | Opción `col.separator`: línea entre la barra y la ventana (grosor 1 px, o la escala si es mayor); transparente = no se dibuja | Modo contraste |

> **A revisar:** `desktopmode.lua` pasa también `hover_bg_color` a `add_button` (cuadrado detrás del glifo en Modo Normal), pero **ninguno de los 4 parches define ese campo**. O el plugin original ya lo trae, o se ignora sin avisar. Si en Modo Normal no se ve el cuadrado al pasar el ratón, es aquí donde hay que mirar.

### Cómo cambiar el plugin

1. Edita (o añade) un `hyprbars-*.patch` en `~/.local/share/wasdjy/.config/hypr/`. Se generan con `git diff` sobre un clon de `hyprland-plugins` en la etiqueta correcta.
2. Si añade una opción, registra su valor en `main.cpp` y declara el campo en `globals.hpp`.
3. Commit: el `pkgrel` del paquete cuenta los commits que tocan los parches o `pkg/wasdjy-hyprbars/`, así que un cambio publica una versión nueva solo.
4. La CI (`.github/workflows/packages.yml`) compila y publica en el repo pacman `[wasdjy]`.
5. En el equipo: `wasdjy-update` o `sudo pacman -Syu`, y reiniciar sesión (un plugin cargado no se recarga en caliente de forma fiable).

---

## 6. Paquete (`pkg/wasdjy-hyprbars/PKGBUILD`)

- `pkgver` = versión instalada de Hyprland (sin época ni `pkgrel`); `pkgrel` = commits que tocaron los parches o el directorio.
- `prepare()`: clona `hyprland-plugins`, hace checkout de la etiqueta y `git apply` de todos los parches.
- `build()`: `make -C hyprland-plugins/hyprbars all`.
- `package()`: instala `/usr/lib/wasdjy/hyprbars.so` y la licencia BSD-3-Clause.
- Dependencia: `hyprland`. Compilar uno nuevo con `pkg/build.sh` (ver `pkg/README.md`).

Instalado ahora: `wasdjy-hyprbars 0.57.2-7` sobre `hyprland 0.57.2-2.1`.

---

## 7. Cómo encaja con el resto

```
Perfil (profile.lua) ──► tamaños, colores y botones (desktopmode.lua)
                                     │
Arrastrar por la barra ──► on_drag_start_eval ──► DesktopUnsnap()
                       └─► on_drag_end ────────► DesktopSnap()  ──► mitad / maximizar
Minimizar ──► special:minimized ──► dock de Quickshell
macshell: las capas macshell-* sin animación, para que la barra no parpadee (windowrules.lua)
```

La altura de la barra (`TITLEBAR`: 32 en Mac, 28 en Normal) se usa también para calcular el área útil de las ventanas flotantes, así que si la cambias, cámbiala en un solo sitio: la constante `TITLEBAR` de `desktopmode.lua` (alimenta `bar_height` y `usableArea()`).

---

## 8. Si algo falla

| Síntoma | Causa probable |
|---|---|
| No hay barras de título | Plugin no cargado: ¿existe `/usr/lib/wasdjy/hyprbars.so`? `hyprctl configerrors`; `pacman -Q wasdjy-hyprbars` |
| "version mismatch" | Hyprland se actualizó y el paquete aún no: `sudo pacman -Syu` |
| Botones sin icono | Falta la fuente Nerd Font (`bar_text_font` también se usa para los iconos) |
| El snap no funciona al arrastrar por la barra | `on_drag_end`/`on_drag_start_eval` ausentes: falta el parche `on-drag-end`; revisa que el paquete se construyó con los 4 |
| No se puede redimensionar desde arriba | Parche `resize-top-edge` ausente o `bar_resize_edge = 0` |
| Ventanas de tiling con barra | La regla `float = false → no_bar` no se aplicó: revisa el final de `desktopmode.lua` |
