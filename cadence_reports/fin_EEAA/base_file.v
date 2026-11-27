// =====================================
// FULL ADDER
// =====================================
module full_adder (
    input A, B, Cin,
    output Sum, Cout
);
    assign Sum  = A ^ B ^ Cin;
    assign Cout = (A & B) | (B & Cin) | (A & Cin);
endmodule


// =====================================
// 4-BIT RCA
// =====================================
module rca_4bit (
    input  [3:0] A, B,
    input  Cin,
    output [3:0] Sum,
    output Cout
);
    wire c1, c2, c3;

    full_adder FA0(A[0], B[0], Cin, Sum[0], c1);
    full_adder FA1(A[1], B[1], c1,  Sum[1], c2);
    full_adder FA2(A[2], B[2], c2,  Sum[2], c3);
    full_adder FA3(A[3], B[3], c3,  Sum[3], Cout);
endmodule


// =====================================
// HYBRID APPROX ADDER (CLEAN VERSION)
// =====================================
module hybrid_approx_adder (
    input  [15:0] A, B,
    output [16:0] SUM
);

    wire [3:0] sum0, sum1;
    wire carry0, carry1;
    wire carry_o;
    wire cin_o;

    // =========================
    // LSB APPROX
    // =========================
    assign SUM[0] = 1'b1;
    assign SUM[1] = 1'b1;
    assign SUM[2] = 1'b1;
    assign SUM[3] = 1'b1;

    assign SUM[4] = A[4] | B[4];
    assign SUM[5] = A[5] ^ B[5];
    assign SUM[6] = A[6] | B[6];

    // Half adder
    assign SUM[7] = A[7] ^ B[7];
    assign cin_o  = A[7] & B[7];

    // =========================
    // LOWER RCA
    // =========================
    rca_4bit RCA_LOWER (
        .A(A[11:8]),
        .B(B[11:8]),
        .Cin(cin_o),
        .Sum(SUM[11:8]),
        .Cout(carry_o)
    );

    // =========================
    // UPPER RCA (CSA STYLE)
    // =========================

    // Cin = 0
    rca_4bit RCA_C0 (
        .A(A[15:12]),
        .B(B[15:12]),
        .Cin(1'b0),
        .Sum(sum0),
        .Cout(carry0)
    );

    // Cin = 1
    rca_4bit RCA_C1 (
        .A(A[15:12]),
        .B(B[15:12]),
        .Cin(1'b1),
        .Sum(sum1),
        .Cout(carry1)
    );
wire sel;
assign sel = carry_o;
    // =========================
    // MUX (NO INVERTERS NOW)
    // =========================
    assign SUM[12] = (sel) ? sum1[0] : sum0[0];
    assign SUM[13] = (sel) ? sum1[1] : sum0[1];
    assign SUM[14] = (sel) ? sum1[2] : sum0[2];
    assign SUM[15] = (sel) ? sum1[3] : sum0[3];
    assign SUM[16] = (sel) ? carry1  : carry0;

endmodule
