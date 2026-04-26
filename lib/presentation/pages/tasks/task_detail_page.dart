import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/core/constants/app_colors.dart';
import 'package:taskflow/core/utils/date_formatter.dart';
import 'package:taskflow/domain/entities/task.dart';
import 'package:taskflow/presentation/providers/auth_provider.dart';
import 'package:taskflow/presentation/providers/project_provider.dart';
import 'package:taskflow/presentation/providers/task_provider.dart';
import 'package:taskflow/presentation/widgets/task/task_priority_indicator.dart';
import 'package:taskflow/presentation/widgets/task/task_status_badge.dart';

class TaskDetailPage extends ConsumerWidget {
  final String taskId;
  const TaskDetailPage({super.key, required this.taskId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksState = ref.watch(tasksProvider);
    final theme = Theme.of(context);

    return tasksState.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Erreur: $e'))),
      data: (tasks) {
        final task = tasks.firstWhere(
          (t) => t.id == taskId,
          orElse: () => throw Exception('Tâche introuvable'),
        );

        return Scaffold(
          appBar: AppBar(
            leading: BackButton(onPressed: () => context.pop()),
            title: const Text('Détail'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.go('/tasks/$taskId/edit'),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded,
                    color: AppColors.error),
                onPressed: () => _confirmDelete(context, ref),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(task.title, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 16),

                // Status & priority row
                Row(
                  children: [
                    TaskStatusBadge(status: task.status),
                    const SizedBox(width: 10),
                    TaskPriorityIndicator(priority: task.priority),
                    if (task.isOverdue) ...[
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.warning_rounded,
                                size: 12, color: AppColors.error),
                            SizedBox(width: 4),
                            Text('En retard',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.error,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 24),

                // Description
                if (task.description != null &&
                    task.description!.isNotEmpty) ...[
                  Text('Description', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(task.description!, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 24),
                ],

                // Info cards
                _InfoSection(task: task),
                const SizedBox(height: 24),

                // Change status
                Text('Changer le statut', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                _StatusButtons(task: task),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer la tâche'),
        content: const Text('Cette action est irréversible.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Supprimer',
                  style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(tasksProvider.notifier).deleteTask(taskId);
      if (context.mounted) context.go('/tasks');
    }
  }
}

class _InfoSection extends ConsumerWidget {
  final Task task;
  const _InfoSection({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allUsers = ref.watch(allUsersProvider);
    final projectAsync = task.projectId != null
        ? ref.watch(projectByIdProvider(task.projectId!))
        : null;

    final assignee = allUsers.value
        ?.where((u) => u.id == task.assigneeId)
        .firstOrNull;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Date limite',
            value: task.dueDate != null
                ? DateFormatter.dueDateLabel(task.dueDate)
                : 'Aucune',
            valueColor: task.isOverdue ? AppColors.error : null,
          ),
          const Divider(height: 20),
          _InfoRow(
            icon: Icons.person_outline_rounded,
            label: 'Assigné à',
            value: assignee?.name ?? 'Non assigné',
          ),
          if (projectAsync != null) ...[
            const Divider(height: 20),
            projectAsync.when(
              data: (p) => _InfoRow(
                icon: Icons.folder_outlined,
                label: 'Projet',
                value: p?.title ?? 'Aucun',
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
          const Divider(height: 20),
          _InfoRow(
            icon: Icons.access_time_rounded,
            label: 'Créée',
            value: DateFormatter.relative(task.createdAt),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Text(label, style: theme.textTheme.bodyMedium),
        const Spacer(),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: valueColor ?? theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

class _StatusButtons extends ConsumerWidget {
  final Task task;
  const _StatusButtons({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: TaskStatus.values.map((status) {
        final isActive = task.status == status;
        final color = _statusColor(status);
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: isActive
                  ? null
                  : () => ref
                      .read(tasksProvider.notifier)
                      .updateStatus(task.id, status),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isActive ? color : color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  status.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isActive ? Colors.white : color,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _statusColor(TaskStatus s) {
    switch (s) {
      case TaskStatus.todo:
        return AppColors.statusTodo;
      case TaskStatus.inProgress:
        return AppColors.statusInProgress;
      case TaskStatus.done:
        return AppColors.statusDone;
    }
  }
}