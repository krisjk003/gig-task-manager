import 'package:dartz/dartz.dart';
import 'package:gig_task_manager/core/errors/exceptions.dart';
import 'package:gig_task_manager/core/errors/failures.dart';
import 'package:gig_task_manager/features/tasks/data/datasources/task_remote_datasource.dart';
import 'package:gig_task_manager/features/tasks/data/models/task_model.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:gig_task_manager/features/tasks/domain/repositories/task_repository.dart';

/// Concrete implementation of [TaskRepository].
class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource _remoteDataSource;

  TaskRepositoryImpl(this._remoteDataSource);

  @override
  Stream<List<TaskEntity>> watchTasks(String userId) {
    return _remoteDataSource.watchTasks(userId);
  }

  @override
  Future<Either<Failure, TaskEntity>> createTask(TaskEntity task) async {
    try {
      final model = TaskModel.fromEntity(task);
      final created = await _remoteDataSource.createTask(model);
      return Right(created);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return const Left(ServerFailure('Failed to create task.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateTask(TaskEntity task) async {
    try {
      final model = TaskModel.fromEntity(task);
      await _remoteDataSource.updateTask(model);
      return const Right(unit);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return const Left(ServerFailure('Failed to update task.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteTask({
    required String userId,
    required String taskId,
  }) async {
    try {
      await _remoteDataSource.deleteTask(userId: userId, taskId: taskId);
      return const Right(unit);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return const Left(ServerFailure('Failed to delete task.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> toggleTaskCompletion({
    required String userId,
    required String taskId,
    required bool completed,
  }) async {
    try {
      await _remoteDataSource.toggleTaskCompletion(
        userId: userId,
        taskId: taskId,
        completed: completed,
      );
      return const Right(unit);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return const Left(ServerFailure('Failed to update task.'));
    }
  }
}
