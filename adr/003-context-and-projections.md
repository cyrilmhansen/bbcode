# ADR 003. Références, différentiels et projections

**Proposition.** Séparer Constitution, dossier de mission, historique harnais et changements pertinents. Assembler des données structurées et bornées. Garder l'espace de dialogue individuel dans le harnais ; ni l'UI ni le Core ne dépendent du cache d'inférence. Projet lisible par snapshot+SSE, messages au moins une fois avec acquittement explicite et déduplication.

**Connu.** Le cache a été observé entre plusieurs tours par l'utilisateur, sans preuve de performance soutenue. **Supposé.** Préfixes stables et projections compactes coûtent moins que réinjecter un résumé global à chaque tour. **Inconnu.** Stabilité réelle, dilution du sens et effet de la pression RAM/SSD. **Test.** A/B append-only contre replacement à information équivalente, compaction/reprise et redémarrage, mesure TTFT/prefill/qualité, SLO de projection définis dans la recette.

**Alternatives.** Des récapitulatifs complets sont un repli diagnostic ; vectorisation différée. Un simple polling borné peut resynchroniser le navigateur et les consommateurs au besoin, jamais demander au modèle de sonder en boucle. Utiliser un transport différent seulement après mesure d'une limite que SSE ne résout pas.
