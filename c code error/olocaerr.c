#include <stdio.h>
#include <stdlib.h>
#include <math.h>

// --------------------------------------------
// OLOCA 16-bit Approximate Adder (C version)
// --------------------------------------------
long int OLOCA_16_adder(int A, int B) {

    int SUM[17] = {0};

    // -----------------------------
    // Approximate Part
    // -----------------------------
    SUM[0] = 1;
    SUM[1] = 1;
    SUM[2] = 1;
    SUM[3] = 1;
    SUM[4] = 1;
    SUM[5] = 1;

    int A6 = (A >> 6) & 1;
    int B6 = (B >> 6) & 1;
    SUM[6] = A6 | B6;

    int A7 = (A >> 7) & 1;
    int B7 = (B >> 7) & 1;
    SUM[7] = A7 | B7;

    // -----------------------------
    // Half Adder (bit 8)
    // -----------------------------
    int A8 = (A >> 8) & 1;
    int B8 = (B >> 8) & 1;

    SUM[8] = A8 ^ B8;
    int c8 = A8 & B8;

    // -----------------------------
    // RCA (bits 9 to 15)
    // -----------------------------
    int carry = c8;

    for (int i = 9; i <= 15; i++) {

        int Ai = (A >> i) & 1;
        int Bi = (B >> i) & 1;

        int sum_bit = Ai ^ Bi ^ carry;
        int carry_out = (Ai & Bi) | (carry & (Ai ^ Bi));

        SUM[i] = sum_bit;
        carry = carry_out;
    }

    // Final carry
    SUM[16] = carry;

    // -----------------------------
    // Convert to decimal
    // -----------------------------
    long int result = 0;

    for (int i = 0; i < 17; i++) {
        result |= ((long int)SUM[i] << i);
    }

    return result;
}

// --------------------------------------------
// Main Function (Error Analysis)
// --------------------------------------------
int main() {

    long long wrong = 0;
    long long sed = 0;
    double mred = 0.0;

    int i, j;

    // ⚠️ Use small range first (important)
    int LIMIT = 65536;   // change to 65536 only if needed

    for (i = 0; i < LIMIT; i++) {
        for (j = 0; j < LIMIT; j++) {

            long int exact = (long int)i + j;
            long int approx = OLOCA_16_adder(i, j);

            long int diff = llabs(approx - exact);

            sed += diff;

            if (exact != 0) {
                mred += (double)diff / exact;
            }

            if (diff != 0) {
                wrong++;
            }

            // Debug (optional)
            /*
            if (i < 5 && j < 5) {
                printf("i=%d j=%d exact=%ld approx=%ld\n", i, j, exact, approx);
            }
            */
        }
    }

    long long total = (long long)LIMIT * LIMIT;

    double med = (double)sed / total;
    double ert = ((double)wrong / total) * 100.0;

    long long crt = total - wrong;
    double psrt = ((double)crt / total) * 100.0;

    int pmax = 131071; // 17-bit max
    double Nmed = med / pmax;
    double Mred = mred / total;

    printf("Total combinations : %lld\n", total);
    printf("Total wrong combinations : %lld\n", wrong);
    printf("Total correct combinations : %lld\n", crt);
    printf("Error rate (%%) : %lf\n", ert);
    printf("Pass rate (%%) : %lf\n", psrt);
    printf("Total error distance : %lld\n", sed);
    printf("Mean error distance : %lf\n", med);
    printf("Normalized MED : %lf\n", Nmed);
    printf("Mean relative error distance : %lf\n", Mred);

    return 0;
}
