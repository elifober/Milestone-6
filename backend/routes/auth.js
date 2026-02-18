const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const db = require('../db');

const router = express.Router();
const JWT_SECRET = process.env.JWT_SECRET || 'solar-quote-dev-secret-change-in-production';

// POST /api/auth/register
router.post('/register', (req, res) => {
  const { email, password } = req.body;
  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password are required' });
  }
  const emailTrimmed = String(email).trim().toLowerCase();
  if (password.length < 6) {
    return res.status(400).json({ error: 'Password must be at least 6 characters' });
  }

  const password_hash = bcrypt.hashSync(password, 10);
  try {
    const stmt = db.prepare('INSERT INTO Users (email, password_hash) VALUES (?, ?)');
    const result = stmt.run(emailTrimmed, password_hash);
    const user = { id: result.lastInsertRowid, email: emailTrimmed };
    const token = jwt.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '7d' });
    res.status(201).json({ user, token });
  } catch (err) {
    if (err.code === 'SQLITE_CONSTRAINT_UNIQUE') {
      return res.status(409).json({ error: 'An account with this email already exists' });
    }
    throw err;
  }
});

// POST /api/auth/login
router.post('/login', (req, res) => {
  const { email, password } = req.body;
  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password are required' });
  }
  const emailTrimmed = String(email).trim().toLowerCase();

  const row = db.prepare('SELECT user_id, email, password_hash FROM Users WHERE email = ?').get(emailTrimmed);
  if (!row) {
    return res.status(401).json({ error: 'Invalid email or password' });
  }
  if (!bcrypt.compareSync(password, row.password_hash)) {
    return res.status(401).json({ error: 'Invalid email or password' });
  }

  const user = { id: row.user_id, email: row.email };
  const token = jwt.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '7d' });
  res.json({ user, token });
});

// GET /api/auth/me – return current user when valid token is sent (optional for slice)
router.get('/me', (req, res) => {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Not authenticated' });
  }
  const token = authHeader.slice(7);
  try {
    const payload = jwt.verify(token, JWT_SECRET);
    const row = db.prepare('SELECT user_id, email FROM Users WHERE user_id = ?').get(payload.userId);
    if (!row) return res.status(401).json({ error: 'User not found' });
    res.json({ user: { id: row.user_id, email: row.email } });
  } catch {
    return res.status(401).json({ error: 'Invalid or expired token' });
  }
});

module.exports = router;
