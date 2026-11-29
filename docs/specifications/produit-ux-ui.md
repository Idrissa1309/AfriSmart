# AfriSmart — Synthèse produit & UX/UI

Document 1/7 de la conception AfriSmart. Il croise le **Cahier des charges v2.0** et les **maquettes validées** (10 écrans) pour fixer la vision produit, le design system et le détail des écrans. Il ne fixe que la cible fonctionnelle ; l'architecture technique est traitée dans les documents 2 à 6.

---

## 1. Vision produit

**AfriSmart** est une plateforme numérique adaptée aux réalités africaines, en priorité au Sénégal. Elle rassemble :

1. **AfriSmart Agriculture** — gestion d'une exploitation : exploitations, parcelles, campagnes, cultures, activités, intrants/stocks, finances, récoltes et estimations d'irrigation indicatives.
2. **AfriSmart Santé** — bibliothèque d'informations de santé, prévention et nutrition **sourcées et validées**, avec suivi personnel facultatif.
3. **AfriSmart Botanique** — découverte des plantes africaines : noms scientifiques et locaux vérifiés, usages alimentaires/cosmétiques/traditionnels distingués des niveaux de preuve, préparations encadrées, précautions et identification photo **indicative**.
4. **Assistant IA centralisé** — assistants conversationnels spécialisés et encadrés, adossés à des corpus cloisonnés avec citations.

**Constantes produit :**
- Devise par défaut **XOF / FCFA** ; formats de dates, unités et devise configurables (Profil > Préférences).
- Langues : français au lancement ; wolof/pulaar visés en extension (voir plan de phases).
- Aucune règle métier sensible côté client : les indicateurs (dépenses, recettes, résultat brut, coût/ha, rendement) et les estimations d'irrigation sont **calculés côté backend**.
- Sans IoT : saisie manuelle des activités, observations, stocks et irrigations ; météo externe vérifiée ou saisie.
- Cloisonnement strict Agriculture / Santé pour les données privées ; traçabilité éditoriale systématique pour les contenus publiés.
- L'IA n'invente jamais de chiffres, de sources, d'espèces ou de recommandations ; elle s'abstient si les preuves sont insuffisantes.

**Définition de réussite (issue du cahier des charges) :** l'utilisateur peut gérer son activité agricole, consulter des contenus de santé et de botanique fiables, et utiliser une expérience cohérente sur Web et mobile. La sécurité, l'exactitude des calculs et la traçabilité priment sur le volume de fonctionnalités.

---

## 2. Rôles et droits fonctionnels

| Profil | Besoins et droits |
|---|---|
| **Visiteur** | Découvrir AfriSmart (landing publique), consulter les pages publiques, créer un compte. |
| **Utilisateur inscrit** | Gérer compte, préférences, notifications et conversations IA. |
| **Agriculteur** (rôle Utilisateur + module actif) | Créer et gérer exploitations, parcelles, cultures, activités, finances, stocks, irrigations. |
| **Utilisateur Santé** | Consulter les ressources Santé et Botanique ; suivi personnel facultatif (consentement explicite). |
| **Contributeur / expert** | Proposer, vérifier ou réviser des contenus selon ses habilitations (Santé, Botanique, corpus technique agricole). |
| **Administrateur** | Gérer comptes, rôles, contenus, sources, signalements, statistiques et paramètres ; accès au back-office. |

Un utilisateur peut cumuler des rôles ; les droits sont vérifiés **à chaque requête côté backend** (le client ne fait que masquer les entrées non autorisées).

---

## 3. Design system

Dérivé directement des maquettes. Les valeurs hex sont des références extraites des maquettes, à figer dans `lib/app/theme/tokens.dart` (Flutter) et à exporter vers Figma/styleguide.

### 3.1 Palette

