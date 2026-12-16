/*  Tests des heuristiques

    Vérifie chaque critère (matériel, mobilité, position),
    la phase de partie et l'évaluation complète.
*/

:- module(test_heuristics, []).

:- use_module(library(plunit)).
:- use_module('../src/heuristics').
:- use_module('../src/rules').

:- begin_tests(heuristics).

% Plateau de départ (le même que dans board.pl)
depart(P) :- board:plateau_init(P).

% Plateau rempli d'une seule couleur
plein(Couleur, P) :-
    length(Ligne, 8), maplist(=(Couleur), Ligne),
    length(P, 8), maplist(=(Ligne), P).

%%%%%%%% CRITERES %%%%%%%%

test(normaliser) :-
    heuristics:normaliser(3, 1, 50),    % 100 * (3 - 1) / (3 + 1)
    heuristics:normaliser(0, 0, 0),     % Pas de division par 0
    heuristics:normaliser(0, 5, -100).

test(phases) :-
    heuristics:phase(4, debut),
    heuristics:phase(30, milieu),
    heuristics:phase(60, fin).

test(case_normale) :-
    depart(P),
    heuristics:valeurCase(P, 2, 2, -250). % Coin (1, 1) vide : case X pénalisée

test(case_coin_pris) :-
    depart(P),
    once(rules:modifierCase(P, 1, 1, blanc, NP)),
    heuristics:valeurCase(NP, 2, 2, 0),   % Coin (1, 1) pris : plus de pénalité
    heuristics:valeurCase(NP, 1, 2, 0),
    heuristics:valeurCase(NP, 2, 7, -250). % Le coin (1, 8) est toujours vide

%%%%%%%% EVALUATION %%%%%%%%

test(depart_equilibre) :-
    depart(P),
    evaluer(P, noir, 0),                % Position symétrique : personne n'est avantagé
    evaluer(P, blanc, 0).

test(coin_avantage) :-
    depart(P),
    once(rules:modifierCase(P, 1, 1, noir, NP)), % On donne le coin (1, 1) à noir
    evaluer(NP, noir, VN),
    evaluer(NP, blanc, VB),
    VN > 0,                             % Bon pour noir...
    VB =:= -VN.                         % ...et autant mauvais pour blanc

test(fin_partie_gagnee) :-
    plein(noir, P),
    evaluer(P, noir, VN),
    evaluer(P, blanc, VB),
    VN =:= 640000,                      % 10000 * (64 - 0)
    VB =:= -640000.

% Les heuristiques sont à somme nulle : ce que gagne l'un, l'autre le perd.
test(somme_nulle, [forall((member(H, [evaluer, evaluerGrille, evaluerMateriel, evaluerComplet]),
                           between(1, 5, G), member(T, [10, 30, 60]))),
                   VN =:= -VB]) :-
    tournament:ouverture(G, T, P, _),
    call(heuristics:H, P, noir, VN),
    call(heuristics:H, P, blanc, VB).

% Sans mobilité ni coins, la variante redonne exactement evaluerGrille/3.
test(variante_neutre, [forall((between(1, 5, G), member(T, [10, 30, 60]))), V1 =:= V2]) :-
    tournament:ouverture(G, T, P, J),
    heuristics:evaluerGrille(P, J, V1),
    heuristics:evaluerAvec(0, non, P, J, V2).

% Le poids de mobilité multiplie la différence du nombre de coups
% (ici noir a 1 coup, blanc 0).
test(mobilite, V1 - V0 =:= 10) :-
    plateaux:plateau([4-1-noir, 4-2-blanc], P),
    heuristics:evaluerAvec(0, non, P, noir, V0),
    heuristics:evaluerAvec(10, non, P, noir, V1).

% Coin pris : la case voisine n'est plus pénalisée (-150). Coin libre : elle
% le reste.
test(coin_pris, V1 - V0 =:= 150) :-
    plateaux:plateau([1-1-noir, 1-2-noir, 4-4-noir, 4-5-blanc], P),
    heuristics:evaluerAvec(0, non, P, noir, V0),
    heuristics:evaluerAvec(0, oui, P, noir, V1).
test(coin_libre, V1 =:= V0) :-
    plateaux:plateau([1-2-noir, 4-4-noir, 4-5-blanc], P),
    heuristics:evaluerAvec(0, non, P, noir, V0),
    heuristics:evaluerAvec(0, oui, P, noir, V1).

:- end_tests(heuristics).
