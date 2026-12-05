# Registre des décisions proposées

Date de proposition : 5 décembre 2026. Chaque décision est **proposée**, pas acceptée. À la revue, consigner le statut, les observations qui ont motivé un changement et les contrats à régénérer.

| ADR | Proposition | Condition principale |
|---|---|---|
| [001](001-core-and-storage.md) | Core local Go/SQLite, état matérialisé et journal transactionnel | Reprise et isolation vérifiées |
| [002](002-harness-and-tools.md) | E0 Jcode puis Pi si besoin, aucun fork initial | Session et triplet d'outils certifiés par E0 |
| [003](003-context-and-projections.md) | Projection HTTP/SSE et contexte différentiel, vérité dans le Core | Rattrapage sans perte, qualité maintenue |
