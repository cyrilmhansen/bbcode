# 04. Architecture candidate et arbitrages

## Décision de travail

Une instance locale de Blackboard sur `skip` porte Go, SQLite sur disque local, une API métier HTTP, un adaptateur MCP, le scheduler, la composition de mission et les projections. Les sessions du harnais et leurs processus peuvent s'exécuter à côté, ou sur un autre hôte sans accès au fichier SQLite. `Yggdrasil` sert seulement les requêtes d'inférence en P0. Tableau 1 est un client Web de projections, servi statiquement par défaut et déployable séparément sans écrire directement en base. Les ports entre modules sont logiques, non des raisons de construire des services.

```mermaid
flowchart LR
    Browser[Tableau 1] -->|HTTP lecture et commandes| API
    API -->|SSE projections| Browser
    subgraph Control[Blackboard sur skip]
        API[API métier] --> Core[Core et invariants]
        MCP[Adaptateur MCP] --> Core
        Core --> DB[(SQLite état et journal)]
        Core --> Projection[Projections déterministes]
        Projection --> API
        Scheduler[Scheduler et budgets] --> Core
        Scheduler --> Context[Context System]
        Context --> Core
        Scheduler --> Adapter[Runtime Adapter]
    end
    Adapter --> Harness[Session persistante du harnais]
    Harness -->|Outils collectifs| MCP
    Harness -->|Outils locaux confinés| Git[Workspace Git]
    Harness -->|API OpenAI compatible| Sushi[Sushi sur Yggdrasil]
    Client[Client externe minimal] --> API
```

Les quatre plans : **individuel** (harness, LLM, historique et workspace individuel), **collectif** (objets et règles du Core), **exécution** (scheduler, contexte assemblé et runtime), **représentation** (projections et intervention). Le Core n'appelle ni LLM, ni harnais, ni interface Web. Aucune opération réseau/LLM à l'intérieur d'une transaction métier. Le scheduler consomme les effets durables, pas les événements éphémères du navigateur.

| Port à stabiliser | Producteur → consommateur | Doit figer avant les lots parallèles |
|---|---|---|
| Domaine et commandes | Core ← API, MCP, scheduler | Principal, projet, validation, CAS, code d'erreur, résultat idempotent, attribution. [05](05-domain-model.md), [07](07-mcp-contract.md). |
| Historique et reprise | Core → scheduler, contextes, UI | Ordre projet, portée de visibilité, curseurs, rétention, rattrapage, annonces après commit. [06](06-event-protocol.md). |
| Participant/Runtime Adapter | scheduler ↔ adaptateur | Capacités et leurs absences, identifiants, cancellation, fences, transitions et observation. [10](10-agent-runtime.md). |
| Context System | assembleur → runtime | Constitution propriétaire, données non fiables, dossier de mission portable, révisions et budgets. [08](08-context-management.md). |
| Projections/UI | API → Tableau 1 | Instantané cohérent, delta borné/invalidations, provenance et opérations d'intervention réutilisant le Core. [11](11-web-interface.md). |
| Télémétrie | harnais, moteur, ressources → évaluation | Noms et unités observés, horloge, corrélations, valeurs absentes, rétention. [14](14-evaluation.md). |

**Scénario critique.** Une édition de contrat est validée à sa révision attendue, les lignes métier et de journal sont commitées dans la même transaction, une projection voit la nouvelle révision et le scheduler marque un réveil éligible. Si la notification disparaît, le curseur permet de relire. Le nouveau tour reçoit les références et différences utiles, pas tout l'historique. Un second éditeur avec une révision obsolète reçoit un conflit, relit la nouvelle version et repropose. Une action Git n'est jamais présentée comme atomique avec SQLite : l'identifiant de commit et la réconciliation (absence, branche déplacée, changement non commité) font partie de la validation.

## Choix, inconnues et portes de sortie

