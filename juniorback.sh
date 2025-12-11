#!/bin/bash

# Script de création automatique de la structure backend sécurisée pour Docker
# Usage: ./setup.sh

set -e

echo "🚀 Création de la structure backend sécurisée..."

# Créer la structure de dossiers
mkdir -p backend/{config,middleware,routes,controllers,utils}
cd backend

# =====================================
# 1. package.json
# =====================================
cat > package.json << 'EOF'
{
  "name": "backend-secure",
  "version": "1.0.0",
  "main": "server.js",
  "scripts": {
    "start": "node server.js",
    "dev": "nodemon server.js"
  },
  "dependencies": {
    "axios": "^1.13.2",
    "better-sqlite3": "^12.5.0",
    "cors": "^2.8.5",
    "dotenv": "^16.0.3",
    "express": "^4.18.2",
    "express-rate-limit": "^7.1.5",
    "express-validator": "^7.0.1",
    "helmet": "^7.1.0"
  },
  "devDependencies": {
    "nodemon": "^3.1.11"
  }
}
EOF

# =====================================
# 2. .env
# =====================================
cat > .env << 'EOF'
PORT=8000
NODE_ENV=development
CORS_ORIGIN=http://localhost:3000
RATE_LIMIT_WINDOW_MS=60000
RATE_LIMIT_MAX_REQUESTS=100
DB_PATH=./database.db
SALT=my-secret-salt-change-me
EOF

# =====================================
# 3. .gitignore
# =====================================
cat > .gitignore << 'EOF'
node_modules/
.env
database.db
*.log
.DS_Store
EOF

# =====================================
# 4. Dockerfile
# =====================================
cat > Dockerfile << 'EOF'
FROM node:18-alpine

WORKDIR /app

# Installation des dépendances Python pour better-sqlite3
RUN apk add --no-cache python3 make g++

# Copie des fichiers de dépendances
COPY package*.json ./

# Installation des dépendances
RUN npm install --production

# Copie du code source
COPY . .

# Exposition du port
EXPOSE 8000

# Création du volume pour la base de données
VOLUME ["/app/data"]

# Démarrage de l'application
CMD ["node", "server.js"]
EOF

# =====================================
# 5. docker-compose.yml
# =====================================
cat > docker-compose.yml << 'EOF'
version: '3.8'

services:
  backend:
    build: .
    container_name: backend-secure
    ports:
      - "8000:8000"
    volumes:
      - ./data:/app/data
      - ./.env:/app/.env
    environment:
      - NODE_ENV=production
      - DB_PATH=/app/data/database.db
    restart: unless-stopped
    healthcheck:
      test: ["CMD", "wget", "--quiet", "--tries=1", "--spider", "http://localhost:8000/health"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 40s
EOF

# =====================================
# 6. .dockerignore
# =====================================
cat > .dockerignore << 'EOF'
node_modules
npm-debug.log
.env
.git
.gitignore
*.md
database.db
data/
EOF

# =====================================
# 7. server.js
# =====================================
cat > server.js << 'EOF'
require('dotenv').config();
const express = require('express');
const helmet = require('helmet');
const cors = require('cors');
const { initDatabase } = require('./config/database');
const { corsOptions } = require('./config/security');
const { errorHandler } = require('./middleware/errorHandler');
const userRoutes = require('./routes/users');
const commentRoutes = require('./routes/comments');

const app = express();
const port = process.env.PORT || 8000;

// Sécurité
app.use(helmet());
app.use(cors(corsOptions));

// Parsing
app.use(express.json({ limit: '1mb' }));
app.use(express.text({ limit: '1mb' }));

// Initialisation base de données
initDatabase();

// Routes
app.use('/api/users', userRoutes);
app.use('/api/comments', commentRoutes);

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// Gestion des erreurs
app.use(errorHandler);

app.listen(port, '0.0.0.0', () => {
  console.log(`✓ Server running on port ${port}`);
  console.log(`✓ Environment: ${process.env.NODE_ENV}`);
});
EOF

# =====================================
# 8. config/database.js
# =====================================
cat > config/database.js << 'EOF'
const Database = require('better-sqlite3');
const path = require('path');
const fs = require('fs');

const dbPath = process.env.DB_PATH || './database.db';

// Créer le dossier si nécessaire
const dbDir = path.dirname(dbPath);
if (!fs.existsSync(dbDir)) {
  fs.mkdirSync(dbDir, { recursive: true });
}

const db = new Database(dbPath);

// Enable WAL mode for better concurrency
db.pragma('journal_mode = WAL');

function initDatabase() {
  try {
    // Table users
    db.exec(`
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        password TEXT NOT NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    `);

    // Table comments
    db.exec(`
      CREATE TABLE IF NOT EXISTS comments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        content TEXT NOT NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    `);

    console.log('✓ Database initialized');
  } catch (err) {
    console.error('✗ Database initialization error:', err.message);
    process.exit(1);
  }
}

module.exports = { db, initDatabase };
EOF

# =====================================
# 9. config/security.js
# =====================================
cat > config/security.js << 'EOF'
const corsOptions = {
  origin: process.env.CORS_ORIGIN || 'http://localhost:3000',
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  allowedHeaders: ['Content-Type', 'Authorization'],
  credentials: true,
  maxAge: 86400
};

module.exports = { corsOptions };
EOF

# =====================================
# 10. middleware/rateLimit.js
# =====================================
cat > middleware/rateLimit.js << 'EOF'
const rateLimit = require('express-rate-limit');

const limiter = rateLimit({
  windowMs: parseInt(process.env.RATE_LIMIT_WINDOW_MS) || 60000,
  max: parseInt(process.env.RATE_LIMIT_MAX_REQUESTS) || 100,
  message: { error: 'Too many requests, please try again later.' },
  standardHeaders: true,
  legacyHeaders: false,
});

const strictLimiter = rateLimit({
  windowMs: 60000,
  max: 10,
  message: { error: 'Too many requests, please try again later.' }
});

module.exports = { limiter, strictLimiter };
EOF

# =====================================
# 11. middleware/validateInput.js
# =====================================
cat > middleware/validateInput.js << 'EOF'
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
EOF

# =====================================
# 12. middleware/errorHandler.js
# =====================================
cat > middleware/errorHandler.js << 'EOF'
const errorHandler = (err, req, res, next) => {
  console.error('Error:', err.message);

  const message = process.env.NODE_ENV === 'production' 
    ? 'Internal server error' 
    : err.message;

  res.status(err.status || 500).json({
    error: message,
    ...(process.env.NODE_ENV === 'development' && { stack: err.stack })
  });
};

module.exports = { errorHandler };
EOF

# =====================================
# 13. utils/crypto.js
# =====================================
cat > utils/crypto.js << 'EOF'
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
EOF

# =====================================
# 14. utils/logger.js
# =====================================
cat > utils/logger.js << 'EOF'
function logInfo(message, data = {}) {
  console.log(`[INFO] ${message}`, data);
}

function logError(message, error) {
  console.error(`[ERROR] ${message}`, {
    message: error.message,
    ...(process.env.NODE_ENV === 'development' && { stack: error.stack })
  });
}

module.exports = { logInfo, logError };
EOF

# =====================================
# 15. controllers/userController.js
# =====================================
cat > controllers/userController.js << 'EOF'
const axios = require('axios');
const { db } = require('../config/database');
const { hashPassword } = require('../utils/crypto');
const { logInfo, logError } = require('../utils/logger');

async function populateUsers(req, res, next) {
  try {
    const urls = [1, 2, 3].map(() => axios.get('https://randomuser.me/api/'));
    const results = await Promise.all(urls);
    const users = results.map(r => r.data.results[0]);

    const stmt = db.prepare('INSERT INTO users (name, password) VALUES (?, ?)');

    for (const u of users) {
      const fullName = `${u.name.first} ${u.name.last}`;
      const hashedPassword = hashPassword(u.login.password);
      stmt.run(fullName, hashedPassword);
    }

    logInfo('Inserted 3 users into database');
    res.json({ message: 'Successfully inserted 3 users', count: 3 });
  } catch (err) {
    logError('Error inserting users', err);
    next(err);
  }
}

function getAllUsers(req, res, next) {
  try {
    const users = db.prepare('SELECT id, name, created_at FROM users').all();
    res.json(users);
  } catch (err) {
    logError('Error fetching users', err);
    next(err);
  }
}

function getUserById(req, res, next) {
  try {
    const { id } = req.params;
    const user = db.prepare('SELECT id, name, created_at FROM users WHERE id = ?').get(id);

    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }

    res.json(user);
  } catch (err) {
    logError('Error fetching user', err);
    next(err);
  }
}

