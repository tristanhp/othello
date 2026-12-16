/*  Tests de l'IA alpha-bêta

    Alpha-bêta doit donner le même résultat que minimax en explorant moins
    de positions. Les tests le vérifient en comparant les deux IA sur de
    vraies positions (rules.pl), plus quelques cas particuliers (passe,
    fin de partie, coin). Plateaux construits avec plateaux.pl.
*/

:- module(test_ai_alphabeta, []).

:- use_module(library(plunit)).
:- use_module('../src/rules').
:- use_module('../src/heuristics').
:- use_module('../src/ai/minimax').
:- use_module('../src/ai/alphabeta').
:- use_module(plateaux).

%!  compter(+Plateau, +Joueur, -Score) is det.
%
%   Comme heuristics:evaluer/3, mais compte les appels dans le flag
%   appels_heuristique (pour mesurer combien de positions sont explorées).

compter(Plateau, Joueur, Score) :-
    flag(appels_heuristique, N, N + 1),
    heuristics:evaluer(Plateau, Joueur, Score).

%!  appels(:But, -N) is det.
%
%   N est le nombre d'appels à compter/3 faits pendant l'exécution de But.

:- meta_predicate appels(0, -).
appels(But, N) :-
    flag(appels_heuristique, _, 0),
    once(But),
    flag(appels_heuristique, N, N).

:- begin_tests(ai_alphabeta).

% Sur la position de départ, valeur d'alpha-bêta = valeur de minimax,
% aux profondeurs 1 à 4.
test(meme_valeur_que_minimax, [forall(member(Prof, [1, 2, 3, 4])), true(VAB =:= VMM)]) :-
    depart(P),
    ai_alphabeta:valeur(P, noir, noir, Prof, -inf, inf, heuristics:evaluer, VAB),
    ai_minimax:valeur(P, noir, noir, Prof, heuristics:evaluer, VMM).

% Le coup choisi est optimal : sa valeur minimax est celle de la racine.
test(coup_optimal, VCoup =:= VRacine) :-
    depart(P),
    choisirCoupAlphaBeta(P, noir, 3, heuristics:evaluer, (L, C)),
    once(jouerCoup(P, noir, L, C, Nouveau)),
    ai_minimax:valeur(Nouveau, blanc, noir, 2, heuristics:evaluer, VCoup),
    ai_minimax:valeur(P, noir, noir, 3, heuristics:evaluer, VRacine).

% Même chose pour blanc (la racine n'est pas toujours noir).
test(coup_optimal_blanc, VCoup =:= VRacine) :-
    depart(P),
    coupsPossibles(P, noir, [(L0, C0)|_]),
    once(jouerCoup(P, noir, L0, C0, P1)),
    choisirCoupAlphaBeta(P1, blanc, 3, heuristics:evaluer, (L, C)),
    once(jouerCoup(P1, blanc, L, C, Nouveau)),
    ai_minimax:valeur(Nouveau, noir, blanc, 2, heuristics:evaluer, VCoup),
    ai_minimax:valeur(P1, blanc, blanc, 3, heuristics:evaluer, VRacine).

% L'élagage fonctionne : moins d'appels à l'heuristique que minimax,
% pour le même résultat.
test(elague, [true((Valeur =:= VMM, NAB < NMM))]) :-
    depart(P),
    appels(ai_alphabeta:valeur(P, noir, noir, 4, -inf, inf, test_ai_alphabeta:compter, Valeur), NAB),
    appels(ai_minimax:valeur(P, noir, noir, 4, test_ai_alphabeta:compter, VMM), NMM).

% Fin de partie : personne ne peut jouer, on prend la note du plateau final.
test(fin_de_partie, V =:= W) :-
    plateau([1-1-noir], P),
    heuristics:evaluer(P, noir, W),
    ai_alphabeta:valeur(P, noir, noir, 2, -inf, inf, heuristics:evaluer, V).

% Passe : blanc n'a aucun coup sur ce plateau, noir joue (1,3) puis la
% partie est finie avec 3 pions noirs contre 0.
test(passe, V =:= -30000) :-
    plateau([1-1-noir, 1-2-blanc], P),
    ai_alphabeta:valeur(P, blanc, blanc, 2, -inf, inf, heuristics:evaluer, V).

% Le coup choisi prend le coin (1,1) plutôt que (4,6).
test(choisit_le_coin, Coup == (1, 1)) :-
    plateau([1-2-blanc, 1-3-noir, 4-4-noir, 4-5-blanc], P),
    choisirCoupAlphaBeta(P, noir, 1, heuristics:evaluer, Coup).

% Le coup choisi est toujours un coup légal.
test(coup_legal) :-
    depart(P),
    choisirCoupAlphaBeta(P, noir, 2, heuristics:evaluer, Coup),
    coupsPossibles(P, noir, Coups),
    memberchk(Coup, Coups).

% Profondeur 0 : traitée comme 1, un coup est quand même choisi.
test(profondeur_minimale, Coup == Coup1) :-
    depart(P),
    choisirCoupAlphaBeta(P, noir, 0, heuristics:evaluer, Coup),
    choisirCoupAlphaBeta(P, noir, 1, heuristics:evaluer, Coup1).

% Adaptateur pour game.pl : le coup rendu est dans la liste des coups légaux.
test(adaptateur_game, [true(memberchk(Coup, Coups)), nondet]) :-
    depart(P),
    coupsPossibles(P, noir, Coups),
    ai_alphabeta(P, noir, Coups, Coup).

% Via la vraie boucle de jeu : une partie complète alpha-bêta contre alpha-bêta.
test(partie_complete, [true(memberchk(Gagnant, [noir, blanc, egalite])), nondet]) :-
    with_output_to(string(_),
                   game:jouerPartie(ia(ai_alphabeta), ia(ai_alphabeta),
                                    resultat(Gagnant, _, _))).

% Aucun coup légal : choisirCoupAlphaBeta échoue (la passe est gérée par game.pl).
test(sans_coup, fail) :-
    plateau([1-1-noir], P),
    choisirCoupAlphaBeta(P, noir, 2, heuristics:evaluer, _).

% Même valeur que minimax sur des positions variées, avec trois heuristiques.
test(meme_valeur_positions_variees,
     [forall((member(H, [evaluer, evaluerGrille, evaluerComplet]), between(1, 5, G), member(T, [12, 30, 50]))),
      VAB =:= VMM]) :-
    tournament:ouverture(G, T, P, J),
    ai_alphabeta:valeur(P, J, J, 2, -inf, inf, heuristics:H, VAB),
    ai_minimax:valeur(P, J, J, 2, heuristics:H, VMM).

test(adaptateur_complet, [true(memberchk(Coup, Coups)), nondet]) :-
    depart(P),
    coupsPossibles(P, noir, Coups),
    ai_alphabeta_complet(P, noir, Coups, Coup).

:- end_tests(ai_alphabeta).
