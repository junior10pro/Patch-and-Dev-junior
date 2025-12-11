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
