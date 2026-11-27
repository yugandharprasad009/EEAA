

module hoaaned_16_rca (
    input  [15:0] A,
    input  [15:0] B,
    output [16:0] SUM
);

//--------------------------------------
// Full Adder Definition
//--------------------------------------

function [1:0] fulladd;
input a,b,cin;
begin
    fulladd[0] = a ^ b ^ cin;                     // sum
    fulladd[1] = (a & b) | (b & cin) | (a & cin); // carry
end
endfunction


//--------------------------------------
// Inaccurate Part (HOAANED)
//--------------------------------------

wire carry_in;

// LSB constant outputs
assign SUM[5:0] = 6'b111111;

// OR operation
assign SUM[6] = A[6] | B[6];

// carry generation
assign carry_in = A[7] & B[7];

// HOAANED MUX logic
wire or_ab;
wire and_prev;

assign or_ab   = A[7] | B[7];
assign and_prev = A[6] & B[6];

assign SUM[7] = (carry_in) ? and_prev : (or_ab | and_prev);


//--------------------------------------
// Accurate Part (Ripple Carry Adder)
//--------------------------------------

wire [8:0] carry;

assign carry[0] = carry_in;

assign {carry[1], SUM[8]}  = fulladd(A[8],  B[8],  carry[0]);
assign {carry[2], SUM[9]}  = fulladd(A[9],  B[9],  carry[1]);
assign {carry[3], SUM[10]}  = fulladd(A[10],  B[10],  carry[2]);
assign {carry[4], SUM[11]}  = fulladd(A[11],  B[11],  carry[3]);
assign {carry[5], SUM[12]} = fulladd(A[12], B[12], carry[4]);
assign {carry[6], SUM[13]} = fulladd(A[13], B[13], carry[5]);
assign {carry[7], SUM[14]} = fulladd(A[14], B[14], carry[6]);
assign {carry[8], SUM[15]} = fulladd(A[15], B[15], carry[7]);


assign SUM[16] = carry[8];

endmodule
   

