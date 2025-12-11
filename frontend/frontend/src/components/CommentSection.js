import React, { useState } from 'react';
import { escapeHTML } from '../utils/sanitize';
import { validateComment } from '../utils/validator';

const CommentSection = ({ comments, onSubmitComment, loading }) => {
  const [newComment, setNewComment] = useState('');
  const [error, setError] = useState('');

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');

    if (!validateComment(newComment)) {
      setError('Comment must be between 1 and 1000 characters');
      return;
    }

    const success = await onSubmitComment(newComment.trim());
    if (success) {
      setNewComment('');
    }
  };

  return (
    <div className="section comments">
      <h3>Comments Section</h3>
      
      <form onSubmit={handleSubmit} className="form-group">
        <textarea
          className="form-textarea"
          placeholder="Enter your comment (max 1000 characters)"
          value={newComment}
          onChange={(e) => setNewComment(e.target.value)}
          maxLength={1000}
          required
        />
        <br />
        <button type="submit" className="btn" disabled={loading}>
          {loading ? 'Posting...' : 'Post Comment'}
        </button>
        {error && <div className="error-message">{error}</div>}
      </form>

      <div className="comment-list">
        <h3>All Comments:</h3>
        {comments.length === 0 ? (
          <p>No comments yet. Be the first to comment!</p>
        ) : (
          comments.map(comment => (
            <div 
              key={comment.id} 
              className="comment-item"
              // Utilisation de dangerouslySetInnerHTML de manière sécurisée avec escapeHTML
              dangerouslySetInnerHTML={{ __html: escapeHTML(comment.content) }}
            />
          ))
        )}
      </div>
    </div>
  );
};

export default CommentSection;
