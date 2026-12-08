# Politique de confidentialité — AfriSmart

> **BROUILLON NON PUBLIABLE — Version 0.1 — 8 décembre 2026**  
> Document de travail préparé à partir du code actuellement observé. Il ne constitue pas un
> avis juridique ni une garantie de conformité. Il doit être vérifié par un professionnel du
> droit au Sénégal et rapproché de la configuration réelle de production avant d’être présenté
> aux utilisateurs ou utilisé pour recueillir leur acceptation.

Les éléments entre crochets, les durées, les fournisseurs et les transferts doivent être
confirmés. Ne pas traiter ce brouillon comme une déclaration définitive.

## 1. Responsable et contact

AfriSmart est décrit comme un projet individuel en cours de développement, établi au Sénégal.
L’identité juridique de l’éditeur et du responsable du traitement n’a pas été fournie.

- Responsable du traitement : **[NOM COMPLET LÉGAL À COMPLÉTER]**
- Adresse : **[ADRESSE POSTALE OU PROFESSIONNELLE À COMPLÉTER]**
- Contact relatif aux données personnelles : **[ADRESSE E-MAIL À CRÉER ET À COMPLÉTER]**
- Délégué ou point de contact désigné, si applicable : **[À DÉTERMINER]**

## 2. Périmètre

Cette politique de travail concerne le site et les applications AfriSmart, notamment les
fonctions de compte, Agriculture, Santé, Botanique et assistant automatisé. La version
applicable, sa date d’effet et les modalités d’information lors de ses modifications restent
à définir.

## 3. Données susceptibles d’être traitées

Selon les fonctions utilisées, le code prévoit ou peut traiter les catégories suivantes :

- **Compte et authentification :** nom, adresse e-mail et/ou numéro de téléphone, mot de
  passe sous forme de hash, statut de vérification de l’adresse e-mail, identifiant Google
  lorsqu’une connexion Google est utilisée, sessions et jetons sous forme protégée.
- **Préférences :** langue, devise, unités, préférences de notification, activation des
  modules et état du consentement au suivi santé.
- **Agriculture :** exploitations, parcelles, campagnes, plantations, activités, dépenses,
  recettes et récoltes saisis par l’utilisateur.
- **Santé personnelle :** notes et mesures que l’utilisateur choisit d’enregistrer, ainsi
  que les événements horodatés d’octroi et de retrait du consentement au suivi santé. Ce
  suivi est facultatif dans l’application.
- **Conversations et usage de l’assistant :** conversations et messages enregistrés,
  domaine sélectionné, métadonnées d’usage et journaux nécessaires au fonctionnement.
  Les journaux d’usage observés ne sont pas destinés à conserver le texte libre des
  questions ; ce point doit être revalidé avant publication.
- **Contributions éditoriales :** contenus Santé ou Botanique proposés par un utilisateur
  disposant des droits correspondants.
- **Sécurité et exploitation :** dates d’événements, identifiants de requête, informations
  de session et certaines données techniques ou IP transformées en hash, selon les routes.

Le contenu exact des données collectées par chaque plateforme, les champs obligatoires,
les journaux d’hébergement, les éventuelles télémétries et les mécanismes de stockage Web
doivent faire l’objet d’un inventaire final.

## 4. Finalités envisagées

Les traitements sont envisagés pour :

- créer, authentifier, sécuriser et gérer les comptes ;
- fournir les fonctionnalités agricoles demandées et enregistrer les données saisies ;
- permettre, uniquement après activation volontaire, l’enregistrement de notes ou mesures
  personnelles de santé ;
- répondre aux demandes adressées à l’assistant et conserver l’historique lorsque cette
  fonction est utilisée ;
- envoyer les courriels nécessaires à la vérification d’adresse, à la récupération de
  compte ou à l’annulation d’une suppression ;
- détecter les abus, appliquer les limites de requêtes, diagnostiquer les erreurs et
  protéger le service ;
- permettre l’export des données personnelles et traiter les demandes de suppression.

La base juridique ou le fondement applicable à chaque finalité doit être déterminé et validé
par un conseil juridique. Ne pas déduire ce fondement de la seule présence d’une case à
cocher.

## 5. Données de santé et consentement

Le suivi de santé est présenté dans le client comme facultatif. Le compte peut enregistrer
un état courant ainsi qu’un historique versionné des octrois et retraits. Le retrait bloque
les accès applicatifs aux fonctions personnelles concernées ; la conservation éventuelle de
copies dans les sauvegardes techniques dépend de leur rétention réelle.

Les notes et mesures de santé sont des données particulièrement sensibles. Leur finalité,
leur base juridique, les personnes autorisées à y accéder, les mesures de protection, les
durées de conservation et les formalités applicables doivent être validées avant tout
lancement public.

Dans le code observé, l’envoi de données du domaine Santé à un fournisseur d’IA externe est
désactivé par défaut (`AFRISMART_AI_EXTERNAL_HEALTH_ENABLED=false`). Le fournisseur IA par
défaut est `echo`, mais une configuration peut activer un fournisseur externe. La
configuration effective de production et le comportement de chaque fournisseur doivent
être vérifiés avant de promettre qu’aucune donnée ne lui est transmise.

