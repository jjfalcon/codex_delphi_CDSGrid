# Especificación propuesta: vistas de un CDS

**Estado:** validada para implementación el 29 de noviembre de 2026.

## Objetivo y alcance

Cada `TClientDataSet` tendrá varias vistas con nombre sobre los mismos registros en memoria. La primera versión ofrecerá **tabla, lista, tarjetas, kanban y calendario**. Los gráficos y la línea de tiempo quedan para una fase posterior. La agrupación de registros de `PLAN_AGRUPACION.md` será, cuando se desarrolle, una opción de la vista de tabla.

Una vista cambia la presentación, los filtros y el orden de los registros; no crea otra copia del CDS. Crear, editar y borrar seguirán usando el formulario y las confirmaciones actuales. Los cambios en registros se perderán al cerrar la aplicación.

## Configuración común

Cada vista guardará su tipo, nombre, filtros por campo y criterios de ordenación. Los filtros de distintos campos se combinarán con Y; dentro de un campo se conservarán las condiciones y los operadores Y/O existentes. La búsqueda general, tanto para filtrar como para resaltar, será temporal y se limpiará al cambiar de vista o CDS.

La creación, duplicación, renombrado, borrado y selección inicial de vistas seguirán `SPEC_VISTAS_SETUP.md`. «Nueva vista» pedirá nombre y tipo, y partirá de la configuración común de la vista activa; «Duplicar» copiará también su configuración específica. Cada CDS conservará al menos una vista.

Los cambios de configuración se guardarán automáticamente en `DelphiCDSDemo.ini`. Cada vista será independiente: modificar una no cambiará las demás. Los controles de filtrado y ordenación deberán funcionar en los cinco tipos; se conservarán las restricciones actuales para campos memo.

## Tipos de vista

### Tabla

Mantendrá el `TDBGrid` actual, con columnas visibles, orden, anchura, filtros en cabeceras y ordenación por iconos. Debe permanecer visible al menos una columna de datos. Ocultar una columna eliminará sus filtros y criterios de ordenación solo en esa vista. La futura agrupación se configurará aquí, sin incluirla en esta primera versión.

### Lista

Mostrará una fila compacta por registro. Se elegirá por vista un campo de título y los campos secundarios visibles, con su orden. Se podrá seleccionar un registro, abrirlo para editarlo y usar las acciones Nuevo y Borrar existentes.

### Tarjetas

Mostrará una tarjeta por registro. Se elegirá por vista un campo de título y los campos secundarios visibles, con su orden. Las tarjetas permitirán seleccionar y abrir el registro para editarlo. No se requiere imagen de portada.

### Kanban

Se elegirá por vista un campo agrupador booleano, de texto o numérico. Los valores del campo configurados para esa vista formarán columnas y permanecerán visibles aunque el filtro o un movimiento deje alguna con cero tarjetas; los nulos se mostrarán en «Sin valor». Cada columna mostrará su valor y el número de tarjetas. Se elegirán por vista el campo de título y los campos secundarios de cada tarjeta.

Arrastrar una tarjeta a otra columna cambiará el valor del campo agrupador en el registro real mediante edición y `Post`. Se respetarán las validaciones del CDS: si falla el guardado, la tarjeta permanecerá en su columna anterior y se mostrará el error. Una tarjeta podrá desaparecer de la vista después del cambio si deja de cumplir sus filtros. No se crearán valores nuevos mediante el tablero en esta versión; se podrá hacer desde el editor del registro. El orden configurado se aplicará dentro de cada columna.

### Calendario

Se elegirá por vista un campo de tipo fecha. La vista mostrará un mes cada vez, con navegación al mes anterior, siguiente y actual. Cada día mostrará los registros de esa fecha, identificados por un campo de título elegido por vista. Los registros sin fecha quedarán accesibles en una lista «Sin fecha» dentro de la vista. Los filtros se aplicarán también aquí.

Arrastrar un registro a otro día cambiará el campo fecha del registro real mediante edición y `Post`, con la misma gestión de errores y filtros que kanban. La navegación entre meses será temporal; al abrir la vista se mostrará el mes actual. No habrá vista semanal o diaria en esta primera versión.

## Persistencia y compatibilidad

El INI guardará únicamente la configuración, el CDS inicial y la vista inicial de cada CDS. Al abrir un INI anterior, la configuración de columnas, filtros y ordenación de cada CDS se migrará a su primera vista de tabla. La búsqueda general guardada antes no se migrará porque pasa a ser temporal. Si no hay configuración previa, la primera vista usará el diseño inicial. Los campos inexistentes y criterios inválidos se ignorarán al cargar, sin impedir abrir el CDS.

## Comportamiento común

El contador y la exportación CSV se basarán en los registros visibles después de los filtros de la vista activa; la exportación respetará la ordenación actual y los campos visibles de esa vista. La selección se conservará al cambiar de tipo o vista cuando el registro siga visible. Nuevo, Editar y Borrar actuarán solo sobre registros reales.

## Pruebas de aceptación

1. En cada uno de los cuatro CDS se puede crear y seleccionar una vista de tabla, lista, tarjetas, kanban y calendario cuando exista un campo adecuado para el tipo. Todas muestran los mismos registros fuente tras aplicar los filtros de esa vista.
2. En lista y tarjetas, cambiar el campo de título o los campos secundarios altera solo esa vista y se conserva tras reiniciar. Seleccionar y abrir un elemento edita el registro correcto; Nuevo y Borrar mantienen el comportamiento actual.
3. En los cinco tipos, un filtro y una ordenación configurados afectan solo a la vista activa y se restauran al volver a ella. La búsqueda temporal se limpia al cambiar de vista o CDS.
4. En kanban, elegir un campo booleano, de texto o numérico configura las columnas con los valores existentes y «Sin valor» cuando corresponda. Una columna sigue visible con recuento cero al quedarse sin tarjetas. Los recuentos coinciden con las tarjetas visibles y el orden configurado se respeta dentro de cada columna.
5. Al arrastrar una tarjeta de kanban a otra columna, cambia el campo del registro real. Si falla la validación o el guardado, el valor y la posición anteriores se conservan y se muestra el error. Si el registro deja de cumplir el filtro, desaparece de la vista.
6. En calendario, elegir un campo fecha muestra cada registro en su día del mes, y los registros sin fecha en «Sin fecha». La navegación cambia de mes sin alterar datos ni configuración. Al volver a abrir la vista se muestra el mes actual.
7. Al arrastrar un registro del calendario a otro día, cambia su fecha en el CDS. Un fallo de validación conserva la fecha y posición anteriores y muestra el error. Los filtros se vuelven a aplicar después del cambio.
8. El contador coincide con los registros visibles tras filtrar. La exportación CSV contiene esos registros en el orden actual y con los campos visibles definidos para la vista; no incluye cabeceras de kanban ni celdas vacías del calendario.
9. Cambiar entre tipos de vista conserva el registro seleccionado si sigue visible. Nuevo, Editar y Borrar actúan únicamente sobre registros reales. Tras reiniciar, se restaura la configuración y vuelven los datos de ejemplo.

Compilar con Delphi 7 y ejecutar estas pruebas en los cuatro CDS cuando el caso sea aplicable.

## Decisiones aprobadas

1. Kanban usa los valores existentes para configurar sus columnas; una vez configuradas, las conserva aunque queden vacías. No se crean categorías nuevas desde el tablero.
2. Calendario ofrece solo vista mensual y muestra los registros sin fecha en «Sin fecha».
3. La exportación CSV usa los campos visibles de la vista activa también en lista, tarjetas, kanban y calendario.
