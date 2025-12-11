const express = require('express');
const router = express.Router();
const { limiter, strictLimiter } = require('../middleware/rateLimit');
const { validateUserId } = require('../middleware/validateInput');
const {
  populateUsers,
  getAllUsers,
  getUserById
} = require('../controllers/userController');

router.get('/populate', strictLimiter, populateUsers);
router.get('/', limiter, getAllUsers);
router.get('/:id', limiter, validateUserId, getUserById);

module.exports = router;
