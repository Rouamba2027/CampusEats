import assert from "node:assert/strict";
import { test, mock, afterEach } from "node:test";
import User from "../../models/user.models.js";
import { notifyOrderReady, saveFcmToken, setMessagingForTests } from "./notification.service.js";
import { USER_ID, ORDER_ID, query } from "../../test-support/helpers.js";

afterEach(() => {
    mock.restoreAll();
    setMessagingForTests(null);
});

const order = { _id: ORDER_ID, student: USER_ID };
const TOKEN_A = "a".repeat(40);
const TOKEN_B = "b".repeat(40);

test("notification : envoie « commande prête » avec l'identifiant de commande à tous les appareils", async () => {
    let message;
    mock.method(User, "findById", () => query({ fcmTokens: [TOKEN_A, TOKEN_B] }));
    setMessagingForTests({
        sendEachForMulticast: async (m) => { message = m; return { successCount: 2, responses: [{ success: true }, { success: true }] }; }
    });

    const result = await notifyOrderReady(order);
    assert.equal(result.sent, 2);
    assert.deepEqual(message.tokens, [TOKEN_A, TOKEN_B]);
    assert.equal(message.data.type, "order_ready");
    assert.equal(message.data.orderId, ORDER_ID);
});

test("notification : les jetons invalides sont supprimés de la base", async () => {
    let pulled;
    mock.method(User, "findById", () => query({ fcmTokens: [TOKEN_A, TOKEN_B] }));
    mock.method(User, "updateOne", async (f, u) => { pulled = u; });
    setMessagingForTests({
        sendEachForMulticast: async () => ({
            successCount: 1,
            responses: [{ success: true }, { success: false, error: { code: "messaging/registration-token-not-registered" } }]
        })
    });

    await notifyOrderReady(order);
    assert.deepEqual(pulled, { $pull: { fcmTokens: { $in: [TOKEN_B] } } });
});

test("notification : sans jeton d'appareil, rien n'est envoyé", async () => {
    const send = mock.fn(async () => ({ successCount: 0, responses: [] }));
    mock.method(User, "findById", () => query({ fcmTokens: [] }));
    setMessagingForTests({ sendEachForMulticast: send });
    const result = await notifyOrderReady(order);
    assert.equal(result.sent, 0);
    assert.equal(send.mock.callCount(), 0);
});

test("notification : une panne Firebase ne fait jamais échouer l'appelant", async () => {
    mock.method(User, "findById", () => query({ fcmTokens: [TOKEN_A] }));
    setMessagingForTests({ sendEachForMulticast: async () => { throw new Error("Firebase indisponible"); } });
    const result = await notifyOrderReady(order);
    assert.equal(result.sent, 0);
});

test("notification : Firebase non configuré → désactivé sans erreur", async () => {
    delete process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
    delete process.env.GOOGLE_APPLICATION_CREDENTIALS;
    mock.method(console, "warn", () => {});
    const result = await notifyOrderReady(order);
    assert.equal(result.sent, 0);
});

test("jeton d'appareil : une valeur trop courte ou non textuelle est refusée (400)", async () => {
    await assert.rejects(saveFcmToken(USER_ID, "court"), (error) => error.statusCode === 400);
    await assert.rejects(saveFcmToken(USER_ID, { $ne: 1 }), (error) => error.statusCode === 400);
});

test("jeton d'appareil : enregistré sans doublon ($addToSet)", async () => {
    let update;
    mock.method(User, "updateOne", async (f, u) => { update = u; });
    await saveFcmToken(USER_ID, TOKEN_A);
    assert.deepEqual(update, { $addToSet: { fcmTokens: TOKEN_A } });
});
