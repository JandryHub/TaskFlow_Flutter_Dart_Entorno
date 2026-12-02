import 'package:flutter/material.dart';

import '../../../core/task_failure.dart';

void showTaskError(BuildContext context, Object error, String fallbackMessage) {
  final message = switch (error) {
    TaskFailure(:final message) => message,
    _ => fallbackMessage,
  };
  if (error is! TaskFailure) {
    debugPrint('Error inesperado en una operación de tareas: $error');
  }
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
