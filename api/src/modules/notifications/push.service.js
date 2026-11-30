import User from "../../models/user.models.js";
import AdminSettings from "../../models/adminSettings.models.js";

let firebaseApp = null;
let messaging = null;
let initAttempted = false;

async function getMessaging() {
  if (initAttempted) return messaging;
  initAttempted = true;

  const serviceAccountJson = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
  const serviceAccountPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;
  if (!serviceAccountJson && !serviceAccountPath) {
    return null;
  }

  try {
    const adminModule = await import("firebase-admin");
    const admin = adminModule.default ?? adminModule;

    if (!admin.apps.length) {
      if (serviceAccountJson) {
        const credentials = JSON.parse(serviceAccountJson);
        firebaseApp = admin.initializeApp({
          credential: admin.credential.cert(credentials),
        });
      } else {
        firebaseApp = admin.initializeApp({
          credential: admin.credential.applicationDefault(),
        });
      }
    } else {
      firebaseApp = admin.app();
    }

    messaging = admin.messaging(firebaseApp);
  } catch (error) {
    console.error("FCM non configuré:", error.message);
    messaging = null;
  }

  return messaging;
}

export async function sendOrderReadyNotification(order) {
  try {
    const settings = await AdminSettings.findById("campuseats");
    if (settings?.notificationsEnabled === false) return;
    const fcm = await getMessaging();
    if (!fcm) return;

    const studentId = order.student?._id || order.student;
    if (!studentId) return;

    const user = await User.findById(studentId).select("fcmTokens");
    const tokens = Array.isArray(user?.fcmTokens) ? user.fcmTokens.filter(Boolean) : [];
    if (tokens.length === 0) return;

    const orderId = order._id?.toString?.() || order.id?.toString?.() || "";
    const response = await fcm.sendEachForMulticast({
      tokens,
      notification: {
        title: "Votre repas est prêt !",
        body: "Votre commande est prête à être récupérée.",
      },
      data: {
        orderId,
        type: "ORDER_READY",
      },
    });

    const invalidTokens = [];
    response.responses.forEach((r, idx) => {
      if (!r.success) {
        const code = r.error?.code || "";
        if (
          code.includes("registration-token-not-registered") ||
          code.includes("invalid-registration-token")
        ) {
          invalidTokens.push(tokens[idx]);
        }
      }
    });

    if (invalidTokens.length > 0) {
      await User.updateOne(
        { _id: studentId },
        { $pull: { fcmTokens: { $in: invalidTokens } } }
      );
    }
  } catch (error) {
    console.error("Erreur envoi notification FCM:", error.message);
  }
}
