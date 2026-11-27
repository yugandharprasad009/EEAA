`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/10/2026 07:31:28 PM
// Design Name: 
// Module Name: tb_file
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


`timescale 1ns/1ps

module tb_hybrid_approx_adder;

    parameter WIDTH = 16;

    reg  [WIDTH-1:0] A, B;
    wire [WIDTH:0] SUM;

    // DUT instantiation
    hybrid_approx_adder #(
        .WIDTH(16),
        .m(4),
        .n(4),
        .o(4),
        .p(4)
    ) DUT (
        .A(A),
        .B(B),
        .SUM(SUM)
    );

    // Exact result for comparison
    reg [WIDTH:0] EXACT;

    integer i;

    initial begin
        $display("===============================================");
        $display("   A        B        APPROX_SUM     EXACT_SUM");
        $display("===============================================");

        // --------------------------
        // Directed Test Cases
        // --------------------------
        A = 16'h0000; B = 16'h0000; 
        print_result();
        #10;

        A = 16'hFFFF; B = 16'h0001; 
        print_result();
        #10;

        A = 16'h1234; B = 16'h4321; 
        print_result();
        #10;

        A = 16'hAAAA; B = 16'h5555; 
        print_result();
        #10;
        
        A = 16'h0F0F; B = 16'hF0F0; #10;
        print_result();
        #10;

        // --------------------------
        // Random Test Cases
        // --------------------------
        for(i = 0; i < 20; i = i + 1) begin
            A = $random;
            B = $random;
           
            print_result();
            #10;
        end

        $display("===============================================");
        $finish;
    end

    // Task to print results
    task print_result;
    begin
        EXACT = A + B;
        $display("%h   %h   %h   %h", A, B, SUM, EXACT);
    end
    endtask

endmodule
