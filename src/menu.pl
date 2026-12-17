/*  Menu de jeu

    Demande qui joue noir (joueur A) et qui joue blanc (joueur B), puis lance
    la partie. Chaque joueur est un humain ou une IA ; pour minimax et
    alpha-bêta, on choisit aussi l'heuristique et la profondeur de recherche.

    Un joueur choisi dans le menu est décrit par un des termes :
    - humain ;
    - aleatoire ;
    - recherche(Algo, Heuristique, Profondeur), avec Algo minimax ou
      alphabeta et Heuristique un prédicat de heuristics.pl.
*/

:- module(menu, [menu/0, lireJoueur/2, jouerIA/6]).

:- use_module(game, [jouerPartie/3]).
:- use_module(heuristics).
:- use_module('ai/random').
:- use_module('ai/minimax').
:- use_module('ai/alphabeta').

%%%%%%%% FAITS %%%%%%%%

% Choix proposés : liste de Valeur-Libellé, numérotée à partir de 1.
typesJoueur([ humain-"Humain",
              aleatoire-"IA aléatoire",
              minimax-"IA minimax",
              alphabeta-"IA alpha-bêta" ]).

heuristiques([ evaluer-"Finale : pions, mobilité et position selon la phase",
               evaluerGrille-"Première version : grille seule",
               evaluerComplet-"Variante : position et mobilité, poids fixes",
               evaluerMateriel-"Nombre de pions seul" ]).

profondeurs([ 1-"1 coup",
              2-"2 coups",
              3-"3 coups (conseillé, réponse en moins d'une seconde environ)",
              4-"4 coups (alpha-bêta : environ 1 s ; minimax : jusqu'à 10 s)",
              5-"5 coups (alpha-bêta : environ 5 s ; minimax : très lent)" ]).

rythmes([ continu-"Enchaîner les coups",
          pas_a_pas-"Attendre Entrée après chaque coup" ]).

%%%%%%%% MENU %%%%%%%%

%!  menu is det.
%
%   Demande les deux joueurs, puis joue la partie. Si les deux sont des IA,
%   demande aussi s'il faut attendre Entrée entre les coups.

menu :-
    format("~n=== Othello ===~n"),
    lireJoueur("Joueur A (noir, X, commence)", JoueurA),
    lireJoueur("Joueur B (blanc, O)", JoueurB),
    lireRythme(JoueurA, JoueurB, Rythme),
    nomJoueur(JoueurA, NomA),
    nomJoueur(JoueurB, NomB),
    format("~nNoir (X) : ~w~nBlanc (O) : ~w~n~n", [NomA, NomB]),
    controleur(JoueurA, Rythme, ControleurA),
    controleur(JoueurB, Rythme, ControleurB),
    once(jouerPartie(ControleurA, ControleurB, _)).

%!  lireJoueur(+Titre, -Joueur) is det.
%
%   Joueur est la description du joueur choisi au clavier (voir l'en-tête).

lireJoueur(Titre, Joueur) :-
    typesJoueur(Types),
    lireChoix(Titre, Types, Type),
    (   memberchk(Type, [minimax, alphabeta])
    ->  heuristiques(Heuristiques),
        lireChoix("Heuristique", Heuristiques, Heuristique),
        profondeurs(Profondeurs),
        lireChoix("Profondeur de recherche", Profondeurs, Profondeur),
        Joueur = recherche(Type, Heuristique, Profondeur)
    ;   Joueur = Type
    ).

% Rythme de la partie : la question n'est posée que si aucun humain ne joue.
lireRythme(JoueurA, JoueurB, Rythme) :-
    (   memberchk(humain, [JoueurA, JoueurB])
    ->  Rythme = continu
    ;   rythmes(Rythmes),
        lireChoix("Déroulement", Rythmes, Rythme)
    ).

% Affiche les choix numérotés et relit jusqu'à obtenir un numéro valide.
lireChoix(Titre, Choix, Valeur) :-
    format("~n~w :~n", [Titre]),
    forall(nth1(N, Choix, _-Libelle), format("  ~d. ~w~n", [N, Libelle])),
    lireNumero(Choix, Valeur).

lireNumero(Choix, Valeur) :-
    lireLigne("> ", Entree),
    split_string(Entree, "", " \t\r", [Texte]),   % retire les espaces autour
    (   nth1(N, Choix, V-_),
        number_string(N, Texte)
    ->  Valeur = V
    ;   writeln("Choix invalide. Réessayez."),
        lireNumero(Choix, Valeur)
    ).

% Ligne lue au clavier ; lève une erreur si la saisie est interrompue.
lireLigne(Invite, Entree) :-
    write(Invite),
    flush_output,
    read_line_to_string(user_input, Entree),
    (   Entree == end_of_file
    ->  throw(error(end_of_file, context(menu:lireLigne/2, "Saisie interrompue")))
    ;   true
    ).

% Nom affiché pour un joueur.
nomJoueur(recherche(Algo, Heuristique, Profondeur), Nom) :-
    typesJoueur(Types),
    memberchk(Algo-NomAlgo, Types),
    heuristiques(Heuristiques),
    memberchk(Heuristique-NomHeuristique, Heuristiques),
    format(string(Nom), "~w, profondeur ~d, heuristique « ~w »",
           [NomAlgo, Profondeur, NomHeuristique]).
nomJoueur(Type, Nom) :-
    atom(Type),
    typesJoueur(Types),
    memberchk(Type-Nom, Types).

%%%%%%%% LIEN AVEC LA BOUCLE DE JEU %%%%%%%%

% Contrôleur attendu par game:jouerPartie/3 pour un joueur du menu.
controleur(Joueur, Rythme, Controleur) :-
    (   Joueur == humain
    ->  Controleur = humain
    ;   Controleur = ia(menu:jouerIA(Joueur, Rythme))
    ).

%!  jouerIA(+IA, +Rythme, +Plateau, +Joueur, +Coups, -Coup) is semidet.
%
%   Stratégie pour game.pl : Coup est le coup choisi par IA (aleatoire ou
%   recherche/3) pour la couleur Joueur. Annonce le coup et le temps de
%   réflexion, puis attend Entrée si Rythme vaut pas_a_pas.

jouerIA(IA, Rythme, Plateau, Joueur, Coups, Coup) :-
    statistics(walltime, [Debut, _]),
    once(coupIA(IA, Plateau, Joueur, Coups, Coup)),
    statistics(walltime, [Fin, _]),
    Secondes is (Fin - Debut) / 1000,
    Coup = (Ligne, Colonne),
    format("~w joue ~d,~d (~2f s)~n", [Joueur, Ligne, Colonne, Secondes]),
    (   Rythme == pas_a_pas
    ->  lireLigne("Entrée pour continuer ", _)
    ;   true
    ).

coupIA(aleatoire, Plateau, Joueur, Coups, Coup) :-
    ai_random(Plateau, Joueur, Coups, Coup).
coupIA(recherche(minimax, Heuristique, Profondeur), Plateau, Joueur, _, Coup) :-
    choisirCoupMinimax(Plateau, Joueur, Profondeur, heuristics:Heuristique, Coup).
coupIA(recherche(alphabeta, Heuristique, Profondeur), Plateau, Joueur, _, Coup) :-
    choisirCoupAlphaBeta(Plateau, Joueur, Profondeur, heuristics:Heuristique, Coup).
