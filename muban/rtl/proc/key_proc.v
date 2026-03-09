module key_proc(
    input wire clk,
    input wire rst,
    input wire [3:0] key_i,
    output reg [2:0] mode
);

localparam [2:0] MODE_NONE = 3'b100;
localparam [2:0] MODE_0 = 3'b000;
localparam [2:0] MODE_1 = 3'b001;
localparam [2:0] MODE_2 = 3'b010;
localparam [2:0] MODE_3 = 3'b011;
wire clk_100;
wire [3:0] up , down;
clock u_clock_100(
    .clk     	(clk      ),
    .rst     	(rst      ),
    .clk_in  	(50_000_000   ),
    .clk_out 	(100  ),
    .clk_o   	(clk_100    )
);

key_read u_key_read(
    .clk_100 	(clk_100  ),
    .rst     	(rst      ),
    .key_i   	(key_i    ),
    .up      	(up       ),
    .down    	(down     )
);

always @(posedge clk_100 or posedge rst) begin
    if (rst) begin
        mode <= MODE_NONE;
    end else begin
        if (down[0]) begin
            mode <= MODE_0;
        end else if (down[1]) begin
            mode <= MODE_1;
        end else if (down[2]) begin
            mode <= MODE_2;
        end else if (down[3]) begin
            mode <= MODE_3;
        end else begin
            mode <= mode;
        end
    end
end

endmodule