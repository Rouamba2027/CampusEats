import test from "node:test";
import assert from "node:assert/strict";
import { errorHandler } from "./errorHandler.js";

function createRes() {
  return {
    statusCode: 200,
    body: null,
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(payload) {
      this.body = payload;
      return this;
    },
  };
}

test("errorHandler returns 409 for duplicate key errors", () => {
  const original = console.error;
  console.error = () => {};
  try {
    const res = createRes();
    errorHandler({ code: 11000 }, {}, res, () => {});
    assert.equal(res.statusCode, 409);
    assert.equal(res.body.success, false);
  } finally {
    console.error = original;
  }
});

test("errorHandler returns provided status and message", () => {
  const original = console.error;
  console.error = () => {};
  try {
    const res = createRes();
    errorHandler({ statusCode: 400, message: "Bad request" }, {}, res, () => {});
    assert.equal(res.statusCode, 400);
    assert.deepEqual(res.body, { success: false, message: "Bad request" });
  } finally {
    console.error = original;
  }
});
