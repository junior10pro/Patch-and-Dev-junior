const crypto = require('crypto');

function hashPassword(password) {
  return crypto
    .createHash('sha256')
    .update(password + (process.env.SALT || 'default-salt'))
    .digest('hex');
}

function sanitizeInput(input) {
  if (typeof input !== 'string') return input;
  return input.replace(/[<>]/g, '');
}

module.exports = { hashPassword, sanitizeInput };
