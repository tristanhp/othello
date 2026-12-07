/* Othello en Prolog - point d'entree */

:- initialization(main, main).

:- ensure_loaded(load).

main :-
    game:jouerPartie.
