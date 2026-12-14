# TaskFlow

Aplicación Flutter para organizar tareas académicas.

## Ejecutar el proyecto

```sh
flutter pub get
flutter run
```

Para ejecutar la aplicación web en Chrome:

```sh
flutter run -d chrome
```

## Alcance de TaskFlow

Problema: necesito organizar actividades académicas y saber cuáles faltan.
Usuario objetivo: estudiante que planifica entregas semanales.

### Historias de usuario y criterios de aceptación

1. Como estudiante, quiero listar mis tareas para ver qué debo hacer.
   Criterio: la lista muestra título, prioridad y estado de cada tarea.
2. Como estudiante, quiero abrir una tarea para leer su descripción.
   Criterio: al tocar una tarjeta aparece el detalle de la tarea elegida.
3. Como estudiante, quiero crear una tarea para registrar un pendiente.
   Criterio: el formulario guarda una tarea válida y la lista la muestra.
4. Como estudiante, quiero editar una tarea para corregir sus datos.
   Criterio: los cambios guardados aparecen en lista y detalle.
5. Como estudiante, quiero eliminar una tarea terminada para limpiar la lista.
   Criterio: después de confirmar, la tarea desaparece de la lista.

### Modelo de datos

Task: id (entero único), title (texto), description (texto),
priority (Alta, Media o Baja), isCompleted (verdadero/falso),
userId (entero que identifica al usuario de prueba).

### Pantallas previstas

Lista: tarjetas de tareas y acción para crear.
Detalle: información completa y futuras acciones de editar o eliminar.
Formulario: campos de título, descripción y prioridad.

### Requisitos no funcionales

La navegación debe tener textos comprensibles.
Un id inexistente debe mostrar un mensaje en vez de cerrar la app.

### Contrato de API que necesitaremos

GET /tasks listar tareas
GET /tasks/:id consultar detalle
POST /tasks crear tarea
PATCH /tasks/:id actualizar tarea
DELETE /tasks/:id eliminar tarea

La API concreta se elegirá después. Estas rutas son requisitos, no
direcciones de un servidor ya conectado.

## API de tareas

- URL: `https://jsonplaceholder.typicode.com/todos`
- Filtro: `userId=2`
- Campos recibidos: `id`, `title`, `completed`, `userId`
- Valores completados por TaskFlow: `description` usa `Sin descripción (API)` y `priority` usa `Sin prioridad (API)`
- Marcar una tarea como completada solo modifica la copia en memoria. Reiniciar la aplicación vuelve a mostrar los datos remotos originales.

## Sesión 8: estados asíncronos

La lista distingue carga, tareas disponibles, respuesta vacía y error. Se puede consultar de nuevo con el botón de actualizar o deslizando la lista hacia abajo; después de un error, usa **Reintentar** para recuperar las tareas sin reiniciar la aplicación.

Para comprobar cada estado:

- **Carga:** limita temporalmente la velocidad de red del emulador y abre la lista.
- **Éxito:** usa conexión a internet y conserva `userId = 2` en `TaskApiService`.
- **Vacío:** cambia temporalmente `userId` a `9999` en `TaskApiService`; al terminar, restáuralo a `2`.
- **Error y reintento:** desactiva la conexión del emulador, actualiza la lista y pulsa **Reintentar** después de restablecer la conexión.

Una actualización vuelve a consultar el servidor, por lo que las marcas locales de completado pueden desaparecer.

## Sesión 9: formulario y validación

La lista permite abrir **Nueva tarea**. El formulario valida un título de al menos tres caracteres, una descripción y una prioridad; la fecha límite es opcional y se puede quitar antes de guardar. **Guardar** devuelve un borrador a la lista y muestra su título como confirmación local; todavía no crea una tarea en la API. **Cancelar** regresa sin mostrar confirmación. La ruta de detalle y las tareas existentes se mantienen sin cambios.

## Sesión 10: operaciones CRUD

TaskFlow puede crear, editar y eliminar tareas:

- **Crear:** el formulario devuelve un borrador y la lista confirma la creación solo después de recibir respuesta de la API.
- **Editar:** el detalle permite cambiar el título y el estado de completado.
- **Eliminar:** el detalle solicita confirmación antes de enviar la petición `DELETE`.
- **Mensajes:** los mensajes de éxito aparecen después de completar `POST`, `PATCH` o `DELETE`; los fallos muestran errores.

JSONPlaceholder simula las escrituras. Las respuestas permiten practicar las operaciones, pero las tareas creadas, editadas o eliminadas pueden reaparecer o regresar a sus valores originales al reiniciar o consultar nuevamente el servidor.

## Sesión 11: errores y resiliencia

Las operaciones distinguen errores de conexión, tiempo de espera, respuestas HTTP y datos inesperados. La interfaz muestra mensajes comprensibles y conserva los detalles técnicos en la consola; crear, editar y eliminar se deshabilitan mientras hay una escritura en curso. No se reintentan automáticamente las escrituras para evitar duplicados.

Para comprobarlo manualmente:

1. Abre la lista con conexión y carga las tareas.
2. Desactiva la conexión del emulador y crea una tarea; debe aparecer un mensaje de conexión y la lista no debe agregarla.
3. Vuelve a activar la conexión, abre el detalle y prueba editar o eliminar; los cambios solo se reflejan después de una respuesta correcta.
4. Para probar un error HTTP, cambia temporalmente en `TaskApiService` una ruta de escritura a una ruta inexistente, carga la app y guarda el mensaje con el estado HTTP. Restaura la ruta original al terminar.
5. Ejecuta `flutter analyze` y `flutter test` para verificar el proyecto.

Consulta la carpeta **Sesion 11** junto al proyecto para las instrucciones y la lista de capturas sugeridas.

## Sesión 12: pruebas unitarias y de widgets

Las pruebas cubren la conversión JSON del modelo, los estados vacío y error del ViewModel, la validación del formulario y la lista vacía. Usan un fake en memoria para que `flutter test` no dependa de internet ni de JSONPlaceholder.

Desde la carpeta del proyecto, ejecuta `dart format lib test`, `flutter analyze` y `flutter test`. La evidencia de esta sesión es la salida de `flutter test` sin fallos.

Consulta la carpeta **Sesion 12** junto al proyecto para las instrucciones de comprobación.

## Sesión 13: preferencia local

La pantalla **Configuración** permite guardar el nombre en el dispositivo mediante `SharedPreferencesAsync`. Si todavía no hay un nombre guardado, se muestra **Estudiante**. Es una preferencia local y no inicia sesión ni autentica al usuario; TaskFlow no guarda tokens.

Para comprobar la persistencia, guarda un nombre, cierra completamente la aplicación y vuelve a abrirla. El nombre debe seguir cargado en **Configuración**. Hot reload no reemplaza el cierre y reinicio para esta comprobación.

## Sesión 14: búsqueda y filtros

La lista permite buscar tareas por título sin distinguir mayúsculas, mostrar solo las pendientes y limpiar ambos filtros. Los resultados se calculan desde las tareas ya cargadas: filtrar no elimina ni modifica datos del Repository. Si los filtros no coinciden con ninguna tarea, aparece **No hay resultados para estos filtros.**; **Limpiar filtros** recupera la lista completa.

Los botones de icono de la barra de la lista tienen tooltips para accesibilidad. La carpeta **Sesion 14** junto al proyecto incluye los pasos de comprobación y capturas sugeridas.