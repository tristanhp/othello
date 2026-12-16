/*  Heuristiques d'évaluation

    Fonction d'évaluation d'un plateau pour les IA.

    On combine 3 critères, toujours calculés comme "moi - adversaire" :
    - matériel  : nombre de pions ;
    - mobilité  : nombre de coups jouables ;
    - position  : somme des valeurs des cases occupées (grille du cours).

    Le poids de chaque critère dépend de la phase de partie :
    - début  : mobilité au maximum, position importante ;
    - milieu : position au maximum (conquérir bords et coins) ;
    - fin    : matériel au maximum (seul le nombre de pions compte à la fin).

    Si la partie est finie, on ne devine plus rien : on renvoie le vrai
    résultat (écart de pions), multiplié pour passer avant tout le reste.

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

% voisinCoin(L, C, LCoin, CCoin) : la case (L, C) touche le coin (LCoin, CCoin)
voisinCoin(1, 2, 1, 1). voisinCoin(2, 1, 1, 1). voisinCoin(2, 2, 1, 1).
voisinCoin(1, 7, 1, 8). voisinCoin(2, 8, 1, 8). voisinCoin(2, 7, 1, 8).
voisinCoin(8, 2, 8, 1). voisinCoin(7, 1, 8, 1). voisinCoin(7, 2, 8, 1).
voisinCoin(8, 7, 8, 8). voisinCoin(7, 8, 8, 8). voisinCoin(7, 7, 8, 8).

% poids(Phase, PMateriel, PMobilite, PPosition) : importance de chaque critère selon la phase.
% Matériel et mobilité sont ramenés entre -100 et 100, la position est en points de grille
% (souvent quelques centaines), d'où des poids plus petits pour elle.
poids(debut,  0, 10, 1).                % Mobilité au max, position importante, pions sans importance
poids(milieu, 2,  5, 2).                % Position au max
poids(fin,   10,  2, 1).                % Matériel au max

% Phase de la partie selon le nombre total de pions sur le plateau
phase(NbPions, debut)  :- NbPions =< 20, !.
phase(NbPions, milieu) :- NbPions =< 50, !.
phase(_, fin).

%%%%%%%% VALEUR DE POSITION %%%%%%%%

% Val = valeur de la case (L, C) dans la grille. Seule exception : une case voisine
% d'un coin déjà pris ne peut plus donner ce coin à l'adversaire, elle vaut donc 0.
valeurCase(P, L, C, 0) :-
    voisinCoin(L, C, LCoin, CCoin),
    nth1(LCoin, P, Ligne), nth1(CCoin, Ligne, V), % Contenu du coin voisin
    V \== vide, !.                      % Coin occupé : plus de pénalité
valeurCase(_, L, C, Val) :-
    grille(G),
    nth1(L, G, Ligne), nth1(C, Ligne, Val). % Sinon : valeur normale de la grille

% V = somme des valeurs des cases occupées par la couleur Couleur
valeurPosition(P, Couleur, V) :-
    aggregate_all(sum(Val),
        ( nth1(L, P, Ligne), nth1(C, Ligne, Couleur), % Une case (L, C) occupée par Couleur...
          valeurCase(P, L, C, Val) ),   % ...et sa valeur
        V).

%%%%%%%% EVALUATION %%%%%%%%

% Ramène l'écart X - Y entre -100 et 100 (0 si les deux valent 0)
normaliser(0, 0, 0) :- !.
normaliser(X, Y, N) :-
    N is 100 * (X - Y) / (X + Y).

% V = évaluation du plateau P du point de vue du joueur J
evaluer(P, J, V) :-
    adversaire(J, A),
    score(P, J, NJ), score(P, A, NA),   % Nombre de pions de chacun
    coupsPossibles(P, J, CJ), length(CJ, MJ), % Nombre de coups jouables de chacun
    coupsPossibles(P, A, CA), length(CA, MA),
    (   MJ =:= 0, MA =:= 0              % Personne ne peut jouer : la partie est finie
    ->  V is 10000 * (NJ - NA)          % Seul le score compte, et gagner passe avant tout
    ;   NbPions is NJ + NA,             % Sinon : somme pondérée des 3 critères
        phase(NbPions, Phase),
        poids(Phase, PMat, PMob, PPos), % Poids de la phase actuelle
        normaliser(NJ, NA, Mat),        % Matériel
        normaliser(MJ, MA, Mob),        % Mobilité
        valeurPosition(P, J, PosJ),     % Position
        valeurPosition(P, A, PosA),
        V is PMat * Mat + PMob * Mob + PPos * (PosJ - PosA)
    ).
