`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 26.03.2026 00:06:39
// Design Name: 
// Module Name: random_forest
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


module random_forest(
    input signed [15:0] f0,
    input signed [15:0] f1,
    input signed [15:0] f2,
    input signed [15:0] f3,
    input signed [15:0] f4,
    output result
);

wire t0, t1, t2;

tree1 T0(.f0(f0), .f2(f2), .result(t0));
tree2 T1(.f1(f1), .f2(f2), .f3(f3), .f4(f4), .result(t1));
tree3 T2(.f3(f3), .f4(f4), .result(t2));

// Majority voting
assign result = (t0 + t1 + t2 >= 2);

endmodule
