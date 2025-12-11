#!/bin/bash

# Script de création automatique du frontend React sécurisé
# Usage: ./setup-frontend.sh

set -e

echo "🚀 Création du frontend React sécurisé..."

# Créer la structure de dossiers
mkdir -p frontend/{src/{components,config,utils,hooks},public}
cd frontend

# =====================================
# 1. package.json
# =====================================
cat > package.json << 'EOF'
{
  "name": "frontend-secure",
  "version": "1.0.0",
  "private": true,
  "dependencies": {
    "@testing-library/dom": "^10.4.1",
    "@testing-library/jest-dom": "^6.9.1",
    "@testing-library/react": "^16.3.0",
    "@testing-library/user-event": "^13.5.0",
    "axios": "^1.13.2",
    "dompurify": "^3.0.6",
    "react": "^19.2.1",
    "react-dom": "^19.2.1",
    "react-scripts": "5.0.1",
    "web-vitals": "^2.1.4"
  },
  "scripts": {
    "start": "react-scripts start",
    "build": "react-scripts build",
    "test": "react-scripts test",
    "eject": "react-scripts eject"
  },
  "eslintConfig": {
    "extends": [
      "react-app",
      "react-app/jest"
    ]
  },
  "browserslist": {
    "production": [
      ">0.2%",
      "not dead",
      "not op_mini all"
    ],
    "development": [
      "last 1 chrome version",
      "last 1 firefox version",
      "last 1 safari version"
    ]
  },
  "proxy": "http://backend:8000"
}
EOF

# =====================================
# 2. .env
# =====================================
cat > .env << 'EOF'
REACT_APP_API_URL=http://localhost:8000
REACT_APP_ENV=development
EOF

# =====================================
# 3. .env.production
# =====================================
cat > .env.production << 'EOF'
REACT_APP_API_URL=http://localhost:8000
REACT_APP_ENV=production
EOF

# =====================================
# 4. .gitignore
# =====================================
cat > .gitignore << 'EOF'
# dependencies
/node_modules
/.pnp
.pnp.js

# testing
/coverage

# production
/build

# misc
.DS_Store
.env
.env.local
.env.development.local
.env.test.local
.env.production.local

npm-debug.log*
yarn-debug.log*
yarn-error.log*
EOF

# =====================================
# 5. Dockerfile (Multi-stage build)
# =====================================
cat > Dockerfile << 'EOF'
# Stage 1: Build
FROM node:18-alpine AS build

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

COPY . .
RUN npm run build

# Stage 2: Production avec Nginx
FROM nginx:alpine

# Copier le build
COPY --from=build /app/build /usr/share/nginx/html

# Copier la configuration Nginx
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Exposer le port
EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
EOF

