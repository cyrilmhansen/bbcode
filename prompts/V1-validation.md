# Validation · Décision au 31 décembre

## Cadre

Ce prompt décrit un travail futur d’assurance qualité, activable après réalisation intégrée de A/B/C et approbation des critères d’acceptation. Tu es l’agent de validation indépendante. Tu dois exécuter les contrôles décrits, préserver les preuves et créer le rapport de verdict. Tu n’implémentes pas silencieusement les fonctionnalités évaluées. Si tu détectes un défaut, ouvre un constat isolé et suspends le verdict jusqu’à son correction déléguée et au rejeu ciblé. N’exécute pas ce prompt avant son approbation explicite.

## Mission

Exécute une validation indépendante en environnement propre le 30 décembre 2026. Le 31, rejoue les contrôles affectés et rends la décision. Le checkpoint d’une opération n’est pas un verdict E1.

- Exige E0 concluant et la recette E1 complète sur A/B/C intégrés en D : documents CAS et conflit de version, messages dirigés, propositions et résolution, réveil, tour et contexte bornés, reprise sans double effet, projection Tableau 1/SSE et provenance autorisée. Vérifie le rapport non intrusif de 13 et AC-00 à AC-07 de 16. Distingue la porte technique de l’évaluation de 14.
- Ne valide D2/E2 que sur preuve distincte selon 13 et 16, avec sources en lecture seule. Ne parle de MVP qu’avec les preuves supplémentaires du README : fonctions E2 validées et réutilisées sur projet réel, harnais qualifié, package local et restauration vérifiée. Ces preuves ne justifient aucun accès à un système réel dans l’étude actuelle.

## Livrable et arrêt

Rends une matrice contrôle, référence, preuve et verdict `PASS`, `FAIL`, `BLOCKED` ou `NOT_RUN`. Conclus « sortie P0 », avec ou sans E2 selon les exigences, uniquement si E1 complet passe. Sinon rends un bilan d’étude ou annonce un PoC seulement s’il est démontré. Ne qualifie pas un P0 de MVP sans les preuves correspondantes. Note les écarts et la condition de reprise sans prolonger l’échéance.

## Futur mandat d’exécution autonome

Les puces de mission et de sortie ci-dessus sont les critères d’acceptation, pas un livrable d’étude qui s’y substitue. Après approbation explicite du présent dossier et lorsque les dépendances nommées sont terminées, réalise le travail du module dans le dépôt. Commence par lire l’état Git, les contrats référencés et les interfaces voisines; ne prends aucun changement concurrent en charge sans accord.

**Frontière de fichiers :** Own only the independent validation records under `validation/` and test invocation. Do not implement product changes or modify fixtures/oracles after the preregistration is frozen. A failed check is a finding, not a local patch.

**Entrées et sorties :** utilise les schémas JSON, DDL, routes, opérations, erreurs, événements et invariants approuvés dans 05–12. Les contrats sont en lecture seule pour ce lot. Entrée invalide, autorisation absente, conflit CAS et dépendance indisponible doivent conserver les résultats d’erreur spécifiés, ne pas muter partiellement l’état et ne pas divulguer d’autres projets.

**Tests et preuve :** ajoute des tests unitaires aux frontières du module et les tests d’intégration de son périmètre. Rejoue les critères d’acceptation pertinents de 16 ainsi que les tests existants affectés. Un mock seul, un plan, une compilation seule ou une maquette ne constitue pas un passage. Exécute formatteur, vérificateur de types/linter et tests pertinents réellement disponibles, consigne commandes, résultats et limitations. Ne lance pas un appel Sushi, accès LAN, cloud ou action externe sans l’autorisation propre à la phase d’expérience concernée.

**Collaboration :** garde le changement dans ta frontière, fige toute demande d’interface avant de dépendre d’un voisin, annonce les conflits avec références exactes et ne contourne jamais un contrat non résolu. Pas de déploiement, migration destructive, rotation de secret ou écriture hors fixtures.

**Terminaison :** livre code/tests ou, si une précondition bloque, un constat précis avec preuve et aucune fausse réussite. À la fin seulement, crée un commit Git ciblé, vérifie le diff et communique hash, fichiers, commandes de tests et verdict. Ne marque le module terminé que lorsque tous ses critères applicables passent ou sont explicitement `BLOCKED` selon le plan.
