pragma circom 2.2.3;

// computes x^3 + x + 5
template Poly() {
    signal input x;
    signal output out;

    signal y;
    signal z;

    y <== x * x;
    z <== y * x;
    out <== z + x + 5;
}

component main = Poly();
