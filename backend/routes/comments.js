const express = require('express');
const router = express.Router();
const { limiter } = require('../middleware/rateLimit');
const { validateComment } = require('../middleware/validateInput');
const {
  createComment,
  getAllComments
} = require('../controllers/commentController');

router.post('/', limiter, validateComment, createComment);
router.get('/', limiter, getAllComments);

module.exports = router;
