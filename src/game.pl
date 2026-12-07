/* Boucle de jeu
   Implémentation du déroulement d'une partie d'Othello. 
   Le plateau est initialisé, puis les joueurs jouent à tour de rôle.
   A chaque tour, écris une entrée parmi les coups légaux, ou passe si aucun coup n'est possible.
   A la fin, le score est calculé et le gagnant est annoncé.
*/

:- module(game, [jouerPartie/0, jouerPartie/3]).

% Lance une partie JcJ avec les deux joueurs humains.
jouerPartie :-
    jouerPartie(humain, humain, _).

% Lance une partie avec un controleur pour chaque couleur et retourne le resultat.
jouerPartie(JoueurNoir, JoueurBlanc, Resultat) :-
    validerJoueur(JoueurNoir),
    validerJoueur(JoueurBlanc),

    plateau_init(Plateau),
    boucleJeu(Plateau, noir, JoueurNoir, JoueurBlanc, Resultat).

% Les seuls controleurs acceptes sont humain et ia(PredicatStrategie).
validerJoueur(humain) :-
    !.
validerJoueur(ia(Strategie)) :-
    !,
    must_be(callable, Strategie).
validerJoueur(Joueur) :-
    domain_error(type_joueur, Joueur).

% Arrete la partie lorsque les deux couleurs ne peuvent plus jouer et annonce le resultat.
boucleJeu(Plateau, _, _, _, Resultat) :-
    affichePlateau(Plateau),
    finPartie(Plateau),
    !,
    score(Plateau, noir, ScoreNoir),
    score(Plateau, blanc, ScoreBlanc),
    gagnant(Plateau, Gagnant),
    Resultat = resultat(Gagnant, ScoreNoir, ScoreBlanc),
    format("Fin de partie : ~w (noir ~d, blanc ~d).~n",
           [Gagnant, ScoreNoir, ScoreBlanc]).

% Si le joueur courant n'a aucun coup, il passe; sinon son controleur choisit.
% Le plateau reste un argument et est remplacé par la version apres le coup.
boucleJeu(Plateau, Joueur, JoueurNoir, JoueurBlanc, Resultat) :-
    coupsPossibles(Plateau, Joueur, Coups),
    (   Coups = []
    ->  format("~w n'a aucun coup legal : passe son tour.~n", [Joueur]),
        adversaire(Joueur, JoueurSuivant),
        boucleJeu(Plateau, JoueurSuivant, JoueurNoir, JoueurBlanc, Resultat)
    ;   selecteur(Joueur, JoueurNoir, JoueurBlanc, Controleur),
        choisirCoup(Controleur, Plateau, Joueur, Coups, Coup),
        Coup = (Ligne, Colonne),
        jouerCoup(Plateau, Joueur, Ligne, Colonne, NouveauPlateau),
        adversaire(Joueur, JoueurSuivant),
        boucleJeu(NouveauPlateau, JoueurSuivant,
                  JoueurNoir, JoueurBlanc, Resultat)
    ).

% Associe la couleur du tour au controleur configure pour cette couleur.
selecteur(noir, JoueurNoir, _, JoueurNoir).
selecteur(blanc, _, JoueurBlanc, JoueurBlanc).

% Demande les coordonnees, puis recommence tant que l'entree n'est pas legale.
choisirCoup(humain, Plateau, Joueur, Coups, Coup) :-
    !,
    format("~w, entrez ligne,colonne. Coups possibles : ~w~n",
           [Joueur, Coups]),
    read_line_to_string(user_input, Entree),
    (   Entree == end_of_file
    ->  throw(error(end_of_file,
                    context(game:choisirCoup/5, "Saisie du coup interrompue")))
    ;   (   lireCoup(Entree, CoupSaisi),
            memberchk(CoupSaisi, Coups)
        ->  Coup = CoupSaisi
        ;   writeln("Saisie invalide. Reessayez."),
            choisirCoup(humain, Plateau, Joueur, Coups, Coup)
        )
    ).
% Une strategie IA recoit le plateau, le joueur et les coups legaux disponibles.
% Son choix est valide avant d'etre applique par la boucle.
choisirCoup(ia(Strategie), Plateau, Joueur, Coups, Coup) :-
    !,
    (   once(call(Strategie, Plateau, Joueur, Coups, Coup))
    ->  (   memberchk(Coup, Coups)
        ->  true
        ;   domain_error(coup_legal, Coup)
        )
    ;   throw(error(existence_error(coup_legal, aucun),
                    context(game:choisirCoup/5,
                            "La strategie IA n'a pas choisi de coup")))
    ).

% Convertit une saisie "ligne,colonne" en coordonnees numeriques.
lireCoup(Entree, (Ligne, Colonne)) :-
    split_string(Entree, ", \t", " \t", [TexteLigne, TexteColonne]),
    lireEntier(TexteLigne, Ligne),
    lireEntier(TexteColonne, Colonne).

% N'accepte que des entiers positifs ecrits en chiffres.
lireEntier(Texte, Nombre) :-
    string_codes(Texte, Codes),
    Codes \= [],
    maplist(chiffre, Codes),
    number_string(Nombre, Texte).

chiffre(Code) :-
    between(0'0, 0'9, Code).
