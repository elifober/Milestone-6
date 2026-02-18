const Database = require('better-sqlite3');
const fs = require('fs');
const path = require('path');

const dbDir = path.join(__dirname, '..', 'db');
fs.mkdirSync(dbDir, { recursive: true });
const dbPath = path.join(dbDir, 'solar-quote.db');
const db = new Database(dbPath);

// Schema is created by running db/schema.sql (see README Installation and Setup)
module.exports = db;
