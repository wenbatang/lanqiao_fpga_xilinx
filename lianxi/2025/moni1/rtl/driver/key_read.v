module key_read(
    input wire clk,
    input wire rst,
    input wire tick_100,
    input wire [3:0] key_i,
    output reg [3:0] down_o
);

reg [3:0] key_d0 , key_d1;
reg [3:0] old , new;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        key_d0 <= 4'hf;
        key_d1 <= 4'hf;
        old <= 4'hf;      
        new <= 4'hf;
        down_o <= 4'h0;
    end else begin
        key_d0 <= key_i;
        key_d1 <= key_d0;
        down_o <= 4'h0;
        if (tick_100) begin
            old <= new;
            new <= key_d1;
            down_o <= old & (old ^ new);
        end
    end
end

endmodule