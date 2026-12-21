# Kritteria v2 bar — desarrollo y estado

Este documento resume la arquitectura, el trabajo realizado y el estado de las comprobaciones de la barra de Kritteria v2.

## Objetivo

Mejorar `modules/bar` conservando su diseño modular y soporte multi-monitor, acercando la presentación a la barra de referencia de Kritteria y haciendo que el centro sea una superficie de actividades interactiva, no solo una cápsula estática con reloj y música.

## Arquitectura actual

- `shell.qml` monta el shell normal o un modo de previsualización según `KRITTERIA_TEST` (`widgets`, `lock`, `overview`, `lyrics`, `wallpaper`, `region`, `island`).
- `modules/bar/BarShell.qml` crea un `BarPanel` y un `DesktopLayer` por pantalla mediante `Variants` sobre `Quickshell.screens`.
- `BarPanel` es un `PanelWindow` de wlr-layer-shell: reserva espacio, se oculta en pantalla completa y usa una máscara para que solo la barra y la isla reciban clics. Ya no se usa `FloatingWindow` para la barra.
- Los módulos de la barra se cargan con `BarModuleSlot`: `workspaces`, `specialWorkspaces`, `activeWindow`, `dynamicIsland`, `clock`, `keyboard`, `utilities` y `system`.
- La configuración vive en `config/Config.qml` (adaptador JSON en `~/.config/kritteria-v2/config.json`) y el tema en `config/Theme.qml`, con colores de skwd-wall-v2.
- Los servicios singleton de `services/` cubren audio, red, Bluetooth, batería, MPRIS y letras, CAVA, grabación, capturas, wallpaper, notificaciones, bloqueo, widgets de escritorio y atajos.

## Cambios realizados

### Barra y distribución

- Instancias por pantalla usando `Quickshell.screens` y `Variants`.
- Estilo oscuro con cápsulas, bordes sutiles y espaciado compacto.
- Botones de teclado, utilidades y sistema (audio, red, Bluetooth y sesión).
- Máscara de entrada en `BarPanel` para no bloquear clics fuera de la barra.
- `DesktopLayer` en la capa inferior cuando los widgets están bloqueados y en la superior durante la edición.

### Isla central y multimedia

- Cápsula con estados compacto, resumen al pasar el cursor y expandido/fijado con clic.
- Actividades contextuales: reproducción MPRIS y grabación con `wf-recorder`.
- Página multimedia con portada, metadatos, controles MPRIS, letra sincronizada y visualizador CAVA.
- Selección de reproductor sin bucles de enlace QML.
- Páginas de controles (Wi-Fi, Bluetooth, batería, sesión, volumen y wallpaper) y de notificaciones.
- Botones de acción en controles: `Recargar` ejecuta `hyprctl reload` y `Quickshell.reload(true)`; `Kritteria normal` cambia a `end4-pC` con `scripts/switch-shell.sh` (y end4-pC incluye el botón inverso `scripts/switch-to-v2.sh` junto a su botón de recarga).

### Escritorio, overview y utilidades

- Widgets de escritorio arrastrables (visualizador CAVA y letras) con barra de edición para añadir, cambiar modo, quitar y bloquear.
- Overview con buscador de aplicaciones, navegación por teclado y lista de espacios de trabajo.
- Lockscreen con reloj, PAM y preview aislada.
- Captura por región con congelado de pantalla, selección, guardado en `~/Imágenes/Screenshots` y copia al portapapeles. El botón de la barra usa este mismo overlay.
- Control de wallpaper mediante `skwd-helm` / `skwd-wall-v2`.

### Compatibilidad con Hyprland

- `Workspaces` y `Overview` eligen el comando según `Hyprland.usingLua`:
  - Lua: `hl.dsp.focus({ workspace = N })` y `hl.dsp.focus({ workspace = "r+1" | "r-1" })`.
  - Clásico: `workspace N` y `workspace e+1 | e-1`.
- `SpecialWorkspaces` ya alternaba entre `hl.dsp.workspace.toggle_special` y `togglespecialworkspace`.

### Correcciones recientes

- El slider de volumen vuelve a sincronizarse con el servicio mediante `Binding` cuando el usuario no lo está arrastrando.
- Se eliminó de `RecorderService` el script de captura duplicado que guardaba en `~/Pictures/Screenshots`.
- `AudioService` usa `PwObjectTracker` para el sink/source predeterminados de PipeWire; antes el volumen se quedaba en 0 % en la isla aunque `wpctl` mostrara otro valor.
- `IslandSlider` usa anclas entre el icono y la píldora de porcentaje en lugar de un `Row`; en la sesión real el track quedaba colapsado junto al icono.
- `KeyboardService` ignora los eventos `activelayout` de teclados virtuales (por ejemplo `wtype`/`ydotoold`, cuyo keymap es `error`) y solo actualiza con el teclado principal.
- `NotificationItem` usa `HoverHandler` para el estado hover de la tarjeta y del botón de cerrar, sin un `MouseArea` superpuesto que interfiera con el botón.
- `BarPanel` ancla las cápsulas izquierda/derecha a los bordes de la isla central (separación de 6 px) para que se desplacen con su expansión; invierte el orden de los módulos para dejar workspaces y botones del sistema junto al centro, y compacta las cápsulas a 34 px de alto con 16 px de relleno y 4 px entre módulos.
- `ActiveWindow` parte de 80 px y se expande a 196 px al pasar el cursor; el resto de módulos usa iconos/botones de 24 px y espaciados más compactos.
- `DynamicIsland` usa anchos adaptativos en compacto y hover, 360 px fijados, portada (`IslandCover`) en compacto/glance/expandido (112 px en la página multimedia) y visualizador CAVA sutil (`IslandVisualizer`) cuando hay reproducción activa.
- `IslandState` coordina el estado abierto de la isla: al abrirse, `BarPanel` cubre la pantalla para cerrarla con un clic en cualquier parte; si el cursor sale de la isla, se cierra automáticamente tras 1 segundo (`autoCloseEnabled` se desactiva en la preview).

