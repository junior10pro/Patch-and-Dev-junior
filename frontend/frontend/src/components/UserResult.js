import React from 'react';

const UserResult = ({ user }) => {
  if (!user) return null;

  return (
    <div className="user-result">
      <h3>User Details:</h3>
      <p><strong>ID:</strong> {user.id}</p>
      <p><strong>Name:</strong> {user.name}</p>
      {/* IMPORTANT: Ne JAMAIS afficher le mot de passe */}
      <p style={{ color: '#ff6b6b', fontSize: '0.9rem', marginTop: '1rem' }}>
        🔒 Password hidden for security
      </p>
    </div>
  );
};

export default UserResult;
