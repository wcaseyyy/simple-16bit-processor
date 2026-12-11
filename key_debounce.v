// ===================== 消抖子模块 =====================
// 50MHz时钟适配，20ms消抖时长，过滤拨码机械抖动
module key_debounce(
    input      clk,
    input      resetn,
    input      key_in,      // 原始拨码输入
    output reg key_out      // 消抖后稳定输出
);

reg [19:0] cnt;
reg        key_sync;

always @(posedge clk or negedge resetn) begin
    if(!resetn) begin
        key_sync <= 1'b1;
        key_out  <= 1'b1;
        cnt      <= 20'd0;
    end
    else begin
        key_sync <= key_in;
        if(key_sync != key_out) begin
            cnt <= cnt + 1'b1;
            if(cnt >= 20'd1000000 - 1'b1) begin // 50MHz下计数到100万 = 20ms
                key_out <= key_sync;
                cnt <= 20'd0;
            end
        end
        else begin
            cnt <= 20'd0;
        end
    end
end

endmodule