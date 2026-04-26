import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/core/constants/app_colors.dart';
import 'package:taskflow/core/utils/validators.dart';
import 'package:taskflow/domain/entities/task.dart';
import 'package:taskflow/presentation/providers/auth_provider.dart';
import 'package:taskflow/presentation/providers/project_provider.dart';
import 'package:taskflow/presentation/providers/task_provider.dart';
import 'package:taskflow/presentation/widgets/common/custom_button.dart';
import 'package:taskflow/presentation/widgets/common/custom_text_field.dart';

class TaskFormPage extends ConsumerStatefulWidget {
  final String? taskId;
  const TaskFormPage({super.key, this.taskId});

  @override
  ConsumerState<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends ConsumerState<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  TaskStatus _status = TaskStatus.todo;
  TaskPriority _priority = TaskPriority.medium;
  DateTime? _dueDate;
  String? _projectId;
  String? _assigneeId;
  bool _isLoading = false;
  bool _initialized = false;

  bool get _isEdit => widget.taskId != null;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _initFromTask(Task task) {
    if (_initialized) return;
    _titleCtrl.text = task.title;
    _descCtrl.text = task.description ?? '';
    _status = task.status;
    _priority = task.priority;
    _dueDate = task.dueDate;
    _projectId = task.projectId;
    _assigneeId = task.assigneeId;
    _initialized = true;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final user = ref.read(authStateProvider).value!;
    try {
      if (_isEdit) {
        final tasks = ref.read(tasksProvider).value ?? [];
        final existing = tasks.firstWhere((t) => t.id == widget.taskId!);
        final updated = existing.copyWith(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim().isEmpty
              ? null
              : _descCtrl.text.trim(),
          status: _status,
          priority: _priority,
          dueDate: _dueDate,
          projectId: _projectId,
          assigneeId: _assigneeId,
          updatedAt: DateTime.now(),
        );
        await ref.read(tasksProvider.notifier).updateTask(updated);
      } else {
        final task = Task(
          id: '',
          title: _titleCtrl.text.trim(),
          description:
              _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
          status: _status,
          priority: _priority,
          dueDate: _dueDate,
          projectId: _projectId,
          creatorId: user.id,
          assigneeId: _assigneeId,
          createdAt: DateTime.now(),
        );
        await ref.read(tasksProvider.notifier).createTask(task);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEdit ? 'Tâche mise à jour' : 'Tâche créée !'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.go('/tasks');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme:
                Theme.of(context).colorScheme.copyWith(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tasksState = ref.watch(tasksProvider);
    final projectsState = ref.watch(projectsProvider);
    final allUsers = ref.watch(allUsersProvider);

    // Pre-fill if editing
    if (_isEdit) {
      tasksState.whenData((tasks) {
        final t = tasks.firstWhere(
          (t) => t.id == widget.taskId,
          orElse: () => throw Exception(),
        );
        _initFromTask(t);
      });
    }

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.pop()),
        title: Text(_isEdit ? 'Modifier la tâche' : 'Nouvelle tâche'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                controller: _titleCtrl,
                label: 'Titre de la tâche *',
                hint: 'Ex: Implémenter l\'authentification',
                prefixIcon: Icons.title_rounded,
                validator: (v) => Validators.required(v, 'Le titre'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _descCtrl,
                label: 'Description',
                hint: 'Détails de la tâche...',
                prefixIcon: Icons.notes_rounded,
                maxLines: 3,
              ),
              const SizedBox(height: 20),

              // Priority
              Text('Priorité', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              _PrioritySelector(
                selected: _priority,
                onChanged: (p) => setState(() => _priority = p),
              ),
              const SizedBox(height: 20),

              // Status (only in edit)
              if (_isEdit) ...[
                Text('Statut', style: theme.textTheme.titleMedium),
                const SizedBox(height: 10),
                _StatusSelector(
                  selected: _status,
                  onChanged: (s) => setState(() => _status = s),
                ),
                const SizedBox(height: 20),
              ],

              // Due date
              Text('Date limite', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.divider),
                    borderRadius: BorderRadius.circular(12),
                    color: theme.colorScheme.surface,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 18, color: AppColors.textSecondary),
                      const SizedBox(width: 12),
                      Text(
                        _dueDate != null
                            ? '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'
                            : 'Choisir une date',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: _dueDate != null
                              ? null
                              : AppColors.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      if (_dueDate != null)
                        GestureDetector(
                          onTap: () => setState(() => _dueDate = null),
                          child: const Icon(Icons.close_rounded,
                              size: 18, color: AppColors.textSecondary),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Project
              Text('Projet', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              projectsState.when(
                data: (projects) => DropdownButtonFormField<String>(
                  value: _projectId,
                  hint: const Text('Sélectionner un projet'),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.folder_outlined),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  items: [
                    const DropdownMenuItem(
                        value: null, child: Text('Aucun projet')),
                    ...projects.map((p) => DropdownMenuItem(
                        value: p.id, child: Text(p.title))),
                  ],
                  onChanged: (v) => setState(() => _projectId = v),
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 20),

              // Assign to
              Text('Assigner à', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              allUsers.when(
                data: (users) => DropdownButtonFormField<String>(
                  value: _assigneeId,
                  hint: const Text('Sélectionner un utilisateur'),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  items: [
                    const DropdownMenuItem(
                        value: null, child: Text('Non assigné')),
                    ...users.map((u) => DropdownMenuItem(
                        value: u.id, child: Text(u.name))),
                  ],
                  onChanged: (v) => setState(() => _assigneeId = v),
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 32),

              CustomButton(
                label: _isEdit ? 'Mettre à jour' : 'Créer la tâche',
                onPressed: _submit,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Priority selector ─────────────────────────────────────────────────────────

class _PrioritySelector extends StatelessWidget {
  final TaskPriority selected;
  final ValueChanged<TaskPriority> onChanged;

  const _PrioritySelector(
      {required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: TaskPriority.values.map((p) {
        final isSelected = p == selected;
        final color = _color(p);
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onChanged(p),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? color : color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: isSelected ? color : Colors.transparent),
                ),
                child: Text(
                  p.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : color,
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

  Color _color(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:
        return AppColors.priorityLow;
      case TaskPriority.medium:
        return AppColors.priorityMedium;
      case TaskPriority.high:
        return AppColors.priorityHigh;
    }
  }
}

// ── Status selector ───────────────────────────────────────────────────────────

class _StatusSelector extends StatelessWidget {
  final TaskStatus selected;
  final ValueChanged<TaskStatus> onChanged;

  const _StatusSelector(
      {required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: TaskStatus.values.map((s) {
        final isSelected = s == selected;
        final color = _color(s);
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onChanged(s),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? color : color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  s.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : color,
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

  Color _color(TaskStatus s) {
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