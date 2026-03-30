module seg_proc(
    input wire          clk,
    input wire          rst,
    input wire [7:0]    dp,
    input wire [31:0]   data_i,
    output wire [7:0]   dula_o,
    output wire [7:0]   wela_o
);

reg [2:0] bits;
reg [3:0] now_data;
reg now_dp;

wire tick_1k;

clock #(
    .CLK_FREQ_I(50_000_000),
    .CLK_FREQ_O(1000)
)u_tick_1k(
    .clk(clk) ,
    .rst(rst) ,
    .tick_o( tick_1k)
);

seg_disp u_seg(
    .clk(clk),
    .rst(rst),
    .tick_1k(tick_1k),
    .dp(now_dp),
    .disp_value_i(now_data),
    .pos_i(bits),
    .dula_o(dula_o),
    .wela_o(wela_o)
);

always @(*) begin
    now_data <= data_i[4 * (7 - bits) +: 4 ];
    now_dp <= dp[7-bits];
end

always @(posedge clk or posedge rst) begin
    if (rst) begin
        bits <= 3'b0;
    end else if (tick_1k) begin
        if (bits == 3'd7) begin
            bits <= 3'd0;
        end else begin
            bits <= bits + 1'b1;
        end
    end
end

endmodule