module led_proc(
    input wire clk,
    input wire rst,
    input wire [2:0] mode_i,  // LED输出模式选择
    output wire [7:0] led_o
);

localparam [2:0] MODE_ON = 3'b000,
                 MODE_OFF = 3'b001,
                 MODE_SHIFT_LEFT = 3'b010,
                 MODE_SHIFT_RIGHT = 3'b011,
                 MODE_ALTERNATE = 3'b100;

wire tick_1s;
reg[7:0] led_i;

clock #(
    .SYS_CLK   	(50_000_000  ),
    .TICK_FREQ 	(1         ))
u_clock_1s(
    .clk    	(clk     ),
    .rst    	(rst     ),
    .tick_o 	(tick_1s  )
);


led_disp u_led_disp(
    .clk   	(clk    ),
    .rst   	(rst    ),
    .led_i 	(led_i  ),
    .led_o 	(led_o  )
);

always @(posedge clk or posedge rst) begin
    if ( rst ) begin
        led_i <= 8'b1111_1111; //初始状态，LED全灭
    end else if (tick_1s) begin
        case (mode_i)
            MODE_ON: led_i <= 8'b0001_0001; // LED灭两个
            MODE_OFF: led_i <= 8'b1011_1011; // LED亮两个
            MODE_SHIFT_LEFT: led_i <= {led_i[6:0], led_i[7]}; // LED左移
            MODE_SHIFT_RIGHT: led_i <= {led_i[0], led_i[7:1]}; // LED右移
            MODE_ALTERNATE: led_i <= (led_i == 8'b1010_1010) ? 8'b0101_0101 : 8'b1010_1010; // LED交替闪烁
        endcase
    end
end
endmodule