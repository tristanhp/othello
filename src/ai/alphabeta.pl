/*  IA alpha-bêta

    Minimax avec élagage alpha-bêta, paramétré par une heuristique.
*/

:- module(ai_alphabeta, [
    choisirCoupAlphaBeta/5,
    alphabeta/9
]).

:- use_module('../rules').
:- use_module('../heuristics').

% Permet de passer n'importe quel prédicat heuristique d'arité 3
% (ex: heuristique_pions, heuristics:heuristique_positionnelle)
:- meta_predicate choisirCoupAlphaBeta(+, +, +, 3, -).
:- meta_predicate alphabeta(+, +, +, +, +, +, 3, -, -).

%%%%%%%% INTERFACE AVEC RULES.PL %%%%%%%%
% Adapte uniquement ces 2 appels aux noms exacts de vos prédicats dans rules.pl :

get_coups_legaux(Plateau, Joueur, Coups) :-
    coups_valides(Plateau, Joueur, Coups).

appliquer_coup(Plateau, Coup, Joueur, NouveauPlateau) :-
    jouer_coup(Plateau, Coup, Joueur, NouveauPlateau).

%%%%%%%% UTILITAIRES %%%%%%%%

adversaire(noir, blanc).
adversaire(blanc, noir).

%%%%%%%% POINT D'ENTRÉE DE L'IA %%%%%%%%

% choisirCoupAlphaBeta(+Plateau, +Joueur, +Profondeur, +Heuristique, -MeilleurCoup)
% Heuristique doit être un prédicat de signature : Heuristique(+Plateau, +JoueurMax, -Score)
choisirCoupAlphaBeta(Plateau, Joueur, Profondeur, Heuristique, MeilleurCoup) :-
    Alpha is -1000000,
    Beta is 1000000,
    alphabeta(Plateau, Profondeur, Alpha, Beta, Joueur, Joueur, Heuristique, MeilleurCoup, _Score),
    !.

%%%%%%%% ALGORITHME MINIMAX AVEC ÉLAGAGE ALPHA-BÊTA %%%%%%%%

% Cas de base : profondeur maximale atteinte -> appel de l'heuristique passée en paramètre
alphabeta(Plateau, Profondeur, _Alpha, _Beta, JoueurMax, _JoueurCourant, Heuristique, aucun, Score) :-
    Profondeur =< 0,
    !,
    call(Heuristique, Plateau, JoueurMax, Score).

% Cas général : exploration des coups, tour passé ou fin de partie
alphabeta(Plateau, Profondeur, Alpha, Beta, JoueurMax, JoueurCourant, Heuristique, MeilleurCoup, Score) :-
    get_coups_legaux(Plateau, JoueurCourant, Coups),
    (   Coups = []
    ->  adversaire(JoueurCourant, Adv),
        get_coups_legaux(Plateau, Adv, CoupsAdv),
        (   CoupsAdv = []
        ->  % Fin de partie : aucun des deux joueurs ne peut jouer
            MeilleurCoup = aucun,
            call(Heuristique, Plateau, JoueurMax, Score)
        ;   % JoueurCourant passe son tour sans modifier le plateau
            MeilleurCoup = passe,
            Prof1 is Profondeur - 1,
            alphabeta(Plateau, Prof1, Alpha, Beta, JoueurMax, Adv, Heuristique, _CoupAdv, Score)
        )
    ;   (   JoueurCourant == JoueurMax
        ->  explorer_max(Coups, Plateau, Profondeur, Alpha, Beta, JoueurMax, JoueurCourant, Heuristique, aucun, -1000000, MeilleurCoup, Score)
        ;   explorer_min(Coups, Plateau, Profondeur, Alpha, Beta, JoueurMax, JoueurCourant, Heuristique, aucun, 1000000, MeilleurCoup, Score)
        )
    ).

%%%%%%%% EXPLORATION NŒUD MAX (COUPURE BÊTA) %%%%%%%%

explorer_max([], _Plateau, _Profondeur, _Alpha, _Beta, _JoueurMax, _JoueurCourant, _Heuristique, MeilleurCoup, MeilleurScore, MeilleurCoup, MeilleurScore) :- !.

explorer_max([Coup | ResteCoups], Plateau, Profondeur, Alpha, Beta, JoueurMax, JoueurCourant, Heuristique, CoupAcc, ScoreAcc, MeilleurCoup, MeilleurScore) :-
    appliquer_coup(Plateau, Coup, JoueurCourant, NouveauPlateau),
    adversaire(JoueurCourant, Adv),
    Prof1 is Profondeur - 1,
    alphabeta(NouveauPlateau, Prof1, Alpha, Beta, JoueurMax, Adv, Heuristique, _SousCoup, ScoreCoup),
    (   (CoupAcc == aucun ; ScoreCoup > ScoreAcc)
    ->  NouvCoupAcc = Coup,
        NouvScoreAcc = ScoreCoup
    ;   NouvCoupAcc = CoupAcc,
        NouvScoreAcc = ScoreAcc
    ),
    NouvAlpha is max(Alpha, NouvScoreAcc),
    (   NouvAlpha >= Beta
    ->  % Coupure Bêta : élagage des branches restantes
        MeilleurCoup = NouvCoupAcc,
        MeilleurScore = NouvScoreAcc,
        !
    ;   explorer_max(ResteCoups, Plateau, Profondeur, NouvAlpha, Beta, JoueurMax, JoueurCourant, Heuristique, NouvCoupAcc, NouvScoreAcc, MeilleurCoup, MeilleurScore)
    ).

%%%%%%%% EXPLORATION NŒUD MIN (COUPURE ALPHA) %%%%%%%%

explorer_min([], _Plateau, _Profondeur, _Alpha, _Beta, _JoueurMax, _JoueurCourant, _Heuristique, MeilleurCoup, MeilleurScore, MeilleurCoup, MeilleurScore) :- !.

explorer_min([Coup | ResteCoups], Plateau, Profondeur, Alpha, Beta, JoueurMax, JoueurCourant, Heuristique, CoupAcc, ScoreAcc, MeilleurCoup, MeilleurScore) :-
    appliquer_coup(Plateau, Coup, JoueurCourant, NouveauPlateau),
    adversaire(JoueurCourant, Adv),
    Prof1 is Profondeur - 1,
    alphabeta(NouveauPlateau, Prof1, Alpha, Beta, JoueurMax, Adv, Heuristique, _SousCoup, ScoreCoup),
    (   (CoupAcc == aucun ; ScoreCoup < ScoreAcc)
    ->  NouvCoupAcc = Coup,
        NouvScoreAcc = ScoreCoup
    ;   NouvCoupAcc = CoupAcc,
        NouvScoreAcc = ScoreAcc
    ),
    NouvBeta is min(Beta, NouvScoreAcc),
    (   Alpha >= NouvBeta
    ->  % Coupure Alpha : élagage des branches restantes
        MeilleurCoup = NouvCoupAcc,
        MeilleurScore = NouvScoreAcc,
        !
    ;   explorer_min(ResteCoups, Plateau, Profondeur, Alpha, NouvBeta, JoueurMax, JoueurCourant, Heuristique, NouvCoupAcc, NouvScoreAcc, MeilleurCoup, MeilleurScore)
    ).