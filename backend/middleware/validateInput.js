const { body, param, validationResult } = require('express-validator');

const handleValidationErrors = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() });
  }
  next();
};

const validateUserId = [
  param('id').isInt({ min: 1 }).withMessage('User ID must be a positive integer'),
  handleValidationErrors
];

const validateComment = [
  body('content')
    .isString().withMessage('Comment must be a string')
    .trim()
    .isLength({ min: 1, max: 1000 }).withMessage('Comment must be between 1 and 1000 characters')
    .escape(),
  handleValidationErrors
];

module.exports = {
  validateUserId,
  validateComment,
  handleValidationErrors
};
