import 'package:dartz/dartz.dart';
import 'package:gig_task_manager/core/errors/failures.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_entity.dart';

/// Abstract contract for task data operations.
abstract class TaskRepository {
  /// Returns a live stream of all tasks for [userId], sorted by due date.
  Stream<List<TaskEntity>> watchTasks(String userId);

  /// Creates a new task. Returns the created task entity.
  Future<Either<Failure, TaskEntity>> createTask(TaskEntity task);

  /// Updates an existing task.
  Future<Either<Failure, Unit>> updateTask(TaskEntity task);

  /// Deletes a task by [taskId] under [userId].
  Future<Either<Failure, Unit>> deleteTask({
    required String userId,
    required String taskId,
  });

  /// Toggles the completion status of a task.
  Future<Either<Failure, Unit>> toggleTaskCompletion({
    required String userId,
    required String taskId,
    required bool completed,
  });
}
