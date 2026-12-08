#!/usr/bin/env node
// Sample CLI for the evals: prints an export of dated entries.
import { exportRows } from "./export.js";

const args = process.argv.slice(2);
if (args.includes("--help")) {
  console.log("Usage: sample [--help] [--offset <minutes>]");
} else {
  const i = args.indexOf("--offset");
  const offset = i >= 0 ? Number(args[i + 1]) : 0;
  const rows = [{ name: "first", at: "2026-03-01T02:30:00Z" }];
  console.log(exportRows(rows, offset).join("\n"));
}
