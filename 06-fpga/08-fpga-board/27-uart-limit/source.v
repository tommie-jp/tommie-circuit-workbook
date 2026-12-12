// 8-27 のおまけの試験: FPGA → PC の片道。115 200 bps で 1 字受けたら 0.5 秒待ち、DIV2/2 クロックで 1 ビットの速さで (3 + 7i) mod 251 の並びを N 字、間を空けずに送る
module top #(parameter DIV2 = 54, parameter N = 100000, parameter DLY = 13_500_000) (input clk, input btn, input rxd, output reg txd, output err_n);
    localparam RDIV = 234;
    reg [7:0] por = 0; always @(posedge clk) if (!por[7]) por <= por + 1;
    wire rst = !por[7] | btn;
    reg [1:0] rs; wire r = rs[1]; reg [15:0] rc; reg [3:0] rb; reg rbusy; reg go;
    always @(posedge clk) if (rst) begin rs <= 2'b11; rbusy <= 0; rc <= 0; rb <= 0; go <= 0; end else begin
        rs <= {rs[0], rxd}; go <= 0;
        if (!rbusy) begin if (!r) begin rbusy <= 1; rc <= RDIV/2; rb <= 0; end end
        else if (rc != 0) rc <= rc - 1;
        else begin rc <= RDIV - 1; if (rb == 0) begin if (r) rbusy <= 0; end else if (rb == 9) begin rbusy <= 0; go <= 1; end rb <= rb + 1; end
    end
    reg [16:0] left; reg [23:0] dly; reg [7:0] val; reg [15:0] tc; reg [3:0] tb; reg [9:0] tsh; reg tbusy;
    always @(posedge clk) if (rst) begin left <= 0; dly <= 0; val <= 3; txd <= 1; tbusy <= 0; tc <= 0; tb <= 0; tsh <= 10'h3ff; end else begin
        // 合図から 0.5 秒待って送り始める (PC が速さを切り替える間)
        if (go && left == 0 && dly == 0) dly <= DLY;
        if (dly != 0) begin dly <= dly - 1; if (dly == 1) begin left <= N; val <= 3; end end
        if (!tbusy) begin
            if (left != 0) begin tsh <= {1'b1, val, 1'b0}; tbusy <= 1; tb <= 0; tc <= 0; left <= left - 1; val <= (val >= 244) ? val - 244 : val + 7; end
        end else if (tc >= 2) tc <= tc - 2;
        else begin txd <= tsh[0]; tsh <= {1'b1, tsh[9:1]}; tc <= tc + DIV2 - 2; if (tb == 10) tbusy <= 0; tb <= tb + 1; end
    end
    assign err_n = 1'b1;
endmodule
