module led_proc(
    input wire clk,
    input wire rst,
    input wire state_i,    // 决定led输出模式
    output wire [7:0] led_o
);

localparam  START = 1'b0 , STOP = 1'd1;

reg tick_en;
reg [7:0] led_i;
wire tick;

clock #(
    .CLK_FREQ_I(50_000_000),
    .CLK_FREQ_O(10)
)u_tick_1k(
    .clk(clk) ,
    .rst(rst) ,
    .tick_o( tick)
);

led_disp u_led(
     .clk(clk),
     .rst(rst),
     .tick_en(tick_en),
     .tick(tick),
     .led_i(led_i),
     .led_o(led_o)
);

always @(posedge clk or posedge rst) begin
    if (rst) begin
        led_i <= 8'hff;
        tick_en <= 1'b0;
    end else begin
        case (state_i)
            START : begin
                led_i <= 8'hfe;
            end
            STOP  : begin
                led_i <= 8'hff;
            end 
            default : begin
                led_i <= 8'hff;
            end
        endcase
    end

end

endmodule