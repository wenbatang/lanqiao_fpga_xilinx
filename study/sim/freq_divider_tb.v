`timescale 1ns / 1ps

module freq_divider_tb;
    // 定义参数
    parameter WIDTH = 32;
    
    // 定义信号
    reg clk;
    reg rst_n;
    reg [WIDTH-1:0] clk_base;
    reg [WIDTH-1:0] clk_div;
    wire clk_out;

    // 实例化freq_divider模块
    freq_divider #(
        .WIDTH(WIDTH)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .clk_base(clk_base),
        .clk_div(clk_div),
        .clk_out(clk_out)
    );

    // 时钟生成器
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10ns周期，5ns上升沿和下降沿
    end

    // 复位信号生成器
    initial begin
        rst_n = 0;
        #10 rst_n = 1; // 10ns后复位
    end

    // 测试用例
    initial begin
        // 初始化
        clk_base = 100000000; // 100MHz
        clk_div = 25000000; // 25MHz
        
        // 等待复位完成
        #20;

        // 等待分频后的几个周期
        #200;

        // 更改分频值进行新的测试
        clk_div = 50000000; // 50MHz
        #200;
        $finish; // 结束仿真    
    end

    // 可选：生成波形文件用于查看
    initial begin
        $dumpfile("freq_divider_tb.vcd");
        $dumpvars(0, freq_divider_tb);
    end
endmodule
