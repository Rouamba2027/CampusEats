import assert from "node:assert/strict";
import test from "node:test";

import { getCancellationDeadline } from "./cancellation-policy.js";

test("computes the cancellation cutoff from the slot date and start time", () => {
    const slotDate = new Date(2035, 3, 12, 0, 0);
    const deadline = getCancellationDeadline({ date: slotDate, startTime: "11h30" });

    assert.equal(deadline.getFullYear(), 2035);
    assert.equal(deadline.getMonth(), 3);
    assert.equal(deadline.getDate(), 12);
    assert.equal(deadline.getHours(), 10);
    assert.equal(deadline.getMinutes(), 30);
});

test("returns no deadline for a missing date or malformed start time", () => {
    assert.equal(getCancellationDeadline({ startTime: "11h30" }), null);
    assert.equal(getCancellationDeadline({ date: new Date(), startTime: "11:30" }), null);
});
