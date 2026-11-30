import User from "../../models/user.models.js";

let messagingPromise = null;
let messagingOverride = null;

/** Permet aux tests d'injecter un faux service de messagerie. */
export function setMessagingForTests(messaging) {
    messagingOverride = messaging;
    messagingPromise = null;
}

/**
 * Initialise Firebase Admin à la première utilisation.
 * Configuration : FIREBASE_SERVICE_ACCOUNT_JSON (JSON du compte de service sur une ligne)
 * ou GOOGLE_APPLICATION_CREDENTIALS (chemin du fichier). Sans configuration, les notifications
 * sont simplement désactivées : l'API continue de fonctionner.
 */
async function getMessaging() {
    if (messagingOverride) return messagingOverride;
    if (messagingPromise) return messagingPromise;

    messagingPromise = (async () => {
        const json = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
        if (!json && !process.env.GOOGLE_APPLICATION_CREDENTIALS) {
            console.warn("[notifications] Firebase non configuré : notifications push désactivées.");
            return null;
        }
        try {
            const admin = (await import("firebase-admin")).default;
            if (!admin.apps.length) {
                admin.initializeApp({
                    credential: json
                        ? admin.credential.cert(JSON.parse(json))
                        : admin.credential.applicationDefault()
                });
            }
            return admin.messaging();
        } catch (error) {
            console.error("[notifications] Initialisation Firebase impossible :", error.message);
            return null;
        }
    })();
    return messagingPromise;
}

function badRequest(message) {
    const error = new Error(message);
    error.statusCode = 400;
    return error;
}

export async function saveFcmToken(userId, token) {
    if (typeof token !== "string" || token.length < 20 || token.length > 4096) {
        throw badRequest("Jeton de notification invalide.");
    }
    await User.updateOne({ _id: userId }, { $addToSet: { fcmTokens: token } });
}

export async function removeFcmToken(userId, token) {
    if (typeof token !== "string" || !token) {
        throw badRequest("Jeton de notification invalide.");
    }
    await User.updateOne({ _id: userId }, { $pull: { fcmTokens: token } });
}

/**
 * Notifie l'étudiant que sa commande est prête. Ne lève jamais d'erreur :
 * un échec de notification ne doit pas bloquer le changement de statut.
 */
export async function notifyOrderReady(order) {
    try {
        const messaging = await getMessaging();
        if (!messaging) return { sent: 0 };

        const studentId = order.student?._id ?? order.student;
        const student = await User.findById(studentId).select("+fcmTokens");
        const tokens = student?.fcmTokens ?? [];
        if (tokens.length === 0) return { sent: 0 };

        const orderId = (order._id ?? order.id).toString();
        const response = await messaging.sendEachForMulticast({
            tokens,
            notification: {
                title: "Votre repas est prêt !",
                body: "Vous pouvez venir récupérer votre commande à la cantine."
            },
            data: { type: "order_ready", orderId }
        });

        // Nettoyage des jetons devenus invalides
        const invalid = [];
        response.responses.forEach((result, index) => {
            const code = result.error?.code;
            if (!result.success && (code === "messaging/registration-token-not-registered"
                || code === "messaging/invalid-registration-token")) {
                invalid.push(tokens[index]);
            }
        });
        if (invalid.length > 0) {
            await User.updateOne({ _id: studentId }, { $pull: { fcmTokens: { $in: invalid } } });
        }
        return { sent: response.successCount };
    } catch (error) {
        console.error("[notifications] Envoi impossible :", error.message);
        return { sent: 0 };
    }
}

