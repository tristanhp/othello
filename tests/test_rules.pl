/*  Tests des règles du jeu

    Vérifie les coups possibles, le retournement des pions,
    la passe et le calcul du vainqueur.
*/

:- module(test_rules, []).

:- use_module(library(plunit)).
:- use_module('../src/rules').

:- begin_tests(rules).

% Plateau de départ (le même que dans board.pl)
depart(P) :- board:plateau_init(P).

test(coups_depart_noir) :-
    depart(P),
    coupsPossibles(P, noir, Coups),
    msort(Coups, [(3,5), (4,6), (5,3), (6,4)]).

test(coup_invalide, [fail]) :-
    depart(P),
    coupValide(P, noir, 1, 1).

test(jouer_retourne) :-
    depart(P),
    jouerCoup(P, noir, 3, 5, NP),
    rules:case(NP, 3, 5, noir),         % Le pion est posé
    rules:case(NP, 4, 5, noir),         % Le pion blanc encadré est retourné
    score(NP, noir, 4),
    score(NP, blanc, 1).

test(fin_partie) :-
    length(Ligne, 8), maplist(=(noir), Ligne),
    length(P, 8), maplist(=(Ligne), P), % Plateau rempli de noir
    finPartie(P),
    gagnant(P, noir).

:- end_tests(rules).
