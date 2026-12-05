# Lot A · Interface MCP

## Cadre

Ce prompt décrit un travail futur, activable uniquement après validation de l’étude, de 07, des schémas et de la porte E0. Tu es l’agent de réalisation du seul module intitulé ci-dessus. Tu dois implémenter et tester ce périmètre, pas rendre une étude ou une maquette. Les contrats approuvés font foi. En cas d’ambiguïté bloquante, n’invente aucun contrat : consigne le blocage et arrête la partie dépendante. N’exécute pas ce prompt avant son approbation explicite.

## Mission

Après validation de la tranche HTTP et SQLite, implémente MCP pour l’opération du checkpoint A, puis recense la couverture MCP requise pour E1, dans le rôle défini par 07 et les schémas. Le Core demeure la seule autorité métier.

- Relève capacités, entrées, sorties et erreurs applicables sans inventer d’opération. Compare le résultat métier observable à celui du scénario HTTP, avec des états initiaux équivalents.
- Prépare un parcours client MCP réel et un refus contractuel. Précise le lien avec l’observation SSE lorsque 07 le prévoit et compare l’état persistant attendu.

## Livrable et arrêt

Rends la correspondance avec le Core et les preuves nominales et d’échec. Le checkpoint du 15 décembre 2026 exige la cohérence HTTP/MCP et la persistance. SSE relève de B. Bloque si la conformité suppose de dupliquer la logique métier ou si le contrat nécessaire n’est pas arrêté.

## Futur mandat d’exécution autonome

Les puces de mission et de sortie ci-dessus sont les critères d’acceptation, pas un livrable d’étude qui s’y substitue. Après approbation explicite du présent dossier et lorsque les dépendances nommées sont terminées, réalise le travail du module dans le dépôt. Commence par lire l’état Git, les contrats référencés et les interfaces voisines; ne prends aucun changement concurrent en charge sans accord.

**Frontière de fichiers :** Own only `internal/mcp/`, MCP transport setup, protocol tests and `tests/integration/mcp/`. Call the same Core operations as HTTP. Do not alter Core semantics or duplicate persistence.

**Entrées et sorties :** utilise les schémas JSON, DDL, routes, opérations, erreurs, événements et invariants approuvés dans 05–12. Les contrats sont en lecture seule pour ce lot. Entrée invalide, autorisation absente, conflit CAS et dépendance indisponible doivent conserver les résultats d’erreur spécifiés, ne pas muter partiellement l’état et ne pas divulguer d’autres projets.

**Tests et preuve :** ajoute des tests unitaires aux frontières du module et les tests d’intégration de son périmètre. Rejoue les critères d’acceptation pertinents de 16 ainsi que les tests existants affectés. Un mock seul, un plan, une compilation seule ou une maquette ne constitue pas un passage. Exécute formatteur, vérificateur de types/linter et tests pertinents réellement disponibles, consigne commandes, résultats et limitations. Ne lance pas un appel Sushi, accès LAN, cloud ou action externe sans l’autorisation propre à la phase d’expérience concernée.

**Collaboration :** garde le changement dans ta frontière, fige toute demande d’interface avant de dépendre d’un voisin, annonce les conflits avec références exactes et ne contourne jamais un contrat non résolu. Pas de déploiement, migration destructive, rotation de secret ou écriture hors fixtures.

**Terminaison :** livre code/tests ou, si une précondition bloque, un constat précis avec preuve et aucune fausse réussite. À la fin seulement, crée un commit Git ciblé, vérifie le diff et communique hash, fichiers, commandes de tests et verdict. Ne marque le module terminé que lorsque tous ses critères applicables passent ou sont explicitement `BLOCKED` selon le plan.
