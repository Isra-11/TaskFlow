import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/core/constants/app_colors.dart';
import 'package:taskflow/core/utils/validators.dart';
import 'package:taskflow/domain/entities/project.dart';
import 'package:taskflow/presentation/providers/auth_provider.dart';
import 'package:taskflow/presentation/providers/project_provider.dart';
import 'package:taskflow/presentation/widgets/common/custom_button.dart';
import 'package:taskflow/presentation/widgets/common/custom_text_field.dart';

class ProjectFormPage extends ConsumerStatefulWidget {
  final String? projectId;
  const ProjectFormPage({super.key, this.projectId});

  @override
  ConsumerState<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends ConsumerState<ProjectFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  Color _selectedColor = AppColors.projectColors.first;
  bool _isLoading = false;
  bool _initialized = false;

  bool get _isEdit => widget.projectId != null;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _initFromProject(Project project) {
    if (_initialized) return;
    _titleCtrl.text = project.title;
    _descCtrl.text = project.description ?? '';
    _selectedColor = Color(project.color);
    _initialized = true;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final user = ref.read(authStateProvider).value!;

    try {
      if (_isEdit) {
        final existing = await ref
            .read(projectRepositoryProvider)
            .getProjectById(widget.projectId!);
        if (existing == null) throw Exception('Projet introuvable');
        final updated = existing.copyWith(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim().isEmpty
              ? null
              : _descCtrl.text.trim(),
          color: _selectedColor.value,
        );
        await ref.read(projectsProvider.notifier).updateProject(updated);
      } else {
        final project = Project(
          id: '',
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim().isEmpty
              ? null
              : _descCtrl.text.trim(),
          color: _selectedColor.value,
          ownerId: user.id,
          createdAt: DateTime.now(),
        );
        await ref.read(projectsProvider.notifier).createProject(project);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                _isEdit ? 'Projet mis à jour' : 'Projet créé avec succès !'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.go('/projects');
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Pre-fill when editing
    if (_isEdit) {
      ref.watch(projectByIdProvider(widget.projectId!)).whenData((p) {
        if (p != null) _initFromProject(p);
      });
    }

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.pop()),
        title: Text(_isEdit ? 'Modifier le projet' : 'Nouveau projet'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Color preview header
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _selectedColor,
                      _selectedColor.withOpacity(0.6),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Icon(Icons.folder_rounded,
                      color: Colors.white.withOpacity(0.7), size: 48),
                ),
              ),
              const SizedBox(height: 24),

              CustomTextField(
                controller: _titleCtrl,
                label: 'Nom du projet *',
                hint: 'Ex: Application Mobile',
                prefixIcon: Icons.folder_outlined,
                validator: (v) => Validators.required(v, 'Le nom'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _descCtrl,
                label: 'Description',
                hint: 'Décrivez votre projet...',
                prefixIcon: Icons.notes_rounded,
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              Text('Couleur du projet', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: AppColors.projectColors.map((color) {
                  final isSelected = _selectedColor == color;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = color),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(
                                color: Colors.white, width: 3)
                            : null,
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: color.withOpacity(0.6),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                )
                              ]
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(Icons.check_rounded,
                              color: Colors.white, size: 20)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 36),

              CustomButton(
                label: _isEdit ? 'Mettre à jour' : 'Créer le projet',
                onPressed: _submit,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}