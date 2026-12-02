# Plan de trabajo: vistas de los CDS

**Estado:** implementación y pruebas de consola completadas; revisión visual final pendiente. Las decisiones funcionales de las dos especificaciones y de la agrupación quedaron aprobadas el 29 de noviembre de 2026.

## Decisiones previas

Decisiones cerradas: usuario actual mediante selector local; `Responsable` y `FechaFinalizacion` en Tareas; semana de lunes a domingo usando `Vencimiento`; columnas kanban con valores existentes; calendario mensual con «Sin fecha»; CSV con campos visibles de la vista. La agrupación tendrá varios niveles, cabeceras expandibles con recuento, fechas exactas, «Sin valor» y campo agrupador visible.

## Desarrollo por etapas

1. **Base mínima, lista y tarjetas.** Extraer la configuración común de una vista (identidad, tipo, filtros y ordenación) sin alterar los datos fuente. Añadir selección de vistas y las presentaciones de lista y tarjetas con título y campos secundarios configurables. Mantener la tabla actual operativa. Comprobar navegación y acciones Nuevo, Editar y Borrar en los tres tipos.
2. **Gestión y persistencia completas.** Incorporar crear, duplicar, renombrar y borrar vistas; configuración independiente por CDS; guardado automático en `DelphiCDSDemo.ini`; selección configurable del CDS y la vista iniciales; y migración de la configuración existente. Añadir los filtros relativos una vez definidos sus campos y reglas. Comprobar reinicio, independencia entre vistas y compatibilidad con el INI anterior.
3. **Kanban.** Añadir campo agrupador configurable, columnas por valor, tarjetas y recuentos. Permitir arrastrar entre columnas mediante edición y `Post` del registro real. Comprobar filtros, orden, nulos, validación, errores de guardado y cambios que sacan una tarjeta de la vista.
4. **Calendario.** Añadir campo fecha configurable, vista mensual, navegación y registros sin fecha. Permitir arrastrar a otro día mediante edición y `Post`. Comprobar filtros, cambio de mes, validación y errores de guardado.
5. **Agrupación de tabla.** Incorporarla como opción de la vista de tabla, según las decisiones ya aprobadas de `PLAN_AGRUPACION.md`.

## Verificación de cada etapa

Compilar con Delphi 7 y probar los cuatro CDS. Revisar selección, filtros, ordenación, presentación, alta, edición, cancelación y borrado. Tras las etapas con persistencia, reiniciar para comprobar configuración y datos de ejemplo. Mantener los registros solo en memoria y el INI limitado a configuración.

## Errores detectados en la interfaz

1. **Vista Lista, corregido en código:** al seleccionarla no se veían los datos. El control de lista se sitúa delante del resto y la fila seleccionada dibuja texto legible. La prueba de consola comprueba que la lista visible tiene tamaño y 100 registros.
2. **Vista Kanban, corregido en código:** una columna desaparecía cuando se quedaba sin registros. Los valores de columna se conservan por vista en el INI; la prueba de consola mueve la única tarjeta filtrada y comprueba que la columna permanece con recuento cero.

## Especificación propuesta: orden manual en Lista y Kanban

**Estado:** decisiones de comportamiento confirmadas; pendiente de validación final antes de implementar. No comenzar el desarrollo de esta ampliación hasta recibirla.

### Comportamiento

- Cada vista de Lista o Kanban tendrá su propio orden manual. Mover un registro no reordenará el CDS fuente ni otras vistas. El orden se guardará automáticamente en `DelphiCDSDemo.ini` y se restaurará al reiniciar.
- En Lista se podrá arrastrar un registro para colocarlo inmediatamente antes o después de otro registro visible.
- En Kanban se podrá arrastrar una tarjeta a una posición concreta de la misma columna o de otra. El movimiento entre columnas también cambiará el valor del campo agrupador en el registro real mediante `Post`. Las columnas vacías permanecerán disponibles como destino.
- Si la vista tiene criterios de ordenación por campos, el primer arrastre tomará el orden mostrado como punto de partida, quitará esos criterios y activará el orden manual. La vista indicará que está en orden manual.
- Los filtros solo ocultarán registros: no modificarán su orden relativo. Al soltar un registro antes o después de otro visible, quedará junto a ese registro en el orden completo; los demás conservarán su posición relativa. Los registros nuevos se añadirán al final de la Lista o de su columna Kanban.
- La selección, el contador y la exportación CSV seguirán el orden visible. Si falla la validación o el `Post` de un movimiento entre columnas, no cambiarán ni el campo agrupador ni el orden manual.

### Diseño y persistencia

Dar a cada registro un identificador interno estable, oculto en la interfaz. Los registros de ejemplo tendrán el mismo identificador en cada arranque; las altas de la sesión recibirán identificadores nuevos. Guardar en el INI, por vista, la secuencia de identificadores y, en Kanban, su posición dentro de cada columna. Los registros seguirán solo en memoria: el INI no guardará el contenido de los campos. Al cargar, ignorar identificadores que no existan y añadir al final los registros que no figuren en la secuencia. Mantener el comportamiento actual de las vistas que nunca se hayan reordenado manualmente.

### Pruebas de aceptación

1. Reordenar dos registros de Lista cambia su posición visible y la exportación CSV, sin cambiar otra vista. Al volver a la vista o reiniciar, los registros de ejemplo mantienen el orden elegido.
2. El primer arrastre en una vista con ordenación por campos desactiva esos criterios, conserva el orden mostrado como base y coloca el registro en el destino. Los movimientos posteriores mantienen el modo manual.
3. En Kanban se puede reordenar dentro de una columna y mover a una posición concreta de otra. El campo agrupador cambia solo en el segundo caso; una columna que queda vacía permanece visible con recuento cero.
4. Con filtros activos, mover un registro no altera la posición relativa de los ocultos. Al quitar el filtro reaparecen en el orden completo esperado.
5. Un registro nuevo aparece al final de su Lista o columna. Borrar uno no impide reordenar los demás. Al reiniciar vuelven los datos de ejemplo y se restaura el orden aplicable a ellos.
6. Un movimiento entre columnas que falla al guardar deja el registro en su columna y posición anteriores y muestra el error. El contador y la selección se actualizan tras los movimientos válidos.

Compilar con Delphi 7 y ejecutar estas pruebas en los cuatro CDS, además de comprobar con el ratón las zonas de destino antes y después de cada elemento.
