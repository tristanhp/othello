/*  Plateau d'Othello

    Représentation du plateau 8x8 et accès aux cases :
    plateau initial, lecture/écriture d'une case, affichage texte.
*/

:- module(board, [initPlateau/0, plateau_courant/1]).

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

