module uart #(
    parameter CLK_FREQ = 50_000_000,
    parameter BAUD_RATE = 9600 
)(
    input wire          clk,
    input wire          rst,

    input wire [7:0]    tx_data,
    input wire          tx_start,

    output reg          tx_o,
    output reg          tx_busy
);

localparam [27:0] CLK_DIV = CLK_FREQ / BAUD_RATE;
reg [27:0] cnt;
reg [3:0] tx_bit_cnt; 
reg [9:0] tx_data_reg;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        tx_o <= 1'b1;
        tx_busy <= 1'b0;
        cnt <= 28'd0;
        tx_bit_cnt <= 4'd0;
        tx_data_reg <= 10'd0;
    end else begin
        if (tx_start && !tx_busy) begin
            tx_busy <= 1'b1;
            tx_data_reg <= {1'b1 , tx_data , 1'b0};
            tx_bit_cnt <= 4'd0;
            cnt <= 28'd0;
        end else if (tx_busy) begin
            if (cnt >= CLK_DIV -1) begin
                tx_data_reg <= {tx_data_reg[0] , tx_data_reg[9:1]};
                cnt <= 28'd0;
                tx_o <= tx_data_reg [0];
                if (tx_bit_cnt == 4'd9) begin
                    tx_busy <= 1'b0;
                end else begin
                    tx_bit_cnt <= tx_bit_cnt + 1'b1;
                end
            end else begin
                cnt <= cnt + 1'b1;
            end
        end
    end
end


endmodule