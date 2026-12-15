/*  Tests de l'IA minimax

    Les tests utilisent les vraies règles (rules.pl) sur de petits plateaux
    construits à la main avec plateau/2. Un plateau est décrit par la liste
    de ses pions L-C-Couleur ; toutes les autres cases sont vides.
*/

:- module(test_ai_minimax, []).

:- use_module(library(plunit)).
:- use_module('../src/rules').
:- use_module('../src/heuristics').
:- use_module('../src/ai/minimax').

%!  plateau(+Pions, -Plateau) is det.
%
%   Plateau 8x8 contenant les pions L-C-Couleur de Pions, le reste vide.

plateau(Pions, Plateau) :-
    numlist(1, 8, Indices),
    findall(Ligne,
            (   member(L, Indices),
                findall(Case,
                        (   member(C, Indices),
                            (   memberchk(L-C-Couleur, Pions)
                            ->  Case = Couleur
                            ;   Case = vide
                            )
                        ),
                        Ligne)
            ),
            Plateau).

%!  depart(-Plateau) is det.
%
%   Plateau de départ d'Othello.

depart(P) :-
    plateau([4-4-noir, 4-5-blanc, 5-4-blanc, 5-5-noir], P).

:- begin_tests(ai_minimax).

% Profondeur 0 : on prend simplement la note de l'heuristique.
test(arret_profondeur_0, V =:= W) :-
    depart(P),
    heuristics:evaluer(P, noir, W),
    ai_minimax:valeur(P, noir, noir, 0, heuristics:evaluer, V).

% Profondeur 1 : l'IA prend le max des notes des plateaux suivants.
test(profondeur_1_max, V =:= Max) :-
    depart(P),
    coupsPossibles(P, noir, Coups),
    findall(N,
            (   member((L, C), Coups),
                jouerCoup(P, noir, L, C, P1),
                heuristics:evaluer(P1, noir, N)
            ),
            Notes),
    max_list(Notes, Max),
    ai_minimax:valeur(P, noir, noir, 1, heuristics:evaluer, V).

% Profondeur 2 : max sur les coups de l'IA du min sur les réponses adverses.
test(profondeur_2_max_min, V =:= Attendu) :-
    depart(P),
    coupsPossibles(P, noir, Coups),
    findall(MinReponses,
            (   member((L, C), Coups),
                jouerCoup(P, noir, L, C, P1),
                coupsPossibles(P1, blanc, Reponses),
                findall(N,
                        (   member((L2, C2), Reponses),
                            jouerCoup(P1, blanc, L2, C2, P2),
                            heuristics:evaluer(P2, noir, N)
                        ),
                        Notes),
                min_list(Notes, MinReponses)
            ),
            Mins),
    max_list(Mins, Attendu),
    ai_minimax:valeur(P, noir, noir, 2, heuristics:evaluer, V).

% Fin de partie : personne ne peut jouer, on prend la note du plateau final.
test(fin_de_partie, V =:= W) :-
    plateau([1-1-noir], P),
    heuristics:evaluer(P, noir, W),
    ai_minimax:valeur(P, noir, noir, 2, heuristics:evaluer, V).

% Passe : blanc n'a aucun coup sur ce plateau, noir joue (1,3) puis la
% partie est finie avec 3 pions noirs contre 0.
test(passe, V =:= -30000) :-
    plateau([1-1-noir, 1-2-blanc], P),
    ai_minimax:valeur(P, blanc, blanc, 2, heuristics:evaluer, V).

% Le coup choisi prend le coin (1,1) plutôt que (4,6).
test(choisit_le_coin, Coup == (1, 1)) :-
    plateau([1-2-blanc, 1-3-noir, 4-4-noir, 4-5-blanc], P),
    choisirCoupMinimax(P, noir, 1, heuristics:evaluer, Coup).

% Le coup choisi est toujours un coup légal.
test(coup_legal) :-
    depart(P),
    choisirCoupMinimax(P, noir, 2, heuristics:evaluer, Coup),
    coupsPossibles(P, noir, Coups),
    memberchk(Coup, Coups).

% Profondeur 0 ou négative : traitée comme 1, un coup est quand même choisi.
test(profondeur_minimale, Coup == Coup1) :-
    depart(P),
    choisirCoupMinimax(P, noir, 0, heuristics:evaluer, Coup),
    choisirCoupMinimax(P, noir, 1, heuristics:evaluer, Coup1).

% Adaptateur pour game.pl : le coup rendu est dans la liste des coups légaux.
test(adaptateur_game, [true(memberchk(Coup, Coups)), nondet]) :-
    depart(P),
    coupsPossibles(P, noir, Coups),
    ai_minimax(P, noir, Coups, Coup).

% Via la vraie boucle de jeu : une partie complète IA minimax contre IA minimax.
test(partie_complete, [true(memberchk(Gagnant, [noir, blanc, egalite])), nondet]) :-
    with_output_to(string(_),
                   game:jouerPartie(ia(ai_minimax), ia(ai_minimax),
                                    resultat(Gagnant, _, _))).

% Aucun coup légal : choisirCoupMinimax échoue (la passe est gérée par game.pl).
test(sans_coup, fail) :-
    plateau([1-1-noir], P),
    choisirCoupMinimax(P, noir, 2, heuristics:evaluer, _).

:- end_tests(ai_minimax).
