import mongoose from 'mongoose';
import { ApiError } from '../utils/ApiError.js';
import { env } from '../config/env.js';

export function notFound(req, res, next) {
  next(new ApiError(404, `Route introuvable: ${req.method} ${req.originalUrl}`));
}

export function errorHandler(err, req, res, next) {
  let statusCode = err instanceof ApiError ? err.statusCode : 500;
  let message = err.message || 'Erreur interne du serveur';
  let details = err instanceof ApiError ? err.details : undefined;

  if (err instanceof mongoose.Error.ValidationError) {
    statusCode = 400;
    message = 'Données invalides';
    details = Object.values(err.errors).map((e) => e.message);
  }

  if (err instanceof mongoose.Error.CastError) {
    statusCode = 400;
    message = 'Identifiant invalide';
  }

  if (err.code === 11000) {
    statusCode = 409;
    message = 'Ressource déjà existante';
    details = err.keyValue;
  }

  if (env.nodeEnv !== 'production' && statusCode === 500) {
    console.error(err);
  }

  const payload = { success: false, message };
  if (details !== undefined) payload.details = details;
  res.status(statusCode).json(payload);
}
