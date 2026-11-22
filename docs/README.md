# Documentation AfriSmart — Conception complète

Conception croisant le **Cahier des charges v2.0** (Flutter Web/Android/iOS + FastAPI + PostgreSQL) et les **maquettes validées** (10 écrans, identité verte émeraude, ancrage Sénégal / XOF).

## Plan de lecture

| # | Document | Contenu |
|---|----------|---------|
| 1 | [specifications/produit-ux-ui.md](specifications/produit-ux-ui.md) | Vision produit, rôles, design system (palette, typo, composants), shell responsive Web/mobile, détail des 10 écrans avec composants/champs/règles, parcours clés, accessibilité, états UI, matrice de capacités par plateforme. |
| 2 | [architecture/flutter.md](architecture/flutter.md) | Stack (Riverpod, GoRouter, Dio, Freezed, fl_chart), arborescence feature-first, couches par feature, routing/guards, réseau, thème/l10n, monorepo, stratégie multiplateforme, tests. |
| 3 | [architecture/backend-fastapi.md](architecture/backend-fastapi.md) | Monolithe modulaire FastAPI + SQLAlchemy async + Alembic, modules (auth, users, agriculture, health/botanique, ai, admin, notifications, media), règles métier centralisées, sécurité, observabilité, Docker. |
| 4 | [database/modele-donnees-postgresql.md](database/modele-donnees-postgresql.md) | Conventions (UUID, NUMERIC + devise, quantités + unités), schémas `core`/`agriculture`/`health`, entités communes, agricoles, santé/botaniques, RAG/pgvector, migrations et intégrité. |
| 5 | [api/conception-api.md](api/conception-api.md) | Conventions REST `/api/v1` (pagination, filtres, erreurs, i18n, uploads, SSE), endpoints par domaine (auth, agriculture, santé, botanique, IA, admin), quotas. |
| 6 | [architecture/ia-rag.md](architecture/ia-rag.md) | Orchestrateur (intention → domaine → permissions → RAG → provider → garde-fous), corpus cloisonnés, providers interchangeables, citations, garde-fous Santé/Botanique/Agriculture, journalisation des coûts, tests IA. |
| 7 | [specifications/plan-phases-recette.md](specifications/plan-phases-recette.md) | Phases 0→7 avec livrables et priorités, MVP conseillé, critères de recette (technique, Agriculture, Santé/Botanique, multiplateforme, sécurité), risques, décisions à confirmer. |

## Sources d'entrée

- `instructions/AfriSmart_Cahier_des_charges_Flutter_Web_Mobile.pdf` — cahier des charges fonctionnel et technique v2.0 (référence normative).
- `instructions/Maquette/` — 10 écrans validés + planche d'ensemble (référence visuelle du design system).
- `instructions/PROMPT DE CONCEPTION COMPLÈTE — AFRISMART.md` — commande de conception (rôle, périmètre, livrables attendus).

## Règles absolues rappelées dans tous les documents

1. Aucune règle métier sensible côté client — calculs et autorisations backend uniquement.
2. Pas d'IoT — saisie manuelle ; météo externe vérifiée ou saisie.
3. Cloisonnement Agriculture / Santé (données privées) et corpus IA séparés.
4. Traçabilité éditoriale : sources, dates, statuts de validation, réviseur.
5. IA : abstention si preuves insuffisantes ; jamais de diagnostic médical ; jamais de validation de consommation botanique par photo.
6. MVP d'abord — sécurité, exactitude des calculs et traçabilité priment sur le volume de fonctionnalités.
