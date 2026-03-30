module top(
    input wire          clk,
    input wire          rst,
    input wire [3:0]    key_i,
    output wire [7:0]   led_o,
    output wire [7:0]   dula_o,
    output wire [7:0]   wela_o,

    output wire         tx_o
);

localparam  START = 1'b0 , STOP = 1'd1;

wire [3:0] key_down;
reg state;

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

wire [11:0] counter_o;
wire add_en;
wire sub_en;

assign add_en = key_down[1] && (state == START);
assign sub_en = key_down[2] && (state == STOP);
counter u_counter(
    .clk(clk),
    .rst(rst),
    .add_en(add_en),
    .sub_en(sub_en),
    .bcd_o_o(counter_o[3:0]),        // 个位
    .bcd_t_o(counter_o[7:4]),         // 十位
    .bcd_h_o(counter_o[11:8])         // 百位
);

 reg [5:0] tx_str_data_len;
 reg [8*32-1 : 0] tx_str_data;
 wire tx_str_start;
 wire tx_str_busy;

 assign tx_str_start = ~tx_str_busy & (key_down[3]);

 always @(*) begin
     if (rst) begin
         tx_str_data_len = 5'd0;
         tx_str_data = 128'd0;
     end else if (counter_o[11:4] == 8'h00) begin
         tx_str_data[55:8] = "COUNT:";
         tx_str_data[7:0] = 8'h30 + counter_o[3:0];
         tx_str_data_len = 5'd7;
     end else if (counter_o[11:7] == 4'h0) begin
         tx_str_data[63:16] = "COUNT:";
         tx_str_data[15:8] = 8'h30 + counter_o[7:4];
         tx_str_data[7:0] = 8'h30 + counter_o[3:0];
         tx_str_data_len = 5'd8;
     end else begin
         tx_str_data[71:24] = "COUNT:";
         tx_str_data[23:16] = 8'h30 + counter_o[11:8];
         tx_str_data[15:8] = 8'h30 + counter_o[7:4];
         tx_str_data[7:0] = 8'h30 + counter_o[3:0];
         tx_str_data_len = 5'd9;
     end
 end

 uart_fifo #( 
     .FIFO_WIDTH (32)
 )u_uart_fifo(
     .clk(clk),
     .rst(rst),

     .tx_str_data_len(tx_str_data_len),
     .tx_str_data(tx_str_data),
     .tx_str_start(tx_str_start),
     .tx_str_busy(tx_str_busy),

     .tx_o(tx_o)
 );

always @(posedge clk or posedge rst) begin
    if (rst) begin
        state <= START;
    end else begin
        case (state) 
            START : begin
                if (key_down[0]) begin
                    state <= STOP;
                end 
            end
            STOP : begin
                if (key_down[0]) begin
                    state <= START;
                end
            end
            default : begin
                state <= START;
            end
        endcase
    end
end

reg [3:0] disp_h ;
reg [3:0] disp_t ;
reg [3:0] disp_o ;

always @(*) begin
    disp_h = (counter_o[11:8] == 4'h0) ? 4'd10 : counter_o[11:8] ;
    disp_t = (counter_o[11:4] == 8'h00) ? 4'd10 : counter_o[7:4] ;
    disp_o = counter_o [3:0];
end

seg_proc u_seg_proc(
    .clk(clk),
    .rst(rst),
    .dp(8'h00),
    .data_i({20'hcaaaa , disp_h,disp_t,disp_o}),
    .dula_o(dula_o),
    .wela_o(wela_o)
);

//wire tx_busy;


//uart #(
//    .CLK_FREQ  	(50_000_000  ),
//    .BAUD_RATE 	(9600        ))
//u_uart(
//    .clk      	(clk       ),
//    .rst      	(rst       ),
//    .tx_data  	(8'h30   ),
//    .tx_start 	(key_down[0]  ),
//    .tx_o     	(tx_o      ),
//    .tx_busy  	(tx_busy   )
//);


endmodule