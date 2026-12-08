import test from "node:test";
import assert from "node:assert/strict";
import { exportRows } from "../export.js";

test("exports the UTC day when there is no offset", () => {
  assert.deepEqual(exportRows([{ name: "a", at: "2026-03-01T12:00:00Z" }]), ["a,2026-03-01"]);
});
