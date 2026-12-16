/*  Tests des tournois

    Ouvertures reproductibles, parties complètes et calcul des bilans.
*/

:- module(test_tournament, []).

:- use_module(library(plunit)).
:- use_module('../src/tournament').
:- use_module('../src/ai/random').
:- use_module('../src/ai/alphabeta').
:- use_module(plateaux).

% IA de test : joue toujours le premier coup légal.
premier(_, _, [Coup|_], Coup).

% IA de test fautive : joue un coup illégal.
tricheur(_, _, _, (4, 4)).

:- begin_tests(tournament).

test(ouverture_vide, P-J == D-noir) :-
    depart(D),
    ouverture(1, 0, P, J).

% Même graine, même plateau.
test(ouverture_reproductible, P1-J1 == P2-J2) :-
    ouverture(7, 10, P1, J1),
    ouverture(7, 10, P2, J2).

% Des graines différentes donnent des ouvertures variées.
test(ouvertures_variees, true(N > 15)) :-
    findall(P, (between(1, 20, G), ouverture(G, 6, P, _)), Ps),
    sort(Ps, Distincts),
    length(Distincts, N).

% Partie déjà finie : l'écart est celui du plateau.
test(partie_finie, Ecart == -1) :-
    plateau([1-1-noir, 5-5-blanc, 8-8-blanc], P),
    partie(ai_random:ai_random, ai_random:ai_random, P, noir, Ecart).

% Noir ne peut pas jouer : il passe et blanc prend son dernier pion.
test(partie_passe, Ecart == -3) :-
    plateau([1-1-blanc, 1-2-noir], P),
    partie(test_tournament:premier, test_tournament:premier, P, noir, Ecart).

test(coup_illegal, throws(error(domain_error(coup_legal, _), _))) :-
    depart(P),
    partie(test_tournament:tricheur, test_tournament:premier, P, noir, _).

% Une IA déterministe contre elle-même : les deux parties d'une ouverture
% sont identiques, donc les écarts s'annulent.
test(duel_miroir, V-E == D-0.0) :-
    duel(test_tournament:premier, test_tournament:premier, [1, 2, 3], bilan(V, _, D, E)).

test(bilan, B == bilan(2, 1, 1, 2.5)) :-
    bilan([10, 0, -4, 4], B).

% Valeurs de référence de l'intervalle de Wilson pour 50/100 et 10/10.
test(intervalle_moitie, true((T =:= 50, abs(B - 40.4) < 0.1, abs(H - 59.6) < 0.1))) :-
    intervalle(bilan(50, 0, 50, 0.0), T, B, H).
test(intervalle_toutes_gagnees, true((T =:= 100, abs(B - 72.2) < 0.1, abs(H - 100) < 0.01))) :-
    intervalle(bilan(10, 0, 0, 0.0), T, B, H).

% Alpha-bêta bat nettement l'aléatoire.
test(alphabeta_bat_aleatoire, true(V > D)) :-
    numlist(1, 5, Graines),
    duel(ai_alphabeta:ai_alphabeta, ai_random:ai_random, Graines, bilan(V, _, D, _)).

:- end_tests(tournament).
