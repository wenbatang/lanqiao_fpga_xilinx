module uart_fifo #( 
    parameter FIFO_WIDTH = 32
)(
    input wire clk,
    input wire rst,

    input wire [5:0] tx_str_data_len,
    input wire [8*32-1 : 0] tx_str_data,
    input wire tx_str_start,
    output wire tx_str_busy,

    output wire tx_o
);

// FPGA 模块接口定义
reg [7:0] uart_tx_data;
reg uart_tx_start;
wire uart_tx_busy;

// 用户 接口
reg [7:0] user_tx_data;
wire user_tx_full;
reg user_tx_en;

// 一 、 例化

uart #(
    .CLK_FREQ   ( 50_000_000 ),
    .BAUD_RATE  ( 9600 )
)u_uart(
    .clk(clk),
    .rst(rst),

    .tx_data(uart_tx_data),
    .tx_start(uart_tx_start),

    .tx_o(tx_o),
    .tx_busy(uart_tx_busy)
);

// 二 、 TX FIFO
reg [7:0] tx_fifo [FIFO_WIDTH-1 : 0];
reg [4:0] tx_wr_ptr , tx_rd_ptr;
reg [5:0] tx_fifo_cnt;

// FIFO 用户写入
always @(posedge clk or posedge rst) begin
    if (rst) begin
        tx_wr_ptr <= 5'd0;
    end else begin
        if (user_tx_en && !user_tx_full) begin
            tx_fifo[tx_wr_ptr] <= user_tx_data;
            if (tx_wr_ptr == FIFO_WIDTH - 1) begin
                tx_wr_ptr <= 5'd0;
            end else begin
                tx_wr_ptr <= tx_wr_ptr + 1'b1;
            end
        end
    end
end

// 串口模块读出
always @(posedge clk or posedge rst) begin
    if (rst) begin
        tx_rd_ptr <= 5'd0;
        uart_tx_data <= 8'd0;
        uart_tx_start <= 1'd0;
    end else begin
        uart_tx_start <= 1'b0;
        if ((tx_fifo_cnt > 0) && !uart_tx_start && !uart_tx_busy) begin
            uart_tx_start <= 1'b1;
            uart_tx_data <= tx_fifo[tx_rd_ptr];
            if (tx_rd_ptr == FIFO_WIDTH - 1) begin
                tx_rd_ptr <= 5'd0;
            end else begin
                tx_rd_ptr <= tx_rd_ptr + 1'b1;
            end
        end
    end
end

wire tx_wr_en = user_tx_en && !user_tx_full;
wire tx_rd_en = (tx_fifo_cnt > 0) && !uart_tx_start && !uart_tx_busy;
assign user_tx_full = (tx_fifo_cnt == FIFO_WIDTH);
always @(posedge clk or posedge rst) begin
    if (rst) begin
        tx_fifo_cnt <= 6'b0;
    end else begin
        case ({tx_wr_en,tx_rd_en}) 
            2'b10: begin tx_fifo_cnt <= tx_fifo_cnt + 1'b1; end
            2'b01: begin tx_fifo_cnt <= tx_fifo_cnt - 1'b1; end    
            default :  begin tx_fifo_cnt <= tx_fifo_cnt ; end
        endcase 
    end
end

// 三 、 字符串推进FIFO
localparam [1:0] TX_STR_IDLE = 0,  TX_STR_PUSH_FIFO = 1, TX_STR_WAIT = 2; 
reg [1:0] tx_state;
reg [4*32-1 : 0] tx_str_data_reg;
reg [5:0] tx_str_cnt;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        tx_state <= TX_STR_IDLE;
        tx_str_cnt <= 5'd0;
        tx_str_data_reg <= 128'd0;
        user_tx_en <= 1'b0;
        user_tx_data <= 8'd0;
    end else begin
        user_tx_en <= 1'b0;
        case (tx_state) 
            TX_STR_IDLE : begin
                if (tx_str_start && tx_str_data_len > 0) begin
                    tx_state <= TX_STR_PUSH_FIFO;
                    tx_str_cnt <= tx_str_data_len;
                    tx_str_data_reg <= tx_str_data;
                end
            end
            TX_STR_PUSH_FIFO : begin
                if (~user_tx_full) begin
                    user_tx_data <= tx_str_data_reg[(8*tx_str_cnt)-1 -: 8];
                    user_tx_en <= 1'b1;
                    tx_state <= TX_STR_WAIT;
                end
            end
            TX_STR_WAIT : begin
                tx_str_cnt <= tx_str_cnt - 1'b1;
                if (tx_str_cnt == 5'd1) begin
                    tx_state <= TX_STR_IDLE;
                end else begin
                    tx_state <= TX_STR_PUSH_FIFO;
                end
            end
            default : begin
                tx_state <= TX_STR_IDLE;
            end
        endcase
    end
end

assign tx_str_busy = (tx_state != TX_STR_IDLE);

endmodule