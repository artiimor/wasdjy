# Guía de hyprbars (wasdjy)

**hyprbars** es el plugin oficial de [`hyprwm/hyprland-plugins`](https://github.com/hyprwm/hyprland-plugins) que dibuja la barra de título de las ventanas flotantes (título y botones de cerrar y maximizar).

## Instalación y actualización

Lo compila `hyprpm` en tu máquina para la versión de Hyprland instalada (lo hacen `install.sh` y `wasdjy-update`). A mano:

```sh
hyprpm update
hyprpm add https://github.com/hyprwm/hyprland-plugins
hyprpm enable hyprbars
hyprpm reload
```

Se carga al arrancar (`config/autostart.lua`). Tras actualizar Hyprland: `hyprpm update`.

## Configuración

En `config/desktopmode.lua`, al final: opciones (`hl.config({ plugin = { hyprbars = {…} } })`), botones (`add_button`) y la regla que quita la barra a las ventanas en tiling. Los colores salen del tema y la fuente es la constante `BAR_FONT`. La altura es la constante `TITLEBAR` (se usa también para el área útil de las ventanas flotantes).

Para quitar la barra a una ventana: `hl.window_rule({ match = {…}, ["hyprbars:no_bar"] = true })`.

## Si no hay barras

`hyprpm list` (¿`hyprbars` activado?), `hyprpm update && hyprpm reload` y `hyprctl configerrors`.
