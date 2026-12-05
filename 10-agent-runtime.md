# 10. Runtime des agents

## Rôle et variantes

Le runtime confie une mission au harnais sans lui déléguer l'autorité du tableau ni la définition de la réussite. Le cœur détient l'état métier, les reçus et les droits. Le superviseur détient l'admission, les tentatives, les réservations et le journal d'exécution. Le harnais propose des sorties et des appels d'outils sous un principal de mission borné. Ni sa mémoire ni son affichage ne font foi.

| Variante | Statut | Stratégie |
|---|---|---|
| Jcode persistant | Candidat, après qualification E0 | Réutiliser la session native seulement dans la même portée autorisée, à partir de correspondances durables, et sans déroger au profil de contexte. |
| Pi | Repli, lui aussi à qualifier | Charger la mission portable. Ne pas importer de session native Jcode ni présumer d'équivalence fonctionnelle sur un chemin non testé. |
| ACP | Adaptateur expérimental, hors chemin critique | Négocier une version et mapper explicitement mise en route, flux, contrôle et récupération. |
| Minimal indépendant | Référence autonome, sans dépendance de harnais | Un pilote du modèle sous contrôle du superviseur et les outils autorisés strictement nécessaires. Recréer à partir de la mission et du journal. N'intercepter ni réimplémenter de mécanismes propriétaires. |

La qualification et ses preuves vivent dans [03-feasibility.md](03-feasibility.md). Aucune garantie n'est déduite d'un nom de produit, d'une option ou d'une démonstration isolée.

## `RuntimeAdapter`

L'adaptateur expose une identité (`adapter_id`, version, version de protocole et de configuration) et un instantané de capacités à l'admission. Chaque capacité est absente, déclarée ou vérifiée, avec référence à la preuve E0 applicable. Sans preuve, les fonctions non indispensables sont désactivées et les conditions obligatoires font rejeter l'admission.

| Primitive | Contrat |
|---|---|
| `DescribeCapabilities` | Décrit la persistance de session, le chargement, la reconnexion, les curseurs/rejeux, l'observation d'activité, le contrôle d'arrêt, le contrôle des générations, la médiation d'outils et les dimensions de budget réellement mesurables ou imposables. |
| `OpenSession` | Crée une session sous une identité et une portée figées. Persister sa correspondance native avant un tour. Créer une session n'est pas soumettre le tour. |
| `RunTurn` | Accepte un `turn_id`, un `ContextManifest` et des plafonds à exécuter. Distingue transmission, acceptation et terminaison. Un seul tour actif par session. |
| `RunGeneration` | Disponible seulement dans `ControlledGeneration`. Aucun appel modèle hors de cette barrière, y compris via un outil, un rappel ou un sous-agent. |
| `Cancel` | Demande l'arrêt du tour ou de la session selon les capacités. Retour de la commande et preuve d'arrêt effectif sont deux signaux différents. |
| `Reconnect`, `Reconcile` | Rétablissent la liaison puis comparent session, tour, activité et effets avec le journal durable. Ne soumettent jamais implicitement un nouveau tour. |
| `ReplayEvents` | Rejoue les événements durables après un curseur. Un rejeu natif peut nourrir la réconciliation, mais ne remplace jamais le journal du superviseur. |

Signaux normalisés : acceptation, activité observée, proposition ou résultat d'outil, attente d'entrée, usage déclaré, fin de tour et perte de liaison. Chaque signal conservé porte sa provenance et sa corrélation. Une extension native n'élargit aucune capacité par défaut. Un changement de configuration invalide la preuve pour la partie touchée. Un alias ne donne ni permission ni garantie d'accès à une session antérieure.

## Ordonnancement et plafonds

L'admission vérifie principal, projet, capacité, portée, réservation de budget, versions de tâche et disponibilité. La file est durable, à accès équitable entre projets, avec FIFO au sein d'une classe de priorité et vieillissement borné entre classes admises. Appliquer des limites globales, par projet, par fournisseur et par session. En surcharge, laisser en file jusqu'à la date limite ou refuser explicitement. Les réservations de travail déjà incertain ont priorité sur les nouveaux lancements dans la comptabilité de capacité. Ne tenir aucun verrou de base pendant un appel externe.

`AcquireSlot` précède la soumission. `ReleaseSlot` suit une preuve de fin ou d'arrêt du travail que le créneau protège. Deux modes exclusifs :

