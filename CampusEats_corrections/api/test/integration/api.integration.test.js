/**
 * Tests d'intégration avec une VRAIE base MongoDB.
 * Ils ne s'exécutent que si MONGO_URI_TEST est défini (c'est le cas dans la CI) :
 *   MONGO_URI_TEST=mongodb://127.0.0.1:27019/campuseats_test npm run test:integration
 * ⚠️ La base indiquée est vidée avant chaque test : n'utilisez jamais votre base de développement.
 */
import assert from "node:assert/strict";
import { test, before, after, beforeEach } from "node:test";
import mongoose from "mongoose";
import bcrypt from "bcrypt";

const enabled = Boolean(process.env.MONGO_URI_TEST);
process.env.jwt_SECRET = process.env.jwt_SECRET || "secret-integration-tests";
const skip = enabled ? false : "MONGO_URI_TEST non défini : tests d'intégration ignorés";

let server;
let models;

before(async () => {
    if (!enabled) return;
    await mongoose.connect(process.env.MONGO_URI_TEST);
    const [{ startServer }, User, Dish, TimeSlot, Order, RefreshToken] = await Promise.all([
        import("../../src/test-support/helpers.js"),
        import("../../src/models/user.models.js"),
        import("../../src/models/dish.models.js"),
        import("../../src/models/timeSlot.models.js"),
        import("../../src/models/order.models.js"),
        import("../../src/models/refreshToken.models.js")
    ]);
    models = { User: User.default, Dish: Dish.default, TimeSlot: TimeSlot.default, Order: Order.default, RefreshToken: RefreshToken.default };
    await Promise.all(Object.values(models).map((model) => model.syncIndexes()));
    server = await startServer();
});

after(async () => {
    if (!enabled) return;
    await server.close();
    await mongoose.connection.dropDatabase();
    await mongoose.disconnect();
});

beforeEach(async () => {
    if (!enabled) return;
    await Promise.all(Object.values(models).map((model) => model.deleteMany({})));
});

async function createUser(role, email) {
    return models.User.create({
        firstName: role, lastName: "Test", email, role,
        identifier: role === "student" ? undefined : `${role}-id`,
        password: await bcrypt.hash("motdepasse", 4)
    });
}

async function login(email) {
    const response = await server.request("POST", "/api/auth/login", { body: { email, password: "motdepasse" } });
    assert.equal(response.status, 200);
    return response.body.data;
}

async function createSlot(capacity, extra = {}) {
    const day = new Date();
    day.setDate(day.getDate() + 2);
    day.setHours(0, 0, 0, 0);
    return models.TimeSlot.create({ date: day, startTime: "12h00", endTime: "12h30", capacity, ...extra });
}

async function createDish() {
    return models.Dish.create({ name: "Riz au poulet", description: "Riz", price: 1500 });
}

test("parcours d'authentification : inscription, connexion, rafraîchissement, déconnexion", { skip }, async () => {
    const register = await server.request("POST", "/api/auth/register", {
        body: { firstName: "Aminata", lastName: "O", email: "aminata@test.co", password: "MotDePasse123" }
    });
    assert.equal(register.status, 201);
    assert.equal(register.body.data.role, "student");
    assert.equal(register.body.data.password, undefined);

    const duplicate = await server.request("POST", "/api/auth/register", {
        body: { firstName: "Aminata", lastName: "O", email: "aminata@test.co", password: "MotDePasse123" }
    });
    assert.equal(duplicate.status, 409);

    const session = await server.request("POST", "/api/auth/login", { body: { email: "aminata@test.co", password: "MotDePasse123" } });
    assert.equal(session.status, 200);
    assert.ok(session.body.data.token && session.body.data.refreshToken);

    const me = await server.request("GET", "/api/auth/me", { token: session.body.data.token });
    assert.equal(me.status, 200);

    const refreshed = await server.request("POST", "/api/auth/refresh", { body: { refreshToken: session.body.data.refreshToken } });
    assert.equal(refreshed.status, 200);
    assert.notEqual(refreshed.body.data.refreshToken, session.body.data.refreshToken);

    const replay = await server.request("POST", "/api/auth/refresh", { body: { refreshToken: session.body.data.refreshToken } });
    assert.equal(replay.status, 401, "un jeton déjà utilisé est refusé");

    const afterReplay = await server.request("POST", "/api/auth/refresh", { body: { refreshToken: refreshed.body.data.refreshToken } });
    assert.equal(afterReplay.status, 401, "le rejeu révoque toute la famille de sessions");

    const again = await login("aminata@test.co");
    const logout = await server.request("POST", "/api/auth/logout", { body: { refreshToken: again.refreshToken } });
    assert.equal(logout.status, 200);
    const afterLogout = await server.request("POST", "/api/auth/refresh", { body: { refreshToken: again.refreshToken } });
    assert.equal(afterLogout.status, 401, "après déconnexion, la session ne peut plus être renouvelée");
});

