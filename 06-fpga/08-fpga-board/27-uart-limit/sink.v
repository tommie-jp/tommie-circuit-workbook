// 8-27 のおまけの試験: PC → FPGA の片道。DIV2/2 クロックで 1 ビット。受けた字の数・合計・フレームエラーを数え、0.1 秒ごとに 115 200 bps で 7 字知らせる
// 知らせの並び: 0xA5, 数 (24 ビット、下の桁から 3 字), 合計 (16 ビット、下の桁から 2 字), フレームエラーの数
module top #(parameter DIV2 = 54) (input clk, input btn, input rxd, output reg txd, output err_n);
    localparam TDIV = 234;
    reg [7:0] por = 0; always @(posedge clk) if (!por[7]) por <= por + 1;
    wire rst = !por[7] | btn;
    reg [1:0] rs; wire r = rs[1];
    reg [15:0] rc; reg [3:0] rb; reg [7:0] rsh; reg rbusy;
    reg [23:0] cnt; reg [15:0] sum; reg [7:0] ferr;
    always @(posedge clk) if (rst) begin rs <= 2'b11; rbusy <= 0; rc <= 0; rb <= 0; cnt <= 0; sum <= 0; ferr <= 0; end else begin
        rs <= {rs[0], rxd};
        if (!rbusy) begin if (!r) begin rbusy <= 1; rc <= DIV2/2; rb <= 0; end end
        else if (rc >= 2) rc <= rc - 2;
        else begin
            rc <= rc + DIV2 - 2;
            if (rb == 0) begin if (r) rbusy <= 0; end
            else if (rb <= 8) rsh <= {r, rsh[7:1]};
            else begin rbusy <= 0; if (r) begin cnt <= cnt + 1; sum <= sum + rsh; end else ferr <= ferr + 1; end
            rb <= rb + 1;
        end
    end
    // 知らせ
    reg [21:0] tick; reg [2:0] idx; reg [15:0] tc; reg [3:0] tb; reg [9:0] tsh; reg tbusy; reg sending;
    reg [7:0] b;
    always @(*) case (idx) 0: b = 8'hA5; 1: b = cnt[7:0]; 2: b = cnt[15:8]; 3: b = cnt[23:16]; 4: b = sum[7:0]; 5: b = sum[15:8]; default: b = ferr; endcase
    always @(posedge clk) if (rst) begin tick <= 0; idx <= 0; txd <= 1; tbusy <= 0; tc <= 0; tb <= 0; tsh <= 10'h3ff; sending <= 0; end else begin
        tick <= (tick == 2_700_000 - 1) ? 0 : tick + 1;
        if (tick == 0 && !sending) begin sending <= 1; idx <= 0; end
        if (!tbusy) begin
            if (sending) begin tsh <= {1'b1, b, 1'b0}; tbusy <= 1; tb <= 0; tc <= 0; if (idx == 6) sending <= 0; idx <= idx + 1; end
        end else if (tc != 0) tc <= tc - 1;
        else begin txd <= tsh[0]; tsh <= {1'b1, tsh[9:1]}; tc <= TDIV - 1; if (tb == 10) tbusy <= 0; tb <= tb + 1; end
    end
    assign err_n = ~|ferr;
endmodule
