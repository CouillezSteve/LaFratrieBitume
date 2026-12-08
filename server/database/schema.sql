DROP DATABASE IF EXISTS fratrie_du_bitume;
CREATE DATABASE fratrie_du_bitume
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE fratrie_du_bitume;

CREATE TABLE utilisateur (
  id_utilisateur          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  pseudo                  VARCHAR(50)  NOT NULL,
  email                   VARCHAR(150) NOT NULL,
  mot_de_passe_hash       VARCHAR(255) NULL,
  role                    ENUM('membre','admin') NOT NULL DEFAULT 'membre',
  statut_compte           ENUM('actif','suspendu','banni','supprime') NOT NULL DEFAULT 'actif',
  niveau_permis           ENUM('en_formation','B_125','A1','A2','A') NULL,
  bio                     TEXT NULL,
  avatar_url              VARCHAR(255) NULL,
  date_acceptation_charte DATETIME NOT NULL,
  date_inscription        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_utilisateur),
  UNIQUE KEY uq_utilisateur_pseudo (pseudo),
  UNIQUE KEY uq_utilisateur_email  (email)
) ENGINE=InnoDB;

CREATE TABLE compte_oauth (
  id_compte_oauth INT UNSIGNED NOT NULL AUTO_INCREMENT,
  fournisseur     ENUM('google','facebook','discord') NOT NULL,
  id_fournisseur  VARCHAR(191) NOT NULL,
  date_liaison    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  id_utilisateur  INT UNSIGNED NOT NULL,
  PRIMARY KEY (id_compte_oauth),
  UNIQUE KEY uq_oauth_fournisseur_id (fournisseur, id_fournisseur),
  UNIQUE KEY uq_oauth_utilisateur_fournisseur (id_utilisateur, fournisseur),
  CONSTRAINT fk_oauth_utilisateur FOREIGN KEY (id_utilisateur)
    REFERENCES utilisateur (id_utilisateur) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE moto (
  id_moto        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  marque         VARCHAR(50)  NOT NULL,
  modele         VARCHAR(80)  NOT NULL,
  photo_url      VARCHAR(255) NULL,
  annee          SMALLINT UNSIGNED NOT NULL,
  cylindree      SMALLINT UNSIGNED NULL,
  kilometrage    INT UNSIGNED NULL,
  modifications  TEXT NULL,
  est_actuelle   BOOLEAN NOT NULL DEFAULT FALSE,
  id_utilisateur INT UNSIGNED NOT NULL,
  PRIMARY KEY (id_moto),
  CONSTRAINT chk_moto_annee CHECK (annee BETWEEN 1885 AND 2100),
  CONSTRAINT fk_moto_utilisateur FOREIGN KEY (id_utilisateur)
    REFERENCES utilisateur (id_utilisateur) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE badge (
  id_badge       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nom            VARCHAR(80)  NOT NULL,
  description    VARCHAR(255) NULL,
  icone_url      VARCHAR(255) NULL,
  type_condition ENUM('manuel','nb_sorties','nb_messages','nb_meilleures_reponses','anciennete_jours')
                 NOT NULL DEFAULT 'manuel',
  seuil          INT UNSIGNED NULL,
  PRIMARY KEY (id_badge),
  UNIQUE KEY uq_badge_nom (nom),
  CONSTRAINT chk_badge_seuil CHECK (
    (type_condition = 'manuel' AND seuil IS NULL) OR
    (type_condition <> 'manuel' AND seuil IS NOT NULL)
  )
) ENGINE=InnoDB;

CREATE TABLE obtenir (
  id_utilisateur INT UNSIGNED NOT NULL,
  id_badge       INT UNSIGNED NOT NULL,
  date_obtention DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_utilisateur, id_badge),
  CONSTRAINT fk_obtenir_utilisateur FOREIGN KEY (id_utilisateur)
    REFERENCES utilisateur (id_utilisateur) ON DELETE CASCADE,
  CONSTRAINT fk_obtenir_badge FOREIGN KEY (id_badge)
    REFERENCES badge (id_badge) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE sortie (
  id_sortie         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  titre             VARCHAR(150) NOT NULL,
  description       TEXT NOT NULL,
  date_sortie       DATETIME NOT NULL,
  date_fin          DATETIME NULL,
  lieu_depart       VARCHAR(150) NOT NULL,
  destination       VARCHAR(150) NOT NULL,
  niveau_requis     ENUM('tous','debutant','intermediaire','confirme') NOT NULL DEFAULT 'tous',
  places_max        SMALLINT UNSIGNED NULL,
  statut_validation ENUM('en_attente','validee','refusee','annulee') NOT NULL DEFAULT 'en_attente',
  motif_refus       TEXT NULL,
  date_creation     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  date_validation   DATETIME NULL,
  id_organisateur   INT UNSIGNED NOT NULL,
  id_validateur     INT UNSIGNED NULL,
  PRIMARY KEY (id_sortie),
  KEY idx_sortie_statut_date (statut_validation, date_sortie),
  CONSTRAINT chk_sortie_dates  CHECK (date_fin IS NULL OR date_fin > date_sortie),
  CONSTRAINT chk_sortie_places CHECK (places_max IS NULL OR places_max > 0),
  CONSTRAINT chk_sortie_refus  CHECK (statut_validation <> 'refusee' OR motif_refus IS NOT NULL),
  CONSTRAINT fk_sortie_organisateur FOREIGN KEY (id_organisateur)
    REFERENCES utilisateur (id_utilisateur) ON DELETE RESTRICT,
  CONSTRAINT fk_sortie_validateur FOREIGN KEY (id_validateur)
    REFERENCES utilisateur (id_utilisateur) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE participer (
  id_utilisateur   INT UNSIGNED NOT NULL,
  id_sortie        INT UNSIGNED NOT NULL,
  date_inscription DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  statut           ENUM('inscrit','liste_attente','desiste') NOT NULL DEFAULT 'inscrit',
  PRIMARY KEY (id_utilisateur, id_sortie),
  KEY idx_participer_sortie_statut (id_sortie, statut),
  CONSTRAINT fk_participer_utilisateur FOREIGN KEY (id_utilisateur)
    REFERENCES utilisateur (id_utilisateur) ON DELETE CASCADE,
  CONSTRAINT fk_participer_sortie FOREIGN KEY (id_sortie)
    REFERENCES sortie (id_sortie) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE categorie (
  id_categorie    INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nom             VARCHAR(80)  NOT NULL,
  description     TEXT NULL,
  slug            VARCHAR(100) NOT NULL,
  ordre_affichage SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id_categorie),
  UNIQUE KEY uq_categorie_nom  (nom),
  UNIQUE KEY uq_categorie_slug (slug)
) ENGINE=InnoDB;

CREATE TABLE sujet (
  id_sujet             INT UNSIGNED NOT NULL AUTO_INCREMENT,
  titre                VARCHAR(150) NOT NULL,
  contenu              TEXT NOT NULL,
  statut               ENUM('ouvert','ferme','masque') NOT NULL DEFAULT 'ouvert',
  epingle              BOOLEAN NOT NULL DEFAULT FALSE,
  vues                 INT UNSIGNED NOT NULL DEFAULT 0,
  date_creation        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  date_modification    DATETIME NULL,
  date_dernier_message DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  id_categorie         INT UNSIGNED NOT NULL,
  id_utilisateur       INT UNSIGNED NOT NULL,
  PRIMARY KEY (id_sujet),
  KEY idx_sujet_liste (id_categorie, epingle, date_dernier_message),
  CONSTRAINT fk_sujet_categorie FOREIGN KEY (id_categorie)
    REFERENCES categorie (id_categorie) ON DELETE RESTRICT,
  CONSTRAINT fk_sujet_utilisateur FOREIGN KEY (id_utilisateur)
    REFERENCES utilisateur (id_utilisateur) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE message (
  id_message            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  contenu               TEXT NOT NULL,
  est_meilleure_reponse BOOLEAN NOT NULL DEFAULT FALSE,
  statut                ENUM('visible','masque') NOT NULL DEFAULT 'visible',
  date_creation         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  date_modification     DATETIME NULL,
  id_sujet              INT UNSIGNED NOT NULL,
  id_utilisateur        INT UNSIGNED NOT NULL,
  PRIMARY KEY (id_message),
  KEY idx_message_sujet_date (id_sujet, date_creation),
  CONSTRAINT fk_message_sujet FOREIGN KEY (id_sujet)
    REFERENCES sujet (id_sujet) ON DELETE CASCADE,
  CONSTRAINT fk_message_utilisateur FOREIGN KEY (id_utilisateur)
    REFERENCES utilisateur (id_utilisateur) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE voter_utile (
  id_utilisateur INT UNSIGNED NOT NULL,
  id_message     INT UNSIGNED NOT NULL,
  date_vote      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_utilisateur, id_message),
  CONSTRAINT fk_vote_utilisateur FOREIGN KEY (id_utilisateur)
    REFERENCES utilisateur (id_utilisateur) ON DELETE CASCADE,
  CONSTRAINT fk_vote_message FOREIGN KEY (id_message)
    REFERENCES message (id_message) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE signalement (
  id_signalement         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  type_cible             ENUM('message','sujet','sortie','membre') NOT NULL,
  motif                  ENUM('spam','insulte','hors_sujet','dangereux','autre') NOT NULL,
  commentaire            TEXT NULL,
  statut                 ENUM('en_attente','traite','rejete') NOT NULL DEFAULT 'en_attente',
  commentaire_admin      TEXT NULL,
  date_signalement       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  date_traitement        DATETIME NULL,
  id_auteur              INT UNSIGNED NOT NULL,
  id_traiteur            INT UNSIGNED NULL,
  id_message             INT UNSIGNED NULL,
  id_sujet               INT UNSIGNED NULL,
  id_sortie              INT UNSIGNED NULL,
  id_utilisateur_signale INT UNSIGNED NULL,
  PRIMARY KEY (id_signalement),
  KEY idx_signalement_statut (statut, date_signalement),
  CONSTRAINT chk_signalement_traitement CHECK (
    (statut = 'en_attente' AND date_traitement IS NULL) OR
    (statut <> 'en_attente' AND date_traitement IS NOT NULL)
  ),
  CONSTRAINT fk_signalement_auteur FOREIGN KEY (id_auteur)
    REFERENCES utilisateur (id_utilisateur) ON DELETE RESTRICT,
  CONSTRAINT fk_signalement_traiteur FOREIGN KEY (id_traiteur)
    REFERENCES utilisateur (id_utilisateur) ON DELETE SET NULL,
  CONSTRAINT fk_signalement_message FOREIGN KEY (id_message)
    REFERENCES message (id_message) ON DELETE SET NULL,
  CONSTRAINT fk_signalement_sujet FOREIGN KEY (id_sujet)
    REFERENCES sujet (id_sujet) ON DELETE SET NULL,
  CONSTRAINT fk_signalement_sortie FOREIGN KEY (id_sortie)
    REFERENCES sortie (id_sortie) ON DELETE SET NULL,
  CONSTRAINT fk_signalement_membre FOREIGN KEY (id_utilisateur_signale)
    REFERENCES utilisateur (id_utilisateur) ON DELETE SET NULL
) ENGINE=InnoDB;
