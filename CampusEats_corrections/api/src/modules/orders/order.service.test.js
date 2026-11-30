import assert from "node:assert/strict";
import { test, mock, afterEach } from "node:test";
import Order from "../../models/order.models.js";
import TimeSlot from "../../models/timeSlot.models.js";
import Dish from "../../models/dish.models.js";
import {
    createOrder, updateOrderStatus, cancelStudentOrder, listStaffOrders
} from "./order.service.js";
import { query, USER_ID, OTHER_ID, SLOT_ID, DISH_ID, ORDER_ID } from "../../test-support/helpers.js";

afterEach(() => { mock.restoreAll(); });

const dish = { _id: DISH_ID, name: "Riz au poulet", price: 1500, isAvailable: true };

function stubDishes(list = [dish]) {
    mock.method(Dish, "find", async () => list);
}

test("commande : le total est calculé par le serveur (1500 × 2 = 3000)", async () => {
    let saved;
    stubDishes();
    mock.method(TimeSlot, "findOneAndUpdate", async () => ({ _id: SLOT_ID }));
    mock.method(Order, "create", async (data) => { saved = data; return { _id: ORDER_ID }; });
    mock.method(Order, "findById", () => query({ _id: ORDER_ID, total: saved.total }));

    const order = await createOrder(USER_ID, {
        items: [{ dishId: DISH_ID, quantity: 2 }],
        timeSlotId: SLOT_ID,
        total: 1,            // un total envoyé par le client doit être ignoré
        status: "collected"  // un statut envoyé par le client aussi
    });
    assert.equal(saved.total, 3000);
    assert.equal(saved.status, undefined);
    assert.equal(order.total, 3000);
});

test("commande : la place est réservée par une opération atomique conditionnée à la capacité", async () => {
    let filter; let update;
    stubDishes();
    mock.method(TimeSlot, "findOneAndUpdate", async (f, u) => { filter = f; update = u; return { _id: SLOT_ID }; });
    mock.method(Order, "create", async () => ({ _id: ORDER_ID }));
    mock.method(Order, "findById", () => query({}));

    await createOrder(USER_ID, { items: [{ dishId: DISH_ID, quantity: 1 }], timeSlotId: SLOT_ID });
    assert.equal(filter.isOpen, true);
    assert.ok(filter.$expr, "la condition reserved < capacity doit être dans la requête");
    assert.deepEqual(update, { $inc: { reserved: 1 } });
});

test("commande : créneau complet ou fermé → 409 et aucune commande créée", async () => {
    stubDishes();
    mock.method(TimeSlot, "findOneAndUpdate", async () => null);
    const create = mock.method(Order, "create", async () => ({ _id: ORDER_ID }));

    await assert.rejects(
        createOrder(USER_ID, { items: [{ dishId: DISH_ID, quantity: 1 }], timeSlotId: SLOT_ID }),
        (error) => error.statusCode === 409
    );
    assert.equal(create.mock.callCount(), 0);
});

test("commande : si l'enregistrement échoue, la place réservée est libérée", async () => {
    let compensation;
    stubDishes();
    mock.method(TimeSlot, "findOneAndUpdate", async () => ({ _id: SLOT_ID }));
    mock.method(TimeSlot, "updateOne", async (f, u) => { compensation = { f, u }; });
    mock.method(Order, "create", async () => { throw new Error("panne base"); });

    await assert.rejects(createOrder(USER_ID, { items: [{ dishId: DISH_ID, quantity: 1 }], timeSlotId: SLOT_ID }));
    assert.deepEqual(compensation.u, { $inc: { reserved: -1 } });
});

test("commande : plat indisponible → 400", async () => {
    stubDishes([]);
    await assert.rejects(
        createOrder(USER_ID, { items: [{ dishId: DISH_ID, quantity: 1 }], timeSlotId: SLOT_ID }),
        (error) => error.statusCode === 400
    );
});

test("commande : quantité hors limites (0 ou 21) → 400", async () => {
    stubDishes();
    for (const quantity of [0, 21, 1.5]) {
        await assert.rejects(
            createOrder(USER_ID, { items: [{ dishId: DISH_ID, quantity }], timeSlotId: SLOT_ID }),
            (error) => error.statusCode === 400
        );
    }
});