# =====================================
# 6. nginx.conf
# =====================================
cat > nginx.conf << 'EOF'
server {
    listen 80;
    server_name localhost;
    root /usr/share/nginx/html;
    index index.html;

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;
    add_header Content-Security-Policy "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data: https:; font-src 'self' data:; connect-src 'self' http://localhost:8000;" always;

    # Gzip compression
    gzip on;
    gzip_vary on;
    gzip_min_length 10240;
    gzip_proxied expired no-cache no-store private auth;
    gzip_types text/plain text/css text/xml text/javascript application/x-javascript application/xml+rss application/json;

    location / {
        try_files $uri $uri/ /index.html;
    }

    # Cache static assets
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
EOF

# =====================================
# 7. .dockerignore
# =====================================
cat > .dockerignore << 'EOF'
node_modules
npm-debug.log
.git
.gitignore
README.md
.env
.env.local
build
.DS_Store
EOF

# =====================================
# 8. docker-compose.yml (Frontend + Backend)
# =====================================
cat > docker-compose.yml << 'EOF'
version: '3.8'

services:
  backend:
    build: ../backend
    container_name: backend-secure
    ports:
      - "8000:8000"
    volumes:
      - ../backend/data:/app/data
      - ../backend/.env:/app/.env
    environment:
      - NODE_ENV=production
      - DB_PATH=/app/data/database.db
      - CORS_ORIGIN=http://localhost:3000
    restart: unless-stopped
    healthcheck:
      test: ["CMD", "wget", "--quiet", "--tries=1", "--spider", "http://localhost:8000/health"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 40s
    networks:
      - app-network

  frontend:
    build: .
    container_name: frontend-secure
    ports:
      - "3000:80"
    environment:
      - REACT_APP_API_URL=http://localhost:8000
    depends_on:
      - backend
    restart: unless-stopped
    networks:
      - app-network

networks:
  app-network:
    driver: bridge
EOF

# =====================================
# 9. public/index.html
# =====================================
cat > public/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <link rel="icon" href="%PUBLIC_URL%/favicon.ico" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <meta name="theme-color" content="#000000" />
    <meta name="description" content="Secure React Application" />
    <meta http-equiv="Content-Security-Policy" 
          content="default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data: https:; connect-src 'self' http://localhost:8000;">
    <link rel="apple-touch-icon" href="%PUBLIC_URL%/logo192.png" />
    <link rel="manifest" href="%PUBLIC_URL%/manifest.json" />
    <title>Secure React App</title>
  </head>
  <body>
    <noscript>You need to enable JavaScript to run this app.</noscript>
    <div id="root"></div>
  </body>
</html>
EOF

# =====================================
# 10. src/index.js
# =====================================
cat > src/index.js << 'EOF'
import React from 'react';
import ReactDOM from 'react-dom/client';
import './index.css';
import App from './App';
import reportWebVitals from './reportWebVitals';

const root = ReactDOM.createRoot(document.getElementById('root'));
root.render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);

reportWebVitals();
EOF

# =====================================
# 11. src/index.css
# =====================================
cat > src/index.css << 'EOF'
body {
  margin: 0;
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', 'Roboto', 'Oxygen',
    'Ubuntu', 'Cantarell', 'Fira Sans', 'Droid Sans', 'Helvetica Neue',
    sans-serif;
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}

code {
  font-family: source-code-pro, Menlo, Monaco, Consolas, 'Courier New',
    monospace;
}
EOF

# =====================================
# 12. src/App.css
# =====================================
cat > src/App.css << 'EOF'
.App {
  text-align: center;
}

.App-header {
  background-color: #282c34;
  min-height: 100vh;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  font-size: calc(10px + 2vmin);
  color: white;
  padding: 2rem;
}

.section {
  margin-bottom: 3rem;
  border: 2px solid #61dafb;
  padding: 2rem;
  border-radius: 8px;
  width: 100%;
  max-width: 800px;
}

.section.comments {
  border-color: #ff6b6b;
}

.form-group {
  margin: 1rem 0;
}

.form-input {
  padding: 0.5rem;
  font-size: 1rem;
  border: 1px solid #ccc;
  border-radius: 4px;
  margin-right: 0.5rem;
  min-width: 200px;
}

.form-textarea {
  width: 80%;
  height: 80px;
  padding: 0.5rem;
  font-size: 1rem;
  border: 1px solid #ccc;
  border-radius: 4px;
  margin-bottom: 0.5rem;
}

.btn {
  padding: 0.5rem 1.5rem;
  font-size: 1rem;
  border: none;
  border-radius: 4px;
  background-color: #61dafb;
  color: #282c34;
  cursor: pointer;
  font-weight: bold;
}

.btn:hover {
  background-color: #4fa8c5;
}

.btn:disabled {
  background-color: #ccc;
  cursor: not-allowed;
}

.user-list {
  display: flex;
  flex-wrap: wrap;
  gap: 0.5rem;
  justify-content: center;
  margin: 1rem 0;
}

.user-id {
  background-color: #61dafb;
  color: #282c34;
  padding: 0.5rem 1rem;
  border-radius: 4px;
  font-weight: bold;
}

.user-result {
  background-color: #1e1e1e;
  padding: 1rem;
  margin-top: 1rem;
  border-radius: 4px;
  border: 1px solid #444;
}

.comment-list {
  margin-top: 2rem;
  text-align: left;
  max-width: 80%;
  margin-left: auto;
  margin-right: auto;
}

.comment-item {
  background: #1e1e1e;
  padding: 1rem;
  margin-bottom: 1rem;
  border-radius: 4px;
  border: 1px solid #444;
  word-wrap: break-word;
}

.error-message {
  color: #ff6b6b;
  margin-top: 1rem;
  padding: 1rem;
  background-color: rgba(255, 107, 107, 0.1);
  border-radius: 4px;
}

.success-message {
  color: #51cf66;
  margin-top: 1rem;
  padding: 1rem;
  background-color: rgba(81, 207, 102, 0.1);
  border-radius: 4px;
}

.loading {
  color: #61dafb;
  font-style: italic;
}
EOF

# =====================================
# 13. src/config/api.js
# =====================================
cat > src/config/api.js << 'EOF'
import axios from 'axios';

const API_URL = process.env.REACT_APP_API_URL || 'http://localhost:8000';

// Instance axios configurée
const apiClient = axios.create({
  baseURL: API_URL,
  timeout: 10000,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Intercepteur de requête
apiClient.interceptors.request.use(
  (config) => {
    // Vous pouvez ajouter des tokens ici si nécessaire
    // config.headers.Authorization = `Bearer ${token}`;
    return config;
  },
  (error) => {
    return Promise.reject(error);
  }
);

// Intercepteur de réponse
apiClient.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response) {
      console.error('API Error:', error.response.status, error.response.data);
    } else if (error.request) {
      console.error('Network Error:', error.message);
    }
    return Promise.reject(error);
  }
);