| Token | Valeur indicative | Usage observé dans les maquettes |
|---|---|---|
| `brand.primary` | `#1E8A4C` (vert émeraude) | Boutons d'action (« Se connecter », « Commencer maintenant », « + Nouvelle exploitation »), onglet actif. |
| `brand.primaryDark` | `#0E362A` (vert forêt sombre) | Barre latérale de navigation (desktop/tablette), CTA fermes (« Voir plus »). |
| `brand.primarySoft` | `#E8F4EC` | Pastilles de statut « Actif », fonds d'icônes, cartes KPI vertes. |
| `brand.onPrimary` / `onDark` | `#FFFFFF` | Texte sur boutons et sidebar sombre. |
| `accent.health` (corail doux) | `#E05B5B` + fond `#FCEAEA` | Icônes santé (coeur), carte KPI « Mes consultations ». |
| `accent.botany` (violet doux) | `#8B5FBF` + fond `#F3E9FA` | Carte KPI « Mes plantes », icônes botanique. |
| `accent.ai` (bleu doux) | `#3E7BC0` + fond `#E9F1FA` | Carte KPI « Mes questions IA », bulles d'information. |
| `accent.warning` (doré/ambre) | `#E9A13B` + fond `#FDF3E3` | Résultat économique (pièces), conseils/alertes, avertissements botaniques. |
| `surface.default` | `#FFFFFF` | Cartes et formulaires. |
| `surface.page` | `#F6F9F7` (gris-vert très clair) / `#EDF3F8` (variante bleutée Santé) | Fond des zones de contenu. |
| `text.primary` | `#12281C` (presque noir verdâtre) | Titres. |
| `text.secondary` | `#4A5A52` | Libellés, sous-titres. |
| `landing.band` | `#FBE7CF` (bande pêche) | Bandeau « Conçu au Sénégal — Pour une Afrique plus connectée ». |
| `feedback.success` / `error` / `danger` | `#1E8A4C` / `#C62828` | Suppression (corbeille rouge), erreurs, urgence. |

Principes : le vert domine (agriculture, croissance, confiance) ; les accents corail/violet/bleu/ambre ne servent qu'à différencier les modules et hiérarchiser les cartes ; jamais plus de deux accents simultanément visibles dans une même zone.

### 3.2 Typographie

- Police : **Inter** (Web et mobile, weights 400/500/600/700/800). Fallback système si la police ne charge pas (mode hors ligne).
- Titres de page : 28–32 px, bold 700–800 (ex. « Mon Agriculture », « Santé & Prévention »).
- Sous-titre de page : 14–16 px, regular, `text.secondary` (ex. « Suivez et gérez vos activités agricoles »).
- Titres de carte : 18–20 px, bold 700.
- Corps / champs : 14–16 px.
- Chiffres KPI : 32–40 px, bold 800 (ex. « 1 250 000 FCFA »).
- Contrastes cibles : minimum WCAG AA (4.5:1) pour le texte ; la sidebar sombre utilise du blanc pur.

### 3.3 Formes, ombres, espacements

- Rayons : cartes `16–24 px` ; boutons `pill` (rayon plein, observé sur tous les CTA) ; champs `12 px` ; chips `pill`.
- Ombres : très douces (`0 8 24 rgba(0,0,0,0.06)`), les cartes se détachent surtout par le contraste de fond.
- Grille : marge de page `24–32 px` ; gouttières `16–24 px` ; cartes KPI en grille 4 colonnes desktop, 2 colonnes tablette, 1–2 colonnes mobile.
- Iconographie : pictogrammes ronds pastel (vert/corail/violet/bleu) pour les KPI ; icônes outline blanches sur la sidebar ; illustrations botaniques/médicales dans les fiches.

### 3.4 Composants de base

Composants mutualisés dans `lib/shared/widgets/` :

