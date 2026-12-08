# Conditions générales d’utilisation — AfriSmart

> **BROUILLON NON PUBLIABLE — Version 0.1 — 8 décembre 2026**  
> Ce document prépare une revue juridique. Il ne constitue pas un avis juridique ni une
> garantie de conformité. Ne pas le présenter comme définitif avant validation par un
> professionnel du droit au Sénégal, confirmation de l’identité de l’éditeur et vérification
> des formalités applicables auprès de la Commission de Protection des Données Personnelles
> (CDP).

Les éléments entre crochets doivent être complétés ou arbitrés avant toute publication.

## 1. Éditeur et contact

AfriSmart est, à la date de ce projet, une initiative individuelle en cours de développement,
portée par son fondateur en qualité de personne physique. Aucune société ou personne morale
n’est déclarée ici comme éditrice.

- Éditeur / responsable du service : **[NOM COMPLET LÉGAL DU FONDATEUR À COMPLÉTER]**
- Adresse de contact : **[ADRESSE POSTALE OU PROFESSIONNELLE À COMPLÉTER]**
- Adresse électronique : **[ADRESSE E-MAIL OFFICIELLE À CRÉER ET À COMPLÉTER]**
- Pays d’établissement et de lancement initial : Sénégal

Avant publication, confirmer si l’activité sera exercée en nom propre ou transférée à une
entreprise, puis mettre à jour ces informations.

## 2. Objet et acceptation

Les présentes Conditions générales d’utilisation (« CGU ») définissent les règles d’accès et
d’utilisation du site et des applications AfriSmart, notamment leurs fonctionnalités
Agriculture, Santé, Botanique et assistance automatisée.

L’utilisateur doit pouvoir consulter les CGU et la Politique de confidentialité avant de
créer un compte. Lorsque l’acceptation est requise, elle doit résulter d’une action positive,
non précochée et distincte de la simple navigation. La version présentée, sa date
d’acceptation et l’identifiant du compte doivent être enregistrés.

Si l’utilisateur n’accepte pas les documents applicables, il ne peut pas utiliser les
fonctionnalités nécessitant un compte. Les pages publiques et les documents juridiques
doivent rester consultables sans inscription.

## 3. Description du service

AfriSmart propose notamment :

- des outils de gestion d’exploitations, parcelles, campagnes, cultures, activités, dépenses,
  recettes et récoltes, selon les fonctions disponibles ;
- des contenus généraux d’information en matière de santé et de prévention ;
- des fiches botaniques et des informations sur les usages documentés de végétaux ;
- des fonctions d’assistance automatisée pouvant reposer sur des systèmes d’intelligence
  artificielle.

Les fonctionnalités peuvent évoluer, être corrigées, suspendues ou retirées pour des raisons
techniques, de sécurité, de conformité ou d’amélioration du service. Les changements
substantiels des CGU seront portés à la connaissance des utilisateurs et, lorsque nécessaire,
soumis à une nouvelle acceptation.

## 4. Accès, compte et âge

L’utilisateur doit fournir des informations exactes, à jour et nécessaires à la création et à
la sécurité de son compte. Il est responsable de la confidentialité de ses identifiants et
doit signaler toute utilisation non autorisée à **[CONTACT À COMPLÉTER]**.

L’âge minimum, les règles de représentation des mineurs et les modalités de consentement
parental doivent être déterminés avant le lancement public. En attendant cette validation,
AfriSmart ne doit pas cibler les mineurs ni solliciter leurs données personnelles.

## 5. Utilisation acceptable

L’utilisateur s’engage à utiliser le service conformément aux lois applicables et à ne pas :

- tenter d’accéder sans autorisation aux comptes, systèmes ou données d’autrui ;
- perturber le fonctionnement ou la sécurité du service ;
- transmettre un contenu illicite, malveillant ou portant atteinte aux droits d’autrui ;
- présenter une contribution personnelle comme un avis professionnel validé par AfriSmart.

Ces règles et les mesures applicables en cas d’abus devront être revues juridiquement avant
publication.

## 6. Informations agricoles, sanitaires et botaniques

Les informations agricoles, sanitaires et botaniques sont fournies à titre général et
informatif. Elles ne remplacent pas l’avis d’un professionnel qualifié connaissant la
situation de l’utilisateur. Les contenus et contacts publiés doivent être vérifiés par des
personnes compétentes avant leur mise en production.

