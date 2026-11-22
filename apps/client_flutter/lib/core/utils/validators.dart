class Validators {
  static final RegExp _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _phoneRe = RegExp(r'^\+?[0-9]{8,15}$');

  static String? identifier(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Renseignez votre email ou téléphone';
    if (v.contains('@')) {
      if (!_emailRe.hasMatch(v)) return 'Adresse email invalide';
    } else {
      final digits = v.replaceAll(RegExp(r'[\s\-]'), '');
      if (!_phoneRe.hasMatch(digits)) return 'Numéro de téléphone invalide';
    }
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Renseignez votre email';
    if (!_emailRe.hasMatch(v)) return 'Adresse email invalide';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Renseignez votre mot de passe';
    if (v.length < 8) return 'Le mot de passe doit contenir au moins 8 caractères';
    return null;
  }

  static String? fullName(String? value) {
    final v = value?.trim() ?? '';
    if (v.length < 2) return 'Renseignez votre nom complet';
    return null;
  }

  static String? notEmpty(String? value) {
    if ((value ?? '').trim().isEmpty) return 'Ce champ est requis';
    return null;
  }
}
