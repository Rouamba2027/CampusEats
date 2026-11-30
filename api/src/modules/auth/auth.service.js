import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import User from "../../models/user.models.js";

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
        const error = new Error("Mot de passe incorrect.");
        error.statusCode = 401;
        throw error;
    }

    const secret = process.env.jwt_SECRET;
    if (!secret) {
        throw new Error("jwt_SECRET est absent. Vérifiez la configuration de l'API.");
    }

    const token = jwt.sign(
        {
            sub: user._id.toString(),
            role: user.role
        },
        secret,
        {expiresIn: process.env.jwt_EXPIRE_IN || "7d"}
    );
    return {user: publicUser(user), token};
}

export async function saveUserFcmToken(userId, fcmToken) {
    if (typeof fcmToken !== 'string' || !fcmToken.trim()) {
        const error = new Error("Token FCM invalide.");
        error.statusCode = 400;
        throw error;
    }
    await User.updateOne(
        {_id: userId},
        {$addToSet: {fcmTokens: fcmToken.trim()}}
    );
}

export async function removeUserFcmToken(userId, fcmToken) {
    if (typeof fcmToken !== 'string' || !fcmToken.trim()) {
        const error = new Error("Token FCM invalide.");
        error.statusCode = 400;
        throw error;
    }
    await User.updateOne(
        {_id: userId},
        {$pull: {fcmTokens: fcmToken.trim()}}
    );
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