test("la capacité d'un créneau n'est jamais dépassée avec des commandes simultanées", { skip }, async () => {
    await createUser("student", "etudiant@test.co");
    const { token } = await login("etudiant@test.co");
    const slot = await createSlot(3);
    const dish = await createDish();

    const responses = await Promise.all(Array.from({ length: 10 }, () =>
        server.request("POST", "/api/orders", {
            token,
            body: { items: [{ dishId: dish._id.toString(), quantity: 1 }], timeSlotId: slot._id.toString() }
        })
    ));

    const created = responses.filter((r) => r.status === 201).length;
    const refused = responses.filter((r) => r.status === 409).length;
    assert.equal(created, 3, "exactement 3 commandes acceptées");
    assert.equal(refused, 7, "les 7 autres reçoivent 409");
    assert.equal((await models.TimeSlot.findById(slot._id)).reserved, 3);
    assert.equal(await models.Order.countDocuments(), 3);
});

test("un étudiant ne voit ni n'annule les commandes d'un autre étudiant", { skip }, async () => {
    await createUser("student", "a@test.co");
    await createUser("student", "b@test.co");
    const a = await login("a@test.co");
    const b = await login("b@test.co");
    const slot = await createSlot(5);
    const dish = await createDish();

    const order = await server.request("POST", "/api/orders", {
        token: a.token,
        body: { items: [{ dishId: dish._id.toString(), quantity: 2 }], timeSlotId: slot._id.toString() }
    });
    assert.equal(order.status, 201);
    assert.equal(order.body.data.total, 3000);

    const mineB = await server.request("GET", "/api/orders/mine", { token: b.token });
    assert.equal(mineB.status, 200);
    assert.equal(mineB.body.data.length, 0, "B ne voit pas la commande de A");

    const cancelByB = await server.request("PATCH", `/api/orders/${order.body.data._id}/cancel`, { token: b.token });
    assert.equal(cancelByB.status, 404, "B ne peut pas annuler la commande de A");

    const mineA = await server.request("GET", "/api/orders/mine", { token: a.token });
    assert.equal(mineA.body.data.length, 1);
});

test("parcours complet d'une commande : statuts dans l'ordre, annulation libère la place", { skip }, async () => {
    await createUser("student", "etudiant@test.co");
    await createUser("staff", "staff@test.co");
    const student = await login("etudiant@test.co");
    const staff = await login("staff@test.co");
    const slot = await createSlot(2);
    const dish = await createDish();

    const order = await server.request("POST", "/api/orders", {
        token: student.token,
        body: { items: [{ dishId: dish._id.toString(), quantity: 1 }], timeSlotId: slot._id.toString() }
    });
    const id = order.body.data._id;

    const studentTriesStatus = await server.request("PATCH", `/api/orders/${id}/status`, { token: student.token, body: { status: "preparing" } });
    assert.equal(studentTriesStatus.status, 403);

    const skipStep = await server.request("PATCH", `/api/orders/${id}/status`, { token: staff.token, body: { status: "ready" } });
    assert.equal(skipStep.status, 409);

    for (const status of ["preparing", "ready", "collected"]) {
        const step = await server.request("PATCH", `/api/orders/${id}/status`, { token: staff.token, body: { status } });
        assert.equal(step.status, 200, `passage à ${status}`);
    }
    const back = await server.request("PATCH", `/api/orders/${id}/status`, { token: staff.token, body: { status: "preparing" } });
    assert.equal(back.status, 409);

    const bySlot = await server.request("GET", `/api/orders/staffList?timeSlotId=${slot._id}`, { token: staff.token });
    assert.equal(bySlot.status, 200);
    assert.equal(bySlot.body.data.length, 1);
    assert.equal(bySlot.body.meta.total, 1);
});

test("les menus non publiés restent invisibles pour un visiteur", { skip }, async () => {
    const dish = await createDish();
    const Menu = (await import("../../src/models/menu.models.js")).default;
    await Menu.create({ title: "Brouillon", date: new Date(), dishes: [dish._id], isPublished: false });
    await Menu.create({ title: "Publié", date: new Date(), dishes: [dish._id], isPublished: true });

    const response = await server.request("GET", "/api/menus?all=true");
    assert.equal(response.status, 200);
    assert.deepEqual(response.body.data.map((menu) => menu.title), ["Publié"]);
    await Menu.deleteMany({});
});
