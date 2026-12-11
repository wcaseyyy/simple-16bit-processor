// alu.v 替换原 addsub.v
module alu
(
    input [15:0] A,
    input [15:0] B,
    input [1:0] ALU_op,  // 运算选择：00=加, 01=减, 10=与, 11=或
    output reg [15:0] result
);

always @(*) begin
    case(ALU_op)
        2'b00: result = A + B;    // 加法
        2'b01: result = A - B;    // 减法
        2'b10: result = A & B;    // 按位与
        2'b11: result = A | B;    // 按位或
        default: result = 16'd0;
    endcase
end 

endmodule