import assert from "node:assert/strict";
import { test, mock, before, after, afterEach } from "node:test";
import User from "./models/user.models.js";
import { startServer, tokenFor, fakeUser, query, ORDER_ID, USER_ID } from "./test-support/helpers.js";

let server;
let currentRole = "student";

before(async () => { server = await startServer(); });
after(async () => { await server.close(); });
afterEach(() => { mock.restoreAll(); });

function stubAuthenticatedUser(role) {
    currentRole = role;
    mock.method(User, "findById", () => query(fakeUser(currentRole)));
}

// [méthode, chemin, rôles autorisés ([] = tout utilisateur connecté)]
const PROTECTED_ROUTES = [
    ["GET", "/api/auth/me", []],
    ["POST", "/api/auth/fcm-token", []],
    ["DELETE", "/api/auth/fcm-token", []],
    ["GET", "/api/dishes/favorites", ["student"]],
    ["PUT", `/api/dishes/${ORDER_ID}/favorite`, ["student"]],
    ["DELETE", `/api/dishes/${ORDER_ID}/favorite`, ["student"]],
    ["POST", "/api/dishes", ["admin"]],
    ["PATCH", `/api/dishes/${ORDER_ID}`, ["admin"]],
    ["POST", "/api/menus", ["admin"]],
    ["PATCH", `/api/menus/${ORDER_ID}/publish`, ["admin"]],
    ["POST", "/api/timeSlots", ["admin"]],
    ["PATCH", `/api/timeSlots/${ORDER_ID}/close`, ["admin"]],
    ["POST", "/api/orders", ["student"]],
    ["GET", "/api/orders/mine", ["student"]],
    ["PATCH", `/api/orders/${ORDER_ID}/cancel`, ["student"]],
    ["GET", "/api/orders/staffList", ["staff", "admin"]],
    ["PATCH", `/api/orders/${ORDER_ID}/status`, ["staff", "admin"]],
    ["GET", "/api/admin/stats", ["admin"]],
    ["GET", "/api/admin/staff", ["admin"]],
    ["POST", "/api/admin/staff", ["admin"]]
];

for (const [method, path, allowed] of PROTECTED_ROUTES) {
    test(`${method} ${path} : 401 sans jeton`, async () => {
        const response = await server.request(method, path);
        assert.equal(response.status, 401);
        assert.equal(response.body.success, false);
    });

    test(`${method} ${path} : 401 avec un jeton falsifié`, async () => {
        const response = await server.request(method, path, { token: "pas.un.jeton" });
        assert.equal(response.status, 401);
    });

    const forbidden = ["student", "staff", "admin"].filter((role) => allowed.length > 0 && !allowed.includes(role));
    for (const role of forbidden) {
        test(`${method} ${path} : 403 pour le rôle ${role}`, async () => {
            stubAuthenticatedUser(role);
            const response = await server.request(method, path, { token: tokenFor(role) });
            assert.equal(response.status, 403);
            assert.equal(response.body.success, false);
        });
    }
}

test("un compte désactivé est refusé (401) même avec un jeton valide", async () => {
    mock.method(User, "findById", () => query({ _id: USER_ID, role: "admin", is_active: false }));
    const response = await server.request("GET", "/api/admin/stats", { token: tokenFor("admin") });
    assert.equal(response.status, 401);
});

test("les routes inconnues répondent 404 au format de l'API", async () => {
    const response = await server.request("GET", "/api/inconnue");
    assert.equal(response.status, 404);
    assert.equal(response.body.success, false);
});
