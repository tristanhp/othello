/* Othello en Prolog - point d'entree */

:- initialization(main, main).

:- ensure_loaded(load).

main :-
    afficherAccueil,
    lireChoix(["1", "2"], Mode),
    lancerMode(Mode).

afficherAccueil :-
    nl,
    writeln("=== Othello ==="),
    writeln("1. Match humain contre humain"),
    writeln("2. Match humain contre IA").

lancerMode("1") :-
    game:jouerPartie.
lancerMode("2") :-
    afficherChoixIA,
    lireChoix(["1", "2", "3"], ChoixIA),
    strategieIA(ChoixIA, Strategie),
    writeln("Vous jouez noir ; l'IA joue blanc."),
    game:jouerPartie(humain, ia(Strategie), _).

afficherChoixIA :-
    nl,
    writeln("Choisissez l'algorithme de l'IA :"),
    writeln("1. Aleatoire"),
    writeln("2. Minimax"),
    writeln("3. Alpha-beta").

strategieIA("1", ai_random).
strategieIA("2", ai_minimax).
strategieIA("3", ai_alphabeta).

lireChoix(ChoixValides, Choix) :-
    write("> "),
    read_line_to_string(user_input, Entree),
    (   Entree == end_of_file
    ->  throw(error(end_of_file,
                    context(main:lireChoix/2, "Saisie interrompue")))
    ;   (   memberchk(Entree, ChoixValides)
        ->  Choix = Entree
        ;   writeln("Choix invalide. Reessayez."),
            lireChoix(ChoixValides, Choix)
        )
    ).