- **`SessionTurn`**, par défaut : un créneau couvre tout le tour, des premiers effets possibles jusqu'à la terminaison confirmée ou au confinement effectif. Inclut attentes d'outil et attentes d'entrée tant que le tour reste vivant. Une réponse de soumission, le silence, un outil en attente ou un état de présentation ne libèrent rien. Toute activité autonome ou en arrière-plan doit être interdite, isolée ou explicitement comprise dans la capacité réservée.
- **`ControlledGeneration`**, opt-in seulement si l'adaptateur a un contrôle attesté sur **toutes** les générations, notamment **celles déclenchées par les outils**. Pour chaque génération, réserver un créneau avant départ, empêcher qu'un outil ou sous-agent contourne la réservation, imposer les plafonds annoncés et savoir constater l'arrêt. Libérer le seul créneau modèle pendant une attente d'outil uniquement après fin certaine de la génération. Garder la propriété de la session et appliquer des créneaux propres aux outils en parallèle. Si l'adaptateur ne fait qu'observer des appels, des compteurs ou des événements d'outils, le bounding des générations est inadmissible. Revenir à `SessionTurn` avant une nouvelle admission. La comptabilité des générations observées n'est jamais présentée comme une limite imposée.

Budgets versionnés par mission et tentative : temps de file et durée maximale de tour, échéance de mission, nombre de tours, appels d'outils médiés et effets concurrents, plafonds de contexte et sortie, jetons et coût seulement si contrôlables. Mesurer aussi des dimensions non imposables, avec valeur inconnue distincte de zéro, et conserver méthode, unité et source. Réserver atomiquement avant lancement, débiter idempotemment sur faits observés, restituer seulement la part non consommée connue. Un plafond dur n'est annoncé que s'il est imposable avant l'effet ou pendant celui-ci avec arrêt borné. À expiration, révoquer les nouveaux effets et passer par `Cancel` puis `Reconcile`, sans relance automatique. Distinguer une tentative arrêtée pour dépassement d'un arrêt humain. L'absence d'indicateur de coût ne permet pas de borner la dépense financière.

## États de tentative

| État | Condition et transitions |
|---|---|
| `Queued` | Intention durable, sans dispatch. Vers `Starting` si admise, `Cancelled` si retirée, `Failed` si l'admission a définitivement échoué. |
| `Starting` | Bail, manifestes, budget et créneau réservés, intention de dispatch durable. Vers `Running` sur preuve d'acceptation/activité, `Recovering` si soumission ambiguë, `Failed` si refus certain sans départ, `Cancelling` sur demande d'arrêt. |
| `Running` | Tour accepté ou actif. Vers `WaitingInput`, `Cancelling`, `Recovering`, `Succeeded` ou `Failed` selon preuve. Une tentative à plusieurs tours reste en `Running` entre tours, sans créneau modèle si le précédent est confirmé clos. |
| `WaitingInput` | Entrée requise, délai explicite. Retour à `Running` après réception autorisée et persistée, sinon `Cancelling` ou `Recovering`. L'attente ne crée aucun droit. |
| `Cancelling` | Annulation durable demandée, nouveaux effets bloqués. `Cancelled` sur arrêt confirmé, `Failed` sur arrêt confirmé pour budget ou erreur, `Recovering` si confirmation manquante. Si l'achèvement a précédé l'arrêt, enregistrer le résultat réel et conserver la demande d'annulation. |
| `Recovering` | Liaison, propriété ou résultat incertains. Réconcilier avant tout nouveau dispatch. Revenir à l'état actif prouvé et autorisé ou enregistrer une terminaison prouvée. `Indeterminate` en l'absence de preuve à la borne de récupération. |
| `Succeeded`, `Failed`, `Cancelled`, `Indeterminate` | Terminaux et stables. Un résultat tardif est une nouvelle observation d'audit, pas une réécriture rétroactive. `Succeeded` exige des sorties durables et les critères de mission, pas seulement la fin du modèle. `Indeterminate` ne signifie ni qu'un effet a réussi ni que le travail s'est arrêté. |

## Baux, clôture et durabilité

