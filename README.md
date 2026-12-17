# Othello en Prolog

Projet ALIA (4IF, INSA Lyon) : un jeu d'Othello en SWI-Prolog et plusieurs
IA (aléatoire, minimax, alpha-bêta) avec différentes heuristiques, comparées
entre elles par des tournois.

## Prérequis

- SWI-Prolog ≥ 9 (développé avec la 11.0.0)
- `make`

## Lancer et tester

```bash
make run    # lance main.pl
make test   # lance les tests plunit (tests/test_*.pl)
make bench  # démo chiffrée des IA (environ 2 min)
```

`make bench-complet` refait toutes les mesures (plusieurs minutes) et
`make bench-resultats` affiche les dernières enregistrées. L'analyse est dans
[docs/analyse_ia.md](docs/analyse_ia.md).

### Menu de jeu

`make run` demande qui joue noir (joueur A) puis blanc (joueur B) : humain,
IA aléatoire, minimax ou alpha-bêta. Pour minimax et alpha-bêta, on choisit
ensuite l'heuristique et la profondeur (1 à 5). Un humain saisit ses coups
sous la forme `ligne,colonne`, par exemple `3,5`.

Quand deux IA s'affrontent, on peut enchaîner les coups ou attendre Entrée
après chacun. À la profondeur 4, minimax peut mettre une dizaine de secondes
par coup ; alpha-bêta répond en une seconde environ.

## Architecture prévue

```
main.pl              point d'entrée (make run)
load.pl              charge tous les modules (utilisé par main et les tests)
src/
  board.pl           représentation du plateau 8x8, accès aux cases, affichage
  rules.pl           coups légaux, retournements, passe, fin de partie
  game.pl            boucle de jeu, alternance des joueurs
  heuristics.pl      fonctions d'évaluation (matériel, mobilité, coins…)
  tournament.pl      parties IA contre IA et statistiques
  mesures.pl         temps de calcul et positions évaluées
  menu.pl            choix des joueurs, de l'heuristique et de la profondeur
  gui.pl             affichage et saisie pour le joueur humain
  ai/
    random.pl        IA aléatoire (référence)
    minimax.pl       minimax à profondeur limitée
    alphabeta.pl     minimax avec élagage alpha-bêta
bench/
  bench.pl           banc d'essai (make bench, make bench-complet)
  resultats/         mesures enregistrées (CSV)
docs/
  analyse_ia.md      analyse des résultats, faiblesses, améliorations
tests/
  run_tests.pl       lanceur des tests (make test)
  test_*.pl          tests plunit
```

Chaque fichier de `src/` est un module. Les modules d'IA s'appellent
`ai_random`, `ai_minimax` et `ai_alphabeta` (pour ne pas entrer en conflit
avec `library(random)`).
