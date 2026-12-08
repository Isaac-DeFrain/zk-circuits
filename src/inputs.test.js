const assert = require("node:assert/strict");
const test = require("node:test");

const { flattenInputs } = require("./inputs");

test("flattenInputs leaves a flat object unchanged", () => {
  const inputs = { a: "1", b: "2" };
  assert.deepEqual(flattenInputs(inputs), inputs);
});

test("flattenInputs expands a one-dimensional array", () => {
  assert.deepEqual(
    flattenInputs({ leaf: "1", pathElements: ["2", "3"], root: "4" }),
    {
      leaf: "1",
      "pathElements[0]": "2",
      "pathElements[1]": "3",
      root: "4",
    },
  );
});

test("flattenInputs expands nested arrays", () => {
  assert.deepEqual(flattenInputs({ matrix: [[1, 2], [3]] }), {
    "matrix[0][0]": 1,
    "matrix[0][1]": 2,
    "matrix[1][0]": 3,
  });
});

test("flattenInputs rejects nested objects", () => {
  assert.throws(
    () => flattenInputs({ tx: { from: "a" } }),
    /unsupported nested object at input "tx"/,
  );
});
