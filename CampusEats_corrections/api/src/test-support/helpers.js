import jwt from "jsonwebtoken";
import { once } from "node:events";
import app from "../app.js";

process.env.jwt_SECRET = process.env.jwt_SECRET || "test-secret-for-automated-tests";

export const USER_ID = "507f1f77bcf86cd799439011";
export const OTHER_ID = "507f1f77bcf86cd799439012";
export const SLOT_ID = "507f1f77bcf86cd799439021";
export const DISH_ID = "507f1f77bcf86cd799439031";
export const ORDER_ID = "507f1f77bcf86cd799439041";

/** Promesse « thenable » avec les méthodes de chaînage de Mongoose (populate, sort, skip, limit, select). */
export function query(result, calls = {}) {
    const q = {
        populate() { return q; },
        sort() { return q; },
        select() { return q; },
        skip(value) { calls.skip = value; return q; },
        limit(value) { calls.limit = value; return q; },
        then(resolve, reject) { return Promise.resolve(result).then(resolve, reject); }
    };
    return q;
}

export function tokenFor(role, id = USER_ID) {
    return jwt.sign({ sub: id, role }, process.env.jwt_SECRET, { expiresIn: "5m" });
}

export function fakeUser(role, id = USER_ID) {
    return { _id: id, role, is_active: true };
}

export async function startServer() {
    const server = app.listen(0);
    await once(server, "listening");
    const base = `http://127.0.0.1:${server.address().port}`;

    async function request(method, path, { token, body } = {}) {
        const headers = {};
        if (token) headers.Authorization = `Bearer ${token}`;
        if (body !== undefined) headers["Content-Type"] = "application/json";
        const response = await fetch(base + path, {
            method,
            headers,
            body: body === undefined ? undefined : JSON.stringify(body)
        });
        const text = await response.text();
        let json = null;
        try { json = text ? JSON.parse(text) : null; } catch { /* corps non JSON */ }
        return { status: response.status, body: json };
    }

    return {
        request,
        close: () => new Promise((resolve) => server.close(resolve))
    };
}
