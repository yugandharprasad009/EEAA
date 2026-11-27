// 1-bit Full Adder
// 1-bit Full Adder
module full_adder(
    input a,
    input b,
    input cin,
    output sum,
    output cout
);

    // Corrected Syntax: Use ^ for XOR, & for AND, | for OR
    assign sum  = a ^ b ^ cin; 

    // Corrected Logic: The majority function (A&B | B&Cin | A&Cin)
    // Your previous version (A|B)&(B|Cin)&(Cin|A) is a different logic gate
    assign cout = (a & b) | (b & cin) | (a & cin);

endmodule

// 16-bit Ripple Carry Adder
module rca16(
    input  [15:0] A,
    input  [15:0] B,
    input  Cin,
    output [15:0] Sum,
    output Cout
);

    wire [14:0] c;

    // Instantiate 16 full adders
    full_adder FA0  (A[0],  B[0],  Cin,  Sum[0],  c[0]);
    full_adder FA1  (A[1],  B[1],  c[0], Sum[1],  c[1]);
    full_adder FA2  (A[2],  B[2],  c[1], Sum[2],  c[2]);
    full_adder FA3  (A[3],  B[3],  c[2], Sum[3],  c[3]);
    full_adder FA4  (A[4],  B[4],  c[3], Sum[4],  c[4]);
    full_adder FA5  (A[5],  B[5],  c[4], Sum[5],  c[5]);
    full_adder FA6  (A[6],  B[6],  c[5], Sum[6],  c[6]);
    full_adder FA7  (A[7],  B[7],  c[6], Sum[7],  c[7]);
    full_adder FA8  (A[8],  B[8],  c[7], Sum[8],  c[8]);
    full_adder FA9  (A[9],  B[9],  c[8], Sum[9],  c[9]);
    full_adder FA10 (A[10], B[10], c[9], Sum[10], c[10]);
    full_adder FA11 (A[11], B[11], c[10],Sum[11], c[11]);
    full_adder FA12 (A[12], B[12], c[11],Sum[12], c[12]);
    full_adder FA13 (A[13], B[13], c[12],Sum[13], c[13]);
    full_adder FA14 (A[14], B[14], c[13],Sum[14], c[14]);
    full_adder FA15 (A[15], B[15], c[14],Sum[15], Cout);

endmodule
