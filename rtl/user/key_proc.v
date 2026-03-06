module key_proc(
    input               clk,
    input               rst_n,
    input       [3:0]   key_i,
    output reg  [2:0]   mode
);

wire        clk_100; //100Hz
wire [3:0]  down;
wire [3:0]  up;


freq_divider #(
    .WIDTH 	(32  ))
u_freq_key_100(
    .clk      	(clk       ),
    .rst_n    	(rst_n     ),
    .clk_base 	(50_000_000  ),
    .clk_div  	(100  ),
    .clk_out  	(clk_100   )
);

key_driver u_key_driver(
    .clk_100 	(clk_100  ),
    .rst_n   	(rst_n    ),
    .key_i   	(key_i    ),
    .down    	(down     ),
    .up      	(up       )
);

always @(posedge clk_100 or negedge rst_n) begin
    if (~rst_n) begin
        mode <= 3'b100;
    end else begin
        if (down[0]) begin
            mode <= 3'b000;
        end else if (down[1]) begin
            mode <= 3'b001;
        end else if (down[2]) begin
            mode <= 3'b010;
        end else if (down[3]) begin
            mode <= 3'b011;
        end else begin
            mode <= mode;
        end
    end
end

endmodule