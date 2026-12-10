# Kritteria v2 bar — desarrollo y estado

Este documento resume el trabajo realizado en la barra de Kritteria v2 y deja constancia de los cambios y de los problemas detectados durante la depuración.

## Objetivo

Mejorar `modules/bar` conservando su diseño modular y soporte multi-monitor, acercando la presentación a la barra de referencia de Kritteria y haciendo que el centro sea una superficie de actividades interactiva, no solo una cápsula estática con reloj y música.

## Cambios realizados

### Barra y distribución

- Se corrigió el enlace de configuración en `BarShell.qml`: cada panel recibe el `BarConfig` compartido.
- Se mantuvieron instancias por pantalla usando `Quickshell.screens` y `Variants`.
- Se pulió el estilo Catppuccin: fondos oscuros, cápsulas, bordes sutiles y espaciado más compacto.
- Se incorporaron al lado derecho botones de teclado, utilidades y accesos de sistema para audio, red, Bluetooth y energía.
- Se comenzó una variante de depuración basada en una ventana flotante de tamaño de monitor, con la barra compacta colocada en el borde configurado.

### Isla central y multimedia

- Se investigó la implementación de Dynamic Island de Impasto. La idea adoptada fue usar una cápsula con estados y contenido contextual, y no replicar su shell completa.
- Se añadieron estados compacto, resumen al pasar el cursor y expandido/fijado con clic.
- El resumen puede representar actividades activas; la actividad multimedia muestra portada, metadatos y controles MPRIS.
- Se añadieron selección entre reproductores disponibles, visualizador CAVA y una actividad indicativa de `wf-recorder`.
- Se corrigió un bucle de enlace QML relacionado con la selección del reproductor: la propiedad derivada `player` ya no escribe en el estado del que depende.
- Se ampliaron las áreas de clic de los controles multimedia para hacerlos más fáciles de usar.
- Se aumentó la altura de la isla expandida y se añadió la fila de visualizador, que antes recibía datos de CAVA pero no los dibujaba.
- Se eliminó un `Process` de grabación que estaba definido pero no se utilizaba.

## Depuración de FloatingWindow

Al intentar usar `FloatingWindow` para dar a la barra una superficie de pantalla completa durante la depuración, la configuración mostró errores de propiedades inexistentes en la versión local de Quickshell:

1. `y` no se aceptó como propiedad de la ventana.
2. Después se rechazó `flags`.
3. Después se rechazó `visibility`.

Por ese motivo se quitaron esas propiedades y se dejó el tamaño mediante `width`/`height`, manteniendo el área de contenido y el layout de la barra separados. El último cambio intenta evitar las propiedades incompatibles reportadas, pero **requiere validación en la versión de Quickshell instalada**. No se pudo ejecutar Quickshell ni verificar el resultado visual desde el entorno de edición.

## Estado y comprobaciones pendientes

- Reiniciar Quickshell con la rama actual y comprobar que `BarShell` y `BarPanel` cargan sin errores.
- Validar que la ventana flotante cubre el monitor y que la franja de barra queda en el borde correcto; revisar también la orientación vertical.
- Probar anterior, pausa/reproducción, siguiente y selección entre reproductores MPRIS.
- Confirmar que CAVA está instalado, que la ruta de configuración existe y que el espectro aparece durante la reproducción.
- Probar aparición/desaparición de `wf-recorder` y el comportamiento del resumen y la expansión.
- Comprobar si la geometría de una ventana flotante a pantalla completa interfiere con los clics sobre ventanas subyacentes; si es así, la ventana puede necesitar una máscara de entrada o volver a `PanelWindow` para el funcionamiento normal.

## Historial relevante

- `73e76c9` — implementación modular inicial de la barra multi-monitor.
- `6b9f8d0` — corrección del enlace de configuración.
- `2562461` — pulido visual y primeros botones de sistema.
- `1675f39` — estados de actividad para la isla y expansión multimedia.
- `bd90f74` — corrección del ciclo MPRIS y objetivos de clic.
- `ce2d299` — más altura, visualizador CAVA y eliminación del proceso sin uso.
- `176e487`, `1b3d82b`, `398d582`, `cf7877d` — iteraciones de depuración de la ventana flotante y retirada progresiva de propiedades no admitidas.
