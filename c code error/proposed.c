
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

// =========================
// 1-bit Full Adder
// =========================
void full_adder(int A, int B, int Cin, int *Sum, int *Cout) {
    *Sum  = A ^ B ^ Cin;
    *Cout = (A & B) | (B & Cin) | (A & Cin);
}

// =========================
// RCA block (FIXED)
// =========================
int rca_block(int A, int B, int bits, int Cin, int *Cout) {
    int sum = 0;
    int carry = Cin;

    for (int i = 0; i < bits; i++) {
        int ai = (A >> i) & 1;
        int bi = (B >> i) & 1;

        int s, c;
        full_adder(ai, bi, carry, &s, &c);

        sum |= (s << i);
        carry = c;
    }

    *Cout = carry;   // carry returned separately
    return sum;      // ONLY sum bits
}

// =========================
// Hybrid Approximate Adder
// =========================
int approximate_existing_adder_new(int A, int B) {

    // ===== PARAMETERS =====
    int m = 4;  // always 1
    int n = 4;  // OR/XOR
    int o = 4;  // RCA lower
    int p = 4;  // RCA upper

    int result = 0;

    // =========================
    // 1. m bits -> always 1
    // =========================
    for (int i = 0; i < m; i++) {
        result |= (1 << i);
    }

    // =========================
    // 2. n bits -> OR/XOR alternate
    // =========================
    for (int i = 0; i < n; i++) {
        int bit = m + i;

        int ai = (A >> bit) & 1;
        int bi = (B >> bit) & 1;

        if (i % 2 == 0)
            result |= ((ai | bi) << bit);
        else
            result |= ((ai ^ bi) << bit);
    }

    // =========================
    // 3. Carry Prediction for o-block
    // =========================
    int k1 = m + n;
    int A9 = (A >> 9) & 1;
    int B9 = (B >> 9) & 1;
    int A8 = (A >> 8) & 1;
    int B8 = (B >> 8) & 1;

    int P12 = A9 ^ B9;
    int G12 = A9 & B9;
    int G02 = A8 & B8;

    int Cl_pred = G12 | (P12 & G02);

    int c_pred1 = ((A >> (k1 - 1)) & 1) & ((B >> (k1 - 1)) & 1);

    int A_o = (A >> k1) & ((1 << o) - 1);
    int B_o = (B >> k1) & ((1 << o) - 1);

    int carry_o;
    int sum_o = rca_block(A_o, B_o, o, c_pred1, &carry_o);

    result |= (sum_o << k1);

    // =========================
    // 4. Upper RCA (NO COLLISION)
    // =========================
    int k2 = k1 + o;

    int A_p = (A >> k2) & ((1 << p) - 1);
    int B_p = (B >> k2) & ((1 << p) - 1);
    int A13 = (A >> 13) & 1;
    int B13 = (B >> 13) & 1;
    int A12 = (A >> 12) & 1;
    int B12 = (B >> 12) & 1;

    int P1 = A13 ^ B13;
    int G1 = A13 & B13;
    int G0 = A12 & B12;

    int Cu_pred = G1 | (P1 & G0);
    int car1 = ((A>>13)&1) & ((B>>13)&1);
    int carry_p;
    int sum_p = rca_block(A_p, B_p, p, carry_o, &carry_p);
int corrected_sum_p = sum_p;

/*if (carry_o != Cu_pred) {
    // lightweight correction (no full RCA)
    
    int b0 = (sum_p >> 0) & 1;
    int b1 = (sum_p >> 1) & 1;

    int nb0 = (~b0) & 1;

    int c0 = nb0 | b1;
    int c1 = b1 | b0;

    corrected_sum_p = (c0 << 0) | (c1 << 1);
}*/

    result |= (sum_p << k2);

    // =========================
    // 5. FINAL CARRY
    // =========================
    result |= (carry_p << (k2 + p));

    return result;
}

// =========================
// MAIN (Error Metrics)
// =========================
int main() {

    long long wrong = 0;
    long long sed = 0;
    double mred = 0.0;

    long int max_error = 0;
    int max_a = 0, max_b = 0;

    for (int i = 0; i < 65536; i++) {
        for (int j = 0; j < 65536; j++) {

            long int z = (long int)i + j;
            long int y = approximate_existing_adder_new(i, j);

            long int diff = llabs(y - z);

            sed += diff;

            if (z != 0) {
                mred += (double)diff / z;
            }

            if (diff != 0) {
                wrong++;
            }

            if (diff > max_error) {
                max_error = diff;
                max_a = i;
                max_b = j;
            }
        }
    }

    long long total = 65536LL * 65536LL;

    double med = (double)sed / total;
    double ert = ((double)wrong / total) * 100.0;

    long long crt = total - wrong;
    double psrt = ((double)crt / total) * 100.0;

    int pmax = 131071;
    double Nmed = med / pmax;
    double Mred = mred / total;

    printf("Total combination : %lld\n", total);
    printf("Total wrong combination : %lld\n", wrong);
    printf("Total correct combination : %lld\n", crt);
    printf("Error rate : %lf\n", ert);
    printf("Pass rate : %lf\n", psrt);
    printf("Total error distance : %lld\n", sed);
    printf("Mean error distance : %lf\n", med);
    printf("Normalized mean error distance : %lf\n", Nmed);
    printf("Mean relative error distance : %lf\n", Mred);

    printf("\nMaximum Error : %ld\n", max_error);
    printf("Occurred at inputs A = %d, B = %d\n", max_a, max_b);
    printf("Exact Sum = %ld\n", (long int)max_a + max_b);
    printf("Approx Sum = %d\n", approximate_existing_adder_new(max_a, max_b));

    return 0;
}
