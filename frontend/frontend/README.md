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
