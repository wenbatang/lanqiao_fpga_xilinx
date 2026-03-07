module led_proc(
    input clk,
    input rst_n,
    input [2:0] mode,
    output [7:0] led_o
);

// output declaration of module freq_divider
wire        clk_1;
reg [7:0]   led_i;

freq_divider #(
    .WIDTH 	(32  ))
u_freq_led_1(
    .clk      	(clk       ),
    .rst_n    	(rst_n     ),
    .clk_base 	(50_000_000  ),
    .clk_div  	(1   ),
    .clk_out  	(clk_1   )
);


led_driver u_led_driver(
    .led_i 	(led_i  ),
    .led_o 	(led_o  )
);


always @(posedge clk_1 or negedge rst_n) begin
    if (~rst_n) begin
        led_i <= 8'h01;
    end else begin
        case (mode)
            3'b000:begin
                led_i <= {led_i[6:0],led_i[7]};
            end
            3'b001:begin
                led_i <= {led_i[0],led_i[7:1]};
            end
            3'b010:begin
                led_i <= ~led_i;
            end
            3'b011:begin
                led_i <= 8'b1010_1010;
            end
            default:begin
                led_i <= 8'h01;
            end
        endcase
    end
end

endmodule