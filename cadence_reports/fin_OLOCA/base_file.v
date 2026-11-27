module half_adder(
    input a,
    input b,
    output sum,
    output carry
);
assign sum = a ^ b;
assign carry = a & b;
endmodule


module full_adder(
    input a,
    input b,
    input cin,
    output sum,
    output cout
);
assign sum = a ^ b ^ cin;
assign cout = (a & b) | (b & cin) | (a & cin);
endmodule


module rca #(parameter N = 7)(
    input [N-1:0] a,
    input [N-1:0] b,
    input cin,
    output [N-1:0] sum,
    output cout
);

wire [N:0] c;
assign c[0] = cin;

genvar i;

generate
for(i=0;i<N;i=i+1)
begin
    full_adder FA(
        .a(a[i]),
        .b(b[i]),
        .cin(c[i]),
        .sum(sum[i]),
        .cout(c[i+1])
    );
end
endgenerate

assign cout = c[N];

endmodule



module OLOCA_16(
    input  [15:0] a,
    input  [15:0] b,
    output [16:0] sum
);



assign sum[0] = 1'b1;   // OR gate
assign sum[1] = 1'b1;   // OR gate

assign sum[2] = 1'b1;
assign sum[3] = 1'b1;
assign sum[4] = 1'b1;
assign sum[5] = 1'b1;
assign sum[6] = a[6] | b[6];
assign sum[7] = a[7] | b[7];




wire c8;

half_adder HA(
    .a(a[8]),
    .b(b[8]),
    .sum(sum[8]),
    .carry(c8)
);



wire [6:0] upper_sum;
wire c_out;

rca #(7) RCA_HIGH(
    .a(a[15:9]),
    .b(b[15:9]),
    .cin(c8),
    .sum(upper_sum),
    .cout(c_out)
);

assign sum[15:9] = upper_sum;
assign sum[16] = c_out;

endmodule


