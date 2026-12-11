module seg8_display(
    input               clk,
    input               resetn,
    input       [15:0]  R0,
    input       [15:0]  R1,
    output reg  [7:0]   seg,
    output reg  [2:0]   sel
);

// 1kHz扫描分频
reg [14:0] cnt;
reg scan_en;
always @(posedge clk or negedge resetn) begin
    if(!resetn) begin
        cnt <= 15'd0;
        scan_en <= 1'b0;
    end
    else begin
        if(cnt == 15'd23999) begin
            cnt <= 15'd0;
            scan_en <= 1'b1;
        end
        else begin
            cnt <= cnt + 1'b1;
            scan_en <= 1'b0;
        end
    end
end

// 扫描地址循环
reg [2:0] scan_addr;
always @(posedge clk or negedge resetn) begin
    if(!resetn)
        scan_addr <= 3'd0;
    else if(scan_en)
        scan_addr <= scan_addr + 1'b1;
end

// 选通当前显示数据
reg [3:0] data_cur;
always @(*) begin
    case(scan_addr)
        3'd0: data_cur = R0[3:0];
        3'd1: data_cur = R0[7:4];
        3'd2: data_cur = R0[11:8];
        3'd3: data_cur = R0[15:12];
        3'd4: data_cur = R1[3:0];
        3'd5: data_cur = R1[7:4];
        3'd6: data_cur = R1[11:8];
        3'd7: data_cur = R1[15:12];
        default: data_cur = 4'd0;
    endcase
end

// 共阴段码表
always @(*) begin
    case(data_cur)
        4'h0: seg = 8'b11111100;
        4'h1: seg = 8'b01100000;
        4'h2: seg = 8'b11011010;
        4'h3: seg = 8'b11110010;
        4'h4: seg = 8'b01100110;
        4'h5: seg = 8'b10110110;
        4'h6: seg = 8'b10111110;
        4'h7: seg = 8'b11100000;
        4'h8: seg = 8'b11111110;
        4'h9: seg = 8'b11110110;
        4'hA: seg = 8'b11101110;
        4'hB: seg = 8'b00111110;
        4'hC: seg = 8'b10011100;
        4'hD: seg = 8'b01111010;
        4'hE: seg = 8'b10111100;
        4'hF: seg = 8'b10111000;
        default: seg = 8'b00000000;
    endcase
end

// 位选低电平有效
always @(*) begin
    case(scan_addr)
        3'd0: sel = 3'b000;
        3'd1: sel = 3'b001;
        3'd2: sel = 3'b010;
        3'd3: sel = 3'b011;
        3'd4: sel = 3'b100;
        3'd5: sel = 3'b101;
        3'd6: sel = 3'b110;
        3'd7: sel = 3'b111;
        default: sel = 3'b111;
    endcase
end

endmodule