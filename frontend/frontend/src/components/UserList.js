import React from 'react';

const UserList = ({ users, onQueryUser }) => {
  return (
    <div className="section">
      <h3>Users IDs in Database</h3>
      <div className="user-list">
        {users.length === 0 ? (
          <p>No users found. Populate the database first.</p>
        ) : (
          users.map(u => (
            <div key={u.id} className="user-id">
              {u.id}
            </div>
          ))
        )}
      </div>
      
      <UserQueryForm onQueryUser={onQueryUser} />
    </div>
  );
};

const UserQueryForm = ({ onQueryUser }) => {
  const [queryId, setQueryId] = React.useState('');
  const [error, setError] = React.useState('');

  const handleSubmit = (e) => {
    e.preventDefault();
    setError('');
    
    const numId = parseInt(queryId, 10);
    if (isNaN(numId) || numId < 1) {
      setError('Please enter a valid positive number');
      return;
    }
    
    onQueryUser(numId);
    setQueryId('');
  };

  return (
    <form onSubmit={handleSubmit} className="form-group">
      <input
        type="number"
        className="form-input"
        placeholder="Enter user ID"
        value={queryId}
        onChange={(e) => setQueryId(e.target.value)}
        min="1"
        required
      />
      <button type="submit" className="btn">Query User</button>
      {error && <div className="error-message">{error}</div>}
    </form>
  );
};

export default UserList;
