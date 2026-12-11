// ===================== 顶层主模块 =====================
module cpu_hardware_top(
    input           clk,
    input           key_resetn,    // 复位按键：按下=复位
    input           key_run,       // 运行按键：按下=执行指令
    // 12位拨码 对应DIN第15位~第4位
    input           sw_din15, sw_din14, sw_din13, sw_din12,
    input           sw_din11, sw_din10, sw_din9,  sw_din8,
    input           sw_din7,  sw_din6,  sw_din5,  sw_din4,
    // 3个显示切换按键（和你原有引脚名完全对应）
    input           sw_key1, sw_key2, sw_key3,
    // 数码管输出
    output  [7:0]   seg,
    output  [2:0]   digit_sel
);

// ========== 1. 按键消抖 + 信号极性适配 ==========
// 复位按键消抖
wire resetn_deb;
key_debounce u_deb_reset(
    .clk(clk),
    .resetn(1'b1),
    .key_in(key_resetn),
    .key_out(resetn_deb)
);
wire resetn = resetn_deb;

// 运行按键消抖
wire run_deb;
key_debounce u_deb_run(
    .clk(clk),
    .resetn(resetn),
    .key_in(key_run),
    .key_out(run_deb)
);
wire run = ~run_deb;  // 按下=run=1启动，松开=run=0停止

// 3个显示切换按键消抖
wire key1_deb, key2_deb, key3_deb;
key_debounce u_deb_key1(.clk(clk), .resetn(resetn), .key_in(sw_key1), .key_out(key1_deb));
key_debounce u_deb_key2(.clk(clk), .resetn(resetn), .key_in(sw_key2), .key_out(key2_deb));
key_debounce u_deb_key3(.clk(clk), .resetn(resetn), .key_in(sw_key3), .key_out(key3_deb));

// ========== 2. 12位拨码拼接16位DIN ==========
wire [15:0] DIN;
assign DIN[15:4] = {sw_din15, sw_din14, sw_din13, sw_din12,
                    sw_din11, sw_din10, sw_din9,  sw_din8,
                    sw_din7,  sw_din6,  sw_din5,  sw_din4};
assign DIN[3:0] = 4'd0;

// ========== 3. 显示寄存器组选择 ==========
reg [15:0] disp_left, disp_right;
always @(*) begin
    if(~key1_deb) begin      // 按键1按下：左R2，右R3
        disp_left  = R2;
        disp_right = R3;
    end
    else if(~key2_deb) begin // 按键2按下：左R4，右R5
        disp_left  = R4;
        disp_right = R5;
    end
    else if(~key3_deb) begin // 按键3按下：左R6，右R7
        disp_left  = R6;
        disp_right = R7;
    end
    else begin                // 默认：左R0，右R1
        disp_left  = R0;
        disp_right = R1;
    end
end

// ========== 4. 例化CPU内核（引出全部8个寄存器） ==========
wire [15:0] R0, R1, R2, R3, R4, R5, R6, R7;
wire Done;

simple_cpu u_cpu_core(
    .clk(clk),
    .resetn(resetn),
    .run(run),
    .DIN(DIN),
    .Done(Done),
    .R0(R0),
    .R1(R1),
    .R2(R2),
    .R3(R3),
    .R4(R4),
    .R5(R5),
    .R6(R6),
    .R7(R7)
);

// ========== 5. 数码管显示驱动 ==========
reg [3:0] hex_data;
wire [6:0] seg7;

reg [15:0] count;
reg [2:0] scan_count;

always @(posedge clk or negedge resetn) begin
    if (!resetn) begin
        count <= 16'd0;
        scan_count <= 3'd0;
    end 
    else begin
        if (count >= 16'd50000 - 1'b1) begin
            count <= 16'd0;
            scan_count <= scan_count + 1'b1;
        end 
        else begin
            count <= count + 1'b1;
        end
    end
end

// 左4位=disp_left，右4位=disp_right
always @(*) begin
    case(scan_count)
        3'd0: hex_data = disp_left[15:12];
        3'd1: hex_data = disp_left[11:8];
        3'd2: hex_data = disp_left[7:4];
        3'd3: hex_data = disp_left[3:0];
        3'd4: hex_data = disp_right[15:12];
        3'd5: hex_data = disp_right[11:8];
        3'd6: hex_data = disp_right[7:4];
        3'd7: hex_data = disp_right[3:0];
        default: hex_data = 4'h0;
    endcase
end

// 共阴数码管段码表
assign seg7 = 
    (hex_data == 4'h0) ? 7'b0111111 :
    (hex_data == 4'h1) ? 7'b0000110 :
    (hex_data == 4'h2) ? 7'b1011011 :
    (hex_data == 4'h3) ? 7'b1001111 :
    (hex_data == 4'h4) ? 7'b1100110 :
    (hex_data == 4'h5) ? 7'b1101101 :
    (hex_data == 4'h6) ? 7'b1111101 :
    (hex_data == 4'h7) ? 7'b0000111 :
    (hex_data == 4'h8) ? 7'b1111111 :
    (hex_data == 4'h9) ? 7'b1101111 :
    (hex_data == 4'hA) ? 7'b1110111 :
    (hex_data == 4'hB) ? 7'b1111100 :
    (hex_data == 4'hC) ? 7'b0111001 :
    (hex_data == 4'hD) ? 7'b1011110 :
    (hex_data == 4'hE) ? 7'b1111001 :
    7'b1110001;

assign seg = {1'b0, seg7};
assign digit_sel = scan_count;

endmodule