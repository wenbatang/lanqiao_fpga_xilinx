module clock#(
    parameter SYS_CLK = 50_000_000,
    parameter TICK_FREQ = 100
)(
    input wire clk,
    input wire rst,
    output reg tick_o
);

localparam CLK_DIV = SYS_CLK / TICK_FREQ;
reg [31:0] clk_cnt;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        clk_cnt <= 32'd0;
        tick_o <= 1'b0;
    end else begin
        if (clk_cnt >= CLK_DIV - 1) begin
            tick_o <= 1'b1;
            clk_cnt <= 32'd0;
        end else begin
            tick_o <= 1'b0;
            clk_cnt <= clk_cnt + 1'b1;
        end
    end
end
endmodule
