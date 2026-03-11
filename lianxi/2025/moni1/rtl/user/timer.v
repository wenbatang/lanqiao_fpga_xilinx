// 20s 倒数计时�?
module timer #(
    parameter END_TO_TIME = 20
)(
    input wire          clk,
    input wire          rst,
    input wire          start,
    input wire          stop,
    output reg [1:0]    state_o,        
    output reg          complete,
    output wire         busy,
    output reg [3:0]    end_bcd_o_o,
    output reg [3:0]    end_bcd_t_o
);

localparam [1:0] START = 2'b00 , PULSE = 2'b01 , STOP = 2'b10;


localparam [27:0] CNT_DIV = 28'd50_000_000;
reg [27:0] cnt_1s;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        state_o <= STOP;
        cnt_1s <= 28'd0;
        end_bcd_t_o <= END_TO_TIME / 10;
        end_bcd_o_o <= END_TO_TIME % 10;
    end else begin
        complete <= 1'b0;
        case (state_o)
            START : begin
                if (stop) begin
                    state_o <= PULSE;
                end else begin
                    if (cnt_1s >= CNT_DIV - 1) begin
                        cnt_1s <= 28'd0;
                        if (end_bcd_o_o == 0) begin
                            if (end_bcd_t_o == 0) begin
                                state_o <= STOP;
                                complete <= 1'b1;
                            end else begin
                                end_bcd_t_o <= end_bcd_t_o - 1'd1;
                                end_bcd_o_o <= 4'd9;
                            end
                        end else begin
                            end_bcd_o_o <= end_bcd_o_o - 1'b1;
                        end
                    end else begin
                        cnt_1s <= cnt_1s + 1'b1;
                    end
                end
            end
            PULSE : begin
                if (start) begin
                    state_o <= START;
                end
            end
            STOP : begin
                end_bcd_t_o <= END_TO_TIME / 10;
                end_bcd_o_o <= END_TO_TIME % 10;
                if (start) begin
                    state_o <= START;
                    cnt_1s <= CNT_DIV - 1;    // 直接赋�??
                end
            end
        endcase
    end
end

assign busy = (state_o == START);

endmodule