module led_disp(
    input wire clk,
    input wire rst,
    input wire [7:0] led_i,        //决定led输出模式
    output reg [7:0] led_o          
);

localparam [7:0] LED_OFF = 8'b1111_1111;

always @(posedge clk or posedge rst) begin
    if ( rst ) begin
        led_o <= LED_OFF;
    end else begin
        led_o <= led_i;
    end
end

endmodule