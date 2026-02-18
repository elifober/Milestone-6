require('dotenv').config();
const express = require('express');
const cors = require('cors');
const path = require('path');
const authRoutes = require('./routes/auth');

const app = express();
const PORT = process.env.PORT || 3001;

// Allow frontend (static files or different origin) to call API
app.use(cors({ origin: true, credentials: true }));
app.use(express.json());

// API routes
app.use('/api/auth', authRoutes);

// Serve frontend for same-origin (open http://localhost:3001 for full site + API)
const frontendDir = path.join(__dirname, '..', 'frontend');
app.use(express.static(frontendDir, { index: 'index.html' }));

app.listen(PORT, () => {
  console.log(`Solar Quote API running at http://localhost:${PORT}`);
  console.log('  - POST /api/auth/register  – sign up');
  console.log('  - POST /api/auth/login     – log in');
  console.log('  - GET  /api/auth/me        – current user (Bearer token)');
});
