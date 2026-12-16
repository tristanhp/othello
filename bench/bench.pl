/*  Banc d'essai des IA

    swipl bench/bench.pl demo      mesures et duels rapides, en direct
    swipl bench/bench.pl cout      mesures de temps seules, enregistrées en CSV
    swipl bench/bench.pl complet   toutes les mesures, enregistrées en CSV
                                   dans bench/resultats/

    Les duels sont répartis sur plusieurs processus SWI-Prolog, un par coeur,
    et non sur des threads : le ramasse-miettes de SWI-Prolog 11.0.0 peut
    s'arrêter sur une erreur interne quand plusieurs threads cherchent des
    coups en même temps. Chaque processus est ce même fichier, lancé avec
    partie IA1 IA2 Premiere Derniere Reste Pas. Les mesures de temps sont
    faites dans un seul processus, hors duels, pour ne pas être perturbées.
*/

:- module(bench, []).

:- initialization(main, main).

:- ensure_loaded('../load').
:- use_module(library(process)).
:- use_module(library(csv)).

:- prolog_load_context(source, Source),
   asserta(fichierBench(Source)).

:- dynamic fichierBench/1.

%%%%%%%% IA COMPAREES %%%%%%%%

%!  ia(?Nom, ?Strategie) is nondet.
%
%   Nom désigne Strategie (arité 4, voir tournament.pl). Le chiffre final est
%   la profondeur de recherche. Sauf minimax3, toutes utilisent alpha-bêta et
%   leur nom est celui de l'heuristique (phases = heuristics:evaluer).

ia(aleatoire,  ai_random:ai_random).
ia(minimax3,   bench:chercher(minimax, 3, evaluerGrille)).
ia(grille1,    bench:chercher(alphabeta, 1, evaluerGrille)).
ia(grille2,    bench:chercher(alphabeta, 2, evaluerGrille)).
ia(grille3,    bench:chercher(alphabeta, 3, evaluerGrille)).
ia(grille4,    bench:chercher(alphabeta, 4, evaluerGrille)).
ia(materiel3,  bench:chercher(alphabeta, 3, evaluerMateriel)).
ia(coins3,     bench:chercher(alphabeta, 3, evaluerAvec(0, oui))).
ia(mobilite3,  bench:chercher(alphabeta, 3, evaluerAvec(10, non))).
ia(phases3,    bench:chercher(alphabeta, 3, evaluer)).
ia(complet3,   bench:chercher(alphabeta, 3, evaluerComplet)).

chercher(minimax, Prof, H, Plateau, Joueur, _, Coup) :-
    choisirCoupMinimax(Plateau, Joueur, Prof, heuristics:H, Coup).
chercher(alphabeta, Prof, H, Plateau, Joueur, _, Coup) :-
    choisirCoupAlphaBeta(Plateau, Joueur, Prof, heuristics:H, Coup).

%%%%%%%% COMMANDES %%%%%%%%

main([demo]) :-
    !,                              % coupure verte : les commandes s'excluent
    numlist(1, 3, Graines),
    titre("Cout d'un coup (9 positions)"),
    tableauCout([minimax-evaluerGrille-3, alphabeta-evaluerGrille-3,
                 alphabeta-evaluer-3, alphabeta-evaluerComplet-3],
                Graines, _),
    titre("Duels (20 parties chacun)"),
    tableauDuels([grille3-aleatoire, grille3-grille1,
                  phases3-grille3, complet3-grille3, complet3-phases3], 101, 110, _).
main([cout]) :-
    !,                              % coupure verte
    numlist(1, 5, Graines),
    titre("Cout d'un coup selon la profondeur (15 positions)"),
    tableauCout([minimax-evaluerGrille-4, alphabeta-evaluerGrille-5,
                 alphabeta-evaluer-4, alphabeta-evaluerComplet-4],
                Graines, Couts),
    enregistrer('cout_profondeur.csv', Couts),
    titre("Cout d'un coup selon le moment de la partie (alpha-beta, profondeur 3)"),
    tableauPhases(Graines, Phases),
    enregistrer('cout_phase.csv', Phases),
    titre("Cout d'une evaluation"),
    tableauEvaluation(Graines, Evaluations),
    enregistrer('cout_evaluation.csv', Evaluations).
