/*  Mesures de coût

    Temps de calcul et nombre de positions évaluées par une recherche, sur un
    échantillon reproductible de positions (voir tournament:ouverture/4).
*/

:- module(mesures, [positions/3, coutRecherche/5, coutMoyen/3, tempsUnitaire/3]).

:- use_module(rules).
:- use_module(tournament).
:- use_module('ai/minimax').
:- use_module('ai/alphabeta').

:- meta_predicate coutRecherche(+, +, 3, +, -).
:- meta_predicate tempsUnitaire(0, +, -).

%!  positions(+Tours, +Graines, -Positions) is det.
%
%   Positions est la liste des Plateau-Joueur obtenus après Tours tours joués
%   au hasard, une par graine, sans celles où Joueur ne peut pas jouer.

positions(Tours, Graines, Positions) :-
    findall(Plateau-Joueur,
            (   member(Graine, Graines),
                ouverture(Graine, Tours, Plateau, Joueur),
                \+ doitPasser(Plateau, Joueur)
            ),
            Positions).

%!  coutRecherche(+Algo, +Profondeur, :Heuristique, +Position, -Cout) is det.
%
%   Cherche un coup avec Algo (minimax ou alphabeta) sur Position
%   (Plateau-Joueur). Cout est le terme cout(Evaluations, Millisecondes) :
%   nombre d'appels à Heuristique et temps processeur.

coutRecherche(Algo, Profondeur, Heuristique, Plateau-Joueur, cout(N, Ms)) :-
    flag(evaluations, _, 0),
    statistics(cputime, T0),
    once(chercher(Algo, Plateau, Joueur, Profondeur, mesures:compter(Heuristique))),
    statistics(cputime, T1),
    flag(evaluations, N, N),
    Ms is 1000 * (T1 - T0).

chercher(minimax, Plateau, Joueur, Profondeur, Heuristique) :-
    choisirCoupMinimax(Plateau, Joueur, Profondeur, Heuristique, _).
chercher(alphabeta, Plateau, Joueur, Profondeur, Heuristique) :-
    choisirCoupAlphaBeta(Plateau, Joueur, Profondeur, Heuristique, _).

% Appelle Heuristique en comptant l'appel dans le flag evaluations.
compter(Heuristique, Plateau, Joueur, Valeur) :-
    flag(evaluations, N, N + 1),
    call(Heuristique, Plateau, Joueur, Valeur).

%!  coutMoyen(+Couts, -Moyen, -MsMax) is det.
%
%   Moyen est le cout(Evaluations, Millisecondes) moyen de la liste non vide
%   Couts, MsMax le temps le plus long.

coutMoyen(Couts, cout(N, Ms), MsMax) :-
    length(Couts, Nb),
    aggregate_all(r(sum(E), sum(T), max(T)), member(cout(E, T), Couts),
                  r(SommeE, SommeT, MsMax)),
    N is SommeE / float(Nb),
    Ms is SommeT / float(Nb).

%!  tempsUnitaire(:But, +Repetitions, -Microsecondes) is det.
%
%   Temps processeur moyen d'une exécution de But (qu'il réussisse ou non).

tempsUnitaire(But, Repetitions, Us) :-
    statistics(cputime, T0),
    forall(between(1, Repetitions, _), ignore(But)),
    statistics(cputime, T1),
    Us is 1.0e6 * (T1 - T0) / Repetitions.
