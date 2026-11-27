#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>

// Convert decimal to 16-bit binary string
void decimal_to_16bit_binary(int n, char *bin) {
    for (int i = 15; i >= 0; i--) {
        bin[15 - i] = ((n >> i) & 1) + '0';
    }
    bin[16] = '\0';
}

// Convert binary string to decimal (supports up to 17 bits safely)
long int binary_to_decimal(char *bin) {
    return strtol(bin, NULL, 2);
}

// Ripple Carry Adder
void ripple_carry_adder(char *a_bin, char *b_bin, int width, int cin,
                        char *sum_out, int *carry_out) {

    int carry = cin;

    for (int i = width - 1; i >= 0; i--) {
        int a_bit = a_bin[i] - '0';
        int b_bit = b_bin[i] - '0';

        int sum_bit = a_bit ^ b_bit ^ carry;
        carry = (a_bit & b_bit) | (carry & (a_bit ^ b_bit));

        sum_out[i] = sum_bit + '0';
    }

    sum_out[width] = '\0';
    *carry_out = carry;
}

// Approximate Adder (with USA carry included)
long int approximate_existing_adder_new(int A, int B) {

    char A_bin[17], B_bin[17];
    decimal_to_16bit_binary(A, A_bin);
    decimal_to_16bit_binary(B, B_bin);

    // Split parts
    char USA_A[5], LSA_A[5], Approx_A[9];
    char USA_B[5], LSA_B[5], Approx_B[9];

    strncpy(USA_A, A_bin, 4); USA_A[4] = '\0';
    strncpy(LSA_A, A_bin + 4, 4); LSA_A[4] = '\0';
    strncpy(Approx_A, A_bin + 8, 8); Approx_A[8] = '\0';

    strncpy(USA_B, B_bin, 4); USA_B[4] = '\0';
    strncpy(LSA_B, B_bin + 4, 4); LSA_B[4] = '\0';
    strncpy(Approx_B, B_bin + 8, 8); Approx_B[8] = '\0';

    // Carry predictor
    int C_predict_1 = (Approx_A[0] - '0') & (Approx_B[0] - '0');

    // LSA
    char LSA_sum[5];
    int Carry_out_LSA;
    ripple_carry_adder(LSA_A, LSA_B, 4, C_predict_1, LSA_sum, &Carry_out_LSA);

    // USA
    char USA_sum[5];
    int Carry_out_USA;
    ripple_carry_adder(USA_A, USA_B, 4, Carry_out_LSA, USA_sum, &Carry_out_USA);

    // Approximate OR logic
    char Approx_sum[9];
    for (int i = 0; i < 8; i++) {
        int bit = (Approx_A[i] - '0') | (Approx_B[i] - '0');
        Approx_sum[i] = bit + '0';
    }
    Approx_sum[8] = '\0';

    // Final result (17-bit: carry + 16-bit sum)
    char final_bin[18];

    final_bin[0] = Carry_out_USA + '0';
    final_bin[1] = '\0';

    strcat(final_bin, USA_sum);
    strcat(final_bin, LSA_sum);
    strcat(final_bin, Approx_sum);

    return binary_to_decimal(final_bin);
}

int main() {

    long long wrong = 0;
    double sed = 0;
    double mred = 0;

    int i, j;

    for (i = 0; i < 65536; i++) {
        for (j = 0; j < 65536; j++) {

            long int z = (long int)i + j;
            long int y = approximate_existing_adder_new(i, j);

            long int diff = llabs(y - z);

            sed += diff;

            if (z != 0) {
                double red = (double)diff / z;
                mred += red;
            }

            if (diff != 0) {
                wrong++;
            }
        }
    }

    long long total = (long long)i * (long long)j;

    double med = sed / total;
    double ert = ((double)wrong / total) * 100;

    long long crt = total - wrong;
    double psrt = ((double)crt / total) * 100;

    int pmax = 131071; // max 17-bit value
    double Nmed = med / pmax;
    double Mred = mred / total;

    printf("Total combination : %lld\n", total);
    printf("Total wrong combination : %lld\n", wrong);
    printf("Total correct combination : %lld\n", crt);
    printf("Error rate : %f\n", ert);
    printf("Pass rate : %f\n", psrt);
    printf("Total error distance : %f\n", sed);
    printf("Mean error distance : %f\n", med);
    printf("Normalized mean error distance : %f\n", Nmed);
    printf("Mean relative error distance : %f\n", Mred);

    return 0;
}
