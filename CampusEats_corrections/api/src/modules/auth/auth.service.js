import bcrypt from "bcrypt";
import crypto from "node:crypto";
import jwt from "jsonwebtoken";
import User from "../../models/user.models.js";
import RefreshToken from "../../models/refreshToken.models.js";

const REFRESH_TOKEN_DAYS = Number(process.env.REFRESH_TOKEN_DAYS) || 30;

function httpError(statusCode, message) {
    const error = new Error(message);
    error.statusCode = statusCode;
    return error;
}

function hashToken(rawToken) {
    return crypto.createHash("sha256").update(rawToken).digest("hex");
}

export function signAccessToken(user) {
    const secret = process.env.jwt_SECRET;
    if (!secret) {
        throw new Error("jwt_SECRET est absent. Vérifiez la configuration de l'API.");
    }
    return jwt.sign(
        { sub: user._id.toString(), role: user.role },
        secret,
        { expiresIn: process.env.jwt_EXPIRE_IN || "15m" }
    );
}

async function issueRefreshToken(userId) {
    const rawToken = crypto.randomBytes(48).toString("base64url");
    await RefreshToken.create({
        user: userId,
        tokenHash: hashToken(rawToken),
        expiresAt: new Date(Date.now() + REFRESH_TOKEN_DAYS * 24 * 60 * 60 * 1000)
    });
    return rawToken;
}

async function buildSession(user) {
    return {
        user: publicUser(user),
        token: signAccessToken(user),
        refreshToken: await issueRefreshToken(user._id)
    };
}

export async function registerUser(data){
    if (!data || typeof data !== 'object') {
        const error = new Error("Données d'inscription invalides.");
        error.statusCode = 400;
        throw error;
    }

    const email = (typeof data.email === 'string' ? data.email : '').toLowerCase().trim();
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!email || !emailRegex.test(email)) {
        const error = new Error("Adresse e-mail invalide.");
        error.statusCode = 400;
        throw error;
    }

    if (typeof data.password !== 'string' || data.password.length < 6) {
        const error = new Error("Le mot de passe doit comporter au moins 6 caractères.");
        error.statusCode = 400;
        throw error;
    }

    const existing = await User.findOne({email});
    if (existing){
        const error = new Error("Cet email est déjà utilisé.");
        error.statusCode = 409;
        throw error;
    }

    let firstName = typeof data.firstName === 'string' ? data.firstName.trim() : '';
    let lastName = typeof data.lastName === 'string' ? data.lastName.trim() : '';
    if (!firstName && typeof data.fullName === 'string') {
        const parts = data.fullName.trim().split(/\s+/);
        firstName = parts[0] || 'Étudiant';
        lastName = parts.slice(1).join(' ') || parts[0];
    } else {
        firstName = firstName || 'Étudiant';
        lastName = lastName || '';
    }

    const password = await bcrypt.hash(data.password, 12);
    const user = await User.create({
        firstName,
        lastName,
        email,
        phone: typeof data.phone === 'string' ? data.phone.trim() : '',
        password,
        role: "student",
        identifier: typeof data.identifier === 'string' ? data.identifier.trim() : undefined
    });
    return publicUser(user);
}

export async function loginUser(identifierOrEmail, plainPassword){
    if (typeof identifierOrEmail !== 'string' || typeof plainPassword !== 'string') {
        const error = new Error("Identifiants invalides.");
        error.statusCode = 400;
        throw error;
    }

    const trimmed = identifierOrEmail.trim();
    if (!trimmed || !plainPassword) {
        const error = new Error("Identifiant et mot de passe requis.");
        error.statusCode = 400;
        throw error;
    }

    const query = trimmed.includes('@')
        ? { email: trimmed.toLowerCase() }
        : { $or: [{ identifier: trimmed }, { email: trimmed.toLowerCase() }] };

    const user = await User.findOne(query).select("+password");

    if(!user || !user.is_active){
        const error = new Error("Identifiants invalides.");
        error.statusCode = 401;
        throw error;
    }

    const valid = await bcrypt.compare(plainPassword, user.password);
    if(!valid){
        const error = new Error("Identifiants invalides.");
        error.statusCode = 401;
        throw error;
    }

    return buildSession(user);
}

/**
 * Échange un jeton de rafraîchissement contre une nouvelle session (rotation).
 * Le jeton présenté est révoqué de façon atomique : s'il est rejoué, toutes les sessions
 * de l'utilisateur sont révoquées (détection de vol de jeton).
 */
export async function refreshSession(rawToken) {
    if (typeof rawToken !== "string" || !rawToken) {
        throw httpError(400, "Jeton de rafraîchissement requis.");
    }
    const tokenHash = hashToken(rawToken);
    const now = new Date();

    const current = await RefreshToken.findOneAndUpdate(
        { tokenHash, revokedAt: null, expiresAt: { $gt: now } },
        { revokedAt: now }
    );

    if (!current) {
        const known = await RefreshToken.findOne({ tokenHash });
        if (known && known.revokedAt) {
            await RefreshToken.updateMany({ user: known.user, revokedAt: null }, { revokedAt: now });
        }
        throw httpError(401, "Session expirée. Veuillez vous reconnecter.");
    }

    const user = await User.findById(current.user);
    if (!user || !user.is_active) {
        throw httpError(401, "Compte invalide ou désactivé.");
    }
    return buildSession(user);
}

/** Révoque le jeton de rafraîchissement : la session ne peut plus être renouvelée. */
export async function logoutSession(rawToken, fcmToken) {
    if (typeof rawToken !== "string" || !rawToken) {
        throw httpError(400, "Jeton de rafraîchissement requis.");
    }
    const session = await RefreshToken.findOneAndUpdate(
        { tokenHash: hashToken(rawToken), revokedAt: null },
        { revokedAt: new Date() }
    );
    // L'appareil ne doit plus recevoir de notifications une fois l'utilisateur déconnecté.
    if (session && typeof fcmToken === "string" && fcmToken) {
        await User.updateOne({ _id: session.user }, { $pull: { fcmTokens: fcmToken } });
    }
}

export function publicUser(user){
    return {
        id: user._id.toString(),
        firstName: user.firstName,
        lastName: user.lastName,
        fullName: `${user.firstName || ''} ${user.lastName || ''}`.trim(),
        email: user.email,
        phone: user.phone,
        role: user.role,
        identifier: user.identifier
    };
}
