module led_proc(
    input wire clk,
    input wire rst,
    input wire [2:0] mode_i,  // LED输出模式选择
    output wire [7:0] led_o
);

localparam [2:0] MODE_OFF = 3'b000,
                 MODE_BLINK = 3'b001,
                 MODE_SHIFT_LEFT = 3'b010,
                 MODE_SHIFT_RIGHT = 3'b011,
                 MODE_ALTERNATE = 3'b100;

wire clk_1s;
reg[7:0] led_i;

clock u_clock_led(
    .clk     	(clk      ),
    .rst     	(rst      ),
    .clk_in  	(50_000_000   ),
    .clk_out 	(1  ),
    .clk_o   	(clk_1s    )
);

led_disp u_led_disp(
    .clk   	(clk    ),
    .rst   	(rst    ),
    .led_i 	(led_i  ),
    .led_o 	(led_o  )
);

always @(posedge clk_1s or posedge rst) begin
    if ( rst ) begin
        led_i <= 8'b1111_1111; //初始状态，LED全灭
    end else begin
        case (mode_i)
            MODE_OFF: led_i <= 8'b1111_1111; // LED全灭
            MODE_BLINK: led_i <= (led_i == 8'b1111_1111) ? 8'b0000_0000 : 8'b1111_1111; // LED闪烁
            MODE_SHIFT_LEFT: led_i <= {led_i[6:0], led_i[7]}; // LED左移
            MODE_SHIFT_RIGHT: led_i <= {led_i[0], led_i[7:1]}; // LED右移
            MODE_ALTERNATE: led_i <= (led_i == 8'b1010_1010) ? 8'b0101_0101 : 8'b1010_1010; // LED交替闪烁
        endcase
    end
end
endmodule