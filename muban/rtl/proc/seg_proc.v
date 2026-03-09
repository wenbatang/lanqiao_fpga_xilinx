module seg_proc(
    input wire clk,
    input wire rst,
    input wire [31:0] data_i,
    input wire [7:0] dp,
    output wire [7:0] dula,
    output wire [7:0] wela   
);

wire clk_1k;
reg [2:0] bits;
reg [3:0] now_num;
reg now_dp;

clock u_clock_1k(
    .clk     	(clk      ),
    .rst     	(rst      ),
    .clk_in  	(50_000_000   ),
    .clk_out 	(1_000  ),
    .clk_o   	(clk_1k    )
);

always @(*) begin
    now_dp <= dp[7-bits];
    now_num <= data_i[4*(7-bits) +: 4];
    
end

seg_disp u_seg_disp(
    .clk_1k 	(clk_1k  ),
    .rst    	(rst     ),
    .dp     	(now_dp      ),
    .data   	(now_num    ),
    .pos_i  	(bits   ),
    .disp   	(dula    ),
    .pos_o  	(wela   )
);

always @(posedge clk_1k or posedge rst) begin
    if (rst) begin
        bits <= 3'b0;
    end else begin
        bits <= bits + 3'b1;
    end
end

endmodule