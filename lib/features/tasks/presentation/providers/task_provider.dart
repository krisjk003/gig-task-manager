import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gig_task_manager/features/auth/presentation/providers/auth_provider.dart';
import 'package:gig_task_manager/features/tasks/data/datasources/task_remote_datasource.dart';
import 'package:gig_task_manager/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:gig_task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/task_usecases.dart';
import 'package:uuid/uuid.dart';

/// Available filter options for the task list.
enum TaskFilter {
  all,
  highPriority,
  mediumPriority,
  lowPriority,
  completed,
  incomplete;

  String get label {
    switch (this) {
      case TaskFilter.all:
        return 'All';
      case TaskFilter.highPriority:
        return 'High';
      case TaskFilter.mediumPriority:
        return 'Medium';
      case TaskFilter.lowPriority:
        return 'Low';
      case TaskFilter.completed:
        return 'Done';
      case TaskFilter.incomplete:
        return 'Pending';
    }
  }
}

// --- Data Layer Providers ---

final taskRemoteDataSourceProvider = Provider<TaskRemoteDataSource>((ref) {
  return TaskRemoteDataSourceImpl(
    firestore: ref.watch(firestoreProvider),
  );
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(ref.watch(taskRemoteDataSourceProvider));
});

// --- Use Case Providers ---

final watchTasksUseCaseProvider = Provider<WatchTasksUseCase>((ref) {
  return WatchTasksUseCase(ref.watch(taskRepositoryProvider));
});

final createTaskUseCaseProvider = Provider<CreateTaskUseCase>((ref) {
  return CreateTaskUseCase(ref.watch(taskRepositoryProvider));
});

final updateTaskUseCaseProvider = Provider<UpdateTaskUseCase>((ref) {
  return UpdateTaskUseCase(ref.watch(taskRepositoryProvider));
});

final deleteTaskUseCaseProvider = Provider<DeleteTaskUseCase>((ref) {
  return DeleteTaskUseCase(ref.watch(taskRepositoryProvider));
});

final toggleTaskCompletionUseCaseProvider =
    Provider<ToggleTaskCompletionUseCase>((ref) {
  return ToggleTaskCompletionUseCase(ref.watch(taskRepositoryProvider));
});

// --- Task Stream Provider ---

/// Live stream of all tasks for the current user.
final tasksStreamProvider = StreamProvider<List<TaskEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const Stream.empty();
  return ref.watch(watchTasksUseCaseProvider).call(user.uid);
});

// --- Filter & Search State ---

final taskFilterProvider = StateProvider<TaskFilter>((ref) => TaskFilter.all);

final taskSearchQueryProvider = StateProvider<String>((ref) => '');

/// Filtered and searched tasks derived from the stream.
final filteredTasksProvider = Provider<AsyncValue<List<TaskEntity>>>((ref) {
  final tasksAsync = ref.watch(tasksStreamProvider);
  final filter = ref.watch(taskFilterProvider);
  final query = ref.watch(taskSearchQueryProvider).toLowerCase().trim();

  return tasksAsync.whenData((tasks) {
    var filtered = tasks;

    // Apply filter
    switch (filter) {
      case TaskFilter.all:
        break;
      case TaskFilter.highPriority:
        filtered = filtered.where((t) => t.priority == Priority.high).toList();
        break;
      case TaskFilter.mediumPriority:
        filtered =
            filtered.where((t) => t.priority == Priority.medium).toList();
        break;
      case TaskFilter.lowPriority:
        filtered = filtered.where((t) => t.priority == Priority.low).toList();
        break;
      case TaskFilter.completed:
        filtered = filtered.where((t) => t.completed).toList();
        break;
      case TaskFilter.incomplete:
        filtered = filtered.where((t) => !t.completed).toList();
        break;
    }

    // Apply search query
    if (query.isNotEmpty) {
      filtered = filtered.where((t) {
        return t.title.toLowerCase().contains(query) ||
            t.description.toLowerCase().contains(query);
      }).toList();
    }

    return filtered;
  });
});

// --- Task CRUD Notifier ---

class TaskNotifier extends StateNotifier<AsyncValue<void>> {
  final CreateTaskUseCase _create;
  final UpdateTaskUseCase _update;
  final DeleteTaskUseCase _delete;
  final ToggleTaskCompletionUseCase _toggle;
  final Uuid _uuid = const Uuid();

  TaskNotifier({
    required CreateTaskUseCase create,
    required UpdateTaskUseCase update,
    required DeleteTaskUseCase delete,
    required ToggleTaskCompletionUseCase toggle,
  })  : _create = create,
        _update = update,
        _delete = delete,
        _toggle = toggle,
        super(const AsyncValue.data(null));

  /// Create a new task for [userId].
  Future<String?> createTask({
    required String userId,
    required String title,
    required String description,
    DateTime? dueDate,
    Priority priority = Priority.medium,
  }) async {
    state = const AsyncValue.loading();

    final task = TaskEntity(
      id: _uuid.v4(), // Temporary ID; Firestore will assign the real one
      userId: userId,
      title: title,
      description: description,
      dueDate: dueDate,
      priority: priority,
      completed: false,
      createdAt: DateTime.now(),
    );

    final result = await _create(task);
    return result.fold(
      (failure) {
        state = const AsyncValue.data(null);
        return failure.message;
      },
      (_) {
        state = const AsyncValue.data(null);
        return null;
      },
    );
  }

  /// Update an existing task.
  Future<String?> updateTask(TaskEntity task) async {
    state = const AsyncValue.loading();
    final result = await _update(task);
    return result.fold(
      (failure) {
        state = const AsyncValue.data(null);
        return failure.message;
      },
      (_) {
        state = const AsyncValue.data(null);
        return null;
      },
    );
  }

  /// Delete a task.
  Future<String?> deleteTask({
    required String userId,
    required String taskId,
  }) async {
    state = const AsyncValue.loading();
    final result = await _delete(userId: userId, taskId: taskId);
    return result.fold(
      (failure) {
        state = const AsyncValue.data(null);
        return failure.message;
      },
      (_) {
        state = const AsyncValue.data(null);
        return null;
      },
    );
  }

  /// Toggle task completion.
  Future<String?> toggleCompletion({
    required String userId,
    required String taskId,
    required bool completed,
  }) async {
    final result = await _toggle(
      userId: userId,
      taskId: taskId,
      completed: completed,
    );
    return result.fold(
      (failure) => failure.message,
      (_) => null,
    );
  }
}

final taskNotifierProvider =
    StateNotifierProvider<TaskNotifier, AsyncValue<void>>((ref) {
  return TaskNotifier(
    create: ref.watch(createTaskUseCaseProvider),
    update: ref.watch(updateTaskUseCaseProvider),
    delete: ref.watch(deleteTaskUseCaseProvider),
    toggle: ref.watch(toggleTaskCompletionUseCaseProvider),
  );
});
