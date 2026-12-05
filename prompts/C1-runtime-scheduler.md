# Lot C · Runtime Adapter et Scheduler

## Cadre

Ce prompt décrit un travail futur, activable uniquement après validation de l’étude, de 03, 07, des schémas et de la porte E0. Tu es l’agent de réalisation du seul module intitulé ci-dessus. Tu dois implémenter et tester ce périmètre, pas rendre une étude ou une maquette. Les contrats approuvés font foi. En cas d’ambiguïté bloquante, n’invente aucun contrat : consigne le blocage et arrête la partie dépendante. N’exécute pas ce prompt avant son approbation explicite. Références : [03](../03-feasibility.md), [05](../05-domain-model.md), [07](../07-mcp-contract.md), [10](../10-agent-runtime.md), [16](../16-acceptance-tests.md).

## Mission

Implémente le chemin E1 sur le seul harnais qualifié par E0 : Jcode persistant ou Pi en repli. Utilise les capacités vérifiées, le manifeste de contexte et le mode `SessionTurn` par défaut. ACP est une option ultérieure, jamais une dépendance P0.

- Décris la chaîne de livraison durable et de réveil : admission sous un principal, mise en file bornée, réservation, tour corrélé et terminaison. Distingue réception d’un message, réveil, travail effectif et acquittement selon les contrats. Une relivraison ne doit pas produire un double effet.
- Prépare des scénarios pour concurrence, plafond et annulation effective, perte de liaison et reprise après redémarrage. Distingue bail métier, bail d’exécution et créneau. Réconcilie avant tout nouveau lancement, refuse les effets tardifs et garde explicite un arrêt non confirmé. Ne chiffre pas comme nul ce qui n’est pas observable.

## Livrable et arrêt

Rends une table transitions, conditions, preuve durable et verdict incluant un réveil nominal et une reprise sans double effet. Bloque l’admission si une capacité critique E0 manque, ou la reprise si l’ancienne exécution ne peut être arrêtée ou confinée conformément à 10.

## Futur mandat d’exécution autonome

Les puces de mission et de sortie ci-dessus sont les critères d’acceptation, pas un livrable d’étude qui s’y substitue. Après approbation explicite du présent dossier et lorsque les dépendances nommées sont terminées, réalise le travail du module dans le dépôt. Commence par lire l’état Git, les contrats référencés et les interfaces voisines; ne prends aucun changement concurrent en charge sans accord.

**Frontière de fichiers :** Own only `internal/runtime/`, `internal/scheduler/`, adapter fixtures and tests. Implement only the E0-qualified adapter. Never claim controlled generations if E0 only demonstrated observation.

**Entrées et sorties :** utilise les schémas JSON, DDL, routes, opérations, erreurs, événements et invariants approuvés dans 05–12. Les contrats sont en lecture seule pour ce lot. Entrée invalide, autorisation absente, conflit CAS et dépendance indisponible doivent conserver les résultats d’erreur spécifiés, ne pas muter partiellement l’état et ne pas divulguer d’autres projets.

**Tests et preuve :** ajoute des tests unitaires aux frontières du module et les tests d’intégration de son périmètre. Rejoue les critères d’acceptation pertinents de 16 ainsi que les tests existants affectés. Un mock seul, un plan, une compilation seule ou une maquette ne constitue pas un passage. Exécute formatteur, vérificateur de types/linter et tests pertinents réellement disponibles, consigne commandes, résultats et limitations. Ne lance pas un appel Sushi, accès LAN, cloud ou action externe sans l’autorisation propre à la phase d’expérience concernée.

**Collaboration :** garde le changement dans ta frontière, fige toute demande d’interface avant de dépendre d’un voisin, annonce les conflits avec références exactes et ne contourne jamais un contrat non résolu. Pas de déploiement, migration destructive, rotation de secret ou écriture hors fixtures.

**Terminaison :** livre code/tests ou, si une précondition bloque, un constat précis avec preuve et aucune fausse réussite. À la fin seulement, crée un commit Git ciblé, vérifie le diff et communique hash, fichiers, commandes de tests et verdict. Ne marque le module terminé que lorsque tous ses critères applicables passent ou sont explicitement `BLOCKED` selon le plan.
