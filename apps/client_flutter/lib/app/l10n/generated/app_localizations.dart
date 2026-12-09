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

  /// No description provided for @registerAccountCreatedLoginFailed.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte a été créé, mais la connexion n\'a pas abouti. Réessayez sans créer un autre compte.'**
  String get registerAccountCreatedLoginFailed;

  /// No description provided for @registerRetryLogin.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer la connexion'**
  String get registerRetryLogin;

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

  /// No description provided for @authNetworkError.
  ///
  /// In fr, this message translates to:
  /// **'Connexion réseau impossible. Vérifiez votre connexion.'**
  String get authNetworkError;

  /// No description provided for @authTimeoutError.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur ne répond pas à temps. Réessayez.'**
  String get authTimeoutError;

  /// No description provided for @authServiceUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Le service est temporairement indisponible.'**
  String get authServiceUnavailable;

  /// No description provided for @authConfigurationError.
  ///
  /// In fr, this message translates to:
  /// **'Configuration de connexion invalide. Contactez l’assistance.'**
  String get authConfigurationError;

  /// No description provided for @authRetryAction.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get authRetryAction;

  /// No description provided for @dashboardGreeting.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {name} ! 👋'**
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

  /// No description provided for @profileEmailVerified.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email vérifiée'**
  String get profileEmailVerified;

  /// No description provided for @profileEmailUnverified.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email non vérifiée'**
  String get profileEmailUnverified;

  /// No description provided for @profileVerifyEmail.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier mon email'**
  String get profileVerifyEmail;

  /// No description provided for @fieldVerificationCode.
  ///
  /// In fr, this message translates to:
  /// **'Code de vérification'**
  String get fieldVerificationCode;

  /// No description provided for @profileEmailVerificationTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier votre adresse email'**
  String get profileEmailVerificationTitle;

  /// No description provided for @profileEmailVerificationInstructions.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez le code à 6 chiffres envoyé à votre adresse email.'**
  String get profileEmailVerificationInstructions;

  /// No description provided for @profileEmailVerificationDevCode.
  ///
  /// In fr, this message translates to:
  /// **'Code de vérification (environnement de développement) : {code}'**
  String profileEmailVerificationDevCode(String code);

  /// No description provided for @profileEmailVerificationConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get profileEmailVerificationConfirm;

  /// No description provided for @profileEmailVerifiedSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email vérifiée.'**
  String get profileEmailVerifiedSuccess;

  /// No description provided for @profileExportData.
  ///
  /// In fr, this message translates to:
  /// **'Exporter mes données'**
  String get profileExportData;

  /// No description provided for @profileDataExportSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Export des données téléchargé.'**
  String get profileDataExportSuccess;

  /// No description provided for @profileDataExportError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d’enregistrer l’export.'**
  String get profileDataExportError;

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

  /// No description provided for @agriSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Suivez et gérez vos activités agricoles'**
  String get agriSubtitle;

  /// No description provided for @agriFarmsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune exploitation pour le moment.'**
  String get agriFarmsEmpty;

  /// No description provided for @agriNewFarm.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle exploitation'**
  String get agriNewFarm;

  /// No description provided for @agriFarmNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom de l\'exploitation'**
  String get agriFarmNameLabel;

  /// No description provided for @agriRegion.
  ///
  /// In fr, this message translates to:
  /// **'Région'**
  String get agriRegion;

  /// No description provided for @agriLocality.
  ///
  /// In fr, this message translates to:
  /// **'Localité'**
  String get agriLocality;

  /// No description provided for @agriSurfaceTotal.
  ///
  /// In fr, this message translates to:
  /// **'Surface totale (ha)'**
  String get agriSurfaceTotal;

  /// No description provided for @agriDeleteFarm.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer l\'exploitation'**
  String get agriDeleteFarm;

  /// No description provided for @agriDeleteFarmConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Cette exploitation et son accès seront archivés. Continuer ?'**
  String get agriDeleteFarmConfirm;

  /// No description provided for @agriSummaryExpenses.
  ///
  /// In fr, this message translates to:
  /// **'Dépenses'**
  String get agriSummaryExpenses;

  /// No description provided for @agriSummaryRevenues.
  ///
  /// In fr, this message translates to:
  /// **'Recettes'**
  String get agriSummaryRevenues;

  /// No description provided for @agriSummaryGrossResult.
  ///
  /// In fr, this message translates to:
  /// **'Résultat brut'**
  String get agriSummaryGrossResult;

  /// No description provided for @agriSummaryCostPerHa.
  ///
  /// In fr, this message translates to:
  /// **'Coût / ha'**
  String get agriSummaryCostPerHa;

  /// No description provided for @agriSummaryYield.
  ///
  /// In fr, this message translates to:
  /// **'Rendement (kg/ha)'**
  String get agriSummaryYield;

  /// No description provided for @agriSummaryCultivatedArea.
  ///
  /// In fr, this message translates to:
  /// **'Surface cultivée (ha)'**
  String get agriSummaryCultivatedArea;

  /// No description provided for @agriSummaryHarvestKg.
  ///
  /// In fr, this message translates to:
  /// **'Récoltes (kg)'**
  String get agriSummaryHarvestKg;

  /// No description provided for @agriSummaryUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'N/D'**
  String get agriSummaryUnavailable;

  /// No description provided for @agriParcels.
  ///
  /// In fr, this message translates to:
  /// **'Parcelles'**
  String get agriParcels;

  /// No description provided for @agriNewParcel.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle parcelle'**
  String get agriNewParcel;

  /// No description provided for @agriParcelName.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la parcelle'**
  String get agriParcelName;

  /// No description provided for @agriParcelArea.
  ///
  /// In fr, this message translates to:
  /// **'Surface (ha)'**
  String get agriParcelArea;

  /// No description provided for @agriSoilType.
  ///
  /// In fr, this message translates to:
  /// **'Type de sol'**
  String get agriSoilType;

  /// No description provided for @agriCampaigns.
  ///
  /// In fr, this message translates to:
  /// **'Campagnes'**
  String get agriCampaigns;

  /// No description provided for @agriNewCampaign.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle campagne'**
  String get agriNewCampaign;

  /// No description provided for @agriCampaignName.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la campagne'**
  String get agriCampaignName;

  /// No description provided for @agriSeason.
  ///
  /// In fr, this message translates to:
  /// **'Saison'**
  String get agriSeason;

  /// No description provided for @agriStartDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de début'**
  String get agriStartDate;

  /// No description provided for @agriEndDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de fin'**
  String get agriEndDate;

  /// No description provided for @agriCampaignActive.
  ///
  /// In fr, this message translates to:
  /// **'Active'**
  String get agriCampaignActive;

  /// No description provided for @agriCampaignClosed.
  ///
  /// In fr, this message translates to:
  /// **'Clôturée'**
  String get agriCampaignClosed;

  /// No description provided for @agriCloseCampaign.
  ///
  /// In fr, this message translates to:
  /// **'Clôturer'**
  String get agriCloseCampaign;

  /// No description provided for @agriCrops.
  ///
  /// In fr, this message translates to:
  /// **'Cultures'**
  String get agriCrops;

  /// No description provided for @agriNewCrop.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle culture'**
  String get agriNewCrop;

  /// No description provided for @agriCropName.
  ///
  /// In fr, this message translates to:
  /// **'Culture'**
  String get agriCropName;

  /// No description provided for @agriVariety.
  ///
  /// In fr, this message translates to:
  /// **'Variété (optionnel)'**
  String get agriVariety;

  /// No description provided for @agriCropArea.
  ///
  /// In fr, this message translates to:
  /// **'Surface (ha)'**
  String get agriCropArea;

  /// No description provided for @agriSowingDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de semis'**
  String get agriSowingDate;

  /// No description provided for @agriParcelOptional.
  ///
  /// In fr, this message translates to:
  /// **'Parcelle (optionnel)'**
  String get agriParcelOptional;

  /// No description provided for @agriActivities.
  ///
  /// In fr, this message translates to:
  /// **'Activités'**
  String get agriActivities;

  /// No description provided for @agriNewActivity.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une activité'**
  String get agriNewActivity;

  /// No description provided for @agriActivityType.
  ///
  /// In fr, this message translates to:
  /// **'Type d\'activité'**
  String get agriActivityType;

  /// No description provided for @agriDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description (optionnel)'**
  String get agriDescription;

  /// No description provided for @agriHarvests.
  ///
  /// In fr, this message translates to:
  /// **'Récoltes'**
  String get agriHarvests;

  /// No description provided for @agriNewHarvest.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer une récolte'**
  String get agriNewHarvest;

  /// No description provided for @agriQuantity.
  ///
  /// In fr, this message translates to:
  /// **'Quantité'**
  String get agriQuantity;

  /// No description provided for @agriUnit.
  ///
  /// In fr, this message translates to:
  /// **'Unité'**
  String get agriUnit;

  /// No description provided for @agriDestination.
  ///
  /// In fr, this message translates to:
  /// **'Destination (obligatoire)'**
  String get agriDestination;

  /// No description provided for @agriExpenses.
  ///
  /// In fr, this message translates to:
  /// **'Dépenses'**
  String get agriExpenses;

  /// No description provided for @agriNewExpense.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle dépense'**
  String get agriNewExpense;

  /// No description provided for @agriRevenues.
  ///
  /// In fr, this message translates to:
  /// **'Recettes'**
  String get agriRevenues;

  /// No description provided for @agriNewRevenue.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle recette'**
  String get agriNewRevenue;

  /// No description provided for @agriSource.
  ///
  /// In fr, this message translates to:
  /// **'Source (optionnel)'**
  String get agriSource;

  /// No description provided for @agriAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant (XOF)'**
  String get agriAmount;

  /// No description provided for @agriCampaignOptional.
  ///
  /// In fr, this message translates to:
  /// **'Campagne (optionnel)'**
  String get agriCampaignOptional;

  /// No description provided for @agriSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get agriSave;

  /// No description provided for @agriNoParcels.
  ///
  /// In fr, this message translates to:
  /// **'Aucune parcelle enregistrée.'**
  String get agriNoParcels;

  /// No description provided for @agriNoCampaigns.
  ///
  /// In fr, this message translates to:
  /// **'Aucune campagne enregistrée.'**
  String get agriNoCampaigns;

  /// No description provided for @agriNoExpenses.
  ///
  /// In fr, this message translates to:
  /// **'Aucune dépense enregistrée.'**
  String get agriNoExpenses;

  /// No description provided for @agriNoRevenues.
  ///
  /// In fr, this message translates to:
  /// **'Aucune recette enregistrée.'**
  String get agriNoRevenues;

  /// No description provided for @agriNoCrops.
  ///
  /// In fr, this message translates to:
  /// **'Aucune culture dans cette campagne.'**
  String get agriNoCrops;

  /// No description provided for @agriSelectDate.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une date'**
  String get agriSelectDate;

  /// No description provided for @typeSemis.
  ///
  /// In fr, this message translates to:
  /// **'Semis'**
  String get typeSemis;

  /// No description provided for @typeIrrigation.
  ///
  /// In fr, this message translates to:
  /// **'Irrigation'**
  String get typeIrrigation;

  /// No description provided for @typeFertilisation.
  ///
  /// In fr, this message translates to:
  /// **'Fertilisation'**
  String get typeFertilisation;

  /// No description provided for @typeTraitement.
  ///
  /// In fr, this message translates to:
  /// **'Traitement'**
  String get typeTraitement;

  /// No description provided for @typeDesherbage.
  ///
  /// In fr, this message translates to:
  /// **'Désherbage'**
  String get typeDesherbage;

  /// No description provided for @typeRecolte.
  ///
  /// In fr, this message translates to:
  /// **'Récolte'**
  String get typeRecolte;

  /// No description provided for @typeAutre.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get typeAutre;

  /// No description provided for @unitKg.
  ///
  /// In fr, this message translates to:
  /// **'Kilogramme (kg)'**
  String get unitKg;

  /// No description provided for @unitTonne.
  ///
  /// In fr, this message translates to:
  /// **'Tonne'**
  String get unitTonne;

  /// No description provided for @unitSac.
  ///
  /// In fr, this message translates to:
  /// **'Sac'**
  String get unitSac;

  /// No description provided for @unitPiece.
  ///
  /// In fr, this message translates to:
  /// **'Pièce'**
  String get unitPiece;

  /// No description provided for @destAutoconsommation.
  ///
  /// In fr, this message translates to:
  /// **'Autoconsommation'**
  String get destAutoconsommation;

  /// No description provided for @destVente.
  ///
  /// In fr, this message translates to:
  /// **'Vente'**
  String get destVente;

  /// No description provided for @destStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock'**
  String get destStock;

  /// No description provided for @destDon.
  ///
  /// In fr, this message translates to:
  /// **'Don'**
  String get destDon;

  /// No description provided for @destTransformation.
  ///
  /// In fr, this message translates to:
  /// **'Transformation'**
  String get destTransformation;

  /// No description provided for @destAutre.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get destAutre;

  /// No description provided for @catIntrants.
  ///
  /// In fr, this message translates to:
  /// **'Intrants'**
  String get catIntrants;

  /// No description provided for @catMainOeuvre.
  ///
  /// In fr, this message translates to:
  /// **'Main d\'œuvre'**
  String get catMainOeuvre;

  /// No description provided for @catEquipement.
  ///
  /// In fr, this message translates to:
  /// **'Équipement'**
  String get catEquipement;

  /// No description provided for @catTransport.
  ///
  /// In fr, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catAutre.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get catAutre;

  /// No description provided for @healthSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Prenez soin de votre santé et celle de votre famille'**
  String get healthSubtitle;

  /// No description provided for @healthSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une maladie…'**
  String get healthSearchHint;

  /// No description provided for @healthAllCategories.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get healthAllCategories;

  /// No description provided for @healthEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune fiche disponible pour le moment.'**
  String get healthEmpty;

  /// No description provided for @healthRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get healthRetry;

  /// No description provided for @healthEmergency.
  ///
  /// In fr, this message translates to:
  /// **'Contacts d\'urgence'**
  String get healthEmergency;

  /// No description provided for @healthWarningSigns.
  ///
  /// In fr, this message translates to:
  /// **'Signes d\'alerte — consultez un professionnel de santé'**
  String get healthWarningSigns;

  /// No description provided for @healthSymptoms.
  ///
  /// In fr, this message translates to:
  /// **'Symptômes'**
  String get healthSymptoms;

  /// No description provided for @healthPrevention.
  ///
  /// In fr, this message translates to:
  /// **'Prévention'**
  String get healthPrevention;

  /// No description provided for @healthNutrition.
  ///
  /// In fr, this message translates to:
  /// **'Nutrition'**
  String get healthNutrition;

  /// No description provided for @healthSources.
  ///
  /// In fr, this message translates to:
  /// **'Sources'**
  String get healthSources;

  /// No description provided for @healthLastReview.
  ///
  /// In fr, this message translates to:
  /// **'Révisé le {date}'**
  String healthLastReview(String date);

  /// No description provided for @healthNextReview.
  ///
  /// In fr, this message translates to:
  /// **'Prochaine révision : {date}'**
  String healthNextReview(String date);

  /// No description provided for @healthPublishedOn.
  ///
  /// In fr, this message translates to:
  /// **'Publié le {date}'**
  String healthPublishedOn(String date);

  /// No description provided for @healthCatRespiratoire.
  ///
  /// In fr, this message translates to:
  /// **'Respiratoire'**
  String get healthCatRespiratoire;

  /// No description provided for @healthCatCardiovasculaire.
  ///
  /// In fr, this message translates to:
  /// **'Cardiovasculaire'**
  String get healthCatCardiovasculaire;

  /// No description provided for @healthCatMetabolique.
  ///
  /// In fr, this message translates to:
  /// **'Métabolique'**
  String get healthCatMetabolique;

  /// No description provided for @healthCatDigestive.
  ///
  /// In fr, this message translates to:
  /// **'Digestive'**
  String get healthCatDigestive;

  /// No description provided for @healthCatInfectieuse.
  ///
  /// In fr, this message translates to:
  /// **'Infectieuse'**
  String get healthCatInfectieuse;

  /// No description provided for @healthCatDermatologique.
  ///
  /// In fr, this message translates to:
  /// **'Dermatologique'**
  String get healthCatDermatologique;

  /// No description provided for @healthCatChronique.
  ///
  /// In fr, this message translates to:
  /// **'Chronique'**
  String get healthCatChronique;

  /// No description provided for @healthNoEmergency.
  ///
  /// In fr, this message translates to:
  /// **'Aucun contact d\'urgence configuré.'**
  String get healthNoEmergency;

  /// No description provided for @botSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Découvrez nos plantes et leurs usages'**
  String get botSubtitle;

  /// No description provided for @botSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher parmi nos plantes…'**
  String get botSearchHint;

  /// No description provided for @botAllCategories.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get botAllCategories;

  /// No description provided for @botAllRegions.
  ///
  /// In fr, this message translates to:
  /// **'Toutes régions'**
  String get botAllRegions;

  /// No description provided for @botEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune plante disponible pour le moment.'**
  String get botEmpty;

  /// No description provided for @botRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get botRetry;

  /// No description provided for @botFamily.
  ///
  /// In fr, this message translates to:
  /// **'Famille : {family}'**
  String botFamily(String family);

  /// No description provided for @botHabitat.
  ///
  /// In fr, this message translates to:
  /// **'Habitat : {habitat}'**
  String botHabitat(String habitat);

  /// No description provided for @botWolofLabel.
  ///
  /// In fr, this message translates to:
  /// **'Wolof'**
  String get botWolofLabel;

  /// No description provided for @botPulaarLabel.
  ///
  /// In fr, this message translates to:
  /// **'Pulaar'**
  String get botPulaarLabel;

  /// No description provided for @botBenefits.
  ///
  /// In fr, this message translates to:
  /// **'Bénéfices'**
  String get botBenefits;

  /// No description provided for @botLevelAlimentaire.
  ///
  /// In fr, this message translates to:
  /// **'Alimentaire'**
  String get botLevelAlimentaire;

  /// No description provided for @botLevelTraditionnelle.
  ///
  /// In fr, this message translates to:
  /// **'Traditionnelle'**
  String get botLevelTraditionnelle;

  /// No description provided for @botLevelEtudes.
  ///
  /// In fr, this message translates to:
  /// **'Études scientifiques'**
  String get botLevelEtudes;

  /// No description provided for @botLevelClinique.
  ///
  /// In fr, this message translates to:
  /// **'Preuve clinique'**
  String get botLevelClinique;

  /// No description provided for @botTraditionalUsages.
  ///
  /// In fr, this message translates to:
  /// **'Usages traditionnels'**
  String get botTraditionalUsages;

  /// No description provided for @botTraditionalNotice.
  ///
  /// In fr, this message translates to:
  /// **'Les usages traditionnels ne préjugent pas d\'une efficacité médicale.'**
  String get botTraditionalNotice;

  /// No description provided for @botPrecautions.
  ///
  /// In fr, this message translates to:
  /// **'Précautions'**
  String get botPrecautions;

  /// No description provided for @botPrecautionsNotice.
  ///
  /// In fr, this message translates to:
  /// **'À lire avant toute préparation ou consommation.'**
  String get botPrecautionsNotice;

  /// No description provided for @botSafetyNotEstablished.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité non établie'**
  String get botSafetyNotEstablished;

  /// No description provided for @botSafetyNotice.
  ///
  /// In fr, this message translates to:
  /// **'La sécurité d\'emploi de cette plante n\'est pas établie. Restez prudent.'**
  String get botSafetyNotice;

  /// No description provided for @botNoConsumptionValidation.
  ///
  /// In fr, this message translates to:
  /// **'AfriSmart ne valide aucune consommation thérapeutique : demandez l\'avis d\'un professionnel de santé.'**
  String get botNoConsumptionValidation;

  /// No description provided for @botPreparations.
  ///
  /// In fr, this message translates to:
  /// **'Préparations alimentaires'**
  String get botPreparations;

  /// No description provided for @botPreparationsNotice.
  ///
  /// In fr, this message translates to:
  /// **'Ces préparations sont alimentaires, jamais un traitement.'**
  String get botPreparationsNotice;

  /// No description provided for @botIngredients.
  ///
  /// In fr, this message translates to:
  /// **'Ingrédients'**
  String get botIngredients;

  /// No description provided for @botSteps.
  ///
  /// In fr, this message translates to:
  /// **'Étapes'**
  String get botSteps;

  /// No description provided for @botSources.
  ///
  /// In fr, this message translates to:
  /// **'Sources'**
  String get botSources;

  /// No description provided for @botCatAlimentaire.
  ///
  /// In fr, this message translates to:
  /// **'Alimentaire'**
  String get botCatAlimentaire;

  /// No description provided for @botCatMedicinale.
  ///
  /// In fr, this message translates to:
  /// **'Médicinale'**
  String get botCatMedicinale;

  /// No description provided for @botCatAromatique.
  ///
  /// In fr, this message translates to:
  /// **'Aromatique'**
  String get botCatAromatique;

  /// No description provided for @botCatCondimentaire.
  ///
  /// In fr, this message translates to:
  /// **'Condimentaire'**
  String get botCatCondimentaire;

  /// No description provided for @botCatOrnementale.
  ///
  /// In fr, this message translates to:
  /// **'Ornementale'**
  String get botCatOrnementale;

  /// No description provided for @botCatAutre.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get botCatAutre;

  /// No description provided for @aiSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos questions, nos réponses fiables'**
  String get aiSubtitle;

  /// No description provided for @aiDomainAuto.
  ///
  /// In fr, this message translates to:
  /// **'Détection auto'**
  String get aiDomainAuto;

  /// No description provided for @aiInputHint.
  ///
  /// In fr, this message translates to:
  /// **'Posez votre question…'**
  String get aiInputHint;

  /// No description provided for @aiSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get aiSend;

  /// No description provided for @aiEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un domaine puis posez votre question : l\'assistant répond en citant ses extraits validés.'**
  String get aiEmpty;

  /// No description provided for @aiSourcesBanner.
  ///
  /// In fr, this message translates to:
  /// **'Réponses basées sur des sources fiables — l\'assistant cite ses extraits'**
  String get aiSourcesBanner;

  /// No description provided for @aiHealthDisclaimer.
  ///
  /// In fr, this message translates to:
  /// **'L\'assistant ne remplace pas un avis médical ni un professionnel de santé.'**
  String get aiHealthDisclaimer;

  /// No description provided for @aiSafetyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Signes graves détectés — appelez le SAMU au 15 15'**
  String get aiSafetyTitle;

  /// No description provided for @aiAbstainTitle.
  ///
  /// In fr, this message translates to:
  /// **'Références insuffisantes — reformulez ou consultez les fiches du module'**
  String get aiAbstainTitle;

  /// No description provided for @aiHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get aiHistory;

  /// No description provided for @aiNewChat.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle conversation'**
  String get aiNewChat;

  /// No description provided for @aiConversationsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune conversation enregistrée.'**
  String get aiConversationsEmpty;

  /// No description provided for @aiCitations.
  ///
  /// In fr, this message translates to:
  /// **'Sources citées'**
  String get aiCitations;

  /// No description provided for @phTitle.
  ///
  /// In fr, this message translates to:
  /// **'Suivi personnel santé'**
  String get phTitle;

  /// No description provided for @phSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos notes et vos mesures de santé, strictement privées'**
  String get phSubtitle;

  /// No description provided for @phConsentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Avant de commencer'**
  String get phConsentTitle;

  /// No description provided for @phConsentText.
  ///
  /// In fr, this message translates to:
  /// **'Le suivi santé est facultatif. Activez-le pour enregistrer vos notes et mesures personnelles : elles restent privées, ne sont jamais partagées et ne sont jamais utilisées par l\'assistant IA.'**
  String get phConsentText;

  /// No description provided for @phConsentSwitch.
  ///
  /// In fr, this message translates to:
  /// **'Activer le suivi santé'**
  String get phConsentSwitch;

  /// No description provided for @phPrivateBanner.
  ///
  /// In fr, this message translates to:
  /// **'Données strictement personnelles — jamais utilisées par l\'IA'**
  String get phPrivateBanner;

  /// No description provided for @phNotes.
  ///
  /// In fr, this message translates to:
  /// **'Notes'**
  String get phNotes;

  /// No description provided for @phMeasures.
  ///
  /// In fr, this message translates to:
  /// **'Mesures'**
  String get phMeasures;

  /// No description provided for @phAddNote.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle note'**
  String get phAddNote;

  /// No description provided for @phAddMeasure.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle mesure'**
  String get phAddMeasure;

  /// No description provided for @phNoteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Titre (facultatif)'**
  String get phNoteTitle;

  /// No description provided for @phNoteBody.
  ///
  /// In fr, this message translates to:
  /// **'Contenu de la note'**
  String get phNoteBody;

  /// No description provided for @phNoteUntitled.
  ///
  /// In fr, this message translates to:
  /// **'Note sans titre'**
  String get phNoteUntitled;

  /// No description provided for @phMetricLabel.
  ///
  /// In fr, this message translates to:
  /// **'Type de mesure'**
  String get phMetricLabel;

  /// No description provided for @phMetricPoids.
  ///
  /// In fr, this message translates to:
  /// **'Poids'**
  String get phMetricPoids;

  /// No description provided for @phMetricTensionSys.
  ///
  /// In fr, this message translates to:
  /// **'Tension systolique'**
  String get phMetricTensionSys;

  /// No description provided for @phMetricTensionDia.
  ///
  /// In fr, this message translates to:
  /// **'Tension diastolique'**
  String get phMetricTensionDia;

  /// No description provided for @phMetricTemperature.
  ///
  /// In fr, this message translates to:
  /// **'Température'**
  String get phMetricTemperature;

  /// No description provided for @phMetricGlycemie.
  ///
  /// In fr, this message translates to:
  /// **'Glycémie'**
  String get phMetricGlycemie;

  /// No description provided for @phValue.
  ///
  /// In fr, this message translates to:
  /// **'Valeur'**
  String get phValue;

  /// No description provided for @phUnit.
  ///
  /// In fr, this message translates to:
  /// **'Unité'**
  String get phUnit;

  /// No description provided for @phInvalidValue.
  ///
  /// In fr, this message translates to:
  /// **'Renseignez une valeur positive'**
  String get phInvalidValue;

  /// No description provided for @phEmptyNotes.
  ///
  /// In fr, this message translates to:
  /// **'Aucune note enregistrée.'**
  String get phEmptyNotes;

  /// No description provided for @phEmptyMeasures.
  ///
  /// In fr, this message translates to:
  /// **'Aucune mesure enregistrée.'**
  String get phEmptyMeasures;

  /// No description provided for @phSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get phSave;

  /// No description provided for @phDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get phDelete;

  /// No description provided for @irrTitle.
  ///
  /// In fr, this message translates to:
  /// **'Estimation d\'irrigation'**
  String get irrTitle;

  /// No description provided for @irrSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Besoin en eau de la culture : ETc = Kc × ET0 — estimation indicative'**
  String get irrSubtitle;

  /// No description provided for @irrKc.
  ///
  /// In fr, this message translates to:
  /// **'Coefficient cultural (Kc)'**
  String get irrKc;

  /// No description provided for @irrEt0.
  ///
  /// In fr, this message translates to:
  /// **'Évapotranspiration de référence ET0 (mm/jour)'**
  String get irrEt0;

  /// No description provided for @irrRain.
  ///
  /// In fr, this message translates to:
  /// **'Pluie efficace (mm/jour)'**
  String get irrRain;

  /// No description provided for @irrArea.
  ///
  /// In fr, this message translates to:
  /// **'Surface (ha) — facultatif'**
  String get irrArea;

  /// No description provided for @irrSystem.
  ///
  /// In fr, this message translates to:
  /// **'Système d\'irrigation'**
  String get irrSystem;

  /// No description provided for @irrSystemDrip.
  ///
  /// In fr, this message translates to:
  /// **'Goutte-à-goutte (90 %)'**
  String get irrSystemDrip;

  /// No description provided for @irrSystemSprinkler.
  ///
  /// In fr, this message translates to:
  /// **'Aspersion (75 %)'**
  String get irrSystemSprinkler;

  /// No description provided for @irrSystemGravity.
  ///
  /// In fr, this message translates to:
  /// **'Gravitaire (50 %)'**
  String get irrSystemGravity;

  /// No description provided for @irrSystemNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucun — besoin net uniquement'**
  String get irrSystemNone;

  /// No description provided for @irrEstimate.
  ///
  /// In fr, this message translates to:
  /// **'Estimer'**
  String get irrEstimate;

  /// No description provided for @irrResultEtc.
  ///
  /// In fr, this message translates to:
  /// **'Évapotranspiration de la culture (ETc)'**
  String get irrResultEtc;

  /// No description provided for @irrResultNet.
  ///
  /// In fr, this message translates to:
  /// **'Besoin net'**
  String get irrResultNet;

  /// No description provided for @irrResultGross.
  ///
  /// In fr, this message translates to:
  /// **'Besoin brut'**
  String get irrResultGross;

  /// No description provided for @irrResultVolume.
  ///
  /// In fr, this message translates to:
  /// **'Volume à apporter'**
  String get irrResultVolume;

  /// No description provided for @irrMissingData.
  ///
  /// In fr, this message translates to:
  /// **'Données manquantes'**
  String get irrMissingData;

  /// No description provided for @irrHypotheses.
  ///
  /// In fr, this message translates to:
  /// **'Hypothèses de calcul'**
  String get irrHypotheses;

  /// No description provided for @profileInfoTitle.
  ///
  /// In fr, this message translates to:
  /// **'Informations'**
  String get profileInfoTitle;

  /// No description provided for @fieldEmail.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get fieldEmail;

  /// No description provided for @fieldPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get fieldPhone;

  /// No description provided for @profileLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue préférée'**
  String get profileLanguage;

  /// No description provided for @profileSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer les modifications'**
  String get profileSave;

  /// No description provided for @profileSaved.
  ///
  /// In fr, this message translates to:
  /// **'Profil mis à jour'**
  String get profileSaved;

  /// No description provided for @adminTitle.
  ///
  /// In fr, this message translates to:
  /// **'Administration'**
  String get adminTitle;

  /// No description provided for @adminSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Gérez la plateforme et ses utilisateurs'**
  String get adminSubtitle;

  /// No description provided for @adminSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un utilisateur…'**
  String get adminSearchHint;

  /// No description provided for @adminEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun utilisateur trouvé'**
  String get adminEmpty;

  /// No description provided for @adminSuspended.
  ///
  /// In fr, this message translates to:
  /// **'Suspendu'**
  String get adminSuspended;

  /// No description provided for @adminRoleUser.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur'**
  String get adminRoleUser;

  /// No description provided for @adminRoleContributor.
  ///
  /// In fr, this message translates to:
  /// **'Contributeur'**
  String get adminRoleContributor;

  /// No description provided for @adminRoleExpert.
  ///
  /// In fr, this message translates to:
  /// **'Expert / réviseur'**
  String get adminRoleExpert;

  /// No description provided for @adminRoleAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Administrateur'**
  String get adminRoleAdmin;

  /// No description provided for @adminRolesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rôles de {name}'**
  String adminRolesTitle(Object name);

  /// No description provided for @adminSaveRoles.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer les rôles'**
  String get adminSaveRoles;

  /// No description provided for @dashboardToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get dashboardToday;

  /// No description provided for @dashboardLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger le tableau de bord.'**
  String get dashboardLoadError;

  /// No description provided for @activityAiQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Question IA posée'**
  String get activityAiQuestion;

  /// No description provided for @activityHealthNote.
  ///
  /// In fr, this message translates to:
  /// **'Note santé'**
  String get activityHealthNote;

  /// No description provided for @activityFarmAdded.
  ///
  /// In fr, this message translates to:
  /// **'Exploitation ajoutée'**
  String get activityFarmAdded;

  /// No description provided for @timeNow.
  ///
  /// In fr, this message translates to:
  /// **'à l\'instant'**
  String get timeNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In fr, this message translates to:
  /// **'il y a {n} min'**
  String timeMinutesAgo(int n);

  /// No description provided for @timeHoursAgo.
  ///
  /// In fr, this message translates to:
  /// **'il y a {n} h'**
  String timeHoursAgo(int n);

  /// No description provided for @timeDaysAgo.
  ///
  /// In fr, this message translates to:
  /// **'il y a {n} j'**
  String timeDaysAgo(int n);

  /// No description provided for @settingsSaved.
  ///
  /// In fr, this message translates to:
  /// **'Préférences enregistrées'**
  String get settingsSaved;

  /// No description provided for @settingsUnitsMetric.
  ///
  /// In fr, this message translates to:
  /// **'Métrique'**
  String get settingsUnitsMetric;

  /// No description provided for @settingsUnitsImperial.
  ///
  /// In fr, this message translates to:
  /// **'Impérial'**
  String get settingsUnitsImperial;

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @chipIa.
  ///
  /// In fr, this message translates to:
  /// **'IA'**
  String get chipIa;

  /// No description provided for @closingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ensemble, cultivons un avenir plus serein'**
  String get closingTitle;

  /// No description provided for @closingSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Une technologie au service de l\'agriculture, de la santé et du savoir africain'**
  String get closingSubtitle;

  /// No description provided for @footerDurable.
  ///
  /// In fr, this message translates to:
  /// **'Innovation • Solidarité • Développement Durable'**
  String get footerDurable;

  /// No description provided for @orContinueWith.
  ///
  /// In fr, this message translates to:
  /// **'ou continuer avec'**
  String get orContinueWith;

  /// No description provided for @kpiMonthlyDelta.
  ///
  /// In fr, this message translates to:
  /// **'+{n} ce mois'**
  String kpiMonthlyDelta(int n);

  /// No description provided for @viewAll.
  ///
  /// In fr, this message translates to:
  /// **'Voir tout'**
  String get viewAll;

  /// No description provided for @viewLess.
  ///
  /// In fr, this message translates to:
  /// **'Réduire'**
  String get viewLess;

  /// No description provided for @notificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification pour le moment.'**
  String get notificationsEmpty;

  /// No description provided for @notificationsLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les notifications.'**
  String get notificationsLoadError;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In fr, this message translates to:
  /// **'Tout marquer comme lu'**
  String get notificationsMarkAllRead;

  /// No description provided for @agriTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon Agriculture'**
  String get agriTitle;

  /// No description provided for @agriTabFarms.
  ///
  /// In fr, this message translates to:
  /// **'Exploitations'**
  String get agriTabFarms;

  /// No description provided for @agriTabFinances.
  ///
  /// In fr, this message translates to:
  /// **'Finances'**
  String get agriTabFinances;

  /// No description provided for @agriRegionShort.
  ///
  /// In fr, this message translates to:
  /// **'Région : {region}'**
  String agriRegionShort(String region);

  /// No description provided for @agriYieldTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rendement par hectare'**
  String get agriYieldTitle;

  /// No description provided for @agriResultTitle.
  ///
  /// In fr, this message translates to:
  /// **'Résultat économique'**
  String get agriResultTitle;

  /// No description provided for @agriYieldUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Aucune donnée de rendement pour le moment.'**
  String get agriYieldUnavailable;

  /// No description provided for @agriNoActivities.
  ///
  /// In fr, this message translates to:
  /// **'Aucune activité enregistrée.'**
  String get agriNoActivities;

  /// No description provided for @healthTitle.
  ///
  /// In fr, this message translates to:
  /// **'Santé & Prévention'**
  String get healthTitle;

  /// No description provided for @healthTabDiseases.
  ///
  /// In fr, this message translates to:
  /// **'Maladies'**
  String get healthTabDiseases;

  /// No description provided for @healthViewDetails.
  ///
  /// In fr, this message translates to:
  /// **'Voir les détails'**
  String get healthViewDetails;

  /// No description provided for @healthConsultTitle.
  ///
  /// In fr, this message translates to:
  /// **'Conseils de consultation'**
  String get healthConsultTitle;

  /// No description provided for @healthTipPrepare.
  ///
  /// In fr, this message translates to:
  /// **'Préparez vos symptômes à l\'avance'**
  String get healthTipPrepare;

  /// No description provided for @healthTipCarry.
  ///
  /// In fr, this message translates to:
  /// **'Ayez votre carnet de santé avec vous'**
  String get healthTipCarry;

  /// No description provided for @healthTipAsk.
  ///
  /// In fr, this message translates to:
  /// **'Posez des questions au médecin'**
  String get healthTipAsk;

  /// No description provided for @healthPreventionTips.
  ///
  /// In fr, this message translates to:
  /// **'Conseils de prévention'**
  String get healthPreventionTips;

  /// No description provided for @healthTipNet.
  ///
  /// In fr, this message translates to:
  /// **'Utilisez une moustiquaire imprégnée'**
  String get healthTipNet;

  /// No description provided for @healthTipStagnant.
  ///
  /// In fr, this message translates to:
  /// **'Évitez les eaux stagnantes'**
  String get healthTipStagnant;

  /// No description provided for @healthTipPro.
  ///
  /// In fr, this message translates to:
  /// **'Consultez un professionnel de santé'**
  String get healthTipPro;

  /// No description provided for @healthNutritionTips.
  ///
  /// In fr, this message translates to:
  /// **'Conseils nutrition'**
  String get healthNutritionTips;

  /// No description provided for @healthTipVariety.
  ///
  /// In fr, this message translates to:
  /// **'Variez les sources locales de protéines'**
  String get healthTipVariety;

  /// No description provided for @healthTipWater.
  ///
  /// In fr, this message translates to:
  /// **'Buvez de l\'eau potable traitée'**
  String get healthTipWater;

  /// No description provided for @healthTipSeason.
  ///
  /// In fr, this message translates to:
  /// **'Consommez des fruits et légumes de saison'**
  String get healthTipSeason;

  /// No description provided for @botTitle.
  ///
  /// In fr, this message translates to:
  /// **'Botanique Africaine'**
  String get botTitle;

  /// No description provided for @botBreadcrumbModule.
  ///
  /// In fr, this message translates to:
  /// **'Module Botanique'**
  String get botBreadcrumbModule;

  /// No description provided for @botTabPlants.
  ///
  /// In fr, this message translates to:
  /// **'Plantes'**
  String get botTabPlants;

  /// No description provided for @botTabUses.
  ///
  /// In fr, this message translates to:
  /// **'Usages'**
  String get botTabUses;

  /// No description provided for @botLocalName.
  ///
  /// In fr, this message translates to:
  /// **'Nom local : {names}'**
  String botLocalName(String names);

  /// No description provided for @botUsagesLabel.
  ///
  /// In fr, this message translates to:
  /// **'Usages : {usages}'**
  String botUsagesLabel(String usages);

  /// No description provided for @botViewMore.
  ///
  /// In fr, this message translates to:
  /// **'Voir plus'**
  String get botViewMore;

  /// No description provided for @botPopular.
  ///
  /// In fr, this message translates to:
  /// **'Autres plantes populaires'**
  String get botPopular;

  /// No description provided for @aiPageTitle.
  ///
  /// In fr, this message translates to:
  /// **'Assistant IA AfriSmart'**
  String get aiPageTitle;

  /// No description provided for @aiSourcesFooter.
  ///
  /// In fr, this message translates to:
  /// **'Réponses basées sur des sources fiables'**
  String get aiSourcesFooter;

  /// No description provided for @profileTabPreferences.
  ///
  /// In fr, this message translates to:
  /// **'Préférences'**
  String get profileTabPreferences;

  /// No description provided for @profileTabSecurity.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité'**
  String get profileTabSecurity;

  /// No description provided for @profileUpdate.
  ///
  /// In fr, this message translates to:
  /// **'Modifier mon profil'**
  String get profileUpdate;

  /// No description provided for @editorialTitle.
  ///
  /// In fr, this message translates to:
  /// **'Gestion éditoriale'**
  String get editorialTitle;

  /// No description provided for @editorialSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer, réviser et publier les fiches Santé et Botanique.'**
  String get editorialSubtitle;

  /// No description provided for @editorialHealth.
  ///
  /// In fr, this message translates to:
  /// **'Santé'**
  String get editorialHealth;

  /// No description provided for @editorialBotany.
  ///
  /// In fr, this message translates to:
  /// **'Botanique'**
  String get editorialBotany;

  /// No description provided for @editorialNewDisease.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle fiche santé'**
  String get editorialNewDisease;

  /// No description provided for @editorialNewPlant.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle fiche botanique'**
  String get editorialNewPlant;

  /// No description provided for @editorialEditRecord.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la fiche'**
  String get editorialEditRecord;

  /// No description provided for @editorialEmptyHealth.
  ///
  /// In fr, this message translates to:
  /// **'Aucune fiche Santé à gérer.'**
  String get editorialEmptyHealth;

  /// No description provided for @editorialEmptyBotany.
  ///
  /// In fr, this message translates to:
  /// **'Aucune fiche Botanique à gérer.'**
  String get editorialEmptyBotany;

  /// No description provided for @editorialLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les contenus éditoriaux.'**
  String get editorialLoadError;

  /// No description provided for @editorialUpdatedAt.
  ///
  /// In fr, this message translates to:
  /// **'Mise à jour le {date}'**
  String editorialUpdatedAt(String date);

  /// No description provided for @editorialNoSourcesAttached.
  ///
  /// In fr, this message translates to:
  /// **'Aucune source associée : la publication sera refusée.'**
  String get editorialNoSourcesAttached;

  /// No description provided for @editorialStatusDraft.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon'**
  String get editorialStatusDraft;

  /// No description provided for @editorialStatusReview.
  ///
  /// In fr, this message translates to:
  /// **'En révision'**
  String get editorialStatusReview;

  /// No description provided for @editorialStatusValidated.
  ///
  /// In fr, this message translates to:
  /// **'Validée'**
  String get editorialStatusValidated;

  /// No description provided for @editorialStatusPublished.
  ///
  /// In fr, this message translates to:
  /// **'Publiée'**
  String get editorialStatusPublished;

  /// No description provided for @editorialStatusSuspended.
  ///
  /// In fr, this message translates to:
  /// **'Suspendue'**
  String get editorialStatusSuspended;

  /// No description provided for @editorialStatusArchived.
  ///
  /// In fr, this message translates to:
  /// **'Archivée'**
  String get editorialStatusArchived;

  /// No description provided for @editorialEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get editorialEdit;

  /// No description provided for @editorialSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Soumettre'**
  String get editorialSubmit;

  /// No description provided for @editorialValidate.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get editorialValidate;

  /// No description provided for @editorialPublish.
  ///
  /// In fr, this message translates to:
  /// **'Publier'**
  String get editorialPublish;

  /// No description provided for @editorialSuspend.
  ///
  /// In fr, this message translates to:
  /// **'Suspendre'**
  String get editorialSuspend;

  /// No description provided for @editorialArchive.
  ///
  /// In fr, this message translates to:
  /// **'Archiver'**
  String get editorialArchive;

  /// No description provided for @editorialConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer l’action'**
  String get editorialConfirmTitle;

  /// No description provided for @editorialConfirmAction.
  ///
  /// In fr, this message translates to:
  /// **'Voulez-vous effectuer l’action « {action} » ?'**
  String editorialConfirmAction(String action);

  /// No description provided for @editorialActionCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Workflow éditorial mis à jour.'**
  String get editorialActionCompleted;

  /// No description provided for @editorialCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get editorialCreate;

  /// No description provided for @editorialSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer les modifications'**
  String get editorialSave;

  /// No description provided for @editorialSaved.
  ///
  /// In fr, this message translates to:
  /// **'Fiche enregistrée.'**
  String get editorialSaved;

  /// No description provided for @editorialRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ est obligatoire.'**
  String get editorialRequired;

  /// No description provided for @editorialTooShort.
  ///
  /// In fr, this message translates to:
  /// **'La valeur saisie est trop courte.'**
  String get editorialTooShort;

  /// No description provided for @editorialDiseaseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Titre de la fiche'**
  String get editorialDiseaseTitle;

  /// No description provided for @editorialCategory.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get editorialCategory;

  /// No description provided for @editorialSummary.
  ///
  /// In fr, this message translates to:
  /// **'Résumé'**
  String get editorialSummary;

  /// No description provided for @editorialSymptomsLines.
  ///
  /// In fr, this message translates to:
  /// **'Symptômes (une entrée par ligne)'**
  String get editorialSymptomsLines;

  /// No description provided for @editorialWarningSignsLines.
  ///
  /// In fr, this message translates to:
  /// **'Signes d’alerte (une entrée par ligne)'**
  String get editorialWarningSignsLines;

  /// No description provided for @editorialPreventionLines.
  ///
  /// In fr, this message translates to:
  /// **'Prévention (une entrée par ligne)'**
  String get editorialPreventionLines;

  /// No description provided for @editorialNutrition.
  ///
  /// In fr, this message translates to:
  /// **'Nutrition (facultatif)'**
  String get editorialNutrition;

  /// No description provided for @editorialScientificName.
  ///
  /// In fr, this message translates to:
  /// **'Nom scientifique'**
  String get editorialScientificName;

  /// No description provided for @editorialCommonName.
  ///
  /// In fr, this message translates to:
  /// **'Nom courant'**
  String get editorialCommonName;

  /// No description provided for @editorialFamily.
  ///
  /// In fr, this message translates to:
  /// **'Famille'**
  String get editorialFamily;

  /// No description provided for @editorialNameWolof.
  ///
  /// In fr, this message translates to:
  /// **'Nom en wolof'**
  String get editorialNameWolof;

  /// No description provided for @editorialNamePulaar.
  ///
  /// In fr, this message translates to:
  /// **'Nom en pulaar'**
  String get editorialNamePulaar;

  /// No description provided for @editorialRegion.
  ///
  /// In fr, this message translates to:
  /// **'Région'**
  String get editorialRegion;

  /// No description provided for @editorialDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get editorialDescription;

  /// No description provided for @editorialHabitat.
  ///
  /// In fr, this message translates to:
  /// **'Habitat'**
  String get editorialHabitat;

  /// No description provided for @editorialTraditionalUsagesLines.
  ///
  /// In fr, this message translates to:
  /// **'Usages traditionnels (une entrée par ligne)'**
  String get editorialTraditionalUsagesLines;

  /// No description provided for @editorialPrecautionsLines.
  ///
  /// In fr, this message translates to:
  /// **'Précautions (une entrée par ligne)'**
  String get editorialPrecautionsLines;

  /// No description provided for @editorialSafetyEstablished.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité établie'**
  String get editorialSafetyEstablished;

  /// No description provided for @editorialSources.
  ///
  /// In fr, this message translates to:
  /// **'Sources de la fiche'**
  String get editorialSources;

  /// No description provided for @editorialSourcesHint.
  ///
  /// In fr, this message translates to:
  /// **'Une fiche doit citer au moins une source avant publication.'**
  String get editorialSourcesHint;

  /// No description provided for @editorialNoSources.
  ///
  /// In fr, this message translates to:
  /// **'Aucune source dans le registre.'**
  String get editorialNoSources;

  /// No description provided for @editorialAddSource.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une source'**
  String get editorialAddSource;

  /// No description provided for @editorialChooseReviewDate.
  ///
  /// In fr, this message translates to:
  /// **'Choisir la prochaine date de révision'**
  String get editorialChooseReviewDate;

  /// No description provided for @editorialClearReviewDate.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la date de révision'**
  String get editorialClearReviewDate;

  /// No description provided for @editorialReviewDate.
  ///
  /// In fr, this message translates to:
  /// **'Prochaine révision : {date}'**
  String editorialReviewDate(String date);

  /// No description provided for @editorialBenefits.
  ///
  /// In fr, this message translates to:
  /// **'Bénéfices'**
  String get editorialBenefits;

  /// No description provided for @editorialBenefitLabel.
  ///
  /// In fr, this message translates to:
  /// **'Bénéfice'**
  String get editorialBenefitLabel;

  /// No description provided for @editorialEvidenceLevel.
  ///
  /// In fr, this message translates to:
  /// **'Niveau de preuve'**
  String get editorialEvidenceLevel;

  /// No description provided for @editorialEvidenceFood.
  ///
  /// In fr, this message translates to:
  /// **'Alimentaire'**
  String get editorialEvidenceFood;

  /// No description provided for @editorialEvidenceTraditional.
  ///
  /// In fr, this message translates to:
  /// **'Traditionnelle'**
  String get editorialEvidenceTraditional;

  /// No description provided for @editorialEvidenceStudies.
  ///
  /// In fr, this message translates to:
  /// **'Études scientifiques'**
  String get editorialEvidenceStudies;

  /// No description provided for @editorialEvidenceClinical.
  ///
  /// In fr, this message translates to:
  /// **'Preuve clinique'**
  String get editorialEvidenceClinical;

  /// No description provided for @editorialAddBenefit.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un bénéfice'**
  String get editorialAddBenefit;

  /// No description provided for @editorialPreparations.
  ///
  /// In fr, this message translates to:
  /// **'Préparations'**
  String get editorialPreparations;

  /// No description provided for @editorialPreparationName.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la préparation'**
  String get editorialPreparationName;

  /// No description provided for @editorialPreparationKind.
  ///
  /// In fr, this message translates to:
  /// **'Type de préparation'**
  String get editorialPreparationKind;

  /// No description provided for @editorialPreparationDrink.
  ///
  /// In fr, this message translates to:
  /// **'Boisson'**
  String get editorialPreparationDrink;

  /// No description provided for @editorialPreparationJuice.
  ///
  /// In fr, this message translates to:
  /// **'Jus'**
  String get editorialPreparationJuice;

  /// No description provided for @editorialPreparationInfusion.
  ///
  /// In fr, this message translates to:
  /// **'Infusion'**
  String get editorialPreparationInfusion;

  /// No description provided for @editorialPreparationSyrup.
  ///
  /// In fr, this message translates to:
  /// **'Sirop'**
  String get editorialPreparationSyrup;

  /// No description provided for @editorialPreparationDish.
  ///
  /// In fr, this message translates to:
  /// **'Plat'**
  String get editorialPreparationDish;

  /// No description provided for @editorialPreparationOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get editorialPreparationOther;

  /// No description provided for @editorialIngredientsLines.
  ///
  /// In fr, this message translates to:
  /// **'Ingrédients (une entrée par ligne)'**
  String get editorialIngredientsLines;

  /// No description provided for @editorialStepsLines.
  ///
  /// In fr, this message translates to:
  /// **'Étapes (une entrée par ligne)'**
  String get editorialStepsLines;

  /// No description provided for @editorialAddPreparation.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une préparation'**
  String get editorialAddPreparation;

  /// No description provided for @editorialRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get editorialRemove;

  /// No description provided for @editorialSourceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Titre de la source'**
  String get editorialSourceTitle;

  /// No description provided for @editorialSourcePublisher.
  ///
  /// In fr, this message translates to:
  /// **'Éditeur ou organisme'**
  String get editorialSourcePublisher;

  /// No description provided for @editorialSourceUrl.
  ///
  /// In fr, this message translates to:
  /// **'URL (facultatif)'**
  String get editorialSourceUrl;

  /// No description provided for @editorialSourceKind.
  ///
  /// In fr, this message translates to:
  /// **'Type de source'**
  String get editorialSourceKind;

  /// No description provided for @editorialInvalidUrl.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez une URL HTTP ou HTTPS valide.'**
  String get editorialInvalidUrl;

  /// No description provided for @profileSecurityNote.
  ///
  /// In fr, this message translates to:
  /// **'Consultez les sessions actives et révoquez les appareils que vous ne reconnaissez pas. Vous pouvez vous déconnecter de cet appareil ci-dessous.'**
  String get profileSecurityNote;

  /// No description provided for @profileSessionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Sessions actives'**
  String get profileSessionsTitle;

  /// No description provided for @profileSessionsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune session active pour le moment.'**
  String get profileSessionsEmpty;

  /// No description provided for @profileSessionsLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les sessions.'**
  String get profileSessionsLoadError;

  /// No description provided for @profileSessionsCurrentUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d’identifier la session de cet appareil. Reconnectez-vous pour gérer vos autres sessions.'**
  String get profileSessionsCurrentUnknown;

  /// No description provided for @profileSessionThisDevice.
  ///
  /// In fr, this message translates to:
  /// **'Cet appareil'**
  String get profileSessionThisDevice;

  /// No description provided for @profileSessionUnknownDevice.
  ///
  /// In fr, this message translates to:
  /// **'Appareil non identifié'**
  String get profileSessionUnknownDevice;

  /// No description provided for @profileSessionCreatedAt.
  ///
  /// In fr, this message translates to:
  /// **'Connexion le {date}'**
  String profileSessionCreatedAt(String date);

  /// No description provided for @profileSessionExpiresAt.
  ///
  /// In fr, this message translates to:
  /// **'Expire le {date}'**
  String profileSessionExpiresAt(String date);

  /// No description provided for @profileSessionRevoke.
  ///
  /// In fr, this message translates to:
  /// **'Révoquer'**
  String get profileSessionRevoke;

  /// No description provided for @profileSessionRevokeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Révoquer cette session ?'**
  String get profileSessionRevokeTitle;

  /// No description provided for @profileSessionRevokeBody.
  ///
  /// In fr, this message translates to:
  /// **'La session sera révoquée et ne pourra plus être renouvelée. Les connexions émises par une ancienne version peuvent rester actives jusqu’à l’expiration de leur jeton.'**
  String get profileSessionRevokeBody;

  /// No description provided for @profileSessionRevoked.
  ///
  /// In fr, this message translates to:
  /// **'Session révoquée.'**
  String get profileSessionRevoked;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get profileDeleteAccount;

  /// No description provided for @profileDeleteAccountConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Programmer la suppression du compte ?'**
  String get profileDeleteAccountConfirmTitle;

  /// No description provided for @profileDeleteAccountConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte sera bloqué immédiatement. La suppression définitive, y compris vos données et fiches éditoriales, aura lieu après un délai de grâce de 7 jours. Vous pourrez annuler avec le code de récupération.'**
  String get profileDeleteAccountConfirmBody;

  /// No description provided for @profileDeleteAccountScheduled.
  ///
  /// In fr, this message translates to:
  /// **'La suppression est programmée pour le {date}. Votre compte est bloqué. Vous pouvez annuler la demande pendant 7 jours avec le code ci-dessous.'**
  String profileDeleteAccountScheduled(String date);

  /// No description provided for @profileDeleteAccountToken.
  ///
  /// In fr, this message translates to:
  /// **'Code d’annulation : {token}'**
  String profileDeleteAccountToken(String token);

  /// No description provided for @profileDeleteAccountTokenLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code d’annulation'**
  String get profileDeleteAccountTokenLabel;

  /// No description provided for @profileDeleteAccountEmailSent.
  ///
  /// In fr, this message translates to:
  /// **'Une copie du code a été envoyée à votre adresse email vérifiée.'**
  String get profileDeleteAccountEmailSent;

  /// No description provided for @profileDeleteAccountEmailNotSent.
  ///
  /// In fr, this message translates to:
  /// **'Aucun email vérifié n’est associé à ce compte. Conservez ce code dans un endroit sûr.'**
  String get profileDeleteAccountEmailNotSent;

  /// No description provided for @profileCancelDeletion.
  ///
  /// In fr, this message translates to:
  /// **'Annuler une suppression'**
  String get profileCancelDeletion;

  /// No description provided for @profileCancelDeletionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la suppression du compte'**
  String get profileCancelDeletionTitle;

  /// No description provided for @profileCancelDeletionInstructions.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez le code d’annulation reçu par email ou enregistré sur cet appareil.'**
  String get profileCancelDeletionInstructions;

  /// No description provided for @profileCancelDeletionSuccess.
  ///
  /// In fr, this message translates to:
  /// **'La demande de suppression a été annulée. Vous pouvez vous connecter.'**
  String get profileCancelDeletionSuccess;

  /// No description provided for @profileDeleteAccountError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de programmer la suppression du compte.'**
  String get profileDeleteAccountError;

  /// No description provided for @profileCancelDeletionError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d’annuler la suppression. Vérifiez le code et son délai de validité.'**
  String get profileCancelDeletionError;

  /// No description provided for @adminNewUser.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel utilisateur'**
  String get adminNewUser;

  /// No description provided for @adminColUser.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur'**
  String get adminColUser;

  /// No description provided for @adminColRole.
  ///
  /// In fr, this message translates to:
  /// **'Rôle'**
  String get adminColRole;

  /// No description provided for @adminColStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get adminColStatus;

  /// No description provided for @adminColActions.
  ///
  /// In fr, this message translates to:
  /// **'Actions'**
  String get adminColActions;

  /// No description provided for @adminActive.
  ///
  /// In fr, this message translates to:
  /// **'Actif'**
  String get adminActive;

  /// No description provided for @adminPerPage.
  ///
  /// In fr, this message translates to:
  /// **'Afficher {n} par page'**
  String adminPerPage(int n);

  /// No description provided for @adminPageN.
  ///
  /// In fr, this message translates to:
  /// **'Page {n}'**
  String adminPageN(int n);

  /// No description provided for @adminRegisterHint.
  ///
  /// In fr, this message translates to:
  /// **'Les nouveaux comptes se créent depuis la page d\'inscription publique.'**
  String get adminRegisterHint;

  /// No description provided for @noResults.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat'**
  String get noResults;

  /// No description provided for @agriChooseFarm.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une exploitation'**
  String get agriChooseFarm;

  /// No description provided for @adminTabUsers.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateurs'**
  String get adminTabUsers;

  /// No description provided for @adminTabContents.
  ///
  /// In fr, this message translates to:
  /// **'Contenus'**
  String get adminTabContents;

  /// No description provided for @adminTabStats.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques'**
  String get adminTabStats;

  /// No description provided for @agriYieldDelta.
  ///
  /// In fr, this message translates to:
  /// **'+{pct} %'**
  String agriYieldDelta(int pct);

  /// No description provided for @agriFinanceDelta.
  ///
  /// In fr, this message translates to:
  /// **'+ {amount}'**
  String agriFinanceDelta(String amount);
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
