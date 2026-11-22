import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('fr')];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'AfriSmart'**
  String get appTitle;

  /// No description provided for @navDashboard.
  ///
  /// In fr, this message translates to:
  /// **'Tableau de bord'**
  String get navDashboard;

  /// No description provided for @navAgriculture.
  ///
  /// In fr, this message translates to:
  /// **'Agriculture'**
  String get navAgriculture;

  /// No description provided for @navSante.
  ///
  /// In fr, this message translates to:
  /// **'Santé'**
  String get navSante;

  /// No description provided for @navBotanique.
  ///
  /// In fr, this message translates to:
  /// **'Botanique'**
  String get navBotanique;

  /// No description provided for @navAssistant.
  ///
  /// In fr, this message translates to:
  /// **'Assistant IA'**
  String get navAssistant;

  /// No description provided for @navProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @navSettings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get navSettings;

  /// No description provided for @navLogout.
  ///
  /// In fr, this message translates to:
  /// **'Déconnexion'**
  String get navLogout;

  /// No description provided for @landingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Une plateforme intelligente au service de l\'agriculture, de la santé et du savoir africain'**
  String get landingTitle;

  /// No description provided for @landingSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Des solutions fiables et accessibles pour mieux décider, mieux produire et mieux vivre.'**
  String get landingSubtitle;

  /// No description provided for @landingCtaStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer maintenant'**
  String get landingCtaStart;

  /// No description provided for @landingCtaLearn.
  ///
  /// In fr, this message translates to:
  /// **'En savoir plus'**
  String get landingCtaLearn;

  /// No description provided for @pillarAgriculture.
  ///
  /// In fr, this message translates to:
  /// **'Agriculture'**
  String get pillarAgriculture;

  /// No description provided for @pillarAgricultureDesc.
  ///
  /// In fr, this message translates to:
  /// **'Gérez vos exploitations et suivez vos récoltes'**
  String get pillarAgricultureDesc;

  /// No description provided for @pillarSante.
  ///
  /// In fr, this message translates to:
  /// **'Santé'**
  String get pillarSante;

  /// No description provided for @pillarSanteDesc.
  ///
  /// In fr, this message translates to:
  /// **'Accédez à des informations fiables et préventives'**
  String get pillarSanteDesc;

  /// No description provided for @pillarBotanique.
  ///
  /// In fr, this message translates to:
  /// **'Botanique'**
  String get pillarBotanique;

  /// No description provided for @pillarBotaniqueDesc.
  ///
  /// In fr, this message translates to:
  /// **'Découvrez nos plantes et leurs usages'**
  String get pillarBotaniqueDesc;

  /// No description provided for @landingTagline.
  ///
  /// In fr, this message translates to:
  /// **'Conçu au Sénégal • Pour une Afrique plus connectée'**
  String get landingTagline;

  /// No description provided for @loginWelcome.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue !'**
  String get loginWelcome;

  /// No description provided for @loginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous à votre espace'**
  String get loginSubtitle;

  /// No description provided for @registerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer votre compte'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Rejoignez notre communauté'**
  String get registerSubtitle;

  /// No description provided for @forgotTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Recevez un jeton de réinitialisation pour votre compte'**
  String get forgotSubtitle;

  /// No description provided for @fieldFullName.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get fieldFullName;

  /// No description provided for @fieldEmailPhone.
  ///
  /// In fr, this message translates to:
  /// **'Email ou téléphone'**
  String get fieldEmailPhone;

  /// No description provided for @fieldPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get fieldPassword;

  /// No description provided for @fieldConfirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get fieldConfirmPassword;

  /// No description provided for @fieldNewPassword.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get fieldNewPassword;

  /// No description provided for @fieldResetToken.
  ///
  /// In fr, this message translates to:
  /// **'Jeton de réinitialisation'**
  String get fieldResetToken;

  /// No description provided for @rememberMe.
  ///
  /// In fr, this message translates to:
  /// **'Se souvenir de moi'**
  String get rememberMe;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get forgotPasswordLink;

  /// No description provided for @signIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire'**
  String get signUp;

  /// No description provided for @sendResetToken.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir le jeton'**
  String get sendResetToken;

  /// No description provided for @resetSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser le mot de passe'**
  String get resetSubmit;

  /// No description provided for @noAccountQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ?'**
  String get noAccountQuestion;

  /// No description provided for @createAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get createAccount;

  /// No description provided for @haveAccountQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ?'**
  String get haveAccountQuestion;

  /// No description provided for @acceptTerms.
  ///
  /// In fr, this message translates to:
  /// **'J\'accepte les conditions d\'utilisation et la politique de confidentialité'**
  String get acceptTerms;

  /// No description provided for @errorNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Connexion au serveur impossible'**
  String get errorNetwork;

  /// No description provided for @errorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Réessayez.'**
  String get errorGeneric;

  /// No description provided for @dashboardGreeting.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {name} !'**
  String dashboardGreeting(String name);

  /// No description provided for @dashboardSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Voici un aperçu de votre activité'**
  String get dashboardSubtitle;

  /// No description provided for @kpiFarms.
  ///
  /// In fr, this message translates to:
  /// **'Mes exploitations'**
  String get kpiFarms;

  /// No description provided for @kpiConsultations.
  ///
  /// In fr, this message translates to:
  /// **'Mes consultations'**
  String get kpiConsultations;

  /// No description provided for @kpiPlantes.
  ///
  /// In fr, this message translates to:
  /// **'Mes plantes'**
  String get kpiPlantes;

  /// No description provided for @kpiQuestionsAi.
  ///
  /// In fr, this message translates to:
  /// **'Mes questions IA'**
  String get kpiQuestionsAi;

  /// No description provided for @tipOfDay.
  ///
  /// In fr, this message translates to:
  /// **'Conseil du jour'**
  String get tipOfDay;

  /// No description provided for @tipOfDayText.
  ///
  /// In fr, this message translates to:
  /// **'Préparez vos sols avant les prochaines pluies pour une meilleure récolte.'**
  String get tipOfDayText;

  /// No description provided for @recentActivity.
  ///
  /// In fr, this message translates to:
  /// **'Activité récente'**
  String get recentActivity;

  /// No description provided for @noRecentActivity.
  ///
  /// In fr, this message translates to:
  /// **'Aucune activité récente pour le moment.'**
  String get noRecentActivity;

  /// No description provided for @phaseUpcoming.
  ///
  /// In fr, this message translates to:
  /// **'Ce module sera livré à la phase suivante du plan de réalisation.'**
  String get phaseUpcoming;

  /// No description provided for @profileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon Profil'**
  String get profileTitle;

  /// No description provided for @logout.
  ///
  /// In fr, this message translates to:
  /// **'Déconnexion'**
  String get logout;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter ?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous devrez vous reconnecter pour accéder à votre espace.'**
  String get logoutConfirmBody;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get confirm;

  /// No description provided for @searchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher sur AfriSmart...'**
  String get searchHint;

  /// No description provided for @modulePlaceholderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Module en préparation'**
  String get modulePlaceholderTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageValue.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get settingsLanguageValue;

  /// No description provided for @settingsCurrency.
  ///
  /// In fr, this message translates to:
  /// **'Devise'**
  String get settingsCurrency;

  /// No description provided for @settingsCurrencyValue.
  ///
  /// In fr, this message translates to:
  /// **'XOF (FCFA)'**
  String get settingsCurrencyValue;

  /// No description provided for @settingsNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsUnits.
  ///
  /// In fr, this message translates to:
  /// **'Unités'**
  String get settingsUnits;

  /// No description provided for @settingsUnitsValue.
  ///
  /// In fr, this message translates to:
  /// **'Métrique (ha, kg, L)'**
  String get settingsUnitsValue;

  /// No description provided for @forgotDevTokenHint.
  ///
  /// In fr, this message translates to:
  /// **'Développement : le jeton est retourné directement tant que l\'envoi email/SMS n\'est pas branché.'**
  String get forgotDevTokenHint;

  /// No description provided for @resetSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe réinitialisé. Connectez-vous.'**
  String get resetSuccess;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