function orderWithStatus(status) {
    const order = { _id: ORDER_ID, status, student: USER_ID, timeSlot: { _id: SLOT_ID }, save: async () => {} };
    mock.method(Order, "findById", () => query(order));
    return order;
}

test("statut : received → preparing est autorisé", async () => {
    const order = orderWithStatus("received");
    await updateOrderStatus(ORDER_ID, "preparing");
    assert.equal(order.status, "preparing");
});

test("statut : collected → preparing est refusé (409)", async () => {
    orderWithStatus("collected");
    await assert.rejects(updateOrderStatus(ORDER_ID, "preparing"), (error) => error.statusCode === 409);
});

test("statut : on ne peut pas sauter d'étape (received → ready) (409)", async () => {
    orderWithStatus("received");
    await assert.rejects(updateOrderStatus(ORDER_ID, "ready"), (error) => error.statusCode === 409);
});

test("statut : une valeur inconnue → 400", async () => {
    await assert.rejects(updateOrderStatus(ORDER_ID, "received"), (error) => error.statusCode === 400);
    await assert.rejects(updateOrderStatus(ORDER_ID, "n'importe quoi"), (error) => error.statusCode === 400);
});

test("statut : l'annulation par le personnel libère la place du créneau", async () => {
    let released;
    orderWithStatus("preparing");
    mock.method(TimeSlot, "updateOne", async (f, u) => { released = u; });
    await updateOrderStatus(ORDER_ID, "cancelled");
    assert.deepEqual(released, { $inc: { reserved: -1 } });
});

test("annulation étudiant : la recherche inclut l'identifiant de l'étudiant (pas la commande d'un autre)", async () => {
    let filter;
    mock.method(Order, "findOne", (f) => { filter = f; return query(null); });
    await assert.rejects(cancelStudentOrder(OTHER_ID, ORDER_ID), (error) => error.statusCode === 404);
    assert.equal(filter.student, OTHER_ID);
    assert.equal(filter._id, ORDER_ID);
});

test("annulation étudiant : commande prête → refusée (400)", async () => {
    mock.method(Order, "findOne", () => query({ status: "ready", timeSlot: null }));
    await assert.rejects(cancelStudentOrder(USER_ID, ORDER_ID), (error) => error.statusCode === 400);
});

test("annulation étudiant : moins d'une heure avant le créneau → refusée (400)", async () => {
    const soon = new Date(Date.now() + 30 * 60 * 1000);
    const slot = { _id: SLOT_ID, date: new Date(soon.getFullYear(), soon.getMonth(), soon.getDate()), startTime: `${soon.getHours()}h${String(soon.getMinutes()).padStart(2, "0")}` };
    mock.method(Order, "findOne", () => query({ status: "received", timeSlot: slot }));
    await assert.rejects(cancelStudentOrder(USER_ID, ORDER_ID), (error) => error.statusCode === 400);
});

test("annulation étudiant : bien avant le créneau → acceptée et la place est libérée", async () => {
    const later = new Date(Date.now() + 5 * 60 * 60 * 1000);
    const slot = { _id: SLOT_ID, date: new Date(later.getFullYear(), later.getMonth(), later.getDate()), startTime: `${later.getHours()}h${String(later.getMinutes()).padStart(2, "0")}` };
    const order = { status: "received", timeSlot: slot, save: async () => {} };
    let released;
    mock.method(Order, "findOne", () => query(order));
    mock.method(TimeSlot, "updateOne", async (f, u) => { released = u; });
    await cancelStudentOrder(USER_ID, ORDER_ID);
    assert.equal(order.status, "cancelled");
    assert.deepEqual(released, { $inc: { reserved: -1 } });
});

test("liste personnel : filtre par statut et par créneau, valeurs invalides → 400", async () => {
    let filter;
    mock.method(Order, "find", (f) => { filter = f; return query([]); });
    mock.method(Order, "countDocuments", async () => 0);
    await listStaffOrders({ status: "ready", timeSlotId: SLOT_ID });
    assert.equal(filter.status, "ready");
    assert.equal(filter.timeSlot, SLOT_ID);
    await assert.rejects(listStaffOrders({ status: "zzz" }), (error) => error.statusCode === 400);
    await assert.rejects(listStaffOrders({ timeSlotId: "pas-un-id" }), (error) => error.statusCode === 400);
});
