# ADR 001. Stockage local et journal atomique

**Proposition.** Un processus de contrôle Go et SQLite WAL local. État courant, révisions et journal projet partagent la transaction. Un seul écrivain applicatif. Date serveur et séquence projet répondent à deux questions différentes. L'ordre des événements ne dépend ni de l'horloge du client ni de l'ordre des connexions SSE. Les révisions permettent un historique borné sans reconstruction universelle.

**Connu.** Ressources locales et volume initial faible ; les agents n'écrivent pas dans la base. **Supposé.** La durée de transaction et le débit tiennent à l'échelle E2. **Inconnu.** Coût de checkpoints, stockage ROCK et sauvegardes pendant lecture. **Test.** Écritures concurrentes, crash transactionnel, restauration, rattrapage et mesure sous charge.

**Alternatives.** Un CRUD avec journal qui n'est pas atomique n'assure pas le réveil ; un CRUD avec outbox est notre choix sous un autre nom. L'event sourcing intégral ajoute migration/replay d'événements et reconstruction des projections ; ne le préférer que si plusieurs besoins de reconstruction précise dépassent le journal borné. Ne jamais placer le fichier SQLite sur un partage distant. Aucun broker nécessaire si les tests de perte de notification passent.
