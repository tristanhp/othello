# Analyse quantitative des IA

Support de discussion pour la démo. Les chiffres viennent de
`make bench-complet` (Intel i9-13900H, SWI-Prolog 11.0.0) et sont enregistrés
dans `bench/resultats/`. Les temps dépendent de la machine, les résultats des
duels non : relancés, ils redonnent exactement les mêmes scores.

## À retenir

1. **Alpha-bêta évalue 5 fois moins de positions que minimax** à la
   profondeur 4 (1 761 contre 8 821), pour la même valeur de coup.
2. **Chaque niveau de profondeur supplémentaire aide** (67 à 87 % des points
   contre le niveau inférieur), mais multiplie le temps par 6 environ.
3. **La principale faiblesse de la première version était l'heuristique.**
   Les deux versions améliorées marquent environ 80 % des points contre elle à
   profondeur égale.
4. **Ces deux versions se valent** : 52,5 % en duel direct, sans écart
   significatif.

## Heuristiques comparées

| Nom | Prédicat | Contenu |
|---|---|---|
| `grille` | `evaluerGrille/3` | première version : grille du cours seule |
| `phases` | `evaluer/3` | version du jeu : matériel, mobilité et position, poids selon la phase |
| `complet` | `evaluerComplet/3` | position + 10 x mobilité, poids fixes |

`phases` et `complet` comptent 0 pour les cases voisines d'un coin déjà pris.
Le chiffre qui suit le nom est la profondeur. Sauf `minimax3` (qui utilise la
grille), toutes les IA utilisent alpha-bêta.

## Déroulé de la démo

| Commande | Durée | Contenu |
|---|---|---|
| `make bench` | environ 2 min | coût d'un coup et 5 duels de 20 parties, en direct |
| `make bench-resultats` | immédiat | résultats complets déjà enregistrés |
| `make run` | libre | jouer contre `phases` (choix 3) ou `complet` (choix 4) |

Avec 20 parties, les intervalles de confiance sont larges : en direct on montre
la tendance, les conclusions s'appuient sur les duels de 100 parties.

## Méthode

- **Ouvertures aléatoires.** Minimax et alpha-bêta sont déterministes : depuis
  le départ, ils rejoueraient toujours la même partie. Chaque partie commence
  donc par 6 coups aléatoires, fixés par une graine.
- **Couleurs échangées.** Chaque ouverture est jouée deux fois.
- **Points** : victoire 1, nul 0,5. 50 % signifie deux IA de même force.
- **IC 95 %** : intervalle de confiance de Wilson. S'il contient 50 %, on ne
  peut pas conclure. Il suppose les parties indépendantes, ce qui n'est
  qu'approché puisque deux parties partagent la même ouverture.
- **Réglage et test séparés.** Pour `complet`, le poids de la mobilité a été choisi sur les
  ouvertures 1 à 50, les duels ci-dessous utilisent les ouvertures 101 à 150.
- **Règles vérifiées.** Le nombre de suites de coups depuis le départ (perft)
  est égal aux valeurs connues jusqu'à la profondeur 6 (8 200).

## Résultats

### Coût d'un coup selon la profondeur

Moyenne sur 15 positions (début, milieu et fin de partie), avec `grille`.

| Profondeur | Minimax : évaluations | Minimax : ms | Alpha-bêta : évaluations | Alpha-bêta : ms |
|---|---|---|---|---|
| 1 | 9 | 2 | 9 | 3 |
| 2 | 81 | 22 | 48 | 14 |
| 3 | 866 | 254 | 351 | 98 |
| 4 | 8 821 | 2 472 | 1 761 | 544 |
| 5 | non mesuré | non mesuré | 11 375 | 3 238 (max 14 510) |

L'élagage ne sert à rien à la profondeur 1, puis son gain augmente : 59 %
d'évaluations en moins à la profondeur 3, 80 % à la profondeur 4.

### Coût selon l'heuristique (alpha-bêta)

| Heuristique | Une évaluation | Un coup, profondeur 3 | Un coup, profondeur 4 |
|---|---|---|---|
| `grille` | 230 µs | 98 ms | 544 ms |
| `phases` | 462 µs | 154 ms | 735 ms |
| `complet` | 478 µs | 159 ms | 711 ms |

### Coût selon le moment de la partie (`grille`, profondeur 3)

| Moment | Tours joués | Coups légaux | Évaluations | ms |
|---|---|---|---|---|
| Début | 8 | 7,0 | 163 | 59 |
| Milieu | 26 | 11,4 | 692 | 190 |
| Fin | 44 | 9,2 | 199 | 38 |

### Duels (100 parties chacun)

