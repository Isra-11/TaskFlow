import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/core/constants/app_colors.dart';
import 'package:taskflow/presentation/providers/project_provider.dart';
import 'package:taskflow/presentation/widgets/common/empty_state_widget.dart';
import 'package:taskflow/presentation/widgets/project/project_card.dart';
import 'package:taskflow/presentation/widgets/common/bottom_nav.dart';
class ProjectListPage extends ConsumerWidget {
  const ProjectListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsState = ref.watch(projectsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Projets')),
      body: projectsState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
        data: (projects) {
          if (projects.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.folder_open_rounded,
              title: 'Aucun projet',
              subtitle: 'Créez votre premier projet pour organiser vos tâches',
              action: ElevatedButton.icon(
                onPressed: () => context.go('/projects/create'),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Nouveau projet'),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: projects.length,
            itemBuilder: (context, index) {
              final project = projects[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Slidable(
                  endActionPane: ActionPane(
                    motion: const DrawerMotion(),
                    children: [
                      SlidableAction(
                        onPressed: (_) =>
                            context.go('/projects/${project.id}/edit'),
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
                              title: const Text('Supprimer le projet'),
                              content: Text(
                                  'Supprimer "${project.title}" ? Les tâches associées resteront.'),
                              actions: [
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Annuler')),
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Supprimer',
                                        style: TextStyle(
                                            color: AppColors.error))),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await ref
                                .read(projectsProvider.notifier)
                                .deleteProject(project.id);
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
                  child: ProjectCard(
                    project: project,
                    expanded: true,
                    onTap: () => context.go('/projects/${project.id}'),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/projects/create'),
        child: const Icon(Icons.add_rounded),
      ),
      bottomNavigationBar: const BottomNav(currentIndex: 2),
    );
  }
}
