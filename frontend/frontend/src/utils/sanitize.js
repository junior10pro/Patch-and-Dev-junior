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
