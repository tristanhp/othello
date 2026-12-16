/*  IA alpha-bêta

    Minimax avec élagage alpha-bêta, paramétré par une heuristique.
    Même interface que minimax.pl : un coup est un couple (Ligne, Colonne)
    et l'heuristique est un prédicat Heuristique(+Plateau, +Joueur, -Score).
    Le résultat est le même qu'avec minimax (même valeur du meilleur coup),
    mais les branches qui ne peuvent plus changer le résultat ne sont pas
    explorées.
*/

:- module(ai_alphabeta, [ai_alphabeta/4, ai_alphabeta_complet/4, choisirCoupAlphaBeta/5]).

:- use_module('../rules').
:- use_module('../heuristics').

% Permet de passer n'importe quel prédicat heuristique d'arité 3
% (ex: heuristics:evaluer)
:- meta_predicate choisirCoupAlphaBeta(+, +, +, 3, -).
:- meta_predicate valeur(+, +, +, +, +, +, 3, -).
:- meta_predicate maximiser(+, +, +, +, +, +, +, 3, +, -).
:- meta_predicate minimiser(+, +, +, +, +, +, +, 3, +, -).
:- meta_predicate parcourirRacine(+, +, +, +, 3, +, +, -).

% Profondeur de recherche utilisée quand game.pl appelle ai_alphabeta/4.
profondeurDefaut(3).

%!  ai_alphabeta(+Plateau, +Joueur, +Coups, -Coup) is semidet.
%
%   Adaptateur pour game.pl (ia(ai_alphabeta)) : Coup est choisi parmi les
%   coups légaux Coups de Joueur, avec la profondeur par défaut et
%   l'heuristique heuristics:evaluer.

ai_alphabeta(Plateau, Joueur, Coups, Coup) :-
    profondeurDefaut(Profondeur),
    choisirCoupAlphaBeta(Plateau, Joueur, Profondeur, heuristics:evaluer, Coup),
    memberchk(Coup, Coups).

%!  ai_alphabeta_complet(+Plateau, +Joueur, +Coups, -Coup) is semidet.
%
%   Comme ai_alphabeta/4, mais avec l'heuristique heuristics:evaluerComplet
%   (position, mobilité et coins).

ai_alphabeta_complet(Plateau, Joueur, Coups, Coup) :-
    profondeurDefaut(Profondeur),
    choisirCoupAlphaBeta(Plateau, Joueur, Profondeur, heuristics:evaluerComplet, Coup),
    memberchk(Coup, Coups).

%!  choisirCoupAlphaBeta(+Plateau, +Joueur, +Profondeur, :Heuristique, -Coup) is semidet.
%
%   Coup est le coup (Ligne, Colonne) de Joueur sur Plateau dont la valeur
%   minimax est maximale, en explorant Profondeur coups (au moins 1).
%   Heuristique est appelée comme Heuristique(+Plateau, +Joueur, -Score).
%   Échoue si Joueur n'a aucun coup légal. En cas d'égalité de valeur, le
%   premier coup dans l'ordre de coupsPossibles/3 est conservé.

choisirCoupAlphaBeta(Plateau, Joueur, Profondeur, Heuristique, Coup) :-
    Prof is max(1, Profondeur),     % au moins 1 niveau, sinon aucun coup n'est choisi
    P1 is Prof - 1,
    coupsPossibles(Plateau, Joueur, Coups),
    Coups = [_|_],                  % échoue s'il n'y a aucun coup légal
    parcourirRacine(Coups, Plateau, Joueur, P1, Heuristique, -inf, aucun, Coup).

%!  parcourirRacine(+Coups, +Plateau, +Joueur, +Profondeur, :Heuristique,
%!                  +Alpha, +CoupAcc, -Coup) is det.
%
%   Parcourt les coups de la racine en gardant le meilleur trouvé. Alpha est
%   la valeur du meilleur coup déjà trouvé : un coup n'est retenu que s'il
%   fait strictement mieux.

parcourirRacine([], _, _, _, _, _, Coup, Coup).
parcourirRacine([(L, C)|Reste], Plateau, Joueur, Profondeur, Heuristique,
                Alpha, CoupAcc, Coup) :-
    once(jouerCoup(Plateau, Joueur, L, C, Nouveau)),   % jouerCoup/5 laisse un point de choix
    adversaire(Joueur, Autre),
    valeur(Nouveau, Autre, Joueur, Profondeur, Alpha, inf, Heuristique, V),
    (   V > Alpha
    ->  NouvAlpha = V, NouvCoup = (L, C)
    ;   NouvAlpha = Alpha, NouvCoup = CoupAcc
    ),
    parcourirRacine(Reste, Plateau, Joueur, Profondeur, Heuristique,
                    NouvAlpha, NouvCoup, Coup).

