# Maqueta de gestión de ClientDataSet (Delphi 7)

Aplicación VCL para probar un formulario genérico de gestión de `TClientDataSet` (CDS). Funciona sin archivos DFM, componentes de terceros ni base de datos. Los datos viven en memoria.

## Datos de ejemplo

El selector superior permite cambiar entre cuatro CDS. Cada uno carga **100 registros** (400 en total) al iniciar la aplicación.

| CDS | Campos |
| --- | --- |
| Usuarios | Nombre, Edad, Alta, Activo, Notas |
| Pacientes | Nombre, PesoKg, Nacimiento, Seguimiento, Alergias |
| Tareas | Titulo, Prioridad, Vencimiento, Completada, Responsable, FechaFinalizacion, Descripcion |
| Medicamentos | Nombre, DosisMg, Inicio, Disponible, Indicaciones |

Los dos primeros registros de cada CDS son ejemplos identificables; el resto se genera de forma determinista. Al iniciar o cambiar de CDS queda seleccionado **el primer registro**.

## Funcionalidades

- **Grid de solo lectura:** permite navegar sin modificar datos directamente. Resalta la fila completa del registro actual, incluso cuando el foco pasa a otro control.
- **Contador inferior:** el panel de pie muestra `Registro x de y`, donde `x` es la posición actual y `y` los registros visualizados con los filtros aplicados (`Registro 0 de 0` si no hay). Se actualiza al navegar, filtrar, ordenar, cambiar de CDS y tras altas, ediciones y borrados.
- **Buscar y filtrar:** abre un frame dentro de la ventana, sin bloquear el grid. Al teclear, las celdas cuyo valor visible contiene el texto se marcan en amarillo, sin distinguir mayúsculas y minúsculas. La casilla **Filtrar** sustituye el resaltado por un filtro en vivo: muestra los registros con coincidencias en cualquier columna visible. Desmarcarla, borrar el texto o cerrar el frame elimina el filtro general y las marcas; los filtros de columna siguen activos.
- **Ordenar columnas:** el icono a la izquierda del título es gris cuando no hay orden. Al pulsarlo recorre ascendente (flecha arriba), descendente (flecha abajo) y sin orden. Solo el icono activa la ordenación. Un clic normal sustituye los criterios previos; **Mayús + clic en el icono** añade o cambia un criterio secundario. Las columnas de texto largo no tienen icono de orden. Los criterios se guardan por CDS y se recuperan al volver a abrir la aplicación.
- **Filtros por columna:** el embudo gris de cada cabecera abre un diálogo para añadir tantas condiciones como se necesiten. Texto: contiene, no contiene, igual o distinto; números y fechas: igual, distinto, mayor o menor; booleanos: verdadero o falso. Cada condición se une con **Y** u **O**; **Y** tiene prioridad sobre **O**. Los filtros de distintas columnas se combinan con **Y**, igual que la búsqueda general cuando está en modo **Filtrar**. El embudo se vuelve verde cuando hay un filtro activo. **Limpiar filtro** o aplicar con todas las condiciones de texto vacías lo elimina. Los filtros se guardan por CDS y se restauran al cambiar de CDS o reiniciar. Las fechas se introducen con el formato regional de Windows.
- **Ver u ocultar columnas:** el botón **Columnas...** abre una lista de campos del CDS actual. Debe quedar visible al menos una columna de datos. La selección y el orden se guardan por CDS. Puede reordenar arrastrando las cabeceras o con **Subir/Bajar** en este diálogo. Al ocultar una columna se eliminan sus filtros y criterios de orden; si se vuelve a mostrar, estos no reaparecen. La búsqueda general examina solo las columnas visibles y la columna final vacía sigue ajustándose al espacio disponible.
- **Configuración persistente:** la visibilidad, posición y anchura de las columnas, los criterios de orden y los filtros se guardan automáticamente por vista en `DelphiCDSDemo.ini`, junto al ejecutable. El archivo es local y no se versiona; eliminarlo devuelve la configuración inicial. La búsqueda general no se guarda.
- **Vistas por CDS:** el selector de vistas permite crear vistas de **Tabla**, **Lista**, **Tarjetas**, **Kanban** y **Calendario**, además de duplicarlas, renombrarlas y borrarlas. Cada vista conserva sus filtros, ordenación y campos visibles. **Usar al iniciar** elige el CDS y la vista que se abrirán al arrancar. La búsqueda general es temporal y se limpia al cambiar de vista o CDS.
- **Lista y tarjetas:** **Título...** elige el campo principal; **Columnas...** elige y ordena los detalles. **Filtros...** y **Ordenar...** permiten ajustar estas opciones cuando no se ve la cabecera de la tabla.
- **Kanban y calendario:** **Campo...** elige el campo agrupador o fecha. Kanban configura columnas para los valores presentes y las conserva aunque queden vacías; admite mover tarjetas entre ellas. Calendario muestra el mes y los registros sin fecha, y permite mover registros a otro día. Los movimientos actualizan el CDS en memoria y respetan su validación.
- **Agrupar tabla:** **Agrupar...** permite agregar, quitar y reordenar varios niveles de cabeceras expandibles con recuento. **Sin agrupar** devuelve el grid habitual.
- **Filtros relativos de Tareas:** se puede elegir el **usuario actual**. En un filtro de texto, `@usuario` representa ese usuario; en un filtro de fecha, `@semana` y `@mes` representan la semana actual de lunes a domingo y el mes actual. Tareas tiene `Responsable` y `FechaFinalizacion`; esta última se registra al marcar `Completada` y se borra al desmarcarla.
- **Anchura de columnas:** un doble clic en el separador de cabeceras ajusta la columna al título y al contenido de los registros, con un máximo de 600 píxeles. Una columna final vacía ocupa el espacio sobrante y cambia de ancho al redimensionar la ventana o las otras columnas.
- **Editar:** un doble clic sobre una celda de datos, o el botón **Editar**, abre el registro seleccionado en un formulario modal. Los dobles clics sobre la cabecera o la columna vacía no abren el editor.
- **Nuevo:** abre el mismo formulario con un registro vacío.
- **Formulario genérico:** crea controles según los campos del CDS: edición de texto, números y fechas, casillas para booleanos y áreas de texto para memos. Marca los campos obligatorios con `*`; las fechas siguen el formato regional de Windows.
- **Grupos del editor:** el modal Nuevo/Editar agrupa los campos por CDS según las secciones `[<CDS>_Editor]` de `DelphiCDSDemo.ini` (solo si existe una sección con `GroupCount` mayor que cero; `Mode` por CDS). El desplegable **Vista** cambia entre **Grupos**, **Pestañas** y **Acordeón** (plegado independiente por grupo) y guarda el modo en el ini. Si falta esa sección, el editor muestra todos los campos en una lista simple, sin selector de vista y sin crear ninguna sección. Con grupos configurados, los campos no listados van a `Otros`.
- **Guardar y cancelar:** **Guardar** valida mediante `Post`. **Cancelar** o cerrar el formulario descarta la edición en curso. Si falla el guardado, se muestra el error y el formulario permanece abierto.
- **Borrar:** solicita confirmación antes de eliminar el registro seleccionado.
- **Exportar:** el botón **Exportar...** guarda los registros visibles (con filtros y orden actuales) en un CSV con separador `;`. Incluye solo las columnas visibles en su orden, con `DisplayLabel` como cabecera y `DisplayText` como valor. El fichero es UTF-8 con BOM, con entrecomillado mínimo (`;`, `"` o saltos) y nombre por defecto `<CDS>.csv`.

