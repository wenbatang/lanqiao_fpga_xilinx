module seg_disp(
    input wire clk,
    input wire rst,
    input wire tick_1k,
    input wire dp,
    input wire [3:0] data,
    input wire [2:0] pos_i,
    output reg [7:0] disp,
    output reg [7:0] pos_o
);

localparam [7:0] SEG0 = 8'hc0;
localparam [7:0] SEG1 = 8'hf9;
localparam [7:0] SEG2 = 8'ha4;
localparam [7:0] SEG3 = 8'hb0;
localparam [7:0] SEG4 = 8'h99;
localparam [7:0] SEG5 = 8'h92;
localparam [7:0] SEG6 = 8'h82;
localparam [7:0] SEG7 = 8'hf8;
localparam [7:0] SEG8 = 8'h80;
localparam [7:0] SEG9 = 8'h90;
localparam [7:0] SEGNONE = 8'hff;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        disp <= SEGNONE;
        pos_o <= 8'hff;
    end else if (tick_1k) begin
        case (data) 
            4'h0: disp <= dp ? (SEG0 & 8'h7F) : SEG0;
            4'h1: disp <= dp ? (SEG1 & 8'h7F) : SEG1;
            4'h2: disp <= dp ? (SEG2 & 8'h7F) : SEG2;
            4'h3: disp <= dp ? (SEG3 & 8'h7F) : SEG3;
            4'h4: disp <= dp ? (SEG4 & 8'h7F) : SEG4;
            4'h5: disp <= dp ? (SEG5 & 8'h7F) : SEG5;
            4'h6: disp <= dp ? (SEG6 & 8'h7F) : SEG6;
            4'h7: disp <= dp ? (SEG7 & 8'h7F) : SEG7;
            4'h8: disp <= dp ? (SEG8 & 8'h7F) : SEG8;
            4'h9: disp <= dp ? (SEG9 & 8'h7F) : SEG9;
            default: disp <= SEGNONE;
        endcase
        pos_o <= ~(8'b00000001 << pos_i);
    end   
end

endmodule