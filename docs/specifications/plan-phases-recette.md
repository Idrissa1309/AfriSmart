# AfriSmart — Plan de réalisation par phases & critères de recette

Document 7/7. Feuille de route MVP → Avancé → Extension (Cahier des charges §15–§17), critères de recette, risques et décisions à confirmer. Adapté à une équipe réduite ou à un développeur solo : **MVP strict, livraisons progressives**.

## État de livraison au 29 novembre 2026

Les phases sont des objectifs de portée ; **les phases 1 à 5 sont partiellement
livrées**, et les fonctionnalités listées sous « Livrables » ne sont pas toutes
disponibles. L'OpenAPI généré par FastAPI est la référence pour les endpoints.

P3 a ajouté une CI Web/Android/iOS, des journaux JSON corrélés, des audit logs
opérationnels et une recette multiplateforme documentée. Les vrais appareils,
la signature iOS et l’hébergement staging restent des validations d’exploitation.

| Phase | Déjà présent | Encore prévu / incomplet |
|---|---|---|
| 1 — Socle | Auth, profils, préférences, sessions, rôles, shell Flutter, CI et centre de notifications. | Staging et opérations de compte complémentaires. |
| 2 — Agriculture | Exploitations, parcelles, campagnes, plantations, activités, dépenses, recettes, récoltes, synthèses et estimation d'irrigation. | Stocks, événements d'irrigation, météo et analytics dédiées. |
| 3 — Santé | Maladies, sources, workflow éditorial, contacts d'urgence, suivi personnel avec consentement et notifications éditoriales génériques. | Endpoints dédiés à la prévention et à la nutrition. |
| 4 — Botanique | Catalogue, fiches, niveaux de preuve et édition des plantes ; données de préparations dans les fiches. | Identification photo et routes séparées pour préparations. |
| 5 — IA | Assistant multi-domaines, RAG, garde-fous, citations, historique et journaux IA. | Vision et fonctions avancées ; voir les routes marquées « Prévu » dans la conception API. |

---

## 1. Phases

### Phase 0 — Cadrage (P0)
**Livrables :** maquettes et design system (fait — voir docs/specifications/produit-ux-ui.md), règles métier, registre des sources, validation réglementaire (registre des traitements, loi n° 2008-12 / CDP), décisions fournisseurs (IA, météo, cartes, stockage) et modèle économique.
**Sortie :** cible confirmée, partenaires experts identifiés (agronomie, santé, botanique).

### Phase 1 — Socle (P0)
**État : partiellement livrée.**
**Livrables :**
- Monorepo (`apps/client_flutter/`, `backend/`, `infrastructure/docker/`, `docs/`) ;
- Projet Flutter (Riverpod, GoRouter, Dio, Freezed, theme tokens, shell responsive sidebar/bottom nav) ;
- Projet FastAPI (modules auth/users, Alembic, PostgreSQL+PostGIS+pgvector, Redis, Docker) ;
- Authentification complète (register/login/refresh/logout/reset, RBAC, sessions) ;
- Navigation, landing publique, profil de base, i18n fr ; centre de notifications persistant ;
- CI/CD (analyze, tests, build web+mobile), déploiement staging.
**Recette :** connexion/inscription OK sur Web et mobile ; redirections et guards vérifiés ; `/health` ; sauvegarde/restauration testée.

**A-12 — périmètre arbitré :** le dashboard serveur et le centre de notifications
sont livrés. Les notifications éditoriales sont génériques et personnelles ;
les agrégats de santé respectent le consentement. Prévention/nutrition,
identification par image, statistiques et paramètres d'administration sont
reportés hors MVP.

### Phase 2 — Agriculture MVP (P0)
**État : partiellement livrée.**
**Livrables :** exploitations, parcelles, campagnes, cultures/plantations, activités, dépenses, recettes, récoltes (destinations obligatoires) ; indicateurs backend (dépenses, recettes, résultat brut, coût/ha, rendement) exposés au dashboard et aux analyses `fl_chart`.
**Hors MVP :** stocks et irrigation détaillés (préparés en phase 2, livrés en phase 4/6 selon bande), carte des parcelles, météo.
**Recette :** calculs exacts sur cas limites (zéro dépense, surface inconnue, unités incompatibles) ; l'utilisateur ne voit que ses exploitations.

