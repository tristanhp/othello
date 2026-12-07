/*  Plateau d'Othello

    Représentation du plateau 8x8 et accès aux cases :
    plateau initial, lecture/écriture d'une case, affichage texte.
*/

:- module(board, [plateau_init/1, initPlateau/0, plateau_courant/1, lireCase/3, ecrireCase/3]).

:- dynamic plateau_courant/1. % On rend le plateau dynamique pour pouvoir le modifier au cours du jeu 

%%%%%%%% FAITS %%%%%%%%

plateau_init([
    [vide, vide, vide, vide, vide, vide, vide, vide],
    [vide, vide, vide, vide, vide, vide, vide, vide],
    [vide, vide, vide, vide, vide, vide, vide, vide],
    [vide, vide, vide, noir, blanc, vide, vide, vide],
    [vide, vide, vide, blanc, noir, vide, vide, vide],
    [vide, vide, vide, vide, vide, vide, vide, vide],
    [vide, vide, vide, vide, vide, vide, vide, vide],
    [vide, vide, vide, vide, vide, vide, vide, vide]
]).

%%%%%%%% PREDICATS %%%%%%%% 

% Réinitialisation du plateau de jeu : on supprime le plateau courant et on ajoute le plateau initial
initPlateau :-
    retractall(plateau_courant(_)), % On supprime le vieux plateau
    plateau_init(P), % On récupère le plateau initi'al
    assert(plateau_courant(P)). % On ajoute le plateau comme plateau actuel% Affichage du plateau de jeu avec la fonction récursive afficheLignes

% Lecture du plateau courant à la position (X,Y) : on récupère la ligne Y, puis la case X de cette ligne
lireCase(X,Y,Case) :-
    plateau_courant(P), % On récupère le plateau courant
    nth1(X,P,Ligne), % On récupère la ligne X du plateau
    nth1(Y,Ligne,Case). % On récupère la case Y de la ligne X
    
ecrireCase(X, Y, Couleur) :-
    plateau_courant(P),
    nth1(X, P, Ligne, ResteLignes),               % retire la ligne X
    nth1(Y, Ligne, _, ResteCases),                % retire la case Y
    nth1(Y, NouvelleLigne, Couleur, ResteCases),  % réinsère Couleur en Y
    nth1(X, NouveauPlateau, NouvelleLigne, ResteLignes), % réinsère la ligne en X
    retractall(plateau_courant(_)),
    assert(plateau_courant(NouveauPlateau)).