# Lot D · Durcissement P0

## Cadre

Ce prompt décrit un travail futur, activable uniquement après validation de l’étude, de 07, des schémas et de la porte E0. Tu es l’agent de réalisation et de durcissement du seul module intitulé ci-dessus. Tu dois implémenter les seules corrections du périmètre autorisé, puis tester, pas rendre une étude seule. Les contrats approuvés font foi. N’invente aucun contrat. N’exécute pas ce prompt avant son approbation explicite.

## Mission

Du 24 au 27 décembre 2026, durcis de la recette E1 intégrée : Core Go/SQLite, HTTP, MCP, Tableau 1 et SSE, Runtime Adapter, Scheduler et Context System avec le harnais retenu en E0. E2, s’il est admis, est traité séparément et ne retarde pas le P0 lorsqu’il est facultatif.

- Couvre redémarrage, intégrité des données, refus contractuels, fermeture SSE et dépassement des limites observables. Décris des injections de panne locales sans mettre en danger d’autres données.
- Prépare un diagnostic à partir de traces minimales sans secrets. Indique comment revenir à un environnement propre et rejouer le scénario après une correction.

## Livrable et arrêt

Rends une grille avec risque, cas, preuve, impact et condition de reprise. Une perte d’état, une divergence métier ou une limite non maîtrisée bloque la livraison. Aucun nouveau module ne doit entrer dans ce lot.

## Futur mandat d’exécution autonome

Les puces de mission et de sortie ci-dessus sont les critères d’acceptation, pas un livrable d’étude qui s’y substitue. Après approbation explicite du présent dossier et lorsque les dépendances nommées sont terminées, réalise le travail du module dans le dépôt. Commence par lire l’état Git, les contrats référencés et les interfaces voisines; ne prends aucun changement concurrent en charge sans accord.

**Frontière de fichiers :** Own only `tests/resilience/`, test fixtures and a narrowly scoped report. Production fixes require a separate delegation to the owning module. Never weaken or skip an acceptance test to obtain a pass.

**Entrées et sorties :** utilise les schémas JSON, DDL, routes, opérations, erreurs, événements et invariants approuvés dans 05–12. Les contrats sont en lecture seule pour ce lot. Entrée invalide, autorisation absente, conflit CAS et dépendance indisponible doivent conserver les résultats d’erreur spécifiés, ne pas muter partiellement l’état et ne pas divulguer d’autres projets.

**Tests et preuve :** ajoute des tests unitaires aux frontières du module et les tests d’intégration de son périmètre. Rejoue les critères d’acceptation pertinents de 16 ainsi que les tests existants affectés. Un mock seul, un plan, une compilation seule ou une maquette ne constitue pas un passage. Exécute formatteur, vérificateur de types/linter et tests pertinents réellement disponibles, consigne commandes, résultats et limitations. Ne lance pas un appel Sushi, accès LAN, cloud ou action externe sans l’autorisation propre à la phase d’expérience concernée.

**Collaboration :** garde le changement dans ta frontière, fige toute demande d’interface avant de dépendre d’un voisin, annonce les conflits avec références exactes et ne contourne jamais un contrat non résolu. Pas de déploiement, migration destructive, rotation de secret ou écriture hors fixtures.

**Terminaison :** livre code/tests ou, si une précondition bloque, un constat précis avec preuve et aucune fausse réussite. À la fin seulement, crée un commit Git ciblé, vérifie le diff et communique hash, fichiers, commandes de tests et verdict. Ne marque le module terminé que lorsque tous ses critères applicables passent ou sont explicitement `BLOCKED` selon le plan.
