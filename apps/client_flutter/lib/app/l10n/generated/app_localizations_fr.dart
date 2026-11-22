// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'AfriSmart';

  @override
  String get navDashboard => 'Tableau de bord';

  @override
  String get navAgriculture => 'Agriculture';

  @override
  String get navSante => 'Santé';

  @override
  String get navBotanique => 'Botanique';

  @override
  String get navAssistant => 'Assistant IA';

  @override
  String get navProfile => 'Profil';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get navLogout => 'Déconnexion';

  @override
  String get landingTitle =>
      'Une plateforme intelligente au service de l\'agriculture, de la santé et du savoir africain';

  @override
  String get landingSubtitle =>
      'Des solutions fiables et accessibles pour mieux décider, mieux produire et mieux vivre.';

  @override
  String get landingCtaStart => 'Commencer maintenant';

  @override
  String get landingCtaLearn => 'En savoir plus';

  @override
  String get pillarAgriculture => 'Agriculture';

  @override
  String get pillarAgricultureDesc =>
      'Gérez vos exploitations et suivez vos récoltes';

  @override
  String get pillarSante => 'Santé';

  @override
  String get pillarSanteDesc =>
      'Accédez à des informations fiables et préventives';

  @override
  String get pillarBotanique => 'Botanique';

  @override
  String get pillarBotaniqueDesc => 'Découvrez nos plantes et leurs usages';

  @override
  String get landingTagline =>
      'Conçu au Sénégal • Pour une Afrique plus connectée';

  @override
  String get loginWelcome => 'Bienvenue !';

  @override
  String get loginSubtitle => 'Connectez-vous à votre espace';

  @override
  String get registerTitle => 'Créer votre compte';

  @override
  String get registerSubtitle => 'Rejoignez notre communauté';

  @override
  String get forgotTitle => 'Mot de passe oublié';

  @override
  String get forgotSubtitle =>
      'Recevez un jeton de réinitialisation pour votre compte';

  @override
  String get fieldFullName => 'Nom complet';

  @override
  String get fieldEmailPhone => 'Email ou téléphone';

  @override
  String get fieldPassword => 'Mot de passe';

  @override
  String get fieldConfirmPassword => 'Confirmer le mot de passe';

  @override
  String get fieldNewPassword => 'Nouveau mot de passe';

  @override
  String get fieldResetToken => 'Jeton de réinitialisation';

  @override
  String get rememberMe => 'Se souvenir de moi';

  @override
  String get forgotPasswordLink => 'Mot de passe oublié ?';

  @override
  String get signIn => 'Se connecter';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get sendResetToken => 'Recevoir le jeton';

  @override
  String get resetSubmit => 'Réinitialiser le mot de passe';

  @override
  String get noAccountQuestion => 'Pas encore de compte ?';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get haveAccountQuestion => 'Déjà un compte ?';

  @override
  String get acceptTerms =>
      'J\'accepte les conditions d\'utilisation et la politique de confidentialité';

  @override
  String get errorNetwork => 'Connexion au serveur impossible';

  @override
  String get errorGeneric => 'Une erreur est survenue. Réessayez.';

  @override
  String dashboardGreeting(String name) {
    return 'Bonjour $name !';
  }

  @override
  String get dashboardSubtitle => 'Voici un aperçu de votre activité';

  @override
  String get kpiFarms => 'Mes exploitations';

  @override
  String get kpiConsultations => 'Mes consultations';

  @override
  String get kpiPlantes => 'Mes plantes';

  @override
  String get kpiQuestionsAi => 'Mes questions IA';

  @override
  String get tipOfDay => 'Conseil du jour';

  @override
  String get tipOfDayText =>
      'Préparez vos sols avant les prochaines pluies pour une meilleure récolte.';

  @override
  String get recentActivity => 'Activité récente';

  @override
  String get noRecentActivity => 'Aucune activité récente pour le moment.';

  @override
  String get phaseUpcoming =>
      'Ce module sera livré à la phase suivante du plan de réalisation.';

  @override
  String get profileTitle => 'Mon Profil';

  @override
  String get logout => 'Déconnexion';

  @override
  String get logoutConfirmTitle => 'Se déconnecter ?';

  @override
  String get logoutConfirmBody =>
      'Vous devrez vous reconnecter pour accéder à votre espace.';

  @override
  String get cancel => 'Annuler';

  @override
  String get confirm => 'Confirmer';

  @override
  String get searchHint => 'Rechercher sur AfriSmart...';

  @override
  String get modulePlaceholderTitle => 'Module en préparation';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageValue => 'Français';

  @override
  String get settingsCurrency => 'Devise';

  @override
  String get settingsCurrencyValue => 'XOF (FCFA)';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsUnits => 'Unités';

  @override
  String get settingsUnitsValue => 'Métrique (ha, kg, L)';

  @override
  String get forgotDevTokenHint =>
      'Développement : le jeton est retourné directement tant que l\'envoi email/SMS n\'est pas branché.';

  @override
  String get resetSuccess => 'Mot de passe réinitialisé. Connectez-vous.';
}
