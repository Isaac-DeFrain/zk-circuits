"use strict";

const fs = require("node:fs");

/**
 * Flatten input arrays for use with Clean circuits.
 * @param {Record<string, unknown>} inputs
 * @returns {Record<string, unknown>}
 */
function flattenInputs(inputs) {
  return Object.fromEntries(
    Object.entries(inputs).flatMap(([key, value]) => flattenValue(key, value)),
  );
}

/**
 * @param {string} key
 * @param {unknown} value
 * @returns {[string, unknown][]}
 */
function flattenValue(key, value) {
  if (Array.isArray(value)) {
    return value.flatMap((item, i) => flattenValue(`${key}[${i}]`, item));
  }
  if (value !== null && typeof value === "object") {
    throw new TypeError(`unsupported nested object at input "${key}"`);
  }
  return [[key, value]];
}

module.exports = { flattenInputs };

if (require.main === module) {
  const [inPath, outPath] = process.argv.slice(2);
  if (!inPath || !outPath) {
    console.error("Usage: node src/inputs.js <in.json> <out.json>");
    process.exit(1);
  }
  const raw = fs.readFileSync(inPath, "utf8");
  const flattened = flattenInputs(JSON.parse(raw));
  fs.writeFileSync(outPath, `${JSON.stringify(flattened, null, 2)}\n`);
}
