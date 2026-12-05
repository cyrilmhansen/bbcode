# Intégration · Parcours de bout en bout

## Cadre

Ce prompt décrit un travail futur, activable après réalisation des lots A, B et C et approbation des contrats. Tu es l’agent d’intégration autonome. Tu dois exécuter et, si nécessaire, implémenter uniquement la colle d’intégration explicitement déléguée, puis rejouer les tests de bout en bout. N’altère pas les contrats approuvés ni les modules voisins sans accord. N’exécute pas ce prompt avant son approbation explicite.

## Mission

Intègre le checkpoint d’une opération et exécute la recette E1 complète en environnement propre. E0 qualifie le harnais. A relie HTTP/MCP au Core Go et SQLite, B observe et projette le résultat au Tableau 1 via SSE, C pilote réveil, tour borné, contexte et reprise. D intègre et valide ces chemins.

- Prévois versions, ordre de démarrage, fixtures synthétiques, remise à zéro et points d’observation. Compare HTTP/MCP depuis des états équivalents, observe SSE avec un vrai client et vérifie la persistance après redémarrage.
- Relie les documents CAS, messages dirigés, propositions et leur résolution, réveil, limites et reprise à des scénarios nominaux et de refus de bout en bout. Vérifie absence de double effet et de divulgation. Exécuter la recette suppose aussi le scénario de supervision non intrusive de 13 et les oracles AC-00 à AC-07 de 16. D2, si retenu, a sa preuve CLI distincte.

## Livrable et arrêt

Rends le déroulé et la matrice de preuves. Première intégration A/B au 20 décembre 2026, reprise propre A/B/C les 28 et 29, gel le 29. Documente tout blocage. Ni un mock ni le checkpoint ne remplacent l’acceptation E1. Aucun résultat n’est présumé acquis.

## Futur mandat d’exécution autonome

Les puces de mission et de sortie ci-dessus sont les critères d’acceptation, pas un livrable d’étude qui s’y substitue. Après approbation explicite du présent dossier et lorsque les dépendances nommées sont terminées, réalise le travail du module dans le dépôt. Commence par lire l’état Git, les contrats référencés et les interfaces voisines; ne prends aucun changement concurrent en charge sans accord.

**Frontière de fichiers :** Own only `tests/integration/`, orchestration fixtures and minimal explicitly approved wiring. Do not refactor module internals. Any cross-module defect becomes a finding assigned to its owning lot.

**Entrées et sorties :** utilise les schémas JSON, DDL, routes, opérations, erreurs, événements et invariants approuvés dans 05–12. Les contrats sont en lecture seule pour ce lot. Entrée invalide, autorisation absente, conflit CAS et dépendance indisponible doivent conserver les résultats d’erreur spécifiés, ne pas muter partiellement l’état et ne pas divulguer d’autres projets.

**Tests et preuve :** ajoute des tests unitaires aux frontières du module et les tests d’intégration de son périmètre. Rejoue les critères d’acceptation pertinents de 16 ainsi que les tests existants affectés. Un mock seul, un plan, une compilation seule ou une maquette ne constitue pas un passage. Exécute formatteur, vérificateur de types/linter et tests pertinents réellement disponibles, consigne commandes, résultats et limitations. Ne lance pas un appel Sushi, accès LAN, cloud ou action externe sans l’autorisation propre à la phase d’expérience concernée.

**Collaboration :** garde le changement dans ta frontière, fige toute demande d’interface avant de dépendre d’un voisin, annonce les conflits avec références exactes et ne contourne jamais un contrat non résolu. Pas de déploiement, migration destructive, rotation de secret ou écriture hors fixtures.

**Terminaison :** livre code/tests ou, si une précondition bloque, un constat précis avec preuve et aucune fausse réussite. À la fin seulement, crée un commit Git ciblé, vérifie le diff et communique hash, fichiers, commandes de tests et verdict. Ne marque le module terminé que lorsque tous ses critères applicables passent ou sont explicitement `BLOCKED` selon le plan.
