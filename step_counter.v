module step_counter
(
    input clk,
    input resetn,
    input cnt_en,       // 计数使能，高有效
    input cnt_clear,    // 同步清零，高有效
    output reg [1:0] step  // 节拍输出
);

always @(posedge clk) begin
    if(!resetn) begin
        step <= 2'd0;
    end
    else if(cnt_clear) begin
        step <= 2'd0;  // 同步清零
    end
    else if(cnt_en) begin
        step <= step + 1'd1;  // 使能有效时计数
    end
end

endmodule