module counter(
    input wire          clk,
    input wire          rst,
    input wire          add_en,
    output reg [3:0]    bcd_o_o,        // 个位
    output reg [3:0]    bcd_t_o         // 十位
);

always @(posedge clk or posedge rst) begin
    if (rst) begin
        bcd_o_o <= 4'd0;
        bcd_t_o <= 4'd0;
    end else if (add_en) begin
        if (bcd_o_o == 4'd9) begin
            bcd_o_o <= 4'd0;
            if (bcd_t_o == 4'd9) begin
                bcd_t_o <= 4'd0;
            end else begin
                bcd_t_o <= bcd_t_o + 1'd1;
            end
        end else begin
            bcd_o_o <= bcd_o_o + 1'd1;
        end
    end
end

endmodule