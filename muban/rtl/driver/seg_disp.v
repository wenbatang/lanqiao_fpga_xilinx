module seg_disp(
    input wire clk_1k,
    input wire rst,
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

always @(posedge clk_1k or posedge rst) begin
    if (rst) begin
        disp = SEGNONE;
        pos_o = 8'hff;
    end else begin
        case (data) 
            4'b0000 : begin disp <= SEG0;  end
            4'b0001 : begin disp <= SEG1;  end
            4'b0010 : begin disp <= SEG2;  end
            4'b0011 : begin disp <= SEG3;  end
            4'b0100 : begin disp <= SEG4;  end
            4'b0101 : begin disp <= SEG5;  end
            4'b0110 : begin disp <= SEG6;  end
            4'b0111 : begin disp <= SEG7;  end
            4'b1000 : begin disp <= SEG8;  end
            4'b1001 : begin disp <= SEG9;  end
            default : begin disp <= SEGNONE;  end
        endcase
        if (dp) begin
            disp[7] <= 1'b0;
        end else begin
            disp[7] <= 1'b1;
        end
    end
    pos_o <= ~(8'b00000001 << pos_i);
end

endmodule