import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/core/constants/app_colors.dart';
import 'package:taskflow/domain/entities/task.dart';
import 'package:taskflow/presentation/providers/task_provider.dart';
import 'package:taskflow/presentation/widgets/common/empty_state_widget.dart';
import 'package:taskflow/presentation/widgets/task/task_card.dart';
import 'package:taskflow/presentation/widgets/common/bottom_nav.dart';
class TaskListPage extends ConsumerStatefulWidget {
  const TaskListPage({super.key});

  @override
  ConsumerState<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends ConsumerState<TaskListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(tasksProvider.notifier).loadTasks();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Task> _filter(List<Task> tasks, TaskStatus status) {
    return tasks.where((t) {
      final matchStatus = t.status == status;
      final matchSearch = _search.isEmpty ||
          t.title.toLowerCase().contains(_search.toLowerCase());
      return matchStatus && matchSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final tasksState = ref.watch(tasksProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tâches'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(96),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'Rechercher une tâche...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    filled: true,
                    fillColor: theme.colorScheme.surface,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'À faire'),
                  Tab(text: 'En cours'),
                  Tab(text: 'Terminées'),
                ],
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.primary,
                indicatorSize: TabBarIndicatorSize.label,
              ),
            ],
          ),
        ),
      ),
      body: tasksState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
        data: (tasks) => TabBarView(
          controller: _tabController,
          children: [
            _TaskTab(
              tasks: _filter(tasks, TaskStatus.todo),
              emptyLabel: 'Aucune tâche à faire',
            ),
            _TaskTab(
              tasks: _filter(tasks, TaskStatus.inProgress),
              emptyLabel: 'Aucune tâche en cours',
            ),
            _TaskTab(
              tasks: _filter(tasks, TaskStatus.done),
              emptyLabel: 'Aucune tâche terminée',
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/tasks/create'),
        child: const Icon(Icons.add_rounded),
      ),
      bottomNavigationBar: const BottomNav(currentIndex: 1),
    );
  }
}

class _TaskTab extends ConsumerWidget {
  final List<Task> tasks;
  final String emptyLabel;

  const _TaskTab({required this.tasks, required this.emptyLabel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (tasks.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.inbox_rounded,
        title: emptyLabel,
        subtitle: 'Appuyez sur + pour ajouter une tâche',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Slidable(
            endActionPane: ActionPane(
              motion: const DrawerMotion(),
              children: [
                SlidableAction(
                  onPressed: (_) => context.go('/tasks/${task.id}/edit'),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  icon: Icons.edit_rounded,
                  label: 'Modifier',
                  borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(12)),
                ),
                SlidableAction(
                  onPressed: (_) async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Supprimer la tâche'),
                        content: Text(
                            'Voulez-vous supprimer "${task.title}" ?'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Annuler')),
                          TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Supprimer',
                                  style:
                                      TextStyle(color: AppColors.error))),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await ref
                          .read(tasksProvider.notifier)
                          .deleteTask(task.id);
                    }
                  },
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                  icon: Icons.delete_rounded,
                  label: 'Supprimer',
                  borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(12)),
                ),
              ],
            ),
            child: TaskCard(
              task: task,
              onTap: () => context.go('/tasks/${task.id}'),
              onStatusChange: (s) =>
                  ref.read(tasksProvider.notifier).updateStatus(task.id, s),
            ),
          ),
        );
      },
    );
  }
}
