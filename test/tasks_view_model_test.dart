import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  test('is empty after loading zero tasks', () async {
    final model = TasksViewModel(FakeTaskRepository([]));

    await model.loadTasks();

    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
  });

  test('sets an error when loading fails', () async {
    final model = TasksViewModel(
      FakeTaskRepository([])..getTasksError = Exception('load failed'),
    );

    await model.loadTasks();

    expect(model.isEmpty, isFalse);
    expect(model.errorMessage, 'No se pudieron cargar las tareas.');
    expect(model.isLoading, isFalse);
  });

  test(
    'filters tasks by title and pending state without changing the list',
    () async {
      final model = TasksViewModel(FakeTaskRepository([_task, _completedTask]));
      await model.loadTasks();

      model.setQuery(' tArEa ');
      expect(model.visibleTasks, hasLength(2));

      model.setOnlyPending(true);
      expect(model.visibleTasks, [_task]);
      expect(model.tasks, hasLength(2));

      model.setQuery('sin coincidencias');
      expect(model.visibleTasks, isEmpty);

      model.clearFilters();
      expect(model.query, isEmpty);
      expect(model.onlyPending, isFalse);
      expect(model.visibleTasks, [_task, _completedTask]);
    },
  );

  test('blocks duplicate writes and releases the saving state', () async {
    final repository = FakeTaskRepository([])
      ..createCompleter = Completer<Task>();
    final viewModel = TasksViewModel(repository);
    final firstWrite = viewModel.createTask('Tarea', '', 'Media');

    expect(viewModel.isSaving, isTrue);
    await expectLater(
      viewModel.createTask('Otra tarea', '', 'Baja'),
      throwsA(isA<TaskFailure>()),
    );

    repository.createCompleter!.complete(_task);
    await firstWrite;

    expect(viewModel.isSaving, isFalse);
    expect(viewModel.tasks, [_task]);
  });

  test('releases the saving state after a failed write', () async {
    final repository = FakeTaskRepository([])
      ..createError = const TaskFailure('Revisa tu conexión a internet.');
    final viewModel = TasksViewModel(repository);

    await expectLater(
      viewModel.createTask('Tarea', '', 'Media'),
      throwsA(isA<TaskFailure>()),
    );

    expect(viewModel.isSaving, isFalse);
    expect(viewModel.tasks, isEmpty);
  });
}

const _task = Task(
  id: 1,
  title: 'Tarea pendiente',
  description: '',
  priority: 'Media',
  isCompleted: false,
  userId: 2,
);

const _completedTask = Task(
  id: 2,
  title: 'Tarea completada',
  description: '',
  priority: 'Media',
  isCompleted: true,
  userId: 2,
);
