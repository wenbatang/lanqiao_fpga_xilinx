// use utf-8 encoding

module top(
    input wire clk,
    input wire rst,
    input wire [3:0] key_i,
    input wire rx_i,
    output wire [7:0] led_o,
    output wire [7:0] dula_o,
    output wire [7:0] wela_o,
    output wire tx_o
);

localparam SYS_CLK = 50_000_000;
localparam BAUD_RATE = 9_600;
localparam BAUD_DIV = SYS_CLK / BAUD_RATE;

localparam [2:0] MODE_NONE = 3'b100;
localparam [2:0] MODE_0 = 3'b000;
localparam [2:0] MODE_1 = 3'b001;
localparam [2:0] MODE_2 = 3'b010;
localparam [2:0] MODE_3 = 3'b011;

wire [2:0] mode;
reg [2:0] mode_uart;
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
    .mode_i 	(mode_uart  ),
    .led_o  	(led_o   )
);


seg_proc u_seg_proc(
    .clk          	(clk           ),
    .rst        	( rst              ),
    .data_i     	(data_seg_i  ),
    .dp           	(dp            ),
    .dula         	(dula_o          ),
    .wela         	(wela_o          )
);

    wire [63:0] rx_str_data;
    wire        rx_str_valid;

    reg  [63:0] tx_str_data;
    reg  [3:0]  tx_str_len;
    reg         tx_str_en;
    wire        tx_str_busy;

uart_fifo #(
    .BAUD_RATE  (5208), // 50MHz 时钟�?9600波特�?
    .FIFO_DEPTH (64)
) u_string_fifo (
    .clk          (clk),
    .rst          (rst),
    
    .rx_i         (rx_i),
    .tx_o         (tx_o),
    
    // 字符串发送接�?
    .tx_str_data  (tx_str_data),
    .tx_str_len   (tx_str_len),
    .tx_str_en    (tx_str_en),
    .tx_str_busy  (tx_str_busy),
    
    // 字符串接收接�?
    .rx_str_data  (rx_str_data),
    .rx_str_valid (rx_str_valid)
);

initial begin
    tx_str_data <= "RIGHT\n";     // 回复数据�?"BYE\n"
    tx_str_len  <= 4'd6;        // 回复长度�?4 个字�?
    tx_str_en   <= 1'b1;        // 触发发�??
end

always @(posedge clk or posedge rst) begin
        if (rst) begin
            tx_str_en   <= 1'b0;
            tx_str_data <= 64'd0;
            tx_str_len  <= 4'd0;
            mode_uart <= 3'b100;
        end else begin
            tx_str_en <= 1'b0; // 默认不发送，只产生单周期脉冲

            // 当接收到底层传来的�?�收到完整字符串”的脉冲信号�?
            if (rx_str_valid) begin
                
                // ----------------------------------------------------
                // 指令 1�?"OPEN" (4个字符，�? 4 * 8 = 32 bit)
                // ----------------------------------------------------
                if (rx_str_data[31:0] == "OPEN") begin
                    mode_uart <= 3'b000;
                    tx_str_data <= "OK!\n";     // 回复数据�?"OK!\n"
                    tx_str_len  <= 4'd4;        // 回复长度�?4 个字�?
                    tx_str_en   <= 1'b1;        // 触发发�??
                end
                
                // ----------------------------------------------------
                // 指令 2�?"CLOSE" (5个字符，�? 5 * 8 = 40 bit)
                // ----------------------------------------------------
                else if (rx_str_data[39:0] == "CLOSE") begin
                    mode_uart <= 3'b001;
                    tx_str_data <= "BYE\n";     // 回复数据�?"BYE\n"
                    tx_str_len  <= 4'd4;        // 回复长度�?4 个字�?
                    tx_str_en   <= 1'b1;        // 触发发�??
                end

                else if (rx_str_data[31:0] == "LEFT") begin
                    mode_uart <= 3'b010;
                    tx_str_data <= "LEFT\n";     // 回复数据�?"BYE\n"
                    tx_str_len  <= 4'd5;        // 回复长度�?4 个字�?
                    tx_str_en   <= 1'b1;        // 触发发�??
                end

                else if (rx_str_data[39:0] == "RIGHT") begin
                    mode_uart <= 3'b011;
                    tx_str_data <= "RIGHT\n";     // 回复数据�?"BYE\n"
                    tx_str_len  <= 4'd6;        // 回复长度�?4 个字�?
                    tx_str_en   <= 1'b1;        // 触发发�??
                end
                // ----------------------------------------------------
                // 未知指令：错误处�?
                // ----------------------------------------------------
                else begin
                    // ��Ҫ�� ERR �ˣ�ֱ�Ӱ��յ��� 8 ���ֽ�ȫ�����ص��ԣ�
                    tx_str_data <= rx_str_data; 
                    tx_str_len  <= 4'd8;        // ǿ�з� 8 ���ֽ�
                    tx_str_en   <= 1'b1;
                end               
            end
        end
    end

always @(*) begin
    if (rst) begin
        data_seg_i = 32'haaaaaaaa;
        dp = 8'h00;
    end else begin
        case (mode) 
            MODE_0 : begin
                data_seg_i[31:0] = 32'h12345678;
                dp[7:0] = 8'haa; 
            end
            MODE_1 : begin
                data_seg_i[31:0] = 32'h52a01a14;
                dp[7:0] = 8'h55; 
            end
            MODE_2 : begin
                data_seg_i[31:0] = 32'h20260309;
                dp[7:0] = 8'h14; 
            end
            MODE_3 : begin
                data_seg_i[31:0] = 32'h20a09a01;
                dp[7:0] = 8'hff; 
            end
            MODE_NONE : begin
                data_seg_i = 32'haaaaaaaa;
                dp = 8'h00;
            end
            default: begin
                data_seg_i = 32'haaaaaaaa;
                dp = 8'h00;
            end
        endcase
    end
end

endmodule