## Compilar y ejecutar

Abra [DelphiCDSDemo.dpr](DelphiCDSDemo.dpr) en Delphi 7 y compile. Si `dcc32` está en `PATH`, puede hacerlo desde la raíz del proyecto:

```powershell
dcc32 -Q DelphiCDSDemo.dpr
.\DelphiCDSDemo.exe
```

El proyecto incluye `MidasLib` para usar el CDS localmente. La compilación genera el ejecutable en la raíz; el archivo `.exe` no se versiona.

## Alcance y archivos

Los cambios en los registros se pierden al cerrar la aplicación; solo se guarda la configuración de las vistas. No se llama a `SaveToFile` ni a `ApplyUpdates`, y no hay proveedor de base de datos. El editor no incluye controles para BLOB binarios, campos anidados ni `lookup`.

- [DemoData.pas](DemoData.pas): define y carga los cuatro CDS.
- [MainForm.pas](MainForm.pas): selector, grid, búsqueda, filtros, ordenación y acciones.
- [ColumnFilter.pas](ColumnFilter.pas): condiciones y diálogo de filtro por columna.
- [ColumnChooser.pas](ColumnChooser.pas): diálogo para mostrar, ocultar y reordenar columnas.
- [GroupChooser.pas](GroupChooser.pas): diálogo para agregar, quitar y reordenar niveles de agrupación.
- [RecordEditor.pas](RecordEditor.pas): formulario modal generado a partir de los campos.
- [DelphiCDSDemo.dpr](DelphiCDSDemo.dpr): entrada del proyecto.

`SmokeViews.dpr` recorre los cinco tipos en los cuatro CDS y comprueba lista, tarjetas, kanban y expansión de grupos. `SmokeRelativeFilters.dpr` comprueba los filtros relativos y la fecha de finalización. Compile ambos con `dcc32 -Q` y ejecute sus `.exe`. Para la verificación visual y de interacción, recorra las pruebas de aceptación de `SPEC_VISTAS_SETUP.md` y `SPEC_VISTAS.md`, además de la navegación, CRUD, búsqueda, autoajuste y redimensionamiento del grid.

## Trabajo pendiente

Las decisiones y el plan de evolución de las vistas constan en [SPEC_VISTAS_SETUP.md](SPEC_VISTAS_SETUP.md), [SPEC_VISTAS.md](SPEC_VISTAS.md) y [PLAN_TRABAJO_VISTAS.md](PLAN_TRABAJO_VISTAS.md). La agrupación está descrita en [PLAN_AGRUPACION.md](PLAN_AGRUPACION.md).
