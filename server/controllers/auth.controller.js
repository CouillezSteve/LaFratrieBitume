import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import pool from '../config/db.js';

const NIVEAUX_PERMIS = ['en_formation', 'B_125', 'A1', 'A2', 'A'];

async function register(req, res) {
  const { pseudo, email, password, niveau_permis, charte_acceptee } = req.body;

  if (!pseudo || !email || !password) {
    return res.status(400).json({ error: 'Pseudo, email et mot de passe sont obligatoires' });
  }
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    return res.status(400).json({ error: 'Email invalide' });
  }
  if (password.length < 8) {
    return res.status(400).json({ error: 'Le mot de passe doit faire au moins 8 caractères' });
  }
  if (niveau_permis && !NIVEAUX_PERMIS.includes(niveau_permis)) {
    return res.status(400).json({ error: 'Niveau de permis invalide' });
  }
  if (charte_acceptee !== true) {
    return res.status(400).json({ error: 'Vous devez accepter la charte' });
  }

  const [existants] = await pool.query(
    'SELECT id_utilisateur FROM utilisateur WHERE pseudo = ? OR email = ?',
    [pseudo, email]
  );
  if (existants.length > 0) {
    return res.status(409).json({ error: 'Pseudo ou email déjà utilisé' });
  }

  const hash = await bcrypt.hash(password, 10);

  const [result] = await pool.query(
    `INSERT INTO utilisateur (pseudo, email, mot_de_passe_hash, niveau_permis, date_acceptation_charte)
     VALUES (?, ?, ?, ?, NOW())`,
    [pseudo, email, hash, niveau_permis ?? null]
  );

  res.status(201).json({ id: result.insertId, pseudo });
}

async function login(req, res) {
  const { login, password } = req.body;

  if (!login || !password) {
    return res.status(400).json({ error: 'Identifiant et mot de passe sont obligatoires' });
  }

  const [rows] = await pool.query(
    `SELECT id_utilisateur, pseudo, role, statut_compte, mot_de_passe_hash
     FROM utilisateur
     WHERE pseudo = ? OR email = ?`,
    [login, login]
  );
  const user = rows[0];

  if (!user || !user.mot_de_passe_hash) {
    return res.status(401).json({ error: 'Identifiants invalides' });
  }

  const isMatch = await bcrypt.compare(password, user.mot_de_passe_hash);
  if (!isMatch) {
    return res.status(401).json({ error: 'Identifiants invalides' });
  }

  if (user.statut_compte !== 'actif') {
    return res.status(403).json({ error: 'Compte suspendu ou banni' });
  }

  const token = jwt.sign(
    { id: user.id_utilisateur, pseudo: user.pseudo, role: user.role },
    process.env.JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRES_IN }
  );

  res.json({
    token,
    utilisateur: { id: user.id_utilisateur, pseudo: user.pseudo, role: user.role }
  });
}

export default { register, login };