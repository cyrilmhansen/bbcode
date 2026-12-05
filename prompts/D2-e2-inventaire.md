# Lot D2 · E2, inventaire CLI

## Cadre

Ce prompt décrit un travail futur conditionnel, activable uniquement après validation de l’étude et de ses oracles, après E1 et sur décision explicite. Tu es l’agent qui réalise le seul livrable CLI expérimental intitulé ci-dessus. Tu dois écrire et tester le code dans un répertoire isolé, sans modifier le produit ni les oracles scellés. Les contrats approuvés font foi. N’exécute pas ce prompt avant son approbation explicite.

## Mission

En lot D, implémente le CLI E2 en lecture seule pour inventorier dossiers et manifestes, si ses références sont disponibles et sans détourner de la recette E1. Reprends le protocole métier de 13 et les oracles de 16, sans créer de contrat de fait.

- Relève les types de manifestes, règles de parcours, bornes et résultats qui sont confirmés. Mets en décision les cas non spécifiés, notamment liens symboliques, dossiers illisibles et manifestes malformés.
- Prépare des fixtures synthétiques locales et jetables, des oracles séparés pour le scanner et le comparateur, un contrôle des deux composants ensemble, un contrôle de répétabilité et une comparaison avant et après qui détecte toute modification des entrées. Évite la collecte de contenu non requis.

## Livrable et arrêt

Rends la grille d’essais et un avis d’inclusion. Au bilan du 31 décembre 2026, reporter si la vérification n’est pas complète ou si E2 détourne du P0. S’il est requis par une référence faisant foi, traiter son absence comme écart de livraison et non comme dérogation implicite.

## Futur mandat d’exécution autonome

Les puces de mission et de sortie ci-dessus sont les critères d’acceptation, pas un livrable d’étude qui s’y substitue. Après approbation explicite du présent dossier et lorsque les dépendances nommées sont terminées, réalise le travail du module dans le dépôt. Commence par lire l’état Git, les contrats référencés et les interfaces voisines; ne prends aucun changement concurrent en charge sans accord.

**Frontière de fichiers :** Own only `experiments/e2-inventory/` and its tests; keep the CLI isolated from the product. Keep acceptance oracles sealed and read-only. Report the exact commands and resource environment.

**Entrées et sorties :** utilise les schémas JSON, DDL, routes, opérations, erreurs, événements et invariants approuvés dans 05–12. Les contrats sont en lecture seule pour ce lot. Entrée invalide, autorisation absente, conflit CAS et dépendance indisponible doivent conserver les résultats d’erreur spécifiés, ne pas muter partiellement l’état et ne pas divulguer d’autres projets.

**Tests et preuve :** ajoute des tests unitaires aux frontières du module et les tests d’intégration de son périmètre. Rejoue les critères d’acceptation pertinents de 16 ainsi que les tests existants affectés. Un mock seul, un plan, une compilation seule ou une maquette ne constitue pas un passage. Exécute formatteur, vérificateur de types/linter et tests pertinents réellement disponibles, consigne commandes, résultats et limitations. Ne lance pas un appel Sushi, accès LAN, cloud ou action externe sans l’autorisation propre à la phase d’expérience concernée.

**Collaboration :** garde le changement dans ta frontière, fige toute demande d’interface avant de dépendre d’un voisin, annonce les conflits avec références exactes et ne contourne jamais un contrat non résolu. Pas de déploiement, migration destructive, rotation de secret ou écriture hors fixtures.

**Terminaison :** livre code/tests ou, si une précondition bloque, un constat précis avec preuve et aucune fausse réussite. À la fin seulement, crée un commit Git ciblé, vérifie le diff et communique hash, fichiers, commandes de tests et verdict. Ne marque le module terminé que lorsque tous ses critères applicables passent ou sont explicitement `BLOCKED` selon le plan.