module.exports = {
  populateUsers,
  getAllUsers,
  getUserById
};
EOF

# =====================================
# 16. controllers/commentController.js
# =====================================
cat > controllers/commentController.js << 'EOF'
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
EOF

# =====================================
# 17. routes/users.js
# =====================================
cat > routes/users.js << 'EOF'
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
EOF

# =====================================
# 18. routes/comments.js
# =====================================
cat > routes/comments.js << 'EOF'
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
EOF

# =====================================
# 19. README.md
# =====================================
cat > README.md << 'EOF'
# Backend Sécurisé - Docker

## 🚀 Démarrage rapide

### Avec Docker Compose (Recommandé)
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

### Avec Docker seul
```bash
# Build de l'image
docker build -t backend-secure .

# Démarrage du conteneur
docker run -d \
  -p 8000:8000 \
  -v $(pwd)/data:/app/data \
  --name backend-secure \
  backend-secure

# Arrêt du conteneur
docker stop backend-secure
docker rm backend-secure
```

## 📝 Endpoints disponibles

- `GET /health` - Health check
- `GET /api/users/populate` - Peupler la base avec 3 utilisateurs
- `GET /api/users` - Liste des utilisateurs
- `GET /api/users/:id` - Utilisateur par ID
- `POST /api/comments` - Créer un commentaire
- `GET /api/comments` - Liste des commentaires

## 🧪 Tests

```bash
# Health check
curl http://localhost:8000/health

# Peupler la base
curl http://localhost:8000/api/users/populate

# Lister les utilisateurs
curl http://localhost:8000/api/users

# Créer un commentaire
curl -X POST http://localhost:8000/api/comments \
  -H "Content-Type: application/json" \
  -d '{"content":"Mon commentaire sécurisé"}'
```

## 🔒 Sécurité

✅ Protection contre les injections SQL
✅ Validation des entrées
✅ Rate limiting
✅ CORS configuré
✅ Headers sécurisés (Helmet)
✅ Hash des mots de passe
✅ Logs sécurisés
EOF

# =====================================
# Création du dossier data
# =====================================
mkdir -p data

echo ""
echo "✅ Structure créée avec succès!"
echo ""
echo "📁 Structure des fichiers:"
tree -L 2 || find . -type f -o -type d | grep -v node_modules

echo ""
echo "🐳 Pour démarrer avec Docker:"
echo "   docker-compose up --build"
echo ""
echo "📝 Endpoints disponibles:"
echo "   http://localhost:8000/health"
echo "   http://localhost:8000/api/users"
echo "   http://localhost:8000/api/comments"
echo ""
