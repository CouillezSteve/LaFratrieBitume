# La Fratrie du Bitume

Plateforme communautaire pour motards : un forum d'entraide (permis, mécanique, conseils), un garage pour présenter ses motos et des sorties à organiser entre membres.

L'idée de départ : les forums moto existants sont vieillissants et difficiles à lire. Ici, la meilleure réponse est mise en avant en haut de chaque sujet, et les catégories restent simples.

Projet réalisé dans le cadre de ma formation de développeur web.

## Fonctionnalités prévues (V1)

- Forum par catégories, avec meilleure réponse et votes « utile »
- Inscription classique ou via Google, Facebook et Discord
- Profil membre : garage, niveau de permis, badges, publications
- Sorties proposées par les membres, publiées après validation d'un admin
- Panel admin : membres, modération, validation des sorties, signalements

Reporté en V2 : abonnement VIP, messagerie privée, synchronisation Discord.

## Stack

- Front : React (Vite), TailwindCSS
- Back : Node.js, Express 5, MySQL (mysql2)
- Authentification : JWT, bcrypt
- Conception : Looping (MCD), Figma (maquettes)

## Documentation

- [Cahier des charges](docs/cahier-des-charges.md)
- [MCD et règles de gestion](docs/conception/MCD.md), schéma Looping dans `docs/conception/`
- [Script SQL](server/database/schema.sql)
- [Journal de bord](docs/journal.md)

## Lancer le projet en local

Prérequis : Node.js et MySQL 8.

```bash
git clone https://github.com/CouillezSteve/LaFratrieBitume.git
cd LaFratrieBitume
```

### Base de données

Depuis `server/database` :

```bash
mysql -u root -p --default-character-set=utf8mb4 < schema.sql
mysql -u root -p --default-character-set=utf8mb4 < seed.sql
```

Attention, `schema.sql` supprime la base `fratrie_du_bitume` si elle existe déjà.

`seed.sql` ajoute les catégories, les badges et quelques données de test. Tous les comptes de test ont le mot de passe `Fratrie2026!` :

| Pseudo | Email | Rôle |
|---|---|---|
| admin_fratrie | admin@fratrie.test | admin |
| julie_mt07 | julie@fratrie.test | membre |
| le_mecano | mecano@fratrie.test | membre |
| tom_a2 | tom@fratrie.test | membre |
| rider_discord | rider@fratrie.test | membre, connexion Discord uniquement |

### API

```bash
cd server
npm install
cp .env.example .env
npm run dev
```

Renseigner `DB_PASSWORD` et `JWT_SECRET` dans `.env` avant de lancer. L'API tourne sur `http://localhost:5000`, et `GET /api/health` permet de vérifier la connexion à la base.

### Front

Pas encore commencé.

## Arborescence

```text
LaFratrieBitume/
├── docs/
│   ├── cahier-des-charges.md
│   ├── journal.md
│   └── conception/
├── server/
│   ├── config/
│   ├── controllers/
│   ├── database/
│   ├── middlewares/
│   ├── routes/
│   └── server.js
└── README.md
```

## Avancement

- [x] Cahier des charges
- [x] MCD, MLD et script SQL
- [x] Socle de l'API
- [x] Inscription et connexion (JWT)
- [ ] Middleware d'authentification
- [ ] Forum
- [ ] Profil et garage
- [ ] Sorties
- [ ] Panel admin
- [ ] Front React
