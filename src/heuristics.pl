/*  Heuristiques d'évaluation

    Fonction d'évaluation d'un plateau pour les IA :
    - en cours de partie : valeur de position = somme des valeurs des cases
      occupées (grille du cours), mes cases moins celles de l'adversaire ;
    - en fin de partie : on regarde le vrai résultat (écart de pions),
      multiplié par un grand nombre pour qu'il passe avant tout le reste.

    Variantes, pour comparer les heuristiques entre elles :
    - evaluerMateriel : simple écart de pions (référence naïve) ;
    - evaluerAvec     : valeur de position + mobilité + correction des coins ;
    - evaluerComplet  : evaluerAvec avec les réglages retenus.

    Plus la valeur est grande, plus le plateau est bon pour le joueur J.
*/

:- module(heuristics, [evaluer/3, evaluerMateriel/3, evaluerAvec/5, evaluerComplet/3]).

:- use_module(rules).

%%%%%%%% FAITS %%%%%%%%

% Valeur de chaque case du plateau (grille du cours).
% Coins très forts, cases voisines des coins pénalisées (elles donnent le coin à l'adversaire).
grille([
    [ 500, -150,  30,  10,  10,  30, -150,  500],
    [-150, -250,   0,   0,   0,   0, -250, -150],
    [  30,    0,   1,   2,   2,   1,    0,   30],
    [  10,    0,   2,  16,  16,   2,    0,   10],
    [  10,    0,   2,  16,  16,   2,    0,   10],
    [  30,    0,   1,   2,   2,   1,    0,   30],
    [-150, -250,   0,   0,   0,   0, -250, -150],
    [ 500, -150,  30,  10,  10,  30, -150,  500]
]).

%%%%%%%% VALEUR DE POSITION %%%%%%%%

% V = somme des valeurs (dans la grille) des cases occupées par la couleur Couleur
valeurPosition(P, Couleur, V) :-
    grille(G),
    aggregate_all(sum(Val),
        ( nth1(L, P, Ligne), nth1(C, Ligne, Couleur), % Une case (L, C) occupée par Couleur...
          nth1(L, G, LigneG), nth1(C, LigneG, Val) ), % ...et sa valeur dans la grille
        V).

%%%%%%%% EVALUATION %%%%%%%%

% V = évaluation du plateau P du point de vue du joueur J
evaluer(P, J, V) :-
    finPartie(P), !,                    % Partie finie : seul le score compte
    adversaire(J, A),
    score(P, J, NJ),
    score(P, A, NA),
    V is 10000 * (NJ - NA).             % Gagner vaut toujours plus que la meilleure position
evaluer(P, J, V) :-
    adversaire(J, A),
    valeurPosition(P, J, VJ),
    valeurPosition(P, A, VA),
    V is VJ - VA.                       % Ma position moins celle de l'adversaire

%%%%%%%% VARIANTES %%%%%%%%

%!  evaluerMateriel(+Plateau, +Joueur, -Valeur) is det.
%
%   Valeur est l'écart de pions entre Joueur et son adversaire.

evaluerMateriel(P, J, V) :-
    adversaire(J, A),
    score(P, J, NJ),
    score(P, A, NA),
    V is NJ - NA.

%!  evaluerAvec(+PoidsMobilite, +Coins, +Plateau, +Joueur, -Valeur) is det.
%
%   Comme evaluer/3, avec deux termes en plus hors fin de partie :
%   - PoidsMobilite * (nombre de coups de Joueur - nombre de coups adverses) ;
%   - si Coins vaut oui (et non non), la correction de correctionCoins/3.

evaluerAvec(Poids, Coins, P, J, V) :-
    adversaire(J, A),
    coupsPossibles(P, J, CoupsJ),
    coupsPossibles(P, A, CoupsA),
    evaluerMateriel(P, J, Ecart),
    (   CoupsJ == [], CoupsA == []
    ->  V is 10000 * Ecart              % Partie finie : seul le score compte
    ;   length(CoupsJ, MJ),
        length(CoupsA, MA),
        valeurPosition(P, J, VJ),
        valeurPosition(P, A, VA),
        ( Coins == oui -> correctionCoins(P, J, VC) ; VC = 0 ),
        V is VJ - VA + Poids * (MJ - MA) + VC
    ).

%!  evaluerComplet(+Plateau, +Joueur, -Valeur) is det.
%
%   Position, mobilité (poids 10) et correction des coins.

evaluerComplet(P, J, V) :-
    evaluerAvec(10, oui, P, J, V).

% Un coin et ses trois cases voisines
voisinesCoin(1-1, [1-2, 2-1, 2-2]).
voisinesCoin(1-8, [1-7, 2-8, 2-7]).
voisinesCoin(8-1, [7-1, 8-2, 7-2]).
voisinesCoin(8-8, [8-7, 7-8, 7-7]).

% V annule, dans la valeur de position de J, les cases voisines des coins déjà
% occupés : leur pénalité n'a plus de sens, elles ne donnent plus le coin.
correctionCoins(P, J, V) :-
    grille(G),
    aggregate_all(sum(X),
        ( voisinesCoin(Coin, Voisines),
          valeurCase(P, Coin, Occupant), Occupant \== vide,
          member(Case, Voisines),
          valeurCase(P, Case, Pion), Pion \== vide,
          valeurCase(G, Case, Val),
          ( Pion == J -> X is -Val ; X = Val ) ),
        V).

% V = contenu de la case L-C d'une grille 8x8
valeurCase(Grille, L-C, V) :-
    nth1(L, Grille, Ligne),
    nth1(C, Ligne, V).
