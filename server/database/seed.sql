USE fratrie_du_bitume;

SET @mdp = '$2b$10$mFVjRgEdltaKD4Clytl2jOmYWGLTrbr3EOSukEZ8Qf/.Yej4n7FEy';

INSERT INTO categorie (id_categorie, nom, description, slug, ordre_affichage) VALUES
  (1, 'Permis', 'Formations A1, A2, A, passerelle et examens', 'permis', 1),
  (2, 'Mécanique', 'Entretien, pannes et tutoriels', 'mecanique', 2),
  (3, 'Conseils', 'Choisir sa moto, conduite, sécurité', 'conseils', 3),
  (4, 'Équipement', 'Casques, blousons, gants, bottes et accessoires', 'equipement', 4),
  (5, 'Discussions', 'Présentations et discussions libres', 'discussions', 5);

INSERT INTO badge (id_badge, nom, description, icone_url, type_condition, seuil) VALUES
  (1, 'Fondateur', 'Membre fondateur de la Fratrie', '/badges/fondateur.svg', 'manuel', NULL),
  (2, 'Premier pas', 'A publié son premier message', '/badges/premier-pas.svg', 'nb_messages', 1),
  (3, 'Baroudeur', 'A participé à 10 sorties', '/badges/baroudeur.svg', 'nb_sorties', 10),
  (4, 'Mécano', 'A donné 5 meilleures réponses', '/badges/mecano.svg', 'nb_meilleures_reponses', 5),
  (5, 'Ancien', 'Membre depuis un an', '/badges/ancien.svg', 'anciennete_jours', 365);

INSERT INTO utilisateur (id_utilisateur, pseudo, email, mot_de_passe_hash, role, statut_compte, niveau_permis, bio, avatar_url, date_acceptation_charte, date_inscription) VALUES
  (1, 'admin_fratrie', 'admin@fratrie.test', @mdp, 'admin', 'actif', 'A', 'Administrateur de la Fratrie du Bitume.', NULL, '2026-09-01 10:00:00', '2026-09-01 10:00:00'),
  (2, 'julie_mt07', 'julie@fratrie.test', @mdp, 'membre', 'actif', 'A', 'Motarde depuis 8 ans, fan de balades en montagne.', NULL, '2026-09-15 18:30:00', '2026-09-15 18:30:00'),
  (3, 'le_mecano', 'mecano@fratrie.test', @mdp, 'membre', 'actif', 'A', 'Je bricole mes motos moi-même depuis 20 ans.', NULL, '2026-10-02 21:10:00', '2026-10-02 21:10:00'),
  (4, 'tom_a2', 'tom@fratrie.test', @mdp, 'membre', 'actif', 'A2', 'Permis A2 en poche, je prépare la passerelle.', NULL, '2026-10-20 14:00:00', '2026-10-20 14:00:00'),
  (5, 'rider_discord', 'rider@fratrie.test', NULL, 'membre', 'actif', 'en_formation', NULL, NULL, '2026-11-05 20:45:00', '2026-11-05 20:45:00');

INSERT INTO compte_oauth (fournisseur, id_fournisseur, date_liaison, id_utilisateur) VALUES
  ('discord', '845123697412589630', '2026-11-05 20:45:00', 5),
  ('google', '108245796311204587113', '2026-10-01 09:00:00', 2);

INSERT INTO moto (id_moto, marque, modele, photo_url, annee, cylindree, kilometrage, modifications, est_actuelle, id_utilisateur) VALUES
  (1, 'Yamaha', 'MT-07', NULL, 2021, 689, 24500, 'Échappement Akrapovič, rétros bar-end', TRUE, 2),
  (2, 'Honda', 'CB500F', NULL, 2016, 471, 41200, NULL, FALSE, 2),
  (3, 'Honda', 'XL600V Transalp', NULL, 1997, 583, 87300, 'Bulle haute, valises latérales', TRUE, 3),
  (4, 'Kawasaki', 'Z650', NULL, 2022, 649, 9800, 'Bridée 35 kW', TRUE, 4),
  (5, 'BMW', 'R 1250 GS', NULL, 2020, 1254, 52000, NULL, TRUE, 1);

INSERT INTO obtenir (id_utilisateur, id_badge, date_obtention) VALUES
  (1, 1, '2026-09-01 10:00:00'),
  (2, 2, '2026-10-21 19:12:00'),
  (3, 2, '2026-10-22 08:40:00'),
  (4, 2, '2026-10-21 18:05:00');

