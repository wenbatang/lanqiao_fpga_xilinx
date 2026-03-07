module seg_driver(
    input      [3:0] digit_i,
    input            rst_n,
    input            en_dp,
    input      [2:0] pos_i,
    output reg [7:0] pos_sel,
    output reg [7:0] seg_data
);

localparam [7:0] SEG_0 = 8'hc0,
                 SEG_1 = 8'hf9,
                 SEG_2 = 8'ha4,
                 SEG_3 = 8'hb0,
                 SEG_4 = 8'h99,
                 SEG_5 = 8'h92,
                 SEG_6 = 8'h82,
                 SEG_7 = 8'hf8,
                 SEG_8 = 8'h80,
                 SEG_9 = 8'h90,
                 SEG_A = 8'h88,
                 SEG_B = 8'h83,
                 SEG_C = 8'hc6,
                 SEG_D = 8'ha1,
                 SEG_E = 8'h86,
                 SEG_F = 8'h8e;              

always @(*) begin
    if (~rst_n) begin
        seg_data <= 8'b11111111;
    end else begin
        case(digit_i)
            4'b0000 : seg_data = SEG_0;
            4'b0001 : seg_data = SEG_1;
            4'b0010 : seg_data = SEG_2;
            4'b0011 : seg_data = SEG_3;
            4'b0100 : seg_data = SEG_4;
            4'b0101 : seg_data = SEG_5;
            4'b0110 : seg_data = SEG_6;
            4'b0111 : seg_data = SEG_7;
            4'b1000 : seg_data = SEG_8;
            4'b1001 : seg_data = SEG_9;
            4'b1010 : seg_data = SEG_A;
            4'b1011 : seg_data = SEG_B;
            4'b1100 : seg_data = SEG_C;
            4'b1101 : seg_data = SEG_D;
            4'b1110 : seg_data = SEG_E;
            4'b1111 : seg_data = SEG_F;
            default : seg_data = 8'hff;
        endcase
        //小数点处理
        if (en_dp) begin
            seg_data[7] = 1'b0;
        end else begin
            seg_data[7] = 1'b1;
        end
        //位选
        pos_sel = ~ (8'h01 << pos_i);     
    end 
end


endmodule 