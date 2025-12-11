import { useEffect, useState } from 'react';
import apiClient from './config/api';
import { useApi } from './hooks/useApi';
import { validateUserId } from './utils/validator';
import { sanitizeInput } from './utils/sanitize';
import UserList from './components/UserList';
import UserResult from './components/UserResult';
import CommentSection from './components/CommentSection';
import './App.css';

function App() {
  const [users, setUsers] = useState([]);
  const [queriedUser, setQueriedUser] = useState(null);
  const [comments, setComments] = useState([]);
  const { loading, error, executeRequest, clearError } = useApi();

  useEffect(() => {
    loadUsers();
    loadComments();
  }, []);

  const loadUsers = async () => {
    const result = await executeRequest(() => apiClient.get('/api/users'));
    if (result.success) {
      setUsers(result.data.data);
    }
  };

  const loadComments = async () => {
    const result = await executeRequest(() => apiClient.get('/api/comments'));
    if (result.success) {
      setComments(result.data.comments || []);
    }
  };

  const handleQueryUser = async (userId) => {
    clearError();
    
    // Validation côté client
    if (!validateUserId(userId)) {
      return;
    }

    // Appel API sécurisé avec l'ID dans l'URL
    const result = await executeRequest(() => 
      apiClient.get(`/api/users/${userId}`)
    );

    if (result.success) {
      setQueriedUser(result.data);
    } else {
      setQueriedUser(null);
    }
  };

  const handleSubmitComment = async (comment) => {
    clearError();
    
    // Sanitization de l'entrée
    const sanitized = sanitizeInput(comment);
    
    const result = await executeRequest(() => 
      apiClient.post('/api/comments', { content: sanitized })
    );

    if (result.success) {
      await loadComments();
      return true;
    }
    return false;
  };

  return (
    <div className="App">
      <header className="App-header">
        <h1>🔒 Secure React App</h1>
        
        {error && <div className="error-message">{error}</div>}
        
        <UserList 
          users={users} 
          onQueryUser={handleQueryUser} 
        />

        {queriedUser && <UserResult user={queriedUser} />}

        <CommentSection 
          comments={comments}
          onSubmitComment={handleSubmitComment}
          loading={loading}
        />
      </header>
    </div>
  );
}

export default App;
