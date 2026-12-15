/*  Plateaux de test

    Outils partagés par les tests des IA : construction de petits plateaux
    à la main. Ce fichier ne contient aucun test (il n'est pas chargé par
    run_tests.pl, qui ne charge que tests/test_*.pl).
*/

:- module(plateaux, [plateau/2, depart/1]).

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

depart(Plateau) :-
    plateau([4-4-noir, 4-5-blanc, 5-4-blanc, 5-5-noir], Plateau).
