import 'dart:async';

import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository(this.items);

  final List<Task> items;
  Object? getTasksError;
  Object? createError;
  Completer<Task>? createCompleter;

  @override
  Future<List<Task>> getTasks() async {
    if (getTasksError case final error?) throw error;
    return List.of(items);
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    if (createError case final error?) throw error;
    final task =
        await (createCompleter?.future ??
            Future.value(
              Task(
                id: items.isEmpty
                    ? 1
                    : items
                              .map((item) => item.id)
                              .reduce((a, b) => a > b ? a : b) +
                          1,
                title: title,
                description: description,
                priority: priority,
                isCompleted: false,
                userId: 1,
              ),
            ));
    items.add(task);
    return task;
  }

  @override
  Future<void> updateTask(Task task) async => save(task);

  @override
  Future<void> deleteTask(int id) async {
    items.removeWhere((task) => task.id == id);
  }

  @override
  void save(Task task) {
    final index = items.indexWhere((item) => item.id == task.id);
    if (index >= 0) items[index] = task;
  }
}
