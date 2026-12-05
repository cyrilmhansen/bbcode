# Diagrammes d’architecture et de recette

Les vues sont normatives pour l'intention et la séquence de responsabilité, pas pour les noms de champs. Les contrats [métier](../07-mcp-contract.md) et [runtime](../10-agent-runtime.md) font foi. Les interactions avec un harnais restent conditionnées par E0.

## 1. Architecture globale

Voir aussi [architecture](../04-architecture.md).

```mermaid
flowchart LR
    H[Opérateur] --> U[Tableau 1]
    C[Client indépendant] --> A[HTTP métier]
    U --> A
    A -->|Instantané et SSE| U
    subgraph Plane[Contrôle local sur skip]
        A --> B[Blackboard Core]
        M[Adaptateur MCP] --> B
        B --> D[(SQLite)]
        S[Scheduler] --> B
        S --> X[Context System]
        X --> B
        S --> R[Runtime Adapter]
    end
    R --> J[Harnais persistant]
    J --> M
    J --> W[Workspace Git isolé]
    J --> I[Sushi sur Yggdrasil]
```

## 2. Modèle conceptuel

```mermaid
erDiagram
    PROJECT ||--o{ MEMBERSHIP : autorise
    PRINCIPAL ||--o{ MEMBERSHIP : recoit
    PROJECT ||--o{ TASK : contient
    PROJECT ||--o{ DOCUMENT : contient
    DOCUMENT ||--|{ REVISION : versionne
    PROJECT ||--o{ PROPOSAL : arbitre
    PROJECT ||--o{ MESSAGE : conserve
    PROJECT ||--o{ EVENT : ordonne
    PRINCIPAL ||--o{ EVENT : signe
    EVENT ||--o{ DELIVERY : rend_eligible
    LOGICAL_AGENT ||--o{ ATTEMPT : execute
    ATTEMPT }o--o| HARNESS_SESSION : utilise
    PRINCIPAL ||--o| LOGICAL_AGENT : identifie
    TASK ||--o{ ATTEMPT : motive
    REVISION }o--o{ ARTIFACT_REF : reference
```

Le modèle conceptuel ne demande pas de table par nœud. Convention, contrat ou décision peuvent être des usages d'objets documentaires. Les références Git pointent vers des objets ancrés par révision, pas vers des branches flottantes pour un état historique.

## 3. Cycle de vie d'une tentative

```mermaid
stateDiagram-v2
    [*] --> Queued
    Queued --> Starting: bail et créneau réservés
    Queued --> Cancelled: retrait
    Queued --> Failed: admission refusée
    Starting --> Running: acceptation observée
    Starting --> Recovering: résultat inconnu
    Starting --> Cancelling: arrêt demandé
    Starting --> Failed: refus définitif
    Running --> WaitingInput: entrée attendue
    WaitingInput --> Running: entrée pertinente persistée
    Running --> Cancelling: arrêt demandé
    WaitingInput --> Cancelling: délai ou arrêt
    WaitingInput --> Recovering: liaison perdue
    Running --> Recovering: activité incertaine
    Running --> Failed: échec confirmé
    Running --> Succeeded: résultat validé
    Cancelling --> Cancelled: arrêt confirmé
    Cancelling --> Succeeded: terminé avant arrêt
    Cancelling --> Failed: arrêt pour limite
    Cancelling --> Recovering: confirmation absente
    Recovering --> Running: réconciliation
    Recovering --> WaitingInput: attente prouvée
    Recovering --> Cancelled: arrêt prouvé
    Recovering --> Succeeded: résultat vérifié
    Recovering --> Failed: échec confirmé
    Recovering --> Indeterminate: borne dépassée
```

## 4. Négociation d'une interface

```mermaid
sequenceDiagram
    participant A as Agent scanner
    participant B as Blackboard
    participant C as Agent comparateur
    participant V as Validateur
    A->>B: Publie contrat révision 1 et proposition
    B-->>C: Référence et changement pertinent
    C->>B: Signale un contre-exemple et propose révision 2
    A->>B: Publie révision 2 avec CAS
    C->>B: Soumet paraphrase et exemple indépendant
    V->>B: Accepte la proposition avec révision exacte
    par Implémentation scanner
        A->>B: Publie référence Git et essais
    and Implémentation comparateur
        C->>B: Publie référence Git et essais
    end
    V->>B: Publie résultat des tests d'intégration
```

## 5. Livraison et réveil par message

