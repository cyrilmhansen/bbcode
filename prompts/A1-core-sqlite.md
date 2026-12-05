# Lot A · Core Go et SQLite

## Cadre

Ce prompt décrit un travail futur, activable uniquement après validation de l’étude, de 07, des schémas et de la porte E0. Tu es l’agent de réalisation du seul module intitulé ci-dessus. Tu dois implémenter et tester ce périmètre, pas rendre une étude ou une maquette. Les contrats approuvés font foi. En cas d’ambiguïté bloquante, n’invente aucun contrat : consigne le blocage et arrête la partie dépendante. N’exécute pas ce prompt avant son approbation explicite.

## Mission

Après décision E0 concluante et confirmation des contrats du lot A, implémente le Core Go et SQLite pour un checkpoint sur une opération métier de 07 au 15 décembre 2026. Cartographie aussi les capacités Core requises par E1 : documents CAS, messages dirigés, propositions et livraisons.

- Décris l’invariant métier, la responsabilité du Core, la limite de la transaction et ce qui est durable. Indique les décisions restant ouvertes plutôt que de proposer une structure de stockage contractuelle.
- Déroule un résultat nominal via HTTP, un refus métier et la relecture depuis la même base après redémarrage. Vérifie que le refus ne laisse pas de mutation partielle. Prévois une base jetable et des preuves observables.
- Identifie où MCP et SSE s’adosseront au Core sans recopier la logique métier.

## Livrable et arrêt

Rends les responsabilités, le scénario et les critères de passage. La preuve SQLite isolée ne clôt pas A. Sans preuve HTTP/MCP cohérente et relecture réelle au 15 décembre, la porte est manquée et le lot B ne démarre pas sur cette base.

## Futur mandat d’exécution autonome

Les puces de mission et de sortie ci-dessus sont les critères d’acceptation, pas un livrable d’étude qui s’y substitue. Après approbation explicite du présent dossier et lorsque les dépendances nommées sont terminées, réalise le travail du module dans le dépôt. Commence par lire l’état Git, les contrats référencés et les interfaces voisines; ne prends aucun changement concurrent en charge sans accord.

**Frontière de fichiers :** Own only `internal/core/`, `internal/store/`, their unit tests and `tests/integration/core/`. Treat `schemas/sqlite-review.sql` as a reviewed contract, not executable migration. Keep HTTP/MCP/runtime out of this module.

**Entrées et sorties :** utilise les schémas JSON, DDL, routes, opérations, erreurs, événements et invariants approuvés dans 05–12. Les contrats sont en lecture seule pour ce lot. Entrée invalide, autorisation absente, conflit CAS et dépendance indisponible doivent conserver les résultats d’erreur spécifiés, ne pas muter partiellement l’état et ne pas divulguer d’autres projets.

**Tests et preuve :** ajoute des tests unitaires aux frontières du module et les tests d’intégration de son périmètre. Rejoue les critères d’acceptation pertinents de 16 ainsi que les tests existants affectés. Un mock seul, un plan, une compilation seule ou une maquette ne constitue pas un passage. Exécute formatteur, vérificateur de types/linter et tests pertinents réellement disponibles, consigne commandes, résultats et limitations. Ne lance pas un appel Sushi, accès LAN, cloud ou action externe sans l’autorisation propre à la phase d’expérience concernée.

**Collaboration :** garde le changement dans ta frontière, fige toute demande d’interface avant de dépendre d’un voisin, annonce les conflits avec références exactes et ne contourne jamais un contrat non résolu. Pas de déploiement, migration destructive, rotation de secret ou écriture hors fixtures.

**Terminaison :** livre code/tests ou, si une précondition bloque, un constat précis avec preuve et aucune fausse réussite. À la fin seulement, crée un commit Git ciblé, vérifie le diff et communique hash, fichiers, commandes de tests et verdict. Ne marque le module terminé que lorsque tous ses critères applicables passent ou sont explicitement `BLOCKED` selon le plan.
