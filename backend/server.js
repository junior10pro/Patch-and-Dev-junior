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
