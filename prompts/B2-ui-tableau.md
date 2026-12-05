# Lot B · UI et projections du Tableau 1

## Cadre

Ce prompt décrit un travail futur, activable uniquement après validation de l’étude, de 07, des schémas et de la porte E0. Tu es l’agent de réalisation du seul module intitulé ci-dessus. Tu dois implémenter et tester ce périmètre, pas rendre une étude ou une maquette. Les contrats approuvés font foi. En cas d’ambiguïté bloquante, n’invente aucun contrat : consigne le blocage et arrête la partie dépendante. N’exécute pas ce prompt avant son approbation explicite. Références : [07](../07-mcp-contract.md), [11](../11-web-interface.md), [16](../16-acceptance-tests.md).

## Mission

Implémente le Tableau 1 sur le changement réel du checkpoint A. Décris une UI locale et statique : projet actif, tâches, détail, journal, provenance et état de synchronisation. Le navigateur n’accède ni à SQLite ni au harnais et n’invente aucun état métier.

- Relie snapshot HTTP autorisé, curseur et application SSE. Teste rattrapage, relivraison, déconnexion, curseur incompatible et changement de projet ou de droits. Aucune réponse tardive ne doit repeupler une vue purgée.
- Prévois une intervention humaine limitée : en P0, montrer l’action attribuée déclenchée par une surface autorisée. Une mutation dans le navigateur n’entre que dans le niveau prévu par 11, si le Core la prend en charge. Montre confirmation serveur ou refus, conflit de version et arrêt non vérifié si applicable. Aucun succès optimiste ni bouton factice.

## Livrable et arrêt

Rends la matrice vues, projections, droits et preuves avec critères clavier, état périmé, non-divulgation et reprise sans doublon. Le checkpoint B n’est pas une recette E1. Une maquette ne prouve ni l’effet métier ni la reprise.

## Futur mandat d’exécution autonome

Les puces de mission et de sortie ci-dessus sont les critères d’acceptation, pas un livrable d’étude qui s’y substitue. Après approbation explicite du présent dossier et lorsque les dépendances nommées sont terminées, réalise le travail du module dans le dépôt. Commence par lire l’état Git, les contrats référencés et les interfaces voisines; ne prends aucun changement concurrent en charge sans accord.

**Frontière de fichiers :** Own only `web/` static assets and browser tests. Use only approved same-origin HTTP/SSE contracts. Do not introduce a frontend build framework, server-side projection or mutation endpoint.

**Entrées et sorties :** utilise les schémas JSON, DDL, routes, opérations, erreurs, événements et invariants approuvés dans 05–12. Les contrats sont en lecture seule pour ce lot. Entrée invalide, autorisation absente, conflit CAS et dépendance indisponible doivent conserver les résultats d’erreur spécifiés, ne pas muter partiellement l’état et ne pas divulguer d’autres projets.

**Tests et preuve :** ajoute des tests unitaires aux frontières du module et les tests d’intégration de son périmètre. Rejoue les critères d’acceptation pertinents de 16 ainsi que les tests existants affectés. Un mock seul, un plan, une compilation seule ou une maquette ne constitue pas un passage. Exécute formatteur, vérificateur de types/linter et tests pertinents réellement disponibles, consigne commandes, résultats et limitations. Ne lance pas un appel Sushi, accès LAN, cloud ou action externe sans l’autorisation propre à la phase d’expérience concernée.

**Collaboration :** garde le changement dans ta frontière, fige toute demande d’interface avant de dépendre d’un voisin, annonce les conflits avec références exactes et ne contourne jamais un contrat non résolu. Pas de déploiement, migration destructive, rotation de secret ou écriture hors fixtures.

**Terminaison :** livre code/tests ou, si une précondition bloque, un constat précis avec preuve et aucune fausse réussite. À la fin seulement, crée un commit Git ciblé, vérifie le diff et communique hash, fichiers, commandes de tests et verdict. Ne marque le module terminé que lorsque tous ses critères applicables passent ou sont explicitement `BLOCKED` selon le plan.
