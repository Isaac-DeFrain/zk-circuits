pragma circom 2.2.3;

template SumProduct() {
    
    // Declaration of signals
    signal input a;
    signal input b;

    signal output sum;
    signal output product;

    // Constraints
    sum <== a + b;
    product <== a * b;
}

component main = SumProduct();

// snarkjs powersoftau new bn128 10 outputs/pot10_0000.ptau
// snarkjs powersoftau contribute outputs/pot10_0000.ptau outputs/pot10_0001.ptau --name="first" -e="random"
// snarkjs powersoftau prepare phase2 outputs/pot10_0001.ptau outputs/pot10.ptau