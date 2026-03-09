module key_read(
    input wire clk_100,
    input wire rst,
    input wire [3:0] key_i,
    output reg [3:0] up,
    output reg [3:0] down
);

reg [3:0] new , old;

always @(posedge clk_100 or posedge rst) begin
    if (rst) begin
        new <= 4'b1111;
        old <= 4'b1111;
        up <= 4'b0000;
        down <= 4'b0000;
    end else begin
        new <= key_i;
        old <= new;
        down <= old & (new ^ old);
        up <= ~old & (new ^ old);
    end
end

endmodule