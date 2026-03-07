module seg_proc(
    input               clk,
    input               rst_n,
    input       [31:0]  seg_number_i,
    input       [7:0]   dp ,
    output      [7:0]   dula,
    output      [7:0]   wela
    );

    wire       clk_1k;
    reg [2:0] now_pos;
    reg [3:0] now_num;
    reg       now_dp;

    freq_divider #(
        .WIDTH(32)
    )u_freq_1k (
        .clk(clk),
        .rst_n(rst_n),
        .clk_base(50_000_000),
        .clk_div(1_000),
        .clk_out(clk_1k)  
    );

    always @(*) begin
        now_num <= seg_number_i[4*(3'd7 - now_pos) +: 4];
        now_dp <= dp[3'd7 - now_pos];
    end    
    
    seg_driver u_seg_driver(
        .digit_i  	(now_num   ),
        .rst_n    	(rst_n     ),
        .en_dp    	(now_dp     ),
        .pos_i    	(now_pos     ),
        .pos_sel  	(wela   ),
        .seg_data 	(dula  )
    );

    // åŠ¨æ?æ‰«æ?
    always @(posedge clk_1k or negedge rst_n) begin
        if (~rst_n) begin
            now_pos <= 3'b0;
        end else begin
            now_pos <= now_pos + 3'b1;
        end
    end
endmodule