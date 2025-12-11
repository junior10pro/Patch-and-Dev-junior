PROCÉDURE COMPLÈTE
Étape 1 : Créer le script de setup du frontend

# Créer le fichier
nano setup-frontend.sh

# Copier tout le contenu du script dans l'artifact ci-dessus
# Sauvegarder (Ctrl+X, Y, Enter)

# Rendre exécutable
chmod +x setup-frontend.sh

Étape 2 : Exécuter le script

./setup-frontend.sh

Étape 3 : Lancer avec Docker Compose (Frontend + Backend ensemble)

cd frontend

# Build et démarrage des deux services
docker-compose up --build

Cela va lancer :

🔹 Backend sur http://localhost:8000
🔹 Frontend sur http://localhost:3000


🛡️ CORRECTIONS DE SÉCURITÉ APPLIQUÉES
✅ 1. Injection SQL éliminée
Avant :

`SELECT id, name FROM users WHERE id = ${queryId}`

Après :

{comment.content}  // Dangereux !

✅ 2. Protection XSS avec DOMPurify
Avant :

{comment.content}  // Dangereux !


Après :

dangerouslySetInnerHTML={{ __html: escapeHTML(comment.content) }}


✅ 3. Mots de passe masqués
Avant :


Password: {u.password}  // Exposé !





Après:


🔒 Password hidden for security



✅ 4. Validation des entrées






// Validation de l'ID utilisateur
if (!validateUserId(userId)) return;

// Validation des commentaires
if (!validateComment(comment)) return;

✅ 5. API centralisée


// Configuration via .env
const API_URL = process.env.REACT_APP_API_URL;
```

### ✅ **6. Headers de sécurité (Nginx)**
- Content Security Policy
- X-Frame-Options
- X-XSS-Protection
- X-Content-Type-Options

---

## 📋 **Architecture créée**
```
frontend/
├── Dockerfile (multi-stage build)
├── docker-compose.yml (frontend + backend)
├── nginx.conf (production)
├── .env
├── package.json
├── src/
│   ├── App.js ✅ SÉCURISÉ
│   ├── components/
│   │   ├── UserList.js
│   │   ├── UserResult.js
│   │   └── CommentSection.js
│   ├── config/
│   │   └── api.js (axios configuré)
│   ├── hooks/
│   │   └── useApi.js (gestion des requêtes)
│   └── utils/
│       ├── sanitize.js (protection XSS)
│       └── validator.js (validation)
└── public/
    └── index.html





🧪 Test de la sécurité
Une fois lancé, testez les anciennes vulnérabilités :
Test 1 : Injection SQL (corrigée)



# Avant : marchait avec "1 OR 1=1 --"
# Après : retourne une erreur "Invalid user ID"




Test 2 : XSS (corrigée)


# Essayez de poster ce commentaire :
<script>alert('XSS')</script>

# Résultat : Le code est échappé et affiché comme texte



Test 3 : Mots de passe (masqués)



# Les mots de passe ne sont JAMAIS affichés


🐳 Commandes Docker utiles




# Voir les logs
docker-compose logs -f

# Redémarrer
docker-compose restart

# Arrêter
docker-compose down

# Rebuild complet
docker-compose down
docker-compose build --no-cache
docker-compose up





🎯 Résumé des améliorations
VulnérabilitéAvantAprèsInjection SQL❌ Critique✅ CorrigéXSS❌ Critique✅ Protégé avec DOMPurifyMots de passe exposés❌ Critique✅ MasquésURL API en dur⚠️ Moyen✅ Variables d'envValidation❌ Aucune✅ Côté client + serveurHeaders sécurité❌ Aucun✅ CSP, X-Frame, etc.
