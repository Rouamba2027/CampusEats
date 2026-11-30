import crypto from "node:crypto";
import bcrypt from "bcrypt";
import User from "../../models/user.models.js";
import PasswordReset from "../../models/passwordReset.models.js";
import RefreshToken from "../../models/refreshToken.models.js";

const RESET_CODE_TTL_MS = 15 * 60 * 1000;

function hashCode(code) {
    return crypto.createHash("sha256").update(code).digest("hex");
}

function serviceError(message, statusCode) {
    const error = new Error(message);
    error.statusCode = statusCode;
    return error;
}

async function sendResetEmail(email, code) {
    const serviceId = process.env.EMAILJS_SERVICE_ID;
    const templateId = process.env.EMAILJS_TEMPLATE_ID;
    const publicKey = process.env.EMAILJS_PUBLIC_KEY;
    const privateKey = process.env.EMAILJS_PRIVATE_KEY;
    const appName = process.env.APP_NAME || "CampusEats";
    if (!serviceId || !templateId || !publicKey || !privateKey) {
        throw serviceError("La réinitialisation par e-mail n'est pas configurée sur le serveur.", 503);
    }

    let response;
    try {
        response = await fetch("https://api.emailjs.com/api/v1.0/email/send", {
            method: "POST",
            headers: {
                "Content-Type": "application/json",
            },
            body: JSON.stringify({
                service_id: serviceId,
                template_id: templateId,
                user_id: publicKey,
                accessToken: privateKey,
                template_params: {
                    to_email: email,
                    to_name: email,
                    app_name: appName,
                    subject: `Réinitialisation du mot de passe ${appName}`,
                    name: appName,
                    time: "Ce code expire dans 15 minutes et ne peut être utilisé qu'une seule fois.",
                    verification_link: code,
                    message: code,
                    user_email: process.env.EMAILJS_REPLY_TO || email,
                },
            }),
            signal: AbortSignal.timeout(10000),
        });
    } catch {
        throw serviceError("Impossible d'envoyer l'e-mail de réinitialisation. Réessayez plus tard.", 502);
    }

    if (!response.ok) {
        throw serviceError("L'envoi de l'e-mail de réinitialisation a échoué.", 502);
    }
}

export async function requestPasswordReset(emailInput) {
    const email = typeof emailInput === "string" ? emailInput.trim().toLowerCase() : "";
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
        throw serviceError("Adresse e-mail invalide.", 400);
    }

    // Fail clearly when email delivery is not configured, without revealing whether the address exists.
    if (!process.env.EMAILJS_SERVICE_ID || !process.env.EMAILJS_TEMPLATE_ID ||
        !process.env.EMAILJS_PUBLIC_KEY || !process.env.EMAILJS_PRIVATE_KEY) {
        throw serviceError("La réinitialisation par e-mail n'est pas configurée sur le serveur.", 503);
    }

    const user = await User.findOne({ email, is_active: true });
    if (!user) return { message: "Si un compte existe avec cette adresse, un code de réinitialisation a été envoyé." };

    const code = crypto.randomInt(0, 100000000).toString().padStart(8, "0");
    const codeHash = hashCode(code);
    await PasswordReset.findOneAndUpdate(
        { user: user._id },
        { $set: { codeHash, expiresAt: new Date(Date.now() + RESET_CODE_TTL_MS) } },
        { upsert: true, new: true, setDefaultsOnInsert: true }
    );

    try {
        await sendResetEmail(email, code);
    } catch (error) {
        await PasswordReset.deleteOne({ user: user._id, codeHash });
        throw error;
    }

    return { message: "Si un compte existe avec cette adresse, un code de réinitialisation a été envoyé." };
}

export async function resetPassword({ email: emailInput, code: codeInput, newPassword }) {
    const email = typeof emailInput === "string" ? emailInput.trim().toLowerCase() : "";
    const code = typeof codeInput === "string" ? codeInput.trim() : "";
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) || !/^\d{8}$/.test(code)) {
        throw serviceError("Code invalide ou expiré. Demandez un nouveau code.", 400);
    }
    if (typeof newPassword !== "string" || newPassword.length < 8) {
        throw serviceError("Le nouveau mot de passe doit comporter au moins 8 caractères.", 400);
    }

    const user = await User.findOne({ email, is_active: true });
    if (!user) throw serviceError("Code invalide ou expiré. Demandez un nouveau code.", 400);

    const reset = await PasswordReset.findOneAndDelete({
        user: user._id,
        codeHash: hashCode(code),
        expiresAt: { $gt: new Date() },
    });
    if (!reset) throw serviceError("Code invalide ou expiré. Demandez un nouveau code.", 400);

    const password = await bcrypt.hash(newPassword, 12);
    await User.updateOne(
        { _id: user._id },
        { $set: { password }, $inc: { tokenVersion: 1 } }
    );
    await RefreshToken.updateMany(
        { user: user._id, revokedAt: null },
        { $set: { revokedAt: new Date() } }
    );

    return { message: "Mot de passe réinitialisé. Vous pouvez vous connecter." };
}
