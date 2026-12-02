# Especificación propuesta: configuración de vistas de tabla por CDS

**Estado:** validada para implementación el 29 de noviembre de 2026.

## Objetivo y alcance

Cada `TClientDataSet` dispondrá de varias vistas de tabla con nombre. Una vista define cómo se presentan y filtran sus registros, sin duplicar ni guardar los datos. Las altas, ediciones y bajas seguirán actuando sobre los registros del CDS en memoria.

La agrupación de registros de `PLAN_AGRUPACION.md` y otros tipos de vista quedan fuera de este alcance.

## Contenido de una vista

Cada vista guardará:

- Columnas visibles, su orden y su anchura. Debe permanecer visible al menos una columna de datos.
- Filtros por columna, con sus condiciones y operadores Y/O actuales. Los filtros de distintas columnas se combinan con Y.
- Criterios de ordenación y su prioridad, con las restricciones actuales para campos memo.
- Filtros relativos, cuando existan los campos necesarios, como «semana actual», «mes actual» y «usuario actual». Se evaluarán al mostrar la vista, no como fechas o nombres fijos guardados en el INI.

El texto de búsqueda general y su modo «Filtrar» o resaltado serán temporales y no se guardarán en la vista. Al cambiar de vista o de CDS, la búsqueda temporal se limpiará para que el resultado visible corresponda a la configuración de la vista seleccionada.

Ocultar una columna eliminará los filtros y criterios de ordenación de esa columna solo en la vista activa. Volver a mostrarla no los restaurará.

## Gestión y uso

- El selector de vistas mostrará únicamente las vistas del CDS activo y aplicará la seleccionada al grid.
- Al instalar la aplicación, se abrirá el primer CDS y su primera vista, inicialmente una vista sin filtros que muestre todos los registros. La configuración permitirá cambiar el CDS inicial y la vista inicial de cada CDS. «Por defecto» describe la selección inicial, no una vista protegida por su nombre.
- «Nueva vista» copiará la configuración de la vista activa y pedirá un nombre. «Duplicar» hará otra copia con un nombre nuevo.
- Las vistas se podrán renombrar y borrar. Siempre deberá quedar al menos una vista por CDS. Si se borra la vista activa o la designada como inicial, se seleccionará y designará otra vista del mismo CDS.
- Los nombres serán obligatorios y únicos dentro de cada CDS, sin distinguir mayúsculas y minúsculas. Se mostrará un error si el nombre está vacío o repetido.
- Los controles actuales de columnas, filtros y ordenación modificarán la vista activa. Cada cambio se guardará automáticamente, sin botón Guardar.

## Persistencia y migración

Las vistas, el CDS inicial y la vista inicial de cada CDS se guardarán en `DelphiCDSDemo.ini`, junto al ejecutable. Los datos de los registros continuarán solo en memoria. Al abrir una configuración anterior, las opciones existentes de cada CDS se convertirán en su primera vista. La migración conservará columnas, anchuras, filtros y ordenación válidos; la búsqueda general guardada anteriormente no se migrará porque pasa a ser temporal. Si no hay configuración previa, la primera vista usará el diseño inicial del grid.

La carga ignorará campos inexistentes y criterios inválidos sin impedir abrir el CDS. Los cambios de una vista no alterarán las demás vistas del mismo CDS ni las de otros CDS.

## Pruebas de aceptación

1. Con un INI nuevo, la aplicación abre el primer CDS en una primera vista de tabla sin filtros y muestra todos sus registros. Tras elegir otro CDS y otra vista como iniciales y reiniciar, abre exactamente esa combinación.
2. Al crear o duplicar una vista, esta conserva una copia independiente de columnas, filtros y orden de la vista origen. Cambiar cualquiera de esas opciones en una vista no modifica la otra, incluso tras cambiar de CDS y reiniciar.
3. Al renombrar una vista, su configuración se conserva. Un nombre vacío o repetido dentro del mismo CDS se rechaza sin alterar las vistas existentes. El mismo nombre puede usarse en otro CDS.
4. Al borrar una vista, desaparece del selector y del INI. Si era la activa o inicial, se elige otra vista del mismo CDS. No se puede borrar la última vista del CDS.
5. Al ocultar una columna filtrada u ordenada, desaparecen su filtro y su criterio de orden solo en la vista activa. Volver a mostrarla no restaura esos criterios. Siempre queda al menos una columna de datos visible.
6. La búsqueda general puede filtrar o resaltar temporalmente; al cambiar de vista o CDS se limpia. Reiniciar tampoco restaura su texto ni su modo.
7. Al abrir un INI de la versión anterior, cada CDS conserva en su primera vista las columnas, anchuras, filtros y orden válidos. Los campos o criterios inválidos se ignoran y el CDS sigue abriéndose.
8. Crear, editar o borrar un registro desde una vista filtrada produce el resultado correcto en el CDS y actualiza el grid y el contador. Tras reiniciar, los datos de ejemplo vuelven a su estado inicial.
9. Una vez definidos usuario, responsable y fechas, las vistas de ejemplo muestran solo registros que cumplan todos sus filtros. Al cambiar el usuario actual o cruzar el límite de semana o mes, el resultado se recalcula sin editar la vista ni el INI.

Compilar con Delphi 7 y ejecutar estas pruebas en los cuatro CDS cuando el caso sea aplicable.

## Ejemplos de vistas de Tareas

- «Todas las tareas»: sin filtros; puede ser la vista inicial.
- «Mis pendientes de esta semana»: estado pendiente, usuario responsable igual al usuario actual y fecha de referencia dentro de la semana actual.
- «Mis completadas este mes»: estado completado, usuario responsable igual al usuario actual y fecha de finalización dentro del mes actual.

Estas vistas son ejemplos de configuración, no nombres obligatorios ni registros guardados. `Tareas` dispone de `Responsable` y `FechaFinalizacion` para construir las dos vistas personales mediante filtros relativos.

## Decisiones aprobadas

1. El usuario actual se elige en un selector local. Tareas añade el campo `Responsable`.
2. «Pendientes de esta semana» usa `Vencimiento`, con semana de lunes a domingo.
3. Tareas añade `FechaFinalizacion`; se registra al marcar `Completada` y se limpia al desmarcarla.