main([complet]) :-
    !,                              % coupure verte
    main([cout]),
    titre("Duels (100 parties chacun)"),
    tableauDuels([grille1-aleatoire, grille3-aleatoire, materiel3-aleatoire,
                  complet3-aleatoire,
                  grille2-grille1, grille3-grille2, grille4-grille3,
                  minimax3-grille3, grille3-materiel3,
                  coins3-grille3, mobilite3-grille3, complet3-grille3,
                  complet3-grille4, phases3-aleatoire, phases3-grille3,
                  phases3-grille4, complet3-phases3], 101, 150, Duels),
    enregistrer('duels.csv', Duels).
main([partie, IA1, IA2 | Nombres]) :-
    !,                              % coupure verte
    maplist(atom_number, Nombres, [Premiere, Derniere, Reste, Pas]),
    jouerPart(IA1, IA2, Premiere, Derniere, Reste, Pas).
main(_) :-
    format(user_error, "Usage : swipl bench/bench.pl demo|cout|complet~n", []),
    halt(2).

titre(Texte) :-
    format("~n== ~s ==~n~n", [Texte]).

% Écrit les lignes (termes ligne/N, en-tête compris) dans bench/resultats/Nom.
enregistrer(Nom, Lignes) :-
    fichierBench(Source),
    file_directory_name(Source, Dossier),
    atomic_list_concat([Dossier, '/resultats/', Nom], Fichier),
    csv_write_file(Fichier, Lignes, [line_terminator("\n")]).

%%%%%%%% COUT %%%%%%%%

% Moments de la partie mesurés : nombre de tours déjà joués.
moment(debut, 8).
moment(milieu, 26).
moment(fin, 44).

echantillon(Graines, Positions) :-
    findall(P, (moment(_, T), positions(T, Graines, Ps), member(P, Ps)), Positions).

% Chaque élément Algo-Heuristique-ProfMax est mesuré de la profondeur 1 à ProfMax.
tableauCout(Series, Graines, [ligne(algo, heuristique, profondeur, evaluations, ms_moyen, ms_max)|Lignes]) :-
    echantillon(Graines, Positions),
    format("~w~t~12|~w~t~30|~t~w~8+~t~w~14+~t~w~12+~t~w~12+~n",
           [algo, heuristique, prof, evaluations, ms_moyen, ms_max]),
    findall(Ligne,
            (   member(Algo-H-Max, Series),
                between(1, Max, Prof),
                maplist(coutRecherche(Algo, Prof, heuristics:H), Positions, Couts),
                coutMoyen(Couts, cout(N, Ms), MsMax),
                format("~w~t~12|~w~t~30|~t~d~8+~t~0f~14+~t~1f~12+~t~1f~12+~n",
                       [Algo, H, Prof, N, Ms, MsMax]),
                flush_output,
                maplist(arrondi, [N, Ms, MsMax], Arrondis),
                Ligne =.. [ligne, Algo, H, Prof | Arrondis]
            ),
            Lignes).

tableauPhases(Graines, [ligne(moment, tours_joues, coups_legaux, evaluations, ms_moyen, ms_max)|Lignes]) :-
    format("~w~t~12|~t~w~8+~t~w~14+~t~w~14+~t~w~12+~t~w~12+~n",
           [moment, tours, coups_legaux, evaluations, ms_moyen, ms_max]),
    findall(Ligne,
            (   moment(Nom, Tours),
                positions(Tours, Graines, Positions),
                maplist(nbCoups, Positions, Nbs),
                sum_list(Nbs, Somme),
                length(Nbs, Nb),
                Coups is Somme / float(Nb),
                maplist(coutRecherche(alphabeta, 3, heuristics:evaluerGrille), Positions, Couts),
                coutMoyen(Couts, cout(N, Ms), MsMax),
                format("~w~t~12|~t~d~8+~t~1f~14+~t~0f~14+~t~1f~12+~t~1f~12+~n",
                       [Nom, Tours, Coups, N, Ms, MsMax]),
                maplist(arrondi, [Coups, N, Ms, MsMax], Arrondis),
                Ligne =.. [ligne, Nom, Tours | Arrondis]
            ),
            Lignes).

nbCoups(Plateau-Joueur, N) :-
    coupsPossibles(Plateau, Joueur, Coups),
    length(Coups, N).