| Choix | Connu / supposé | Incertitude et test | Repli ou report |
|---|---|---|---|
| SQLite local, écrivain sérialisé par processus, WAL | Transactions et instantanés SQLite ; l'échelle P0 paraît faible. Les lecteurs utilisent des transactions courtes. | Mesurer P99 commit avec plusieurs agents, SSE clients lents et sauvegarde ; forcer crash, tester restauration ARM64. | Limiter les projections et écritures métriques ; n'examiner PostgreSQL qu'après échec persistant ou besoin réel de plusieurs écrivains sur hôtes distincts. |
| État courant + révisions + journal transactionnel | Suffit en principe pour reprises, audit et causalité ; pas de replay général des mutations depuis des événements incomplets. | Prouver atomicité, rattrapage et reconstitution historique bornée sur types pris en charge. | CRUD/audit seul trop faible pour réveil fiable sans équivalent d'outbox ; event sourcing intégral reporté si reconstruire arbitrairement l'état devient une exigence mesurée. |
| Jcode en premier, Pi de repli, pas de fork | L'inférence réelle est attestée par l'utilisateur. L'API persistante est plus prometteuse qu'un `jcode run` par message. | E0 vérifie requête réelle, maîtrise des injections, outils à trois niveaux, session, MCP, annulation et cache. | Tester Pi sur mêmes portes si une propriété essentielle est absente, pas pour un affichage secondaire. Patch amont ciblé seulement si besoin démontré ; pas de fork P0. |
| HTTP métier + MCP Tools, SSE pour navigateur | Les protocoles ont des responsabilités différentes ; TCP ou SSE ne garantit ni traitement ni réveil LLM. | Interopérer sur la révision effectivement négociée ; simulation de langages clients et perte de signal. | stdio vers service HTTP local si HTTP MCP du harnais non qualifié ; polling déterministe de rattrapage sans LLM, pas de WebSocket obligatoire. |
| Git pour les sources et artefacts volumineux | Les worktrees séparent les espaces de modification et partagent des métadonnées ; ce n'est pas un confinement. | Tester permissions fichier/refs, restauration depuis SHA, branches protégées et prévention d'écrasements. | Worktrees pour des pairs autorisés au même dépôt ; clones/identités séparées en cas de frontière d'accès. Aucun push automatique forcé. |
| Go + SQL explicite | Go et son serveur HTTP évitent un runtime côté service, SQLite ne demande pas de serveur additionnel. Un pilote CGo-free facilite les cibles. | Épingler SDK MCP et pilote après E0, mesurer build binaire natif, taille, WAL/recovery et mémoire. | `modernc.org/sqlite` candidat de référence ; pilote CGo si nécessaire et paquet reproductible. Éviter ORM, Docker obligatoire, broker et JS lourd. |

Sources primaires : [WAL SQLite](https://sqlite.org/wal.html), [pilote SQLite CGo-free](https://pkg.go.dev/modernc.org/sqlite), [git worktree](https://git-scm.com/docs/git-worktree), [SDK Go MCP](https://github.com/modelcontextprotocol/go-sdk). Vérifier au gel la version SQLite embarquée, les correctifs WAL, la compatibilité des architectures et la version de Go exigée par les bibliothèques. WAL n'est pas un mécanisme de base partagée sur réseau.

## Hébergement et frontières opérationnelles

P0 : API métier et Tableau 1 en boucle locale sur `skip` ; seuls les processus autorisés atteignent Sushi sur le segment de confiance, avec ACL et chemin d'administration séparés. Pas d'agent cloud ni d'accès distant au SQLite. Les baux et l'état métier persistent sur `skip`, les caches d'inférence restent sur Yggdrasil. Si Yggdrasil disparaît, continuer à lire le tableau, mettre en file bornée et suspendre les nouveaux tours ; ne pas réaffecter en boucle.

Pilote ROCK 5B+ : déplacer le processus de contrôle et restaurer SQLite sur stockage durable local, conserver les workspaces et runners sur skip ; exposer uniquement des interfaces authentifiées derrière un lien chiffré. Mesurer RAM, P95 des lectures, écriture/heure, restauration, fonctionnement sans Yggdrasil et coût des sauvegardes avant migration. Les clients distants n'accèdent jamais à un socket administratif du harnais par défaut.

**Motifs de rejet ou de réduction :** aucune voie sans fork n'établit isolation et reprise, la charge de coordination dépasse les gains mesurés, l'instance centrale ne tient pas le débit de collaboration sans blocages sensibles, la fenêtre et le cache ne permettent pas les tours projet à la concurrence cible, ou la supervision n'aide pas l'humain. Réponses distinctes : réduire ou changer de harnais ; revenir à un agent avec tableau ; simplifier les écritures ; réduire concurrence/contexte ; refaire la projection. Aucune de ces observations ne justifie d'ajouter mécaniquement des microservices.
