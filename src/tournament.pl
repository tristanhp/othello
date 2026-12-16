/*  Tournois entre IA

    Séries de parties IA contre IA, sans affichage, et bilan statistique
    (victoires, écart de pions, intervalle de confiance).

    Minimax et alpha-bêta sont déterministes : depuis le plateau de départ,
    ils rejoueraient toujours la même partie. Chaque partie commence donc par
    quelques coups aléatoires (ouverture), reproductibles grâce à une graine.
    Chaque ouverture est jouée deux fois en échangeant les couleurs, pour que
    ni la couleur ni une ouverture déséquilibrée n'avantage une IA.

    Une IA est un prédicat Strategie(+Plateau, +Joueur, +Coups, -Coup), comme
    dans game.pl (ai_random:ai_random, ai_minimax:ai_minimax...).
*/

:- module(tournament, [ouverture/4, partie/5, partieDuel/5, duel/4, bilan/2, intervalle/4]).

:- use_module(library(random)).
:- use_module(board, [plateau_init/1]).
:- use_module(rules).

:- meta_predicate partie(4, 4, +, +, -).
:- meta_predicate partieDuel(4, 4, +, +, -).
:- meta_predicate duel(4, 4, +, -).

% Nombre de coups aléatoires joués avant de donner la main aux IA.
coupsOuverture(6).

%!  ouverture(+Graine, +N, -Plateau, -Joueur) is det.
%
%   Plateau est obtenu après N tours joués au hasard depuis le départ, et
%   c'est à Joueur de jouer. La même Graine donne toujours le même plateau.

ouverture(Graine, N, Plateau, Joueur) :-
    set_random(seed(Graine)),
    plateau_init(Depart),
    jouerAuHasard(N, Depart, noir, Plateau, Joueur).

jouerAuHasard(0, Plateau, Joueur, Plateau, Joueur) :-
    !.                              % coupure rouge : sans elle, N deviendrait négatif
jouerAuHasard(N, Plateau, Joueur, PlateauFin, JoueurFin) :-
    N1 is N - 1,
    adversaire(Joueur, Autre),
    coupsPossibles(Plateau, Joueur, Coups),
    (   Coups == []
    ->  Nouveau = Plateau           % Joueur passe
    ;   random_member((L, C), Coups),
        once(jouerCoup(Plateau, Joueur, L, C, Nouveau))
    ),
    jouerAuHasard(N1, Nouveau, Autre, PlateauFin, JoueurFin).

%!  partie(:IANoir, :IABlanc, +Plateau, +Joueur, -Ecart) is det.
%
%   Joue une partie sans affichage à partir de Plateau, Joueur ayant le
%   trait. Ecart est le nombre de pions noirs moins le nombre de pions
%   blancs à la fin. Lève une erreur si une IA ne donne pas un coup légal.

partie(IANoir, IABlanc, Plateau, Joueur, Ecart) :-
    coupsPossibles(Plateau, Joueur, Coups),
    adversaire(Joueur, Autre),
    (   Coups = [_|_]
    ->  ( Joueur == noir -> IA = IANoir ; IA = IABlanc ),
        (   once(call(IA, Plateau, Joueur, Coups, Coup)),
            memberchk(Coup, Coups)
        ->  true
        ;   throw(error(domain_error(coup_legal, IA), _))
        ),
        Coup = (L, C),
        once(jouerCoup(Plateau, Joueur, L, C, Nouveau)),
        partie(IANoir, IABlanc, Nouveau, Autre, Ecart)
    ;   doitPasser(Plateau, Autre)
    ->  score(Plateau, noir, N),
        score(Plateau, blanc, B),
        Ecart is N - B
    ;   partie(IANoir, IABlanc, Plateau, Autre, Ecart)
    ).

%!  partieDuel(:IA1, :IA2, +Graine, +Couleur, -Ecart) is det.
%
%   Joue une partie sur l'ouverture Graine, IA1 ayant la couleur Couleur.
%   Ecart est l'avance en pions d'IA1 à la fin (négative si elle perd).

partieDuel(IA1, IA2, Graine, Couleur, Ecart) :-
    coupsOuverture(N),
    ouverture(Graine, N, Plateau, Joueur),
    (   Couleur == noir
    ->  partie(IA1, IA2, Plateau, Joueur, Ecart)
    ;   partie(IA2, IA1, Plateau, Joueur, E),
        Ecart is -E
    ).

%!  duel(:IA1, :IA2, +Graines, -Bilan) is det.
%
%   Joue deux parties (une par couleur) pour chaque graine de Graines.
%   Bilan est du point de vue d'IA1 (voir bilan/2).

duel(IA1, IA2, Graines, Bilan) :-
    findall(Ecart,
            (   member(Graine, Graines),
                member(Couleur, [noir, blanc]),
                partieDuel(IA1, IA2, Graine, Couleur, Ecart)
            ),
            Ecarts),
    bilan(Ecarts, Bilan).

%!  bilan(+Ecarts, -Bilan) is det.
%
%   Bilan est le terme bilan(Victoires, Nuls, Defaites, EcartMoyen) d'une
%   liste non vide d'écarts de pions.

bilan(Ecarts, bilan(V, N, D, EcartMoyen)) :-
    aggregate_all(count, (member(E, Ecarts), E > 0), V),
    aggregate_all(count, member(0, Ecarts), N),
    aggregate_all(count, (member(E, Ecarts), E < 0), D),
    sum_list(Ecarts, Somme),
    EcartMoyen is Somme / float(V + N + D).

%!  intervalle(+Bilan, -Taux, -Bas, -Haut) is det.
%
%   Taux est le pourcentage de points marqués (victoire 1, nul 0,5) et
%   [Bas, Haut] son intervalle de confiance à 95 % (méthode de Wilson, qui
%   reste valable pour des taux proches de 0 ou 100 %).

intervalle(bilan(V, N, D, _), Taux, Bas, Haut) :-
    Total is V + N + D,
    P is (V + N / 2.0) / Total,
    Z = 1.96,
    Denominateur is 1 + Z**2 / Total,
    Centre is (P + Z**2 / (2 * Total)) / Denominateur,
    Marge is Z * sqrt(P * (1 - P) / Total + Z**2 / (4 * Total**2)) / Denominateur,
    Taux is 100 * P,
    Bas is 100 * max(0, Centre - Marge),
    Haut is 100 * min(1, Centre + Marge).
