module key_read(
    input wire clk,
    input wire rst,
    input wire tick_100,    
    input wire [3:0] key_i,
    output reg [3:0] up,
    output reg [3:0] down
);
reg [3:0] key_d0 , key_d1;
reg [3:0] new , old;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        key_d0 <= 4'd0;
        key_d1 <= 4'd0;
        new <= 4'b1111;
        old <= 4'b1111;
        up <= 4'b0000;
        down <= 4'b0000;
    end else begin
        key_d0 <= key_i;
        key_d1 <= key_d0;

        up <= 4'b0000;
        down <= 4'b0000;

        if (tick_100) begin
            new <= key_d1;
            old <= new;

            down <= old & (new ^ old);
            up <= ~old & (new ^ old);
        end
    end
end

endmodule