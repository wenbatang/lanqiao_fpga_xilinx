module led_disp(
     input wire         clk,
     input wire         rst,
     input wire         tick_en,
     input wire         tick,
     input wire [7:0]   led_i,
     output reg [7:0]   led_o
);

always @(posedge clk or posedge rst) begin
    if (rst) begin
        led_o <= 8'hff;
    end else begin
        if (tick_en) begin
            if (tick) begin
                led_o <= ~led_o;
            end
        end else begin
            led_o <= led_i;
        end
    end 
end

endmodule