INSERT INTO sujet (id_sujet, titre, contenu, statut, epingle, vues, date_creation, date_modification, date_dernier_message, id_categorie, id_utilisateur) VALUES
  (1, 'Bienvenue sur la Fratrie : lisez la charte', 'Avant de poster, prenez deux minutes pour lire la charte de la communauté. Respect, entraide et pas de pub.', 'ferme', TRUE, 312, '2026-09-01 10:30:00', NULL, '2026-09-01 10:30:00', 5, 1),
  (2, 'Passerelle A2 vers A : comment ça se passe ?', 'J''ai mon A2 depuis deux ans. Quelqu''un a fait la formation passerelle récemment ? Durée, prix, contenu ?', 'ouvert', FALSE, 87, '2026-10-21 18:05:00', NULL, '2026-10-22 08:40:00', 1, 4),
  (3, 'Transalp 600 : ralenti instable à chaud', 'Ma Transalp de 97 cale au ralenti une fois chaude. Bougies neuves, filtre à air propre. Des idées ?', 'ouvert', FALSE, 45, '2026-11-12 20:15:00', NULL, '2026-11-14 09:30:00', 2, 3),
  (4, 'Quel casque modulable pour moins de 400 € ?', 'Je cherche un modulable homologué P/J, plutôt silencieux. Vos retours ?', 'ouvert', FALSE, 23, '2026-11-28 12:00:00', NULL, '2026-11-28 12:00:00', 4, 2);

INSERT INTO message (id_message, contenu, est_meilleure_reponse, statut, date_creation, date_modification, id_sujet, id_utilisateur) VALUES
  (1, 'Je l''ai faite l''an dernier : 7 h de formation sur une journée, environ 300 €. Pas d''examen, juste la validation du moniteur. Il faut 2 ans d''A2.', TRUE, 'visible', '2026-10-21 19:12:00', NULL, 2, 2),
  (2, 'Pareil, et pense à demander le nouveau titre en ligne sur l''ANTS juste après.', FALSE, 'visible', '2026-10-22 08:40:00', NULL, 2, 3),
  (3, 'Vérifie le réglage des carbus et la vis de richesse, c''est un grand classique sur les Transalp.', FALSE, 'visible', '2026-11-13 18:20:00', NULL, 3, 2),
  (4, 'Vends pièces moto pas cher, contactez-moi en privé !!!', FALSE, 'masque', '2026-11-14 09:30:00', NULL, 3, 5);

INSERT INTO voter_utile (id_utilisateur, id_message, date_vote) VALUES
  (4, 1, '2026-10-21 20:00:00'),
  (3, 1, '2026-10-22 08:35:00'),
  (3, 3, '2026-11-13 19:00:00');

INSERT INTO sortie (id_sortie, titre, description, date_sortie, date_fin, lieu_depart, destination, niveau_requis, places_max, statut_validation, motif_refus, date_creation, date_validation, id_organisateur, id_validateur) VALUES
  (1, 'Balade des lacs d''Annecy', 'Tour du lac puis col de la Forclaz. Pause déjeuner à Talloires.', '2027-05-15 09:00:00', '2027-05-15 18:00:00', 'Lyon, parking Gerland', 'Annecy', 'tous', 12, 'validee', NULL, '2026-11-20 17:00:00', '2026-11-21 09:15:00', 2, 1),
  (2, 'Route des Grandes Alpes', 'Trois jours de cols : Iseran, Galibier, Izoard.', '2027-07-08 08:00:00', '2027-07-10 19:00:00', 'Thonon-les-Bains', 'Menton', 'confirme', 8, 'en_attente', NULL, '2026-12-01 21:30:00', NULL, 3, NULL),
  (3, 'Run nocturne sur le périph', 'Départ minuit, on roule vite.', '2027-01-10 00:00:00', NULL, 'Paris, porte Maillot', 'Paris', 'confirme', NULL, 'refusee', 'Sortie contraire à la charte : la sécurité passe avant tout.', '2026-12-02 23:10:00', '2026-12-03 08:00:00', 5, 1);

INSERT INTO participer (id_utilisateur, id_sortie, date_inscription, statut) VALUES
  (2, 1, '2026-11-20 17:00:00', 'inscrit'),
  (3, 1, '2026-11-22 10:30:00', 'inscrit'),
  (4, 1, '2026-11-23 19:45:00', 'inscrit'),
  (3, 2, '2026-12-01 21:30:00', 'inscrit');

INSERT INTO signalement (type_cible, motif, commentaire, statut, commentaire_admin, date_signalement, date_traitement, id_auteur, id_traiteur, id_message, id_sujet, id_sortie, id_utilisateur_signale) VALUES
  ('message', 'spam', 'Pub pour de la vente de pièces.', 'traite', 'Message masqué.', '2026-11-14 10:00:00', '2026-11-14 12:30:00', 3, 1, 4, NULL, NULL, NULL),
  ('membre', 'spam', 'Ce compte poste des annonces dans plusieurs sujets.', 'en_attente', NULL, '2026-11-14 10:05:00', NULL, 2, NULL, NULL, NULL, NULL, 5);
