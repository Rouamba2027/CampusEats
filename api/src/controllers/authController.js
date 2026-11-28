import jwt from 'jsonwebtoken';
import { env } from '../config/env.js';
import { ApiError } from '../utils/ApiError.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { sendSuccess } from '../utils/response.js';
import { User } from '../models/User.js';

function signToken(user) {
  return jwt.sign({ sub: user._id.toString(), role: user.role }, env.jwtSecret, { expiresIn: env.jwtExpiresIn });
}

export const registerStudent = asyncHandler(async (req, res) => {
  const { fullName, email, password, confirmPassword } = req.body;
  if (!fullName || !email || !password) throw new ApiError(400, 'Nom complet, email et mot de passe sont requis');
  if (password.length < 6) throw new ApiError(400, 'Le mot de passe doit contenir au moins 6 caractères');
  if (confirmPassword !== undefined && password !== confirmPassword) throw new ApiError(400, 'Les mots de passe ne correspondent pas');

  const exists = await User.findOne({ email: email.toLowerCase() });
  if (exists) throw new ApiError(409, 'Cette adresse e-mail est déjà utilisée');

  const user = await User.create({ fullName, email, password, role: 'student' });
  const token = signToken(user);
  return sendSuccess(res, { status: 201, message: 'Inscription réussie', data: { token, user: user.toSafeObject() } });
});

export const loginStudent = asyncHandler(async (req, res) => {
  const { email, password } = req.body;
  if (!email || !password) throw new ApiError(400, 'Email et mot de passe requis');
  const user = await User.findOne({ email: email.toLowerCase(), role: 'student' }).select('+password');
  if (!user || !(await user.comparePassword(password))) throw new ApiError(401, 'Identifiants invalides');
  const token = signToken(user);
  return sendSuccess(res, { message: 'Connexion réussie', data: { token, user: user.toSafeObject() } });
});

export const loginStaff = asyncHandler(async (req, res) => {
  const { identifier, password } = req.body;
  if (!identifier || !password) throw new ApiError(400, 'Identifiant et mot de passe requis');
  const user = await User.findOne({ identifier, role: { $in: ['staff', 'admin'] } }).select('+password');
  if (!user || !(await user.comparePassword(password))) throw new ApiError(401, 'Identifiants invalides');
  const token = signToken(user);
  return sendSuccess(res, { message: 'Connexion réussie', data: { token, user: user.toSafeObject() } });
});

export const me = asyncHandler(async (req, res) => {
  return sendSuccess(res, { message: 'Utilisateur courant', data: { user: req.user.toSafeObject() } });
});
