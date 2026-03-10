module e2prom #(
    parameter P_ADDR_BYTE_NUM = 1,
    parameter P_DATA_BYTE_NUM = 1
)(
    input wire                              clk,
    input wire                              rst,

    input wire                              wr_en,     
    input wire [8*P_ADDR_BYTE_NUM-1:0]      wr_addr,
    input wire [8*P_DATA_BYTE_NUM-1:0]      wr_data,

    input wire                              rd_en,  
    input wire [8*P_ADDR_BYTE_NUM-1:0]      rd_addr,
    output reg [8*P_DATA_BYTE_NUM-1:0]      rd_data,
    output reg                              rd_data_valid,
                        
    output wire                             busy,
    output wire                             scl,
    inout wire                              sda
);

reg iic_start;
wire iic_ready;
reg iic_rw_flag;
reg [8*P_ADDR_BYTE_NUM-1:0] iic_word_addr;
reg [8*P_DATA_BYTE_NUM-1:0] iic_wdata;
wire [8*P_DATA_BYTE_NUM-1:0] iic_rdata;
wire iic_rdata_valid;
wire iic_ack_error;

iic_drive #(
    .P_SYS_CLK       	(50_000_000             ),
    .P_IIC_SCL       	(125_000                ),
    .P_DEVICE_ADDR   	(7'b1010_100              ),
    .P_ADDR_BYTE_NUM 	(P_ADDR_BYTE_NUM          ),
    .P_DATA_BYTE_NUM 	(P_ADDR_BYTE_NUM))
u_iic_e2prom(
    .iic_clk         	(clk          ),
    .iic_rst         	(rst          ),
    .iic_start       	(iic_start        ),
    .iic_ready       	(iic_ready        ),
    .iic_rw_flag     	(iic_rw_flag      ),
    .iic_word_addr   	(iic_word_addr    ),
    .iic_wdata       	(iic_wdata        ),
    .iic_rdata       	(iic_rdata        ),
    .iic_rdata_valid 	(iic_rdata_valid  ),
    .iic_ack_error   	(iic_ack_error    ),
    .iic_scl         	(scl          ),
    .iic_sda         	(sda          )
);

// 读写状态机
localparam [1:0] IDLE = 2'b00 , DO_WRITE = 2'b01 , WAIT_5MS = 2'b10 , DO_READ = 2'b11;
localparam [17:0] CNT_5MS = 250_000;
reg [17:0] cnt_5ms;
reg [1:0] state;

assign busy = (state != IDLE);

always @(posedge clk or posedge rst) begin
    if (rst) begin
        state <= IDLE;
        cnt_5ms <= 18'd0;
        iic_start <= 1'b0;
        iic_wdata <= 8'd0;
        iic_rw_flag <= 1'b0;
        iic_word_addr <= 8'd0;
        rd_data <= 8'd0;
        rd_data_valid <= 1'd0;
    end else begin
        iic_start <= 1'b0;
        rd_data_valid <= 1'b0;
        case (state)
            IDLE : begin
                if (iic_ready) begin
                    if (wr_en) begin
                        iic_wdata <= wr_data;
                        iic_word_addr <= wr_addr;
                        iic_start <= 1'b1;
                        iic_rw_flag <= 1'b0;
                        state <= DO_WRITE;
                    end else if (rd_en) begin
                        iic_word_addr <= rd_addr;
                        iic_rw_flag <= 1'b1;
                        iic_start <= 1'b1;
                        state <= DO_READ;
                    end
                end
            end
            DO_WRITE : begin
                if (iic_ready && !iic_start) begin
                    state <= WAIT_5MS;
                end
            end
            WAIT_5MS : begin
                if (cnt_5ms >= CNT_5MS - 1) begin
                    state <= IDLE;
                    cnt_5ms <= 18'd0;
                end else begin
                    cnt_5ms <= cnt_5ms + 1'b1;
                end
            end
            DO_READ : begin
                if (iic_rdata_valid) begin
                    rd_data <= iic_rdata;
                    rd_data_valid <= 1'd1;
                    state <= IDLE;
                end
            end
            default : begin
                state <= IDLE;
            end    
        endcase
    end
end

endmodule