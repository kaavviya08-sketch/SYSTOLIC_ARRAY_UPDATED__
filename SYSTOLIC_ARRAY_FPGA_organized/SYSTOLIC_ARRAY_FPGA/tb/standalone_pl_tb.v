`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.12.2026 14:36:10
// Design Name: 
// Module Name: standalone_pl_tb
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

module standalone_pl_tb;

reg clk = 0;
reg btn_reset = 1;
reg btn_start = 0;

wire led_busy;
wire led_done;

always #5 clk = ~clk;

standalone_pl_top #(
.DEBOUNCE_CYCLES(2)
) DUT (
.clk(clk),
.btn_reset(btn_reset),
.btn_start(btn_start),
.led_busy(led_busy),
.led_done(led_done)
);

initial begin

$display("=================================");
$display("Standalone PL Matrix Multiplication");
$display("=================================");

repeat(5) @(negedge clk);
btn_reset = 0;

repeat(5) @(negedge clk);

btn_start = 1;
repeat(5) @(negedge clk);
btn_start = 0;

wait(led_done == 1);
#1;

$display("Captured FPGA wrapper results:");
$display("[%0d %0d]",
DUT.c00, DUT.c01);
$display("[%0d %0d]",
DUT.c10, DUT.c11);

if (DUT.c00 == 19 &&
DUT.c01 == 22 &&
DUT.c10 == 43 &&
DUT.c11 == 50)
$display("PASS: Standalone PL test successful.");
else
$display("FAIL: Incorrect matrix result.");

#20;
$finish;

end

endmodule


