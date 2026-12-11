module control_unit
(
    input clk,
    input resetn,
    input run,
    input [8:0] IR,
    input [1:0] step,
    
    output reg R0_in, R1_in, R2_in, R3_in,
    output reg R4_in, R5_in, R6_in, R7_in,
    output reg A_in, G_in, IR_in,
    
    output reg R0_out, R1_out, R2_out, R3_out,
    output reg R4_out, R5_out, R6_out, R7_out,
    output reg G_out, DIN_out,
    
    output reg [1:0] ALU_op,  // 替换原Addsub，2位ALU控制
    output reg Done,
    output reg cnt_en,
    output reg cnt_clear
);

// 指令字段拆分 
wire [2:0] opcode = IR[8:6]; 
wire [2:0] Rx_addr = IR[5:3]; 
wire [2:0] Ry_addr = IR[2:0]; 

// 计数器控制逻辑 
always @(*) begin
    cnt_en = run & ~Done;
    cnt_clear = ~run; 
end 

// 主控制译码 
always @(*) begin
    // 默认所有信号无效
    R0_in = 0; R1_in = 0; R2_in = 0; R3_in = 0;
    R4_in = 0; R5_in = 0; R6_in = 0; R7_in = 0;
    A_in = 0; G_in = 0; IR_in = 0;
    
    R0_out = 0; R1_out = 0; R2_out = 0; R3_out = 0;
    R4_out = 0; R5_out = 0; R6_out = 0; R7_out = 0;
    G_out = 0; DIN_out = 0;
    
    ALU_op = 2'b00;  // 默认加法
    Done = 0;

    if(run == 1'b1) begin
        case(step)
            // T0：取指周期，载入指令
            2'd0: begin
                IR_in = 1'b1;
            end
            
            // T1：指令执行第一拍
            2'd1: begin
                case(opcode)
                    // mv指令：Ry→总线→Rx
                    3'b000: begin
                        case(Ry_addr)
                            3'd0: R0_out = 1'b1;
                            3'd1: R1_out = 1'b1;
                            3'd2: R2_out = 1'b1;
                            3'd3: R3_out = 1'b1;
                            3'd4: R4_out = 1'b1;
                            3'd5: R5_out = 1'b1;
                            3'd6: R6_out = 1'b1;
                            3'd7: R7_out = 1'b1;
                        endcase
                        case(Rx_addr)
                            3'd0: R0_in = 1'b1;
                            3'd1: R1_in = 1'b1;
                            3'd2: R2_in = 1'b1;
                            3'd3: R3_in = 1'b1;
                            3'd4: R4_in = 1'b1;
                            3'd5: R5_in = 1'b1;
                            3'd6: R6_in = 1'b1;
                            3'd7: R7_in = 1'b1;
                        endcase
                        Done = 1'b1;
                    end
                    
                    // mvi指令：DIN→总线→Rx
                    3'b001: begin
                        DIN_out = 1'b1;
                        case(Rx_addr)
                            3'd0: R0_in = 1'b1;
                            3'd1: R1_in = 1'b1;
                            3'd2: R2_in = 1'b1;
                            3'd3: R3_in = 1'b1;
                            3'd4: R4_in = 1'b1;
                            3'd5: R5_in = 1'b1;
                            3'd6: R6_in = 1'b1;
                            3'd7: R7_in = 1'b1;
                        endcase
                        Done = 1'b1;
                    end
                    
                    // add/sub/and/or 第一拍：Rx→总线→A寄存器
                    3'b010, 3'b011, 3'b100, 3'b101: begin
                        case(Rx_addr)
                            3'd0: R0_out = 1'b1;
                            3'd1: R1_out = 1'b1;
                            3'd2: R2_out = 1'b1;
                            3'd3: R3_out = 1'b1;
                            3'd4: R4_out = 1'b1;
                            3'd5: R5_out = 1'b1;
                            3'd6: R6_out = 1'b1;
                            3'd7: R7_out = 1'b1;
                        endcase
                        A_in = 1'b1;
                    end
                    
                    default: ;
                endcase
            end
            
            // T2：运算执行拍
            2'd2: begin
                case(opcode)
                    // 加法：Ry→总线，与A相加存入G
                    3'b010: begin
                        case(Ry_addr)
                            3'd0: R0_out = 1'b1;
                            3'd1: R1_out = 1'b1;
                            3'd2: R2_out = 1'b1;
                            3'd3: R3_out = 1'b1;
                            3'd4: R4_out = 1'b1;
                            3'd5: R5_out = 1'b1;
                            3'd6: R6_out = 1'b1;
                            3'd7: R7_out = 1'b1;
                        endcase
                        G_in = 1'b1;
                        ALU_op = 2'b00;
                    end
                    
                    // 减法：Ry→总线，A减总线值存入G
                    3'b011: begin
                        case(Ry_addr)
                            3'd0: R0_out = 1'b1;
                            3'd1: R1_out = 1'b1;
                            3'd2: R2_out = 1'b1;
                            3'd3: R3_out = 1'b1;
                            3'd4: R4_out = 1'b1;
                            3'd5: R5_out = 1'b1;
                            3'd6: R6_out = 1'b1;
                            3'd7: R7_out = 1'b1;
                        endcase
                        G_in = 1'b1;
                        ALU_op = 2'b01;
                    end

                    // 按位与：Ry→总线，A与总线值按位与存入G
                    3'b100: begin
                        case(Ry_addr)
                            3'd0: R0_out = 1'b1;
                            3'd1: R1_out = 1'b1;
                            3'd2: R2_out = 1'b1;
                            3'd3: R3_out = 1'b1;
                            3'd4: R4_out = 1'b1;
                            3'd5: R5_out = 1'b1;
                            3'd6: R6_out = 1'b1;
                            3'd7: R7_out = 1'b1;
                        endcase
                        G_in = 1'b1;
                        ALU_op = 2'b10;
                    end

                    // 按位或：Ry→总线，A与总线值按位或存入G
                    3'b101: begin
                        case(Ry_addr)
                            3'd0: R0_out = 1'b1;
                            3'd1: R1_out = 1'b1;
                            3'd2: R2_out = 1'b1;
                            3'd3: R3_out = 1'b1;
                            3'd4: R4_out = 1'b1;
                            3'd5: R5_out = 1'b1;
                            3'd6: R6_out = 1'b1;
                            3'd7: R7_out = 1'b1;
                        endcase
                        G_in = 1'b1;
                        ALU_op = 2'b11;
                    end
                    
                    default: ;
                endcase
            end
            
            // T3：结果写回拍
            2'd3: begin
                case(opcode)
                    // add/sub/and/or：G→总线→Rx
                    3'b010, 3'b011, 3'b100, 3'b101: begin
                        G_out = 1'b1;
                        case(Rx_addr)
                            3'd0: R0_in = 1'b1;
                            3'd1: R1_in = 1'b1;
                            3'd2: R2_in = 1'b1;
                            3'd3: R3_in = 1'b1;
                            3'd4: R4_in = 1'b1;
                            3'd5: R5_in = 1'b1;
                            3'd6: R6_in = 1'b1;
                            3'd7: R7_in = 1'b1;
                        endcase
                        Done = 1'b1;
                    end
                    
                    default: ;
                endcase
            end
        endcase
    end 
end 

endmodule