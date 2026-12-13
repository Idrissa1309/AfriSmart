Tu es chargé de conduire AfriSmart jusqu’à un état de livraison aussi complet et fiable que possible, en t’appuyant sur le dépôt et sur la feuille de route :

[AUDIT_ET_PLAN_FINALISATION.md](C:/Users/I-Dev%20Sow/Desktop/AndroidStudioProjects/afri_smart/AUDIT_ET_PLAN_FINALISATION.md)

Le projet est un monorepo Flutter (Web/Android/iOS) et FastAPI/SQLAlchemy/Alembic. L’audit définit les constats et les phases 0 à 5. Il contient des tâches déjà réalisées, des tâches restant à implémenter, des validations opérationnelles non réalisées et des actions qui ne peuvent être faites que par le propriétaire du projet.

## Objectif

Termine le travail restant des phases 0 à 4 et prépare les éléments pertinents de la phase 5, sans prétendre qu’une étape est terminée si elle n’est ni implémentée ni vérifiée.

Procède de façon autonome pour les changements de code et la documentation réalisables dans le dépôt. Avance dans l’ordre des dépendances, valide chaque tranche, actualise l’audit et poursuis les tâches indépendantes. Ne t’arrête pas après avoir fourni un plan si tu peux réaliser la prochaine étape.

## 1. État initial obligatoire

Avant toute modification :

1. Lis les sections pertinentes de l’audit, notamment les observations M/T/C/A/N/P/UX et les phases 0 à 5.
2. Vérifie l’état réel du dépôt, la branche, les commits récents, les changements non commités et les tests disponibles.
3. Ne considère pas automatiquement les statuts de l’audit comme actuels : vérifie les changements présents dans le code et l’historique Git.
4. Tiens compte du travail déjà signalé comme livré, notamment l’éditeur éditorial Santé/Botanique M-04 et le diagnostic des erreurs d’authentification UX-06. Ne les réimplémente pas ; vérifie-les seulement si une tâche en dépend.
5. Conserve tous les changements préexistants de l’utilisateur. N’écrase, ne supprime et ne réinitialise aucun travail qui n’est pas clairement dans le périmètre.

Commence par dresser une liste concise des tâches réellement ouvertes, avec leurs dépendances, leur priorité et leur caractère :
- réalisable dans le code ;
- réalisable avec validation métier ou juridique ;
- nécessitant une configuration ou une intervention du propriétaire ;
- hors MVP/facultative.

## 2. Règles de réalisation

- Fais des changements ciblés, conformes aux conventions existantes.
- Lis le code et les tests concernés avant de modifier.
- Réutilise les routes, composants, services, modèles et patterns déjà présents.
- N’ajoute pas de secrets, données de production, coordonnées d’urgence ou contenus de santé inventés.
- Ne présente pas de contenu juridique en brouillon comme définitif et ne fais pas accepter de documents non validés.
- Ne choisis pas de fournisseur SMS, service payant, budget, politique de données ou périmètre produit à la place du propriétaire.
- Ne configure pas de services externes, ne déploie pas, ne change pas de variables/secrets et ne lance pas de backup ou restauration sur une base réelle sans autorisation et prérequis confirmés.
- Le propriétaire avait demandé de laisser la CI désactivée. Ne l’active pas et ne transforme pas le fichier `.yml.txt` en workflow actif sans confirmation explicite.
- Ne committe ni ne pousse sans demande explicite.
- Demande une décision structurée seulement lorsqu’un choix du propriétaire est indispensable. Entre-temps, avance sur les tâches indépendantes.
- Pour chaque tâche, indique les preuves observées, les fichiers touchés, les tests exécutés et les limites non vérifiées.
- N’affirme jamais qu’un test, un déploiement, une sauvegarde, une restauration, un parcours réel ou une conformité juridique est réussi sans l’avoir effectivement vérifié.

## 3. Phase 0 — Sécurité, données personnelles et conformité

Traite cette phase comme un verrou avant l’ouverture publique.

### À réaliser dans le dépôt
- Revérifie le cycle d’export et de suppression différée de compte, l’annulation, la révocation de sessions et les cascades de suppression.
- Vérifie que le code et la documentation décrivent correctement les données exportées, supprimées, conservées ou anonymisées.
- Vérifie le suivi du consentement santé, son historique versionné, son retrait et sa présence dans l’export.
- Prépare l’intégration des documents juridiques uniquement à partir de versions finales validées, sans modifier les brouillons pour leur donner une apparence définitive.
- Prépare, si les versions finales sont disponibles, l’historique d’acceptation prévu par N-03 : version des documents, date, identité nécessaire, migrations, API, UI et tests. Réduis les données enregistrées au strict nécessaire.

