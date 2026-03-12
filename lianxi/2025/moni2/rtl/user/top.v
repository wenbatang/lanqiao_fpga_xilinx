module top(
    input wire          clk,
    input wire          rst,
    input wire [3:0]    key_i,
    output wire [7:0]   led_o,
    output wire [7:0]   dula_o,
    output wire [7:0]   wela_o,

    output wire         iic_scl,
    inout wire          iic_sda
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

reg [5:0] init_min , init_sec;
reg [3:0] init_sec_div10;
wire cnt_en;
reg init_en;
wire [5:0] min , sec;
wire [3:0] sec_div_10;

// 转BCD
reg [3:0]  min_t , min_o , sec_t , sec_o;
always @(*) begin
    min_t = min / 10;
    min_o = min % 10;
    sec_t = sec /10;
    sec_o = sec % 10;
end

sec_clock u_sec_clk(
    .clk(clk),
    .rst(rst),

    .init_min(init_min),
    .init_sec(init_sec),
    .init_sec_div10(init_sec_div10),

    .init_en(init_en),
    .cnt_en(cnt_en),

    .min(min),
    .sec(sec),
    .sec_div_10(sec_div_10)
);

wire iic_ready;
reg iic_rw_flag;
reg [31:0] wr_data;
wire [31:0] rd_data;
wire iic_rdata_valid;
reg iic_start;
iic_drive#(
    .P_SYS_CLK( 28'd50_000_000 ) ,  //系统时钟频率
    .P_IIC_SCL( 28'd125_000 )    ,  //IIC SCL时钟频率 
    .P_DEVICE_ADDR  (7'b1010_000 )  ,  //IIC从设�?? 器件地址(电位器器件地�??:1010_100)
    .P_ADDR_BYTE_NUM ( 8 'd1 )          ,  //IIC从设�?? 数据地址字节�??
    .P_DATA_BYTE_NUM ( 8 'd4 )             //IIC 1 次操�?? 传输数据字节�??
)e2prom_w_r(
    .iic_clk(clk)                           ,
    .iic_rst(rst)                        ,

    .iic_start(iic_start)                          ,   //读写操作�??始信�??     0:     1:�??�??
    .iic_ready(iic_ready)                          ,   //设备忙�?�闲指示信号   0:繁忙  1:空闲
    .iic_rw_flag( iic_rw_flag)                        ,   //读写标志信号         0:�??    1：读 

    .iic_word_addr(8'h00)                      ,   //读写的数据地�??       
    .iic_wdata(wr_data)                          ,   //写的数据 (先写高字节数据的高位)   

    .iic_rdata(rd_data)                          ,   //读的数据 (先读高字节数据的高位) 
    .iic_rdata_valid(iic_rdata_valid)                    ,   //读数据有效信�??       0:无效    1:有效

    .iic_ack_error()                      ,   //应答失败信号         0:应答正常 1:应答失败

    .iic_scl(iic_scl)                            ,   //IIC SCL 
    .iic_sda(iic_sda)                                //IIC SDA
);

parameter [7:0] WRITE_TO_E2PROM = 8'h55 ;
assign cnt_en = (state == START);
always @(posedge clk or posedge rst) begin
    if (rst) begin
        state <= STOP;
        init_en <= 1'b0;
    end else begin
        init_en <= 1'b0;
        iic_start <= 1'b0;
        case (state) 
            START : begin
                if (iic_rdata_valid ) begin
                    if (rd_data[7:0] == WRITE_TO_E2PROM) begin
                        init_en <= 1'b1;
                        init_min <= rd_data[31:28] * 10 + rd_data[27:24];
                        init_sec <= rd_data[23:20] * 10 + rd_data[19:16];
                        init_sec_div10 <= rd_data[11:8];
                    end
                end else if (key_down[0]) begin
                    state <= STOP;
                    iic_start <= 1'b1; 
                    iic_rw_flag <= 1'b0;
                    wr_data <= {min_t,min_o,sec_t,sec_o,4'd0,sec_div_10,WRITE_TO_E2PROM};
                end else if (key_down[1]) begin
                    init_en <= 1'b1;
                    init_min <= 6'd0;
                    init_sec <= 6'd0;
                    init_sec_div10 <= 4'd0;
                    iic_start <= 1'b1; 
                    iic_rw_flag <= 1'b0; 
                    wr_data <= {24'd0,WRITE_TO_E2PROM};                 
                end else if (key_down[2]) begin
                    iic_start <= 1'b1; 
                    iic_rw_flag <= 1'b1;                    
                end 
            end
            STOP : begin
                if (key_down[0]) begin
                    state <= START;
                end
            end
            default : state <= START ;
        endcase
    end
end

seg_proc u_seg(
    .clk(clk),
    .rst(rst),
    .dp(8'd0),
    .data_i({4'd12,min_t,min_o,4'd11,sec_t,sec_o,4'd11,sec_div_10}),
    .dula_o(dula_o),
    .wela_o(wela_o)
);


endmodule