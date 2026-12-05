# 07. Contrat HTTP et MCP

## Surfaces et inventaire

| Surface | Destination |
|---|---|
| `POST /v1/ops/project_list` | Liste des projets accessibles à l'acteur, corps `{}`. |
| `POST /v1/projects/{project_id}/ops/{op}` | Les opérations projet ci-dessous. Le `project_id` du corps est obligatoire et doit être égal au segment de route. |
| `GET /v1/projects/{project_id}/events` | Projection SSE, `after` et `Last-Event-ID` décrits en 06. |
| `/mcp` | MCP Streamable HTTP, initialisation et négociation MCP, `tools/list`, `tools/call`. Un éventuel adaptateur stdio du harnais ne fait que relayer vers le service authentifié, sans nouvelle identité ni surface métier. |

| Opération = nom de l'outil | Droit minimal | Effet |
|---|---|---|
| `project_list` | Authentifié | Projets accessibles, triés par ID. |
| `project_snapshot` | Reader | Vue cohérente, horloge serveur et curseur. Tâches et artefacts triés par ID, liens triés par cible puis relation. |
| `event_list` | Reader | Page du journal, ordre strictement croissant. |
| `task_create`, `task_update` | Writer | Création ou CAS, image résultante et séquence. |
| `lease_acquire`, `lease_renew`, `lease_release` | Writer | Bail clôturé, image résultante et séquence. |
| `artifact_create` | Writer | Publication attribuée et immuable, image et séquence. |
| `project_discover` | Reader | Membres actifs routables et sujets accessibles, triés par ID. Filtre `principal_kind`. |
| `document_list`, `document_get`, `document_history` | Reader | État courant par ID, filtre `kind` pour les conventions, lecture d’une version exacte et historique par version croissante. |
| `document_create`, `document_revise` | Writer (admin pour `kind=convention`) | Création ou CAS et historique immuable. |
| `proposal_create`, `proposal_list` | Writer pour créer, reader pour lire | Proposition sur version courante, liste par ID filtrable par document et état. |
| `proposal_resolve` | Admin | CAS de proposition, et CAS du document de base en cas d’acceptation. |
| `message_send` | Writer et membre du sujet si cible sujet | Écriture et fan-out atomique, sans LLM. |
| `delivery_list`, `delivery_ack` | Reader et propriétaire du consumer | Livraison durable interne à l'identité du consumer. |

`admin` hérite de `writer`, qui hérite de `reader`. Les projets, adhésions, autorités de transport et consumers sont provisionnés hors contrat. Les objets communs sont visibles pour tout reader ; les messages et leur événement sont réservés à leur audience persistée selon 05 et 06. Les sujets non accessibles ne sont pas découverts. Pas d'API générique SQL, fichier, shell, orchestration ou accès réseau. Une décision publiée est une donnée, pas une autorisation d'effet externe.

### Tranches

Le contrat v1 complet définit le vocabulaire partagé. Son incrément **P0 recette E1** est un véritable sous-ensemble, mais il n'est pas réductible au seul test task/HTTP/MCP : il comprend `project_list`, `project_snapshot`, `event_list`, `project_discover`, `task_create`, `task_update`, `lease_acquire`, `lease_renew`, `lease_release`, `document_create`, `document_revise`, `document_get`, `document_history`, `proposal_create`, `proposal_resolve`, `message_send`, `delivery_list` et `delivery_ack`, ainsi que SSE, attribution, CAS, reprise et parité HTTP/MCP pour les opérations utilisées. Cela suffit à l'échange direct, à une convention documentaire, à une proposition résolue, au conflit imposé et au réveil durable ciblé de l'E1. `project_discover` et `message_send` sont communs aux agents participants et ne livrent jamais le contenu des autres messages à tous les agents.

Checkpoint A1/A2/A3 peut choisir `task_create` et sa relecture HTTP/MCP pour prouver câblage, persistance, erreur et réouverture. Ce checkpoint **ne clôt pas** le lot et ne mesure pas l'avantage du collectif. `document_list`, `proposal_list` et `artifact_create` complètent la surface v1 pour la consultation courante, le tableau et l'expérimentation ; ils peuvent rester hors de la tranche E1 minimale selon les vues et critères gelés. Ne déclarer le contrat v1/E1 livré qu'après la recette croisée décrite en 13 et 16.

L'historique de document prend `after_version`, borne exclusive dans le domaine des versions du document (et non du projet). `cursor` est la dernière révision rendue ou la borne d'entrée si vide ; `head` la version courante dans le même snapshot. Une borne supérieure au head donne `CURSOR_AHEAD`. Pour `proposal_list`, les filtres `document_id` et `status` s'appliquent ensemble. Les tableaux de découverte ne garantissent pas qu'une cible soit encore joignable au commit.

## Identité et contrôle d'accès

Transport vérifié → couple `(issuer, subject)` validé par le serveur → `principal_id` actif → adhésion au projet → rôle et préconditions → attribution de l'événement. Un middleware commun vérifie la preuve de transport et sa destination avant résolution du couple. Le navigateur SSE peut utiliser une session locale même origine et les clients machine une preuve d'accès vérifiée, toutes deux résolues par la même chaîne. Le mécanisme de preuve et les protections du déploiement sont définis en 12. Une session MCP n'est pas une preuve d'identité ; la requête doit conserver le même principal vérifié. Renouvellement d'une preuve pour le même principal permis. Ni le corps, ni les arguments MCP, ni une instruction de modèle, ni un `Mcp-Session-Id` ne fixent l'acteur. Vérifier l'adhésion sur chaque appel et avant chaque lot SSE. Les vérifications métier des mutations sont dans leur transaction. Un principal sans accès projet reçoit la même réponse qu'en cas de projet inexistant. Ne pas traiter les clés d'idempotence, IDs ou curseurs comme des secrets ou des jetons d'accès.

