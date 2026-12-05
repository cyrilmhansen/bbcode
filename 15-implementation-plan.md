# 15. Plan de mise en œuvre Blackboard Lab

Document d’étude daté du **5 décembre 2026**. Il organise le travail futur, sans livrer de code. Le workspace est vierge au démarrage. Les modules et les dates ci-dessous expriment un ordre d’exécution et des échéances, pas un état d’avancement.

## Références et décisions

- Le document **07** et les **schémas** du projet font foi pour les routes, les opérations, les événements, les structures et les erreurs. Tant qu’ils ne sont pas publiés, ces éléments restent à confirmer. Un écart ou une ambiguïté bloque la partie concernée et fait l’objet d’une décision dans la référence source. Aucun lot ne comble le manque par un contrat local.
- **E0 précède le Core.** Il doit établir si Jcode en mode persistant peut porter un enchaînement réel de tours sans perte ou confusion d’état. Pi est le repli, évalué avec la même grille, pas un second moteur à maintenir.
- Le **Core** est en Go avec SQLite et porte la logique métier ainsi que l’interface HTTP métier. MCP et SSE sont des interfaces adossées au même Core, pas des sources de vérité ou des moteurs métier supplémentaires.
- Si le harnais ne permet pas de mesurer ou contrôler le coût, on impose un **budget par tour** en dehors du harnais sur les dimensions observables (temps, appels et volume de travail si mesurables). Le seuil, sa méthode de mesure et l’action à dépassement sont convenus en E0 avant l’essai. Le coût financier ou les jetons non observables restent inconnus. Le dépassement arrête le tour, ne relance pas en boucle et laisse un résultat explicite. Si l’arrêt effectif n’est pas maîtrisable, le candidat ne passe pas E0.
- **E2** est un candidat CLI d’inventaire de dossiers et de manifestes en lecture seule. Reprendre le protocole métier de 13 et les oracles de 16, puis vérifier leur cohérence avec les schémas applicables. E2 est un livrable d’expérience séparé du produit Core, pas une nouvelle surface du Core. Son rattachement à la livraison dépend de la preuve P0 et de la disponibilité des contrats qui le concernent.

## Priorités et tranches verticales

| Lot | Priorité et tranche | Preuve de sortie | Prompts |
| --- | --- | --- | --- |
| 0 | P0. Rendre les références exploitables et franchir E0 avant tout démarrage Core. | Matrice des décisions bloquantes, traces de tours et décision Jcode, Pi ou arrêt. | [Contrats](prompts/00-contrats.md), [E0](prompts/01-e0-harnais.md) |
| A | P0. Core Go/SQLite, HTTP métier et MCP. | Checkpoint sur une opération contractuelle : nominal et refus, cohérence HTTP/MCP et relecture après redémarrage. Compléter ensuite les capacités métier E1. | [Core et SQLite](prompts/A1-core-sqlite.md), [HTTP métier](prompts/A2-http-metier.md), [MCP](prompts/A3-mcp.md) |
| B | P0. Tableau 1 : SSE, UI et projections, intervention humaine limitée aux surfaces autorisées. | Sur changement réel : projection et provenance à jour, perte de connexion et reprise, refus visibles, aucune mutation navigateur hors contrat. | [SSE](prompts/B1-sse.md), [UI](prompts/B2-ui-tableau.md) |
| C | P0. Runtime Adapter et Scheduler, plus Context System, avec le seul harnais qualifié E0. ACP optionnel, hors chemin critique et reporté. | Tour réel borné, réveil après livraison, isolation, reprise ou état terminal explicite, contexte autorisé et traçable. | [Runtime et scheduler](prompts/C1-runtime-scheduler.md), [Contexte](prompts/C2-context-system.md) |
| D | Intégration, durcissement et validation P0 sur A, B et C. D2 traite séparément le CLI E2, conditionnel pour P0. | Recette E1 complète en environnement propre et décision motivée. Si E2 est retenu, preuve CLI distincte selon 13 et 16. | [Durcissement](prompts/D1-durcissement.md), [E2](prompts/D2-e2-inventaire.md), [Intégration](prompts/I1-integration.md), [Validation](prompts/V1-validation.md) |