%!  valeur(+Plateau, +Joueur, +JoueurIA, +Profondeur, +Alpha, +Beta,
%!         :Heuristique, -Valeur) is det.
%
%   Valeur est la valeur minimax de Plateau, du point de vue de JoueurIA,
%   quand c'est à Joueur de jouer, en explorant Profondeur coups.
%   Alpha est la meilleure valeur déjà garantie pour JoueurIA, Beta la
%   meilleure garantie pour son adversaire : dès que Alpha >= Beta, la
%   branche ne peut plus influencer le résultat et on arrête de l'explorer
%   (alors Valeur n'est qu'une borne, ce qui suffit à l'appelant).
%   - Profondeur =< 0 : Valeur est la note de l'heuristique (cas d'arrêt).
%   - Sinon : si Joueur n'a aucun coup légal, il passe (l'autre rejoue sur
%     le même plateau) ; si personne ne peut jouer, la partie est finie et
%     l'heuristique donne la note du plateau final.

valeur(Plateau, Joueur, JoueurIA, Profondeur, Alpha, Beta, Heuristique, Valeur) :-
    (   Profondeur =< 0
    ->  call(Heuristique, Plateau, JoueurIA, Valeur)
    ;   adversaire(Joueur, Autre),
        P1 is Profondeur - 1,
        coupsPossibles(Plateau, Joueur, Coups),
        (   Coups == []
        ->  (   \+ doitPasser(Plateau, Autre)
            ->  valeur(Plateau, Autre, JoueurIA, P1, Alpha, Beta, Heuristique, Valeur)   % Joueur passe
            ;   call(Heuristique, Plateau, JoueurIA, Valeur)                             % partie finie
            )
        ;   Joueur == JoueurIA
        ->  maximiser(Coups, Plateau, Joueur, JoueurIA, P1, Alpha, Beta,
                      Heuristique, -inf, Valeur)    % tour de l'IA : elle maximise
        ;   minimiser(Coups, Plateau, Joueur, JoueurIA, P1, Alpha, Beta,
                      Heuristique, inf, Valeur)     % tour de l'adversaire : il minimise
        )
    ).

%!  maximiser(+Coups, +Plateau, +Joueur, +JoueurIA, +Profondeur, +Alpha,
%!            +Beta, :Heuristique, +Meilleur, -Valeur) is det.
%
%   Valeur est le maximum de Meilleur et des valeurs des coups de Coups,
%   avec coupure bêta : si ce maximum atteint Beta, l'adversaire ne
%   laissera jamais jouer cette branche, inutile de regarder les coups
%   restants.

maximiser([], _, _, _, _, _, _, _, Meilleur, Meilleur).
maximiser([(L, C)|Reste], Plateau, Joueur, JoueurIA, Profondeur, Alpha, Beta,
          Heuristique, Acc, Valeur) :-
    once(jouerCoup(Plateau, Joueur, L, C, Nouveau)),   % jouerCoup/5 laisse un point de choix
    adversaire(Joueur, Autre),
    valeur(Nouveau, Autre, JoueurIA, Profondeur, Alpha, Beta, Heuristique, V),
    Meilleur is max(Acc, V),
    NouvAlpha is max(Alpha, Meilleur),
    (   NouvAlpha >= Beta
    ->  Valeur = Meilleur           % coupure bêta
    ;   maximiser(Reste, Plateau, Joueur, JoueurIA, Profondeur, NouvAlpha,
                  Beta, Heuristique, Meilleur, Valeur)
    ).

%!  minimiser(+Coups, +Plateau, +Joueur, +JoueurIA, +Profondeur, +Alpha,
%!            +Beta, :Heuristique, +Meilleur, -Valeur) is det.
%
%   Valeur est le minimum de Meilleur et des valeurs des coups de Coups,
%   avec coupure alpha : si ce minimum tombe à Alpha ou en dessous, l'IA
%   ne choisira jamais cette branche, inutile de regarder les coups
%   restants.

minimiser([], _, _, _, _, _, _, _, Meilleur, Meilleur).
minimiser([(L, C)|Reste], Plateau, Joueur, JoueurIA, Profondeur, Alpha, Beta,
          Heuristique, Acc, Valeur) :-
    once(jouerCoup(Plateau, Joueur, L, C, Nouveau)),   % jouerCoup/5 laisse un point de choix
    adversaire(Joueur, Autre),
    valeur(Nouveau, Autre, JoueurIA, Profondeur, Alpha, Beta, Heuristique, V),
    Meilleur is min(Acc, V),
    NouvBeta is min(Beta, Meilleur),
    (   Alpha >= NouvBeta
    ->  Valeur = Meilleur           % coupure alpha
    ;   minimiser(Reste, Plateau, Joueur, JoueurIA, Profondeur, Alpha,
                  NouvBeta, Heuristique, Meilleur, Valeur)
    ).