| Composant | Spécification |
|---|---|
| `AfButton` | Variantes : `primary` (vert plein), `dark` (vert forêt), `outline` (« En savoir plus »), `danger` (corbeille administration) ; état `loading` (spinner) et `disabled`. |
| `AfTextField` | Label explicite au-dessus du champ, icône d'apport (email, cadenas, utilisateur), œil d'affichage du mot de passe, texte d'erreur sous le champ, focus ring vert. |
| `AfCard` | Carte blanche, rayon 20, ombre douce, padding 20–24. |
| `AfKpiCard` | Fond pastel coloré, icône ronde, libellé, valeur, variation « +N ce mois » (vert si positif). |
| `AfTabs` | Onglets soulignés, actif vert avec trait 3 px (Exploitations/Campagnes/Activités/Finances ; Maladies/Prévention/Nutrition ; Plantes/Usages/Préparations/Précautions). |
| `AfChip` | Statuts (« Actif », rôle utilisateur), filtres (catégories, région), sources (chip vert clair avec icône livre « Sources : … »). |
| `AfDataTable` | Tableau administration (Utilisateur, Rôle, Statut, Actions) avec pagination « Afficher N par page » et « X de Y pages ». |
| `AfTimeline` | Activité récente du dashboard : pastille d'icône par type d'événement + libellé + « Il y a Xh ». |
| `AfSearchBar` | Recherche globale (top bar) et recherche contextuelle (plantes, utilisateurs). |
| `AfChart` | Enveloppe `fl_chart` : barres (rendement par année), courbes, donuts ; tooltip avec unités ; « pas de données » si vide. |
| `AfBadgeStatus` | Statuts éditoriaux : Brouillon (gris), En révision (ambre), Validé (vert), Publié (vert plein), Suspendu (corail), Archivé (gris foncé). |
| `AfEmptyState`, `AfErrorState`, `AfLoading` | États standard obligatoires pour chaque liste et page de détail (voir §8). |
| `AfConfirmDialog` | Confirmation avant toute suppression ou action irréversible. |

---

## 4. Shell applicatif et responsive

### 4.1 Navigation (grand écran — Web et tablette)

Conforme aux maquettes dashboard :

- **Barre latérale gauche persistante** (vert forêt sombre `#0E362A`, pleine hauteur) :
  - Logo AfriSmart (feuille verte + wordmark blanc) ;
  - Entrées de modules : Tableau de bord, Agriculture, Santé, Botanique, Assistant IA ;
  - Administration (visible uniquement pour ce rôle) ;
  - Séparateur ;
  - Profil, Paramètres, Déconnexion ;
  - Bandeau décoratif en pied de sidebar : « Ensemble, cultivons un avenir plus serein » avec carte d'Afrique.
  - État actif : pilule vert `#1E8A4C` avec icône pleine.
- **Barre supérieure** : recherche globale « Rechercher sur AfriSmart… », cloche de notifications (compteur), avatar + prénom (« Bonjour Moussa ! »), sélecteur de date sur le dashboard.
- **Zone de contenu** : titre de page + sous-titre, onglets, grilles de cartes et tableaux multi-colonnes.

### 4.2 Navigation (mobile — Android / iOS)

- **BottomNavigationBar** compacte accessible au pouce : Accueil (dashboard), Agriculture, Santé, Botanique, Assistant IA. Profil/Paramètres/Notifications/Déconnexion accessibles via l'avatar (sheet ou drawer).
- Cartes empilées sur une colonne ; les KPI passent en grille 2 colonnes ; les tableaux deviennent des listes de cartes avec actions secondaires.
- **Formulaires multi-étapes** avec indicateur d'étapes, sauvegarde de brouillon lorsque possible, validation par étape, boutons bas d'écran (zone du pouce).
- Confirmations avant suppression ; gestion explicite du clavier (scroll sous le champ actif).

### 4.3 Points de rupture (LayoutBuilder)

| Breakpoint | Largeur | Disposition |
|---|---|---|
| Compact | < 600 px | Navigation basse, 1 colonne, formulaires en étapes. |
| Moyen | 600–1024 px | Sidebar rétrécie (icônes) ou drawer, grilles 2 colonnes. |
| Étendu | > 1024 px | Sidebar complète, grilles 3–4 colonnes, tableaux. |

