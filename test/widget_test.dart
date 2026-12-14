import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:taskflow/app/taskflow_app.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  Future<void> openTaskFlow(WidgetTester tester) async {
    appRouter.go('/');
    final viewModel = TasksViewModel(
      FakeTaskRepository([
        const Task(
          id: 1,
          title: 'Revisar apuntes de Flutter',
          description: 'Repasar widgets y navegación.',
          priority: 'Alta',
          isCompleted: false,
          userId: 1,
        ),
        const Task(
          id: 2,
          title: 'Subir evidencia al repositorio',
          description: 'Registrar el avance.',
          priority: 'Media',
          isCompleted: false,
          userId: 1,
        ),
      ]),
    );
    await viewModel.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>(
        create: (_) => viewModel,
        child: const TaskFlowApp(),
      ),
    );
  }

  testWidgets('muestra la lista de tareas', (WidgetTester tester) async {
    await openTaskFlow(tester);

    expect(find.text('Mis tareas'), findsOneWidget);
    expect(find.text('Revisar apuntes de Flutter'), findsOneWidget);
    expect(find.text('Subir evidencia al repositorio'), findsOneWidget);
  });

  testWidgets('valida los campos requeridos del formulario', (
    WidgetTester tester,
  ) async {
    await openTaskFlow(tester);
    await tester.tap(find.byTooltip('Nueva tarea'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Escribe un título.'), findsOneWidget);
    expect(find.text('Escribe una descripción.'), findsOneWidget);
    expect(find.text('Selecciona una prioridad.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'AB');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Usa al menos 3 caracteres.'), findsOneWidget);
  });

  testWidgets('devuelve un borrador válido y admite fecha opcional', (
    WidgetTester tester,
  ) async {
    await openTaskFlow(tester);
    await tester.tap(find.byTooltip('Nueva tarea'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).first,
      '  Comprar libros  ',
    );
    await tester.enterText(
      find.byType(TextFormField).last,
      '  Preparar los materiales del curso  ',
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alta').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Tarea creada'), findsOneWidget);
    expect(find.text('Mis tareas'), findsOneWidget);
  });

  testWidgets('permite elegir y quitar la fecha límite opcional', (
    WidgetTester tester,
  ) async {
    await openTaskFlow(tester);
    await tester.tap(find.byTooltip('Nueva tarea'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Elegir fecha límite (opcional)'));
    await tester.tap(find.text('Elegir fecha límite (opcional)'));
    await tester.pumpAndSettle();

    final today = DateTime.now();
    await tester.tap(find.text('${today.day}').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final day = today.day.toString().padLeft(2, '0');
    final month = today.month.toString().padLeft(2, '0');
    expect(
      find.text('Fecha límite: $day/$month/${today.year}'),
      findsOneWidget,
    );

    await tester.tap(find.text('Quitar fecha'));
    await tester.pumpAndSettle();
    expect(find.text('Elegir fecha límite (opcional)'), findsOneWidget);
  });

  testWidgets('cancelar regresa sin mostrar confirmación', (
    WidgetTester tester,
  ) async {
    await openTaskFlow(tester);
    await tester.tap(find.byTooltip('Nueva tarea'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('Mis tareas'), findsOneWidget);
    expect(find.textContaining('Formulario válido:'), findsNothing);
  });

  testWidgets('la ruta de detalle existente sigue funcionando', (
    WidgetTester tester,
  ) async {
    await openTaskFlow(tester);
    await tester.tap(find.text('Revisar apuntes de Flutter'));
    await tester.pumpAndSettle();

    expect(find.text('Detalle de tarea'), findsOneWidget);
    expect(find.text('Revisar apuntes de Flutter'), findsOneWidget);
  });

  testWidgets('abre configuración y guarda el nombre local', (
    WidgetTester tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() {
      SharedPreferencesAsyncPlatform.instance = null;
      appRouter.go('/');
    });

    await openTaskFlow(tester);
    await tester.tap(find.byTooltip('Configuración'));
    await tester.pumpAndSettle();

    expect(find.text('Configuración'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'Estudiante',
    );

    await tester.enterText(find.byType(TextField), 'Lucía');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Nombre guardado'), findsOneWidget);
  });
}
