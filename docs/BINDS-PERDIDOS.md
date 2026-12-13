# Lo que se perdió al quitar el lanzador y los menús de Quickshell

La barra y el lanzador son ahora de wasdjy-bar. El código antiguo está en el historial de git.

## Sin interfaz (se hace desde terminal)

Portapapeles (se sigue guardando con `cliphist`), emojis, menú de apagado, menú de sistema (update, doctor,
estilo, layout), selector de fondos y de fuentes, chuleta de atajos, luz nocturna y cafeína.
Las órdenes están en [bar.md](bar.md#without-a-menu-from-a-terminal).

## Roto

- `scripts/dmenu-qs`, `scripts/wmenu`, `scripts/webapp` y `networkmanager-dmenu/config.ini` usaban el modo
  menú del lanzador antiguo (`ipc call launcher dmenu`): crear y quitar webapps no funciona.
- `tests/test_ipc.py` falla por esa llamada y porque su mínimo de llamadas IPC era el de antes.
