# Presentación escrita de TaskFlow

## 1. Proyecto

- Repositorio: https://github.com/JandryHub/TaskFlow_Flutter_Dart_Entorno
- APK: `build/app/outputs/flutter-apk/app-release.apk` (compilado correctamente; 54,067,513 bytes / 51.6 MiB; artefacto local que debe adjuntarse o publicarse para que otras personas lo descarguen).
- Problema que resuelve: TaskFlow ayuda a organizar tareas académicas mostrando su título, prioridad y estado. Permite consultar el detalle, crear tareas y gestionar las tareas cargadas.
- Usuario objetivo: estudiantes que necesitan organizar sus actividades académicas.
- Historial: el repositorio muestra 16 commits en orden cronológico correspondientes a las sesiones 1 a 16.

## 2. Resultado de la aplicación

Agrega las cuatro capturas reales en `docs/capturas/` y conserva estos nombres:

![Listado remoto de tareas](capturas/01-lista.png)

La lista muestra las tareas cargadas desde JSONPlaceholder.

![Detalle de una tarea](capturas/02-detalle.png)

El detalle corresponde a una tarea seleccionada en la lista.

![Formulario y validación](capturas/03-formulario.png)

El formulario muestra los campos y la validación del título.

![Error recuperable y Reintentar](capturas/04-error.png)

La pantalla muestra el error de carga y la acción **Reintentar**.

Las imágenes aún deben tomarse de la aplicación; no se incluyen capturas simuladas.

## 3. Cómo funciona

- Arquitectura: Vista → ViewModel → Repository → TaskApiService → API.
- API: `https://jsonplaceholder.typicode.com`. TaskFlow consulta `GET /todos?userId=2`, crea con `POST /todos`, actualiza con `PATCH /todos/:id` y elimina con `DELETE /todos/:id`.
- Flujo de aceptación: comprueba manualmente la carga de la lista, la apertura del detalle y una operación CRUD antes de marcar esta entrega como probada.
- Pruebas ejecutadas: `dart format lib test` terminó sin cambios, `flutter analyze` no encontró problemas y `flutter test` aprobó las 19 pruebas.
- Limitación conocida: JSONPlaceholder simula las escrituras y no conserva los cambios como una base de datos real. La respuesta remota no proporciona descripción ni prioridad.

## Pendientes antes de entregar

- [ ] Sustituir/adjuntar las cuatro capturas reales en `docs/capturas/`.
- [x] Compilar el APK release.
- [ ] Instalar el APK en Android y completar la prueba de aceptación; el emulador quedó offline y no hay teléfono conectado en este entorno.
- [x] Confirmar al menos 16 commits visibles en el historial remoto.
- [ ] Publicar o adjuntar el APK y actualizar este documento con su forma real de descarga.
