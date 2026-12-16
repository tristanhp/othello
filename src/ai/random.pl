/*  IA aléatoire

    Joue un coup légal choisi au hasard. Sert de référence.
    Utilisation de la librairie random et de coupsPossibles/3 de rules.pl.
*/

:- module(ai_random, [ai_random/4]).

:- use_module(library(random)).
:- use_module('../rules', [coupsPossibles/3]).

ai_random(Plateau, Joueur, Coups, Coup) :-
    coupsPossibles(Plateau, Joueur, Coups),
    random_member(Coup, Coups).