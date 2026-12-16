/*  Tests des règles du jeu

    Vérifie les coups possibles, le retournement des pions,
    la passe et le calcul du vainqueur.
*/

:- module(test_rules, []).

:- use_module(library(plunit)).
:- use_module('../src/rules').

% N est le nombre de suites de Prof tours depuis Plateau (« perft »). Un passe
% compte pour un tour.
perft(0, _, _, 1) :-
    !.                              % coupure rouge : sans elle, Prof deviendrait négatif
perft(Prof, P, J, N) :-
    P1 is Prof - 1,
    adversaire(J, A),
    coupsPossibles(P, J, Coups),
    (   Coups = [_|_]
    ->  aggregate_all(sum(M),
                      ( member((L, C), Coups),
                        once(jouerCoup(P, J, L, C, NP)),
                        perft(P1, NP, A, M) ),
                      N)
    ;   doitPasser(P, A)
    ->  N = 1
    ;   perft(P1, P, A, N)
    ).

% Nombre de pions sur le plateau, toutes couleurs confondues.
nbPions(P, N) :-
    score(P, noir, X),
    score(P, blanc, Y),
    N is X + Y.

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

% Valeurs de référence connues du perft d'Othello : vérifie d'un coup la
% génération des coups et les retournements sur des milliers de positions.
test(perft, [forall(member(Prof-Attendu, [1-4, 2-12, 3-56, 4-244, 5-1396, 6-8200])),
             N == Attendu]) :-
    plateau_init(P),
    perft(Prof, P, noir, N).

% Sur des positions variées, chaque coup légal pose exactement un pion et en
% retourne au moins un.
test(invariants_coup, [forall((between(1, 10, G), member(T, [10, 25, 40])))]) :-
    ouverture(G, T, P, J),
    nbPions(P, N),
    score(P, J, S),
    coupsPossibles(P, J, Coups),
    forall(member((L, C), Coups),
           ( once(jouerCoup(P, J, L, C, NP)),
             nbPions(NP, N1), N1 =:= N + 1,
             score(NP, J, S1), S1 >= S + 2 )).

:- end_tests(rules).
