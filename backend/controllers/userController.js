const axios = require('axios');
const { db } = require('../config/database');
const { hashPassword } = require('../utils/crypto');
const { logInfo, logError } = require('../utils/logger');

async function populateUsers(req, res, next) {
  try {
    const urls = [1, 2, 3].map(() => axios.get('https://randomuser.me/api/'));
    const results = await Promise.all(urls);
    const users = results.map(r => r.data.results[0]);

    const stmt = db.prepare('INSERT INTO users (name, password) VALUES (?, ?)');

    for (const u of users) {
      const fullName = `${u.name.first} ${u.name.last}`;
      const hashedPassword = hashPassword(u.login.password);
      stmt.run(fullName, hashedPassword);
    }

    logInfo('Inserted 3 users into database');
    res.json({ message: 'Successfully inserted 3 users', count: 3 });
  } catch (err) {
    logError('Error inserting users', err);
    next(err);
  }
}

function getAllUsers(req, res, next) {
  try {
    const users = db.prepare('SELECT id, name, created_at FROM users').all();
    res.json(users);
  } catch (err) {
    logError('Error fetching users', err);
    next(err);
  }
}

function getUserById(req, res, next) {
  try {
    const { id } = req.params;
    const user = db.prepare('SELECT id, name, created_at FROM users WHERE id = ?').get(id);

    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }

    res.json(user);
  } catch (err) {
    logError('Error fetching user', err);
    next(err);
  }
}

module.exports = {
  populateUsers,
  getAllUsers,
  getUserById
};
