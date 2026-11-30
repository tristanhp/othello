/*  Plateau d'Othello

    Représentation du plateau 8x8 et accès aux cases :
    plateau initial, lecture/écriture d'une case, affichage texte.
*/

:- module(board, [initPlateau/0, affichePlateau/0]).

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
    plateau_init(A), % On récupère le plateau initi'al
    assert(plateau_courant(A)). % On ajoute le plateau comme plateau actuel% Affichage du plateau de jeu avec la fonction récursive afficheLignes

% Affichage récurive du plateau de jeu : on affiche chaque ligne du plateau
affichePlateau :-
    plateau_courant(P),
    affichePlateau(P).
affichePlateau([]) :- writeln('---------------------------------').
affichePlateau([T|Q]) :-
    writeln('---------------------------------'), % On affiche la ligne de séparation
    afficheLigne(T), % On affiche la tête ou ligne courante
    affichePlateau(Q).   % On affiche le reste du plateau (appel récursif)

afficheLigne([]) :- writeln('|').
afficheLigne([T|Q]) :-
    write('|'), afficheCase(T), % On affiche la case courante
    afficheLigne(Q).            % On affiche le reste de la ligne (appel récursif)

afficheCase(vide) :- write('   ').  % Symbole pour une case vide
afficheCase(blanc) :- write(' O ').  % Symbole pour une case blanche
afficheCase(noir) :- write(' X '). % Symbole pour une case noire