Les composants métier sont séparés de la disposition : les écrans choisissent le layout selon le breakpoint, les widgets métier restent inchangés.

---

## 5. Écrans détaillés

Chaque écran est décrit avec : objectif, composants, champs/règles, états. Les maquettes de référence sont citées entre parenthèses.

### 5.1 Landing publique (maquette « home page »)

**Objectif :** présenter AfriSmart aux visiteurs, router vers connexion/inscription.

- Header : logo, navigation (Accueil, Agriculture, Santé, Botanique, Assistant IA), bouton « Se connecter » (les entrées de modules renvoient vers la présentation du module ou l'invitation à se connecter).
- Hero : titre « AfriSmart — Une plateforme intelligente au service de l'agriculture, de la santé et du savoir africain », sous-titre « Des solutions fiables et accessibles pour mieux décider, mieux produire et mieux vivre », CTA « Commencer maintenant » (inscription) et « En savoir plus » (ancrage), photo d'ambiance (agricultrice avec smartphone).
- Trois cartes piliers : Agriculture (« Gérez vos exploitations et suivez vos récoltes »), Santé (« Accédez à des informations fiables et préventives »), Botanique (« Découvrez nos plantes et leurs usages ») — chaque carte mène à la section publique correspondante.
- Bandeau territorial : drapeau du Sénégal + « Conçu au Sénégal • Pour une Afrique plus connectée ».
- Décor : feuilles en aquarelle, motifs africains (coin inférieur droit).

**Règles :** aucune donnée personnelle sur cette page. SEO : Flutter Web sert l'application interactive ; si le référencement devient critique, un site éditorial statique complémentaire partageant le backend et l'identité visuelle sera envisagé (décision reportée, voir plan de phases).

### 5.2 Inscription (maquette « sign up »)

**Objectif :** créer un compte en quelques champs, avec consentement.

- Champs : Nom complet ; Email ou téléphone ; Mot de passe (œil d'affichage) ; Confirmer le mot de passe.
- CTA « S'inscrire » ; séparateur « ou continuer avec » ; boutons Google / Facebook (affichés seulement si les fournisseurs OAuth sont activés — décision à confirmer, désactivés par défaut au MVP).
- Lien « Déjà un compte ? Se connecter ».
- Après validation : acceptation des conditions d'utilisation et de la politique de confidentialité (case à cocher obligatoire — blocage si non acceptée), puis écran de choix de langue et de préférences de base (devise XOF par défaut, modules d'intérêt).
- Validation côté client : correspondance des mots de passe, robustesse minimale ; **validation et hashage toujours côté backend**.

### 5.3 Connexion (maquette « sign-in »)

- Champs : Email ou téléphone ; Mot de passe (œil) ; « Se souvenir de moi » (durée de session prolongée) ; « Mot de passe oublié ? » (parcours email/téléphone de réinitialisation).
- CTA « Se connecter » ; Google/Facebook conditionnels ; lien vers inscription.
- États : erreur d'identifiants (message générique sans révéler si l'email existe), compte suspendu, limite de tentatives (anti brute force côté backend).
- Décor mobile : feuilles aquarelle + paysage de savane stylisé (baobabs).

### 5.4 Tableau de bord (maquette « dashboard »)

**Objectif :** vue personnalisée selon rôle et modules suivis.

