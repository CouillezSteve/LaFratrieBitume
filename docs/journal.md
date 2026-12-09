# Journal de bord

Suivi de l'avancement du projet, du plus ancien au plus récent.

## Décembre 2026

**01/12/2026** - Rédaction du cahier des charges : contexte, cibles, principes directeurs et charte graphique. Première version du README avec la stack et le périmètre fonctionnel.

**08/12/2026** - Conception de la base de données :
- MCD sous Looping, corrigé puis réorganisé par domaines (profil, sorties, forum, modération)
- Ajout de la connexion OAuth (Google, Facebook, Discord), de la validation des sorties et du traitement des signalements par un admin
- Script SQL MySQL (12 tables) et jeu de données de test
- Rangement du dossier, création du dépôt Git et publication sur GitHub
- Démarrage du back-end Express : installation des dépendances, connexion MySQL avec un pool, route `GET /api/health`

Problème rencontré : « Access denied » au démarrage, l'API se connectait au MySQL de XAMPP (port 3306) au lieu de MySQL 8 (port 3307).

**09/12/2026** - Authentification :
- Inscription (`POST /api/auth/register`) : validation des données, vérification des doublons, mot de passe haché avec bcrypt, requêtes préparées
- Connexion (`POST /api/auth/login`) par pseudo ou email, génération d'un JWT valable 7 jours contenant l'id, le pseudo et le rôle
- Refus des comptes suspendus ou bannis, et des comptes sans mot de passe (connexion Discord uniquement)
- Collection Postman pour tester les routes, journal de bord

Problèmes rencontrés :
- Le serveur plantait au démarrage (`argument handler must be a function`) : la route `/login` pointait vers une fonction pas encore écrite
- `bcrypt.compare` levait une erreur quand le mot de passe était absent ou que le compte n'en avait pas : ajout de vérifications avant la comparaison

## À venir

- Middleware d'authentification (vérification du JWT)
- Forum : catégories, sujets, messages, votes
- Profil et garage
- Sorties
- Panel admin
- Front React