### Phase 3 — Santé éditoriale (P0)
**État : partiellement livrée.**
**Livrables :** bibliothèque maladies (7 catégories cliniques), prévention, nutrition ; workflow éditorial (brouillon→révision→validé→publié→suspendu→archivé) ; registre des sources ; contacts d'urgence ; administration des contenus.
**Recette :** aucune fiche publiée sans source, révision et dates ; usages et signes d'alerte affichés ; aucun contenu médical dans logs/notifications.

### Phase 4 — Botanique initiale (P1)
**État : partiellement livrée.**
**Livrables :** fiches plantes vérifiées (noms scientifiques + locaux validés Wolof/Pulaar), bénéfices à 4 niveaux de preuve, préparations alimentaires simples, précautions (« sécurité non établie » si insuffisant), stocks d'intrants agricoles (livraison du module retardé en 4 si besoin de prioriser).
**Recette :** usages traditionnels séparés des preuves ; précautions visibles avant toute préparation.

### Phase 5 — IA initiale (P1)
**État : partiellement livrée.**
**Livrables :** orchestrateur + assistants Agriculture/Santé/Botanique/Général, RAG avec corpus cloisonnés, citations, garde-fous, journalisation des coûts ; suivi personnel santé facultatif (consentement) ; irrigation estimative manuelle (ETc avec hypothèses affichées).
**Recette :** tests d'abstention, d'urgence santé, d'anti-fuite inter-corpus au vert ; aucune validation de consommation par l'IA.

### Phase 6 — Avancé (P2)
**Livrables :** identification photo (vision, candidats + confiance + vérification experte), météo (ANACIM ou tiers vérifié), analyses approfondies et comparaisons de campagnes, préparations cosmétiques validées, carte des parcelles (PostGIS).
**Recette :** identification jamais certaine ; avertissement anti-consommation systématique ; météo avec source et limites affichées.

### Phase 7 — Extension (P3)
**Livrables :** voix (saisie et lecture) après évaluation des langues locales, langues wo/ff activées après validation humaine des traductions, synchronisation hors ligne plus poussée, enrichissement fonctionnel selon retours.

---

## 2. MVP conseillé (cumul Phases 1→3 + Botanique fiable + IA limitée)

- Socle Flutter multiplateforme et backend sécurisé ;
- Agriculture : gestion des données essentielles et indicateurs de base ;
- Santé : bibliothèque de contenus validés et prévention ;
- Botanique : catalogue fiable avant reconnaissance photo à grande échelle ;
- Assistant IA limité à des sources validées et à des fonctions clairement informatives.

**À différer** (avant conditions non réunies) : reconnaissance botanique à grande échelle (jeu de données de référence requis), prédictions avancées (données locales insuffisantes), formulations cosmétiques complexes (expertise requise), dossiers médicaux complets et recommandations thérapeutiques personnalisées, IoT et microservices.

---

## 3. Critères de recette

### 3.1 Tests techniques (chaque phase)
- Tests unitaires Flutter et backend (les `domain_services` agricoles sont prioritairement couverts) ;
- Tests de widgets, navigation, formulaires, états responsive ;
- Tests d'intégration API/base (transactions, permissions) ;
- E2E des parcours essentiels sur Web et appareils mobiles ;
- Tests de permissions, sécurité, fichiers, sessions, rate limiting ;
- Tests de restauration, performance, compatibilité plugins.

### 3.2 Recette Agriculture
- L'utilisateur ne voit que les exploitations autorisées ;
- Création exploitation, parcelle, campagne, culture, activité fonctionnelle ;
- Dépenses, recettes, récoltes (destinations) et stocks correctement enregistrés ;
- **Calculs exacts pour les cas limites** et unités cohérentes ;
- Estimations d'irrigation : paramètres, unités, source météo et limites affichées.

### 3.3 Recette Santé / Botanique
- Contenus publiés avec sources, statut et date de révision ;
- Usages traditionnels séparés des preuves scientifiques ;
- Identification incertaine clairement signalée ; **aucune validation de consommation automatique** ;
- Précautions visibles avant une préparation (« sécurité non établie » sinon) ;
- **Aucun diagnostic ou prescription généré par l'assistant** ; orientation d'urgence fonctionnelle.

