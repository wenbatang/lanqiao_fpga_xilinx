module sec_clock(
    input wire          clk,
    input wire          rst,

    input wire [5:0]    init_min,
    input wire [5:0]    init_sec,
    input wire [3:0]    init_sec_div10,

    input wire          init_en,
    input wire          cnt_en,

    output reg [5:0]    min,
    output reg [5:0]    sec,
    output reg [3:0]    sec_div_10
);
parameter  CNT_DIV = 50_000_000 / 10;
reg [27:0] sec_cnt;


always @(posedge clk or posedge rst) begin
    if (rst) begin
        min <= 6'd0;
        sec <= 6'd0;
        sec_div_10 <= 4'd0;
        sec_cnt <= 28'b0;
    end else if (init_en) begin
        min <= init_min;
        sec <= init_sec;
        sec_div_10 <= init_sec_div10;
        sec_cnt <= 28'b0;
    end else if (cnt_en) begin
        if (sec_cnt >= CNT_DIV-1) begin
            sec_cnt <= 28'd0;
            if (sec_div_10 == 4'd9 && sec == 6'd59 && min == 6'd59) begin
                min <= 6'd0;
                sec <= 6'd0;
                sec_div_10 <= 4'd0;    
            end else if (sec_div_10 == 4'd9 && sec == 6'd59) begin
                min <= min + 1'b1;
                sec <= 6'd0;
                sec_div_10 <= 4'd0;  
            end else if (sec_div_10 == 4'd9) begin
                sec <= sec + 1'b1;
                sec_div_10 <= 4'd0; 
            end else begin
                sec_div_10 <= sec_div_10 + 1'b1;
            end
        end else begin
            sec_cnt <= sec_cnt + 1'd1;
        end
    end
end

endmodule