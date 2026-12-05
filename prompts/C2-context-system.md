# Lot C · Context System

## Cadre

Ce prompt décrit un travail futur, activable uniquement après validation de l’étude, de 07, des schémas et de la porte E0. Tu es l’agent de réalisation du seul module intitulé ci-dessus. Tu dois implémenter et tester ce périmètre, pas rendre une étude ou une maquette. Les contrats approuvés font foi. En cas d’ambiguïté bloquante, n’invente aucun contrat : consigne le blocage et arrête la partie dépendante. N’exécute pas ce prompt avant son approbation explicite. Références : [05](../05-domain-model.md), [07](../07-mcp-contract.md), [08](../08-context-management.md), [10](../10-agent-runtime.md), [13](../13-experiment.md).

## Mission

Implémente l’assemblage de contexte pour un tour E1 à partir d’un instantané autorisé. Choisis et fige le profil selon 08 et les besoins d’E1, sans présumer que le harnais rend toute sa mémoire observable.

- Distingue politique de confiance et données de mission. Sélectionne les versions de documents, messages dirigés, propositions et preuves pertinentes selon visibilité et budget. Consigne les entrées réellement remises dans un manifeste durable avant lancement, avec versions, borne du journal, empreinte et omissions. Un dépassement obligatoire entraîne un refus explicite.
- Prépare la reprise à partir des sources durables et d’une mission portable, sans ériger la mémoire privée en autorité. Réévalue les droits à la remise et à la reprise. Vérifie référence obsolète, révocation, isolation intermission et entrée non fiable qui se présente comme une instruction. Si une session native peut encore voir des entrées interdites, ne la réutilise pas.

## Livrable et arrêt

Rends la matrice entrée, version, autorisation, traitement et preuve, avec scénarios nominal, refus et reprise. Une référence opaque ne confère pas d’accès. Une estimation ou un état natif non observable ne vaut pas une preuve d’inclusion.

## Futur mandat d’exécution autonome

Les puces de mission et de sortie ci-dessus sont les critères d’acceptation, pas un livrable d’étude qui s’y substitue. Après approbation explicite du présent dossier et lorsque les dépendances nommées sont terminées, réalise le travail du module dans le dépôt. Commence par lire l’état Git, les contrats référencés et les interfaces voisines; ne prends aucun changement concurrent en charge sans accord.

**Frontière de fichiers :** Own only `internal/contextsys/` and its tests. Consume authorized Core projections and emit the approved durable context manifest. Do not edit prompts, Core policy, or native harness history.

**Entrées et sorties :** utilise les schémas JSON, DDL, routes, opérations, erreurs, événements et invariants approuvés dans 05–12. Les contrats sont en lecture seule pour ce lot. Entrée invalide, autorisation absente, conflit CAS et dépendance indisponible doivent conserver les résultats d’erreur spécifiés, ne pas muter partiellement l’état et ne pas divulguer d’autres projets.

**Tests et preuve :** ajoute des tests unitaires aux frontières du module et les tests d’intégration de son périmètre. Rejoue les critères d’acceptation pertinents de 16 ainsi que les tests existants affectés. Un mock seul, un plan, une compilation seule ou une maquette ne constitue pas un passage. Exécute formatteur, vérificateur de types/linter et tests pertinents réellement disponibles, consigne commandes, résultats et limitations. Ne lance pas un appel Sushi, accès LAN, cloud ou action externe sans l’autorisation propre à la phase d’expérience concernée.

**Collaboration :** garde le changement dans ta frontière, fige toute demande d’interface avant de dépendre d’un voisin, annonce les conflits avec références exactes et ne contourne jamais un contrat non résolu. Pas de déploiement, migration destructive, rotation de secret ou écriture hors fixtures.

**Terminaison :** livre code/tests ou, si une précondition bloque, un constat précis avec preuve et aucune fausse réussite. À la fin seulement, crée un commit Git ciblé, vérifie le diff et communique hash, fichiers, commandes de tests et verdict. Ne marque le module terminé que lorsque tous ses critères applicables passent ou sont explicitement `BLOCKED` selon le plan.
