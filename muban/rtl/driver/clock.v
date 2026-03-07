module clock(
    input wire clk,
    input wire rst,
    input wire [31:0] clk_in,       //输入时钟频率
    input wire [31:0] clk_out,      //输出时钟频率
    output reg clk_o
);

reg [31:0] clk_cnt;
wire [31:0] limit;

assign limit = clk_in / (2 * clk_out);

always @(posedge clk or posedge rst) begin
    if (rst) begin
        clk_o <= 1'b0;
        clk_cnt <= 32'b0;
    end else begin
        if (clk_cnt >= limit - 32'b1) begin
            clk_o <= ~clk_o;
            clk_cnt <= 32'b0;
        end else begin
            clk_cnt <= clk_cnt + 1;
        end
    end
end


endmodule