## Validación

- `qmllint` de Qt 6.12 no reporta errores de sintaxis; solo avisos de importación de los módulos `qs.*`, que Quickshell resuelve en tiempo de ejecución.
- Carga completa del shell en un KWin virtual aislado (`kwin_wayland --virtual`), sin errores QML. Los únicos avisos son esperados en ese entorno: sin socket de Hyprland, PipeWire no disponible y servidor de notificaciones ya registrado.
- IPC probado en esa sesión: `widgetsLocked`, `toggleOverview`/`overviewOpen`, `lyricsDemo`/`lyricsLine`/`lyricsSynced` y `screenshotSelecting`.
- Prueba real en Hyprland (end4-pC detenido temporalmente y restaurado al terminar):
  - Barra superior y módulos izquierda/derecha visibles; cambio de workspace 1↔2 con clic en los puntos usando dispatch Lua; layout de teclado `us`↔`es` con clic y restaurado a `English (US)`.
  - Captura por región: overlay abierto y cancelado con `Esc`; selección 400×300→640×440 guardada como PNG 240×140 en `~/Imágenes/Screenshots` y copiada al portapapeles (archivo de prueba eliminado y portapapeles restaurado).
  - Isla: estado compacto, hover con fecha/hora y actividad, panel fijado, pestaña multimedia con pista real de Spotify (Stella, portada y controles), letra sincronizada con `lyricsDemo`/`lyricsLine`/`lyricsSynced`, cierre con `X`.
  - Controles: slider de volumen visible, clic en 25 % cambió `wpctl` a 0.24, cambio externo a 55 % y restauración a 70 % se reflejaron en la UI; notificación con hover y cierre con el botón `X`.
  - Overview: apertura/cierre con IPC y `Esc`, búsqueda escribiendo con `wtype` y lista de espacios de trabajo.
  - Barra compacta y simétrica: workspaces y botones del sistema junto a la isla, nombre de ventana a la izquierda; el título se expande al hacer hover y las cápsulas acompañan la expansión de la isla.
  - Isla: portada en estado compacto/glance, portada ampliada en la página multimedia, barras CAVA animadas y sutiles durante reproducción (proceso `cava` activo solo al reproducir), cierre automático tras 1 s sin hover y cierre con clic en cualquier punto de la pantalla.
  - Botones de cambio de shell probados en ambos sentidos: el botón nuevo de end4-pC inicia kritteria-v2 y detiene end4-pC; `Kritteria normal` en la isla inicia end4-pC y detiene kritteria-v2. `Recargar` en la isla ejecuta `hyprctl reload` + recarga de Quickshell sin cambiar el PID y sin errores QML.
  - Sin errores QML nuevos en el log; configuración real de v2 intacta (`edge: top`, `widgetsLocked: true`), Spotify restaurado a pausa y volumen/layout/workspace restaurados al estado inicial.

## Comprobaciones pendientes

- Verificación visual en Hyprland real: bordes, máscara de la barra, ocultado en pantalla completa y orientación vertical.
- Reproducción MPRIS real (anterior, pausa, siguiente y cambio de reproductor).
- Aparición/desaparición del indicador de grabación con `wf-recorder`.
- Atajos globales de Hyprland, lockscreen real y toggles de Wi-Fi/Bluetooth (no se alternaron durante la prueba para no cortar la conexión).

## Historial relevante

- `73e76c9` — implementación modular inicial de la barra multi-monitor.
- `6b9f8d0` — corrección del enlace de configuración.
- `2562461` — pulido visual y primeros botones de sistema.
- `1675f39` — estados de actividad para la isla y expansión multimedia.
- `bd90f74` — corrección del ciclo MPRIS y objetivos de clic.
- `ce2d299` — más altura, visualizador CAVA y eliminación del proceso sin uso.
- `176e487`, `1b3d82b`, `398d582`, `cf7877d` — iteraciones de depuración de la ventana flotante; después la barra pasó a `PanelWindow`.
- `a5803a0` — refactor sobre configuración/tema, widgets de escritorio y lockscreen.
- `03a976a` — overview y lanzador de aplicaciones.
- `bb23f4d` — servicio de letras sincronizadas y widget de letras.
- `2c42d4a` — controles de wallpaper con skwd-wall-v2.
- `32c0881` — selector de región para capturas.
- `54325e0` — línea de letras en la isla y barra del widget de escritorio.
- `bb51c43` — renovación visual M3 Expressive.
- `0b8b3be` — compatibilidad de dispatch con Hyprland Lua, captura unificada y resincronización del volumen.
