import assert from "node:assert/strict";
import { once } from "node:events";
import express from "express";
import test from "node:test";

import { authRateLimiter } from "./auth-rate-limiter.js";

test("limits login and registration to 60 requests per IP per 15 minutes", async () => {
    let handledRequests = 0;
    const app = express();
    app.post("/api/auth/login", authRateLimiter, (_req, res) => {
        handledRequests += 1;
        res.sendStatus(204);
    });
    app.post("/api/auth/register", authRateLimiter, (_req, res) => {
        handledRequests += 1;
        res.sendStatus(204);
    });

    const server = app.listen(0, "127.0.0.1");
    await once(server, "listening");

    try {
        const address = server.address();
        assert.ok(address && typeof address !== "string");
        const url = `http://127.0.0.1:${address.port}`;

        for (let attempt = 0; attempt < 60; attempt += 1) {
            const route = attempt % 2 === 0 ? "/api/auth/login" : "/api/auth/register";
            const response = await fetch(`${url}${route}`, { method: "POST" });
            assert.equal(response.status, 204);
        }

        const limitedResponse = await fetch(`${url}/api/auth/login`, { method: "POST" });
        assert.equal(limitedResponse.status, 429);
        assert.deepEqual(await limitedResponse.json(), {
            success: false,
            message: "Trop de tentatives. Veuillez réessayer plus tard.",
        });
        assert.equal(handledRequests, 60);
    } finally {
        server.close();
        await once(server, "close");
    }
});
