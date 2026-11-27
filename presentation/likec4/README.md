# LikeC4 workspace — AleFest Coffee

Ce sous-dossier regroupe les projets **LikeC4** utilisés pour la conférence **Diagram as Code**.

## Projets disponibles

- `projects/coffee-v1` — AleFest Coffee V1, Le Comptoir (version démo conférence synchrone)
- `projects/coffee-v2` — AleFest Coffee V2, Mobile + notifications (version démo conférence asynchrone & event-driven)
- `projects/shared` — spécifications, styles et images partagés
- `atelier-diffs/` — laboratoire des diffs de modèle LikeC4 sur AleFest, hors diaporama. Guide et parcours de test : [`atelier-diffs/README.md`](atelier-diffs/README.md)

La slide 25 utilise le diff C2 ciblé [`projects/coffee-v1/mobile-diff.c4`](projects/coffee-v1/mobile-diff.c4), intégré à l'export coffee-v1, et non le laboratoire. Le modèle V1 reste inchangé tant que ce diff n'est pas sélectionné. La slide 19 utilise la visite guidée native de la vue dynamique coffee-v2, dans son export local.

Chaque `likec4.config.ts` définit `styles.defaults.view.routing` à `ortho` : les liens tournent à angle droit dans les vues statiques et dynamiques en mode graphe. Pour revenir aux courbes dans une seule vue, ajoutez `routing spline` à sa définition. Le mode séquence ignore ce réglage.

### Lire les relations en projection

En **C1**, « Transmet les commandes mobiles » relie les deux systèmes : le contrat partenaire et son `POST /orders` sont deux descriptions de la même commande, pas deux commandes. En **C2**, les opérations distinctes ont chacune leur flèche : `POST` et `GET` au comptoir, WebSocket et `PATCH` côté barista, lectures et écritures côté PostgreSQL. En **C3**, on voit notamment le relais lire les événements non publiés, puis les marquer comme publiés.

Le [dépliage LikeC4](https://likec4.dev/dsl/views/predicates/#relationship-customization) se règle dans la vue (`with { multiple true }`), pas dans le modèle partagé. Les [rangs et espacements](https://likec4.dev/dsl/views/layout/#rank-constraints) laissent de la place aux libellés. Le **C2 V2** utilise aussi un [placement assisté sauvegardé](projects/coffee-v2/.likec4/c2_containers.likec4.snap) : le retour de notification reste visible sans dicter la position des services. La vue compacte `c2_compact` a son propre [placement manuel](projects/coffee-v2/.likec4/c2_compact.likec4.snap), calé sur le C2 de la V1. Ce fichier `.likec4/*.likec4.snap` est celui que l’éditeur LikeC4 écrit quand on déplace les éléments à la souris. Le **C2 V1** a lui aussi un [placement sauvegardé](projects/coffee-v1/.likec4/c2_containers.likec4.snap) : c’est le layout automatique, avec le cadre AleFest Café élargi à gauche. Graphviz place le libellé « POST /orders » hors du cadre, et le recadrage natif ne prend en compte que les nœuds, donc le libellé était coupé au bord. Après une modification du modèle, `pnpm exec likec4 validate likec4/projects --layout` depuis `presentation/` permet de vérifier que ces placements sont toujours à jour.

Les schémas LikeC4 du diaporama n’utilisent que des mécanismes natifs : `autoLayout`, `rank`, `with { … }` dans la vue et placements sauvegardés. Aucun style n’est injecté dans l’iframe. Le public peut donc obtenir le même rendu avec les sources et le CLI LikeC4.

Sur la [slide 18 « Évolution du modèle »](../public/presentation-diagram-as-code.html#slide-18), `c2_compact` montre le C2 entier de la V2 en cartes compactes : 13 nœuds, dont les deux cadres système, et 19 relations. Sa disposition reprend celle du C2 V1 de la slide 15 pour comparer les deux versions d’un coup d’œil. Dans la vue, `with { title … }` replie sur deux lignes le libellé du push WebSocket. Le lien **C2 détaillé** ouvre `c2_containers` et ses libellés complets. Sur téléphone en paysage, **Lire le code** affiche les extraits du modèle et **↗** ouvre le schéma dans un autre onglet.

Sur la [slide 30 « Mermaid vs LikeC4 »](../public/presentation-diagram-as-code.html#slide-30), le volet LikeC4 réutilise `c2_compact`. Il a les mêmes 11 éléments et les mêmes 19 relations que le Mermaid de l’étape 1 : usagers, application festival, comptoir, écran barista, services, RabbitMQ et PostgreSQL. Pour rester lisible en 1080p, le Mermaid garde des libellés courts et n’utilise pas de sous-graphes. Un lien invisible `App ~~~ Screen` place l’écran barista sous le barista. Le lien **C2 détaillé** ouvre `c2_containers`. Sur téléphone **en paysage**, trois repères de lecture s’affichent à côté du schéma. **Afficher le code .c4** les remplace par l’extrait du modèle ; **Agrandir le schéma** ouvre la vue interactive dans son propre onglet.

L’atelier hors diaporama conserve ses regroupements : il sert notamment à comparer le même diff avec et sans dépliage.

## Lancer un projet LikeC4

Depuis ce dossier `likec4/` :

```bash
cd projects/coffee-v2
pnpm exec likec4 serve
```

Pour explorer la version initiale :

```bash
cd projects/coffee-v1
pnpm exec likec4 serve
```

## Reconstruire les builds single-file utilisés par la présentation

Depuis le dossier `presentation/` :

```bash
pnpm run build
```

Cette commande :

- rebuild `projects/coffee-v1` vers `public/assets/coffee-v1-single/`
- rebuild `projects/coffee-v2` vers `public/assets/coffee-v2-single/`
- génère un `index.html` autonome et un `404.html` miroir pour chaque build
- utilise la dépendance locale `../node_modules/likec4` (pas un binaire global)

## Fichiers clés

- `projects/AleFest.md` — fiche d'identité du projet, ADR-001 & ADR-002, fil rouge de la conférence
- `projects/coffee-v1/system-model.c4`
- `projects/coffee-v1/system-views.c4`
- `projects/coffee-v2/system-model.c4`
- `projects/coffee-v2/system-views.c4`
- `../build-single-assets.js`
- `projects/shared/spec-*.c4`

## Lien avec la présentation

La présentation HTML principale du talk se trouve dans le dossier `presentation/` :

- `../public/presentation-diagram-as-code.html`

Elle s'appuie sur le cas d'étude AleFest et sur les builds single-file présents dans `../public/assets/`.

## Ressources

- [LikeC4](https://likec4.dev)
- [Extension VS Code LikeC4](https://marketplace.visualstudio.com/items?itemName=likec4.likec4-vscode)
- [Template C4 LikeC4](https://github.com/a-scolan/c4-template)