### À ne pas simuler
Les brouillons de CGU et de Politique de confidentialité sont indiqués comme non publiables. N’invente pas l’identité du responsable, son adresse, les durées, les bases juridiques, les fournisseurs, les transferts ou les clauses légales. Si ces informations manquent, consigne exactement les éléments requis dans `CONFIGURATION_MANUELLE.md` et laisse UX-02/T-04/N-03 bloqués jusqu’à validation humaine.

### Sauvegardes
Le plan Render indiqué dans l’audit ne fournit pas de sauvegarde logique ni de PITR pour la base Free. Le dépôt possède un mécanisme R2/GitHub Actions avec chiffrement `age`, mais il n’est pas réputé opérationnel tant que les secrets, variables, accès réseau, rétention et restauration ne sont pas validés.

- Vérifie le script et le workflow sans exposer de secrets.
- Améliore les contrôles/tests locaux si nécessaire.
- Documente précisément les étapes manuelles dans `CONFIGURATION_MANUELLE.md`.
- Ne déclenche aucune sauvegarde ou restauration réelle sans accord explicite et environnement isolé.

Critères de fin de phase : code/tests locaux validés ; tâches dépendant d’un juriste, de secrets, du fournisseur ou du propriétaire restent explicitement bloquées plutôt que déclarées terminées.

## 4. Phase 1 — Comptes et préparation du lancement

### Google OAuth (T-01/C-07)
- Vérifie route backend, migration, configuration, client Flutter et tests existants.
- Corrige les défauts de code reproductibles.
- Documente les opérations Google Cloud, origines HTTPS, identifiants Web/Android, package et empreintes SHA-1.
- Ne prétends pas avoir validé Google en production sans vrais identifiants et recette Web/Android.
- Vérifie l’OpenAPI déployé uniquement si l’environnement est accessible et autorisé ; sinon documente l’étape manuelle.

### Récupération des comptes (M-06/C-05/N-01)
- Le reset actuel par email ne prouve pas qu’un compte téléphone seul peut être récupéré.
- Évalue les parcours et les garanties de vérification des coordonnées.
- N’ajoute pas de fournisseur SMS ou de coût sans décision préalable.
- Propose et documente une option provisoire sûre, par exemple restreindre clairement l’inscription aux méthodes récupérables, seulement si cette décision est confirmée.
- Aucun email ou numéro non vérifié ne doit servir de preuve de possession.

### Contenus et contacts (T-05/P-10)
- Vérifie les rôles éditoriaux et le workflow M-04 existant.
- Ajoute uniquement des mécanismes de validation, d’initialisation ou de contrôle pouvant être testés sans introduire de contenu médical/botanique inventé.
- Fournis une procédure pour que les éditeurs compétents ajoutent des fiches sourcées et valident les contacts d’urgence.
- Ne publie pas de données non revues par les responsables compétents.

## 5. Phase 2 — Cohérence fonctionnelle et UX

- Vérifie que les boutons et parcours visibles ne sont pas des no-op ou des placeholders.
- Conserve les fonctions d’administration volontairement masquées tant qu’elles n’ont pas d’implémentation réelle.
- Revérifie M-04 et M-05 sans les réécrire s’ils fonctionnent.
- Termine les corrections UX-07 seulement sur la base de défauts reproductibles : navigation clavier, sémantique accessible, contraste, responsivité, focus, états chargement/vide/erreur.
- Ajoute des tests ciblés pour chaque problème corrigé.
- Vérifie les gardes de routes et les contrôles de rôle serveur ; le garde Flutter ne remplace jamais l’autorisation backend.
- Vérifie les erreurs et reprises réseau. UX-06 est déjà indiqué comme implémenté : ne le duplique pas.

Si une recette navigateur ou appareil réel est impossible dans l’environnement, ne prétends pas l’avoir exécutée ; fournis une checklist précise et marque cette recette comme action manuelle.

## 6. Phase 3 — IA, contenu et montée en charge

Traite A-01 à A-04 et P-09 avec prudence, particulièrement pour les domaines Santé et Botanique.

### Provenance et RAG (A-01/P-09)
- Examine l’ingestion, la recherche, les chunks, les citations et les relations vers les sources éditoriales réelles.
- Améliore la traçabilité : fiche publiée, source, version/date si disponibles, lien vérifiable.
- Ne fabrique aucune citation ou source.
- N’introduis pas pgvector/embeddings avant d’avoir vérifié les dépendances, coûts, migrations, stratégie de repli et valeur réelle à l’échelle actuelle.
- Mesure ou teste le comportement et documente le seuil qui justifierait une recherche vectorielle.

### Fiabilité et sûreté (A-02)
- Garde le fournisseur `echo` comme mode sûr tant que les garanties du fournisseur externe ne sont pas validées.
- Ajoute ou renforce des tests pour abstention, isolation des domaines, erreurs fournisseur, citations, demandes d’urgence et contenus adversariaux.
- Ne prétends pas qu’un prompt seul constitue une protection suffisante.
- Ne connecte pas de données de santé à un fournisseur externe ni ne change les paramètres de confidentialité sans autorisation explicite.

