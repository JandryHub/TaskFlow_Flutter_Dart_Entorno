import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/task_failure.dart';
import '../domain/task.dart';
import 'task_api_service.dart';
import 'task_repository.dart';

class RemoteTaskRepository implements TaskRepository {
  RemoteTaskRepository(this._apiService);

  final TaskApiService _apiService;
  List<Task> _tasks = [];

  @override
  Future<List<Task>> getTasks() async {
    _tasks = await _withFailureTranslation(_apiService.getTasks);
    return List.unmodifiable(_tasks);
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    final response = await _withFailureTranslation(
      () => _apiService.createTask(title),
    );
    final task = Task(
      id: response.id,
      title: title,
      description: description,
      priority: priority,
      isCompleted: false,
      userId: response.userId,
    );
    _tasks = [..._tasks, task];
    return task;
  }

  @override
  Future<void> updateTask(Task task) async {
    await _withFailureTranslation(() => _apiService.updateTask(task));
    save(task);
  }

  @override
  Future<void> deleteTask(int id) async {
    await _withFailureTranslation(() => _apiService.deleteTask(id));
    _tasks = _tasks.where((task) => task.id != id).toList();
  }

  Future<T> _withFailureTranslation<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on DioException catch (error) {
      debugPrint('Error de API de tareas: $error');
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        throw const TaskFailure('El servidor tardó demasiado.');
      }
      final statusCode = error.response?.statusCode;
      if (statusCode != null) {
        throw TaskFailure('La API respondió con HTTP $statusCode.');
      }
      if (error.type == DioExceptionType.connectionError) {
        throw const TaskFailure('Revisa tu conexión a internet.');
      }
      throw const TaskFailure('Ocurrió un problema inesperado.');
    } on FormatException catch (error) {
      debugPrint('Respuesta inválida de la API de tareas: $error');
      throw const TaskFailure('La API devolvió datos inesperados.');
    }
  }

  @override
  void save(Task task) {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index == -1) return;
    _tasks[index] = task;
  }
}
