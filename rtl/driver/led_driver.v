module led_driver(
    input       [7:0] led_i,
    output reg  [7:0] led_o
);

always @(*) begin
    led_o = ~led_i;
end

endmodule