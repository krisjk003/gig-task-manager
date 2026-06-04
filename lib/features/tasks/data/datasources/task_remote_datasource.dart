import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gig_task_manager/core/errors/exceptions.dart';
import 'package:gig_task_manager/features/tasks/data/models/task_model.dart';

/// Handles all Firestore operations for tasks.
abstract class TaskRemoteDataSource {
  Stream<List<TaskModel>> watchTasks(String userId);
  Future<TaskModel> createTask(TaskModel task);
  Future<void> updateTask(TaskModel task);
  Future<void> deleteTask({required String userId, required String taskId});
  Future<void> toggleTaskCompletion({
    required String userId,
    required String taskId,
    required bool completed,
  });
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  final FirebaseFirestore _firestore;

  TaskRemoteDataSourceImpl({required FirebaseFirestore firestore})
      : _firestore = firestore;

  /// Returns the tasks collection reference for a user.
  CollectionReference<Map<String, dynamic>> _tasksRef(String userId) {
    return _firestore.collection('users').doc(userId).collection('tasks');
  }

  @override
  Stream<List<TaskModel>> watchTasks(String userId) {
    return _tasksRef(userId)
        .orderBy('dueDate', descending: false)
        .snapshots()
        .handleError((error) {
      throw DatabaseException('Failed to load tasks: $error');
    }).map((snapshot) {
      // Filter out documents with null dueDate separately, then combine
      final withDueDate = snapshot.docs
          .where((doc) {
            final data = doc.data();
            return data['dueDate'] != null;
          })
          .map((doc) => TaskModel.fromFirestore(doc))
          .toList();

      final withoutDueDate = snapshot.docs
          .where((doc) {
            final data = doc.data();
            return data['dueDate'] == null;
          })
          .map((doc) => TaskModel.fromFirestore(doc))
          .toList();

      // Sort by dueDate ascending, null dates at end
      withDueDate.sort((a, b) {
        if (a.dueDate == null && b.dueDate == null) return 0;
        if (a.dueDate == null) return 1;
        if (b.dueDate == null) return -1;
        return a.dueDate!.compareTo(b.dueDate!);
      });

      return [...withDueDate, ...withoutDueDate];
    });
  }

  @override
  Future<TaskModel> createTask(TaskModel task) async {
    try {
      final docRef = await _tasksRef(task.userId).add(task.toFirestore());
      final snapshot = await docRef.get();
      return TaskModel.fromFirestore(snapshot);
    } catch (e) {
      throw DatabaseException('Failed to create task: $e');
    }
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    try {
      await _tasksRef(task.userId).doc(task.id).update(task.toFirestore());
    } catch (e) {
      throw DatabaseException('Failed to update task: $e');
    }
  }

  @override
  Future<void> deleteTask({
    required String userId,
    required String taskId,
  }) async {
    try {
      await _tasksRef(userId).doc(taskId).delete();
    } catch (e) {
      throw DatabaseException('Failed to delete task: $e');
    }
  }

  @override
  Future<void> toggleTaskCompletion({
    required String userId,
    required String taskId,
    required bool completed,
  }) async {
    try {
      await _tasksRef(userId).doc(taskId).update({
        'completed': completed,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw DatabaseException('Failed to update task: $e');
    }
  }
}
