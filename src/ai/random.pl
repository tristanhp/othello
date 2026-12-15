/*  IA aléatoire

    Joue un coup légal choisi au hasard. Sert de référence (baseline).
    Module nommé ai_random pour éviter le conflit avec library(random).
    Même convention que les autres IA : un coup est un couple (Ligne, Colonne).
*/

:- module(ai_random, [ai_random/4]).

:- use_module(library(random)).

%!  ai_random(+Plateau, +Joueur, +Coups, -Coup) is semidet.
%
%   Adaptateur pour game.pl (ia(ai_random)) : Coup est choisi au hasard,
%   avec une probabilité uniforme, parmi les coups légaux Coups de Joueur.
%   Plateau et Joueur ne servent pas (l'IA ne regarde pas la position).
%   Échoue si Coups est vide.

ai_random(_, _, Coups, Coup) :-
    random_member(Coup, Coups).
