#include <stdio.h>
#include <stdlib.h>
#include <math.h>

// 1-bit full adder
void full_adder(int A, int B, int Cin, int *SUM, int *Cout) {
    *SUM = A ^ B ^ Cin;
    *Cout = (A & B) | (B & Cin) | (A & Cin);
}

// 4-bit Ripple Carry Adder (RCA)
void RCA_4bit(int A, int B, int Cin, int *SUM, int *Cout) {
    int c0, c1, c2;
    int s0, s1, s2, s3;

    full_adder((A >> 0) & 1, (B >> 0) & 1, Cin, &s0, &c0);
    full_adder((A >> 1) & 1, (B >> 1) & 1, c0, &s1, &c1);
    full_adder((A >> 2) & 1, (B >> 2) & 1, c1, &s2, &c2);
    full_adder((A >> 3) & 1, (B >> 3) & 1, c2, &s3, Cout);

    *SUM = (s3 << 3) | (s2 << 2) | (s1 << 1) | s0;
}

// DSLLA 16-bit approximate adder
int approximate_existing_adder_new(int A, int B) {

    // --- Approx part (lower 8 bits) ---
    int approx_sum = (A & 0xFF) | (B & 0xFF);

    // --- Carry prediction ---
    int Cl_pred = ((A >> 7) & 1) & ((B >> 7) & 1);

    // --- LSA (bits 8–11) ---
    int lsa_sum;
    int Cl_out;

    RCA_4bit((A >> 8) & 0xF, (B >> 8) & 0xF, Cl_pred, &lsa_sum, &Cl_out);

    // --- Carry prediction for upper ---
    int A11 = (A >> 11) & 1;
    int B11 = (B >> 11) & 1;
    int A10 = (A >> 10) & 1;
    int B10 = (B >> 10) & 1;

    int P1 = A11 ^ B11;
    int G1 = A11 & B11;
    int G0 = A10 & B10;

    int Cu_pred = G1 | (P1 & G0);

    // --- USA (bits 12–15) ---
    int usa_sum;
    int dummy;

    RCA_4bit((A >> 12) & 0xF, (B >> 12) & 0xF, Cu_pred, &usa_sum, &dummy);

    // --- Correction logic ---
    int lsa_corrected = lsa_sum;
    int usa_corrected = usa_sum;

    if (Cu_pred != Cl_out) {
        if ((usa_sum & 1) == 0) {
            usa_corrected = usa_sum | 1;  // set LSB = 1
        } else {
            lsa_corrected = 0xF;         // set all 1s
        }
    }

    // --- Final 16-bit sum ---
    int result =(dummy<<16) |
        (usa_corrected << 12) |
        (lsa_corrected << 8)  |
        approx_sum;

    return result;
}


// ================= MAIN TEST =================
int main() {

    long long wrong = 0;
    long long sed = 0;
    double mred = 0.0;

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
    printf("error rate : %lf\n", ert);
    printf("pass rate : %lf\n", psrt);
    printf("Total error distance : %lld\n", sed);
    printf("mean error distance : %lf\n", med);
    printf("Normalized mean error distance : %lf\n", Nmed);
    printf("mean relative error distance : %lf\n", Mred);

    return 0;
}