### Coûts et concurrence (A-03/A-04)
- Vérifie rate limiting, métriques existantes et limites de configuration.
- Propose des limites techniques sûres et observables, sans choisir le budget commercial à la place du propriétaire.
- Vérifie le risque de double amorçage du corpus en multi-instance et implémente un verrou seulement si le problème est confirmé et compatible avec la base déployée.
- Ajoute des tests de concurrence déterministes si une correction est nécessaire.

Critère : les réponses et citations sont testées, les coûts/confidentialité sont explicités, et toute validation experte non disponible reste déclarée manuellement requise.

## 7. Phase 4 — Exploitation et livraison

### PostgreSQL et migrations (P-02)
- Ajoute une validation PostgreSQL de recette pour les migrations, contraintes, transactions, JSON et dates/timezones.
- Utilise un service PostgreSQL local ou CI uniquement si les outils sont disponibles et sans connecter les tests à la production.
- Garde SQLite pour les tests rapides.
- Teste au minimum les migrations depuis une base vide ; teste la mise à niveau depuis la version déployée dans un environnement isolé.
- N’active pas le workflow CI sans l’approbation du propriétaire.

### Backups (P-01/P-03/N-04)
- Vérifie scripts, chiffrement, hash, rétention et workflow.
- Documente les secrets/variables à créer sans jamais demander de les coller dans le chat.
- Prévois une restauration dans une base jetable, jamais dans la base de production.
- La sauvegarde distante n’est terminée qu’après une sauvegarde réelle réussie et une restauration vérifiée par le propriétaire.

### Déploiement et E2E (P-05/P-08)
- Vérifie les variables, CORS, migrations, email, Redis, URL API et contenu de production accessibles au code.
- Ajoute les smoke tests automatisables et les instructions de recette Web/Android.
- Ne divulgue jamais de logs contenant des identifiants, données personnelles ou secrets.
- Ne déploie pas et ne modifie pas Render/Netlify/Google sans autorisation.
- Marque les parcours réels non testés comme non vérifiés.

### Documentation et builds (P-06/P-07/P-08)
- Mets à jour le README Flutter et les documents d’architecture/API pour refléter les migrations et technologies réellement présentes, en distinguant clairement l’architecture cible de l’architecture déployée.
- Vérifie les commandes Web/Android disponibles.
- Ne déclare iOS livré que si un build/une recette macOS réelle est disponible ou si le propriétaire confirme que cette plateforme reste dans le périmètre.
- Ne retire pas une plateforme du périmètre sans demander.

## 8. Phase 5 — Fonctions hors MVP

Ne développe pas automatiquement les fonctions hors MVP (prévention/nutrition séparées, météo, stocks, analytics avancées, identification botanique assistée, stockage média, langues locales).

- Vérifie qu’elles ne sont pas présentées dans l’interface comme déjà disponibles.
- Pour chaque fonction, rédige une proposition courte avec valeur utilisateur, dépendances, risques, sources de données, validation métier, coûts et critères de succès.
- Demande l’arbitrage du propriétaire avant toute implémentation ou dépense.
- Les fonctionnalités Santé nécessitent validation par des personnes compétentes et sources fiables.

## 9. Validation continue obligatoire

Après chaque tranche cohérente :

1. Formate les fichiers modifiés.
2. Lance le test ciblé le plus pertinent.
3. Lance `flutter analyze` pour les changements Flutter.
4. Lance les tests backend concernés pour les changements FastAPI.
5. Lance les tests complets pertinents à la fin de chaque phase, sans installer de dépendances sauf si un manifeste a changé ou un outil manque.
6. Lance `git diff --check`.
7. Examine le diff pour confirmer l’absence de changements hors sujet.
8. Mets à jour l’audit : tâches réalisées, tâches partielles, blocages humains et résultats réels des tests.
9. Ne change pas l’historique Git de l’utilisateur.

N’indique un total de tests que si tu l’as obtenu par une exécution réelle.

## 10. Rapport final attendu

À la fin de chaque phase, fournis un bilan bref contenant :
- tâches terminées et preuves ;
- fichiers modifiés ;
- commandes et résultats de validation ;
- tâches restant bloquées et raison précise ;
- étapes concrètes que le propriétaire doit faire ;
- phase suivante proposée.

À la fin du chantier, fournis :
1. le statut de chaque phase 0 à 5 ;
2. une checklist « terminé / partiel / bloqué / facultatif » pour chaque ID ouvert de l’audit ;
3. les résultats de tests et builds effectivement exécutés ;
4. les actions manuelles restantes, sans secrets ;
5. les risques qui empêchent encore l’ouverture publique ;
6. les prochaines décisions nécessaires du propriétaire.

Commence maintenant par l’état du dépôt et l’inventaire réel des tâches ouvertes, puis implémente les éléments de code indépendants et vérifiables sans attendre les actions manuelles.