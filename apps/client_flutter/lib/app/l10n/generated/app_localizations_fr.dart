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
  String get registerAccountCreatedLoginFailed =>
      'Votre compte a été créé, mais la connexion n\'a pas abouti. Réessayez sans créer un autre compte.';

  @override
  String get registerRetryLogin => 'Réessayer la connexion';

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
  String get authNetworkError =>
      'Connexion réseau impossible. Vérifiez votre connexion.';

  @override
  String get authTimeoutError => 'Le serveur ne répond pas à temps. Réessayez.';

  @override
  String get authServiceUnavailable =>
      'Le service est temporairement indisponible.';

  @override
  String get authConfigurationError =>
      'Configuration de connexion invalide. Contactez l’assistance.';

  @override
  String get authRetryAction => 'Réessayer';

  @override
  String dashboardGreeting(String name) {
    return 'Bonjour $name ! 👋';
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
  String get profileEmailVerified => 'Adresse email vérifiée';

  @override
  String get profileEmailUnverified => 'Adresse email non vérifiée';

  @override
  String get profileVerifyEmail => 'Vérifier mon email';

  @override
  String get fieldVerificationCode => 'Code de vérification';

  @override
  String get profileEmailVerificationTitle => 'Vérifier votre adresse email';

  @override
  String get profileEmailVerificationInstructions =>
      'Saisissez le code à 6 chiffres envoyé à votre adresse email.';

  @override
  String profileEmailVerificationDevCode(String code) {
    return 'Code de vérification (environnement de développement) : $code';
  }

  @override
  String get profileEmailVerificationConfirm => 'Confirmer';

  @override
  String get profileEmailVerifiedSuccess => 'Adresse email vérifiée.';

  @override
  String get profileExportData => 'Exporter mes données';

  @override
  String get profileDataExportSuccess => 'Export des données téléchargé.';

  @override
  String get profileDataExportError => 'Impossible d’enregistrer l’export.';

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

  @override
  String get agriSubtitle => 'Suivez et gérez vos activités agricoles';

  @override
  String get agriFarmsEmpty => 'Aucune exploitation pour le moment.';

  @override
  String get agriNewFarm => 'Nouvelle exploitation';

  @override
  String get agriFarmNameLabel => 'Nom de l\'exploitation';

  @override
  String get agriRegion => 'Région';

  @override
  String get agriLocality => 'Localité';

  @override
  String get agriSurfaceTotal => 'Surface totale (ha)';

  @override
  String get agriDeleteFarm => 'Supprimer l\'exploitation';

  @override
  String get agriDeleteFarmConfirm =>
      'Cette exploitation et son accès seront archivés. Continuer ?';

  @override
  String get agriSummaryExpenses => 'Dépenses';

  @override
  String get agriSummaryRevenues => 'Recettes';

  @override
  String get agriSummaryGrossResult => 'Résultat brut';

  @override
  String get agriSummaryCostPerHa => 'Coût / ha';

  @override
  String get agriSummaryYield => 'Rendement (kg/ha)';

  @override
  String get agriSummaryCultivatedArea => 'Surface cultivée (ha)';

  @override
  String get agriSummaryHarvestKg => 'Récoltes (kg)';

  @override
  String get agriSummaryUnavailable => 'N/D';

  @override
  String get agriParcels => 'Parcelles';

  @override
  String get agriNewParcel => 'Nouvelle parcelle';

  @override
  String get agriParcelName => 'Nom de la parcelle';

  @override
  String get agriParcelArea => 'Surface (ha)';

  @override
  String get agriSoilType => 'Type de sol';

  @override
  String get agriCampaigns => 'Campagnes';

  @override
  String get agriNewCampaign => 'Nouvelle campagne';

  @override
  String get agriCampaignName => 'Nom de la campagne';

  @override
  String get agriSeason => 'Saison';

  @override
  String get agriStartDate => 'Date de début';

  @override
  String get agriEndDate => 'Date de fin';

  @override
  String get agriCampaignActive => 'Active';

  @override
  String get agriCampaignClosed => 'Clôturée';

  @override
  String get agriCloseCampaign => 'Clôturer';

  @override
  String get agriCrops => 'Cultures';

  @override
  String get agriNewCrop => 'Nouvelle culture';

  @override
  String get agriCropName => 'Culture';

  @override
  String get agriVariety => 'Variété (optionnel)';

  @override
  String get agriCropArea => 'Surface (ha)';

  @override
  String get agriSowingDate => 'Date de semis';

  @override
  String get agriParcelOptional => 'Parcelle (optionnel)';

  @override
  String get agriActivities => 'Activités';

  @override
  String get agriNewActivity => 'Ajouter une activité';

  @override
  String get agriActivityType => 'Type d\'activité';

  @override
  String get agriDescription => 'Description (optionnel)';

  @override
  String get agriHarvests => 'Récoltes';

  @override
  String get agriNewHarvest => 'Enregistrer une récolte';

  @override
  String get agriQuantity => 'Quantité';

  @override
  String get agriUnit => 'Unité';

  @override
  String get agriDestination => 'Destination (obligatoire)';

  @override
  String get agriExpenses => 'Dépenses';

  @override
  String get agriNewExpense => 'Nouvelle dépense';

  @override
  String get agriRevenues => 'Recettes';

  @override
  String get agriNewRevenue => 'Nouvelle recette';

  @override
  String get agriSource => 'Source (optionnel)';

  @override
  String get agriAmount => 'Montant (XOF)';

  @override
  String get agriCampaignOptional => 'Campagne (optionnel)';

  @override
  String get agriSave => 'Enregistrer';

  @override
  String get agriNoParcels => 'Aucune parcelle enregistrée.';

  @override
  String get agriNoCampaigns => 'Aucune campagne enregistrée.';

  @override
  String get agriNoExpenses => 'Aucune dépense enregistrée.';

  @override
  String get agriNoRevenues => 'Aucune recette enregistrée.';

  @override
  String get agriNoCrops => 'Aucune culture dans cette campagne.';

  @override
  String get agriSelectDate => 'Choisir une date';

  @override
  String get typeSemis => 'Semis';

  @override
  String get typeIrrigation => 'Irrigation';

  @override
  String get typeFertilisation => 'Fertilisation';

  @override
  String get typeTraitement => 'Traitement';

  @override
  String get typeDesherbage => 'Désherbage';

  @override
  String get typeRecolte => 'Récolte';

  @override
  String get typeAutre => 'Autre';

  @override
  String get unitKg => 'Kilogramme (kg)';

  @override
  String get unitTonne => 'Tonne';

  @override
  String get unitSac => 'Sac';

  @override
  String get unitPiece => 'Pièce';

  @override
  String get destAutoconsommation => 'Autoconsommation';

  @override
  String get destVente => 'Vente';

  @override
  String get destStock => 'Stock';

  @override
  String get destDon => 'Don';

  @override
  String get destTransformation => 'Transformation';

  @override
  String get destAutre => 'Autre';

  @override
  String get catIntrants => 'Intrants';

  @override
  String get catMainOeuvre => 'Main d\'œuvre';

  @override
  String get catEquipement => 'Équipement';

  @override
  String get catTransport => 'Transport';

  @override
  String get catAutre => 'Autre';

  @override
  String get healthSubtitle =>
      'Prenez soin de votre santé et celle de votre famille';

  @override
  String get healthSearchHint => 'Rechercher une maladie…';

  @override
  String get healthAllCategories => 'Tous';

  @override
  String get healthEmpty => 'Aucune fiche disponible pour le moment.';

  @override
  String get healthRetry => 'Réessayer';

  @override
  String get healthEmergency => 'Contacts d\'urgence';

  @override
  String get healthWarningSigns =>
      'Signes d\'alerte — consultez un professionnel de santé';

  @override
  String get healthSymptoms => 'Symptômes';

  @override
  String get healthPrevention => 'Prévention';

  @override
  String get healthNutrition => 'Nutrition';

  @override
  String get healthSources => 'Sources';

  @override
  String healthLastReview(String date) {
    return 'Révisé le $date';
  }

  @override
  String healthNextReview(String date) {
    return 'Prochaine révision : $date';
  }

  @override
  String healthPublishedOn(String date) {
    return 'Publié le $date';
  }

  @override
  String get healthCatRespiratoire => 'Respiratoire';

  @override
  String get healthCatCardiovasculaire => 'Cardiovasculaire';

  @override
  String get healthCatMetabolique => 'Métabolique';

  @override
  String get healthCatDigestive => 'Digestive';

  @override
  String get healthCatInfectieuse => 'Infectieuse';

  @override
  String get healthCatDermatologique => 'Dermatologique';

  @override
  String get healthCatChronique => 'Chronique';

  @override
  String get healthNoEmergency => 'Aucun contact d\'urgence configuré.';

  @override
  String get botSubtitle => 'Découvrez nos plantes et leurs usages';

  @override
  String get botSearchHint => 'Rechercher parmi nos plantes…';

  @override
  String get botAllCategories => 'Toutes';

  @override
  String get botAllRegions => 'Toutes régions';

  @override
  String get botEmpty => 'Aucune plante disponible pour le moment.';

  @override
  String get botRetry => 'Réessayer';

  @override
  String botFamily(String family) {
    return 'Famille : $family';
  }

  @override
  String botHabitat(String habitat) {
    return 'Habitat : $habitat';
  }

  @override
  String get botWolofLabel => 'Wolof';

  @override
  String get botPulaarLabel => 'Pulaar';

  @override
  String get botBenefits => 'Bénéfices';

  @override
  String get botLevelAlimentaire => 'Alimentaire';

  @override
  String get botLevelTraditionnelle => 'Traditionnelle';

  @override
  String get botLevelEtudes => 'Études scientifiques';

  @override
  String get botLevelClinique => 'Preuve clinique';

  @override
  String get botTraditionalUsages => 'Usages traditionnels';

  @override
  String get botTraditionalNotice =>
      'Les usages traditionnels ne préjugent pas d\'une efficacité médicale.';

  @override
  String get botPrecautions => 'Précautions';

  @override
  String get botPrecautionsNotice =>
      'À lire avant toute préparation ou consommation.';

  @override
  String get botSafetyNotEstablished => 'Sécurité non établie';

  @override
  String get botSafetyNotice =>
      'La sécurité d\'emploi de cette plante n\'est pas établie. Restez prudent.';

  @override
  String get botNoConsumptionValidation =>
      'AfriSmart ne valide aucune consommation thérapeutique : demandez l\'avis d\'un professionnel de santé.';

  @override
  String get botPreparations => 'Préparations alimentaires';

  @override
  String get botPreparationsNotice =>
      'Ces préparations sont alimentaires, jamais un traitement.';

  @override
  String get botIngredients => 'Ingrédients';

  @override
  String get botSteps => 'Étapes';

  @override
  String get botSources => 'Sources';

  @override
  String get botCatAlimentaire => 'Alimentaire';

  @override
  String get botCatMedicinale => 'Médicinale';

  @override
  String get botCatAromatique => 'Aromatique';

  @override
  String get botCatCondimentaire => 'Condimentaire';

  @override
  String get botCatOrnementale => 'Ornementale';

  @override
  String get botCatAutre => 'Autre';

  @override
  String get aiSubtitle => 'Vos questions, nos réponses fiables';

  @override
  String get aiDomainAuto => 'Détection auto';

  @override
  String get aiInputHint => 'Posez votre question…';

  @override
  String get aiSend => 'Envoyer';

  @override
  String get aiEmpty =>
      'Choisissez un domaine puis posez votre question : l\'assistant répond en citant ses extraits validés.';

  @override
  String get aiSourcesBanner =>
      'Réponses basées sur des sources fiables — l\'assistant cite ses extraits';

  @override
  String get aiHealthDisclaimer =>
      'L\'assistant ne remplace pas un avis médical ni un professionnel de santé.';

  @override
  String get aiSafetyTitle =>
      'Signes graves détectés — appelez le SAMU au 15 15';

  @override
  String get aiAbstainTitle =>
      'Références insuffisantes — reformulez ou consultez les fiches du module';

  @override
  String get aiHistory => 'Historique';

  @override
  String get aiNewChat => 'Nouvelle conversation';

  @override
  String get aiConversationsEmpty => 'Aucune conversation enregistrée.';

  @override
  String get aiCitations => 'Sources citées';

  @override
  String get phTitle => 'Suivi personnel santé';

  @override
  String get phSubtitle =>
      'Vos notes et vos mesures de santé, strictement privées';

  @override
  String get phConsentTitle => 'Avant de commencer';

  @override
  String get phConsentText =>
      'Le suivi santé est facultatif. Activez-le pour enregistrer vos notes et mesures personnelles : elles restent privées, ne sont jamais partagées et ne sont jamais utilisées par l\'assistant IA.';

  @override
  String get phConsentSwitch => 'Activer le suivi santé';

  @override
  String get phPrivateBanner =>
      'Données strictement personnelles — jamais utilisées par l\'IA';

  @override
  String get phNotes => 'Notes';

  @override
  String get phMeasures => 'Mesures';

  @override
  String get phAddNote => 'Nouvelle note';

  @override
  String get phAddMeasure => 'Nouvelle mesure';

  @override
  String get phNoteTitle => 'Titre (facultatif)';

  @override
  String get phNoteBody => 'Contenu de la note';

  @override
  String get phNoteUntitled => 'Note sans titre';

  @override
  String get phMetricLabel => 'Type de mesure';

  @override
  String get phMetricPoids => 'Poids';

  @override
  String get phMetricTensionSys => 'Tension systolique';

  @override
  String get phMetricTensionDia => 'Tension diastolique';

  @override
  String get phMetricTemperature => 'Température';

  @override
  String get phMetricGlycemie => 'Glycémie';

  @override
  String get phValue => 'Valeur';

  @override
  String get phUnit => 'Unité';

  @override
  String get phInvalidValue => 'Renseignez une valeur positive';

  @override
  String get phEmptyNotes => 'Aucune note enregistrée.';

  @override
  String get phEmptyMeasures => 'Aucune mesure enregistrée.';

  @override
  String get phSave => 'Enregistrer';

  @override
  String get phDelete => 'Supprimer';

  @override
  String get irrTitle => 'Estimation d\'irrigation';

  @override
  String get irrSubtitle =>
      'Besoin en eau de la culture : ETc = Kc × ET0 — estimation indicative';

  @override
  String get irrKc => 'Coefficient cultural (Kc)';

  @override
  String get irrEt0 => 'Évapotranspiration de référence ET0 (mm/jour)';

  @override
  String get irrRain => 'Pluie efficace (mm/jour)';

  @override
  String get irrArea => 'Surface (ha) — facultatif';

  @override
  String get irrSystem => 'Système d\'irrigation';

  @override
  String get irrSystemDrip => 'Goutte-à-goutte (90 %)';

  @override
  String get irrSystemSprinkler => 'Aspersion (75 %)';

  @override
  String get irrSystemGravity => 'Gravitaire (50 %)';

  @override
  String get irrSystemNone => 'Aucun — besoin net uniquement';

  @override
  String get irrEstimate => 'Estimer';

  @override
  String get irrResultEtc => 'Évapotranspiration de la culture (ETc)';

  @override
  String get irrResultNet => 'Besoin net';

  @override
  String get irrResultGross => 'Besoin brut';

  @override
  String get irrResultVolume => 'Volume à apporter';

  @override
  String get irrMissingData => 'Données manquantes';

  @override
  String get irrHypotheses => 'Hypothèses de calcul';

  @override
  String get profileInfoTitle => 'Informations';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPhone => 'Téléphone';

  @override
  String get profileLanguage => 'Langue préférée';

  @override
  String get profileSave => 'Enregistrer les modifications';

  @override
  String get profileSaved => 'Profil mis à jour';

  @override
  String get adminTitle => 'Administration';

  @override
  String get adminSubtitle => 'Gérez la plateforme et ses utilisateurs';

  @override
  String get adminSearchHint => 'Rechercher un utilisateur…';

  @override
  String get adminEmpty => 'Aucun utilisateur trouvé';

  @override
  String get adminSuspended => 'Suspendu';

  @override
  String get adminRoleUser => 'Utilisateur';

  @override
  String get adminRoleContributor => 'Contributeur';

  @override
  String get adminRoleExpert => 'Expert / réviseur';

  @override
  String get adminRoleAdmin => 'Administrateur';

  @override
  String adminRolesTitle(Object name) {
    return 'Rôles de $name';
  }

  @override
  String get adminSaveRoles => 'Enregistrer les rôles';

  @override
  String get dashboardToday => 'Aujourd\'hui';

  @override
  String get dashboardLoadError => 'Impossible de charger le tableau de bord.';

  @override
  String get activityAiQuestion => 'Question IA posée';

  @override
  String get activityHealthNote => 'Note santé';

  @override
  String get activityFarmAdded => 'Exploitation ajoutée';

  @override
  String get timeNow => 'à l\'instant';

  @override
  String timeMinutesAgo(int n) {
    return 'il y a $n min';
  }

  @override
  String timeHoursAgo(int n) {
    return 'il y a $n h';
  }

  @override
  String timeDaysAgo(int n) {
    return 'il y a $n j';
  }

  @override
  String get settingsSaved => 'Préférences enregistrées';

  @override
  String get settingsUnitsMetric => 'Métrique';

  @override
  String get settingsUnitsImperial => 'Impérial';

  @override
  String get navHome => 'Accueil';

  @override
  String get chipIa => 'IA';

  @override
  String get closingTitle => 'Ensemble, cultivons un avenir plus serein';

  @override
  String get closingSubtitle =>
      'Une technologie au service de l\'agriculture, de la santé et du savoir africain';

  @override
  String get footerDurable => 'Innovation • Solidarité • Développement Durable';

  @override
  String get orContinueWith => 'ou continuer avec';

  @override
  String kpiMonthlyDelta(int n) {
    return '+$n ce mois';
  }

  @override
  String get viewAll => 'Voir tout';

  @override
  String get viewLess => 'Réduire';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'Aucune notification pour le moment.';

  @override
  String get notificationsLoadError =>
      'Impossible de charger les notifications.';

  @override
  String get notificationsMarkAllRead => 'Tout marquer comme lu';

  @override
  String get agriTitle => 'Mon Agriculture';

  @override
  String get agriTabFarms => 'Exploitations';

  @override
  String get agriTabFinances => 'Finances';

  @override
  String agriRegionShort(String region) {
    return 'Région : $region';
  }

  @override
  String get agriYieldTitle => 'Rendement par hectare';

  @override
  String get agriResultTitle => 'Résultat économique';

  @override
  String get agriYieldUnavailable =>
      'Aucune donnée de rendement pour le moment.';

  @override
  String get agriNoActivities => 'Aucune activité enregistrée.';

  @override
  String get healthTitle => 'Santé & Prévention';

  @override
  String get healthTabDiseases => 'Maladies';

  @override
  String get healthViewDetails => 'Voir les détails';

  @override
  String get healthConsultTitle => 'Conseils de consultation';

  @override
  String get healthTipPrepare => 'Préparez vos symptômes à l\'avance';

  @override
  String get healthTipCarry => 'Ayez votre carnet de santé avec vous';

  @override
  String get healthTipAsk => 'Posez des questions au médecin';

  @override
  String get healthPreventionTips => 'Conseils de prévention';

  @override
  String get healthTipNet => 'Utilisez une moustiquaire imprégnée';

  @override
  String get healthTipStagnant => 'Évitez les eaux stagnantes';

  @override
  String get healthTipPro => 'Consultez un professionnel de santé';

  @override
  String get healthNutritionTips => 'Conseils nutrition';

  @override
  String get healthTipVariety => 'Variez les sources locales de protéines';

  @override
  String get healthTipWater => 'Buvez de l\'eau potable traitée';

  @override
  String get healthTipSeason => 'Consommez des fruits et légumes de saison';

  @override
  String get botTitle => 'Botanique Africaine';

  @override
  String get botBreadcrumbModule => 'Module Botanique';

  @override
  String get botTabPlants => 'Plantes';

  @override
  String get botTabUses => 'Usages';

  @override
  String botLocalName(String names) {
    return 'Nom local : $names';
  }

  @override
  String botUsagesLabel(String usages) {
    return 'Usages : $usages';
  }

  @override
  String get botViewMore => 'Voir plus';

  @override
  String get botPopular => 'Autres plantes populaires';

  @override
  String get aiPageTitle => 'Assistant IA AfriSmart';

  @override
  String get aiSourcesFooter => 'Réponses basées sur des sources fiables';

  @override
  String get profileTabPreferences => 'Préférences';

  @override
  String get profileTabSecurity => 'Sécurité';

  @override
  String get profileUpdate => 'Modifier mon profil';

  @override
  String get editorialTitle => 'Gestion éditoriale';

  @override
  String get editorialSubtitle =>
      'Créer, réviser et publier les fiches Santé et Botanique.';

  @override
  String get editorialHealth => 'Santé';

  @override
  String get editorialBotany => 'Botanique';

  @override
  String get editorialNewDisease => 'Nouvelle fiche santé';

  @override
  String get editorialNewPlant => 'Nouvelle fiche botanique';

  @override
  String get editorialEditRecord => 'Modifier la fiche';

  @override
  String get editorialEmptyHealth => 'Aucune fiche Santé à gérer.';

  @override
  String get editorialEmptyBotany => 'Aucune fiche Botanique à gérer.';

  @override
  String get editorialLoadError =>
      'Impossible de charger les contenus éditoriaux.';

  @override
  String editorialUpdatedAt(String date) {
    return 'Mise à jour le $date';
  }

  @override
  String get editorialNoSourcesAttached =>
      'Aucune source associée : la publication sera refusée.';

  @override
  String get editorialStatusDraft => 'Brouillon';

  @override
  String get editorialStatusReview => 'En révision';

  @override
  String get editorialStatusValidated => 'Validée';

  @override
  String get editorialStatusPublished => 'Publiée';

  @override
  String get editorialStatusSuspended => 'Suspendue';

  @override
  String get editorialStatusArchived => 'Archivée';

  @override
  String get editorialEdit => 'Modifier';

  @override
  String get editorialSubmit => 'Soumettre';

  @override
  String get editorialValidate => 'Valider';

  @override
  String get editorialPublish => 'Publier';

  @override
  String get editorialSuspend => 'Suspendre';

  @override
  String get editorialArchive => 'Archiver';

  @override
  String get editorialConfirmTitle => 'Confirmer l’action';

  @override
  String editorialConfirmAction(String action) {
    return 'Voulez-vous effectuer l’action « $action » ?';
  }

  @override
  String get editorialActionCompleted => 'Workflow éditorial mis à jour.';

  @override
  String get editorialCreate => 'Créer';

  @override
  String get editorialSave => 'Enregistrer les modifications';

  @override
  String get editorialSaved => 'Fiche enregistrée.';

  @override
  String get editorialRequired => 'Ce champ est obligatoire.';

  @override
  String get editorialTooShort => 'La valeur saisie est trop courte.';

  @override
  String get editorialDiseaseTitle => 'Titre de la fiche';

  @override
  String get editorialCategory => 'Catégorie';

  @override
  String get editorialSummary => 'Résumé';

  @override
  String get editorialSymptomsLines => 'Symptômes (une entrée par ligne)';

  @override
  String get editorialWarningSignsLines =>
      'Signes d’alerte (une entrée par ligne)';

  @override
  String get editorialPreventionLines => 'Prévention (une entrée par ligne)';

  @override
  String get editorialNutrition => 'Nutrition (facultatif)';

  @override
  String get editorialScientificName => 'Nom scientifique';

  @override
  String get editorialCommonName => 'Nom courant';

  @override
  String get editorialFamily => 'Famille';

  @override
  String get editorialNameWolof => 'Nom en wolof';

  @override
  String get editorialNamePulaar => 'Nom en pulaar';

  @override
  String get editorialRegion => 'Région';

  @override
  String get editorialDescription => 'Description';

  @override
  String get editorialHabitat => 'Habitat';

  @override
  String get editorialTraditionalUsagesLines =>
      'Usages traditionnels (une entrée par ligne)';

  @override
  String get editorialPrecautionsLines => 'Précautions (une entrée par ligne)';

  @override
  String get editorialSafetyEstablished => 'Sécurité établie';

  @override
  String get editorialSources => 'Sources de la fiche';

  @override
  String get editorialSourcesHint =>
      'Une fiche doit citer au moins une source avant publication.';

  @override
  String get editorialNoSources => 'Aucune source dans le registre.';

  @override
  String get editorialAddSource => 'Ajouter une source';

  @override
  String get editorialChooseReviewDate =>
      'Choisir la prochaine date de révision';

  @override
  String get editorialClearReviewDate => 'Effacer la date de révision';

  @override
  String editorialReviewDate(String date) {
    return 'Prochaine révision : $date';
  }

  @override
  String get editorialBenefits => 'Bénéfices';

  @override
  String get editorialBenefitLabel => 'Bénéfice';

  @override
  String get editorialEvidenceLevel => 'Niveau de preuve';

  @override
  String get editorialEvidenceFood => 'Alimentaire';

  @override
  String get editorialEvidenceTraditional => 'Traditionnelle';

  @override
  String get editorialEvidenceStudies => 'Études scientifiques';

  @override
  String get editorialEvidenceClinical => 'Preuve clinique';

  @override
  String get editorialAddBenefit => 'Ajouter un bénéfice';

  @override
  String get editorialPreparations => 'Préparations';

  @override
  String get editorialPreparationName => 'Nom de la préparation';

  @override
  String get editorialPreparationKind => 'Type de préparation';

  @override
  String get editorialPreparationDrink => 'Boisson';

  @override
  String get editorialPreparationJuice => 'Jus';

  @override
  String get editorialPreparationInfusion => 'Infusion';

  @override
  String get editorialPreparationSyrup => 'Sirop';

  @override
  String get editorialPreparationDish => 'Plat';

  @override
  String get editorialPreparationOther => 'Autre';

  @override
  String get editorialIngredientsLines => 'Ingrédients (une entrée par ligne)';

  @override
  String get editorialStepsLines => 'Étapes (une entrée par ligne)';

  @override
  String get editorialAddPreparation => 'Ajouter une préparation';

  @override
  String get editorialRemove => 'Retirer';

  @override
  String get editorialSourceTitle => 'Titre de la source';

  @override
  String get editorialSourcePublisher => 'Éditeur ou organisme';

  @override
  String get editorialSourceUrl => 'URL (facultatif)';

  @override
  String get editorialSourceKind => 'Type de source';

  @override
  String get editorialInvalidUrl => 'Saisissez une URL HTTP ou HTTPS valide.';

  @override
  String get profileSecurityNote =>
      'Consultez les sessions actives et révoquez les appareils que vous ne reconnaissez pas. Vous pouvez vous déconnecter de cet appareil ci-dessous.';

  @override
  String get profileSessionsTitle => 'Sessions actives';

  @override
  String get profileSessionsEmpty => 'Aucune session active pour le moment.';

  @override
  String get profileSessionsLoadError => 'Impossible de charger les sessions.';

  @override
  String get profileSessionsCurrentUnknown =>
      'Impossible d’identifier la session de cet appareil. Reconnectez-vous pour gérer vos autres sessions.';

  @override
  String get profileSessionThisDevice => 'Cet appareil';

  @override
  String get profileSessionUnknownDevice => 'Appareil non identifié';

  @override
  String profileSessionCreatedAt(String date) {
    return 'Connexion le $date';
  }

  @override
  String profileSessionExpiresAt(String date) {
    return 'Expire le $date';
  }

  @override
  String get profileSessionRevoke => 'Révoquer';

  @override
  String get profileSessionRevokeTitle => 'Révoquer cette session ?';

  @override
  String get profileSessionRevokeBody =>
      'La session sera révoquée et ne pourra plus être renouvelée. Les connexions émises par une ancienne version peuvent rester actives jusqu’à l’expiration de leur jeton.';

  @override
  String get profileSessionRevoked => 'Session révoquée.';

  @override
  String get profileDeleteAccount => 'Supprimer mon compte';

  @override
  String get profileDeleteAccountConfirmTitle =>
      'Programmer la suppression du compte ?';

  @override
  String get profileDeleteAccountConfirmBody =>
      'Votre compte sera bloqué immédiatement. La suppression définitive, y compris vos données et fiches éditoriales, aura lieu après un délai de grâce de 7 jours. Vous pourrez annuler avec le code de récupération.';

  @override
  String profileDeleteAccountScheduled(String date) {
    return 'La suppression est programmée pour le $date. Votre compte est bloqué. Vous pouvez annuler la demande pendant 7 jours avec le code ci-dessous.';
  }

  @override
  String profileDeleteAccountToken(String token) {
    return 'Code d’annulation : $token';
  }

  @override
  String get profileDeleteAccountTokenLabel => 'Code d’annulation';

  @override
  String get profileDeleteAccountEmailSent =>
      'Une copie du code a été envoyée à votre adresse email vérifiée.';

  @override
  String get profileDeleteAccountEmailNotSent =>
      'Aucun email vérifié n’est associé à ce compte. Conservez ce code dans un endroit sûr.';

  @override
  String get profileCancelDeletion => 'Annuler une suppression';

  @override
  String get profileCancelDeletionTitle => 'Annuler la suppression du compte';

  @override
  String get profileCancelDeletionInstructions =>
      'Saisissez le code d’annulation reçu par email ou enregistré sur cet appareil.';

  @override
  String get profileCancelDeletionSuccess =>
      'La demande de suppression a été annulée. Vous pouvez vous connecter.';

  @override
  String get profileDeleteAccountError =>
      'Impossible de programmer la suppression du compte.';

  @override
  String get profileCancelDeletionError =>
      'Impossible d’annuler la suppression. Vérifiez le code et son délai de validité.';

  @override
  String get adminNewUser => 'Nouvel utilisateur';

  @override
  String get adminColUser => 'Utilisateur';

  @override
  String get adminColRole => 'Rôle';

  @override
  String get adminColStatus => 'Statut';

  @override
  String get adminColActions => 'Actions';

  @override
  String get adminActive => 'Actif';

  @override
  String adminPerPage(int n) {
    return 'Afficher $n par page';
  }

  @override
  String adminPageN(int n) {
    return 'Page $n';
  }

  @override
  String get adminRegisterHint =>
      'Les nouveaux comptes se créent depuis la page d\'inscription publique.';

  @override
  String get noResults => 'Aucun résultat';

  @override
  String get agriChooseFarm => 'Choisir une exploitation';

  @override
  String get adminTabUsers => 'Utilisateurs';

  @override
  String get adminTabContents => 'Contenus';

  @override
  String get adminTabStats => 'Statistiques';

  @override
  String agriYieldDelta(int pct) {
    return '+$pct %';
  }

  @override
  String agriFinanceDelta(String amount) {
    return '+ $amount';
  }
}
