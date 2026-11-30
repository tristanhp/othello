/*  Heuristiques d'évaluation

    Fonction d'évaluation d'un plateau pour les IA :
    - en cours de partie : valeur de position = somme des valeurs des cases
      occupées (grille du cours), mes cases moins celles de l'adversaire ;
    - en fin de partie : on regarde le vrai résultat (écart de pions),
      multiplié par un grand nombre pour qu'il passe avant tout le reste.

    Plus la valeur est grande, plus le plateau est bon pour le joueur J.
*/

:- module(heuristics, [evaluer/3]).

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
