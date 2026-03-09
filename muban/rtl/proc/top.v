module top(
    input wire clk,
    input wire rst,
    input wire [3:0] key_i,
    output wire [7:0] led_o,
    output wire [7:0] dula,
    output wire [7:0] wela
);


localparam [2:0] MODE_NONE = 3'b100;
localparam [2:0] MODE_0 = 3'b000;
localparam [2:0] MODE_1 = 3'b001;
localparam [2:0] MODE_2 = 3'b010;
localparam [2:0] MODE_3 = 3'b011;

wire [2:0] mode;
reg [31:0] data_seg_i;
reg [7:0] dp;
key_proc u_key_proc(
    .clk   	(clk    ),
    .rst  	(rst    ),
    .key_i 	(key_i  ),
    .mode  	(mode   )
);

led_proc u_led_proc(
    .clk    	(clk     ),
    .rst    	(rst     ),
    .mode_i 	(mode  ),
    .led_o  	(led_o   )
);


seg_proc u_seg_proc(
    .clk          	(clk           ),
    .rst        	( rst              ),
    .data_i     	(data_seg_i  ),
    .dp           	(dp            ),
    .dula         	(dula          ),
    .wela         	(wela          )
);

always @(*) begin
    if (rst) begin
        data_seg_i <= 32'haaaaaaaa;
        dp <= 8'h00;
    end else begin
        case (mode) 
            MODE_0 : begin
                data_seg_i[31:0] <= 32'h12345678;
                dp[7:0] <= 8'haa; 
            end
            MODE_1 : begin
                data_seg_i[31:0] <= 32'h52a01a14;
                dp[7:0] <= 8'h55; 
            end
            MODE_2 : begin
                data_seg_i[31:0] <= 32'h20260309;
                dp[7:0] <= 8'h14; 
            end
            MODE_3 : begin
                data_seg_i[31:0] <= 32'h20a09a01;
                dp[7:0] <= 8'hff; 
            end
            MODE_NONE : begin
                data_seg_i <= 32'haaaaaaaa;
                dp <= 8'h00;
            end
            default: begin
                data_seg_i <= 32'haaaaaaaa;
                dp <= 8'h00;
            end
        endcase
    end
end


endmodule