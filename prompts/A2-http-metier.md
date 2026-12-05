# Lot A · Interface HTTP métier

## Cadre

Ce prompt décrit un travail futur, activable uniquement après validation de l’étude, de 07, des schémas et de la porte E0. Tu es l’agent de réalisation du seul module intitulé ci-dessus. Tu dois implémenter et tester ce périmètre, pas rendre une étude ou une maquette. Les contrats approuvés font foi. En cas d’ambiguïté bloquante, n’invente aucun contrat : consigne le blocage et arrête la partie dépendante. N’exécute pas ce prompt avant son approbation explicite.

## Mission

Après E0 et confirmation des contrats minimums, implémente l’interface HTTP métier de l’opération de checkpoint retenue dans 07, puis identifie la couverture HTTP requise pour E1. La logique métier et la persistance restent dans le Core Go et SQLite.

- Relève depuis les références l’entrée, les validations applicables, le résultat et les catégories d’erreur. Attribue clairement les responsabilités entre adaptateur HTTP et Core.
- Prépare des assertions côté client pour le nominal et un refus défini par les références, puis une relecture après redémarrage. Prévois de vérifier l’absence de mutation en cas de refus.

## Livrable et arrêt

Rends une table assertion, référence, observation attendue et preuve à collecter. Le checkpoint doit passer de l’entrée réelle à la persistance le 15 décembre 2026. Si un contrat nécessaire manque, ne crée aucune route provisoire et marque le scénario bloqué.

## Futur mandat d’exécution autonome

Les puces de mission et de sortie ci-dessus sont les critères d’acceptation, pas un livrable d’étude qui s’y substitue. Après approbation explicite du présent dossier et lorsque les dépendances nommées sont terminées, réalise le travail du module dans le dépôt. Commence par lire l’état Git, les contrats référencés et les interfaces voisines; ne prends aucun changement concurrent en charge sans accord.

**Frontière de fichiers :** Own only `internal/httpapi/` operation handlers and `tests/integration/httpapi/`. Delegate transaction semantics to A1 Core. Do not add operations or change envelope/schema.

**Entrées et sorties :** utilise les schémas JSON, DDL, routes, opérations, erreurs, événements et invariants approuvés dans 05–12. Les contrats sont en lecture seule pour ce lot. Entrée invalide, autorisation absente, conflit CAS et dépendance indisponible doivent conserver les résultats d’erreur spécifiés, ne pas muter partiellement l’état et ne pas divulguer d’autres projets.

**Tests et preuve :** ajoute des tests unitaires aux frontières du module et les tests d’intégration de son périmètre. Rejoue les critères d’acceptation pertinents de 16 ainsi que les tests existants affectés. Un mock seul, un plan, une compilation seule ou une maquette ne constitue pas un passage. Exécute formatteur, vérificateur de types/linter et tests pertinents réellement disponibles, consigne commandes, résultats et limitations. Ne lance pas un appel Sushi, accès LAN, cloud ou action externe sans l’autorisation propre à la phase d’expérience concernée.

**Collaboration :** garde le changement dans ta frontière, fige toute demande d’interface avant de dépendre d’un voisin, annonce les conflits avec références exactes et ne contourne jamais un contrat non résolu. Pas de déploiement, migration destructive, rotation de secret ou écriture hors fixtures.

**Terminaison :** livre code/tests ou, si une précondition bloque, un constat précis avec preuve et aucune fausse réussite. À la fin seulement, crée un commit Git ciblé, vérifie le diff et communique hash, fichiers, commandes de tests et verdict. Ne marque le module terminé que lorsque tous ses critères applicables passent ou sont explicitement `BLOCKED` selon le plan.
