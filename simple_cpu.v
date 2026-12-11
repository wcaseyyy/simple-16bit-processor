module simple_cpu
(
    input clk,
    input resetn,
    input run,
    input [15:0] DIN,
    output Done,
    
    output [15:0] R0, R1, R2, R3,
    output [15:0] R4, R5, R6, R7,
	 output [15:0] Bus_line,
	 output [8:0] IR_reg;
);

// 内部总线与中间信号
//wire [15:0] Bus_line;
wire [15:0] A_reg, G_reg;
//wire [8:0] IR_reg;
wire [15:0] addsub_result;
wire [1:0] step;

// 寄存器载入使能
wire R0_in, R1_in, R2_in, R3_in;
wire R4_in, R5_in, R6_in, R7_in;
wire A_in, G_in, IR_in;

// 总线输出使能
wire R0_out, R1_out, R2_out, R3_out;
wire R4_out, R5_out, R6_out, R7_out;
wire G_out, DIN_out;

//wire Addsub;
wire [1:0] ALU_op; 
wire cnt_en, cnt_clear;


// 8个通用寄存器实例化
regn #(.N(16)) R0_inst(.clk(clk), .resetn(resetn), .load(R0_in), .d(Bus_line), .q(R0));
regn #(.N(16)) R1_inst(.clk(clk), .resetn(resetn), .load(R1_in), .d(Bus_line), .q(R1));
regn #(.N(16)) R2_inst(.clk(clk), .resetn(resetn), .load(R2_in), .d(Bus_line), .q(R2));
regn #(.N(16)) R3_inst(.clk(clk), .resetn(resetn), .load(R3_in), .d(Bus_line), .q(R3));
regn #(.N(16)) R4_inst(.clk(clk), .resetn(resetn), .load(R4_in), .d(Bus_line), .q(R4));
regn #(.N(16)) R5_inst(.clk(clk), .resetn(resetn), .load(R5_in), .d(Bus_line), .q(R5));
regn #(.N(16)) R6_inst(.clk(clk), .resetn(resetn), .load(R6_in), .d(Bus_line), .q(R6));
regn #(.N(16)) R7_inst(.clk(clk), .resetn(resetn), .load(R7_in), .d(Bus_line), .q(R7));

// 运算寄存器A、结果寄存器G
regn #(.N(16)) A_reg_inst(.clk(clk), .resetn(resetn), .load(A_in), .d(Bus_line), .q(A_reg));
regn #(.N(16)) G_reg_inst(.clk(clk), .resetn(resetn), .load(G_in), .d(addsub_result), .q(G_reg));

// 指令寄存器IR（9位）
regn #(.N(9)) IR_reg_inst(.clk(clk), .resetn(resetn), .load(IR_in), .d(DIN[15:7]), .q(IR_reg));

// 总线多路选择器
bus_mux bus_mux_inst(
    .R0(R0), .R1(R1), .R2(R2), .R3(R3),
    .R4(R4), .R5(R5), .R6(R6), .R7(R7),
    .G(G_reg), .DIN(DIN),
    .R0_out(R0_out), .R1_out(R1_out), .R2_out(R2_out), .R3_out(R3_out),
    .R4_out(R4_out), .R5_out(R5_out), .R6_out(R6_out), .R7_out(R7_out),
    .G_out(G_out), .DIN_out(DIN_out),
    .Bus_out(Bus_line)
);

// 加减法器
//addsub addsub_inst(.A(A_reg), .B(Bus_line), .Addsub(Addsub), .result(addsub_result));
alu alu_inst(.A(A_reg), .B(Bus_line), .ALU_op(ALU_op), .result(addsub_result)); 

// 节拍计数器
step_counter step_counter_inst(
    .clk(clk), .resetn(resetn),
    .cnt_en(cnt_en), .cnt_clear(cnt_clear),
    .step(step)
);

// 控制单元
control_unit control_unit_inst(
    .clk(clk), .resetn(resetn), .run(run),
    .IR(IR_reg), .step(step),
    .R0_in(R0_in), .R1_in(R1_in), .R2_in(R2_in), .R3_in(R3_in),
    .R4_in(R4_in), .R5_in(R5_in), .R6_in(R6_in), .R7_in(R7_in),
    .A_in(A_in), .G_in(G_in), .IR_in(IR_in),
    .R0_out(R0_out), .R1_out(R1_out), .R2_out(R2_out), .R3_out(R3_out),
    .R4_out(R4_out), .R5_out(R5_out), .R6_out(R6_out), .R7_out(R7_out),
    .G_out(G_out), .DIN_out(DIN_out),
    .ALU_op(ALU_op), .Done(Done),
    .cnt_en(cnt_en), .cnt_clear(cnt_clear)
);

endmodule