- En-tête d'accueil : « Bonjour {prénom} ! » + « Voici un aperçu de votre activité » ; date du jour (carte « Aujourd'hui »).
- **Cartes KPI** (selon modules activés, sinon vides avec CTA d'activation) :
  - Mes exploitations (nombre + « +N ce mois ») ;
  - Mes consultations / contenus santé consultés ou mesures suivies (facultatif, vide par défaut) ;
  - Mes plantes (plantes consultées ou identifications enregistrées) ;
  - Mes questions IA (conversations du mois).
- **Activité récente** : timeline des derniers événements (culture ajoutée, consultation santé, question IA) avec horodatage relatif, lien « Voir tout ».
- **Conseil du jour** : carte image + texte court. Source éditoriale validée (statut publié), jamais générée à la volée sans source ; l'IA peut rédiger des propositions en brouillon soumises à validation.
- **Raccourcis modules** et notifications récentes (deuxième ligne du dashboard selon la place).

**Règles :** les compteurs et variations mensuelles sont calculés par le backend (`GET /api/v1/dashboard/summary`). Variations calculées sur un périmètre explicite (calendrier du mois précédent).

### 5.5 Module Agriculture (maquette « agriculture dashboard » + écrans secondaires)

**Onglets principaux :** Exploitations · Campagnes · Activités · Finances. Entrées secondaires accessibles depuis ces onglets : Parcelles (détail exploitation), Cultures/Plantations (détail campagne), Stocks, Irrigation, Analyses.

**5.5.1 Onglet Exploitations**
- Liste de cartes exploitation : photo (optionnelle), nom (« Exploitation Khar »), Région (« Thiès »), superficie (« 2.5 ha »), bouton localisation (si coordonnées).
- CTA « + Nouvelle exploitation ».
- Formulaire de création/édition : nom, responsable, région, département, commune, village, superficie (ha), description, coordonnées facultatives (saisie manuelle ou géolocalisation consentie).
- Détail exploitation : onglets Parcelles · Campagnes · Finances · Historique ; carte si coordonnées présentes.
- Parcelles : superficie, type de sol, localisation, source d'eau, méthode d'irrigation, historique cultural ; **vérification d'unités et alerte d'incohérence de superficie** (ex. somme des parcelles > superficie totale) côté backend.

**5.5.2 Onglet Campagnes**
- Liste des campagnes (nom, culture principale, période, statut) avec parcelles associées.
- Création de campagne : nom, dates de début/fin, parcelles concernées.
- Plantations par campagne : culture, variété, semences, dates, quantité, coûts, densité, stade de croissance ; observations et photos ; historique cultural conservé par parcelle.

**5.5.3 Onglet Activités**
- Liste filtrable (type, parcelle, période) ; types : semis, repiquage, irrigation, fertilisation, amendement, désherbage, traitement, entretien, récolte, transport, opérations personnalisées.
- Formulaire d'activité : date, parcelle/culture, type, description, quantité ou durée, coût, main-d'œuvre, pièces jointes facultatives.
- Brouillon sauvegardé sur interruption (mobile) ; pièces jointes validées (type MIME, taille) côté backend.

**5.5.4 Onglet Finances**
- Graphiques `fl_chart` : rendement par hectare par année (barres, ex. 2.8 t/ha +12 %), résultat économique (« 1 250 000 FCFA », variation « +85k »), dépenses/recettes par catégorie, coût par hectare.
- Dépenses catégorisées : semences, engrais, traitements, main-d'œuvre, eau, matériel, transport, location, autres.
- Recettes : quantités vendues, prix unitaire, dates, campagne liée.
- Récoltes : **destination explicite** — vendue, stockée, autoconsommée, perdue, donnée (chips de statut sur chaque ligne de récolte).
- Stocks d'intrants : entrées, sorties, pertes, ajustements, seuils d'alerte ; corrections tracées (journal).
- **Indicateurs (calculés backend, jamais côté client ni par l'IA)** : Dépenses (somme validée du périmètre), Recettes (somme validée), Résultat brut (recettes − dépenses, coûts inclus précisés), Coût par hectare (dépenses ÷ surface si connue), Rendement (production ÷ surface, unités compatibles).

**5.5.5 Irrigation (entrée secondaire)**
- Journal des irrigations : date, parcelle, culture, durée, système, volume estimé ou mesuré, coût, observations.
- Estimation **indicative** : ETc = Kc × ET0 avec pluie efficace, stade de culture, surface, sol, efficacité du système. L'écran d'estimation **affiche systématiquement** : hypothèses, unités, source météo utilisée, données manquantes, et la mention « estimation indicative — pas une mesure d'humidité du sol ».

**5.5.6 Analyses (entrée secondaire)**
- Rapport par campagne : indicateurs, comparaison entre campagnes, écarts de dépenses (explications par l'assistant IA agricole avec sources, scénarios de rentabilité avec hypothèses explicites).

**États :** exploitation vide → CTA de création ; campagne sans plantation → guide ; données insuffisantes pour un indicateur → « données insuffisantes » avec explication, pas de zéro trompeur.

### 5.6 Module Santé (maquette « health dashboard »)

**Onglets :** Maladies · Prévention · Nutrition. Filtres thématiques : catégories cliniques (respiratoire, cardiovasculaire, métabolique, digestive, infectieuse, dermatologique, chronique).

- **Onglet Maladies :**
  - Carte mise en avant (ex. « Paludisme — Maladie transmise par un moustique infecté » avec illustration) + CTA « Voir les détails ».
  - Fiche maladie structurée : définition, facteurs de risque, symptômes, complications, signes d'alerte/urgence (encart corail), prévention, informations générales sur les traitements reconnus ; **sources, auteur/réviseur, date de publication, date de révision** en pied de fiche.
  - **Conseils de consultation** (encart) : préparer ses symptômes à l'avance, carnet de santé, poser des questions au médecin.
  - **Urgences & Contacts** (encart permanent) : SAMU Sénégal : 15 15 ; Allo Santé : 111 ; pharmacies de garde ; centres de santé les plus proches. Contenu paramétrable par l'administration.
    > Numéro SAMU vérifié auprès de la source officielle (samu.sn — « via la ligne 1515 ») lors de l'audit A-02 (2026-11-29).
- **Onglet Prévention :** fiches d'habitudes de vie (sommeil, activité physique, hydratation, hygiène, prévention des infections) avec listes à coches (ex. moustiquaire imprégnée, éviter les eaux stagnantes, consulter un professionnel).
- **Onglet Nutrition :** fiches alimentaires et recettes générales à base d'ingrédients locaux ; conseils généraux, **sans régime thérapeutique personnalisé**.
- **Suivi personnel facultatif :** vide par défaut ; activation par consentement explicite ; notes et mesures protégées ; export et suppression disponibles dans Profil.

**Règles :** aucune fiche publiée sans source validée et révision professionnelle ; un avertissement « information générale — ne remplace pas un avis médical » figure sur chaque fiche ; les logs et notifications ne contiennent jamais de détail médical.

### 5.7 Module Botanique (maquette « plant search »)

**Onglets :** Plantes · Usages · Préparations · Précautions. Filtres : catégories, région.

- **Recherche de plantes :** champ dédié (« Rechercher parmi nos plantes… ») + filtres (catégorie, région).
- **Carte plante détaillée** (ex. « Neem (Margousier) — Nom local : Nim (Wolof : Nim, Pulaar : Nim) — Usages : médical, insecticide naturel ») avec points d'usages et CTA « Voir plus ».
- **Plantes populaires :** grille de cartes (Baobab, Hibiscus/Bissap, Moringa, Thym…) avec description courte et « Voir plus ».
- **Fiche botanique complète :** nom scientifique, famille, noms français et langues locales validées ; description morphologique, habitat, répartition, espèces ressemblantes ; parties étudiées/utilisées ; images de référence et sources botaniques.
- **Bienfaits et preuves — présentation obligatoire en 4 niveaux distincts :**

| Type | Présentation |
|---|---|
| Alimentaire | Utilisation comme aliment/ingrédient, sans promesse médicale. |
| Traditionnelle | Usage rapporté avec contexte et source ; efficacité non présumée. |
| Études scientifiques | Résultats identifiables, type d'étude, qualité, limites. |
| Preuve clinique | Niveau de preuve évalué selon la méthode éditoriale. |

- **Préparations alimentaires :** boissons, jus, infusions culinaires, sirops, plats. Fiche : ingrédients, quantités, matériel, étapes, durée, conservation, allergènes, hygiène. Une recette n'est jamais présentée comme traitement.
- **Préparations cosmétiques** (phase avancée) : uniquement si formules suffisamment documentées ; proportions, procédure, hygiène, conditionnement, conservation, avertissements ; risques évalués (irritation, allergie, photosensibilisation, contamination, instabilité).
- **Précautions :** allergies, toxicités, contre-indications, interactions connues, populations vulnérables quand les données existent ; sinon mention explicite **« sécurité non établie »**.
- **Identification photo (indicative) :** caméra ou galerie ; conseils de prises de vues multiples nettes (feuilles, fleurs, fruits, tige/écorce) ; résultats = plusieurs espèces candidates avec noms scientifiques et locaux vérifiés, **score de confiance**, éléments observés, limites ; en cas de confusion toxique possible → demande de vérification experte ; **bannière permanente : jamais consommer sur la seule base d'une identification IA**.
- **Statuts éditoriaux :** brouillon → en révision → validé → publié → suspendu → archivé.

### 5.8 Assistant IA centralisé (maquette « chatbot »)

- En-tête : « Assistant IA AfriSmart — Vos questions, nos réponses fiables ».
- **Interface conversationnelle :** bulles utilisateur (vert, à droite) et assistant (blanc, à gauche, avatar robot) ; champ « Posez votre question… » avec bouton d'envoi.
- **Sélecteur/contrôle du domaine** : Agriculture, Santé, Botanique, Général — détection d'intention automatique + affichage du domaine détecté, l'utilisateur peut forcer le domaine.
- **Réponses :** structurées (listes à puces), avec **chip de sources vert clair** (« Sources : Guide Agricole Sénégal (2024) ») cliquable vers les documents ; distinction explicite entre fait, hypothèse, conseil général et usage traditionnel ; demandes d'information manquante formulées par l'assistant.
- **Garde-fous visibles :** bandeau bas « Réponses basées sur des sources fiables » ; en santé, orientation immédiate vers urgences (15 15 / 111) en cas de signes graves ; abstention affichée explicitement si références insuffisantes ; l'utilisateur est informé qu'il échange avec une IA et des limites des réponses.
- Historique des conversations accessible ; données privées jamais exposées à un autre utilisateur ni à un autre domaine.

### 5.9 Profil, Paramètres & Notifications (maquette « profil »)

- **Page Profil (3 onglets) :**
  - *Informations* : carte gauche (avatar, nom, email, chip de rôle, « Modifier la photo ») ; formulaire droit : Nom complet, Email, Téléphone, Langue préférée ; CTA « Modifier mon profil ».
  - *Préférences* : langue, devise (XOF par défaut), unités, formats de dates, modules suivis, préférences de notification.
  - *Sécurité* : changement de mot de passe, sessions actives (liste + révocation), export des données personnelles, suppression du compte.
- **Notifications :** centre de notifications (cloche) : liste filtrable, marquage lu/non lu ; préférences par type (rappels agricoles, contenus publiés, alertes de stock — jamais de détail médical dans le texte de notification).
- **RGPD/loi 2008-12 & CDP :** consentements horodatés, export téléchargeable, suppression avec délais réglementaires.

### 5.10 Back-office Administration (maquette « administration »)

**Onglets :** Utilisateurs · Contenus · Statistiques · Paramètres. Accès selon rôle uniquement.

- **Utilisateurs :** tableau (Utilisateur — avatar/nom/email, Rôle, Statut, Actions) ; CTA « + Nouvel utilisateur » ; recherche ; pagination (« Afficher 10 par page », « 1 de 3 pages ») ; actions : modifier rôle/statut, suspendre, supprimer (confirmation obligatoire).
- **Contenus :** file d'attente éditoriale (brouillons à réviser, contenus à valider) ; gestion des sources (registre des sources et licences) ; workflow de statuts (brouillon, en révision, validé, publié, suspendu, archivé) avec réviseur et dates horodatés ; signalements.
- **Statistiques :** usage par module, utilisateurs actifs, questions IA par domaine, coûts IA agrégés.
- **Paramètres :** contacts d'urgence, catégories de dépenses, unités, langues activées, limites d'utilisation IA.

---

## 6. Parcours clés

1. **Première utilisation :** landing → inscription → acceptation des conditions → choix langue/préférences → dashboard → activation des modules utiles → création d'une exploitation et de ses premières parcelles → consultation Santé/Botanique → première conversation IA avec contrôle du domaine.
2. **Cycle agricole :** créer exploitation → parcelles → campagne → plantations → enregistrer activités au fil de l'eau → saisir dépenses/recettes → enregistrer récolte avec destination → consulter indicateurs et analyses.
3. **Consultation santé :** recherche/filtre → fiche maladie → lecture des signes d'alerte → contacts d'urgence si besoin → (facultatif) activation du suivi personnel par consentement.
4. **Identification botanique :** onglet Préparations/Identification → photo caméra ou galerie (plusieurs vues) → candidatures avec confiance et limites → ouverture de la fiche botanique → précautions affichées avant toute préparation.
5. **Assistant IA :** sélection du domaine → question → réponse sourcée avec distinctions fait/hypothèse → suivi des sources → abstention ou orientation d'urgence le cas échéant.
6. **Validation éditoriale (Contributeur/Admin) :** proposition de contenu → révision par un expert qualifié → validation → publication ; retrait rapide possible depuis l'administration.

---

## 7. Accessibilité, i18n et internationalisation

- Contrastes AA minimum ; focus visible et navigation clavier complète sur Web ; labels explicites et lecteurs d'écran (Semantics Flutter).
- Textes externalisés via `l10n` (ARB) : `fr` au lancement ; `wo` (wolof) et `ff` (pulaar) en extension, avec validation humaine des traductions avant activation.
- Dates, nombres et devise formatés selon la locale ; XOF affiché « FCFA » avec séparateurs d'espaces (ex. 1 250 000 FCFA).
- Unités : hectares (ha), tonnes (t), kilogrammes (kg), litres (L), mm pour pluie/ET0 — conversions uniquement si définies côté backend.
- Images : textes alternatifs ; illustrations décoratives marquées comme telles.

---

## 8. États UI standard (obligatoires sur chaque liste/fiche/formulaire)

| État | Rendu |
|---|---|
| Chargement | Skeletons ou spinners ciblés, jamais de blocage global. |
| Vide | Illustration légère + message explicite + CTA d'action (« Créer votre première exploitation »). |
| Erreur réseau | Bannière « Connexion indisponible » + bouton « Réessayer » ; les brouillons en cours sont conservés localement. |
| Succès | SnackBar vert avec action contextuelle (ex. « Voir »). |
| Reprise après interruption | Les formulaires multi-étapes mobiles restaurés à la dernière étape complétée. |
| Hors ligne (mobile) | Bandeau persistant « Mode hors ligne — certaines fonctions sont indisponibles » ; consultation du cache limité et sécurisé. |

---

## 9. Matrice de capacités par plateforme

| Fonction | Web | Android / iOS |
|---|---|---|
| Gestion des données | Oui | Oui |
| Caméra / galerie | Selon navigateur et permissions | Via capacités natives |
| Géolocalisation | Selon navigateur et consentement | Via permissions système |
| Notifications | Selon navigateur et plateforme | Push/locales selon configuration |
| Stockage local | Cache web limité et sécurisé | Stockage local sécurisé adapté |
| Partage / export | Téléchargement et partage navigateur | Partage natif et fichiers selon OS |

Chaque plugin est vérifié pour sa compatibilité Web/Android/iOS avant adoption ; comportements de repli prévus sur chaque plateforme ; tests sur navigateurs réels et appareils physiques.
