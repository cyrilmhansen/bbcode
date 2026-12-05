# 09. Langage collectif négociable

**But :** évaluer si des agents réduisent l'effort pour s'accorder en créant des conventions explicables. Un label custom n'accorde aucun pouvoir ; l'appel technique et les permissions restent inchangés. De la recherche sur les jeux référentiels montre qu'une coordination efficace peut produire un code ininterprétable hors du jeu ([Lazaridou et al.](https://arxiv.org/abs/1612.07182), [Mu et Goodman, étude sur les généralisations](https://arxiv.org/abs/2106.02668)). Ce sont des précédents et des garde-fous expérimentaux, pas des résultats pour des agents LLM en projet.

| Niveau | Autorité / stabilité | Représentation et portée |
|---|---|---|
| N1, universel | Contrat métier versionné par mainteneurs ; validation côté Core. | Verbes/actions typés, erreurs, identité et état. La chaîne `ready` ne clôt pas une tâche. |
| N2, projet | Glossaire commun validé par les responsables ou l'opérateur. | Termes, noms de domaines, formats, conventions de nommage ; documents et révisions consultables par scope. |
| N3, collaboration | Accord explicite des responsables concernés, visible et révocable. | Alias spécialisés à portée étroite, version et durée bornées ; diagramme ou expansion en clair, aucune macro d'exécution. |

## Objet et résolution

Une convention est une catégorie d'objet versionné du Core, pas un langage exécuté. Voir [modèle](05-domain-model.md) et [outils](07-mcp-contract.md) pour le contrat filaire normatif. Champs métier à préserver pour E3 : périmètre stable (projet/domaine/interface), terme canonique, alias normalisés, définition en langue naturelle, exemple et contre-exemple, responsables, décision d'acceptation, sémantique préexistante éventuelle, révision, entrée en vigueur, échéance et remplacement. Un message utilisant une convention importante référence la révision exacte. Les dates ne remplacent pas la révision ou la séquence.

- Chercher le terme dans la portée explicitement attachée au message. Pour un alias non qualifié, chercher dans la liste des portées applicables issue de la mission. Plusieurs sens actifs distincts : demander une clarification et émettre l'expansion, jamais choisir silencieusement le plus local. Une référence à une convention ancienne reste lisible pour audit, sans permettre une nouvelle mutation fondée sur une convention retirée.
- Normaliser identifiants/alias simples (alphabet ASCII, minuscules pour recherche), garder le texte Unicode et sa forme affichée. Refuser les collisions dans une même portée, imposer une expansion pour toute portée inter-domaines, réserver les noms de l'API. Les termes de glossaire ne décident pas des états de tâche.
- Le jeu initial est volontairement petit : pour un pilote, maximum suggéré de 12 conventions actives par projet, 4 par scope expérimental. Au-delà, fusion, retrait ou décision explicite de l'opérateur. Ne proposer un terme que pour une difficulté répétée et observable. Suivre usages, demandes de clarification et erreurs ; pas d'usage implicite à travers un résumé LLM.

## Cycle de négociation

1. Un agent présente coût actuel, définition, exemple positif et négatif, portée, cas d'ambiguïté et durée d'essai.
2. Un consommateur qui n'a pas écrit le texte fournit une paraphrase et traite un cas inédit. Les responsables touchés valident une révision précise, ou l'opérateur arbitre explicitement. Les brouillons ne sont pas injectés comme conventions actives.
3. Publier version et décision ou motif de refus. À l'entrée en mission, fournir seulement le glossaire applicable, avec références stables. Un nouvel agent passe le même test d'interprétation sur un exemple inédit.
4. À la révision, faire coexister anciens messages et nouveau sens via des identifiants révisés. Retirer via une décision, avec remplacement facultatif. En cas d'incertitude lors d'un handoff/compactage, réhydrater la définition validée plutôt que choisir un sens.

Exemple E2/E3 : `cmp/gap@2` signifie « inventaire incomplet, diff non concluant, produire une preuve de couverture avant validation », pas « fichier supprimé » ni « test autorisé ». Si l'agent comparateur parle au validateur hors de son domaine, il fournit l'expansion en clair ; s'il détecte `gap` sans référence et deux sens possibles, il demande le sens. L'UI montre expansion, provenance et révision au clic. L'interprétation ne déclenche jamais une commande par simple présence du terme.

## Expérience et critère de retrait

C utilise langage explicite et glossaire ordinaire ; D autorise uniquement les conventions spécialisées supplémentaires, avec même surface de commandes et budgets. Rendre visible la négociation elle-même dans la comptabilité. Pour un ensemble réutilisé `n` fois, économie nette estimée en tokens : `n × delta_par_usage − négociation − apprentissages − clarifications − expansions` ; compter prompt réellement injecté, réponses, consultations, compactages et relectures ainsi que le temps humain. Mesurer en double : même contenu explicite ou convention pour distinguer compression et efficacité finale, et test d'arrivée sur une tâche commune, avec des exemples non vus dans le glossaire.

Conserver N3 seulement si amélioration pré-enregistrée sur l'économie nette avec non-dégradation des critères de qualité et de compréhension humaine/agent ([14](14-evaluation.md)). Si l'effet dépend d'un seul agent, d'un acronyme ou d'un échantillon trop petit, noter l'incertitude. Des messages plus courts, des encodages opaques ou une perte de contexte ne sont pas des gains. P0 : pouvoir publier deux variantes de glossaire et observer des clarifications, sans moteur de résolution automatisé nécessaire.
