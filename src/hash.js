const poseidonLite = require("poseidon-lite");

const { poseidon2 } = poseidonLite;

const MAX_POSEIDON_INPUTS = 16;
const MAX_STRING_BYTES = 31; // keeps the encoded value below the BN254 field modulus

/**
 * Poseidon hash of two field elements, matching circomlib's `Poseidon(2)`.
 * @param {bigint | number | string} left
 * @param {bigint | number | string} right
 * @returns {bigint} field element
 */
function poseidon(left, right) {
  return poseidon2([left, right]);
}

/**
 * Encode a tx key or value as a field element.
 * Strings are read as big-endian UTF-8 bytes.
 * @param {bigint | number | string} value
 * @returns {bigint}
 */
function toFieldElement(value) {
  if (typeof value === "bigint") {
    return value;
  }
  if (typeof value === "number") {
    if (!Number.isSafeInteger(value) || value < 0) {
      throw new RangeError(
        `tx number must be a non-negative safe integer: ${value}`,
      );
    }
    return BigInt(value);
  }
  if (typeof value === "string") {
    const bytes = Buffer.from(value, "utf8");
    if (bytes.length > MAX_STRING_BYTES) {
      throw new RangeError(
        `tx string exceeds ${MAX_STRING_BYTES} bytes: "${value}"`,
      );
    }
    return bytes.length === 0 ? 0n : BigInt(`0x${bytes.toString("hex")}`);
  }
  throw new TypeError(`unsupported tx field type: ${typeof value}`);
}

/**
 * Flatten a tx into [key1, value1, key2, value2, ...] field elements.
 * Keys are sorted so the hash does not depend on property order.
 * @param {Record<string, bigint | number | string>} tx
 * @returns {bigint[]}
 */
function txToFieldElements(tx) {
  return Object.keys(tx)
    .sort()
    .flatMap((key) => [toFieldElement(key), toFieldElement(tx[key])]);
}

/**
 * Poseidon hash of a tx object's key-value pairs.
 * @param {Record<string, bigint | number | string>} tx transaction
 * @returns {bigint} field element
 */
function poseidonTx(tx) {
  const inputs = txToFieldElements(tx);
  if (inputs.length === 0 || inputs.length > MAX_POSEIDON_INPUTS) {
    throw new RangeError(
      `tx must have 1-${MAX_POSEIDON_INPUTS / 2} fields, got ${inputs.length / 2}`,
    );
  }
  return poseidonLite[`poseidon${inputs.length}`](inputs);
}

/**
 * Merkle root of leaves, hashing each pair with poseidon(left, right).
 * Matches `MerkleProof` in circuits/merkle_proof.circom.
 * @param {bigint[]} leaves leaf hashes; count must be a power of two
 * @returns {bigint} root field element
 */
function merkleRoot(leaves) {
  const count = leaves.length;
  if (count === 0 || (count & (count - 1)) !== 0) {
    throw new RangeError(`leaf count must be a power of two, got ${count}`);
  }

  let level = leaves;
  while (level.length > 1) {
    const parents = [];
    for (let i = 0; i < level.length; i += 2) {
      parents.push(poseidon(level[i], level[i + 1]));
    }
    level = parents;
  }
  return level[0];
}

module.exports = {
  merkleRoot,
  poseidon,
  poseidonTx,
};
