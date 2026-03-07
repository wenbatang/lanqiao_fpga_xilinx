`timescale 1ns / 1ps

module tb_clock;

reg clk,rst;
wire clk_o;

clock u_clock(
    .clk     	(clk      ),
    .rst     	(rst      ),
    .clk_in  	(100   ),
    .clk_out 	(25  ),
    .clk_o   	(clk_o    )
);

initial begin
    rst <= 0;
    clk <= 0;
    #10
    rst <= 1;
    #50
    rst <= 0;
    #1000
    $finish;
end

always #10 clk = ~clk;


endmodule

