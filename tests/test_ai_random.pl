/*  Tests de l'IA aléatoire

    Le choix est aléatoire : on ne teste donc que ses propriétés (le coup
    est légal, tous les coups peuvent sortir, échec sans coup) et qu'une
    partie complète se termine. Plateaux construits avec plateaux.pl.
*/

:- module(test_ai_random, []).

:- use_module(library(plunit)).
:- use_module('../src/rules').
:- use_module('../src/ai/random').
:- use_module(plateaux).

:- begin_tests(ai_random).

test(ia_noir, Coups-Coup == [(2, 4)]-(2, 4)) :-
    plateau([2-2-noir, 2-3-blanc], P),
    ai_random(P, noir, Coups, Coup).

test(ia_blanc, Coup == (2, 1)) :-
    plateau([2-2-noir, 2-3-blanc], P),
    coupsPossibles(P, blanc, Coups),
    ai_random(P, blanc, Coups, Coup).

test(passe_blanc_puis_coup_noir) :-
    plateau([1-1-noir, 1-2-blanc], P),
    with_output_to(string(_),
                   game:boucleJeu(P, blanc, ia(ai_random), ia(ai_random), Resultat)),
    assertion(Resultat == resultat(noir, 3, 0)).

test(une_seule_solution_par_appel, [forall(member(Joueur, [noir, blanc]))]) :-
    depart(P),
    coupsPossibles(P, Joueur, Coups),
    findall(C, ai_random(P, Joueur, Coups, C), [Coup]),
    assertion(memberchk(Coup, Coups)).

% Le coup rendu est toujours dans la liste des coups légaux.
test(coup_legal, [forall(between(1, 20, _)), true(memberchk(Coup, Coups)), nondet]) :-
    depart(P),
    coupsPossibles(P, noir, Coups),
    ai_random(P, noir, Coups, Coup).

test(tous_les_coups_possibles, Vus == [(2, 4), (6, 4)]) :-
    plateau([2-2-noir, 2-3-blanc, 6-2-noir, 6-3-blanc], P),
    findall(C, (between(1, 100, _), ai_random(P, noir, _, C)), Tirages),
    sort(Tirages, Vus).

test(liste_incomplete, fail) :-
    depart(P),
    ai_random(P, noir, [(3, 5)], _).

% Aucun coup légal : l'IA échoue (la passe est gérée par game.pl).
test(sans_coup, fail) :-
    plateau([1-1-noir, 1-2-blanc], P),
    ai_random(P, blanc, _, _).

% Via la vraie boucle de jeu : une partie complète aléatoire contre aléatoire.
test(partie_complete, [true(memberchk(Gagnant, [noir, blanc, egalite])), nondet]) :-
    with_output_to(string(_),
                   game:jouerPartie(ia(ai_random), ia(ai_random),
                                    resultat(Gagnant, _, _))).

:- end_tests(ai_random).
