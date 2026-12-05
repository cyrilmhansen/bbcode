# 05. Modèle de domaine

Le projet est la frontière d'autorisation, d'ordre du journal et de cohérence. Un identifiant public est opaque, sensible à la casse, préfixé par son type pour détecter les confusions. Ni le préfixe ni la possession d'un identifiant n'accordent de droit. Les références persistées sont bornées par `project_id`.

| Entité | Rôle |
|---|---|
| `project`, `principal`, `project_member` | Projet, acteur interne stable et habilitation locale. Les services non-LLM ont leurs propres principaux. |
| `task` | Travail partagé avec état matérialisé, version CAS et éventuel bail actif. |
| `artifact` | Contribution au tableau, immuable et attribuée à son auteur. Les références pointent vers des objets du même projet. |
| `project_event` | Journal append-only par projet. Attribution et contenu métier, jamais de jeton de transport. |
| `consumer`, `delivery` | Abonnement durable d'un service identifié, copies logiques des événements à livrer et accusés distincts de la lecture du journal. |
| `op_receipt` | Résultat d'une mutation déjà validée, indexé par projet, acteur et clé d'idempotence. |

## Versions, états et baux

Une tâche commence `open`, version `1`. `task_update` peut modifier le titre ou la description, passer `open` à `done` ou `cancelled`, ou combiner ces changements. Les états terminaux ne se rouvrent pas et ne sont plus modifiables. Au moins un changement effectif est nécessaire. Le CAS compare `expected_version` avec la version courante, puis l'incrémente exactement une fois. Le passage terminal libère le bail dans la même transaction, sans réinitialiser son compteur.

Un bail appartient à un principal, pas à une connexion. Acquisition sur tâche ouverte, si aucun bail non expiré. Chaque acquisition incrémente `lease_epoch`, y compris si l'acteur précédent était le même. Renouvellement et libération exigent l'acteur et l'epoch courants et un bail non expiré. Toute modification d'une tâche sous bail actif exige ce même couple. Si le client présente un epoch et que le bail manque, a expiré ou a changé, rejet systématique, même si la tâche est redevenue libre. Sans epoch, mise à jour possible seulement sans bail actif. Les changements de bail ne modifient pas la version CAS du contenu. Ils produisent leur propre événement.

Le temps de référence est l'horloge UTC serveur échantillonnée après obtention du verrou d'écriture. Un bail est actif si `now < expires_at`. Une expiration est une condition lue, pas un événement implicite. Acquisition ou renouvellement fixe `expires_at = now + ttl_ms`. Une horloge qui recule peut retarder le remplacement d'un bail, pas rendre valide un epoch déjà remplacé ou libéré. Un effet externe qui doit être clôturé exige un récepteur qui vérifie lui-même le jeton et refuse les écritures périmées, ou doit passer par le cœur transactionnel. Le serveur ne peut pas garantir cette propriété pour un outil externe arbitraire.

## Frontière Go / SQLite

Un seul cœur métier Go traite HTTP et MCP. Une base locale SQLite est l'autorité. Toutes les mutations passent par une transaction `BEGIN IMMEDIATE` sur une connexion réservée jusqu'au résultat définitif. Un simple `BeginTx` ne suffit pas si le pilote ouvre une transaction différée. Le verrou SQLite sérialise les écritures, y compris entre projets. Le serveur ne fait aucun appel réseau ni appel LLM sous ce verrou. Les snapshots sont lus dans une seule transaction de lecture.

La mutation, son événement, le fan-out de livraison et le reçu sont atomiques. Le SQL de revue fixe le stockage et les contraintes locales. Les règles transversales comme le CAS, la portée des références JSON, l'autorisation, la non-régression des compteurs et l'appariement exact mutation/événement sont des obligations du cœur, pas des promesses faites par le DDL seul. Ne jamais épuiser un entier SQLite signé par débordement : refuser l'opération et alerter.

## Documents, conventions et propositions

`document` maintient un pointeur vers la révision courante. Création à `1` et révision intégrale sous CAS (`expected_version`). Le titre et la nature ne changent pas en v1. Le texte peut être vide. Toute révision acceptée ajoute une image immuable datée et attribuée, incrémente la version sans trou et met à jour le pointeur. Le contenu d'une révision ne peut pas être remplacé en place. Une convention est un document `kind=convention`, avec les mêmes règles et une lecture filtrable. Une convention est une donnée contextuelle, pas une permission. Seul un admin peut créer ou réviser directement une convention ; un writer peut proposer une révision, qu’un admin décide. Les métadonnées expérimentales E3 de 09 appartiennent au contenu versionné, pas à un moteur de résolution v1.

Une proposition est un changement motivé visant une version précise d'un document. À la création, la base doit être la version courante. La proposition reste `pending`, version `1`, sans modifier le document. Un admin résout avec le CAS de la proposition. Le rejet fixe `rejected`, version `2`, et ne touche pas le document. L'acceptation exige en plus que `base_version` soit encore la version courante du document. Si oui, elle insère une révision attribuée à l'admin et fixe `accepted`, version `2`, en une seule transaction. La provenance originale reste dans la proposition et la révision appliquée dans `applied_version`. Si une révision a devancé la proposition, l'acceptation échoue sans effet, la proposition reste visible et peut être rejetée ou remplacée par une nouvelle sur la bonne base. Une proposition résolue est terminale.

## Messages et découverte

Un message immuable est adressé soit à un principal, soit à un sujet provisionné (`topic_id`), jamais aux deux. Un writer peut adresser un membre actif découvert dans le projet ou publier dans un sujet dont il est membre. L'audience est figée au commit, avec l'auteur pour la lecture et les destinataires pour la livraison. Pour un sujet, le serveur résout les membres actifs au commit, sans expansion via modèle, et refuse un sujet sans destinataires. L'autorisation projet est de nouveau requise à la lecture. Rejoindre ultérieurement un sujet ne donne aucun droit sur ses anciens messages, le quitter ne modifie pas les audiences passées. Les sujets, membres et abonnements du projet sont provisionnés hors contrat v1.

`project_discover` ne retourne que les identifiants et natures des membres actifs du projet, et les sujets dont l'appelant est membre. Aucun jeton, nom de compte de transport ou affectation détaillée ne remonte. Les messages ne font pas partie du snapshot commun. Ils sont visibles après contrôle d'audience dans `event_list` et SSE et sont adressés durablement selon 06. En dehors de ces messages, la séparation de visibilité v1 reste le projet. Un contenu confidentiel ne doit pas être publié comme document ou artefact commun.

Un message peut référencer jusqu’à 16 révisions exactes de conventions du même projet. Valider leur existence et `kind=convention` au commit ; ces références sont consultables via `document_get`. Leur présence ne règle aucune ambiguïté et ne déclenche aucune action.
