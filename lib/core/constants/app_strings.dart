class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'TaskFlow';
  static const String appTagline = 'Gestion intelligente de tâches';

  // Auth
  static const String login = 'Se connecter';
  static const String register = "S'inscrire";
  static const String logout = 'Se déconnecter';
  static const String email = 'Email';
  static const String password = 'Mot de passe';
  static const String confirmPassword = 'Confirmer le mot de passe';
  static const String name = 'Nom complet';
  static const String forgotPassword = 'Mot de passe oublié?';
  static const String noAccount = "Pas de compte? S'inscrire";
  static const String hasAccount = 'Déjà un compte? Se connecter';

  // Navigation
  static const String home = 'Accueil';
  static const String tasks = 'Tâches';
  static const String projects = 'Projets';
  static const String profile = 'Profil';

  // Tasks
  static const String newTask = 'Nouvelle tâche';
  static const String editTask = 'Modifier la tâche';
  static const String taskTitle = 'Titre de la tâche';
  static const String taskDescription = 'Description';
  static const String taskStatus = 'Statut';
  static const String taskPriority = 'Priorité';
  static const String taskDueDate = 'Date limite';
  static const String taskAssignee = 'Assigné à';
  static const String deleteTask = 'Supprimer la tâche';
  static const String noTasks = 'Aucune tâche pour le moment';

  // Status
  static const String statusTodo = 'À faire';
  static const String statusInProgress = 'En cours';
  static const String statusDone = 'Terminée';

  // Priority
  static const String priorityLow = 'Faible';
  static const String priorityMedium = 'Moyenne';
  static const String priorityHigh = 'Haute';

  // Projects
  static const String newProject = 'Nouveau projet';
  static const String editProject = 'Modifier le projet';
  static const String projectTitle = 'Nom du projet';
  static const String projectDescription = 'Description du projet';
  static const String deleteProject = 'Supprimer le projet';
  static const String noProjects = 'Aucun projet pour le moment';

  // Actions
  static const String save = 'Enregistrer';
  static const String cancel = 'Annuler';
  static const String delete = 'Supprimer';
  static const String edit = 'Modifier';
  static const String confirm = 'Confirmer';
  static const String yes = 'Oui';
  static const String no = 'Non';

  // Errors
  static const String errorRequired = 'Ce champ est requis';
  static const String errorEmail = 'Email invalide';
  static const String errorPasswordLength = 'Au moins 6 caractères';
  static const String errorPasswordMatch = 'Les mots de passe ne correspondent pas';
  static const String errorGeneric = 'Une erreur est survenue';
  static const String errorNotFound = 'Ressource introuvable';

  // Success
  static const String successTaskCreated = 'Tâche créée avec succès';
  static const String successTaskUpdated = 'Tâche mise à jour';
  static const String successTaskDeleted = 'Tâche supprimée';
  static const String successProjectCreated = 'Projet créé avec succès';
  static const String successProjectDeleted = 'Projet supprimé';

  // Dashboard
  static const String totalTasks = 'Total tâches';
  static const String completedTasks = 'Terminées';
  static const String inProgressTasks = 'En cours';
  static const String overdueTasks = 'En retard';
  static const String recentTasks = 'Tâches récentes';
  static const String myProjects = 'Mes projets';
}