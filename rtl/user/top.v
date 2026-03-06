module top(
    input clk,
    input rst_n,
    input [3:0] key_i,
    output [7:0] led_o,
    output [7:0] dula,
    output [7:0] wela
    );

wire rst;
assign rst = ~rst_n;


localparam num0 = 1314;
localparam num1 = 521;
wire [3:0] num0_thousand ,num0_hundred ,num0_ten ,num0_one;
wire [3:0] num1_thousand ,num1_hundred ,num1_ten ,num1_one;

assign num0_thousand = num0/1000%10;
assign num0_hundred = num0/100%10;
assign num0_ten = num0/10%10;
assign num0_one = num0%10;

assign num1_thousand = num1/1000%10;
assign num1_hundred = num1/100%10;
assign num1_ten = num1/10%10;
assign num1_one = num1%10;


wire    [2:0]   mode;
wire    [7:0]   dp;

assign dp = 8'b0000_1000;
// output declaration of module seg
reg [7:0] pos_sel;
reg [7:0] seg_data;

key_proc u_key_proc(
    .clk   	(clk    ),
    .rst_n 	(rst  ),
    .key_i 	(key_i  ),
    .mode  	(mode   )
);

led_proc u_led_proc(
    .clk   	(clk    ),
    .rst_n 	(rst  ),
    .mode  	(mode   ),
    .led_o 	(led_o  )
);


seg_proc u_seg_proc(
    .clk          	(clk           ),
    .rst_n        	(rst         ),
    .seg_number_i 	({num1_thousand[3:0],num1_hundred[3:0],num1_ten[3:0],num1_one[3:0],num0_thousand[3:0],num0_hundred[3:0],num0_ten[3:0],num0_one[3:0]} ),
    .dp           	(dp            ),
    .dula         	(dula          ),
    .wela         	(wela          )
);

endmodule