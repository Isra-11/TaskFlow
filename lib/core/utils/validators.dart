class Validators {
  Validators._();

  static String? required(String? value, [String? fieldName]) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null ? '$fieldName est requis' : 'Ce champ est requis';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email requis';
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(value)) return 'Email invalide';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Mot de passe requis';
    if (value.length < 6) return 'Au moins 6 caractères requis';
    return null;
  }

  static String? confirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) return 'Confirmation requise';
    if (value != password) return 'Les mots de passe ne correspondent pas';
    return null;
  }

  static String? minLength(String? value, int min, [String? label]) {
    if (value == null || value.length < min) {
      return '${label ?? 'Ce champ'} doit contenir au moins $min caractères';
    }
    return null;
  }
}