## 6. Fournisseurs et destinataires

Les intégrations présentes dans le code ou la configuration comprennent :

- **Render** ou un autre hébergeur configuré pour l’API, la base de données et les services
  associés : **[CONFIRMER les services et régions réellement utilisés]** ;
- **Resend** pour certains courriels transactionnels en dehors du développement ;
- **Google** pour l’authentification Google, lorsque cette option est activée ;
- un fournisseur d’IA externe uniquement si un opérateur en configure un : **[NOMMER le
  fournisseur, le modèle, les données transmises et les conditions applicables avant
  activation]**.

La liste complète des sous-traitants, leurs rôles, leurs durées de conservation et les
mesures contractuelles applicables n’a pas été confirmée.

## 7. Hébergement et transferts

L’application cible le Sénégal, mais les régions d’hébergement, les emplacements des
sauvegardes, les pays de traitement par les fournisseurs et les transferts éventuels hors
du Sénégal ne sont pas établis par le dépôt seul.

**Avant publication :** confirmer chaque région et transfert, les garanties contractuelles
applicables ainsi que les formalités requises auprès des autorités compétentes. Ne pas
affirmer que les données restent au Sénégal sans preuve de configuration.

## 8. Durées de conservation et suppression

Les durées exactes applicables aux comptes actifs, aux journaux, aux conversations, aux
contributions éditoriales, aux courriels et aux sauvegardes restent à fixer.

Le parcours applicatif de suppression bloque immédiatement le compte, autorise une
annulation pendant sept jours puis programme la purge des données détenues et de certaines
contributions éditoriales. Les événements d’audit et d’usage IA référencés avec une
identité nullable peuvent subsister sans l’identifiant du compte. Le propriétaire confirme
que la base Render AfriSmart est en compute Free / workspace Hobby. Selon la
[documentation Render](https://render.com/docs/postgresql-backups), Free ne fournit pas
de sauvegarde logique et le PITR est réservé aux bases payantes. Le propriétaire a choisi
une sauvegarde externe chiffrée côté client avec `age` vers Cloudflare R2, planifiée par
GitHub Actions. Le workflow est présent dans le dépôt mais n’est pas actif tant que les
identifiants, l’accès externe et la règle de rétention ne sont pas configurés, et qu’une
restauration réelle n’a pas été vérifiée. Ces points doivent être résolus avant toute
description publique de la disponibilité, de la rétention ou de la restauration des données.

Les règles de conservation et d’effacement doivent être testées sur la base de production
et sur toutes les copies externes avant validation de cette section.

## 9. Sécurité

Le code comporte notamment le hash des mots de passe, des jetons de session protégés, des
contrôles d’accès par compte et des mécanismes de révocation. Leur configuration réelle,
les accès opérateurs, les sauvegardes, les procédures d’incident et les tests de sécurité
doivent être vérifiés. Aucune mesure ne garantit une sécurité absolue.

## 10. Choix de l’utilisateur et demandes

Les fonctions de compte comprennent un export JSON et une demande de suppression avec
délai d’annulation. Le suivi santé peut être activé ou retiré dans les préférences.

Les droits disponibles, les modalités d’exercice, les délais de réponse, les vérifications
d’identité et l’autorité compétente doivent être décrits conformément au droit applicable,
après revue juridique. Contact provisoire : **[ADRESSE E-MAIL À COMPLÉTER]**.

## 11. Mineurs

L’âge minimum, les règles de consentement parental et les mesures de prévention n’ont pas
été déterminés. Le service ne doit pas cibler les mineurs avant cette décision et la
validation des traitements correspondants.

## 12. Stockage local, cookies et technologies similaires

Le client utilise un mécanisme de stockage sécurisé pour certains jetons. Le comportement
exact varie selon la plateforme ; l’usage éventuel de stockage navigateur, cookies,
identifiants publicitaires ou outils de mesure doit être vérifié avant de publier cette
section. Aucun détail ne doit être affirmé sans contrôle de la version Web effectivement
déployée.

## 13. Modifications et contact

La procédure de mise à jour, la date d’effet, l’information des utilisateurs et le
renouvellement d’une acceptation lorsque nécessaire restent à définir.

- Responsable : **[NOM COMPLET LÉGAL À COMPLÉTER]**
- Contact données personnelles : **[ADRESSE E-MAIL À COMPLÉTER]**
- Adresse : **[ADRESSE À COMPLÉTER]**

## Vérifications préalables à toute publication

- Confirmer l’identité et les coordonnées de l’éditeur/responsable.
- Faire valider les bases juridiques, les formalités et les droits des personnes au Sénégal.
- Vérifier les fournisseurs, régions, transferts et contrats de sous-traitance réellement
  activés.
- Fixer les durées par catégorie et mettre en place une stratégie de backup restaurable
  pour la base Render Free actuelle, ou confirmer une mise à niveau payante.
- Tester l’effacement, l’export et le retrait du consentement sur les données et sauvegardes.
- Vérifier la configuration IA réelle, notamment les données envoyées pour chaque domaine.
- Décider des règles applicables aux mineurs.
- Contrôler le stockage Web, les cookies, la télémétrie et les journaux d’exploitation.
