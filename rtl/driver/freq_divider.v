module freq_divider #(
    parameter WIDTH = 32
    )(
        input  wire                 clk,
        input  wire                 rst_n,
        input  wire  [WIDTH-1:0]    clk_base,       //基准时钟频率,单位hz
        input  wire  [WIDTH-1:0]    clk_div,        //期望时钟频率,单位hz
        output reg                  clk_out         //分频后的时钟频率
    );
    reg [WIDTH-1:0] limit;
    reg [WIDTH-1:0] cnt;
    // 时钟分频器
    always @(*) begin
        if(clk_div >0) begin
            limit = clk_base / (2 * clk_div);
        end else begin
            limit = 0;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if(~rst_n) begin
            cnt <= 'b0;
            clk_out <= 1'b0;
        end else begin
            if(cnt >= limit-1) begin
                cnt <= 'b0;
                clk_out <= ~clk_out;
            end else begin
                cnt <= cnt + 'b1;
            end
        end
    end
    
    
endmodule