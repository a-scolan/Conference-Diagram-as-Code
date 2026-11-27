# Laboratoire des diffs LikeC4 — AleFest Coffee

Ce dossier sert à tester les [diffs de modèle LikeC4](https://likec4.dev/dsl/diff/) (LikeC4 1.61.0) sur le cas AleFest, et à juger s'ils tiennent sur un écran de conférence.

Il est isolé du diaporama : `pnpm run build` ne construit que `projects/coffee-v1` et `projects/coffee-v2` (voir `../../build-single-assets.js`). Rien ici n'est publié avec la présentation.

## Contenu

| Chemin | Rôle |
|---|---|
| [`apercu/index.html`](apercu/index.html) | Aperçu de l'atelier gradué (`modele/`). S'ouvre par double-clic, sans serveur. |
| [`apercu-v1-vers-v2/index.html`](apercu-v1-vers-v2/index.html) | Aperçu du passage réel V1 → V2 écrit comme un seul diff (`v1-vers-v2/`). |
| `modele/` | Extrait du comptoir V1 et trois petits diffs : `notification` (01), `tablette` (02), `statut` (03). |
| `v1-vers-v2/` | Copie figée de `coffee-v1/system-model.c4` et diff `v2` qui reconstruit la structure V2 (10 → 27 éléments, 13 → 37 relations). |
| `exercices/` | Deux diffs à copier dans une copie jetable : `conflit.c4.txt` et `invalide.c4.txt`. Leur extension `.txt` les tient hors du projet. |
| `construire-apercus.ps1` | Valide puis reconstruit les deux aperçus. |
| `preparer-essai.ps1` | Copie l'atelier dans `%TEMP%` pour les essais qui modifient les fichiers. |

## Lire un aperçu

Le panneau **Model state**, en haut à droite, affiche « As-is (no diff) » par défaut. Choisissez un diff : la vue passe en mode **Changes**. Trois modes partagent la même mise en page :

- **As-is** : le modèle avant le diff ;
- **Changes** : les deux états superposés. Vert = ajouté, rouge estompé = retiré, orange = modifié ;
- **To-be** : le modèle après le diff.

Le bandeau « This view is changed by the diff » signale les vues touchées. On compare **un seul diff à la fois**. Le choix suit la navigation entre vues, mais il n'est pas dans l'URL : un rechargement revient à « As-is (no diff) ».

## Parcours dans `apercu/`

| Vue | Diff | Ce qu'on doit voir |
|---|---|---|
| Départ / `notification_ciblee` | 01 | Changes : Notifications, Application Festival et deux liens en vert ; RabbitMQ en orange (tag `#mobile`, métadonnée et lien ajoutés depuis un **second fichier** du même diff). Le cadre « Système Festival » est vert parce qu'il entre **dans la vue** ; le système existe déjà dans le modèle. As-is : 3 nœuds. To-be : 6 nœuds. |
| `ensemble` | 01 | Le même changement, noyé dans les 10 nœuds du comptoir. Comparez la lisibilité avec la vue précédente. |
| `poste` | 02 | L'écran barista et ses deux liens en rouge estompé, la tablette et ses deux liens en vert. |
| `suivi` | 03 | Grâce à `multiple true`, chaque relation a sa flèche : « Créer la commande » inchangée, « Consulter le statut » en rouge, « Diffuser le statut » en vert dans l'autre sens. |
| `ensemble` | 03 | Sans `multiple`, les deux relations comptoir → commandes sont fusionnées : la flèche devient orange au lieu de montrer un retrait. |
| `prise_en_charge` (dynamique) | 02 | Changes : toute la séquence en rouge. To-be : vue vide, car appliquer le diff supprime les étapes qui passent par l'écran. |
| `futur_visible` | 01 | As-is : le cadre du stand et RabbitMQ. To-be : Notifications et l'application en plus. Voir la limite sur `view of` plus bas. |

## Parcours dans `apercu-v1-vers-v2/`

| Vue | Ce qu'on doit voir avec le diff `v2` |
|---|---|
| `c2_containers` (Départ) | As-is : la V1 exacte (10 nœuds, 9 liens). Changes : 3 conteneurs verts, 6 liens verts et **6 liens orange**. L'orange vient des composants C3 ajoutés dans les conteneurs, pas d'un changement visible au niveau C2. |
| `c2_mobile` | La lecture ciblée : 4 nœuds verts. Il reste 3 liens orange : le comptoir reformulé en « fallback » et deux liens marqués par l'ajout des composants C3. |
| `c3_components` | Le choc structurel : 27 nœuds dont 17 verts, 21 liens ajoutés, 5 retirés. Les liens rouges sont des liens entre conteneurs que la vue remplace par leur détail composant ; ils ne sont pas supprimés du modèle. |
| `c1_context` | 3 liens ajoutés et 1 modifié, mais rien ne dit au public lesquels comptent. |
| `order_counter_flow` | Le parcours comptoir n'a pas changé, mais ses 5 liens sont orange, pour la même raison qu'en C2. |
| `order_mobile_flow` | Sans diff : le tronçon commun (6 étapes). To-be : le parcours complet (12 étapes). |

Ce que la transcription V1 → V2 ne peut pas exprimer : un diff n'ajoute que des éléments, des relations, des tags, des liens et des métadonnées. Les nouveaux titres (« Festival System » → « Système Festival »), descriptions et icônes de la V2 sont donc absents. Les reformulations cosmétiques des libellés de relations sont omises ; seule celle du comptoir (« Commande au comptoir (fallback) ») est reproduite, par retrait puis ajout.

## Commandes sans risque

Depuis `modele/` ou `v1-vers-v2/`, `pnpm exec likec4` utilise la version installée dans `presentation/node_modules` :

```powershell
pnpm exec likec4 validate .
pnpm exec likec4 diff list
pnpm exec likec4 diff apply notification --dry-run          # affiche le résultat sans écrire
pnpm exec likec4 safe-delete alefestCoffee.baristaScreen --dry-run
```

Résultats attendus dans `modele/` :

- `diff list` : `notification` (+2 éléments, +2 relations, 1 élément modifié, 4 vues), `tablette` (+1/−1 élément, +2 relations, 3 vues), `statut` (+1/−1 relation, 2 vues).
- `safe-delete … --dry-run` : 1 élément et 2 relations retirés, 3 vues touchées, `barista` signalé comme orphelin, 2 étapes dynamiques retirées seulement sur demande, et une référence à corriger à la main dans `02-variantes.c4` ligne 4.

Le serveur MCP LikeC4 donne les mêmes informations avec `list-diffs` et `removal-impact` sur le projet `alefest-diffs`.

## Essais qui modifient les fichiers

Ces dossiers ne sont pas suivis par Git : `git restore` ne les rétablirait pas. Travaillez sur une copie :

```powershell
powershell -ExecutionPolicy Bypass -File .\preparer-essai.ps1
```

Le script affiche le chemin de la copie et la commande `$likec4 = '…\likec4.cmd'` à utiliser : hors du dépôt, `pnpm exec` ne trouve pas la version locale. Résultats observés avec la 1.61.0 :

| Essai (dans la copie de `modele/`) | Résultat |
|---|---|
| `& $likec4 diff apply notification` | Les éléments et relations entrent dans `comptoir.c4`, `eventBus` reçoit son tag et sa métadonnée. Les deux fichiers `01-*.c4` restent, vides : l'apply supprime le titre, la description et les commentaires du diff. |
| `& $likec4 diff apply tablette` | Le projet reste valide, mais `prise_en_charge` n'a plus aucune étape. |
| `& $likec4 diff discard statut` | Le diff disparaît, le modèle ne change pas. |
| Copier `..\exercices\conflit.c4.txt` en `conflit.c4`, puis `validate` | Valide, avec 2 avertissements de chevauchement : `statut` et `statutConcurrent` retirent la même relation. |
| `& $likec4 diff apply statut` | Refusé (code 1) tant que le chevauchement n'est pas accepté. |
| `& $likec4 diff apply statut --accept-overlaps` | Appliqué. `statutConcurrent` devient invalide (« No relation matches ») et la commande renvoie 1. `diff discard statutConcurrent` rétablit un projet valide, mais laisse `conflit.c4` vide. |
| Copier `..\exercices\invalide.c4.txt` en `invalide.c4` | `validate` échoue ; `diff apply obsolete` refuse avec « Diff obsolete has errors ». |
| `& $likec4 safe-delete alefestCoffee.baristaScreen --orphans --dynamic-steps` | Retire l'écran, le barista orphelin, leurs relations, les prédicats de vues et les étapes dynamiques. Le diff `tablette` n'est jamais modifié : il garde 3 erreurs et la commande renvoie 1. |
| Dans la copie de `v1-vers-v2/` : `& $likec4 diff apply v2` | `v1-modele.c4` prend exactement la structure V2 (27 éléments, 37 relations) ; le projet reste valide. |

Autres points d'entrée, qui demandent les sources : dans VS Code, les actions de code **Apply diff**, **Discard diff** et **Safe delete** sur le nom du diff ou de l'élément ; dans le [playground](https://playground.likec4.dev), **Review and apply** puis **Roll back**. Le serveur de développement fonctionne aussi : `pnpm exec likec4 start` dans `modele/`.

## Limites constatées avec LikeC4 1.61.0

- **Une vue `view of` sur un élément ajouté ne s'ouvre pas.** La documentation la dit disponible en To-be, et `diff list` la compte bien (`futur`). Pourtant, l'aperçu statique comme `likec4 start` affichent « View not found », même en To-be. `futur_visible` contourne le problème avec une vue sans `of`.
- **Un cadre présent seulement en To-be vide le mode As-is.** Si une vue n'affiche le cadre d'un système qu'après le diff, ce cadre est « ajouté » ; en As-is, il disparaît avec ses enfants inchangés. `notification_ciblee` et `futur_visible` incluent donc explicitement `alefestCoffee`.
- **Le mode As-is d'une vue dynamique est faux.** Sur `order_mobile_flow`, il montre 3 liens aux libellés décalés au lieu des 6 étapes du tronçon commun. Pour l'état « avant » d'une séquence, utilisez « As-is (no diff) ».
- **Les couleurs du diff se mélangent à celles du modèle.** Les systèmes externes sont roses avec une bordure en tirets, le Barista est vert, et les barres de couleur sous les nœuds signalent des tags (la barre rouge de RabbitMQ est le tag `#mobile`).
- **Un diff n'en empile pas un autre.** Séparer C2 et C3 en deux diffs crée un chevauchement (« utilise un élément que seul l'autre ajoute »), et le panneau n'en compare qu'un seul.

## Recommandation pour la scène

Le diff global V1 → V2 ne se lit pas en projection. En C3, le public voit un mur de vert. En C2, les liens orange ne correspondent à rien de visible, et les liens rouges suggèrent des suppressions qui n'existent pas. Les deux projets séparés du diaporama racontent mieux la refonte.

Le diff reste utile s'il est petit et montré dans une vue ciblée : « 01 · Prévenir le festivalier » sur la vue de départ se lit en quelques secondes. Basculez As-is → To-be, comme le curseur avant/après de la slide 25, puis terminez sur Changes pour résumer. Pour V1 → V2, `c2_mobile` est le seul candidat raisonnable.

## Reconstruire

```powershell
powershell -ExecutionPolicy Bypass -File .\construire-apercus.ps1
```

`v1-vers-v2/v1-modele.c4` est une copie de `projects/coffee-v1/system-model.c4`. Si la V1 change, recopiez le fichier et vérifiez `pnpm exec likec4 validate .` dans `v1-vers-v2/` avant de reconstruire.