Une opération métier est un **CHECKPOINT** de câblage, pas la recette, ni une limite du périmètre. La tranche nommée P0 dans le catalogue de 07 est un sous-ensemble contractuel, pas le critère de sortie P0 de ce plan. Compléter le contrat v1 requis par E1 avant de déclarer cette sortie.

## Calendrier du 5 au 31 décembre 2026 inclus

Les plages sont des dates civiles inclusives. Les échéances sont des points de décision, non des permissions de sauter un contrôle.

| Dates | Travail et décision |
| --- | --- |
| **5 décembre** | Inventorier l’état de 07 et des schémas, identifier les blocages et préparer la grille E0. Aucun travail Core. |
| **6 au 8 décembre** | E0 sur Jcode persistant. Le 8, retenir Jcode s’il passe, sinon activer Pi. |
| **9 au 10 décembre** | Confirmer Jcode retenu ou exécuter la grille sur Pi. Le 10, décision E0 et vérification des contrats minimums pour A. Sans les deux, suspendre A. |
| **11 au 15 décembre** | Lot A. Le 15, CHECKPOINT sur une opération de bout en bout : HTTP, MCP et persistance. Poursuivre la couverture métier E1. |
| **16 au 20 décembre** | Lot B, Tableau 1 sur le changement du CHECKPOINT : projection, SSE et intervention bornée. Première intégration A/B. Le 20, couper les ajouts non P0 si le checkpoint ne passe pas. |
| **21 au 23 décembre** | Lot C, Runtime Adapter, Scheduler et Context System. Le 23, contrôler réveil, contexte du tour, limites et reprise. ACP reste hors chemin critique. |
| **24 au 27 décembre** | Lot D, intégration A/B/C et durcissement de la recette E1. D2 (E2) seulement si ses contrats et sa capacité sont disponibles sans détourner du P0. |
| **28 au 29 décembre** | Intégration complète sur environnement propre. Geler le périmètre le 29, n’accepter ensuite que les corrections bloquantes. |
| **30 décembre** | Validation indépendante du déroulé d’intégration, décision provisoire et ultime fenêtre de correction ciblée. |
| **31 décembre** | Rejouer les contrôles affectés et rendre la décision finale avant la fin de journée. Ne pas prolonger implicitement le calendrier. |

## Réduction de périmètre et critères d’arrêt

1. Garder un seul harnais validé. Reporter ACP, écrans et opérations hors E1 et optimisations non exigées. Ne pas supprimer le réveil, la reprise ou les autres capacités requises par la recette E1.
2. Sortir E2 avant de compromettre le P0. S’il est requis par une décision faisant foi, ne pas le déclarer facultatif pour forcer une livraison. Signaler l’écart et décider en conséquence.
3. Un contrat absent arrête l’implémentation qui en dépend, pas la préparation des scénarios ni l’étude des autres surfaces. Si la porte du 10 est manquée, aucune compression ne permet de commencer le Core avant E0. Une reprise exige des preuves et un replan explicite dans la fenêtre restante.
4. Ne pas remplacer un résultat bout en bout par un mock. Arrêter ou isoler la tranche à la première perte d’état, incohérence entre surfaces, action hors budget non interrompue, ou régression P0. Documenter le déclencheur, l’impact, la preuve et la condition de reprise.
5. Le 31, prononcer la **sortie P0** seulement si E0 est concluant et si la **recette E1 complète** passe sur environnement propre : documents versionnés avec CAS et refus des écritures périmées, messages dirigés et livraisons, propositions et résolution, réveil et tours bornés, reprise après interruption sans double effet, projection et provenance autorisées au Tableau 1. Exiger AC-00 à AC-07 selon 16 et le scénario de supervision non intrusive de 13, avec rapport structuré, preuves visibles et absence de remédiation. Les portes de lots ne remplacent pas cette recette. Distinguer aptitude technique et conclusions expérimentales, évaluées selon 14.
6. **MVP** n’est pas synonyme de sortie P0. Selon le [README](README.md), il faut en plus les fonctions E2 validées et réutilisées sur un projet réel, un harnais qualifié, un package local et une restauration vérifiée. Le CLI E2 seul n’atteste pas cette réutilisation. Si la recette P0 échoue, rendre un PoC seulement s’il est démontré, sinon un bilan d’étude. Si P0 passe sans preuves MVP, annoncer la sortie P0 sans étiquette MVP. Dans chaque cas, consigner preuves, écarts et condition de reprise.
