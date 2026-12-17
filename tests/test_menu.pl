/*  Tests du menu de jeu

    Les saisies au clavier sont simulées en remplaçant user_input par une
    chaîne ; l'affichage est capturé.
*/

:- module(test_menu, []).

:- use_module(library(plunit)).
:- use_module('../src/menu').
:- use_module('../src/rules').
:- use_module(plateaux).

% Exécute But avec Saisie comme entrée clavier ; Sortie est le texte affiché.
:- meta_predicate avecSaisie(+, 0, -).
avecSaisie(Saisie, But, Sortie) :-
    stream_property(Ancien, alias(user_input)),
    setup_call_cleanup(
        ( open_string(Saisie, Flux), set_stream(Flux, alias(user_input)) ),
        with_output_to(string(Sortie), once(But)),
        ( set_stream(Ancien, alias(user_input)), close(Flux) )).

:- begin_tests(menu).

test(humain, J == humain) :-
    avecSaisie("1\n", lireJoueur("A", J), _).

test(aleatoire, J == aleatoire) :-
    avecSaisie("2\n", lireJoueur("A", J), _).

test(minimax, J == recherche(minimax, evaluerGrille, 2)) :-
    avecSaisie("3\n2\n2\n", lireJoueur("A", J), _).

test(alphabeta, J == recherche(alphabeta, evaluer, 4)) :-
    avecSaisie("4\n1\n4\n", lireJoueur("A", J), _).

% Les saisies invalides sont refusées et la question est reposée.
test(saisie_invalide, J == humain) :-
    avecSaisie("\nabc\n0\n9\n1.5\n-1\n 1 \n", lireJoueur("A", J), Sortie),
    aggregate_all(count, sub_string(Sortie, _, _, _, "Choix invalide"), 6).

test(saisie_interrompue, throws(error(end_of_file, _))) :-
    avecSaisie("4\n", lireJoueur("A", _), _).

% Chaque algorithme et chaque heuristique du menu donne un coup légal.
test(coup_legal, [forall(( member(A, [3, 4]), member(H, [1, 2, 3, 4]) ))]) :-
    format(string(Saisie), "~d\n~d\n2\n", [A, H]),
    avecSaisie(Saisie, lireJoueur("A", IA), _),
    depart(P),
    coupsPossibles(P, noir, Coups),
    with_output_to(string(_), jouerIA(IA, continu, P, noir, Coups, Coup)),
    memberchk(Coup, Coups).

test(partie_ia_contre_ia) :-
    avecSaisie("4\n1\n1\n3\n2\n1\n1\n", menu, Sortie),
    once(sub_string(Sortie, _, _, _, "Fin de partie")).

% La couleur se choisit : l'humain peut être le joueur B.
test(humain_joue_blanc, throws(error(end_of_file, _))) :-
    avecSaisie("2\n1\n", menu, _).

:- end_tests(menu).
