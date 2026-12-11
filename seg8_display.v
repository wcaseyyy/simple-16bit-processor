// ===================== 数码管扫描显示驱动 =====================
// 8 位共阴数码管动态扫描，左右各显示一个 16 位寄存器的 4 位十六进制数
// 段码顺序（高→低）：dp g f e d c b a，本设计不使用小数点，seg[7] 恒为 0
// 位选 sel 为 3 位二进制，接板上 3-8 译码器
module seg8_display(
    input               clk,
    input               resetn,
    input       [15:0]  data_left,   // 左侧 4 位数码管
    input       [15:0]  data_right,  // 右侧 4 位数码管
    output reg  [7:0]   seg,
    output reg  [2:0]   sel
);

// 位扫描分频：50MHz / 50000 = 1kHz（单个数码管刷新率，整帧 8 位约 125Hz）
reg [15:0] cnt;
reg [2:0]  scan_addr;

always @(posedge clk or negedge resetn) begin
    if(!resetn) begin
        cnt       <= 16'd0;
        scan_addr <= 3'd0;
    end
    else if(cnt >= 16'd50000 - 1'b1) begin
        cnt       <= 16'd0;
        scan_addr <= scan_addr + 1'b1;
    end
    else begin
        cnt <= cnt + 1'b1;
    end
end

// 当前位选对应的 4 位数据
reg [3:0] data_cur;
always @(*) begin
    case(scan_addr)
        3'd0: data_cur = data_left[15:12];
        3'd1: data_cur = data_left[11:8];
        3'd2: data_cur = data_left[7:4];
        3'd3: data_cur = data_left[3:0];
        3'd4: data_cur = data_right[15:12];
        3'd5: data_cur = data_right[11:8];
        3'd6: data_cur = data_right[7:4];
        3'd7: data_cur = data_right[3:0];
        default: data_cur = 4'h0;
    endcase
end

// 共阴段码表：{g,f,e,d,c,b,a}
always @(*) begin
    case(data_cur)
        4'h0: seg = 8'b00111111;
        4'h1: seg = 8'b00000110;
        4'h2: seg = 8'b01011011;
        4'h3: seg = 8'b01001111;
        4'h4: seg = 8'b01100110;
        4'h5: seg = 8'b01101101;
        4'h6: seg = 8'b01111101;
        4'h7: seg = 8'b00000111;
        4'h8: seg = 8'b01111111;
        4'h9: seg = 8'b01101111;
        4'hA: seg = 8'b01110111;
        4'hB: seg = 8'b01111100;
        4'hC: seg = 8'b00111001;
        4'hD: seg = 8'b01011110;
        4'hE: seg = 8'b01111001;
        4'hF: seg = 8'b01110001;
        default: seg = 8'b00000000;
    endcase
end

always @(*) begin
    sel = scan_addr;
end

endmodule
