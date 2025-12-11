const { db } = require('../config/database');
const { logInfo, logError } = require('../utils/logger');

function createComment(req, res, next) {
  try {
    const { content } = req.body;
    
    const result = db.prepare('INSERT INTO comments (content) VALUES (?)').run(content);
    
    logInfo('Comment created', { id: result.lastInsertRowid });
    res.status(201).json({ 
      success: true, 
      id: result.lastInsertRowid 
    });
  } catch (err) {
    logError('Error creating comment', err);
    next(err);
  }
}

function getAllComments(req, res, next) {
  try {
    const limit = parseInt(req.query.limit) || 100;
    const offset = parseInt(req.query.offset) || 0;

    const comments = db
      .prepare('SELECT * FROM comments ORDER BY id DESC LIMIT ? OFFSET ?')
      .all(limit, offset);

    res.json({
      comments,
      count: comments.length,
      limit,
      offset
    });
  } catch (err) {
    logError('Error fetching comments', err);
    next(err);
  }
}

module.exports = {
  createComment,
  getAllComments
};
