module seg_disp(
    input wire       clk,
    input wire       rst,
    input wire       tick_1k,
    input wire       dp,
    input wire [3:0] disp_value_i,
    input wire [2:0] pos_i,
    output reg [7:0] dula_o,
    output reg [7:0] wela_o
);

localparam [7:0] SEG_0   = 8'hC0;
localparam [7:0] SEG_1   = 8'hF9;
localparam [7:0] SEG_2   = 8'hA4;
localparam [7:0] SEG_3   = 8'hB0;
localparam [7:0] SEG_4   = 8'h99;
localparam [7:0] SEG_5   = 8'h92;
localparam [7:0] SEG_6   = 8'h82;
localparam [7:0] SEG_7   = 8'hF8;
localparam [7:0] SEG_8   = 8'h80;
localparam [7:0] SEG_9   = 8'h90;
localparam [7:0] SEG_OFF = 8'hFF;
localparam [7:0] SEG_SUB = 8'hBF;
localparam [7:0] SEG_C   = 8'hC6;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        dula_o <= 8'hff;
        wela_o <= 8'hff;
    end else if (tick_1k) begin
        case(disp_value_i)
            4'b0000: begin dula_o <= dp ? (SEG_0 & 8'h7f) : SEG_0 ;   end 
            4'b0001: begin dula_o <= dp ? (SEG_1 & 8'h7f) : SEG_1 ;   end 
            4'b0010: begin dula_o <= dp ? (SEG_2 & 8'h7f) : SEG_2 ;   end 
            4'b0011: begin dula_o <= dp ? (SEG_3 & 8'h7f) : SEG_3 ;   end 
            4'b0100: begin dula_o <= dp ? (SEG_4 & 8'h7f) : SEG_4 ;   end 
            4'b0101: begin dula_o <= dp ? (SEG_5 & 8'h7f) : SEG_5 ;   end 
            4'b0110: begin dula_o <= dp ? (SEG_6 & 8'h7f) : SEG_6 ;   end 
            4'b0111: begin dula_o <= dp ? (SEG_7 & 8'h7f) : SEG_7 ;   end 
            4'b1000: begin dula_o <= dp ? (SEG_8 & 8'h7f) : SEG_8 ;   end 
            4'b1001: begin dula_o <= dp ? (SEG_9 & 8'h7f) : SEG_9 ;   end 
            4'b1010: begin dula_o <= dp ? (SEG_OFF & 8'h7f) : SEG_OFF ; end
            4'b1011: begin dula_o <= dp ? (SEG_SUB & 8'h7f) : SEG_SUB ; end
            4'b1100: begin dula_o <= dp ? (SEG_C & 8'h7f) : SEG_C ;   end
            default : begin dula_o <= SEG_OFF ; end
        endcase
        wela_o <= ~(8'b00000001 << pos_i);
    end
end

endmodule 