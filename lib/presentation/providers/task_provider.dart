import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:taskflow/data/datasources/local/database_helper.dart';
import 'package:taskflow/data/datasources/local/task_local_ds.dart';
import 'package:taskflow/data/repositories/task_repository_impl.dart';
import 'package:taskflow/domain/entities/task.dart';
import 'package:taskflow/domain/repositories/task_repository.dart';
import 'package:taskflow/domain/usecases/tasks/assign_task_usecase.dart';
import 'package:taskflow/domain/usecases/tasks/create_task_usecase.dart';
import 'package:taskflow/domain/usecases/tasks/delete_task_usecase.dart';
import 'package:taskflow/domain/usecases/tasks/get_tasks_usecase.dart';
import 'package:taskflow/domain/usecases/tasks/update_task_usecase.dart';

final taskLocalDsProvider = Provider<TaskLocalDataSource>((ref) {
  return TaskLocalDataSource(DatabaseHelper.instance);
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(ref.watch(taskLocalDsProvider));
});

final getTasksUseCaseProvider = Provider((ref) {
  return GetTasksUseCase(ref.watch(taskRepositoryProvider));
});

final createTaskUseCaseProvider = Provider((ref) {
  return CreateTaskUseCase(ref.watch(taskRepositoryProvider));
});

final updateTaskUseCaseProvider = Provider((ref) {
  return UpdateTaskUseCase(ref.watch(taskRepositoryProvider));
});

final deleteTaskUseCaseProvider = Provider((ref) {
  return DeleteTaskUseCase(ref.watch(taskRepositoryProvider));
});

final assignTaskUseCaseProvider = Provider((ref) {
  return AssignTaskUseCase(ref.watch(taskRepositoryProvider));
});

final updateTaskStatusUseCaseProvider = Provider((ref) {
  return UpdateTaskStatusUseCase(ref.watch(taskRepositoryProvider));
});

final taskFilterProvider = StateProvider<String?>((ref) => null);

final tasksProvider =
    StateNotifierProvider<TasksNotifier, AsyncValue<List<Task>>>((ref) {
  return TasksNotifier(ref);
});

class TasksNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  final Ref _ref;

  TasksNotifier(this._ref) : super(const AsyncValue.loading()) {
    loadTasks();
  }

  Future<void> loadTasks({String? projectId, String? assigneeId}) async {
    state = const AsyncValue.loading();
    try {
      final useCase = _ref.read(getTasksUseCaseProvider);
      final tasks =
          await useCase(projectId: projectId, assigneeId: assigneeId);
      state = AsyncValue.data(tasks);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createTask(Task task) async {
    final useCase = _ref.read(createTaskUseCaseProvider);
    await useCase(task);
    await loadTasks();
  }

  Future<void> updateTask(Task task) async {
    final useCase = _ref.read(updateTaskUseCaseProvider);
    await useCase(task);
    await loadTasks();
  }

  Future<void> deleteTask(String id) async {
    final useCase = _ref.read(deleteTaskUseCaseProvider);
    await useCase(id);
    await loadTasks();
  }

  Future<void> updateStatus(String taskId, TaskStatus status) async {
    final useCase = _ref.read(updateTaskStatusUseCaseProvider);
    await useCase(taskId, status);
    await loadTasks();
  }

  Future<void> assignTask(String taskId, String? assigneeId) async {
    final useCase = _ref.read(assignTaskUseCaseProvider);
    await useCase(taskId, assigneeId);
    await loadTasks();
  }
}

final taskStatsProvider = Provider.family<Map<String, int>, String?>((ref, userId) {
  final tasksState = ref.watch(tasksProvider);

  return tasksState.maybeWhen(
    data: (tasks) {
      final filteredTasks = userId == null
          ? tasks
          : tasks.where((task) => task.creatorId == userId).toList();

      final todo =
          filteredTasks.where((task) => task.status == TaskStatus.todo).length;
      final inProgress = filteredTasks
          .where((task) => task.status == TaskStatus.inProgress)
          .length;
      final done =
          filteredTasks.where((task) => task.status == TaskStatus.done).length;

      return {
        'total': filteredTasks.length,
        'todo': todo,
        'inProgress': inProgress,
        'done': done,
      };
    },
    orElse: () => {
      'total': 0,
      'todo': 0,
      'inProgress': 0,
      'done': 0,
    },
  );
});