```mermaid
sequenceDiagram
    participant A as Auteur
    participant C as Core
    participant D as SQLite
    participant S as Scheduler
    participant B as Session destinataire
    A->>C: Message dirigé, clé idempotente
    C->>D: Commit message, séquence et livraison
    C-->>A: Résultat du commit
    opt Indice de réveil disponible
        C-->>S: Un changement est disponible
    end
    S->>C: Relit les livraisons non acquittées
    S->>S: Persiste inbox et candidature dédupliquées
    S->>C: Acquitte après effet durable
    S->>S: Applique budget, bail et créneau
    S->>B: Nouveau tour avec différentiel borné
```

## 6. Publication documentaire concurrente

```mermaid
sequenceDiagram
    participant A as Éditeur A
    participant C as Core
    participant B as Éditeur B
    A->>C: Lit document à la révision 3
    B->>C: Lit document à la révision 3
    A->>C: Publie avec expected_version 3
    C-->>A: Révision 4 commitée
    B->>C: Publie avec expected_version 3
    C-->>B: Conflit de révision, pas de mutation
    B->>C: Relit les révisions 3 et 4
    B->>B: Réconcilie ou propose une alternative
    B->>C: Publie proposition ou édition sur révision 4
```

## 7. Reprise après interruption

```mermaid
sequenceDiagram
    participant S as Scheduler
    participant D as Journal durable
    participant H as Harnais
    S->>D: Persiste intention et clés stables
    S->>H: Soumet le tour
    Note over S,H: Coupure avant confirmation
    S->>D: Recharge intention, réservations et outbox
    S->>H: Reconnect puis Reconcile
    alt Travail encore actif et autorisé
        H-->>S: Identité et tour confirmés
        S->>D: Enregistre reprise sans nouvelle soumission
    else Fin ou non-exécution démontrée
        H-->>S: Preuve de terminaison ou de refus
        S->>D: Rapproche les effets et libère si sûr
    else Résultat encore ambigu
        S->>D: Bloque les nouveaux effets et garde la réserve
        S->>H: Annule ou confine avant la réaffectation
    end
```

## 8. Composition des contextes

```mermaid
flowchart LR
    C0[C0 Constitution contrôlée] --> A[Assembleur et manifeste]
    C1[C1 Connaissances versionnées] --> A
    C2[C2 Mission bornée] --> A
    C4[C4 Changements pertinents] --> A
    A -->|Selon le profil qualifié| H[Harnais]
    C3[C3 Historique individuel natif] --> H
    H --> P[Payload transmis au moteur]
    H --> J[Historique natif et compactage]
    A --> M[Mission portable]
    M --> N[Nouvelle session ou autre harnais]
```

## 9. Flux de communication

```mermaid
flowchart LR
    A[Agent producteur] -->|Document ou contrat| D[Révision persistée]
    A -->|Message adressé ou sujet| M[Message intentionnel]
    A -->|Tâche, proposition, artefact| E[Modification validée]
    D --> L[Journal projet]
    M --> L
    E --> L
    M --> R[Routage et boîte]
    L --> F[Filtres par mission et références]
    R --> B[Agent concerné]
    F --> B
    L --> T[Historique opérateur autorisé]
```

## 10. Mise à jour du tableau

```mermaid
sequenceDiagram
    participant U as Tableau 1
    participant A as API de projection
    participant C as Core
    U->>A: Lit un instantané autorisé
    A->>C: Lit projection et borne ensemble
    A-->>U: Projection et curseur
    U->>A: Ouvre SSE après la borne
    A->>C: Rattrape puis relit le journal par lots courts
    A-->>U: Changement autorisé et nouvelle borne
    alt Borne utilisable
        U->>U: Applique ou relit le détail
    else Coupure ou changement de portée
        U->>U: Marque périmé, purge si révoqué
        U->>A: Recharge un instantané ou reprend après la borne appliquée
    end
```

## 11. Dépendances d'implémentation

```mermaid
flowchart LR
    V[Validation du dossier] --> E[Lot 0 et E0]
    V --> F[Gel des interfaces v1]
    F --> A[Lot A Core, HTTP et MCP]
    E --> A
    A --> V1[Checkpoint vertical à une opération]
    F --> B[Lot B Tableau 1 et SSE]
    F --> C[Lot C Runtime et Context System]
    E --> C
    V1 --> I[Lot D intégration E1]
    B --> I
    C --> I
    I --> P[P0 après recette et démo]
    P --> E2[E2 production logicielle]
    E2 --> M[P1 après pilote et restauration]
    M --> E3[E3 et recherche P2]
```
