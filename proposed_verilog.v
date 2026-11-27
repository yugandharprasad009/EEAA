module full_adder (
    input A, B, Cin,
    output Sum, Cout
);
    assign Sum = A ^ B ^ Cin;
    assign Cout = (A & B) | (B & Cin) | (A & Cin);
endmodule


// =========================
// Generic RCA (NO default)
// =========================
module rca #(parameter N=4) (
    input [N-1:0] A,
    input [N-1:0] B,
    input Cin,
    output [N-1:0] Sum,
    output Cout
);
    wire [N:0] carry;
    assign carry[0] = Cin;

    genvar i;
    generate
        for(i = 0; i < N; i = i + 1) begin : RCA_LOOP
            full_adder FA (
                .A(A[i]),
                .B(B[i]),
                .Cin(carry[i]),
                .Sum(Sum[i]),
                .Cout(carry[i+1])
            );
        end
    endgenerate

    assign Cout = carry[N];
endmodule


// =========================
// Hybrid Approximate Adder
// =========================
module hybrid_approx_adder #(
    parameter WIDTH = 16,
    parameter m = 4,
    parameter n = 4,
    parameter o = 4,
    parameter p = 4
)(
    input [WIDTH-1:0] A,
    input [WIDTH-1:0] B,
    output [WIDTH:0] SUM
);

    wire [WIDTH:0] result;

    // =========================
    // 1. m bits → always 1
    // =========================
    genvar i;
    generate
        for(i = 0; i < m; i = i + 1) begin : CONST_ONE
            assign result[i] = 1'b1;
        end
    endgenerate


    // =========================
    // 2. n bits → OR/XOR alternate
    // =========================
    generate
        for(i = 0; i < n; i = i + 1) begin : APPROX
            if(i % 2 == 0)
                assign result[m+i] = A[m+i] | B[m+i];
            else
                assign result[m+i] = A[m+i] ^ B[m+i];
        end
    endgenerate


    // =========================
    // 3. Lower RCA (o bits)
    // =========================
    wire [o-1:0] sum_o;
    wire carry_o;

    wire cin_o;
    assign cin_o = A[m+n-1] & B[m+n-1]; // simple carry prediction

    rca #(o) RCA_LOWER (
        .A(A[m+n +: o]),
        .B(B[m+n +: o]),
        .Cin(cin_o),
        .Sum(sum_o),
        .Cout(carry_o)
    );

    assign result[m+n +: o] = sum_o;


    // =========================
    // 4. Upper CSA (p bits)
    // =========================
    wire [p-1:0] sum0, sum1;
    wire carry0, carry1;

    // RCA with Cin = 0
    rca #(p) RCA_C0 (
        .A(A[m+n+o +: p]),
        .B(B[m+n+o +: p]),
        .Cin(1'b0),
        .Sum(sum0),
        .Cout(carry0)
    );

    // RCA with Cin = 1
    rca #(p) RCA_C1 (
        .A(A[m+n+o +: p]),
        .B(B[m+n+o +: p]),
        .Cin(1'b1),
        .Sum(sum1),
        .Cout(carry1)
    );

    // Carry Select Logic
    wire [p-1:0] sum_p;
    wire carry_p;

    assign sum_p = (carry_o) ? sum1 : sum0;
    assign carry_p = (carry_o) ? carry1 : carry0;

    assign result[m+n+o +: p] = sum_p;


    // =========================
    // 5. Final carry
    // =========================
    assign result[m+n+o+p] = carry_p;


    // =========================
    // 6. Fill remaining bits (if any)
    // =========================
    generate
        if (m+n+o+p < WIDTH) begin : UNUSED
            assign result[WIDTH-1 : m+n+o+p] = { (WIDTH-(m+n+o+p)){1'b0} };
        end
    endgenerate


    assign SUM = result;

endmodule