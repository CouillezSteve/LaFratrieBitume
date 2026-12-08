# 🏍️ La Fratrie du Bitume

**La Fratrie du Bitume** est une plateforme communautaire moderne et structurée dédiée aux motards. Elle a pour objectif de remplacer les anciens forums peu lisibles et de faciliter l'entraide autour du permis, de la mécanique, des conseils et des sorties moto.

## 🎯 Objectifs de la Version 1 (MVP)

- **Accès rapide et clair :** trouver des informations fiables sans se perdre dès la première visite.
- **Entraide structurée :** mise en avant de la meilleure réponse ou solution validée en haut des sujets.
- **Profil et garage motard :** fiche membre avec motos possédées, niveau ou permis et badges.
- **Sorties et rassemblements :** proposition de balades par les membres, avec validation obligatoire par un administrateur avant publication.
- **Lien avec Discord :** accès direct au serveur communautaire.

## 📚 Documentation

| Document | Contenu |
|---|---|
| [Cahier des charges](docs/cahier-des-charges.md) | Contexte, cibles, principes directeurs, charte graphique |
| [MCD](docs/conception/MCD.md) | Modèle conceptuel de données, règles de gestion, MLD |
| [`LaFratrieDuBitume_MCD.loo`](docs/conception/LaFratrieDuBitume_MCD.loo) | Schéma MCD à ouvrir avec Looping |
| [`schema.sql`](server/database/schema.sql) | Script de création de la base MySQL |

## 🛠️ Stack technique

### Front-end
- React.js avec Vite
- TailwindCSS
- Authentification JWT via le header HTTP `Authorization: Bearer`

### Back-end
- Node.js (ES Modules) avec Express
- MySQL avec `mysql2/promise`
- Authentification JWT (Bearer)
- Hachage des mots de passe avec bcrypt
- Gestion des variables d'environnement avec dotenv
- nodemon en développement

### Design et maquettes
- Maquettes UI/UX réalisées sur Figma
- Ambiance sombre et crème avec accents orange

## 📋 Périmètre fonctionnel

### Inclus en V1

**Pages publiques**
- Accueil
- Forum
- Lecture de sujet
- Création de sujet
- À propos
- Contact
- Charte de la communauté
- Mentions légales

**Authentification**
- Inscription avec moto actuelle et niveau ou permis
- Connexion classique
- Authentification OAuth : Google, Facebook et Discord

**Profil membre**
- Aperçu du profil
- Garage
- Publications
- Sorties
- Badges
- Édition du profil
- Gestion des motos

**Sorties**
- Création de sorties par les membres
- Statut en attente de validation par un administrateur

**Panel administrateur**
- Gestion des membres
- Modération des sujets et messages
- Validation des sorties
- Traitement des signalements

### Reporté en V2

- Club V.I.P. (abonnement mensuel et paiement)
- Messagerie privée directe entre membres
- Synchronisation avancée avec Discord

## 🚀 Installation en local

### Prérequis

- Node.js
- npm
- MySQL

### 1. Cloner le projet

```bash
git clone <URL_DU_DEPOT>
cd la-fratrie-du-bitume
```

### 2. Création de la base de données

Depuis `server/database` (le mot de passe root MySQL est demandé) :

```bash
mysql -u root -p --default-character-set=utf8mb4 < schema.sql
```

> ⚠️ Le script commence par `DROP DATABASE IF EXISTS fratrie_du_bitume` : une base existante de ce nom est effacée.

Pour charger les données de départ (catégories, badges) et les données de test :

```bash
mysql -u root -p --default-character-set=utf8mb4 < seed.sql
```

Comptes de test (mot de passe commun : `Fratrie2026!`) :

| Pseudo | Email | Rôle |
|---|---|---|
| admin_fratrie | admin@fratrie.test | admin |
| julie_mt07 | julie@fratrie.test | membre |
| le_mecano | mecano@fratrie.test | membre |
| tom_a2 | tom@fratrie.test | membre |
| rider_discord | rider@fratrie.test | membre (connexion Discord uniquement) |

### 3. Installation du back-end

Depuis la racine du projet :

```bash
cd server
npm install
```

Créer un fichier `server/.env` :

```env
PORT=5000
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=votre_mot_de_passe
DB_NAME=fratrie_du_bitume
JWT_SECRET=votre_cle_secrete_jwt
JWT_EXPIRES_IN=7d
```

Lancer le serveur en développement :

```bash
npm run dev
```

### 4. Installation du front-end

Dans un second terminal :

```bash
cd client
npm install
```

Créer un fichier `client/.env` :

```env
VITE_API_URL=http://localhost:5000/api
```

Lancer l'application :

```bash
npm run dev
```

## 💻 Extraits techniques de référence

### Connexion MySQL (mysql2/promise - ES Modules)

```javascript
import mysql from "mysql2/promise";
import "dotenv/config";

export const pool = mysql.createPool({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  waitForConnections: true,
  connectionLimit: 10
});
```

### Middleware d'authentification (Bearer JWT)

```javascript
import jwt from "jsonwebtoken";

export function verifyToken(req, res, next) {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return res.status(401).json({
      message: "Token manquant ou invalide"
    });
  }

  const token = authHeader.split(" ")[1];

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = decoded;
    next();
  } catch (error) {
    return res.status(403).json({
      message: "Token expiré ou invalide"
    });
  }
}
```

### Appel authentifié côté React

```javascript
export async function apiRequest(endpoint, token, options = {}) {
  const response = await fetch(
    `${import.meta.env.VITE_API_URL}${endpoint}`,
    {
      ...options,
      headers: {
        "Content-Type": "application/json",
        ...(token ? { Authorization: `Bearer ${token}` } : {}),
        ...(options.headers || {})
      }
    }
  );

  if (!response.ok) {
    throw new Error("Erreur lors de la requête API");
  }

  return response.json();
}
```

## 📁 Architecture du projet

```text
la-fratrie-du-bitume/
│
├── client/
│   ├── src/
│   │   ├── components/
│   │   ├── context/
│   │   ├── pages/
│   │   ├── services/
│   │   └── App.jsx
│   └── package.json
│
├── server/
│   ├── config/
│   ├── controllers/
│   ├── middlewares/
│   ├── routes/
│   ├── database/
│   │   ├── schema.sql
│   │   └── seed.sql
│   ├── server.js
│   └── package.json
│
├── docs/
│   ├── cahier-des-charges.md
│   └── conception/
│       ├── MCD.md
│       └── LaFratrieDuBitume_MCD.loo
│
├── .gitignore
└── README.md
```

## 🔐 Sécurité

- Les mots de passe sont hachés avec bcrypt.
- Les routes protégées utilisent une authentification JWT via Bearer Token.
- Les secrets et identifiants sont stockés dans les fichiers d'environnement.
- Les fichiers `.env` ne doivent jamais être publiés sur Git.

## 🏍️ Licence

Projet réalisé pour la communauté **La Fratrie du Bitume**.

Tous droits réservés.