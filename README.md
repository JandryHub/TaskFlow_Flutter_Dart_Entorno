# TaskFlow

Aplicación Flutter para que estudiantes organicen tareas académicas, consulten su estado y filtren los pendientes. La lista se obtiene de una API de práctica; los cambios remotos no son permanentes.

## Requisitos

- Flutter SDK compatible con la restricción Dart `^3.13.7` del proyecto.
- Android SDK y un emulador Android o teléfono para ejecutar en Android.
- Conexión a internet para cargar y enviar solicitudes a JSONPlaceholder.

También se puede ejecutar en Chrome con Flutter Web.

## Instalación y ejecución

Desde la raíz de `TaskFlow`:

```sh
flutter pub get
flutter run
```

Para Chrome:

```sh
flutter run -d chrome
```

## Arquitectura

El flujo de tareas es **Vista → ViewModel → Repository → TaskApiService → API**.

- `lib/main.dart`: crea el repositorio remoto, el ViewModel y la aplicación.
- `lib/app/taskflow_app.dart`: tema, router y rutas `/`, `/new`, `/task/:id` y `/settings`.
- `lib/features/tasks/domain/task.dart`: modelo `Task` y conversión JSON.
- `lib/features/tasks/data/task_api_service.dart`: solicitudes HTTP a la API.
- `lib/features/tasks/data/remote_task_repository.dart`: adapta las respuestas y errores de la API al contrato del repositorio.
- `lib/features/tasks/data/task_repository.dart`: contrato de operaciones de tareas.
- `lib/features/tasks/presentation/tasks_view_model.dart`: estado de la lista, operaciones y filtros en memoria.
- `lib/features/tasks/presentation/task_list_screen.dart` y `task_search_controls.dart`: lista, búsqueda y filtros.
- `lib/features/tasks/presentation/task_detail_screen.dart`: detalle y acciones para editar, completar y eliminar.
- `lib/features/tasks/presentation/task_form_screen.dart`: formulario para crear tareas.
- `lib/core/user_preferences.dart` y `settings_screen.dart`: preferencia local del nombre; no implementan autenticación.
- `test/`: pruebas del modelo, ViewModel, widgets y preferencias con repositorio de prueba.

`LocalTaskRepository` es una implementación local de ejemplo; la aplicación inicia con `RemoteTaskRepository`.

## API y limitaciones

- Base URL: `https://jsonplaceholder.typicode.com`.
- Lista: `GET /todos?userId=2`; la respuesta aporta `id`, `title`, `completed` y `userId`.
- El modelo completa los campos ausentes `description` y `priority` con valores indicativos de que la API no los proporciona.
- El detalle se obtiene de la tarea ya cargada en la lista; no realiza una consulta individual.
- Escrituras: `POST /todos`, `PATCH /todos/:id` y `DELETE /todos/:id`. La creación envía título, estado inicial y `userId`; descripción y prioridad se mantienen en el modelo local.
- JSONPlaceholder simula las escrituras y no conserva los cambios como una base de datos real. Después de volver a cargar la lista o reiniciar la app, pueden reaparecer los datos originales.
- La búsqueda y el filtro de pendientes solo derivan una vista de las tareas cargadas; no eliminan datos del repositorio.
- El nombre de Configuración se guarda localmente con SharedPreferences. No es una sesión autenticada y no se almacenan tokens.

## Verificación y pruebas

Desde la raíz del proyecto:

```sh
dart format lib test
flutter analyze
flutter test
```

Las pruebas usan datos controlados y no necesitan consultar JSONPlaceholder.

## Entrega final (Sesión 16)

La presentación escrita y la lista de pendientes de la entrega están en [`docs/entrega-final.md`](docs/entrega-final.md). Para generar el APK de Android release, ejecuta `flutter build apk --release`; el resultado esperado está en `build/app/outputs/flutter-apk/app-release.apk`. Antes de entregar, instala y prueba ese APK en un dispositivo Android y completa las capturas indicadas en la presentación.

## Capturas de referencia

Para documentar la app, captura la lista, el detalle, el formulario y un estado de manejo de errores. Para la sesión 14, captura la lista con filtros activos y la lista recuperada después de **Limpiar filtros**. Las capturas son evidencia de la interfaz; no reemplazan `flutter analyze` ni `flutter test`.

## Lista de verificación de entrega (Sesión 15)

Las comprobaciones automáticas se ejecutan con los comandos anteriores. Completa estas verificaciones manuales en un dispositivo o navegador antes de marcar la entrega como lista:

- [ ] La app inicia y carga tareas desde la API.
- [ ] La lista y el detalle muestran la tarea seleccionada.
- [ ] Crear, editar y eliminar muestran el resultado correspondiente; ante error, se muestra un mensaje.
- [ ] Reintentar recupera la lista después de una carga fallida.
- [ ] Búsqueda, filtro, limpieza y preferencia local funcionan.
- [ ] Otra persona puede seguir estas instrucciones para instalar y ejecutar el proyecto.
- [x] `dart format lib test` termina sin cambios.
- [x] `flutter analyze` termina sin problemas.
- [x] `flutter test` completa las 19 pruebas.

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

### Pantallas

Lista: tarjetas de tareas, búsqueda, filtro de pendientes y acción para crear.
Detalle: información completa y acciones para completar, editar el título o eliminar.
Formulario: título, descripción, prioridad y fecha límite opcional.

### Requisitos no funcionales

La navegación debe tener textos comprensibles.
Un id inexistente debe mostrar un mensaje en vez de cerrar la app.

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