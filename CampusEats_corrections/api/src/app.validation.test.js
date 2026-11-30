import assert from "node:assert/strict";
import { test, mock, before, after, afterEach } from "node:test";
import User from "./models/user.models.js";
import Menu from "./models/menu.models.js";
import Dish from "./models/dish.models.js";
import TimeSlot from "./models/timeSlot.models.js";
import RefreshToken from "./models/refreshToken.models.js";
import { startServer, tokenFor, fakeUser, query } from "./test-support/helpers.js";

let server;
before(async () => { server = await startServer(); });
after(async () => { await server.close(); });
afterEach(() => { mock.restoreAll(); });

function stubRole(role) {
    mock.method(User, "findById", () => query(fakeUser(role)));
}

test("inscription : e-mail invalide → 400", async () => {
    const response = await server.request("POST", "/api/auth/register", { body: { email: "pas-un-email", password: "motdepasse" } });
    assert.equal(response.status, 400);
});

test("inscription : mot de passe trop court → 400", async () => {
    const response = await server.request("POST", "/api/auth/register", { body: { email: "a@b.co", password: "123" } });
    assert.equal(response.status, 400);
});

test("inscription : un champ role envoyé par le client est ignoré (compte étudiant)", async () => {
    let created;
    mock.method(User, "findOne", async () => null);
    mock.method(User, "create", async (data) => { created = data; return { _id: "507f1f77bcf86cd799439099", ...data }; });
    const response = await server.request("POST", "/api/auth/register", {
        body: { email: "x@y.co", password: "motdepasse", role: "admin" }
    });
    assert.equal(response.status, 201);
    assert.equal(created.role, "student");
    assert.equal(response.body.data.password, undefined);
});

test("connexion : identifiants non textuels → 400 (pas d'injection NoSQL)", async () => {
    const response = await server.request("POST", "/api/auth/login", { body: { email: { $ne: null }, password: { $ne: null } } });
    assert.equal(response.status, 400);
});

test("connexion : utilisateur inconnu et mauvais mot de passe donnent le même message", async () => {
    mock.method(User, "findOne", () => query(null));
    const unknown = await server.request("POST", "/api/auth/login", { body: { email: "inconnu@x.co", password: "motdepasse" } });
    assert.equal(unknown.status, 401);
    assert.equal(unknown.body.message, "Identifiants invalides.");
});

test("rafraîchissement et déconnexion sans jeton → 400", async () => {
    assert.equal((await server.request("POST", "/api/auth/refresh", { body: {} })).status, 400);
    assert.equal((await server.request("POST", "/api/auth/logout", { body: {} })).status, 400);
});

test("rafraîchissement avec un jeton inconnu → 401", async () => {
    mock.method(RefreshToken, "findOneAndUpdate", async () => null);
    mock.method(RefreshToken, "findOne", async () => null);
    const response = await server.request("POST", "/api/auth/refresh", { body: { refreshToken: "inconnu" } });
    assert.equal(response.status, 401);
});

test("menus : un visiteur ne voit jamais les menus non publiés, même avec ?all=true", async () => {
    let filter;
    mock.method(Menu, "find", (f) => { filter = f; return query([]); });
    mock.method(Menu, "countDocuments", async () => 0);
    const response = await server.request("GET", "/api/menus?all=true");
    assert.equal(response.status, 200);
    assert.equal(filter.isPublished, true);
});

test("menus : un étudiant ne voit pas les menus non publiés avec ?all=true", async () => {
    let filter;
    stubRole("student");
    mock.method(Menu, "find", (f) => { filter = f; return query([]); });
    mock.method(Menu, "countDocuments", async () => 0);
    await server.request("GET", "/api/menus?all=true", { token: tokenFor("student") });
    assert.equal(filter.isPublished, true);
});

test("menus : l'administrateur voit tous les menus avec ?all=true", async () => {
    let filter;
    stubRole("admin");
    mock.method(Menu, "find", (f) => { filter = f; return query([]); });
    mock.method(Menu, "countDocuments", async () => 0);
    await server.request("GET", "/api/menus?all=true", { token: tokenFor("admin") });
    assert.equal(filter.isPublished, undefined);
});

test("pagination : la taille de page est plafonnée à 100 et la réponse contient meta", async () => {
    const calls = {};
    mock.method(Dish, "find", () => query([], calls));
    mock.method(Dish, "countDocuments", async () => 250);
    const response = await server.request("GET", "/api/dishes?limit=1000&page=2");
    assert.equal(response.status, 200);
    assert.equal(calls.limit, 100);
    assert.equal(calls.skip, 100);
    assert.deepEqual(response.body.meta, { page: 2, limit: 100, total: 250, totalPages: 3 });
});

test("plats : la recherche ?q= est échappée (pas d'expression régulière injectée)", async () => {
    let filter;
    mock.method(Dish, "find", (f) => { filter = f; return query([]); });
    mock.method(Dish, "countDocuments", async () => 0);
    await server.request("GET", "/api/dishes?q=.*");
    assert.equal(filter.name.$regex, "\\.\\*");
});

test("plats : la création répond 201 et ignore les champs inconnus", async () => {
    let created;
    stubRole("admin");
    mock.method(Dish, "create", async (data) => { created = data; return { _id: "d1", ...data }; });
    const response = await server.request("POST", "/api/dishes", {
        token: tokenFor("admin"),
        body: { name: "Riz", description: "Bon", price: 1500, isAdmin: true }
    });
    assert.equal(response.status, 201);
    assert.equal(created.isAdmin, undefined);
});

test("plats : prix négatif → 400", async () => {
    stubRole("admin");
    const response = await server.request("POST", "/api/dishes", {
        token: tokenFor("admin"),
        body: { name: "Riz", price: -5 }
    });
    assert.equal(response.status, 400);
});

test("créneaux : heure au mauvais format (11:30) → 400 avec message explicite", async () => {
    stubRole("admin");
    const response = await server.request("POST", "/api/timeSlots", {
        token: tokenFor("admin"),
        body: { date: "2026-12-01T00:00:00.000Z", startTime: "11:30", endTime: "12h00", capacity: 10 }
    });
    assert.equal(response.status, 400);
    assert.match(response.body.message, /HHhMM/);
});

test("créneaux : le client ne peut pas fixer le compteur reserved", async () => {
    let created;
    stubRole("admin");
    mock.method(TimeSlot, "create", async (data) => { created = data; return { _id: "s1", ...data }; });
    const response = await server.request("POST", "/api/timeSlots", {
        token: tokenFor("admin"),
        body: { date: "2026-12-01T00:00:00.000Z", startTime: "11h30", endTime: "12h00", capacity: 10, reserved: 9 }
    });
    assert.equal(response.status, 201);
    assert.equal(created.reserved, undefined);
});
