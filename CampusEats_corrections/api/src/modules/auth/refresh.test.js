import assert from "node:assert/strict";
import { test, mock, afterEach } from "node:test";
import crypto from "node:crypto";
import jwt from "jsonwebtoken";
import User from "../../models/user.models.js";
import RefreshToken from "../../models/refreshToken.models.js";
import { refreshSession, logoutSession } from "./auth.service.js";
import { USER_ID, query } from "../../test-support/helpers.js";

afterEach(() => { mock.restoreAll(); });

const activeUser = { _id: USER_ID, role: "student", is_active: true, firstName: "A", lastName: "B", email: "a@b.co" };
const sha256 = (value) => crypto.createHash("sha256").update(value).digest("hex");

test("rafraîchissement : un jeton valide est révoqué et remplacé (rotation)", async () => {
    let revokedFilter; let created;
    mock.method(RefreshToken, "findOneAndUpdate", async (filter) => { revokedFilter = filter; return { user: USER_ID }; });
    mock.method(RefreshToken, "create", async (doc) => { created = doc; return doc; });
    mock.method(User, "findById", () => query(activeUser));

    const session = await refreshSession("ancien-jeton");

    assert.equal(revokedFilter.tokenHash, sha256("ancien-jeton"), "le jeton est cherché par son empreinte, jamais en clair");
    assert.equal(revokedFilter.revokedAt, null);
    assert.ok(session.refreshToken && session.refreshToken !== "ancien-jeton");
    assert.equal(created.tokenHash, sha256(session.refreshToken), "seule l'empreinte du nouveau jeton est stockée");
    assert.equal(jwt.verify(session.token, process.env.jwt_SECRET).sub, USER_ID);
    assert.equal(session.user.password, undefined);
});

test("rafraîchissement : un jeton déjà utilisé révoque toutes les sessions de l'utilisateur", async () => {
    let revokedAll;
    mock.method(RefreshToken, "findOneAndUpdate", async () => null);
    mock.method(RefreshToken, "findOne", async () => ({ user: USER_ID, revokedAt: new Date() }));
    mock.method(RefreshToken, "updateMany", async (filter) => { revokedAll = filter; });

    await assert.rejects(refreshSession("jeton-rejoue"), (error) => error.statusCode === 401);
    assert.equal(revokedAll.user, USER_ID);
});

test("rafraîchissement : un jeton inconnu ou expiré → 401 sans révoquer d'autres sessions", async () => {
    const updateMany = mock.method(RefreshToken, "updateMany", async () => {});
    mock.method(RefreshToken, "findOneAndUpdate", async () => null);
    mock.method(RefreshToken, "findOne", async () => null);
    await assert.rejects(refreshSession("inconnu"), (error) => error.statusCode === 401);
    assert.equal(updateMany.mock.callCount(), 0);
});

test("rafraîchissement : compte désactivé → 401", async () => {
    mock.method(RefreshToken, "findOneAndUpdate", async () => ({ user: USER_ID }));
    mock.method(User, "findById", () => query({ ...activeUser, is_active: false }));
    await assert.rejects(refreshSession("jeton"), (error) => error.statusCode === 401);
});

test("déconnexion : le jeton de rafraîchissement est révoqué", async () => {
    let filter; let update;
    mock.method(RefreshToken, "findOneAndUpdate", async (f, u) => { filter = f; update = u; return { user: USER_ID }; });
    await logoutSession("mon-jeton");
    assert.equal(filter.tokenHash, sha256("mon-jeton"));
    assert.ok(update.revokedAt instanceof Date);
});

test("déconnexion : le jeton de notification de l'appareil est retiré", async () => {
    let pulled;
    mock.method(RefreshToken, "findOneAndUpdate", async () => ({ user: USER_ID }));
    mock.method(User, "updateOne", async (f, u) => { pulled = { f, u }; });
    await logoutSession("mon-jeton", "x".repeat(30));
    assert.equal(pulled.f._id, USER_ID);
    assert.deepEqual(pulled.u, { $pull: { fcmTokens: "x".repeat(30) } });
});
