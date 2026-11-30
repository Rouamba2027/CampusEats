import crypto from "node:crypto";
import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import User from "../../models/user.models.js";
import RefreshToken from "../../models/refreshToken.models.js";

function getJwtSecret() {
    const secret = process.env.jwt_SECRET;
    if (!secret) {
        throw new Error("jwt_SECRET est absent. Vérifiez la configuration de l'API.");
    }
    return secret;
}

function signAccessToken(user) {
    return jwt.sign(
        { sub: user._id.toString(), role: user.role, tokenVersion: user.tokenVersion || 0 },
        getJwtSecret(),
        { expiresIn: process.env.jwt_EXPIRE_IN || "15m" }
    );
}

function hashToken(token) {
    return crypto.createHash("sha256").update(token).digest("hex");
}

function getRefreshExpiryDate() {
    const days = Number(process.env.REFRESH_TOKEN_DAYS || 30);
    const safeDays = Number.isFinite(days) && days > 0 ? days : 30;
    return new Date(Date.now() + safeDays * 24 * 60 * 60 * 1000);
}

async function issueRefreshToken(userId) {
    const token = crypto.randomBytes(64).toString("hex");
    const tokenHash = hashToken(token);
    await RefreshToken.create({
        user: userId,
        tokenHash,
        expiresAt: getRefreshExpiryDate(),
    });
    return token;
}

async function issueAuthTokens(user) {
    const token = signAccessToken(user);
    const refreshToken = await issueRefreshToken(user._id);
    return { user: publicUser(user), token, refreshToken };
}

export async function registerUser(data) {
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

    const existing = await User.findOne({ email });
    if (existing) {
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

export async function loginUser(identifierOrEmail, plainPassword) {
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

    const user = await User.findOne(query).select("+password +tokenVersion");

    if (!user || !user.is_active) {
        const error = new Error("Identifiants invalides.");
        error.statusCode = 401;
        throw error;
    }

    const valid = await bcrypt.compare(plainPassword, user.password);
    if (!valid) {
        const error = new Error("Identifiants invalides.");
        error.statusCode = 401;
        throw error;
    }

    return issueAuthTokens(user);
}

export async function refreshSession(refreshToken) {
    if (typeof refreshToken !== 'string' || !refreshToken.trim()) {
        const error = new Error("Jeton de rafraîchissement requis.");
        error.statusCode = 400;
        throw error;
    }

    const tokenHash = hashToken(refreshToken.trim());
    const stored = await RefreshToken.findOne({ tokenHash });
    if (!stored) {
        const error = new Error("Session invalide.");
        error.statusCode = 401;
        throw error;
    }

    if (stored.revokedAt) {
        await RefreshToken.updateMany(
            { user: stored.user, revokedAt: null },
            { $set: { revokedAt: new Date() } }
        );
        const error = new Error("Jeton de rafraîchissement révoqué.");
        error.statusCode = 401;
        throw error;
    }

    if (stored.expiresAt.getTime() <= Date.now()) {
        stored.revokedAt = new Date();
        await stored.save();
        const error = new Error("Session expirée.");
        error.statusCode = 401;
        throw error;
    }

    const user = await User.findById(stored.user).select("+tokenVersion");
    if (!user || !user.is_active) {
        const error = new Error("Compte invalide ou désactivé.");
        error.statusCode = 401;
        throw error;
    }

    const newRefreshToken = crypto.randomBytes(64).toString("hex");
    const newHash = hashToken(newRefreshToken);
    stored.revokedAt = new Date();
    stored.replacedByTokenHash = newHash;
    await stored.save();

    await RefreshToken.create({
        user: user._id,
        tokenHash: newHash,
        expiresAt: getRefreshExpiryDate(),
    });

    return {
        user: publicUser(user),
        token: signAccessToken(user),
        refreshToken: newRefreshToken,
    };
}

export async function logoutSession(refreshToken, fcmToken) {
    if (typeof refreshToken !== 'string' || !refreshToken.trim()) {
        const error = new Error("Jeton de rafraîchissement requis.");
        error.statusCode = 400;
        throw error;
    }

    const tokenHash = hashToken(refreshToken.trim());
    const stored = await RefreshToken.findOne({ tokenHash });
    if (stored && !stored.revokedAt) {
        stored.revokedAt = new Date();
        await stored.save();
    }

    if (stored?.user && typeof fcmToken === 'string' && fcmToken.trim()) {
        await User.updateOne(
            { _id: stored.user },
            { $pull: { fcmTokens: fcmToken.trim() } }
        );
    }

    return { loggedOut: true };
}

export async function saveUserFcmToken(userId, fcmToken) {
    if (typeof fcmToken !== 'string' || !fcmToken.trim()) {
        const error = new Error("Token FCM invalide.");
        error.statusCode = 400;
        throw error;
    }
    await User.updateOne(
        { _id: userId },
        { $addToSet: { fcmTokens: fcmToken.trim() } }
    );
}

export async function removeUserFcmToken(userId, fcmToken) {
    if (typeof fcmToken !== 'string' || !fcmToken.trim()) {
        const error = new Error("Token FCM invalide.");
        error.statusCode = 400;
        throw error;
    }
    await User.updateOne(
        { _id: userId },
        { $pull: { fcmTokens: fcmToken.trim() } }
    );
}

export function publicUser(user) {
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
