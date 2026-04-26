import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/core/constants/app_colors.dart';
import 'package:taskflow/core/constants/app_routes.dart';
import 'package:taskflow/presentation/providers/auth_provider.dart';
import 'package:taskflow/presentation/providers/project_provider.dart';
import 'package:taskflow/presentation/providers/task_provider.dart';
import 'package:taskflow/presentation/providers/theme_provider.dart';
import 'package:taskflow/presentation/widgets/common/bottom_nav.dart';
import 'package:taskflow/presentation/widgets/project/project_card.dart';
import 'package:taskflow/presentation/widgets/task/task_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final tasksState = ref.watch(tasksProvider);
    final projectsState = ref.watch(projectsProvider);
    final stats = ref.watch(taskStatsProvider(user?.id));
    final isDark = ref.watch(themeModeProvider.notifier).isDark;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              snap: true,
              backgroundColor: theme.scaffoldBackgroundColor,
              elevation: 0,
              title: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.task_alt_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('TaskFlow', style: theme.textTheme.titleLarge),
                ],
              ),
              actions: [
                IconButton(
                  icon: Icon(
                    isDark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                  ),
                  onPressed: () =>
                      ref.read(themeModeProvider.notifier).toggle(),
                ),
                const SizedBox(width: 8),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    'Bonjour, ${user?.name.split(' ').first ?? 'Utilisateur'}',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Voici un aperçu de votre journée',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  _StatsRow(stats: stats),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Tâches récentes',
                        style: theme.textTheme.titleMedium,
                      ),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.tasks),
                        child: const Text('Voir tout'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  tasksState.when(
                    data: (tasks) {
                      final recent = tasks.take(4).toList();
                      if (recent.isEmpty) {
                        return _EmptySection(
                          icon: Icons.check_circle_outline_rounded,
                          label: 'Aucune tâche pour le moment',
                          onTap: () => context.go('/tasks/create'),
                        );
                      }
                      return Column(
                        children: recent
                            .map(
                              (task) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: TaskCard(
                                  task: task,
                                  onTap: () => context.go('/tasks/${task.id}'),
                                  onStatusChange: (status) => ref
                                      .read(tasksProvider.notifier)
                                      .updateStatus(task.id, status),
                                ),
                              ),
                            )
                            .toList(),
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, _) => Text('Erreur: $error'),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Mes projets',
                        style: theme.textTheme.titleMedium,
                      ),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.projects),
                        child: const Text('Voir tout'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  projectsState.when(
                    data: (projects) {
                      if (projects.isEmpty) {
                        return _EmptySection(
                          icon: Icons.folder_open_rounded,
                          label: 'Aucun projet pour le moment',
                          onTap: () => context.go('/projects/create'),
                        );
                      }
                      return SizedBox(
                        height: 130,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: projects.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 12),
                          itemBuilder: (_, index) => SizedBox(
                            width: 200,
                            child: ProjectCard(
                              project: projects[index],
                              onTap: () =>
                                  context.go('/projects/${projects[index].id}'),
                            ),
                          ),
                        ),
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, _) => Text('Erreur: $error'),
                  ),
                  const SizedBox(height: 100),
                ]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNav(currentIndex: 0),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/tasks/create'),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Nouvelle tâche',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final Map<String, int> stats;

  const _StatsRow({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatCard(
          label: 'Total',
          value: stats['total'] ?? 0,
          color: AppColors.primary,
          icon: Icons.list_rounded,
        ),
        const SizedBox(width: 10),
        _StatCard(
          label: 'En cours',
          value: stats['inProgress'] ?? 0,
          color: AppColors.warning,
          icon: Icons.pending_rounded,
        ),
        const SizedBox(width: 10),
        _StatCard(
          label: 'Terminées',
          value: stats['done'] ?? 0,
          color: AppColors.success,
          icon: Icons.check_circle_rounded,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(
              '$value',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color,
                fontFamily: 'Poppins',
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: color.withOpacity(0.8),
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySection extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _EmptySection({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.divider),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.textSecondary),
            const SizedBox(width: 12),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
            const Spacer(),
            const Icon(
              Icons.add_circle_outline_rounded,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