export default apiClient;
export { API_URL };
EOF

# =====================================
# 14. src/utils/sanitize.js
# =====================================
cat > src/utils/sanitize.js << 'EOF'
import DOMPurify from 'dompurify';

/**
 * Nettoie le HTML pour prévenir les attaques XSS
 */
export const sanitizeHTML = (dirty) => {
  return DOMPurify.sanitize(dirty, {
    ALLOWED_TAGS: ['b', 'i', 'em', 'strong', 'br'],
    ALLOWED_ATTR: []
  });
};

/**
 * Échappe les caractères spéciaux pour l'affichage en texte brut
 */
export const escapeHTML = (text) => {
  const div = document.createElement('div');
  div.textContent = text;
  return div.innerHTML;
};

/**
 * Valide et nettoie une entrée utilisateur
 */
export const sanitizeInput = (input) => {
  if (typeof input !== 'string') return '';
  return input.trim().slice(0, 1000); // Limite à 1000 caractères
};
EOF

# =====================================
# 15. src/utils/validator.js
# =====================================
cat > src/utils/validator.js << 'EOF'
/**
 * Valide un ID utilisateur
 */
export const validateUserId = (id) => {
  const numId = parseInt(id, 10);
  return !isNaN(numId) && numId > 0 && numId < 1000000;
};

/**
 * Valide un commentaire
 */
export const validateComment = (comment) => {
  if (typeof comment !== 'string') return false;
  const trimmed = comment.trim();
  return trimmed.length > 0 && trimmed.length <= 1000;
};

/**
 * Nettoie un message d'erreur pour l'affichage
 */
export const sanitizeErrorMessage = (error) => {
  if (typeof error === 'string') return error;
  if (error?.response?.data?.error) return error.response.data.error;
  if (error?.message) return 'An error occurred. Please try again.';
  return 'Unknown error occurred.';
};
EOF

# =====================================
# 16. src/hooks/useApi.js
# =====================================
cat > src/hooks/useApi.js << 'EOF'
import { useState, useCallback } from 'react';

/**
 * Hook personnalisé pour gérer les appels API
 */