% Temps moyen d'une évaluation, et part du test de fin de partie.
tableauEvaluation(Graines, [ligne(operation, microsecondes)|Lignes]) :-
    echantillon(Graines, Positions),
    findall(ligne(Nom, Us),
            (   member(Nom, [evaluerGrille, finPartie, evaluer, evaluerComplet, evaluerMateriel]),
                maplist(tempsOperation(Nom), Positions, Temps),
                sum_list(Temps, Somme),
                length(Temps, Nb),
                Moyenne is Somme / Nb,
                format("~w~t~20|~t~1f~10+ us~n", [Nom, Moyenne]),
                arrondi(Moyenne, Us)
            ),
            Lignes).

tempsOperation(finPartie, Plateau-_, Us) :-
    !,                              % coupure rouge : finPartie n'est pas une heuristique
    tempsUnitaire(rules:finPartie(Plateau), 300, Us).
tempsOperation(H, Plateau-Joueur, Us) :-
    tempsUnitaire(call(heuristics:H, Plateau, Joueur, _), 300, Us).

% Arrondi à 0,1 près, pour les CSV.
arrondi(X, Y) :-
    format(atom(A), "~1f", [X]),
    atom_number(A, Y).

%%%%%%%% DUELS %%%%%%%%

tableauDuels(Duels, Premiere, Derniere,
             [ligne(ia1, ia2, victoires, nuls, defaites, points_pct, ic95_bas, ic95_haut, ecart_moyen)|Lignes]) :-
    format("~w~t~26|~t~w~12+~t~w~10+~t~w~18+~t~w~10+~n",
           ['IA1 contre IA2', 'V/N/D', 'points', 'IC 95 %', 'ecart']),
    findall(Ligne,
            (   member(IA1-IA2, Duels),
                ecarts(IA1, IA2, Premiere, Derniere, Ecarts),
                bilan(Ecarts, Bilan),
                Bilan = bilan(V, N, D, Ecart),
                intervalle(Bilan, Taux, Bas, Haut),
                format("~w / ~w~t~26|~t~w/~w/~w~12+~t~1f %~10+~t[~1f ; ~1f]~18+~t~1f~10+~n",
                       [IA1, IA2, V, N, D, Taux, Bas, Haut, Ecart]),
                flush_output,
                maplist(arrondi, [Taux, Bas, Haut, Ecart], Arrondis),
                Ligne =.. [ligne, IA1, IA2, V, N, D | Arrondis]
            ),
            Lignes).

% Joue les parties des graines Premiere à Derniere dans un processus par coeur.
ecarts(IA1, IA2, Premiere, Derniere, Ecarts) :-
    current_prolog_flag(cpu_count, Pas),
    current_prolog_flag(executable, Swipl),
    fichierBench(Source),
    Dernier is Pas - 1,
    findall(Pid-Sortie,
            (   between(0, Dernier, Reste),
                process_create(Swipl,
                               [Source, partie, IA1, IA2, Premiere, Derniere, Reste, Pas],
                               [stdout(pipe(Sortie)), process(Pid)])
            ),
            Processus),
    maplist(recolter, Processus, Listes),
    append(Listes, Ecarts),
    Attendu is 2 * (Derniere - Premiere + 1),
    (   length(Ecarts, Attendu)
    ->  true
    ;   throw(error(system_error(parties_manquantes(IA1, IA2)), _))
    ).

recolter(Pid-Sortie, Ecarts) :-
    read_term(Sortie, Ecarts, []),
    close(Sortie),
    process_wait(Pid, Etat),
    (   Etat == exit(0), is_list(Ecarts)
    ->  true
    ;   throw(error(system_error(processus(Etat)), _))
    ).

% Joue une partie sur Pas, à partir de la numéro Reste, et écrit les écarts.
jouerPart(IA1, IA2, Premiere, Derniere, Reste, Pas) :-
    ia(IA1, S1),
    ia(IA2, S2),
    findall(Ecart,
            (   between(Premiere, Derniere, Graine),
                nth0(I, [noir, blanc], Couleur),
                (2 * (Graine - Premiere) + I) mod Pas =:= Reste,
                partieDuel(S1, S2, Graine, Couleur, Ecart)
            ),
            Ecarts),
    format("~w.~n", [Ecarts]).
