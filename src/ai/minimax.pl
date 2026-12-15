/*  IA minimax

    Recherche minimax à profondeur limitée, paramétrée par une heuristique.
    Même interface qu'alphabeta.pl : un coup est un couple (Ligne, Colonne)
    et l'heuristique est un prédicat Heuristique(+Plateau, +Joueur, -Score).
*/

:- module(ai_minimax, [ai_minimax/4, choisirCoupMinimax/5]).

:- use_module('../rules').
:- use_module('../heuristics').

% Permet de passer n'importe quel prédicat heuristique d'arité 3
% (ex: heuristics:evaluer)
:- meta_predicate choisirCoupMinimax(+, +, +, 3, -).
:- meta_predicate valeur(+, +, +, +, 3, -).

% Profondeur de recherche utilisée quand game.pl appelle ai_minimax/4.
profondeurDefaut(3).

%!  ai_minimax(+Plateau, +Joueur, +Coups, -Coup) is semidet.
%
%   Adaptateur pour game.pl (ia(ai_minimax)) : Coup est choisi parmi les
%   coups légaux Coups de Joueur, avec la profondeur par défaut et
%   l'heuristique heuristics:evaluer.

ai_minimax(Plateau, Joueur, Coups, Coup) :-
    profondeurDefaut(Profondeur),
    choisirCoupMinimax(Plateau, Joueur, Profondeur, heuristics:evaluer, Coup),
    memberchk(Coup, Coups).

%!  choisirCoupMinimax(+Plateau, +Joueur, +Profondeur, :Heuristique, -Coup) is semidet.
%
%   Coup est le coup (Ligne, Colonne) de Joueur sur Plateau dont la valeur
%   minimax est maximale, en explorant Profondeur coups (au moins 1).
%   Heuristique est appelée comme Heuristique(+Plateau, +Joueur, -Score).
%   Échoue si Joueur n'a aucun coup légal. En cas d'égalité de valeur, le
%   plus grand coup dans l'ordre standard des termes est choisi.

choisirCoupMinimax(Plateau, Joueur, Profondeur, Heuristique, Coup) :-
    Prof is max(1, Profondeur),     % au moins 1 niveau, sinon aucun coup n'est choisi
    P1 is Prof - 1,
    adversaire(Joueur, Autre),
    coupsPossibles(Plateau, Joueur, Coups),
    findall(V-(L, C),
            (   member((L, C), Coups),
                jouerCoup(Plateau, Joueur, L, C, Nouveau),
                valeur(Nouveau, Autre, Joueur, P1, Heuristique, V)
            ),
            Paires),
    max_member(_-Coup, Paires).

%!  valeur(+Plateau, +Joueur, +JoueurIA, +Profondeur, :Heuristique, -Valeur) is semidet.
%
%   Valeur est la valeur minimax de Plateau, du point de vue de JoueurIA,
%   quand c'est à Joueur de jouer, en explorant Profondeur coups.
%   - Profondeur =< 0 : Valeur est la note de l'heuristique (cas d'arrêt).
%   - Sinon : JoueurIA maximise, son adversaire minimise. Si Joueur n'a
%     aucun coup légal, il passe (l'autre rejoue sur le même plateau) ; si
%     personne ne peut jouer, la partie est finie et l'heuristique donne la
%     note du plateau final.

valeur(Plateau, Joueur, JoueurIA, Profondeur, Heuristique, Valeur) :-
    (   Profondeur =< 0
    ->  call(Heuristique, Plateau, JoueurIA, Valeur)
    ;   adversaire(Joueur, Autre),
        P1 is Profondeur - 1,
        coupsPossibles(Plateau, Joueur, Coups),
        findall(V,
                (   member((L, C), Coups),
                    jouerCoup(Plateau, Joueur, L, C, Nouveau),
                    valeur(Nouveau, Autre, JoueurIA, P1, Heuristique, V)
                ),
                Liste),
        (   Liste == []
        ->  (   \+ doitPasser(Plateau, Autre)
            ->  valeur(Plateau, Autre, JoueurIA, P1, Heuristique, Valeur)   % Joueur passe
            ;   call(Heuristique, Plateau, JoueurIA, Valeur)                % partie finie
            )
        ;   Joueur == JoueurIA
        ->  max_list(Liste, Valeur)     % tour de l'IA : elle maximise
        ;   min_list(Liste, Valeur)     % tour de l'adversaire : il minimise
        )
    ).
