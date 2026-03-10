module key_proc(
    input wire clk,
    input wire rst,
    input wire [3:0] key_i,
    output reg [2:0] mode,
    output wire [3:0] down,
    output wire [3:0] up
);

localparam [2:0] MODE_NONE = 3'b100;
localparam [2:0] MODE_0 = 3'b000;
localparam [2:0] MODE_1 = 3'b001;
localparam [2:0] MODE_2 = 3'b010;
localparam [2:0] MODE_3 = 3'b011;

wire tick_100;

clock #(
    .SYS_CLK   	(50_000_000  ),
    .TICK_FREQ 	(100         ))
u_clock_key(
    .clk    	(clk     ),
    .rst    	(rst     ),
    .tick_o 	(tick_100  )
);

key_read u_key_read(
    .clk      	(clk       ),
    .rst      	(rst       ),
    .tick_100 	(tick_100  ),
    .key_i    	(key_i     ),
    .up       	(up        ),
    .down     	(down      )
);

always @(posedge clk or posedge rst) begin
    if (rst) begin
        mode <= MODE_NONE;
    end else begin
        // 因为 down 和 up 已经被修改为只存在 1 个系统时钟周期
        // 所以可以直接在这里直接判断，完全同步！
        if (down[0]) mode <= MODE_0;
        if (down[1]) mode <= MODE_1;
        if (down[2]) mode <= MODE_2;
        if (down[3]) mode <= MODE_3;
    end
end

endmodule