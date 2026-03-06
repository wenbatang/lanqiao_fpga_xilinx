module key_driver(
    input               clk_100,
    input               rst_n,
    input      [3:0]    key_i,
    output reg [3:0]    down,
    output reg [3:0]    up
);

reg [3:0] old,val;

always @(posedge clk_100 or negedge rst_n) begin
    if (~rst_n) begin
        down <= 4'b0000;
        up <= 4'b0000;
        val <= 4'b1111;
        old <= 4'b1111;
    end else begin
        val <= key_i;
        old <= val;
        down <= ~val & (val ^ old);
        up <= val & (val ^ old);
    end
end

endmodule