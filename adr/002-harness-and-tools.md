# ADR 002. Harnais réutilisé et adaptateurs

**Proposition.** Qualifier Jcode v1.4.0 via son interface persistante, essayer Pi sur un échec bloquant, conserver le client minimal comme test de portabilité, ACP non requis. Exposer Blackboard par API dédiée et MCP sans réimplémenter Git ou Bash. La prise de décision reste au Core, pas dans les agents natifs du harnais.

**Connu.** Le profil Jcode parle à Sushi sur un cas observé. **Supposé.** Un mode pilotable présente assez de points de contrôle. **Inconnu.** Prompt final et injections au fil des tours, outils réellement exécutables, MCP par identité, vérifiabilité d'un arrêt. **Test.** E0 à partir d'une capture de requête locale et de canaris inoffensifs délibérément refusés même hors simple catalogue ; droits OS testés séparément. Documenter écarts du tag et de la branche courante.

**Alternatives.** Envelopper un `jcode run` par message augmente les points de défaillance et risque de perdre la continuité ; ce n'est pas l'option persistante de base. Si les deux harnais échouent, faire un P0 de coordination avec un participant minimal sans shell et garder l'ambition d'implémentation multi-agent conditionnelle. Un fork ne se discute qu'avec écart précisément documenté, patch amont essayé et estimation de maintenance.
