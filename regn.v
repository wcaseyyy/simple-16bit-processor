module regn
#(parameter N = 16)  // 位宽参数，默认16位
(
    input clk,
    input resetn,      // 低电平复位
    input load,        // 载入使能，高有效
    input [N-1:0] d,  // 输入数据
    output reg [N-1:0] q  // 输出数据
);

always @(posedge clk) begin
    if(!resetn) begin
        q <= 0;  // 复位清零
    end
    else if(load) begin
        q <= d;  // 载入新数据
    end
    // 否则保持原值不变
end

endmodule