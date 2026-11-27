
`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 02/24/2026 05:47:57 PM
// Design Name:
// Module Name: base_file
// Project Name:
// Target Devices:
// Tool Versions:
// Description:
//
// Dependencies:
//
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////


module DSLLA_16bit(
    input  [15:0] A,
    input  [15:0] B,
    output [15:0] SUM
);


    wire [7:0] approx_sum;

    genvar i;
    generate
        for(i=0;i<8;i=i+1)
            assign approx_sum[i] = A[i] | B[i];  
    endgenerate


    wire Cl_pred;
    assign Cl_pred = A[7] & B[7];


    wire [7:0] lsa_sum;
    wire Cl_out;

    RCA LSA (
        .A   (A[15:8]),
        .B   (B[15:8]),
        .Cin (Cl_pred),
        .SUM (lsa_sum),
        .Cout(Cl_out)
    );
   
    assign SUM = {lsa_sum, approx_sum};
     
endmodule

module RCA(
    input  [7:0] A,
    input  [7:0] B,
    input  Cin,
    output [7:0] SUM,
    output Cout
);

    wire c0,c1,c2,c3,c4,c5,c6;
    fulladder fa0(.A(A[0]),.B(B[0]),.Cin(Cin),.SUM(SUM[0]),.Cout(c0));
    fulladder fa1(.A(A[1]),.B(B[1]),.Cin(c0),.SUM(SUM[1]),.Cout(c1));
    fulladder fa2(.A(A[2]),.B(B[2]),.Cin(c1),.SUM(SUM[2]),.Cout(c2));
    fulladder fa3(.A(A[3]),.B(B[3]),.Cin(c2),.SUM(SUM[3]),.Cout(c3));
    fulladder fa4(.A(A[4]),.B(B[4]),.Cin(c3),.SUM(SUM[4]),.Cout(c4));
    fulladder fa5(.A(A[5]),.B(B[5]),.Cin(c4),.SUM(SUM[5]),.Cout(c5));
    fulladder fa6(.A(A[6]),.B(B[6]),.Cin(c5),.SUM(SUM[6]),.Cout(c6));
    fulladder fa7(.A(A[7]),.B(B[7]),.Cin(c6),.SUM(SUM[7]),.Cout(Cout));
endmodule

module fulladder(
    input  A,
    input  B,
    input  Cin,
    output SUM,
    output Cout
    );
   
    assign SUM = A^B^Cin;
    assign Cout =  (A & B) | (B & Cin) | (A & Cin);
   
endmodule
