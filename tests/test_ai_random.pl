/*  Tests de l'IA aléatoire

    L'IA est non déterministe : on ne teste donc que ses propriétés (le coup
    est légal, tous les coups peuvent sortir, échec sans coup) et qu'une
    partie complète se termine. Plateaux construits avec plateaux.pl.
*/

:- module(test_ai_random, []).

:- use_module(library(plunit)).
:- use_module('../src/rules').
:- use_module('../src/ai/random').
:- use_module(plateaux).

:- begin_tests(ai_random).

% Le coup rendu est toujours dans la liste des coups légaux.
test(coup_legal, [forall(between(1, 20, _)), true(memberchk(Coup, Coups)), nondet]) :-
    depart(P),
    coupsPossibles(P, noir, Coups),
    ai_random(P, noir, Coups, Coup).

% Tous les coups peuvent sortir : sur 100 tirages parmi 2 coups, les deux
% apparaissent (échec avec une probabilité de 2^-99).
test(tous_les_coups_possibles, Vus == [(1, 1), (2, 2)]) :-
    Coups = [(1, 1), (2, 2)],
    findall(C, (between(1, 100, _), ai_random(_, noir, Coups, C)), Tirages),
    sort(Tirages, Vus).

% Un seul coup légal : c'est celui-là.
test(un_seul_coup, Coup == (3, 4)) :-
    ai_random(_, noir, [(3, 4)], Coup).

% Aucun coup légal : l'IA échoue (la passe est gérée par game.pl).
test(sans_coup, fail) :-
    ai_random(_, noir, [], _).

% Via la vraie boucle de jeu : une partie complète aléatoire contre aléatoire.
test(partie_complete, [true(memberchk(Gagnant, [noir, blanc, egalite])), nondet]) :-
    with_output_to(string(_),
                   game:jouerPartie(ia(ai_random), ia(ai_random),
                                    resultat(Gagnant, _, _))).

:- end_tests(ai_random).
