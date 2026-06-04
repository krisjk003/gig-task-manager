import 'package:dartz/dartz.dart';
import 'package:gig_task_manager/core/errors/failures.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:gig_task_manager/features/tasks/domain/repositories/task_repository.dart';

/// Watch real-time task stream for a user.
class WatchTasksUseCase {
  final TaskRepository _repository;
  WatchTasksUseCase(this._repository);

  Stream<List<TaskEntity>> call(String userId) {
    return _repository.watchTasks(userId);
  }
}

/// Create a new task.
class CreateTaskUseCase {
  final TaskRepository _repository;
  CreateTaskUseCase(this._repository);

  Future<Either<Failure, TaskEntity>> call(TaskEntity task) {
    return _repository.createTask(task);
  }
}

/// Update an existing task.
class UpdateTaskUseCase {
  final TaskRepository _repository;
  UpdateTaskUseCase(this._repository);

  Future<Either<Failure, Unit>> call(TaskEntity task) {
    return _repository.updateTask(task);
  }
}

/// Delete a task.
class DeleteTaskUseCase {
  final TaskRepository _repository;
  DeleteTaskUseCase(this._repository);

  Future<Either<Failure, Unit>> call({
    required String userId,
    required String taskId,
  }) {
    return _repository.deleteTask(userId: userId, taskId: taskId);
  }
}

/// Toggle task completion status.
class ToggleTaskCompletionUseCase {
  final TaskRepository _repository;
  ToggleTaskCompletionUseCase(this._repository);

  Future<Either<Failure, Unit>> call({
    required String userId,
    required String taskId,
    required bool completed,
  }) {
    return _repository.toggleTaskCompletion(
      userId: userId,
      taskId: taskId,
      completed: completed,
    );
  }
}
