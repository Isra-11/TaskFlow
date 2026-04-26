import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/core/constants/app_colors.dart';
import 'package:taskflow/domain/entities/task.dart';
import 'package:taskflow/presentation/providers/auth_provider.dart';
import 'package:taskflow/presentation/providers/project_provider.dart';
import 'package:taskflow/presentation/providers/task_provider.dart';
import 'package:taskflow/presentation/widgets/task/task_card.dart';

class ProjectDetailPage extends ConsumerStatefulWidget {
  final String projectId;
  const ProjectDetailPage({super.key, required this.projectId});

  @override
  ConsumerState<ProjectDetailPage> createState() =>
      _ProjectDetailPageState();
}

class _ProjectDetailPageState extends ConsumerState<ProjectDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(tasksProvider.notifier)
          .loadTasks(projectId: widget.projectId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final projectAsync = ref.watch(projectByIdProvider(widget.projectId));
    final tasksState = ref.watch(tasksProvider);
    final allUsers = ref.watch(allUsersProvider);
    final theme = Theme.of(context);

    return projectAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Erreur: $e'))),
      data: (project) {
        if (project == null) {
          return const Scaffold(
              body: Center(child: Text('Projet introuvable')));
        }

        final projectColor = Color(project.color);
        final tasks = tasksState.value ?? [];
        final todo =
            tasks.where((t) => t.status == TaskStatus.todo).length;
        final inProgress =
            tasks.where((t) => t.status == TaskStatus.inProgress).length;
        final done =
            tasks.where((t) => t.status == TaskStatus.done).length;
        final total = tasks.length;
        final progress = total == 0 ? 0.0 : done / total;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // ── Hero App Bar ────────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 180,
                pinned: true,
                leading: BackButton(onPressed: () => context.pop()),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined,
                        color: Colors.white),
                    onPressed: () =>
                        context.go('/projects/${project.id}/edit'),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          projectColor,
                          projectColor.withOpacity(0.7),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              project.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            if (project.description != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                project.description!,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.85),
                                  fontSize: 13,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // ── Progress ──────────────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Progression',
                            style: theme.textTheme.titleMedium),
                        Text('${(progress * 100).round()}%',
                            style: TextStyle(
                              color: projectColor,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Poppins',
                            )),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: projectColor.withOpacity(0.15),
                        valueColor:
                            AlwaysStoppedAnimation<Color>(projectColor),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Stats ─────────────────────────────────────────────
                    Row(
                      children: [
                        _MiniStat(
                            label: 'Total', value: total, color: projectColor),
                        const SizedBox(width: 10),
                        _MiniStat(
                            label: 'À faire',
                            value: todo,
                            color: AppColors.statusTodo),
                        const SizedBox(width: 10),
                        _MiniStat(
                            label: 'En cours',
                            value: inProgress,
                            color: AppColors.statusInProgress),
                        const SizedBox(width: 10),
                        _MiniStat(
                            label: 'Faites',
                            value: done,
                            color: AppColors.statusDone),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ── Members ───────────────────────────────────────────
                    Text('Membres', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 10),
                    allUsers.when(
                      data: (users) {
                        final members = users
                            .where((u) =>
                                project.memberIds.contains(u.id))
                            .toList();
                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: members.map((u) {
                            return Chip(
                              avatar: CircleAvatar(
                                backgroundColor:
                                    projectColor.withOpacity(0.2),
                                child: Text(
                                  u.name[0].toUpperCase(),
                                  style: TextStyle(
                                      color: projectColor,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12),
                                ),
                              ),
                              label: Text(u.name,
                                  style: const TextStyle(fontSize: 13)),
                            );
                          }).toList(),
                        );
                      },
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                    const SizedBox(height: 24),

                    // ── Tasks ─────────────────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Tâches du projet',
                            style: theme.textTheme.titleMedium),
                        TextButton.icon(
                          onPressed: () => context.go('/tasks/create'),
                          icon: const Icon(Icons.add_rounded, size: 16),
                          label: const Text('Ajouter'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    tasksState.when(
                      loading: () => const Center(
                          child: CircularProgressIndicator()),
                      error: (e, _) => Text('Erreur: $e'),
                      data: (t) => t.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                  child: Text('Aucune tâche dans ce projet')),
                            )
                          : Column(
                              children: t
                                  .map((task) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 10),
                                        child: TaskCard(
                                          task: task,
                                          onTap: () =>
                                              context.go('/tasks/${task.id}'),
                                          onStatusChange: (s) => ref
                                              .read(tasksProvider.notifier)
                                              .updateStatus(task.id, s),
                                        ),
                                      ))
                                  .toList(),
                            ),
                    ),
                    const SizedBox(height: 80),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _MiniStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text('$value',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: color,
                    fontFamily: 'Poppins')),
            Text(label,
                style: TextStyle(
                    fontSize: 10,
                    color: color.withOpacity(0.8),
                    fontFamily: 'Poppins')),
          ],
        ),
      ),
    );
  }
}