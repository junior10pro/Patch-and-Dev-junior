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