export const useApi = () => {
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  const executeRequest = useCallback(async (apiCall) => {
    setLoading(true);
    setError(null);
    
    try {
      const result = await apiCall();
      setLoading(false);
      return { success: true, data: result };
    } catch (err) {
      const errorMessage = err?.response?.data?.error || err?.message || 'An error occurred';
      setError(errorMessage);
      setLoading(false);
      return { success: false, error: errorMessage };
    }
  }, []);

  const clearError = useCallback(() => setError(null), []);

  return { loading, error, executeRequest, clearError };
};
EOF

# =====================================
# 17. src/components/UserList.js
# =====================================
cat > src/components/UserList.js << 'EOF'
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
EOF

# =====================================
# 18. src/components/UserResult.js
# =====================================
cat > src/components/UserResult.js << 'EOF'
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
EOF

# =====================================
# 19. src/components/CommentSection.js
# =====================================
cat > src/components/CommentSection.js << 'EOF'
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
EOF

# =====================================
# 20. src/App.js (VERSION SÉCURISÉE)
# =====================================
cat > src/App.js << 'EOF'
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
EOF

# =====================================
# 21. src/reportWebVitals.js
# =====================================
cat > src/reportWebVitals.js << 'EOF'
const reportWebVitals = onPerfEntry => {
  if (onPerfEntry && onPerfEntry instanceof Function) {
    import('web-vitals').then(({ getCLS, getFID, getFCP, getLCP, getTTFB }) => {
      getCLS(onPerfEntry);
      getFID(onPerfEntry);
      getFCP(onPerfEntry);
      getLCP(onPerfEntry);
      getTTFB(onPerfEntry);
    });
  }
};

export default reportWebVitals;
EOF

# =====================================
# 22. README.md
# =====================================
cat > README.md << 'EOF'
# Frontend React Sécurisé

## 🚀 Démarrage rapide

### Développement local
```bash
npm install
npm start
```

### Avec Docker (Frontend + Backend)
```bash
# Build et démarrage
docker-compose up --build

# En mode détaché
docker-compose up -d --build

# Arrêt
docker-compose down

# Voir les logs
docker-compose logs -f
```

### Avec Docker (Frontend seul)
```bash
docker build -t frontend-secure .
docker run -p 3000:80 frontend-secure
```

## 🔒 Sécurité implémentée

✅ **Protection XSS** - Sanitization avec DOMPurify
✅ **Validation des entrées** - Validation côté client
✅ **Pas d'injection SQL** - Utilisation des endpoints REST sécurisés
✅ **Headers sécurisés** - Content Security Policy, X-Frame-Options, etc.
✅ **Pas d'exposition de mots de passe** - Données sensibles masquées
✅ **Configuration API centralisée** - URL d'API via variables d'environnement
✅ **Gestion d'erreurs** - Messages d'erreur sécurisés
✅ **Build optimisé** - Multi-stage Docker build avec Nginx

## 📝 Endpoints utilisés

- `GET /api/users` - Liste des utilisateurs
- `GET /api/users/:id` - Détails d'un utilisateur
- `POST /api/comments` - Créer un commentaire
- `GET /api/comments` - Liste des commentaires

## 🧪 Tests

Accédez à http://localhost:3000

1. Cliquez sur un ID utilisateur pour voir ses détails
2. Tapez un commentaire et cliquez sur "Post Comment"
3. Les commentaires sont protégés contre XSS

## 🏗️ Architecture

```
src/
├── components/       # Composants React réutilisables
├── config/          # Configuration API
├── hooks/           # Hooks personnalisés
├── utils/           # Fonctions utilitaires (sanitize, validator)
├── App.js           # Composant principal
└── index.js         # Point d'entrée
```
EOF

echo ""
echo "✅ Structure frontend créée avec succès!"
echo ""
echo "📁 Structure des fichiers:"
find . -type f -not -path "./node_modules/*" | sort

echo ""
echo "🚀 Pour démarrer:"
echo ""
echo "1️⃣  En développement local:"
echo "   cd frontend"
echo "   npm install"
echo "   npm start"
echo ""
echo
