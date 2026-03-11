module top(
    input wire          clk,
    input wire          rst,
    input wire [3:0]    key_i,
    output wire [7:0]   led_o,
    output wire [7:0]   dula_o,
    output wire [7:0]   wela_o 
);

localparam [1:0] START = 2'b00 , PULSE = 2'b01 , STOP = 2'b10;

wire [3:0] key_down;
wire [1:0] state;

key_proc u_key_top(
    .clk(clk),
    .rst(rst),
    .key_i(key_i),
    .down_o(key_down)
);

led_proc u_led_top(
    .clk(clk),
    .rst(rst),
    .state_i(state),    // 决定led输出模式
    .led_o(led_o)
);

//第一个计数器
wire [7:0] counter1_byte;
wire counter1_add_en;

counter u_counter1(
    .clk(clk),
    .rst(rst),
    .add_en(counter1_add_en),
    .bcd_o_o(counter1_byte[3:0]),        // 个位
    .bcd_t_o(counter1_byte[7:4])         // 十位
);

//第二个计数器
wire [7:0] counter2_byte;
wire counter2_add_en;

counter u_counter2(
    .clk(clk),
    .rst(rst),
    .add_en(counter2_add_en),
    .bcd_o_o(counter2_byte[3:0]),        // 个位
    .bcd_t_o(counter2_byte[7:4])         // 十位
);

// 20s计时�?
wire complete;
wire busy;
wire [7:0] timer_byte;
timer #(
    .END_TO_TIME(20)
)u_timer_20(
    .clk(clk),
    .rst(rst),
    .start(key_down[2]),
    .stop(key_down[2]),
    .state_o(state),        
    .complete(complete),
    .busy(busy),
    .end_bcd_o_o(timer_byte[3:0]),
    .end_bcd_t_o(timer_byte[7:4])
);

assign counter1_add_en = busy && key_down[0];
assign counter2_add_en = busy && key_down[1];

seg_proc u_seg_top(
    .clk(clk),
    .rst(rst),
    .data_i({timer_byte,4'd10,counter1_byte,4'd11,counter2_byte}),
    .dp( 8'h00),
    .dula_o( dula_o),
    .wela_o( wela_o)   
);

endmodule