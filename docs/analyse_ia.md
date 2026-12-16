# Analyse quantitative des IA

Support de discussion pour la démo. Les chiffres viennent de
`make bench-complet` (Intel i9-13900H, SWI-Prolog 11.0.0) et sont enregistrés
dans `bench/resultats/`. Les temps dépendent de la machine, les résultats des
duels non.

## À retenir

1. **Alpha-bêta évalue 5 fois moins de positions que minimax** à la
   profondeur 4 (1 761 contre 8 821), pour la même valeur de coup.
2. **Chaque niveau de profondeur supplémentaire aide** (67 à 87 % des points
   contre le niveau inférieur), mais multiplie le temps par 5 environ.
3. **La principale faiblesse de jeu est l'heuristique.** En ajoutant la
   mobilité et une correction des coins, l'IA marque 80,5 % des points contre
   l'ancienne à profondeur égale, et 78 % contre l'ancienne avec un niveau de
   plus, alors qu'elle réfléchit 3 fois moins longtemps.
4. **La principale faiblesse de vitesse est le test de fin de partie**, qui
   prend 90 % du temps d'une évaluation.

## Déroulé de la démo

| Commande | Durée | Contenu |
|---|---|---|
| `make bench` | environ 35 s | coût d'un coup et 3 duels de 20 parties, en direct |
| `make bench-resultats` | immédiat | résultats complets déjà enregistrés |
| `make run` | libre | jouer contre l'IA améliorée (choix 4) |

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
- **Réglage et test séparés.** Le poids de la mobilité a été choisi sur les
  ouvertures 1 à 50, les duels ci-dessous utilisent les ouvertures 101 à 150.
- **Règles vérifiées.** Le nombre de suites de coups depuis le départ (perft)
  est égal aux valeurs connues jusqu'à la profondeur 6 (8 200).

## Résultats

### Coût d'un coup selon la profondeur

Moyenne sur 15 positions (début, milieu et fin de partie).

| Profondeur | Minimax : évaluations | Minimax : ms | Alpha-bêta : évaluations | Alpha-bêta : ms |
|---|---|---|---|---|
| 1 | 9 | 2 | 9 | 2 |
| 2 | 81 | 18 | 48 | 11 |
| 3 | 866 | 184 | 351 | 74 |
| 4 | 8 821 | 1 855 | 1 761 | 398 |
| 5 | non mesuré | non mesuré | 11 375 | 2 444 (max 10 803) |

L'élagage ne sert à rien à la profondeur 1, puis son gain augmente : 59 %
d'évaluations en moins à la profondeur 3, 80 % à la profondeur 4.

### Coût selon le moment de la partie (alpha-bêta, profondeur 3)

| Moment | Tours joués | Coups légaux | Évaluations | ms |
|---|---|---|---|---|
| Début | 8 | 7,0 | 163 | 47 |
| Milieu | 26 | 11,4 | 692 | 147 |
| Fin | 44 | 9,2 | 199 | 29 |

### Duels (100 parties chacun)

Le chiffre du nom est la profondeur. `alphabeta` et `minimax` utilisent
l'heuristique d'origine (grille du cours).

| IA 1 | IA 2 | V/N/D | Points IA 1 | IC 95 % | Écart moyen (pions) |
|---|---|---|---|---|---|
| alphabeta1 | aléatoire | 86/2/12 | 87,0 % | 79,0 à 92,2 | +15,4 |
| alphabeta3 | aléatoire | 92/1/7 | 92,5 % | 85,6 à 96,2 | +18,1 |
| matériel3 | aléatoire | 78/3/19 | 79,5 % | 70,6 à 86,2 | +15,6 |
| **complet3** | aléatoire | 99/0/1 | 99,0 % | 94,6 à 99,8 | +38,1 |
| alphabeta2 | alphabeta1 | 86/1/13 | 86,5 % | 78,4 à 91,9 | +15,2 |
| alphabeta3 | alphabeta2 | 73/0/27 | 73,0 % | 63,6 à 80,7 | +11,0 |
| alphabeta4 | alphabeta3 | 67/0/33 | 67,0 % | 57,3 à 75,4 | +7,6 |
| minimax3 | alphabeta3 | 50/6/44 | 53,0 % | 43,3 à 62,5 | -0,3 |
| alphabeta3 | matériel3 | 83/2/15 | 84,0 % | 75,6 à 89,9 | +13,1 |
| coins3 | alphabeta3 | 59/3/38 | 60,5 % | 50,7 à 69,5 | +7,2 |
| mobilité3 | alphabeta3 | 76/3/21 | 77,5 % | 68,4 à 84,6 | +12,5 |
| **complet3** | alphabeta3 | 80/1/19 | 80,5 % | 71,7 à 87,1 | +19,1 |
| **complet3** | alphabeta4 | 78/0/22 | 78,0 % | 68,9 à 85,0 | +17,4 |

Minimax et alpha-bêta sont de même force, comme prévu. Ils ne jouent pas
toujours le même coup : à valeur égale, minimax garde le plus grand coup dans
l'ordre des termes, alpha-bêta le premier trouvé.

## Faiblesses mesurées

**L'heuristique d'origine perd encore contre le hasard.** À la profondeur 3,
7 défaites sur 100. La grille a deux défauts :

- elle ignore la mobilité, c'est-à-dire le nombre de coups disponibles ;
- elle pénalise toujours les cases voisines d'un coin, même quand le coin est
  déjà pris et que le danger a disparu.

**L'évaluation passe son temps ailleurs.** `evaluer/3` prend 182 µs, dont
164 µs dans `finPartie/1`. Ce prédicat construit la liste complète des coups
alors qu'il suffit de savoir s'il en existe un.

**Le temps de réponse n'est pas maîtrisé.** La profondeur est fixe : à la
profondeur 5, un coup prend 2,4 s en moyenne mais jusqu'à 10,8 s.

## Amélioration réalisée

`heuristics:evaluerComplet/3` ajoute deux termes à la valeur de position :

```
valeur = position + 10 * (mes coups - coups adverses) + correction des coins
```

La correction annule la valeur des cases voisines d'un coin occupé. Les duels
séparent l'effet des deux termes : 77,5 % pour la mobilité seule, 60,5 % pour les
coins seuls (effet à peine significatif), 80,5 % pour les deux.
L'essentiel du gain vient donc de la mobilité : l'écart entre 77,5 et 80,5 % est
trop faible pour prouver que les coins ajoutent quelque chose.

Le prix est une évaluation 2 fois plus lente (356 µs contre 182). Un coup à la
profondeur 3 passe de 74 à 119 ms, ce qui reste bien moins que les 398 ms de
l'ancienne IA à la profondeur 4, qu'elle bat pourtant.

L'ancienne IA est inchangée (choix 3 du menu), la nouvelle est le choix 4.

## Pistes suivantes

Elles ne sont pas réalisées. Seule la première a été essayée, sur un prototype.

1. **Test de fin de partie rapide** : remplacer la liste des coups par
   `\+ coupValide(P, J, _, _)`. Sur 12 positions à la profondeur 3, la recherche
   d'origine passe de 88 à 35 ms (2,5 fois plus rapide) sans changer les valeurs.
   Le gain serait nul pour `evaluerComplet`, qui a besoin de compter les coups.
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
- Un seul poids de mobilité (10) a été retenu, après un essai à 25 de force
  comparable. Le réglage n'est pas optimisé.
- Les duels sont lancés dans des processus séparés, et non des threads : avec
  des threads, SWI-Prolog 11.0.0 s'est arrêté une fois sur une erreur interne de
  son ramasse-miettes.
