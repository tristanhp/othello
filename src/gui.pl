/*  Interface utilisateur

    Affichage du plateau et saisie des coups du joueur humain.
*/

:- module(gui, [affichePlateau/0, affichePlateau/1]).

:- use_module(board, [plateau_courant/1]).

% Affichage récurive du plateau de jeu : on affiche chaque ligne du plateau
affichePlateau :-
    plateau_courant(P),
    affichePlateau(P).

affichePlateau(P) :-
    writeln('    1   2   3   4   5   6   7   8'), % On affiche les numéros de colonnes
    affichePlateau(P, 1).
affichePlateau([], _) :- writeln('  ---------------------------------').
affichePlateau([T|Q],N) :-
    writeln('  ---------------------------------'), % On affiche la ligne de séparation

    write(N), write(' '), % On affiche le numéro de ligne
    N1 is N + 1, % On incrémente le numéro de ligne

    afficheLigne(T), % On affiche la tête ou ligne courante
    affichePlateau(Q,N1).   % On affiche le reste du plateau (appel récursif)

afficheLigne([]) :- writeln('|').
afficheLigne([T|Q]) :-
    write('|'), afficheCase(T), % On affiche la case courante
    afficheLigne(Q).            % On affiche le reste de la ligne (appel récursif)

afficheCase(vide) :- write('   ').  % Symbole pour une case vide
afficheCase(blanc) :- write(' O ').  % Symbole pour une case blanche
afficheCase(noir) :- write(' X '). % Symbole pour une case noire