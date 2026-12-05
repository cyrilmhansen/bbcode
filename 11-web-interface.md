# 11. Interface web

## Tableau statique, lecture du Core

Le navigateur charge une application statique de même origine que le service HTTP : HTML, CSS, JavaScript et dépendances épinglées, servis localement. Pas de CDN, de télémétrie, de rendu distant ni d'appel direct au modèle, à SQLite ou au harnais. Le Core filtre les lectures et autorise les commandes. Le tableau n'est ni un orchestrateur, ni une source de vérité. Les interfaces de 07 font foi pour les routes, paramètres, enveloppes, codes d'erreur et opérations. Les noms fonctionnels ci-dessous ne définissent aucune route supplémentaire.

### Matrice des vues du mandat

Les priorités ci-dessous concernent l'interface, pas les phases expérimentales. Les données E1 ne sont affichées que si leur source est disponible et autorisée. Une vue distingue « non disponible », « non instrumenté » et « aucun résultat dans le périmètre visible ».

| Vue du mandat | P0, lecture seule | Extension et preuves attendues |
|---|---|---|
| Général | Sélection des projets accessibles, tableau des tâches et détail : état, version, bail éventuel, journal récent, provenance et état du flux. | P1 : filtres et liens vers les preuves. L'expiration affichée d'après l'heure serveur reste informative et ne produit pas d'événement. |
| Architecture | Liste textuelle des objets et relations visibles dans la projection. | P1 : graphe des composants et relations, avec équivalent textuel. Distinguer architecture prévue (document de référence) et relations observées (événement ou artefact). |
| Documents et diff | Références visibles dans la provenance, sans promettre un historique de documents en P0. | P1/E1 : document courant, historique immuable, comparaison de deux révisions textuelles autorisées, versions et auteurs visibles, propositions et décisions liées. Un contenu indisponible ne donne pas un diff vide. |
| Temps | Journal récent dans l'ordre du Core, horodatage serveur et état de fraîcheur. | P1 : chronologie filtrable, liens entre causes et effets seulement s'ils sont étayés. P2 : comparaison à deux bornes du journal et couverture explicite. |
| Agents, déclaré / observé | Acteur authentifié des événements visibles, distinct d'un rôle revendiqué. | P1/E1 : côte à côte, rôle, capacités et responsabilités déclarés (source et version) et contributions constatées (document, proposition ou résultat attribué). Séparer identité, session et tour. Une session attachée ne prouve ni activité ni génération. |
| Langage collectif | Références aux conventions visibles, sans déduire une règle d'un message. | P1/E1 : conventions, termes et schémas versionnés, exemples ou usages observés liés à leurs preuves. Distinguer proposition, convention adoptée et usage constaté. |
| Ressources | Montrer uniquement les données effectivement disponibles et leur périmètre. | P1 : ressources et artefacts autorisés, source et version. P2 : diagnostics de charge, volumes ou latence avec unités, période, source et couverture. Une mesure absente ne vaut pas zéro. Un export expurgé ne donne pas plus de droits que la vue source. |
| Interventions | Montrer les demandes, décisions et effets visibles, sans commande depuis le tableau. | P1 : commandes humaines uniquement via l'API contractuelle, si autorisées et effectivement prises en charge. Relier demande, décision attribuée et effet confirmé, sans assimiler un accusé à une réussite. |

Le projet actif et l'état de synchronisation sont toujours visibles. Les états sont lisibles au clavier et sans s'appuyer exclusivement sur la couleur. Un changement de projet interrompt l'ancien flux et annule l'application de toute réponse tardive de l'ancien contexte.

## Projection HTTP et reprise SSE

1. Charger la projection HTTP autorisée et son curseur de snapshot, établis sur une même transaction de lecture. Le curseur marque la borne haute du journal couverte par cet état, pour le projet et le contexte d'autorisation courants. Ne jamais le déduire du dernier élément affiché. L'historique paginé peut avancer entre pages et ne constitue pas un snapshot figé de la projection.
2. Ouvrir le flux SSE après cette borne, selon 07. Le Core rejoue les événements visibles strictement postérieurs au curseur puis bascule au direct sans trou entre rattrapage et abonnement. Un accusé de livraison durable n'est pas nécessaire pour cette lecture. Les signaux de maintien de connexion ne changent pas le curseur.
3. Appliquer les changements dans l'ordre du journal en dédupliquant les relivraisons. Ne conserver comme borne appliquée qu'un événement intégré avec succès. Une lacune n'est pas déduite d'un saut numérique : le filtrage peut cacher des événements et le curseur est reporté selon son format contractuel, sans comparaison lexicographique ni conversion en nombre JavaScript. Si la projection n'est pas actualisable à partir des données contractuelles, la relire plutôt que de deviner un état.
4. À la coupure, indiquer que la vue est potentiellement périmée et retenter avec temporisation bornée. Reprendre depuis la dernière borne appliquée. Si le navigateur gère automatiquement `Last-Event-ID`, ne lui faire confiance que tant que la borne reçue et la borne effectivement appliquée restent cohérentes. Sinon recréer le flux selon le contrat 07 ou resynchroniser. Un rechargement complet repart d'un snapshot frais.
5. En cas de curseur incompatible, notamment au-delà de la tête du journal, de borne périmée si une version future introduit la purge, d'écart de protocole ou de débordement de la file client, fermer le flux, afficher « resynchronisation », remplacer la projection par un nouveau snapshot puis reprendre après sa borne. En cas de révocation ou de changement de visibilité, purger la vue et les données de l'ancien périmètre avant la nouvelle lecture. Après des échecs répétés, laisser un état explicite et une reprise manuelle, sans boucler à haute fréquence.