Les contenus de santé ne constituent pas un diagnostic, une prescription ou une prise en
charge médicale. En cas d’urgence, l’utilisateur doit contacter les services d’urgence ou un
professionnel de santé local. **[Vérifier et publier uniquement des numéros d’urgence exacts
et à jour.]**

Les informations botaniques ne garantissent pas qu’une plante, une préparation ou un usage
soit sans danger. L’identification, la toxicité, les interactions et les précautions doivent
être vérifiées auprès d’un spécialiste.

## 7. Assistant automatisé

Les réponses automatisées peuvent être incomplètes, inexactes ou inadaptées au contexte.
Elles ne doivent pas être considérées comme un avis médical, agricole, juridique ou financier
professionnel, ni comme une réponse d’urgence.

Le fournisseur d’IA effectivement utilisé, les données qui peuvent lui être transmises et
les réglages de confidentialité doivent être vérifiés et décrits dans la Politique de
confidentialité avant toute activation en production. Le mode actuellement configuré par
défaut dans le code est `echo`; un fournisseur externe peut être activé par configuration.

## 8. Contributions des utilisateurs

Les utilisateurs peuvent, selon les fonctions disponibles, enregistrer des données privées
ou proposer des contributions éditoriales. Les droits, licences, règles de modération,
conditions de publication et responsabilités relatives à ces contributions restent à
définir précisément avant publication.

Les données privées de santé ne doivent pas être assimilées à des contributions publiques.
Le consentement au suivi santé est facultatif et peut être retiré depuis les préférences.

## 9. Compte, suspension et suppression

L’utilisateur peut demander la suppression de son compte depuis le profil. Selon le parcours
actuellement implémenté, l’accès est bloqué immédiatement, puis la suppression définitive
est programmée après un délai de grâce de sept jours. La demande peut être annulée pendant
ce délai au moyen du code à usage unique fourni par le service.

Les données contenues dans des sauvegardes techniques peuvent suivre une durée de
conservation distincte. Selon la [documentation Render](https://render.com/docs/postgresql-backups)
consultée le 8 décembre 2026 et le plan communiqué par le propriétaire, la base AfriSmart
est actuellement en compute Free / workspace Hobby : aucune sauvegarde logique Render
n’est fournie et le PITR est réservé aux bases payantes. Le propriétaire a choisi une
sauvegarde externe chiffrée côté client avec `age` vers Cloudflare R2, planifiée par
GitHub Actions. Le workflow est présent dans le dépôt mais n’est pas actif tant que les
identifiants, l’accès externe et la règle de rétention ne sont pas configurés, et qu’une
restauration réelle n’a pas été vérifiée. Aucune durée de sauvegarde ne doit être promise
avant sa mise en place et sa vérification.

## 10. Propriété intellectuelle et disponibilité

Les droits relatifs au nom, au logiciel, aux contenus éditoriaux et aux contributions doivent
être précisés par l’éditeur et vérifiés juridiquement. Les permissions nécessaires à
l’exploitation des contributions dans le service doivent être décrites sans transférer plus
de droits que nécessaire.

AfriSmart est fourni selon sa disponibilité technique. Les modalités de maintenance,
d’indisponibilité, de suspension et de continuité du service sont à préciser avant
publication.

## 11. Responsabilité

Les limites de responsabilité, garanties, exclusions et recours doivent être rédigés et
validés par un professionnel du droit au regard du droit applicable. Le présent brouillon
ne fixe pas ces limites et ne doit pas être interprété comme une clause définitive.

## 12. Modification et fin du service

Les modalités de modification des CGU, d’information des utilisateurs et de fermeture du
service doivent être précisées. Lorsqu’une modification nécessite une nouvelle acceptation,
le service doit présenter le document révisé avant de poursuivre les fonctions concernées.

## 13. Droit applicable, réclamations et contact

- Droit applicable : **[À CONFIRMER par conseil juridique au Sénégal]**
- Mode de règlement des réclamations et litiges : **[À COMPLÉTER après revue juridique]**
- Contact : **[ADRESSE E-MAIL OFFICIELLE À COMPLÉTER]**

## Points à valider avant publication

- Remplacer tous les champs entre crochets et confirmer l’identité de l’éditeur.
- Faire vérifier les clauses par un professionnel du droit au Sénégal.
- Fixer l’âge minimum et les règles concernant les mineurs.
- Vérifier les contenus, sources et contacts sanitaires réellement publiés.
- Confirmer les conditions d’usage des contributions éditoriales et les licences.
- Confirmer les paramètres IA, le plan Render de production et la rétention des sauvegardes
  externes.
