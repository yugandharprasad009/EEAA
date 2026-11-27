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


    wire [3:0] lsa_sum;
    wire Cl_out;

    RCA LSA (
        .A   (A[11:8]),
        .B   (B[11:8]),
        .Cin (Cl_pred),
        .SUM (lsa_sum),
        .Cout(Cl_out)
    );


    wire P1, G1, G0, Cu_pred;

    assign P1 = A[11] ^ B[11];
    assign G1 = A[11] & B[11];
    assign G0 = A[10] & B[10];
 
    assign Cu_pred = G1 | (P1 & G0);


    wire [3:0] usa_sum;

    RCA  USA (
        .A   (A[15:12]),
        .B   (B[15:12]),
        .Cin (Cu_pred),
        .SUM (usa_sum),
        .Cout()
    );


    reg [3:0] lsa_corrected;
    reg [3:0] usa_corrected;

    always @(*) begin
        lsa_corrected = lsa_sum;
        usa_corrected = usa_sum;

        if (Cu_pred != Cl_out) begin
            if (usa_sum[0] == 1'b0)
                usa_corrected[0] = 1'b1;     
            else
                lsa_corrected = {4{1'b1}};   
        end
    end


    assign SUM = {usa_corrected, lsa_corrected, approx_sum};

endmodule

module RCA(
    input  [3:0] A,
    input  [3:0] B,
    input  Cin,
    output [3:0] SUM,
    output Cout
);

    wire c0,c1,c2;
    fulladder fa0(.A(A[0]),.B(B[0]),.Cin(Cin),.SUM(SUM[0]),.Cout(c0));
    fulladder fa1(.A(A[1]),.B(B[1]),.Cin(c0),.SUM(SUM[1]),.Cout(c1));
    fulladder fa2(.A(A[2]),.B(B[2]),.Cin(c1),.SUM(SUM[2]),.Cout(c2));
    fulladder fa3(.A(A[3]),.B(B[3]),.Cin(c2),.SUM(SUM[3]),.Cout(Cout));
    
endmodule

module fulladder(
    input  A,
    input  B,
    input  Cin,
    output SUM,
    output Cout
    );
    
    assign SUM = A^B^Cin;
    assign Cout = (A & B) | (B & Cin) | (A & Cin);
    
endmodule
