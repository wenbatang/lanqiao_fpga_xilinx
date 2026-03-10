module seg_proc(
    input wire clk,
    input wire rst,
    input wire [31:0] data_i,
    input wire [7:0] dp,
    output wire [7:0] dula,
    output wire [7:0] wela   
);

wire tick_1k;
reg [2:0] bits;
reg [3:0] now_num;
reg now_dp;


clock #(
    .SYS_CLK   	(50_000_000  ),
    .TICK_FREQ 	(1_000         ))
u_clock(
    .clk    	(clk     ),
    .rst    	(rst     ),
    .tick_o 	(tick_1k  )
);


always @(*) begin
    now_dp <= dp[7-bits];
    now_num <= data_i[4*(7-bits) +: 4];
    
end

// output declaration of module seg_disp
reg [7:0] disp;
reg [7:0] pos_o;

seg_disp u_seg_disp(
    .clk     	(clk      ),
    .rst     	(rst      ),
    .tick_1k 	(tick_1k  ),
    .dp      	(dp       ),
    .data    	(data     ),
    .pos_i   	(pos_i    ),
    .disp    	(disp     ),
    .pos_o   	(pos_o    )
);


always @(posedge clk or posedge rst) begin
    if (rst) begin
        bits <= 3'd0;
    end else if (tick_1k) begin
        if (bits == 3'd7) begin
            bits <= 3'd0;
        end else begin
            bits <= bits + 1'b1;
        end
    end
end

endmodule