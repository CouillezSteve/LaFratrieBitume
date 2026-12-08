# La Fratrie du Bitume — Modèle Conceptuel de Données (MCD)

> Méthode Merise · Version 1 (MVP) · Fichier Looping : `LaFratrieDuBitume_MCD.loo`

## Sommaire

1. [Vue d'ensemble](#1-vue-densemble)
2. [Schéma](#2-schéma)
3. [Entités](#3-entités)
4. [Associations](#4-associations)
5. [Règles de gestion](#5-règles-de-gestion)
6. [Passage au MLD](#6-passage-au-mld)

---

## 1. Vue d'ensemble

Le modèle compte **9 entités** et **17 associations**, réparties en quatre domaines autour de l'entité centrale **UTILISATEUR** :

| Domaine | Entités | Rôle |
|---|---|---|
| **Profil** | UTILISATEUR, COMPTE_OAUTH, MOTO, BADGE | Compte, connexion OAuth, garage, récompenses |
| **Sorties** | SORTIE | Balades proposées par les membres, validées par un admin |
| **Forum** | CATEGORIE, SUJET, MESSAGE | Entraide structurée, meilleure réponse, votes |
| **Modération** | SIGNALEMENT | Signalement de contenus ou de membres, traitement par un admin |

---

## 2. Schéma

Rectangles = entités · Ovales = associations · Étiquettes = cardinalités (côté entité).

```mermaid
flowchart LR
    %% ---------- Entités ----------
    UTILISATEUR[UTILISATEUR]
    COMPTE_OAUTH[COMPTE_OAUTH]
    MOTO[MOTO]
    BADGE[BADGE]
    SORTIE[SORTIE]
    CATEGORIE[CATEGORIE]
    SUJET[SUJET]
    MESSAGE[MESSAGE]
    SIGNALEMENT[SIGNALEMENT]

    %% ---------- Profil ----------
    LIER([LIER])
    UTILISATEUR ---|0,n| LIER ---|1,1| COMPTE_OAUTH
    POSSEDER([POSSEDER])
    UTILISATEUR ---|0,n| POSSEDER ---|1,1| MOTO
    OBTENIR([OBTENIR<br/>date_obtention])
    UTILISATEUR ---|0,n| OBTENIR ---|0,n| BADGE

    %% ---------- Sorties ----------
    PROPOSER([PROPOSER])
    UTILISATEUR ---|0,n| PROPOSER ---|1,1| SORTIE
    VALIDER([VALIDER])
    UTILISATEUR ---|0,n| VALIDER ---|0,1| SORTIE
    PARTICIPER([PARTICIPER<br/>date_inscription, statut])
    UTILISATEUR ---|0,n| PARTICIPER ---|0,n| SORTIE

    %% ---------- Forum ----------
    CREER_SUJET([CREER_SUJET])
    UTILISATEUR ---|0,n| CREER_SUJET ---|1,1| SUJET
    APPARTENIR([APPARTENIR])
    CATEGORIE ---|0,n| APPARTENIR ---|1,1| SUJET
    CONTENIR([CONTENIR])
    SUJET ---|0,n| CONTENIR ---|1,1| MESSAGE
    REDIGER([REDIGER])
    UTILISATEUR ---|0,n| REDIGER ---|1,1| MESSAGE
    VOTER_UTILE([VOTER_UTILE<br/>date_vote])
    UTILISATEUR ---|0,n| VOTER_UTILE ---|0,n| MESSAGE

    %% ---------- Modération ----------
    SIGNALER([SIGNALER])
    UTILISATEUR ---|0,n| SIGNALER ---|1,1| SIGNALEMENT
    TRAITER([TRAITER])
    UTILISATEUR ---|0,n| TRAITER ---|0,1| SIGNALEMENT
    CIBLER_MEMBRE([CIBLER_MEMBRE])
    UTILISATEUR ---|0,n| CIBLER_MEMBRE ---|0,1| SIGNALEMENT
    CIBLER_SORTIE([CIBLER_SORTIE])
    SORTIE ---|0,n| CIBLER_SORTIE ---|0,1| SIGNALEMENT
    CIBLER_SUJET([CIBLER_SUJET])
    SUJET ---|0,n| CIBLER_SUJET ---|0,1| SIGNALEMENT
    CIBLER_MESSAGE([CIBLER_MESSAGE])
    MESSAGE ---|0,n| CIBLER_MESSAGE ---|0,1| SIGNALEMENT

    %% ---------- Style ----------
    classDef entite fill:#fff3a3,stroke:#8a6d00,color:#000
    classDef asso fill:#22d3ee,stroke:#0e7490,color:#000
    class UTILISATEUR,COMPTE_OAUTH,MOTO,BADGE,SORTIE,CATEGORIE,SUJET,MESSAGE,SIGNALEMENT entite
    class LIER,POSSEDER,OBTENIR,PROPOSER,VALIDER,PARTICIPER,CREER_SUJET,APPARTENIR,CONTENIR,REDIGER,VOTER_UTILE,SIGNALER,TRAITER,CIBLER_MEMBRE,CIBLER_SORTIE,CIBLER_SUJET,CIBLER_MESSAGE asso
```

---

## 3. Entités

Identifiant en **gras**. Les valeurs entre crochets sont les valeurs autorisées.

### UTILISATEUR
Membre de la communauté (ou administrateur).

| Attribut | Type | Obligatoire | Description |
|---|---|:-:|---|
| **id_utilisateur** | Entier auto | ✔ | Identifiant |
| pseudo | Texte (50) | ✔ | Unique |
| email | Texte (150) | ✔ | Unique |
| mot_de_passe_hash | Texte (255) | | Vide si inscription uniquement via OAuth |
| role | Liste | ✔ | [membre, admin] — défaut : membre |
| statut_compte | Liste | ✔ | [actif, suspendu, banni, supprime] — défaut : actif |
| niveau_permis | Liste | | [en_formation, B_125, A1, A2, A] |
| bio | Texte long | | |
| avatar_url | Texte (255) | | |
| date_acceptation_charte | Date-heure | ✔ | Preuve d'acceptation de la charte |
| date_inscription | Date-heure | ✔ | |

### COMPTE_OAUTH
Compte externe lié à un membre pour la connexion.

| Attribut | Type | Obligatoire | Description |
|---|---|:-:|---|
| **id_compte_oauth** | Entier auto | ✔ | Identifiant |
| fournisseur | Liste | ✔ | [google, facebook, discord] |
| id_fournisseur | Texte (191) | ✔ | Identifiant renvoyé par le fournisseur |
| date_liaison | Date-heure | ✔ | |

### MOTO
Moto du garage d'un membre.

| Attribut | Type | Obligatoire | Description |
|---|---|:-:|---|
| **id_moto** | Entier auto | ✔ | Identifiant |
| marque | Texte (50) | ✔ | |
| modele | Texte (80) | ✔ | |
| photo_url | Texte (255) | | |
| annee | Entier | ✔ | |
| cylindree | Entier | | En cm³ |
| kilometrage | Entier | | |
| modifications | Texte long | | |
| est_actuelle | Booléen | ✔ | Moto actuellement utilisée — défaut : faux |

### BADGE
Récompense attribuée aux membres.

| Attribut | Type | Obligatoire | Description |
|---|---|:-:|---|
| **id_badge** | Entier auto | ✔ | Identifiant |
| nom | Texte (80) | ✔ | Unique |
| description | Texte (255) | | |
| icone_url | Texte (255) | | |
| type_condition | Liste | ✔ | [manuel, nb_sorties, nb_messages, nb_meilleures_reponses, anciennete_jours] |
| seuil | Entier | | Valeur à atteindre ; vide si manuel |

### SORTIE
Balade ou rassemblement proposé par un membre.

| Attribut | Type | Obligatoire | Description |
|---|---|:-:|---|
| **id_sortie** | Entier auto | ✔ | Identifiant |
| titre | Texte (150) | ✔ | |
| description | Texte long | ✔ | |
| date_sortie | Date-heure | ✔ | Départ |
| date_fin | Date-heure | | Retour prévu |
| lieu_depart | Texte (150) | ✔ | |
| destination | Texte (150) | ✔ | |
| niveau_requis | Liste | ✔ | [tous, debutant, intermediaire, confirme] — défaut : tous |
| places_max | Entier | | Vide = illimité |
| statut_validation | Liste | ✔ | [en_attente, validee, refusee, annulee] — défaut : en_attente |
| motif_refus | Texte long | | Obligatoire si refusée |
| date_creation | Date-heure | ✔ | |
| date_validation | Date-heure | | |

### CATEGORIE
Rubrique du forum (Permis, Mécanique, Conseils…).

| Attribut | Type | Obligatoire | Description |
|---|---|:-:|---|
| **id_categorie** | Entier auto | ✔ | Identifiant |
| nom | Texte (80) | ✔ | Unique |
| description | Texte long | | |
| slug | Texte (100) | ✔ | Unique, utilisé dans l'URL |
| ordre_affichage | Entier | ✔ | Défaut : 0 |

### SUJET
Discussion ouverte dans une catégorie.

| Attribut | Type | Obligatoire | Description |
|---|---|:-:|---|
| **id_sujet** | Entier auto | ✔ | Identifiant |
| titre | Texte (150) | ✔ | |
| contenu | Texte long | ✔ | Message d'ouverture |
| statut | Liste | ✔ | [ouvert, ferme, masque] — défaut : ouvert |
| epingle | Booléen | ✔ | Défaut : faux |
| vues | Entier | ✔ | Défaut : 0 |
| date_creation | Date-heure | ✔ | |
| date_modification | Date-heure | | |
| date_dernier_message | Date-heure | ✔ | Pour trier le forum |

### MESSAGE
Réponse publiée dans un sujet.

| Attribut | Type | Obligatoire | Description |
|---|---|:-:|---|
| **id_message** | Entier auto | ✔ | Identifiant |
| contenu | Texte long | ✔ | |
| est_meilleure_reponse | Booléen | ✔ | Défaut : faux |
| statut | Liste | ✔ | [visible, masque] — défaut : visible |
| date_creation | Date-heure | ✔ | |
| date_modification | Date-heure | | |

### SIGNALEMENT
Signalement d'un contenu ou d'un membre, traité par un administrateur.

| Attribut | Type | Obligatoire | Description |
|---|---|:-:|---|
| **id_signalement** | Entier auto | ✔ | Identifiant |
| type_cible | Liste | ✔ | [message, sujet, sortie, membre] |
| motif | Liste | ✔ | [spam, insulte, hors_sujet, dangereux, autre] |
| commentaire | Texte long | | Précision de l'auteur |
| statut | Liste | ✔ | [en_attente, traite, rejete] — défaut : en_attente |
| commentaire_admin | Texte long | | |
| date_signalement | Date-heure | ✔ | |
| date_traitement | Date-heure | | Obligatoire si traité ou rejeté |

---

## 4. Associations

Lecture : « Un(e) **A** … *card. A* … **B** » et inversement.

### Profil

| Association | Entité A | Card. A | Entité B | Card. B | Attributs | Lecture |
|---|---|:-:|---|:-:|---|---|
| LIER | UTILISATEUR | 0,n | COMPTE_OAUTH | 1,1 | — | Un membre peut lier plusieurs comptes OAuth ; un compte OAuth appartient à un seul membre |
| POSSEDER | UTILISATEUR | 0,n | MOTO | 1,1 | — | Un membre possède 0 à n motos ; une moto appartient à un seul membre |
| OBTENIR | UTILISATEUR | 0,n | BADGE | 0,n | date_obtention | Un membre obtient 0 à n badges ; un badge est obtenu par 0 à n membres |

### Sorties

| Association | Entité A | Card. A | Entité B | Card. B | Attributs | Lecture |
|---|---|:-:|---|:-:|---|---|
| PROPOSER | UTILISATEUR | 0,n | SORTIE | 1,1 | — | Une sortie est proposée par un seul membre (organisateur) |
| VALIDER | UTILISATEUR | 0,n | SORTIE | 0,1 | — | Une sortie est validée par au plus un admin |
| PARTICIPER | UTILISATEUR | 0,n | SORTIE | 0,n | date_inscription, statut [inscrit, liste_attente, desiste] | Un membre participe à 0 à n sorties ; une sortie a 0 à n participants |

### Forum

| Association | Entité A | Card. A | Entité B | Card. B | Attributs | Lecture |
|---|---|:-:|---|:-:|---|---|
| CREER_SUJET | UTILISATEUR | 0,n | SUJET | 1,1 | — | Un sujet est créé par un seul membre |
| APPARTENIR | CATEGORIE | 0,n | SUJET | 1,1 | — | Un sujet appartient à une seule catégorie |
| CONTENIR | SUJET | 0,n | MESSAGE | 1,1 | — | Un message appartient à un seul sujet |
| REDIGER | UTILISATEUR | 0,n | MESSAGE | 1,1 | — | Un message est rédigé par un seul membre |
| VOTER_UTILE | UTILISATEUR | 0,n | MESSAGE | 0,n | date_vote | Un membre vote pour 0 à n messages ; un message reçoit 0 à n votes |

### Modération

| Association | Entité A | Card. A | Entité B | Card. B | Attributs | Lecture |
|---|---|:-:|---|:-:|---|---|
| SIGNALER | UTILISATEUR (auteur) | 0,n | SIGNALEMENT | 1,1 | — | Un signalement est émis par un seul membre |
| TRAITER | UTILISATEUR (admin) | 0,n | SIGNALEMENT | 0,1 | — | Un signalement est traité par au plus un admin |
| CIBLER_MEMBRE | UTILISATEUR (signalé) | 0,n | SIGNALEMENT | 0,1 | — | Un signalement peut viser un membre |
| CIBLER_SORTIE | SORTIE | 0,n | SIGNALEMENT | 0,1 | — | Un signalement peut viser une sortie |
| CIBLER_SUJET | SUJET | 0,n | SIGNALEMENT | 0,1 | — | Un signalement peut viser un sujet |
| CIBLER_MESSAGE | MESSAGE | 0,n | SIGNALEMENT | 0,1 | — | Un signalement peut viser un message |

---

## 5. Règles de gestion

### Garanties par la base de données
- **RG1** — Le pseudo et l'email d'un membre sont uniques.
- **RG2** — Un compte d'un fournisseur OAuth (fournisseur + id_fournisseur) n'est lié qu'à un seul membre, et un membre n'a qu'un compte par fournisseur.
- **RG3** — Un membre ne vote qu'une fois par message et n'obtient qu'une fois chaque badge (clés primaires composées).
- **RG4** — Une sortie refusée a obligatoirement un motif de refus ; sa date de fin est postérieure à sa date de départ.
- **RG5** — Un badge manuel n'a pas de seuil ; un badge automatique en a un.
- **RG6** — Un signalement traité ou rejeté a obligatoirement une date de traitement.

### Gérées par l'application
- **RG7** — Un membre n'a qu'une seule moto actuelle (`est_actuelle`).
- **RG8** — Un sujet n'a qu'une seule meilleure réponse, choisie par l'auteur du sujet ou un admin.
- **RG9** — Un membre ne vote pas pour son propre message.
- **RG10** — Une sortie n'est visible publiquement que si elle est validée ; seul un admin peut la valider ou la refuser.
- **RG11** — L'organisateur est inscrit automatiquement à sa sortie ; au-delà de `places_max`, les inscriptions passent en liste d'attente.
- **RG12** — Un signalement vise exactement une cible, cohérente avec `type_cible`. Si la cible est supprimée, le lien est perdu mais `type_cible` reste.
- **RG13** — La suppression d'un compte est une anonymisation (`statut_compte = supprime`) ; ses contenus publics sont conservés.
- **RG14** — La modération masque les sujets et messages au lieu de les supprimer.
- **RG15** — Un membre suspendu ou banni ne peut plus agir, même avec un jeton JWT encore valide.

---

## 6. Passage au MLD

Règles appliquées :
- **Association 1,1 — 0,n** (ou 0,1 — 0,n) : la clé de l'entité côté 0,n migre comme clé étrangère dans l'entité côté 1,1 (obligatoire) ou 0,1 (facultative).
- **Association 0,n — 0,n** : devient une table dont la clé primaire est composée des deux clés étrangères.

MLD obtenu (clé primaire en **gras**, clé étrangère précédée de `#`) :

- **UTILISATEUR** (**id_utilisateur**, pseudo, email, mot_de_passe_hash, role, statut_compte, niveau_permis, bio, avatar_url, date_acceptation_charte, date_inscription)
- **COMPTE_OAUTH** (**id_compte_oauth**, fournisseur, id_fournisseur, date_liaison, #id_utilisateur)
- **MOTO** (**id_moto**, marque, modele, photo_url, annee, cylindree, kilometrage, modifications, est_actuelle, #id_utilisateur)
- **BADGE** (**id_badge**, nom, description, icone_url, type_condition, seuil)
- **OBTENIR** (**#id_utilisateur, #id_badge**, date_obtention)
- **SORTIE** (**id_sortie**, titre, description, date_sortie, date_fin, lieu_depart, destination, niveau_requis, places_max, statut_validation, motif_refus, date_creation, date_validation, #id_organisateur, #id_validateur)
- **PARTICIPER** (**#id_utilisateur, #id_sortie**, date_inscription, statut)
- **CATEGORIE** (**id_categorie**, nom, description, slug, ordre_affichage)
- **SUJET** (**id_sujet**, titre, contenu, statut, epingle, vues, date_creation, date_modification, date_dernier_message, #id_categorie, #id_utilisateur)
- **MESSAGE** (**id_message**, contenu, est_meilleure_reponse, statut, date_creation, date_modification, #id_sujet, #id_utilisateur)
- **VOTER_UTILE** (**#id_utilisateur, #id_message**, date_vote)
- **SIGNALEMENT** (**id_signalement**, type_cible, motif, commentaire, statut, commentaire_admin, date_signalement, date_traitement, #id_auteur, #id_traiteur, #id_message, #id_sujet, #id_sortie, #id_utilisateur_signale)

Script de création : [`schema.sql`](../../server/database/schema.sql) (MySQL 8.0.16+).
