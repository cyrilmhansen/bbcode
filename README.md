# Blackboard Lab

**Dossier d'étude v3, 5 décembre 2026. Statut : proposé pour validation, aucune implémentation.**

Blackboard rend le travail collectif explicite : un projet contient des tâches, des documents versionnés, des messages et des décisions. Les modèles et harnais travaillent sur une partie de cet état sans en devenir propriétaires. Tableau 1 en montre l'évolution et permet à l'opérateur d'intervenir. Les mesures utilisateur sur Sushi justifient d'essayer plusieurs agents locaux, pas de supposer que six à huit longues sessions seront efficaces.

## Décision proposée

**Commencer par E0, pas par le Core.** Un fixture MCP d'échange et deux sessions persistantes sur `skip` avec inférence sur `Yggdrasil` suffisent à décider si Jcode v1.4.0 est intégrable sans fork. Examiner la requête réellement transmise et tester la frontière d'exécution. Si E0 passe, construire une tranche verticale avec Core Go/SQLite, journal transactionnel, HTTP métier, adaptateur MCP, ordonnancement borné et Tableau 1 en lecture via HTTP/SSE. Si Jcode échoue sur une exigence bloquante, soumettre Pi aux mêmes portes. Garder ACP, cloud et vocabulaire spécialisé hors du chemin critique.

| Question de décision | Réponse et condition |
|---|---|
| Plus petit incrément utile ? | Deux identités et deux sessions isolées, un aller-retour MCP, un réveil piloté, un redémarrage/reprise, une capture de prompt et cache. Faire aussi un refus négatif en environnement jetable. |
| Vérifier Jcode en premier ? | L'override système jusqu'au payload réel, les injections ultérieures, MCP par identité, contrôle de catalogue et de dispatch, désactivation natives/mémoire, multi-tour persistant, événements structurés, annulation et reprise. La visibilité des métriques et le compactage explicite sont discriminants pour P1, pas des excuses pour ajouter un fork à P0. Voir [03](03-feasibility.md). |
| Quand Pi plutôt que Jcode ? | Si son SDK persisté et son outil de garde donnent, avec Sushi, un contrôle effectif que Jcode n'atteint pas sans fork, sans perdre les invariants d'identité, de reprise et de sécurité. Ni modèle ni protocole métier ne changent. |
| Nécessaire / réutilisable ? | Un Core, un stockage local, un journal, un adaptateur d'outils, un driver de session, contexte minimal, scheduler et projection. Réutiliser harnais, Git, SDK MCP, SQLite, HTTP/SSE ; ne pas réécrire outils de fichiers, modèle ni base de sessions. |
| À figer ? | Principal et scopes, enveloppe commande/réponse, objet+révision, CAS, idempotence, journal/cursors, atomicité du réveil, capacités Runtime et reprises, limites des projections. |
| À reporter ? | Fork, ACP production, event sourcing intégral, cluster, embeddings, dashboard complexe, synthèse automatique, recherche sur langage et ordonnanceur fin. |
| Résultats invalidants ? | Fuite de contexte ou identité entre projets, outil interdit exécuté, reprise non réconciliable, notifications perdues sans rattrapage, conflits perdus ou coût de coordination supérieur à la valeur observée. Mode dégradé seulement s'il conserve les invariants et n'est pas présenté comme équivalent. |
| Démo en 20 s ? | Deux versions d'un contrat, conflit visible, proposition corrigée, validation et réveil du bon agent, avec résultat vérifié. Afficher des traces E1 et expliciter toute accélération. Aucun simulacre de résultat avant essai. |
| Mesurer la valeur propre du collectif ? | B versus C à équipes, budgets et outils comparables. A donne la référence mono-agent ; D isole le langage négocié. Mesurer séparément parallélisme, qualité objective, coût complet et compréhension humaine. |
| MVP sans plateforme disproportionnée ? | Ne livrer que les fonctions E2 réutilisées sur un projet réel, un harnais qualifié, package local et restauration vérifiée. Le 31 décembre 2026 est une cible conditionnelle : si E0/E1 dérapent, livrer PoC solide plutôt qu'un faux MVP. |

## Parcours de lecture et contrat

| Étape | Documents |
|---|---|
| Mandat et sources | [01 Vision](01-vision.md) · [02 Existant](02-existing-systems.md) · [03 Faisabilité](03-feasibility.md) |
| Conception | [04 Architecture](04-architecture.md) · [05 Domaine](05-domain-model.md) · [06 Événements](06-event-protocol.md) · [07 MCP/HTTP](07-mcp-contract.md) · [schémas](schemas/) · [ADR](adr/README.md) · [diagrammes](diagrams/README.md) |
| Composants | [08 Contextes](08-context-management.md) · [09 Langage](09-collective-language.md) · [10 Runtime](10-agent-runtime.md) · [11 Tableau 1](11-web-interface.md) · [12 Sécurité](12-security.md) |
| Preuves et réalisation | [13 Expériences](13-experiment.md) · [14 Évaluation](14-evaluation.md) · [15 Réalisation](15-implementation-plan.md) · [16 Recette](16-acceptance-tests.md) · [prompts](prompts/) |

Les schémas sont des **spécifications candidates**, pas des migrations à exécuter. Distinguer preuves statiques dans les sources, observations rapportées par l'utilisateur, et critères d'expériences à venir. En cas d'écart, documenter d'abord la résolution dans le dossier, revoir les schémas et leurs exemples, puis regeler les interfaces avant délégation. Ne jamais présenter la conformité documentaire comme une qualification de Sushi ou d'un harnais.
