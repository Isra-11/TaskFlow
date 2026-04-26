import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:taskflow/data/datasources/local/database_helper.dart';
import 'package:taskflow/data/datasources/local/project_local_ds.dart';
import 'package:taskflow/data/repositories/project_repository_impl.dart';
import 'package:taskflow/domain/entities/project.dart';
import 'package:taskflow/domain/repositories/project_repository.dart';
import 'package:taskflow/domain/usecases/projects/create_project_usecase.dart';
import 'package:taskflow/domain/usecases/projects/delete_project_usecase.dart';
import 'package:taskflow/domain/usecases/projects/get_projects_usecase.dart';
import 'package:taskflow/domain/usecases/projects/update_project_usecase.dart';
import 'package:taskflow/presentation/providers/auth_provider.dart';

// ── Dependencies ──────────────────────────────────────────────────────────────

final projectLocalDsProvider = Provider<ProjectLocalDataSource>((ref) {
  return ProjectLocalDataSource(DatabaseHelper.instance);
});

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  return ProjectRepositoryImpl(ref.watch(projectLocalDsProvider));
});

// ── Use cases ─────────────────────────────────────────────────────────────────

final getProjectsUseCaseProvider = Provider((ref) =>
    GetProjectsUseCase(ref.watch(projectRepositoryProvider)));

final createProjectUseCaseProvider = Provider((ref) =>
    CreateProjectUseCase(ref.watch(projectRepositoryProvider)));

final updateProjectUseCaseProvider = Provider((ref) =>
    UpdateProjectUseCase(ref.watch(projectRepositoryProvider)));

final deleteProjectUseCaseProvider = Provider((ref) =>
    DeleteProjectUseCase(ref.watch(projectRepositoryProvider)));

// ── Projects state ────────────────────────────────────────────────────────────

final projectsProvider =
    StateNotifierProvider<ProjectsNotifier, AsyncValue<List<Project>>>((ref) {
  return ProjectsNotifier(ref);
});

class ProjectsNotifier extends StateNotifier<AsyncValue<List<Project>>> {
  final Ref _ref;

  ProjectsNotifier(this._ref) : super(const AsyncValue.loading()) {
    loadProjects();
  }

  Future<void> loadProjects() async {
    state = const AsyncValue.loading();
    try {
      final userId = _ref.read(authStateProvider).value?.id;
      final useCase = _ref.read(getProjectsUseCaseProvider);
      final projects = await useCase(userId: userId);
      state = AsyncValue.data(projects);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createProject(Project project) async {
    try {
      final useCase = _ref.read(createProjectUseCaseProvider);
      await useCase(project);
      await loadProjects();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProject(Project project) async {
    try {
      final useCase = _ref.read(updateProjectUseCaseProvider);
      await useCase(project);
      await loadProjects();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteProject(String id) async {
    try {
      final useCase = _ref.read(deleteProjectUseCaseProvider);
      await useCase(id);
      await loadProjects();
    } catch (e) {
      rethrow;
    }
  }
}

// ── Single project ────────────────────────────────────────────────────────────

final projectByIdProvider =
    FutureProvider.family<Project?, String>((ref, id) async {
  final repo = ref.watch(projectRepositoryProvider);
  return repo.getProjectById(id);
});