### 3.4 Recette multiplateforme
- Principaux parcours fonctionnent sur Web, Android et iOS ;
- Mises en page adaptées petits et grands écrans (sidebar vs bottom nav) ;
- Replis caméra/galerie, fichiers, notifications, géolocalisation testés ;
- Plugins vérifiés sur chaque plateforme cible ; tests sur navigateurs réels et appareils physiques.

### 3.5 Recette sécurité & données
- HTTPS partout, secrets hors dépôt, backups chiffrés avec restauration testée ;
- Export/suppression des données personnelles fonctionnels ;
- Consentements horodatés (suivi santé, conditions) ;
- Audit des actions sensibles ; aucune donnée sensible dans les logs/notifications.

---

## 4. Risques et mesures

| Risque | Mesure |
|---|---|
| Périmètre trop large | MVP strict et livraisons progressives (phases ci-dessus). |
| Données locales faibles | Partenariats (ANACIM, ISRA, OMS/ministère), validation locale, transparence des sources. |
| Erreur botanique | Identification probabiliste, avertissements, confirmation experte. |
| Contenu santé incorrect | Sources reconnues, révision professionnelle, retrait rapide (statut suspendu). |
| Hallucination IA | RAG cloisonné, abstention, batteries de tests régressifs, garde-fous. |
| Fuite de données | Minimisation, contrôle d'accès à chaque requête, chiffrement, audit. |
| Coût IA / services externes | Quotas, suivi des coûts (AIRequestLog), fournisseurs interchangeables. |
| Différences plateformes | Matrice de capacités, adaptateurs par plateforme, tests sur appareils réels. |

---

## 5. Décisions à confirmer (phase 0)

1. Identité visuelle finale, nom de domaine et hébergement.
2. Langues au lancement et méthode de validation des traductions.
3. Fournisseurs : IA texte/vision, météo (ANACIM ou tiers), cartes, stockage fichiers.
4. Partenaires experts agronomie / santé / botanique (validation éditoriale).
5. Modèle économique et limites d'utilisation (quotas IA).
6. Politique de conservation, export et suppression des données.
7. Calendrier et plateformes prioritaires pour la première mise en production.
8. OAuth social (Google/Facebook) activé ou non au lancement (désactivé par défaut).

---

## 6. Définition de réussite

L'utilisateur peut gérer son activité agricole, consulter des contenus de santé et de botanique fiables, et utiliser une expérience cohérente sur Web et mobile. **La sécurité, l'exactitude des calculs et la traçabilité priment sur le volume de fonctionnalités.**

## 7. Propositions hors MVP à arbitrer

Chaque proposition ci-dessous reste non engagée jusqu'à arbitrage du propriétaire et validation métier.

| Proposition | Valeur | Dépendances / risques | Coût / critères |
|---|---|---|---|
| Prévention/nutrition dédiées | Pages éditoriales structurées pour des campagnes de santé/continuité nutritionnelle. | Experts santé, sources locales, revue juridique, workflow de révision. | Aucun fournisseur externe requis initialement; réussite : contenus publiés sourcés, testés et révisables. |
| Identification botanique assistée | Candidats probables pour accélérer une observation terrain. | Jeu de données, modèle/vision, signalement toxicologique, validation experte. | Coût API ou entraînement à chiffrer; refus obligatoire si incertitude ou plante toxique plausible. |
| Stocks / météo / cartes | Suivi intrants, données météo locales et localisation des parcelles. | ANACIM/tiers vérifié, modèle météo, stockage de géodonnées, PostGIS éventuel. | Fournisseur et budget à arbitrer; critères : source affichée, fraîcheur, limites et exactitude des unités. |
| Analytics avancées | Comparaison rendements, marges et scénarios agricoles. | Jeux de données historiques, règles métier validées, indicateurs sans double calcul. | Aucun chiffre inventé; tests sur cas limites et usages unités cohérents. |
| Stockage média / langues locales | Pièces jointes et accès Wolof/Pulaar selon besoins utilisateurs. | Stockage privé, antivirus, traductions relecteurs, limites iOS/Android. | Coût stockage/facturation à décider; succès : publication réversible, traduction relue et chargée. |
