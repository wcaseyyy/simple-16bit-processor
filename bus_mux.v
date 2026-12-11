module bus_mux
(
    input [15:0] R0, R1, R2, R3, R4, R5, R6, R7,  // 8个通用寄存器输入
    input [15:0] G,                                   // 结果寄存器输入
    input [15:0] DIN,                                 // 外部数据输入
    
    // 输出使能信号（高有效）
    input R0_out, R1_out, R2_out, R3_out,
    input R4_out, R5_out, R6_out, R7_out,
    input G_out, DIN_out,
    
    output reg [15:0] Bus_out  // 总线输出
);

always @(*) begin
    Bus_out = 16'd0;  // 默认输出0，避免生成锁存器
    case(1'b1)
        R0_out: Bus_out = R0;
        R1_out: Bus_out = R1;
        R2_out: Bus_out = R2;
        R3_out: Bus_out = R3;
        R4_out: Bus_out = R4;
        R5_out: Bus_out = R5;
        R6_out: Bus_out = R6;
        R7_out: Bus_out = R7;
        G_out:  Bus_out = G;
        DIN_out:Bus_out = DIN;
        default: Bus_out = 16'd0;
    endcase
end

endmodule