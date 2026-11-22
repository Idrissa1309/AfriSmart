# PROMPT DE CONCEPTION COMPLÈTE — AFRISMART (WEB, ANDROID & iOS)

## 1. Rôle et objectif
Tu agis en tant qu'**Architecte Logiciel Senior, Lead Product Designer (UI/UX) et Expert Produit** spécialisé dans les applications multiplateformes à fort impact réel en Afrique (priorité Sénégal)[cite: 4].
Ta mission est de concevoir de manière exhaustive et cohérente l'application **AfriSmart** (Web, Android et iOS) en croisant :
1. Les exigences fonctionnelles, métier, de sécurité et d'architecture du **Cahier des charges AfriSmart v2.0**[cite: 3, 4].
2. Les orientations visuelles, la structure d'écrans et l'ergonomie présentées dans la **maquette jointe**[cite: 1].

---

## 2. Vision, contexte et principes fondamentaux
- **Nom du produit :** AfriSmart — Plateforme intelligente au service de l'agriculture, de la santé et du savoir africain (ancrage local fort au Sénégal, devise par défaut **XOF / FCFA**, langues locales et français)[cite: 1, 4, 9].
- **Architecture cible :** Base de code multiplateforme **Flutter + Dart** (Web, Android, iOS) connectée à un backend indépendant en **Python + FastAPI** avec **PostgreSQL** (+ **PostGIS** et **pgvector** selon besoins), conteneurisé via **Docker**[cite: 3, 10].
- **Règles absolues de conception :**
  - **Aucune règle métier sensible côté client :** Les calculs financiers, rendements, coûts/ha, résultats bruts et estimations d'irrigation sont déterministes et calculés côté backend / bibliothèque métier testée (jamais inventés ni approximés par l'IA)[cite: 4, 6].
  - **Pas d'IoT dans le périmètre initial :** Saisie manuelle des activités, observations, stocks et irrigations ; possibilité d'intégrer des données météo externes vérifiées (ex. ANACIM ou API tierce) ou manuelles[cite: 3, 5, 12].
  - **Sécurité, garde-fous et conformité :** Cloisonnement strict des domaines **Agriculture** et **Santé** (notamment les données personnelles/santé), traçabilité éditoriale (sources, dates, statut de validation, réviseur), abstention de l'IA en cas de manque de preuves, aucun diagnostic/prescription médicale, et aucune validation automatique de consommation botanique par photo[cite: 4, 7, 8, 12].
  - **Approche progressive (MVP d'abord) :** Concevoir l'architecture complète tout en distinguant clairement les priorités MVP (socle, authentification, Agriculture de base, Santé éditoriale, Botanique structurée, IA encadrée) des évolutions ultérieures (identification photo poussée, météo/irrigation avancée, voix/langues locales, hors-ligne avancé)[cite: 4, 13].

---

## 3. Direction artistique, design system et adaptation multiplateforme
En t'appuyant sur la maquette jointe et les exigences UX du cahier des charges[cite: 1, 9] :
- **Identité visuelle :** Palette fraîche, naturelle et fiable dominée par le **vert émeraude / forêt** (agriculture, croissance, botanique), des accents **blanc pur**, **gris neutres doux** pour les cartes et surfaces, et des touches d'accentuation ciblées (ex. corail/rouge doux pour la santé, doré/ambre pour les conseils ou alertes)[cite: 1].
- **Responsive design :**
  - **Grand écran / Web & Tablette :** Navigation latérale gauche persistante (avec logo AfriSmart, entrées de modules, Profil, Paramètres, Déconnexion), barre supérieure de recherche/notifications, et mises en page multi-colonnes / tableaux[cite: 1, 5, 9].
  - **Mobile (Android / iOS) :** Navigation compacte et ergonomique accessible au pouce, cartes empilées, formulaires multi-étapes avec sauvegarde de brouillon, confirmations avant suppression et gestion explicite des états (chargement, vide, erreur réseau, succès, reprise après interruption)[cite: 5, 9].
- **Accessibilité & performance :** Contrastes lisibles, labels explicites, support clavier/lecteurs d'écran, pagination, chargement différé et optimisation des images[cite: 9].

---

## 4. Périmètre des écrans et parcours utilisateurs (aligné sur la maquette & le cahier des charges)
Détaille l'UX, les composants, les champs/données et les règles de gestion pour chacun des espaces suivants :

1. **Page d'accueil publique (Landing)** : Présentation d'AfriSmart, accès rapide aux piliers (*Agriculture*, *Santé*, *Botanique*, *Assistant IA*), connexion/inscription et ancrage territorial (*Conçu au Sénégal...*)[cite: 1, 4].
2. **Inscription & Connexion** : Création de compte (nom complet, email ou téléphone, mot de passe, confirmation, acceptation des conditions), connexion, mot de passe oublié, options sociales/rapides si activées, et choix initial de langue/préférences[cite: 1, 5].
3. **Tableau de bord (Dashboard)** : Vue personnalisée selon le rôle/préférences (KPIs synthétiques avec variations mensuelles, activité récente, conseil du jour, raccourcis vers les modules et notifications)[cite: 1, 5].
4. **Module Agriculture** :
   - Onglets/sections : *Exploitations*, *Campagnes*, *Activités*, *Finances* (et *Parcelles*, *Cultures*, *Stocks*, *Irrigation*, *Analyses*)[cite: 1, 5, 6].
   - Gestion des exploitations (ex. région, superficie en ha, coordonnées optionnelles) et parcelles (sol, eau, irrigation, historique, carte si coordonnées)[cite: 1, 5].
   - Suivi des activités (semis, fertilisation, traitement, récolte, etc.), intrants/stocks (entrées, sorties, pertes, alertes), finances (dépenses catégorisées, recettes, destination des récoltes : vendue, stockée, autoconsommée, perdue, donnée) et graphiques (`fl_chart`) de rendement/résultat brut/coût par hectare[cite: 1, 6, 10].
   - Estimation d'irrigation manuelle / indicative (avec affichage explicite des hypothèses, unités et limites)[cite: 6].
5. **Module Santé** :
   - *Santé & Prévention* avec filtres thématiques (*Maladies*, *Prévention*, *Nutrition*, et catégories cliniques : respiratoire, cardiovasculaire, métabolique, digestive, infectieuse, dermatologique, chronique)[cite: 1, 7].
   - Fiches structurées (définition, facteurs de risque, symptômes, signes d'alerte/urgence, prévention, informations générales, sources, auteur/réviseur, dates de publication/révision)[cite: 1, 7].
   - Suivi personnel facultatif (vide par défaut, consentement explicite, export/suppression)[cite: 7].
6. **Module Botanique** :
   - *Botanique Africaine* avec filtres (*Plantes*, *Usages*, *Préparations*, *Précautions*)[cite: 1, 8].
   - Fiches plantes (nom scientifique, noms locaux vérifiés ex. Wolof/Pulaar, description, usages alimentaires/cosmétiques/traditionnels clairement distingués du niveau de preuve scientifique/clinique, recettes/préparations encadrées, précautions/toxicités ou mention *"sécurité non établie"*)[cite: 1, 8].
   - Identification indicative par photo (caméra/galerie, plusieurs vues conseillées, score de confiance, avertissement anti-consommation automatique)[cite: 8].
7. **Assistant IA Centralisé** :
   - Interface conversationnelle contextualisée avec détection d'intention et contrôle du domaine (*Agriculture*, *Santé*, *Botanique*, *Général*), affichage des sources/références, distinction claire entre faits/hypothèses/usages, et garde-fous stricts (abstention si preuves insuffisantes, orientation d'urgence en santé)[cite: 1, 8].
8. **Profil, Paramètres & Notifications** : Gestion des informations personnelles, langue préférée, unités/devise, préférences de notification, sécurité/session, export ou suppression des données personnelles[cite: 1, 5, 9, 12].
9. **Back-office Administration** : Gestion des utilisateurs, rôles et statuts (*Utilisateur*, *Contributeur / expert*, *Administrateur*), modération/validation éditoriale des contenus et sources, statistiques et paramètres[cite: 1, 4, 12].

---

## 5. Architecture technique et livrables attendus
Structure ta réponse de façon claire et actionnable en produisant :
1. **Synthèse produit & UX/UI** (parcours clés, design system, adaptation Web vs Mobile).
2. **Architecture Flutter (`frontend/lib/`)** organisée *feature-first* (`data`, `domain`, `application/state` avec **Riverpod**, `presentation` avec **GoRouter**, **Dio**, **Freezed + json_serializable**, **fl_chart**) et stratégie multiplateforme[cite: 10].
3. **Architecture Backend FastAPI & Modèle de données PostgreSQL** (organisation modulaire sous `/api/v1/`, entités clés communes, Agriculture, Santé & Botanique, IA/RAG, règles de typage décimal/unités et sécurité)[cite: 10, 11, 12].
4. **Orchestration IA & RAG cloisonné** (séparation des corpus, citations, garde-fous, journalisation et observabilité)[cite: 8, 12].
5. **Plan de réalisation par phases (MVP -> Avancé -> Extension)** et critères de recette essentiels[cite: 13].

Adopte un ton précis, structuré et pragmatique, sans inventer de fonctionnalités hors périmètre ni masquer les limites ou hypothèses techniques.