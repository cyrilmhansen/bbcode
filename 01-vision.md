# 01. Vision et régime de preuve

**Blackboard Lab, étude v3, 5 décembre 2026.** Ce dossier propose des décisions réversibles et des contrats candidats. Rien n'autorise à commencer leur réalisation avant approbation de l'étude et du protocole. Les déclinaisons P0, P1 et P2 désignent des résultats à obtenir, pas des versions acquises.

## Le problème

Des agents qui travaillent séparément peuvent produire beaucoup de texte sans mettre le projet en état d'avancer. Les informations importantes doivent être adressables, révisables, rattachées à leurs preuves et visibles sans reconstituer les conversations. Un agent reçoit une mission et un petit ensemble de changements pertinents. Un autre peut reprendre cette mission à partir d'un contrat, d'une révision et de résultats de tests. L'humain peut répondre à trois questions : qu'est-ce qui est accepté, qui peut agir maintenant, et sur quelles preuves ?

**Abstractions structurantes :** projet et frontières de permissions ; identité stable, exécution et session distinctes ; objet mutable par révisions ; message intentionnel distinct du changement observé ; journal causal ordonné par projet ; revendication et responsabilité à durée bornée ; contexte individuel séparé du tableau ; projection reproductible distincte de l'état métier. Une tâche devient terminée par une transition autorisée, pas par un message « terminé ». Une décision publiée n'est pas forcément vraie, et un test passé est une observation aux conditions documentées.

## Infrastructure et éléments observés

| Élément | Déclaration de départ | Ce qu'elle n'établit pas |
|---|---|---|
| `Yggdrasil` | Mac Studio M2 Ultra, 64 Go unifiés. Sushi 1.9.2, `beamster/Qwen4-35B-A3B-Sushi-STQ-4bpw`, KV8, MTP et batched decode ; 6 Gio RAM + 100 Gio SSD de cache configurés, contexte serveur autour de 1 M ; API de confiance locale `http://192.168.1.188:12345/v1`. | Ni capacité pour huit contextes de 350 k, ni garde-fou de concurrence, ni persistance opérationnelle des sessions. |
| Mesures utilisateur | 32 questions MATH-500 difficiles, sans Loop et avec MTP : 94,5 / 110,4 / 133 tokens/s agrégés pour 1 / 4 / 8 requêtes ; 32 / 32 / 31 réussites sur 32 ; pointes de 120 à 190 tokens/s, environ 22,4 Gio à 8 requêtes courtes. | Ni généralisation mathématique, ni résultat sur tâches logicielles longues, ni garantie que le gain en débit réduit la durée totale. |
| `skip` | Jcode v1.4.0, profil Sushi 350 k. Utilisateur : inférence locale, streaming/thinking disponible, Bash, lecture, multiples appels et cache entre tours observés. `auth-test` renvoie 401 malgré une exécution réelle fonctionnelle. | Ni contrôle de la requête système finale, ni MCP isolé, ni annulation, ni coût ou exactitude des métriques. Ne pas traiter le 401 seul comme verdict. |
| Suite | ROCK 5B+ ARM64, autres Linux et cloud optionnel. | Pas de dépendance à ces machines pour P0. Aucun envoi cloud par défaut. |

Une session de harnais persistée n'est pas une génération. Compter séparément les agents logiques, les sessions attachées/actives, les tours admis, les générations concurrentes réellement observées et les outils en vol. L'objectif de 4 à 8 générations simultanées est une cible à mesurer sous charge, non un minimum de recette P0. Priorité à l'obtention de travail vérifié plutôt qu'à l'occupation GPU.

## Hypothèses et résultats qui les fragiliseraient

| Hypothèse | Prédiction opérationnelle | Contre-observation à rechercher |
|---|---|---|
| H1. Convergence de modèles locaux | Des équipes locales C passent des tâches nouvelles à dépendances, avec itérations et preuves. | À budgets comparables elles ne convergent pas ou restent inférieures à un seul agent sur les tâches visées. |
| H2. Représentation explicite | C réduit erreurs d'interface, retravail ou temps de diagnostic par rapport à B avec mêmes agents et budget. | C augmente les formalités sans gain de qualité ni de traçabilité, y compris au remplacement d'un agent. |
| H3. Effet harnais et validation | À modèle fixe, modifier outils ou validation infléchit la qualité de façon reproductible ; comparer avec un changement de modèle séparé. | L'écart reste faible au regard du changement de modèle contrôlé, ou le « gain » vient seulement d'un budget supérieur. |
| H4. Conventions négociées | D amortit négociation et apprentissage, réduit les tokens nets sans perte de sens ni de qualité. | Réutilisation trop rare, ambiguïtés ou nouveaux arrivants plus lents, ou coût total supérieur à C. |
| H5. Supervision humaine | Tableau 1 permet de diagnostiquer et corriger plus vite qu'un équivalent journal + conversations, à informations contrôlées. | L'humain formule autant d'erreurs ou met plus de temps, notamment sur statut déclaré et preuves. |
| H6. Indépendance | Une mission change de harnais ou d'hôte sans migrer la base privée du harnais. | Dépendance irréductible à la dernière conversation, à des extensions ou à une identité fournisseur. Cela ne valide pas en soi toute notion de souveraineté. |
| H7. Préfixes et deltas | À information et qualité comparables, moins de tokens recalculés et gain significatif de prefill/latence. | Les injections réelles déplacent le préfixe, la pression annule les gains ou le delta dégrade le résultat. |
| H8. Escalade ciblée | Sur blocages prédéfinis, le mix résout davantage pour le coût total accepté, sans fuite de données. | Pas de gain face à la stratégie locale et au recours distant de référence, ou coût/risque hors enveloppe. |

Voir [évaluation](14-evaluation.md) pour les plans d'ablation, les unités de répétition et les seuils à geler. En cas d'échantillon insuffisant, conclure « indéterminé », pas « démontré ».

## Horizons et non-objectifs

- **P0.** Deux agents pour E0, trois pour E1 ; un seul contrôle local, messages et documents versionnés, conflit et réveil démontrables, reprise et projection simple. Un seul harnais réellement qualifié suffit. Cibles Linux AMD64 pour le contrôle et macOS ARM64 pour l'inférence.
- **P1.** Usage logiciel régulier, une cohorte E2 de six à huit agents logiques, espaces de travail isolés, maintenance et restauration, contexte différentiel, enveloppes réelles. Un pilote peut précéder la validation à cette taille.
- **P2.** E3, langage spécialisé, comparaison multi-harnais et cloud, migration d'exécution/hôte, stratégies de scheduling et expérience comparative étendue.
- **Hors périmètre :** nouveau harnais complet, consensus entre serveurs, contrôle distribué actif-actif, graphes universels, mémoire vectorielle obligatoire, évaluation par chaînes de pensée privées, fonctionnement exposé au public, automatisation offensive et intervention automatique irréversible.
