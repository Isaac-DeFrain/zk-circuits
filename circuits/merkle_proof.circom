pragma circom 2.2.3;

include "circomlib/circuits/poseidon.circom";

// swap inputs iff s == 1
template Selector() {
    signal input in[2];
    signal input s;
    signal output out[2];

    // must be boolean
    s * (1 - s) === 0;

    // swap iff s == 1
    out[0] <== (in[1] - in[0]) * s + in[0];
    out[1] <== (in[0] - in[1]) * s + in[1];
}

// computes merkle root from leaf and path elements/indices
// verifies computed root equals provided root
template VerifyMerkleProof(levels) {
    signal input leaf;                  // hash of tx
    signal input pathElements[levels];  // sibling hashes
    signal input pathIndices[levels];   // 0 = left, 1 = right
    signal input root;                  // merkle root

    signal output isValid;              // 1 = valid, 0 = invalid

    component selectors[levels];
    component hashers[levels];

    signal computedPath[levels];

    for (var i = 0; i < levels; i++) {
        selectors[i] = Selector();
        selectors[i].in[0] <== i == 0 ? leaf : computedPath[i - 1];
        selectors[i].in[1] <== pathElements[i];
        selectors[i].s <== pathIndices[i];

        hashers[i] = Poseidon(2);
        hashers[i].inputs[0] <== selectors[i].out[0];
        hashers[i].inputs[1] <== selectors[i].out[1];

        computedPath[i] <== hashers[i].out;
    }

    root === computedPath[levels - 1];
}

component main = VerifyMerkleProof(3);