`AcquireLease`, `RenewLease`, `ReleaseLease` désignent acquisition, renouvellement et libération d'un droit d'exécuter, distinct du créneau de capacité. Distinguer le bail d'exécution (un propriétaire actif par tentative/session) du bail de tâche du [modèle de domaine](05-domain-model.md). Pour une mutation de tâche, appliquer le CAS et son epoch, non l'epoch du bail d'exécution. Utiliser un TTL borné et un epoch croissant, attribués par l'autorité durable. Renouveler à intervalles inférieurs au TTL avec marge pour les retards, jamais en recréant l'ancien epoch. En cas de perte du bail, refuser de nouveaux effets, interrompre ou isoler l'ancien propriétaire, et réconcilier. L'expiration ne prouve pas l'arrêt, et un nouveau bail ne doit pas créer un tour concurrent avec un ancien tour non confiné. Les récepteurs d'effets doivent vérifier eux-mêmes le jeton de clôture ou passer par un médiateur qui le vérifie. En l'absence de cette propriété, désactiver les effets non rejouables pendant la récupération. Le superviseur ne peut pas annuler rétroactivement une action externe.

Écrire durablement l'intention et la clé stable par tentative, tour et effet avant émission. Écrire observations, résultat de dispatch, débit et état avant de les annoncer. Les transitions locales, leurs événements et les réservations associées sont atomiques. L'appel externe et sa confirmation ne le sont pas. Un crash après émission mais avant réception exige `Reconcile`, jamais une supposition de non-exécution. Dédupliquer les effets métier avec reçus d'idempotence et identités stables. Les effets externes sans clé reconnue ou sans preuve de non-exécution ne sont pas automatiquement rejoués. Les sorties partielles restent distinguées des livrables validés. Côté lecteur, reconnecter au dernier curseur confirmé, dédupliquer par identifiant stable, recharger un instantané cohérent si curseur périmé, puis continuer après son watermark.

`Reconnect` réauthentifie, revérifie droits et identité native, reprend ou obtient le bail d'exécution, puis appelle `Reconcile` et rapproche activités, attentes, effets et budgets. Rejouer uniquement les observations ou les demandes dont l'idempotence est démontrée. En cas d'incertitude persistante, bloquer les effets, conserver une réserve de capacité ou mettre le runtime en quarantaine tant que le travail n'est pas confiné. Une tentative suivante exige un nouveau bail et une vérification des effets déjà produits. Si nécessaire, elle ouvre une session vierge avec `MissionBundle` plutôt que de reprendre à l'intérieur d'un tour opaque.

## ACP : portée de la vérification protocolaire

Documentation primaire consultée le 5 décembre 2026. **Expérimental** qualifie l'intégration Blackboard, pas indistinctement toutes les versions du protocole.

ACP v2 est en Preview selon le [guide de migration officiel](https://agentclientprotocol.com/protocol/v2/migration). Négocier v2 ne vaut pas négociation des fonctionnalités du schéma instable.

- ACP v1 : négociation par `initialize`, `session/load` optionnel selon `agentCapabilities.loadSession` avec rejeu de l'historique, `session/resume` optionnel selon `sessionCapabilities.resume` sans ce rejeu. La réponse de `session/prompt` clôt le tour normal, avec `stopReason`. La notification `session/cancel` n'est pas elle-même une preuve de succès de l'arrêt. Voir [initialisation v1](https://agentclientprotocol.com/protocol/v1/initialization), [sessions v1](https://agentclientprotocol.com/protocol/v1/session-setup), [tour v1](https://agentclientprotocol.com/protocol/v1/prompt-turn).
- ACP v2 : négociation explicite du support des sessions. `session/prompt` répond à l'insertion du message, pas à la fin du travail ni à sa persistance. L'achèvement au premier plan est signalé par `state_update` à `idle`, avec `stopReason` quand connu. `idle` ne garantit pas la fin de l'arrière-plan. `session/resume`, avec rejeu sur demande, peut retrouver une session encore active. Une déconnexion peut laisser le travail se poursuivre, et l'absence d'un message lors du rejeu ne prouve pas sa non-insertion. Une clé d'idempotence oubliée par l'agent n'est plus une protection contre la duplication. Voir [initialisation v2](https://agentclientprotocol.com/protocol/v2/initialization), [sessions v2](https://agentclientprotocol.com/protocol/v2/session-setup), [cycle des prompts v2](https://agentclientprotocol.com/protocol/v2/prompt-lifecycle).
- Ne pas mapper les notifications ACP d'activité ou d'outils sur l'autorisation de `RunGeneration`. La négociation ne garantit ni contrôle total des générations, ni arrêt forcé, ni métriques exhaustives, ni conservation indéfinie, ni reprise exacte d'un travail en cours. Tester ces propriétés via E0 pour chaque adaptateur concret, sans les déduire du standard. Garder `SessionTurn` et refuser l'admission si l'arrêt effectif exigé n'est pas démontrable.
