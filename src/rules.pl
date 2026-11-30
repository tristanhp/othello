/*  Règles du jeu

    Coups légaux, retournement des pions encadrés, passe,
    détection de fin de partie et calcul du vainqueur.

    Tous les prédicats travaillent sur un plateau passé en argument
    (liste de 8 lignes de 8 cases) : on ne modifie jamais le plateau,
    on en construit un nouveau. Les lignes et colonnes vont de 1 à 8.
*/

:- module(rules, [adversaire/2, coupValide/4, coupsPossibles/3, jouerCoup/5,
                  doitPasser/2, finPartie/1, score/3, gagnant/2]).

%%%%%%%% FAITS %%%%%%%%

% La couleur adverse de chaque joueur
adversaire(noir, blanc).
adversaire(blanc, noir).

% Les 8 directions possibles autour d'une case : (déplacement ligne, déplacement colonne)
direction(-1, -1). direction(-1, 0). direction(-1, 1).
direction( 0, -1).                   direction( 0, 1).
direction( 1, -1). direction( 1, 0). direction( 1, 1).

%%%%%%%% LECTURE / ECRITURE D'UNE CASE %%%%%%%%

% Valeur V de la case (L, C) du plateau P. Echoue si la case est hors du plateau.
case(P, L, C, V) :-
    between(1, 8, L), between(1, 8, C), % On vérifie qu'on est bien dans le plateau
    nth1(L, P, Ligne),                  % On récupère la ligne numéro L
    nth1(C, Ligne, V).                  % Puis la case numéro C dans cette ligne

% NP est le plateau P où la case (L, C) vaut maintenant V
modifierCase(P, L, C, V, NP) :-
    nth1(L, P, Ligne),                  % On récupère la ligne à modifier
    remplacer(Ligne, C, V, NLigne),     % On remplace la case dans cette ligne
    remplacer(P, L, NLigne, NP).        % On remplace l'ancienne ligne par la nouvelle

% Remplace le I-ème élément d'une liste par V (récursif)
remplacer([_|Q], 1, V, [V|Q]).          % On est sur le bon élément : on le remplace
remplacer([T|Q], I, V, [T|NQ]) :-
    I > 1,
    I1 is I - 1,
    remplacer(Q, I1, V, NQ).            % Sinon on garde la tête et on continue dans la queue

%%%%%%%% PIONS ENCADRES %%%%%%%%

% Pions = liste des pions adverses encadrés si J joue en (L, C), dans la direction (DL, DC).
% On avance case par case : tant qu'on voit des pions adverses on les garde,
% et il faut finir sur un pion de J. Sinon (case vide ou bord) : échec.
encadre(P, J, L, C, DL, DC, Pions) :-
    L1 is L + DL, C1 is C + DC,         % Case suivante dans la direction
    case(P, L1, C1, V),                 % Sa valeur (échoue si on sort du plateau)
    encadreSuite(P, J, L1, C1, DL, DC, V, Pions).

encadreSuite(_, J, _, _, _, _, J, []).  % On tombe sur un pion à nous : on s'arrête
encadreSuite(P, J, L, C, DL, DC, V, [(L, C)|Reste]) :-
    adversaire(J, V),                   % Pion adverse : on le garde...
    encadre(P, J, L, C, DL, DC, Reste). % ...et on continue d'avancer (appel récursif)

% Pions = tous les pions retournés si J joue en (L, C), toutes directions confondues
pionsARetourner(P, J, L, C, Pions) :-
    findall(PionsDir,
            (direction(DL, DC), encadre(P, J, L, C, DL, DC, PionsDir)),
            Listes),                    % Une liste de pions par direction qui marche
    append(Listes, Pions).              % On les met toutes bout à bout

%%%%%%%% COUPS %%%%%%%%

% Un coup est valide si la case est vide et qu'il retourne au moins un pion
coupValide(P, J, L, C) :-
    case(P, L, C, vide),
    pionsARetourner(P, J, L, C, Pions),
    Pions \= [].

% Liste de tous les coups valides (L, C) du joueur J
coupsPossibles(P, J, Coups) :-
    findall((L, C), coupValide(P, J, L, C), Coups).

% NP est le plateau obtenu quand J joue en (L, C) : on pose le pion et on retourne les pions encadrés
jouerCoup(P, J, L, C, NP) :-
    coupValide(P, J, L, C),
    pionsARetourner(P, J, L, C, Pions),
    colorier(P, J, [(L, C)|Pions], NP). % La case jouée + les pions retournés passent à la couleur J

% Met toutes les cases de la liste à la couleur J (récursif)
colorier(P, _, [], P).
colorier(P, J, [(L, C)|Q], NP) :-
    modifierCase(P, L, C, J, P1),       % On colorie la première case
    colorier(P1, J, Q, NP).             % Puis le reste (appel récursif)

%%%%%%%% FIN DE PARTIE %%%%%%%%

% Le joueur J doit passer son tour s'il n'a aucun coup valide
doitPasser(P, J) :-
    coupsPossibles(P, J, []).

% La partie est finie quand aucun des deux joueurs ne peut jouer
finPartie(P) :-
    doitPasser(P, noir),
    doitPasser(P, blanc).

% N = nombre de pions de la couleur Couleur sur le plateau
score(P, Couleur, N) :-
    aggregate_all(count, (member(Ligne, P), member(Couleur, Ligne)), N).

% G = noir, blanc ou egalite selon le nombre de pions
gagnant(P, G) :-
    score(P, noir, N),
    score(P, blanc, B),
    resultat(N, B, G).

resultat(N, B, noir)    :- N > B.
resultat(N, B, blanc)   :- B > N.
resultat(N, N, egalite).
