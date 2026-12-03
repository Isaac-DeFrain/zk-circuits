const assert = require("node:assert/strict");
const test = require("node:test");

const { merkleRoot, poseidon, poseidonTx } = require("./hash");

// circomlib Poseidon(2) test vector for inputs [1, 2]
const POSEIDON_1_2 =
  7853200120776062878684798364095072458815029376092732009249414926327459813530n;

test("poseidon matches the circomlib test vector", () => {
  assert.equal(poseidon(1n, 2n), POSEIDON_1_2);
});

test("poseidon accepts numbers and decimal strings", () => {
  assert.equal(poseidon(1, 2), POSEIDON_1_2);
  assert.equal(poseidon("1", "2"), POSEIDON_1_2);
});

test("poseidon is order-sensitive", () => {
  assert.notEqual(poseidon(2n, 1n), POSEIDON_1_2);
});

test("poseidon tx hash", () => {
  const tx = { from: "me", to: "you", amount: 100 };
  const hash =
    10211773383533959438074259980448445715917658042019648033799625429179653781147n;
  assert.equal(poseidonTx(tx), hash);
});

test("merkleRoot computes merkle root", () => {
  const txs = [
    { from: "a", to: "b", amount: 1 },
    { from: "b", to: "c", amount: 10 },
    { from: "c", to: "d", amount: 100 },
    { from: "d", to: "e", amount: 1000 },
    { from: "e", to: "f", amount: 1 },
    { from: "f", to: "g", amount: 10 },
    { from: "g", to: "h", amount: 100 },
    { from: "h", to: "i", amount: 1000 },
  ];

  const [l0, l1, l2, l3, l4, l5, l6, l7] = txs.map(poseidonTx);
  const expected = poseidon(
    poseidon(poseidon(l0, l1), poseidon(l2, l3)),
    poseidon(poseidon(l4, l5), poseidon(l6, l7)),
  );

  assert.equal(merkleRoot(txs.map(poseidonTx)), expected);
});

test("merkleRoot rejects non-power-of-two leaf counts", () => {
  assert.throws(() => merkleRoot([1n, 2n, 3n]), /power of two/);
});