| IA 1 | IA 2 | V/N/D | Points IA 1 | IC 95 % | Écart moyen (pions) |
|---|---|---|---|---|---|
| grille1 | aleatoire | 86/2/12 | 87,0 % | 79,0 à 92,2 | +15,4 |
| grille3 | aleatoire | 92/1/7 | 92,5 % | 85,6 à 96,2 | +18,1 |
| materiel3 | aleatoire | 78/3/19 | 79,5 % | 70,6 à 86,2 | +15,6 |
| complet3 | aleatoire | 99/0/1 | 99,0 % | 94,6 à 99,8 | +38,1 |
| grille2 | grille1 | 86/1/13 | 86,5 % | 78,4 à 91,9 | +15,2 |
| grille3 | grille2 | 73/0/27 | 73,0 % | 63,6 à 80,7 | +11,0 |
| grille4 | grille3 | 67/0/33 | 67,0 % | 57,3 à 75,4 | +7,6 |
| minimax3 | grille3 | 50/6/44 | 53,0 % | 43,3 à 62,5 | -0,3 |
| grille3 | materiel3 | 83/2/15 | 84,0 % | 75,6 à 89,9 | +13,1 |
| coins3 | grille3 | 59/3/38 | 60,5 % | 50,7 à 69,5 | +7,2 |
| mobilite3 | grille3 | 76/3/21 | 77,5 % | 68,4 à 84,6 | +12,5 |
| complet3 | grille3 | 80/1/19 | 80,5 % | 71,7 à 87,1 | +19,1 |
| complet3 | grille4 | 78/0/22 | 78,0 % | 68,9 à 85,0 | +17,4 |
| phases3 | aleatoire | 99/0/1 | 99,0 % | 94,6 à 99,8 | +41,1 |
| phases3 | grille3 | 79/4/17 | 81,0 % | 72,2 à 87,5 | +23,0 |
| phases3 | grille4 | 63/4/33 | 65,0 % | 55,3 à 73,6 | +11,0 |
| complet3 | phases3 | 51/3/46 | 52,5 % | 42,8 à 62,0 | -2,2 |

Minimax et alpha-bêta sont de même force, comme prévu. Ils ne jouent pas
toujours le même coup : à valeur égale, minimax garde le plus grand coup dans
l'ordre des termes, alpha-bêta le premier trouvé.

## Faiblesses mesurées

**La grille seule perd encore contre le hasard** : 7 défaites sur 100 à la
profondeur 3. Elle a deux défauts :

- elle ignore la mobilité, c'est-à-dire le nombre de coups disponibles ;
- elle pénalise toujours les cases voisines d'un coin, même quand le coin est
  déjà pris et que le danger a disparu.

**L'évaluation passe son temps ailleurs.** Avec `evaluerGrille/3`, 93 % du temps
(214 µs sur 230) va au test de fin de partie. `phases` et `complet` n'ont pas ce
défaut, mais calculent les coups des deux joueurs à chaque évaluation.

**Le temps de réponse n'est pas maîtrisé.** La profondeur est fixe : à la
profondeur 5, un coup prend 3,2 s en moyenne mais jusqu'à 14,5 s.

## Améliorations réalisées

`phases` et `complet` corrigent les deux défauts de la grille.

- **Contre la grille**, à profondeur égale : 81 % pour `phases`, 80,5 % pour
  `complet`.
- **Contre la grille avec un niveau de plus**, les deux restent devant (65 % pour
  `phases`, 78 % pour `complet`), alors
  qu'elles réfléchissent plus de 3 fois moins longtemps. Mieux noter un plateau
  rapporte donc plus que chercher un niveau plus loin.
- **Entre elles** : 51 victoires, 3 nuls, 46 défaites pour `complet`, mais 2,2
  pions de moins en moyenne. Rien ne permet de les départager : faire varier les
  poids selon la phase n'apporte pas de gain visible à cette profondeur.

Les deux termes de `complet` ont été testés séparément contre la grille : 77,5 %
pour la mobilité seule, 60,5 % pour les coins seuls (effet à peine
significatif). L'essentiel du gain vient de la mobilité ; l'écart entre 77,5 et
80,5 % est trop faible pour prouver que les coins ajoutent quelque chose.

## Pistes suivantes

Elles ne sont pas réalisées. Seule la première a été essayée, sur un prototype.

1. **Test de fin de partie rapide** : remplacer la liste des coups par
   `\+ coupValide(P, J, _, _)`. Sur un prototype, la recherche avec la grille
   était 2,5 fois plus rapide sans changer les valeurs. Sans effet sur `phases`
   et `complet`, qui doivent compter les coups.
2. **Éviter les calculs en double** : `jouerCoup/5` revérifie un coup déjà
   validé par `coupsPossibles/3` et recalcule les pions à retourner.
3. **Trier les coups** (coins d'abord) : alpha-bêta élague mieux quand les bons
   coups sont examinés en premier. Aujourd'hui ils le sont ligne par ligne.
4. **Approfondissement itératif** avec une limite de temps, pour maîtriser le
   temps de réponse.
5. **Résolution exacte des dernières cases**, quand il reste peu de coups.
6. **Autre représentation du plateau** : avec une liste de listes, lire une case
   demande de parcourir la liste. Un terme composé (`arg/3`) donnerait un accès
   direct.

## Limites de l'étude

- Les IA ne sont comparées qu'entre elles, pas à des humains ni à un programme
  de référence.
- Pour `complet`, un seul poids de mobilité (10) a été retenu, après un essai à 25 de force
  comparable. Le réglage n'est pas optimisé.
- Les duels sont lancés dans des processus séparés, et non des threads : avec
  des threads, SWI-Prolog 11.0.0 s'est arrêté une fois sur une erreur interne de
  son ramasse-miettes.
