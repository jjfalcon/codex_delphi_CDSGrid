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