## Schémas et encodage

`schemas/<op>.request.json` valide le corps JSON HTTP et `params.arguments` MCP. `schemas/<op>.response.json` valide le corps HTTP et `result.structuredContent` MCP, succès et échec. `schemas/events.stream.request.json` valide les paramètres SSE assemblés. `schemas/event.json` valide le JSON de chaque trame de données SSE. `schemas/error.json` décrit les erreurs sans opération résolue. `schemas/tools.json` catalogue les noms, descriptions et chemins des schémas, sans être l'enveloppe `tools/list` elle-même. Draft 2020-12 : résoudre les `$id` et `$ref` depuis le registre local sans requête réseau. Pour `tools/list`, publier les schémas objets complets en incorporant les définitions accessibles et en localisant les références. `tools/list` renvoie tous les outils d'un coup, sans `nextCursor`. `readOnly` du catalogue devient `annotations.readOnlyHint`, sans valeur d'autorisation.

HTTP utilise `application/json`, encodage UTF-8, pour toutes les opérations. Réponse `200` après succès, y compris un rejeu, pas `201`. Maximum requête métier : 256 Kio ; vérifier également sur les arguments MCP encodés en JSON UTF-8. Rejeter UTF-8 invalide, valeurs hors schéma, clés dupliquées et entiers décimaux hors `int64`. Appliquer les valeurs par défaut avant de comparer l'idempotence (`description` vide, `edges` et `conventions` vides). L'ordre des propriétés est sans effet. L'ordre des arêtes et des références de conventions est sans effet après tri canonique par identifiant, puis relation ou version numérique. Ne pas normaliser le texte Unicode. Les timestamps rendus sont UTC, à la milliseconde, suffixe `Z`. Vérifier les dates et bornes arithmétiques au-delà de la validation de forme. Le projet de revue borne à 1 000 objets de chaque type par projet et à 1 000 projets accessibles par principal, à faire respecter lors de la création ou du provisionnement. Une page de journal ou de livraisons contient au plus 100 éléments, 50 par défaut. Limiter les corps, réponses et resynchronisations dans le déploiement sans tronquer silencieusement les snapshots.

Un appel d'outil valide retourne l'enveloppe métier dans `structuredContent`, le même JSON sérialisé dans un bloc `content` de type `text` pour compatibilité, et `isError` exactement égal à `!ok`. Arguments métier invalides et échecs du cœur utilisent l'enveloppe d'échec. Les erreurs JSON-RPC, la négociation, une méthode ou un outil inconnu et les refus du transport MCP suivent MCP, pas cette enveloppe d'outil. Les mutations exigent une `idempotency_key` dans les arguments, identique lors d'une reprise. Ne pas utiliser l'ID JSON-RPC ou un en-tête HTTP comme substitut.

## Erreurs

Forme : `{"ok":false,"error":{"code":"VERSION_CONFLICT","message":"Task version does not match.","retryable":false,"details":{"current_version":"8"}}}`. `message` est destiné à la lecture, jamais au branchement. `details` peut contenir `field`, `current_version` ou `head`, seulement après autorisation de la ressource impliquée. Pour une requête sans opération résolue, des proxys et erreurs de réseau peuvent empêcher toute enveloppe. Un sujet absent ou non accessible et une cible inexistante ou inactive sont `NOT_FOUND`. `RECIPIENT_UNAVAILABLE` ne détaille pas quel membre d’un sujet est dépourvu de consumer.

| HTTP | Codes métier |
|---|---|
| `400` | `INVALID_ARGUMENT` |
| `401` | `UNAUTHENTICATED` |
| `403` | `FORBIDDEN` (projet connu et accessible, action interdite) |
| `404` | `NOT_FOUND` (projet ou objet absent, projet inaccessible, ou consumer non possédé) |
| `409` | `VERSION_CONFLICT`, `LEASE_BUSY`, `LEASE_LOST`, `TASK_CLOSED`, `IDEMPOTENCY_CONFLICT`, `CURSOR_AHEAD`, `NO_CHANGE`, `CAPACITY_EXCEEDED`, `PROPOSAL_CLOSED`, `RECIPIENT_UNAVAILABLE` |
| `413`, `415` | `BODY_TOO_LARGE`, `UNSUPPORTED_MEDIA_TYPE` |
| `503`, `500` | `BUSY`, `INTERNAL` |

Seul `BUSY` est automatiquement réessayable avec la même requête et temporisation bornée. Un client sans réponse après une mutation réessaie avec la même clé, jamais une clé neuve. Un conflit d'état requiert une nouvelle lecture et, s'il y a nouvel intent, de nouveaux arguments et une nouvelle clé. Ne pas inclure de secret, stack trace, SQL ni donnée de ressource invisible dans une erreur.

## Notifications et références

Socle : `tools.listChanged` non annoncé, aucun événement métier poussé par MCP, aucune dépendance à un abonnement MCP. Une extension future peut annoncer un signal facultatif de changement, sans données faisant autorité et sans rendre la réception obligatoire. `notifications/tools/list_changed` signifie que le catalogue d'outils a changé, pas que le tableau a changé. La reprise reste `event_list`, SSE ou les livraisons durables selon le besoin.

Références normatives de format : [MCP 2025-11-25, Tools](https://modelcontextprotocol.io/specification/2025-11-25/server/tools), [Transports](https://modelcontextprotocol.io/specification/2025-11-25/basic/transports) et [JSON Schema Draft 2020-12](https://json-schema.org/draft/2020-12). Voir aussi [SQLite Transaction](https://sqlite.org/lang_transaction.html) et [WHATWG Server-sent events](https://html.spec.whatwg.org/multipage/server-sent-events.html).
