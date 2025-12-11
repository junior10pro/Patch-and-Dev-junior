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