La référence de transport est [WHATWG HTML, Server-sent events](https://html.spec.whatwg.org/multipage/server-sent-events.html). Elle ne définit pas la sémantique métier de replay ni la rétention BBCode.

## Provenance et Mermaid

Le détail donne, lorsqu'ils sont autorisés et disponibles, le principal attribué par le Core, sa nature (humain, agent ou service), l'horodatage serveur, le projet, l'objet, sa version, l'événement et les références aux artefacts sources. Un lien non accessible ne doit révéler ni le contenu ni un identifiant ou titre protégé. Distinguer une attribution du serveur, une déclaration de l'auteur et une relation calculée par la projection. Une provenance n'est pas une preuve de vérité et un contenu manquant ne doit pas être inventé. Un graphe n'ajoute pas de relation que la projection autorisée ne permet pas de justifier.

Mermaid est optionnel, distribué localement et épinglé. Le graphe est généré à partir de types et d'arêtes autorisés, avec identifiants internes synthétiques et libellés validés et échappés. Ne jamais transmettre de code Mermaid libre issu d'un agent, d'un artefact ou d'un dépôt, ni accepter leurs directives, HTML, liens, callbacks ou styles. Exiger le mode strict, désactiver les libellés HTML, isoler le rendu sans privilège ni réseau du document principal et ne jamais insérer de SVG brut dans la page privilégiée. Borner la taille, les nœuds, les arêtes et le coût de rendu. En cas d'échec ou de dépassement, montrer la liste textuelle autorisée. Un clic de navigation éventuel appartient à l'interface hôte, pas au diagramme. Référence : [schéma officiel de configuration Mermaid](https://mermaid.js.org/config/schema-docs/config.html).

## Interventions humaines

En P0, le tableau montre les décisions et les actions prises par les surfaces autorisées de 07. En P1, exposer uniquement les interventions que le Core ou le service responsable sait effectivement exécuter : par exemple confirmer ou refuser une demande en attente, arrêter un travail ou reprendre sur décision explicite, si ces capacités existent. Ne pas simuler un bouton non pris en charge. Montrer projet, objet, portée et conséquences avant confirmation. Réauthentifier si requis et faire vérifier côté serveur la permission, la version et le bail applicables. En cas de conflit, afficher l'état frais et redemander une décision. Pas de réussite optimiste. Distinguer demande reçue, effet confirmé, arrêt non vérifié et effet externe potentiellement irréversible. L'attribution humaine est issue de l'identité authentifiée et non d'un champ fourni par un agent.

## Scénario vidéo E1 de 20 secondes

Capturer un seul essai E1 sur un projet fictif, avec des identités distinctes : agent A auteur du contrat, agent B contributeur et destinataire du réveil, et validateur autorisé. Le tableau reste en lecture seule. La validation humaine, si c'est la modalité retenue, passe par l'API autorisée, avec attribution Core.

| Temps à l'écran | Action et preuve lisible |
|---|---|
| 0 à 4 s | Montrer A et B, leurs rôles et leurs contributions attribuées : A publie le contrat puis sa révision v2, B prépare une modification sur la base v1. Afficher le diff v1 → v2 et l'identité de A. |
| 4 à 8 s | Montrer la vraie réponse `VERSION_CONFLICT` à la commande de B fondée sur v1 alors que v2 est courante. Afficher version attendue et version courante, puis l'état inchangé après le refus. Présenter la réponse de l'API comme telle, pas comme un événement SSE. |
| 8 à 12 s | B relit v2 et publie une proposition corrigée avec une nouvelle clé, sur v2. Montrer le contenu de sa contribution, son attribution et la référence de la proposition. |
| 12 à 16 s | Le validateur autorisé accepte la proposition. Montrer le même `proposal.resolved` pour la décision et la révision résultante v3, avec la preuve de validation. |
| 16 à 20 s | Après validation, montrer la notification explicite vers B, sa livraison durable, puis la trace Runtime corrélée du démarrage du tour de B et le résultat vérifié sur v3. La livraison ou son accusé ne suffit pas à prouver le réveil. |

Conserver l'ordre réel, les identifiants de corrélation et les horodatages serveur visibles ou consultables dans les traces expurgées du même essai. Utiliser uniquement des vues ou captures autorisées, notamment celle du destinataire pour sa livraison privée. Signaler à l'écran toute accélération ou ellipse et sa durée réelle. Ne pas assembler plusieurs essais, inverser des plans pour fabriquer une causalité ni masquer un échec. La réception SSE ou sa reprise ne constitue pas un réveil. Sans preuve du démarrage du bon agent ou du résultat, afficher « non démontré ». Une maquette doit être étiquetée et ne constitue pas une preuve d'acceptation. Ne capturer ni secret ni donnée réelle.
