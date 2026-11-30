/*  Tests des heuristiques

    Vérifie la valeur de position (grille du cours) et
    l'évaluation en fin de partie.
*/

:- module(test_heuristics, []).

:- use_module(library(plunit)).
:- use_module('../src/heuristics').
:- use_module('../src/rules').

:- begin_tests(heuristics).

% Plateau de départ (le même que dans board.pl)
depart(P) :- board:plateau_init(P).

test(depart_equilibre) :-
    depart(P),
    evaluer(P, noir, 0),                % Position symétrique : personne n'est avantagé
    evaluer(P, blanc, 0).

test(coin_avantage) :-
    depart(P),
    once(rules:modifierCase(P, 1, 1, noir, NP)), % On donne le coin (1, 1) à noir
    evaluer(NP, noir, VN),
    evaluer(NP, blanc, VB),
    VN =:= 500,
    VB =:= -500.

test(fin_partie_gagnee) :-
    length(Ligne, 8), maplist(=(noir), Ligne),
    length(P, 8), maplist(=(Ligne), P), % Plateau rempli de noir
    evaluer(P, noir, VN),
    evaluer(P, blanc, VB),
    VN =:= 640000,                      % 10000 * (64 - 0)
    VB =:= -640000.

:- end_tests(heuristics).
