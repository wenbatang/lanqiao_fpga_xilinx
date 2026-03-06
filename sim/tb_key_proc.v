`timescale 1ns/1ps

module tb_key_proc();

// 时钟和复位信号
reg clk;
reg rst_n;

// 输入信号
reg [3:0] key_i;

// 输出信号
wire [2:0] mode;

// 实例化被测试模块
key_proc u_key_proc(
    .clk    (clk),
    .rst_n  (rst_n),
    .key_i  (key_i),
    .mode   (mode)
);

// 时钟生成：50MHz (周期20ns)
parameter CLK_50M_PERIOD = 20;
always begin
    clk = 0;
    #(CLK_50M_PERIOD/2);
    clk = 1;
    #(CLK_50M_PERIOD/2);
end

// 主测试过程
initial begin
    // 初始化
    $display("开始仿真...");
    
    // 初始状态
    rst_n = 0;
    key_i = 4'b1111;
    
    // 复位
    #100;
    rst_n = 1;
    #100;
    
    // 测试按键0
    key_i = 4'b1110; // 按键0按下
    #500000; // 500us
    key_i = 4'b1111; // 释放
    #500000;
    
    // 测试按键1
    key_i = 4'b1101; // 按键1按下
    #500000;
    key_i = 4'b1111; // 释放
    #500000;
    
    // 测试按键2
    key_i = 4'b1011; // 按键2按下
    #500000;
    key_i = 4'b1111; // 释放
    #500000;
    
    // 测试按键3
    key_i = 4'b0111; // 按键3按下
    #500000;
    key_i = 4'b1111; // 释放
    #500000;
    
    // 测试快速连续按键
    key_i = 4'b1110; // 按键0
    #200000;
    key_i = 4'b1111;
    #100000;
    key_i = 4'b1101; // 按键1
    #200000;
    key_i = 4'b1111;
    #100000;
    
    // 测试多键同时按下
    key_i = 4'b1100; // 按键2和3同时按下
    #500000;
    key_i = 4'b1111;
    #500000;
    
    // 测试长按
    key_i = 4'b1110; // 按键0长按
    #2000000; // 2ms
    key_i = 4'b1111;
    #500000;
    
    // 测试复位
    key_i = 4'b1110; // 按键0按下
    #200000;
    rst_n = 0; // 复位
    #200000;
    rst_n = 1;
    #200000;
    key_i = 4'b1111;
    #500000;
    
    $display("仿真完成");
    #1000000;
    $finish;
end

// 生成波形文件
initial begin
    $dumpfile("tb_key_proc.vcd");
    $dumpvars(0, tb_key_proc);
end

endmodule
