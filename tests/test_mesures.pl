/*  Tests des mesures de coût

    Le nombre de positions évaluées est vérifié exactement ; les temps, qui
    dépendent de la machine, doivent seulement être positifs.
*/

:- module(test_mesures, []).

:- use_module(library(plunit)).
:- use_module('../src/mesures').
:- use_module('../src/heuristics').
:- use_module(plateaux).

:- begin_tests(mesures).

test(positions, N == 5) :-
    positions(8, [1, 2, 3, 4, 5], Ps),
    length(Ps, N).

% Minimax évalue toutes les feuilles : 4, 12, 56 depuis le départ.
test(feuilles_minimax, [forall(member(Prof-Attendu, [1-4, 2-12, 3-56])), N == Attendu]) :-
    depart(P),
    coutRecherche(minimax, Prof, heuristics:evaluer, P-noir, cout(N, _)).

test(alphabeta_evalue_moins, true((NAB < NMM, Ms >= 0))) :-
    positions(20, [1], [Position]),
    coutRecherche(alphabeta, 3, heuristics:evaluer, Position, cout(NAB, Ms)),
    coutRecherche(minimax, 3, heuristics:evaluer, Position, cout(NMM, _)).

test(cout_moyen, M-Max == cout(3.0, 2.0)-3) :-
    coutMoyen([cout(2, 1), cout(4, 3)], M, Max).

test(temps_unitaire, true(T >= 0)) :-
    tempsUnitaire(fail, 10, T).

:- end_tests(mesures).
